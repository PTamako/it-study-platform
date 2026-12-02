#!/usr/bin/env python3
"""Audit actual FE/SG records without evaluating untrusted Python/JavaScript.

The small, bounded interpreter executes the displayed pseudocode, not the seed
generator or a topic-to-answer formula. Unsupported prose/holes are explicitly
queued for human review. A successful structural audit is never semantic proof.
Input is a read-only JSON export or a SQLite snapshot; no remote writes occur.
"""
import argparse
import ast
from collections import Counter, defaultdict
import csv
import hashlib
import json
import math
from pathlib import Path
import re
import sqlite3
import sys
import unicodedata


class Unsupported(ValueError):
    pass


class ExecutionError(ValueError):
    pass


class IndexedArray:
    def __init__(self, values=None, dynamic=False):
        self.items = {} if values is None else {i + 1: v for i, v in enumerate(values)}
        self.dynamic = dynamic

    def get(self, index):
        if not isinstance(index, int) or isinstance(index, bool) or index not in self.items:
            raise ExecutionError('uninitialized or out-of-bounds array index: ' + str(index))
        return self.items[index]

    def set(self, index, value):
        if not isinstance(index, int) or isinstance(index, bool):
            raise ExecutionError('array index must be an integer')
        if self.dynamic and not 0 <= index <= 10000:
            raise ExecutionError('dynamic array index limit exceeded')
        if not self.dynamic and index not in self.items:
            raise ExecutionError('out-of-bounds array write: ' + str(index))
        self.items[index] = value

    def values(self):
        return [self.items[k] for k in sorted(self.items)]


def split_top(text, delimiter=';'):
    result, start, depth, quote = [], 0, 0, None
    for i, ch in enumerate(text):
        if quote:
            if ch == quote and (i == 0 or text[i - 1] != '\\'):
                quote = None
        elif ch in ('"', "'"):
            quote = ch
        elif ch in '([{':
            depth += 1
        elif ch in ')]}':
            depth -= 1
        elif ch == delimiter and depth == 0:
            result.append(text[start:i].strip())
            start = i + 1
    result.append(text[start:].strip())
    return [part for part in result if part]


class Pseudocode:
    MAX_STEPS = 50000

    def __init__(self):
        self.env, self.outputs, self.steps, self.loop_iterations = {}, [], 0, 0

    def tick(self):
        self.steps += 1
        if self.steps > self.MAX_STEPS:
            raise ExecutionError('execution step limit exceeded')

    @staticmethod
    def normalize_expr(text):
        text = unicodedata.normalize('NFKC', text).strip().replace('−', '-').replace('×', '*').replace('÷', '/')
        for old, new in [('≧', '>='), ('≦', '<='), ('≥', '>='), ('≤', '<='), ('≠', '!=')]:
            text = text.replace(old, new)
        if text.endswith('の小数点以下切捨て'):
            text = 'floor(' + text[:-len('の小数点以下切捨て')].strip() + ')'
        text = re.sub(r'\bmod\b', '%', text)
        text = re.sub(r'\bXOR\b', '^', text)
        text = re.sub(r'\bAND\b', '&', text)
        text = re.sub(r'\bOR\b', '|', text)
        text = re.sub(r'\btrue\b', 'True', text)
        text = re.sub(r'\bfalse\b', 'False', text)
        text = re.sub(r'(?<![<>=!])=(?!=)', '==', text)
        text = text.replace('{', '[').replace('}', ']')
        text = text.replace('空文字列', '""')
        text = text.replace('∞', '1000000000000000')
        return text

    def expression(self, text):
        text = text.strip()
        if text == '空集合':
            return set()
        empty = re.fullmatch(r'長さ (\d+) の空配列（添字0から）', text)
        if empty:
            result = IndexedArray()
            result.items = {i: None for i in range(int(empty[1]))}
            return result
        occupied = re.fullmatch(r'(.+) が使用中', text)
        if occupied:
            return self.expression(occupied[1]) is not None
        size = re.fullmatch(r'(\w+) の要素数', text)
        if size:
            value = self.env.get(size[1])
            if not isinstance(value, (IndexedArray, set, str)):
                raise ExecutionError('size requires a defined collection')
            return len(value.items if isinstance(value, IndexedArray) else value)
        total = re.fullmatch(r'(\w+)\[(.+)\] から \1\[(.+)\] までの合計', text)
        if total:
            array = self.env[total[1]]
            first, last = self.expression(total[2]), self.expression(total[3])
            return sum(array.get(i) for i in range(first, last + 1))
        text = self.normalize_expr(text)
        try:
            node = ast.parse(text, mode='eval').body
        except (SyntaxError, ValueError) as error:
            raise Unsupported('unsupported expression: ' + text) from error
        return self.eval_node(node)

    def eval_node(self, node):
        self.tick()
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float, bool, str)):
            if isinstance(node.value, str) and len(node.value) > 10000:
                raise ExecutionError('string length limit exceeded')
            if isinstance(node.value, (int, float)) and (not math.isfinite(node.value) or abs(node.value) > 10 ** 15):
                raise ExecutionError('numeric limit exceeded')
            return node.value
        if isinstance(node, ast.Name):
            if node.id not in self.env:
                raise ExecutionError('variable used before initialization: ' + node.id)
            return self.env[node.id]
        if isinstance(node, ast.List):
            if len(node.elts) > 10000:
                raise ExecutionError('array length limit exceeded')
            return IndexedArray([self.eval_node(x) for x in node.elts])
        if isinstance(node, ast.Tuple):
            return tuple(self.eval_node(x) for x in node.elts)
        if isinstance(node, ast.Index):  # Python 3.8 wraps subscript expressions.
            return self.eval_node(node.value)
        if isinstance(node, ast.Subscript):
            array, indices = self.eval_node(node.value), self.eval_node(node.slice)
            for index in indices if isinstance(indices, tuple) else [indices]:
                if not isinstance(array, IndexedArray):
                    raise ExecutionError('indexed value is not an array')
                array = array.get(index)
            return array
        if isinstance(node, ast.UnaryOp):
            value = self.eval_node(node.operand)
            if isinstance(node.op, ast.USub):
                return -value
            if isinstance(node.op, ast.UAdd):
                return +value
            if isinstance(node.op, ast.Not):
                return not value
        if isinstance(node, ast.BinOp):
            left, right = self.eval_node(node.left), self.eval_node(node.right)
            if isinstance(node.op, ast.Mult) and (isinstance(left, str) or isinstance(right, str)):
                string, count = (left, right) if isinstance(left, str) else (right, left)
                if not isinstance(count, int) or count < 0 or len(string) * count > 10000:
                    raise ExecutionError('string multiplication limit exceeded')
            operators = {ast.Add: lambda: left + right, ast.Sub: lambda: left - right,
                         ast.Mult: lambda: left * right, ast.Div: lambda: left / right,
                         ast.Mod: lambda: left % right, ast.BitXor: lambda: left ^ right,
                         ast.BitAnd: lambda: left & right, ast.BitOr: lambda: left | right,
                         ast.LShift: lambda: left << right, ast.RShift: lambda: left >> right,
                         ast.Pow: lambda: left ** right}
            if isinstance(node.op, (ast.LShift, ast.RShift, ast.Pow)) and (not isinstance(right, (int, float)) or abs(right) > 20):
                raise ExecutionError('power/shift limit exceeded')
            if type(node.op) in operators:
                try:
                    value = operators[type(node.op)]()
                except (ZeroDivisionError, TypeError) as error:
                    raise ExecutionError(str(error)) from error
                if isinstance(value, (int, float)) and (not math.isfinite(value) or abs(value) > 10 ** 15):
                    raise ExecutionError('numeric limit exceeded')
                if isinstance(value, str) and len(value) > 10000:
                    raise ExecutionError('string length limit exceeded')
                return value
        if isinstance(node, ast.BoolOp):
            # Explicit short-circuit evaluation prevents A[length+1] reads.
            if isinstance(node.op, ast.And):
                return all(self.eval_node(x) for x in node.values)
            if isinstance(node.op, ast.Or):
                return any(self.eval_node(x) for x in node.values)
        if isinstance(node, ast.Compare):
            left = self.eval_node(node.left)
            for op, right_node in zip(node.ops, node.comparators):
                right = self.eval_node(right_node)
                comparisons = {ast.Eq: lambda: left == right, ast.NotEq: lambda: left != right,
                               ast.Lt: lambda: left < right, ast.LtE: lambda: left <= right,
                               ast.Gt: lambda: left > right, ast.GtE: lambda: left >= right}
                if type(op) not in comparisons:
                    raise Unsupported('unsupported comparison')
                if not comparisons[type(op)]():
                    return False
                left = right
            return True
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
            allowed = {'abs': abs, 'floor': math.floor, 'max': max, 'min': min,
                       'length': lambda value: len(value.items) if isinstance(value, IndexedArray) else len(value),
                       'substring': lambda value, start, length: value[start - 1:start - 1 + length],
                       'pow': lambda base, exponent: base ** exponent if abs(exponent) <= 20 and abs(base) <= 10 ** 6 else (_ for _ in ()).throw(ExecutionError('power limit exceeded'))}
            if node.func.id in allowed and not node.keywords:
                return allowed[node.func.id](*[self.eval_node(a) for a in node.args])
        raise Unsupported('unsupported expression node: ' + type(node).__name__)

    def assign(self, target, value):
        target = target.strip().replace('−', '-')
        if re.fullmatch(r'[^\W\d]\w*', target, re.UNICODE):
            self.env[target] = value
            return
        match = re.fullmatch(r'([^\W\d]\w*)\[(.+)\]', target, re.UNICODE)
        if not match:
            raise Unsupported('unsupported assignment target: ' + target)
        name, indices = match.groups()
        indices = [self.expression(part) for part in split_top(indices, ',')]
        if name not in self.env:
            self.env[name] = IndexedArray(dynamic=True)
        array = self.env[name]
        for index in indices[:-1]:
            if not isinstance(array, IndexedArray):
                raise ExecutionError('indexed assignment target is not an array')
            array = array.get(index)
        if not isinstance(array, IndexedArray):
            raise ExecutionError('indexed assignment target is not an array')
        array.set(indices[-1], value)

    def statements(self, text):
        self.tick()
        text = text.strip()
        # In an inline if, every semicolon-separated operation remains in its body.
        parts = split_top(text.replace('；', ';'))
        if len(parts) > 1:
            for part in parts:
                control = self.statements(part)
                if control:
                    return control
            return None
        if text in ('繰返しを終了する', '繰返しを終了', '終了', 'break'):
            return 'break'
        add = re.fullmatch(r'(\w+) に (\w+) を追加', text)
        if add:
            collection = self.env.get(add[1])
            if not isinstance(collection, set):
                raise ExecutionError('set insertion requires a defined set')
            collection.add(self.expression(add[2]))
            return None
        if text == '最小の値がある位置 m を探す':
            values = self.env['a'].values()
            self.env['m'] = values.index(min(values)) + 1
            return None
        match = re.fullmatch(r'(\w+) を1増やす', text)
        if match:
            self.assign(match[1], self.expression(match[1]) + 1)
            return None
        match = re.fullmatch(r'(.+?)\s*と\s*(.+?)\s*を交換(?:する|し\s*(.*))', text)
        if match:
            first, second, after = match.groups()
            a, b = self.expression(first), self.expression(second)
            self.assign(first, b)
            self.assign(second, a)
            return self.statements(after) if after else None
        match = re.fullmatch(r'(\d+)番目の要素を削除し、(?:以後|後)の要素を前へ詰める', text)
        if match:
            a, index = self.env.get('A'), int(match[1])
            if not isinstance(a, IndexedArray):
                raise ExecutionError('missing array A for deletion')
            a.get(index)
            values = a.values()
            values.pop(index - 1)
            self.env['A'] = IndexedArray(values)
            return None
        match = re.fullmatch(r'値(\d+)を(\d+)番目に挿入し、既存要素を後ろへずらす', text)
        if match:
            values, index = self.env['A'].values(), int(match[2])
            if not 1 <= index <= len(values) + 1:
                raise ExecutionError('out-of-bounds insertion')
            values.insert(index - 1, int(match[1]))
            self.env['A'] = IndexedArray(values)
            return None
        if text == 'Aを数値の昇順に並べ替える':
            self.env['A'] = IndexedArray(sorted(self.env['A'].values()))
            return None
        match = re.fullmatch(r'(\d+)行(\d+)列のBについて B\[i,j\] ← (.+) とする', text)
        if match:
            rows, cols = int(match[1]), int(match[2])
            values = []
            for i in range(1, rows + 1):
                self.env['i'] = i
                row = []
                for j in range(1, cols + 1):
                    self.env['j'] = j
                    row.append(self.expression(match[3]))
                values.append(IndexedArray(row))
            self.env['B'] = IndexedArray(values)
            return None
        match = re.fullmatch(r'表示\((.+)\)', text) or re.fullmatch(r'(.+?)\s*を表示する', text)
        if match:
            self.outputs.append(self.expression(match[1]))
            return None
        if text.startswith('return '):
            self.outputs.append(self.expression(text[7:]))
            return 'return'
        if '←' in text:
            # Multiple scalar assignments separated by commas occur in older items.
            parts = split_top(text, ',')
            if len(parts) > 1 and all('←' in part for part in parts):
                for part in parts:
                    self.statements(part)
                return None
            target, value = text.split('←', 1)
            self.assign(target, self.expression(value))
            return None
        raise Unsupported('unsupported statement: ' + text)

    def parse(self, lines, start=0, indent=0):
        nodes, index = [], start
        while index < len(lines):
            level, text = lines[index]
            if level < indent:
                break
            if level != indent:
                raise Unsupported('unexpected indentation: ' + text)
            if text.startswith('else'):
                break
            if text.startswith('if '):
                match = re.fullmatch(r'if (.+?)\s+(?:then|ならば|なら)\s*(.*)', text)
                condition, inline = match.groups() if match else (text[3:].strip(), None)
                if not inline:
                    inline = None
                if inline:
                    body, following = [('stmt', inline)], index + 1
                else:
                    body, following = self.parse(lines, index + 1, indent + 2)
                    if not body:
                        raise Unsupported('empty if block')
                otherwise = []
                if following < len(lines) and lines[following][0] == indent and lines[following][1].startswith('else'):
                    other = lines[following][1][4:].strip()
                    if other.startswith('if '):
                        rewritten = list(lines)
                        rewritten[following] = (indent, other)
                        nested, following = self.parse_one_if(rewritten, following, indent)
                        otherwise = [nested]
                    elif other:
                        otherwise, following = [('stmt', other)], following + 1
                    else:
                        otherwise, following = self.parse(lines, following + 1, indent + 2)
                nodes.append(('if', condition, body, otherwise))
                index = following
                continue
            loop = re.fullmatch(r'for (\w+) を (.+?) から (.+?) まで(?: (.+?) ずつ)?(増やす|減らす)', text)
            if loop:
                var, first, last, step, direction = loop.groups()
                body, following = self.parse(lines, index + 1, indent + 2)
                if not body:
                    raise Unsupported('empty for block')
                nodes.append(('for', var, first, last, step or '1', direction, body))
                index = following
                continue
            each = re.fullmatch(r'for (?:各 )?(\w+) in (.+)', text)
            if each:
                body, following = self.parse(lines, index + 1, indent + 2)
                nodes.append(('each', each[1], each[2], body))
                index = following
                continue
            if text.startswith('while '):
                body, following = self.parse(lines, index + 1, indent + 2)
                if not body:
                    raise Unsupported('empty while block')
                nodes.append(('while', text[6:], body))
                index = following
                continue
            repeat = re.fullmatch(r'(\d+)回繰り返す:', text) or re.fullmatch(r'repeat (\d+) 回', text)
            if repeat:
                body, following = self.parse(lines, index + 1, indent + 2)
                nodes.append(('repeat', int(repeat[1]), body))
                index = following
                continue
            nodes.append(('stmt', text))
            index += 1
        return nodes, index

    def parse_one_if(self, lines, start, indent):
        # Bound the nested else-if at the next sibling statement, while retaining
        # its indented body and an optional following else.
        end = start + 1
        while end < len(lines) and (lines[end][0] > indent or lines[end][1].startswith('else')):
            end += 1
        nodes, consumed = self.parse(lines[start:end], 0, indent)
        if len(nodes) != 1 or consumed != end - start:
            raise Unsupported('invalid else-if')
        return nodes[0], end

    def execute_nodes(self, nodes):
        for node in nodes:
            self.tick()
            kind = node[0]
            if kind == 'stmt':
                control = self.statements(node[1])
                if control:
                    return control
            elif kind == 'if':
                control = self.execute_nodes(node[2] if self.expression(node[1]) else node[3])
                if control:
                    return control
            elif kind == 'for':
                _, var, first, last, step, direction, body = node
                first, last, step = self.expression(first), self.expression(last), self.expression(step)
                if not all(isinstance(x, int) for x in [first, last, step]) or step <= 0:
                    raise ExecutionError('for bounds must be integers with positive step')
                step = step if direction == '増やす' else -step
                for value in range(first, last + (1 if step > 0 else -1), step):
                    self.loop_iterations += 1
                    self.env[var] = value
                    control = self.execute_nodes(body)
                    if control == 'break':
                        break
                    if control == 'return':
                        return control
            elif kind == 'while':
                while self.expression(node[1]):
                    self.loop_iterations += 1
                    control = self.execute_nodes(node[2])
                    if control == 'break':
                        break
                    if control == 'return':
                        return control
            elif kind == 'each':
                values = self.expression(node[2])
                if not isinstance(values, IndexedArray):
                    raise ExecutionError('for-in requires an array')
                for value in values.values():
                    self.env[node[1]] = value
                    control = self.execute_nodes(node[3])
                    if control == 'break':
                        break
                    if control == 'return':
                        return control
            elif kind == 'repeat':
                for _ in range(node[1]):
                    control = self.execute_nodes(node[2])
                    if control == 'break':
                        break
                    if control == 'return':
                        return control
        return None

    def run(self, code, allow_no_output=False):
        # These are complete, constrained operations, parsed from the statement.
        stack = re.fullmatch(r'空のスタックSに(\d+)、(\d+)、(\d+)を順にpushする。1回popして捨て、(\d+)、(\d+)を順にpushする。その後popした値を表示する。', code.strip())
        queue = re.fullmatch(r'空のキューQに(\d+)、(\d+)、(\d+)を順に入れる。1回取り出して捨て、(\d+)、(\d+)を順に追加する。その後取り出した値を表示する。', code.strip())
        tail = re.fullmatch(r'空のキューQに(\d+)、(\d+)、(\d+)、(\d+)を順に入れる。2回取り出して捨てた後、(\d+)、(\d+)を順に入れる。末尾の値を削除せず表示する。', code.strip())
        if stack or queue or tail:
            match = stack or queue or tail
            nums = list(map(int, match.groups()))
            size = 4 if tail else 3
            values = nums[:size]
            if stack:
                values.pop()
            else:
                del values[:2 if tail else 1]
            values.extend(nums[size:])
            return [values[-1] if stack or tail else values[0]]
        lines = []
        for original in code.splitlines():
            text = original.strip()
            if not text or text.startswith('注:') or text in ('endfor', 'endwhile', 'endif', 'endrepeat'):
                continue
            text = re.sub(r'\s+（(?:昇順|降順|\d+行\d+列|先頭\d+要素は昇順|全要素は異なる|全要素は正かつ互いに異なる)）$', '', text)
            substring = re.fullmatch(r'if (\w+) の (\w+) 文字目からの(\d+)文字が (\w+) と一致したら (.+)', text)
            if substring:
                string, index, count, pattern, operation = substring.groups()
                text = 'if substring(%s,%s,%s) = %s then %s' % (string, index, count, pattern, operation)
            lines.append((len(original) - len(original.lstrip(' ')), text))
        if not lines:
            raise Unsupported('no executable pseudocode')
        nodes, consumed = self.parse(lines)
        if consumed != len(lines):
            raise Unsupported('unconsumed pseudocode')
        if self.execute_nodes(nodes) == 'break':
            raise ExecutionError('break outside loop')
        if not self.outputs and not allow_no_output:
            raise Unsupported('no explicit output/return value')
        return self.outputs


def execute_growth_prose(prompt, code):
    """Parse complete semantic operations that do not use the imperative DSL."""
    operation_sequence = re.fullmatch(r'((?:(?:push|pop|enq|deq)\(\d*\)(?: → )?)+)\nreturn (top|front)\(\)', code.strip())
    if operation_sequence:
        values = []
        for name, argument in re.findall(r'(push|pop|enq|deq)\((\d*)\)', operation_sequence[1]):
            if name in ('push', 'enq'):
                values.append(int(argument))
            elif values:
                values.pop(-1 if name == 'pop' else 0)
            else:
                raise ExecutionError('stack/queue underflow')
        if not values:
            raise ExecutionError('empty stack/queue output')
        return [values[-1] if operation_sequence[2] == 'top' else values[0]]
    rle = re.search(r'文字列 ([A-Z]+) を与えた', prompt)
    if rle and code == 'result ← 空文字列\n同じ文字が連続する各区間について\n  result ← result + その文字 + 区間の長さ\nendfor\nreturn result':
        groups = []
        for ch in rle[1]:
            if groups and groups[-1][0] == ch:
                groups[-1][1] += 1
            else:
                groups.append([ch, 1])
        return [''.join(ch + str(count) for ch, count in groups)]
    recurrence = re.fullmatch(r'f\(0\) = (\d+)\nf\(k\) = (\d+) × f\(k-1\) \+ (\d+) （k ≥ 1）\nreturn f\((\d+)\)', code.strip())
    if recurrence:
        value, multiplier, addend, count = map(int, recurrence.groups())
        if count > 100:
            raise ExecutionError('recurrence bound exceeded')
        for _ in range(count):
            value = multiplier * value + addend
        return [value]
    knapsack = re.fullmatch(r'品物の重さ ← (\{[^}]+\})\n品物の価値 ← (\{[^}]+\})\n容量 ← (\d+)\n全ての品物の部分集合を調べ，重さが容量以下なら価値を比較して最大値を返す。', code.strip())
    if knapsack:
        interpreter = Pseudocode()
        weights, values = [interpreter.expression(knapsack[i]).values() for i in (1, 2)]
        capacity = int(knapsack[3])
        if len(weights) != len(values) or len(weights) > 15:
            raise ExecutionError('invalid knapsack input size')
        best = 0
        for mask in range(1 << len(weights)):
            indices = [i for i in range(len(weights)) if mask & (1 << i)]
            if sum(weights[i] for i in indices) <= capacity:
                best = max(best, sum(values[i] for i in indices))
        return [best]
    return None


def normalize_text(text):
    return re.sub(r'\s+', '', unicodedata.normalize('NFKC', str(text))).strip()


def option_value(text):
    text = unicodedata.normalize('NFKC', str(text)).strip().replace('−', '-')
    text = re.sub(r'\s*(?:回|個|件)\s*$', '', text)
    if re.fullmatch(r'-?\d+(?:\.\d+)?', text):
        return float(text) if '.' in text else int(text)
    return text


def execute_question(row):
    from fe_b_semantic_models import semantic_matches
    semantic = semantic_matches(row, Pseudocode)
    if semantic is not None:
        answer = json.loads(row['answer_json'])
        if semantic['matching'] != [answer]:
            raise ExecutionError('semantic model matches %s; stored key %s' % (semantic['matching'], answer))
        return {'status': 'executed', 'answer': answer, **semantic}
    prompt = row['prompt']
    if row['id'].startswith('fe-b-original-20261122-') and not row['topic'].startswith('情報セキュリティ'):
        code = prompt.split('\n', 1)[1] if '\n' in prompt else ''
    elif row['id'].startswith(('fe-growth1-b-algo-', 'fe-original-b-', 'fe-original-v2-b-')) and '\n\n' in prompt:
        code = prompt.split('\n\n', 1)[1]
    else:
        # Earlier free-form questions require explicit proof adapters or review.
        # Do not discard natural-language input definitions to claim success.
        raise Unsupported('free-form algorithm, completion problem, or security case: independent review required')
    values = execute_growth_prose(prompt, code)
    if values is None:
        interpreter = Pseudocode()
        comparisons = '各反復で中央要素を1回比較する。' in prompt and '比較回数はどれか' in prompt
        values = interpreter.run(code, allow_no_output=comparisons)
        if comparisons:
            values = [interpreter.loop_iterations]
    if len(values) != 1:
        raise Unsupported('multiple output values need a comparison adapter')
    options = json.loads(row['options_json'])
    answer = json.loads(row['answer_json'])
    matching = [option['id'] for option in options if option_value(option['text']) == values[0]]
    if matching != [answer]:
        raise ExecutionError('computed output %s matches %s; stored key %s' % (values[0], matching, answer))
    return {'status': 'executed', 'method': 'bounded-displayed-pseudocode-v1', 'output': values[0], 'answer': answer}


def unwrap_rows(data):
    if isinstance(data, dict):
        for key in ('results', 'result', 'items', 'rows'):
            if key in data:
                return unwrap_rows(data[key])
    if isinstance(data, list):
        if data and isinstance(data[0], dict) and ('results' in data[0] or 'result' in data[0]):
            return [row for part in data for row in unwrap_rows(part)]
        return data
    raise ValueError('expected question rows or a D1 JSON envelope')


def audit(rows):
    from question_bank_similarity import duplicate_candidates
    rows = [row for row in rows if row.get('track_id') in ('exam-fe', 'exam-sg')]
    violations, reviews, execution = [], [], []
    exact, normalized, templates = defaultdict(list), defaultdict(list), defaultdict(list)
    inventory = Counter()
    for row in rows:
        ident = row['id']
        inventory[(row['track_id'], row.get('exam_section'), row.get('source_type'))] += 1
        errors = []
        try:
            options, answer = json.loads(row['options_json']), json.loads(row['answer_json'])
            if not isinstance(options, list) or len(options) < 2:
                errors.append('fewer than two answer options')
            else:
                ids = [option.get('id') for option in options]
                texts = [normalize_text(option.get('text', '')) for option in options]
                if len(set(ids)) != len(ids) or any(not key for key in ids):
                    errors.append('missing or duplicate option IDs')
                if any(not value for value in texts) or len(set(texts)) != len(texts):
                    errors.append('blank or duplicate option text')
                if not isinstance(answer, str) or ids.count(answer) != 1:
                    errors.append('answer does not identify exactly one option')
        except (TypeError, ValueError, AttributeError, KeyError):
            errors.append('invalid answer/options JSON')
        for field in ('prompt', 'explanation', 'topic', 'difficulty', 'source_reference'):
            if not str(row.get(field) or '').strip():
                errors.append('missing ' + field)
        if row.get('exam_section') not in ('A', 'B'):
            errors.append('missing A/B classification')
        if row.get('source_type') == 'official' and 'https://www.ipa.go.jp/' not in row.get('source_reference', ''):
            reviews.append({'id': ident, 'reason': 'official label needs independently checked IPA provenance'})
        exact[(row['track_id'], row['prompt'].strip())].append(ident)
        text = normalize_text(row['prompt'])
        normalized[(row['track_id'], text)].append(ident)
        # A template family is not a duplicate verdict; preserve source history.
        skeleton = re.sub(r'\d+(?:\.\d+)?', '#', text)
        templates[(row['track_id'], skeleton)].append(ident)
        if errors:
            violations.append({'id': ident, 'errors': errors})
        if row['track_id'] == 'exam-fe' and row.get('exam_section') == 'B':
            try:
                record = execute_question(row)
            except Unsupported as error:
                record = {'status': 'human_review_required', 'reason': str(error)}
                reviews.append({'id': ident, 'reason': str(error)})
            except (ExecutionError, KeyError, TypeError, ValueError) as error:
                record = {'status': 'failed', 'reason': str(error)}
                violations.append({'id': ident, 'errors': ['execution: ' + str(error)]})
            record.update({'id': ident, 'topic': row['topic'], 'content_sha256': hashlib.sha256(
                json.dumps([row['prompt'], row['options_json'], row['answer_json']], ensure_ascii=False).encode()).hexdigest()})
            execution.append(record)
    near_duplicates = []
    for track in ('exam-fe', 'exam-sg'):
        _, candidates = duplicate_candidates([row for row in rows if row['track_id'] == track], [])
        near_duplicates.extend(candidate for candidate in candidates if candidate['kind'] == 'near_duplicate')
    return {
        'schema_version': 1,
        'scope': 'actual input question rows; no remote mutation; structural pass is not semantic verification',
        'inventory': [{'track': a, 'section': b, 'source_type': c, 'count': n} for (a, b, c), n in sorted(inventory.items())],
        'total_rows': len(rows), 'violations': violations,
        'exact_duplicate_groups': [ids for ids in exact.values() if len(ids) > 1],
        'normalized_duplicate_groups': [ids for ids in normalized.values() if len(ids) > 1],
        'numeric_template_families': [ids for ids in templates.values() if len(ids) > 1],
        'near_duplicate_candidates': near_duplicates,
        'near_duplicate_scope': 'label-stripped character trigram Jaccard >= 0.82; candidates require review and do not justify deleting history',
        'fe_b_summary': dict(Counter(record['status'] for record in execution)),
        'fe_b_results': execution, 'human_review_queue': reviews,
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument('--input', '--json', dest='input', type=Path, help='Actual D1 JSON rows/envelope')
    source.add_argument('--database', '--sqlite', dest='database', type=Path, help='Read-only SQLite snapshot')
    parser.add_argument('--output', type=Path, help='JSON audit and sibling human-review CSV')
    args = parser.parse_args(argv)
    if args.input:
        rows = unwrap_rows(json.loads(args.input.read_text(encoding='utf-8')))
    else:
        connection = sqlite3.connect(args.database.resolve().as_uri() + '?mode=ro', uri=True)
        connection.row_factory = sqlite3.Row
        rows = [dict(row) for row in connection.execute("SELECT * FROM questions WHERE track_id IN ('exam-fe','exam-sg') ORDER BY id")]
        connection.close()
    report = audit(rows)
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
        with args.output.with_suffix('.human-review.csv').open('w', newline='', encoding='utf-8') as handle:
            writer = csv.DictWriter(handle, fieldnames=['id', 'reason'], lineterminator='\n')
            writer.writeheader()
            writer.writerows(report['human_review_queue'])
    summary = {key: report[key] for key in ('total_rows', 'inventory', 'fe_b_summary')}
    summary.update({
        'violation_count': len(report['violations']),
        'exact_duplicate_groups': len(report['exact_duplicate_groups']),
        'normalized_duplicate_groups': len(report['normalized_duplicate_groups']),
        'numeric_template_families': len(report['numeric_template_families']),
        'near_duplicate_candidates': len(report['near_duplicate_candidates']),
        'human_review_count': len(report['human_review_queue']),
    })
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 1 if report['violations'] else 0


if __name__ == '__main__':
    sys.exit(main())
