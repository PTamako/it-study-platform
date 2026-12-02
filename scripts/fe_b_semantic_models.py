"""Independent models for reviewed free-form FE B algorithm statements.

These are semantic simulations, not a general IPA pseudocode parser. Each model
is bound to exact prompt and option hashes, excluding the stored answer key.
Changed wording/options require review; changed answer keys still fail. Models
compare every candidate against a separate specification or compute the trace.
"""
from functools import lru_cache
import hashlib
import itertools
import json
import math
from pathlib import Path
import re
import unicodedata


def text(value):
    return unicodedata.normalize('NFKC', value).replace('−', '-').replace('－', '-')


def numbers(value):
    return [float(n) if '.' in n else int(n) for n in re.findall(r'-?\d+(?:\.\d+)?', text(value))]


def letters(value):
    return re.findall(r'[A-Z]', text(value))


def content_hash(row):
    value = [row['prompt'], json.loads(row['options_json'])]
    return hashlib.sha256(json.dumps(value, ensure_ascii=False, separators=(',', ':')).encode()).hexdigest()


@lru_cache(maxsize=1)
def contracts():
    return json.loads((Path(__file__).parent / 'data/fe-b-semantic-contracts.json').read_text(encoding='utf-8'))


def semantic_matches(row, interpreter_class):
    contract = contracts().get(row['id'])
    if not contract or content_hash(row) not in contract['content_sha256']:
        return None
    prompt = text(row['prompt'])
    options = json.loads(row['options_json'])
    model = contract['model']
    trials = 0

    def evaluate(expression, variables):
        instance = interpreter_class()
        instance.env.update(variables)
        return instance.expression(text(expression))

    def match_output(expected, convert=numbers):
        nonlocal trials
        trials = 1
        return [option['id'] for option in options if convert(option['text']) == expected]

    def candidates(check):
        selected = []
        for option in options:
            try:
                if check(text(option['text'])):
                    selected.append(option['id'])
            except (ValueError, TypeError, KeyError, IndexError, ZeroDivisionError, OverflowError, RecursionError):
                # A candidate that diverges, reads outside an array, or cannot
                # satisfy the stated domain is an incorrect option.
                continue
        return selected

    if model == 'public_2023_01':
        trials = 49
        def check(option):
            increment = 1 if re.search(r'max(?:Num)?\s*\+\s*1', option) else 0
            remainder = '余り' in option
            for limit in range(2, 51):
                actual = []
                for value in range(2, limit + increment + 1):
                    prime = True
                    for divisor in range(2, math.isqrt(value) + 1):
                        if (value % divisor == 0) if remainder else (value // divisor != 1):
                            prime = False
                            break
                    if prime:
                        actual.append(value)
                expected = [v for v in range(2, limit + 1) if all(v % d for d in range(2, v))]
                if actual != expected:
                    return False
            return True
        result = candidates(check)
    elif model == 'public_2023_02':
        procedures = {}
        if '○proc' in prompt:
            for name, body in re.findall(r'○(proc\d)\(\)\n(.*?)(?=\n○|$)', prompt, re.S):
                procedures[name] = [(a or b) for a, b in re.findall(r'"([A-Z])" を出力する|(proc\d)\(\)', body)]
        else:
            for name, body in re.findall(r'(proc\d):([^\n]+)', prompt):
                procedures[name] = [(a or b) for a, b in re.findall(r'([A-Z]) を出力|(proc\d) を呼', body)]
        output = []
        def call(name, depth=0):
            if depth > 10:
                raise ValueError('procedure recursion limit')
            for operation in procedures[name]:
                call(operation, depth + 1) if operation.startswith('proc') else output.append(operation)
        call('proc2')
        result = match_output(output, letters)
    elif model == 'public_2023_03':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        i, j = 0, len(values) - 1
        pivot = values[(i + j) // 2]
        while True:
            while values[i] < pivot:
                i += 1
            while pivot < values[j]:
                j -= 1
            if i >= j:
                break
            values[i], values[j] = values[j], values[i]
            i, j = i + 1, j - 1
        result = match_output(values)
    elif model == 'public_2023_04':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        keys = [int(v) for v in re.findall(r'add\((\d+)\)', prompt)]
        if not keys:
            keys = numbers(re.search(r'([\d、]+) を順に加えた', prompt)[1])
        offset = int(re.search(r'(?:value|v)\s*\+\s*(\d+)', prompt)[1])
        for key in keys:
            for position in (key % len(values), (key + offset) % len(values)):
                if values[position] == -1:
                    values[position] = key
                    break
        result = match_output(values)
    elif model == 'public_2023_05':
        vectors = [v for v in itertools.product(range(-2, 3), repeat=2) if any(v)]
        trials = len(vectors) ** 2
        def check(option):
            first, second = re.split(r'[,、]\s*b:', option)
            for x in vectors:
                for y in vectors:
                    expected = sum(a * b for a, b in zip(x, y)) / math.sqrt(sum(a*a for a in x) * sum(b*b for b in y))
                    if '√' in first:
                        numerator = sum(math.sqrt(a * b) for a, b in zip(x, y))
                    elif re.search(r'\[i\]2', first):
                        numerator = sum(a*a for a in x)
                    else:
                        numerator = sum(a*b for a, b in zip(x, y))
                    left, right = math.sqrt(sum(a*a for a in x)), math.sqrt(sum(b*b for b in y))
                    denominator = left * right if '×' in second else left + right if '+' in second else right
                    if not math.isclose(numerator / denominator, expected, rel_tol=1e-10, abs_tol=1e-10):
                        return False
            return True
        result = candidates(check)
    elif model == 'public_2024_01':
        trials = 6
        result = candidates(lambda option: all((x if evaluate(option, {'x': x, 'y': y, 'z': z}) else y if y > z else z) == max(x, y, z) for x, y, z in itertools.permutations([1, 2, 3])))
    elif model == 'public_2024_02':
        trials = sum(2 ** n for n in range(1, 9))
        def check(option):
            factor = 2 if '× 2' in option else 1
            reverse = 'length' in option
            for length in range(1, 9):
                for digits in itertools.product('01', repeat=length):
                    number = 0
                    for digit in reversed(digits) if reverse else digits:
                        number = number * factor + int(digit)
                    if number != int(''.join(digits), 2):
                        return False
            return True
        result = candidates(check)
    elif model == 'public_2024_03':
        trials = 12
        def check(option):
            assignments = re.findall(r'\[(u|v),(u|v)\]\s*←\s*1', option)
            for u, v in itertools.permutations(range(1, 5), 2):
                matrix = [[0] * 4 for _ in range(4)]
                values = {'u': u, 'v': v}
                for a, b in assignments:
                    matrix[values[a]-1][values[b]-1] = 1
                expected = [[int((i+1, j+1) in [(u, v), (v, u)]) for j in range(4)] for i in range(4)]
                if matrix != expected:
                    return False
            return True
        result = candidates(check)
    elif model == 'public_2024_04':
        arrays = re.findall(r'\{([\d, ]+)\}', prompt)
        a, b = numbers(arrays[0]), numbers(arrays[1])
        i = j = 0
        while i < len(a) and j < len(b):
            if a[i] <= b[j]:
                i += 1
            else:
                j += 1
        expected = len(b) - j
        result = match_output([expected], lambda value: [0] if '実行されない' in value else numbers(value))
    elif model == 'public_2024_05':
        # Six orders from the displayed example; cross-check marginal and joint
        # counts against direct probabilities, not against a stored answer.
        orders = [set('ABD'), set('AD'), set('A'), set('ABE'), set('B'), set('CE')]
        all_items = sorted(set.union(*orders))
        trials = len(all_items) * (len(all_items)-1)
        def check(option):
            swapped = bool(re.search(r'a:\s*(?:array)?K\[i\]', option))
            multiplier = len(orders) if 'ordersの要素数' in option or '全注文数' in option else len(all_items)-1 if 'otherItems' in option or '対象以外' in option else len(all_items)
            for target in all_items:
                target_count = sum(target in order for order in orders)
                for other in all_items:
                    if target == other:
                        continue
                    marginal = sum(other in order for order in orders)
                    joint = sum({target, other} <= order for order in orders)
                    k, m = (joint, marginal) if swapped else (marginal, joint)
                    if not k or not math.isclose(m * multiplier / (target_count*k), joint * len(orders)/(target_count*marginal)):
                        return False
            return True
        result = candidates(check)
    elif model == 'public_2025_01':
        trials = 40 * 21
        def check(option):
            iterations = int(re.search(r'i を 1 から (\d+) まで', option)[1])
            for n in range(1, 41):
                for m in range(n+10, n+31):
                    temp = n
                    for _ in range(iterations):
                        if temp % 4 == 0:
                            break
                        temp += 1
                    if 'tempN ずつ' in option:
                        actual = len(range(n, m+1, temp))
                    elif '4 ずつ' in option:
                        actual = len(range(temp, m+1, 4))
                    else:
                        actual = len(range(temp, m+1))
                    if actual != sum(i % 4 == 0 for i in range(n, m+1)):
                        return False
            return True
        result = candidates(check)
    elif model == 'public_2025_02':
        trials = 90
        def check(option):
            for n in range(11, 101):
                count, rest = 0, n
                while evaluate(option, {'rest': rest}):
                    count += rest // 5 + 1
                    rest -= 10
                expected = sum(1 for tens in range(n//10+1) for fives in range(n//5+1) if tens*10+fives*5 <= n)
                if count != expected:
                    return False
            return True
        result = candidates(check)
    elif model == 'public_2025_03':
        scenarios = list(itertools.product(['push', 'pop'], repeat=7))
        trials = len(scenarios)
        def check(option):
            first, second = re.split(r',\s*b:', option.replace('，', ','))
            first = first.split(':', 1)[1]
            for operations in scenarios:
                actual, position, expected = [None, 4, 3, None, None], 3, [4, 3]
                for operation in operations:
                    if operation == 'push':
                        if position <= 4:
                            slot = evaluate(first, {'stackPos': position})
                            if not 1 <= slot <= 4:
                                return False
                            actual[slot], position = 9, position + 1
                        if len(expected) < 4:
                            expected.append(9)
                    else:
                        output = None
                        if position > 1:
                            position = evaluate(second, {'stackPos': position})
                            if not 1 <= position <= 4:
                                return False
                            output, actual[position] = actual[position], None
                        wanted = expected.pop() if expected else None
                        if output != wanted:
                            return False
            return True
        result = candidates(check)
    elif model == 'public_2025_04':
        call = re.search(r'search\((\{[^}]+\}),(\{[^}]+\})\)', prompt)
        data, key = [re.findall(r'"([a-z])"', call[i]) for i in (1, 2)]
        outer_label = bool(re.search(r'for \(i[^\n]+// α', prompt))
        count, stop = 0, False
        for i in range(len(data)-len(key)+1):
            for j in range(len(key)):
                if data[i+j] == key[j]:
                    count += 1
                else:
                    stop = outer_label
                    break
            if stop:
                break
        result = match_output([count])
    elif model == 'public_2025_05':
        a, b = [numbers(re.search(pattern, prompt)[1]) for pattern in [r'予防接種を受けた +([\d |]+)', r'予防接種を受けていない +([\d |]+)']]
        total = sum(a+b)
        result = match_output([sum(a)*(a[0]+b[0])/total, sum(b)*(a[1]+b[1])/total])
    elif model == 'public_2026_01':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        trials = 1
        def check(option):
            bounds = re.search(r'(.+?) から (.+?) まで', option)
            start, end = [evaluate(part, {'len': len(values), 'n': len(values)}) for part in bounds.groups()]
            step = -1 if '減' in option else 1
            data, tail = values[:], values[-1]
            for i in range(start, end + step, step):
                if not 2 <= i <= len(data):
                    return False
                data[i-1] = data[i-2]
            data[0] = tail
            return data == values[-1:] + values[:-1]
        result = candidates(check)
    elif model == 'public_2026_02':
        trials = 256
        def check(option):
            mask = int(re.search(r'[01]{8}', option)[0], 2)
            op = 'and' if 'AND' in option or '∧' in option else 'or' if 'OR' in option and 'XOR' not in option or '∨' in option else 'xor'
            return all(((value + ((value & mask) if op == 'and' else (value | mask) if op == 'or' else (value ^ mask)) + 1) & 255) == 0 for value in range(256))
        result = candidates(check)
    elif model == 'public_2026_03':
        trials = 20
        def check(option):
            recurrence = [1, 1]
            for n in range(3, 21):
                recurrence.append(2*recurrence[-2] + recurrence[-1])
            for n in range(1, 21):
                machine = interpreter_class()
                array = machine.expression('{1,1,1}')
                machine.env.update({'data': array, 'v': array})
                for i in range(3, n+1):
                    array.set(1, array.get(2)); array.set(2, array.get(3))
                    machine.env['i'] = i
                    array.set(3, machine.expression(option))
                if array.get(3) != recurrence[n-1]:
                    return False
            return True
        result = candidates(check)
    elif model == 'public_2026_04':
        trials = 1
        def check(option):
            # Non-contiguous linked order distinguishes index increment from links.
            data, pointers = [None, 10, 30, 20, 40, None], [None, 3, 4, 2, None, None]
            first, second = re.split(r'、\s*b:', option)
            p, output = 1, []
            for i in range(1, len(data)):
                if p is None or not 1 <= p < len(data):
                    return False
                output.append(data[p])
                if (pointers[p] if 'pointerList' in first or 'next[' in first else data[p]) is None:
                    break
                p = pointers[p] if 'pointerList' in second or 'next[' in second else p+1 if '+' in second else i
            return output == [10, 20, 30, 40]
        result = candidates(check)
    elif model == 'public_2026_05':
        scenarios = list(itertools.product(['R', 'G', 'B'], repeat=4))
        trials = len(scenarios)
        def check(option):
            first, second = re.split(r'、\s*b:', option)
            for colors in scenarios:
                order = []
                for color in colors:
                    if color not in order:
                        order.append(None if '未定義' in first else color)
                output = [[int((entry in colors) if '存在' in second else color == entry) for entry in order] for color in colors]
                unique = list(dict.fromkeys(colors))
                expected = [[int(color == entry) for entry in unique] for color in colors]
                if output != expected:
                    return False
            return True
        result = candidates(check)
    else:
        result, trials = other_models(model, prompt, options, evaluate, interpreter_class)
    return {'matching': result, 'method': 'content-bound-independent-semantic-model-v1', 'model': model,
            'scenarios': trials, 'scope': 'displayed input or bounded candidate counterexamples; not a general formal proof'}


def other_models(model, prompt, options, evaluate, interpreter_class):
    """Original exercises and 2022 sample statements."""
    def output(expected, convert=numbers):
        return [option['id'] for option in options if convert(option['text']) == expected], 1

    def candidates(check, scenarios):
        selected = []
        for option in options:
            try:
                if check(text(option['text'])):
                    selected.append(option['id'])
            except (ValueError, TypeError, KeyError, IndexError, ZeroDivisionError, OverflowError, RecursionError):
                continue
        return selected, scenarios

    if model == 'original_002':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        target = int(re.search(r'二分探索で (\d+) を探す', prompt)[1])
        low, high, count = 0, len(values)-1, 0
        while low <= high:
            middle = (low+high)//2
            count += 1
            if values[middle] == target:
                break
            if values[middle] < target:
                low = middle+1
            else:
                high = middle-1
        return output([count])
    if model == 'original_003':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        count = 0
        for i in range(len(values)-1):
            j = min(range(i, len(values)), key=lambda k: values[k])
            if values[i] != values[j]:
                values[i], values[j] = values[j], values[i]
                count += 1
        return output([count])
    if model == 'original_004':
        n = int(re.search(r'f\((\d+)\) を呼び出す', prompt)[1])
        def factorial(value):
            return 1 if value <= 1 else value*factorial(value-1)
        return output([factorial(n)])
    if model == 'original_005':
        n = int(re.search(r'再帰関数 f\((\d+)\)', prompt)[1])
        values = [1, 1]
        while len(values) < n:
            values.append(values[-1]+values[-2])
        return output([values[n-1]])
    if model in ('original_006', 'original_007'):
        source = prompt.splitlines()[1] if model == 'original_006' else prompt.splitlines()[0]
        values, last = [], None
        for operation, arg in re.findall(r'(push|pop|enqueue|dequeue)\((\d*)\)', source):
            if arg:
                values.append(int(arg))
            else:
                last = values.pop(-1 if operation == 'pop' else 0) if values else None
        return output([last])
    if model == 'original_008':
        size = int(re.search(r'大きさ(\d+)のハッシュ表', prompt)[1])
        keys = numbers(re.search(r'キー([\d,]+)を順に', prompt)[1])
        target = int(re.search(r'とき,(\d+)は添字', prompt)[1])
        table = [None]*size
        for key in keys:
            position = key % size
            while table[position] is not None:
                position = (position+1) % size
            table[position] = key
        return output([table.index(target)])
    if model == 'original_009':
        graph = {name: children.split(',') for name, children in re.findall(r'([A-Z])の隣接頂点は([A-Z](?:,[A-Z](?!の))*)', prompt)}
        queue, visited = ['A'], []
        while queue:
            current = queue.pop(0)
            if current not in visited:
                visited.append(current)
                queue.extend(graph.get(current, []))
        return output(visited, letters)
    if model == 'original_010':
        match = re.search(r'根は(\d+),左の子(\d+)\(子は(\d+)と(\d+)\),右の子(\d+)', prompt)
        root, left, a, b, right = map(int, match.groups())
        tree = {root: [left, right], left: [a, b]}
        def walk(node):
            children = tree.get(node, [None, None])
            return (walk(children[0]) if children[0] else []) + [node] + (walk(children[1]) if children[1] else [])
        return output(walk(root))
    if model == 'original_011':
        first, second, target = map(int, re.search(r'(\d+)円玉と(\d+)円玉を何枚でも使って(\d+)円', prompt).groups())
        count = sum(first*a+second*b == target for a in range(target//first+1) for b in range(target//second+1))
        return output([count])
    if model == 'original_012':
        # The iteration domain is the triangle 1 <= j <= i <= n. The exact
        # arithmetic-series polynomial is n(n+1)/2, hence degree two.
        counts = [sum(range(1, n+1)) for n in range(1, 11)]
        second_differences = [counts[i+2]-2*counts[i+1]+counts[i] for i in range(len(counts)-2)]
        if set(second_differences) != {1}:
            raise ValueError('triangle polynomial verification failed')
        return [option['id'] for option in options if text(option['text']) == 'O(n2)'], 10
    if model == 'original_013':
        a, b = re.findall(r'[01]{8}', prompt)
        return output(format(int(a, 2)^int(b, 2), '08b'), lambda value: value)
    if model == 'original_014':
        string, pattern = re.findall(r'"([a-z]+)"', prompt)
        return output([sum(string[i:i+len(pattern)] == pattern for i in range(len(string)-len(pattern)+1))])
    if model == 'original_015':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        target = int(re.search(r'和が(\d+)', prompt)[1])
        left, right = 0, len(values)-1
        while left < right:
            total = values[left]+values[right]
            if total == target:
                break
            if total < target:
                left += 1
            else:
                right -= 1
        return output([values[left], values[right]])
    if model == 'sample_april_001':
        return candidates(lambda option: all((100 if age <= 3 else 300 if evaluate(option, {'age': age}) else 500) == (100 if age < 4 else 300 if age < 10 else 500) for age in range(121)), 121)
    if model == 'sample_april_002':
        values = numbers(re.search(r'\{([^}]+)\}', prompt)[1])
        def check(option):
            expression, assignment = option.split(';')
            expression = expression.split('=', 1)[1]
            array = values[:]
            for left in range(1, len(values)//2+1):
                right = evaluate(expression, {'n': len(values), 'left': left})
                if not 1 <= right <= len(values):
                    return False
                temporary = array[right-1]
                array[right-1] = array[left-1]
                array[(left if '[left]' in assignment else right)-1] = temporary
            return array == values[::-1]
        return candidates(check, 1)
    if model == 'sample_april_003':
        def check(option):
            for length in range(4):
                nodes = {i: i+1 if i+1 < length else None for i in range(length)}
                nodes['new'] = None
                head = 0 if length else None
                predicate = head is not None if '未定義でない' in option else head is None
                if predicate:
                    head = 'new'
                else:
                    current = head
                    if current is None:
                        return False
                    while nodes[current] is not None:
                        current = nodes[current]
                    nodes[current] = None if 'b=curr.next' in option else 'new' if 'b=curr' in option else head
                actual, seen = [], set()
                while head is not None:
                    if head in seen:
                        return False
                    seen.add(head); actual.append(head); head = nodes[head]
                if actual != list(range(length))+['new']:
                    return False
            return True
        return candidates(check, 4)
    if model == 'sample_april_004':
        triples = [(int(a), int(b), int(c)) for a, b, c in re.findall(r'\((\d+),(\d+)\)=(\d+)', prompt)]
        triples.sort()
        expected = [list(group) for group in zip(*triples)]
        return output(expected, lambda value: [numbers(part) for part in re.findall(r'\{([^}]+)\}', value)])
    if model == 'sample_april_005':
        corpora = [
            [''.join(chars) for size in range(1, 4) for chars in itertools.product('abc', repeat=size)],
            ['aaaba', 'ba', 'abb', 'a', 'abba', 'bbb', 'ccba'],
            ['acac', 'bacc', 'ababa', 'cc', 'bbc', 'abc', 'c'],
        ]
        cases = []
        for corpus in corpora:
            for c1, c2 in itertools.product('abc', repeat=2):
                denominator = sum(sum(ch == c1 for ch in word[:-1]) for word in corpus)
                if not denominator:
                    continue
                pair = sum(sum(word[i:i+2] == c1+c2 for i in range(len(word)-1)) for word in corpus)
                cases.append(({
                    'pair': pair,
                    'f1': sum(word.count(c1) for word in corpus),
                    'f2': sum(word.count(c2) for word in corpus),
                    'e1': sum(word.endswith(c1) for word in corpus),
                    'e2': sum(word.endswith(c2) for word in corpus),
                }, pair / denominator))
        def check(option):
            converted = option.replace('freq(c1+c2)', 'pair').replace('freq(c1)', 'f1').replace('freq(c2)', 'f2').replace('freqE(c1)', 'e1').replace('freqE(c2)', 'e2')
            return all(math.isclose(evaluate(converted, variables), expected) for variables, expected in cases)
        return candidates(check, len(cases))
    if model == 'sample_001':
        machine = interpreter_class()
        code = prompt.splitlines()[1:]
        for line in code[:-1]:
            machine.statements(line[3:] if line.startswith('整数 ') else line)
        names = re.search(r'print\((.+)\)', code[-1])[1].split(',')
        return output([machine.expression(name) for name in names])
    if model == 'sample_002':
        def check(option):
            conditions = option.split('/')
            for n in range(1, 61):
                returned = None
                for index, condition in enumerate(conditions):
                    divisors = numbers(condition)
                    if all(n % d == 0 for d in divisors):
                        returned = index
                        break
                expected = 0 if n%15 == 0 else 1 if n%3 == 0 else 2 if n%5 == 0 else None
                if returned != expected:
                    return False
            return True
        return candidates(check, 60)
    if model == 'sample_003':
        values = numbers(re.search(r'in=\{([^}]+)\}', prompt)[1])
        index = int(re.search(r'out\[(\d+)\] は', prompt)[1])
        out = [values[0]]
        for value in values[1:]:
            out.append(out[-1]+value)
        return output([out[index-1]])
    if model == 'sample_004':
        def check(option):
            loop = 'a=while' in option
            condition = re.search(r'b=(.+?),c=', option)[1]
            for first in range(1, 17):
                for second in range(1, 17):
                    x, y = first, second
                    steps = 0
                    while x != y:
                        if steps >= (100 if loop else 1):
                            break
                        steps += 1
                        if evaluate(condition, {'x': x, 'y': y}):
                            x -= y
                        else:
                            y -= x
                    if x != math.gcd(first, second) or y != x:
                        return False
            return True
        return candidates(check, 256)
    if model == 'sample_005':
        return candidates(lambda option: all(math.isclose(evaluate(option, {'x': x, 'y': y}), math.hypot(x, y), abs_tol=1e-9) for x, y in itertools.product(range(1, 5), repeat=2)), 16)
    if model == 'sample_006':
        def check(option):
            for byte in range(256):
                machine = interpreter_class(); machine.env.update({'r': 0, 'rbyte': byte})
                for _ in range(8):
                    machine.statements(option)
                    machine.env['r'] &= 255; machine.env['rbyte'] &= 255
                if machine.env['r'] != int(format(byte, '08b')[::-1], 2):
                    return False
            return True
        return candidates(check, 256)
    if model == 'sample_007':
        def check(option):
            # Substitute only a strictly decreasing recursive call. A call with
            # n or 1 while n=1 never reaches the specified n=0 base case.
            if 'factorial(n)' in option or 'factorial(1)' in option:
                return False
            values = [1]
            for n in range(1, 9):
                expression = option.replace('factorial(n-1)', 'previous')
                values.append(evaluate(expression, {'n': n, 'previous': values[-1]}))
                if values[-1] != math.factorial(n):
                    return False
            return True
        return candidates(check, 8)
    if model == 'sample_008':
        queue, sequence = [], 0
        for batch, deletes in [(['A1', 'B2', 'C2', 'D3'], 2), (['D3', 'B2'], 2), (['C2', 'A1'], 0)]:
            for item in batch:
                queue.append((int(item[1]), sequence, item[0])); sequence += 1
            queue.sort()
            del queue[:deletes]
        return output([x[2] for x in sorted(queue)], letters)
    if model == 'sample_009':
        root = int(re.search(r'根(\d+)', prompt)[1])
        first = list(map(int, re.search(r'根\d+,子(\d+)・(\d+)', prompt).groups()))
        tree = {root: first}
        for parent, left, right in re.findall(r'(\d+)の子(\d+)・(\d+)', prompt):
            tree[int(parent)] = [int(left), int(right)]
        for parent, left in re.findall(r'(\d+)の左子(\d+)', prompt):
            tree[int(parent)] = [int(left), None]
        def walk(node):
            a, b = tree.get(node, (None, None))
            return (walk(a) if a else [])+[node]+(walk(b) if b else [])
        return output(walk(root))
    if model == 'sample_010':
        def check(option):
            # Exercise removal from middle and tail; head remains reachable.
            for target in (2, 3):
                links = {0: 1, 1: 2, 2: 3, 3: None}
                values = {'listHead': 0, 'prev': target-1}
                parts = option.split('.')
                current = values[parts[0]]
                for part in parts[1:]:
                    if part != 'next' or current is None:
                        return False
                    current = links[current]
                links[target-1] = current
                output_values, current, seen = [], 0, set()
                while current is not None:
                    if current in seen:
                        return False
                    seen.add(current); output_values.append(current); current = links[current]
                if output_values != [v for v in range(4) if v != target]:
                    return False
            return True
        return candidates(check, 2)
    if model == 'sample_011':
        def check(option):
            data = numbers(option); bins = [None]*len(data)
            for value in data:
                if not 1 <= value <= len(data):
                    return False
                bins[value-1] = value
            return bins == list(range(1, len(data)+1))
        return candidates(check, 1)
    if model == 'sample_012':
        def check(option):
            strings = list(itertools.product('ab', repeat=4))
            for first in strings:
                for second in strings:
                    machine = interpreter_class()
                    a = machine.expression(json.dumps(list(first)).replace('[', '{').replace(']', '}'))
                    b = machine.expression(json.dumps(list(second)).replace('[', '{').replace(']', '}'))
                    machine.env.update({'s1': a, 's2': b, 'cnt': 0})
                    for i in range(1, len(first)+1):
                        machine.env['i'] = i
                        if machine.expression(option):
                            machine.env['cnt'] += 1
                    if machine.env['cnt'] != sum(a == b for a, b in zip(first, second)):
                        return False
            return True
        return candidates(check, 256)
    if model == 'sample_013':
        def loops(data, target):
            low, high, seen = 0, len(data)-1, set()
            while low <= high:
                if (low, high) in seen:
                    return True
                seen.add((low, high)); middle = (low+high)//2
                if data[middle] == target:
                    return False
                if data[middle] < target:
                    low = middle
                else:
                    high = middle
            return False
        def check(option):
            if '1要素' in option:
                return loops([1], 1)
            if '先頭' in option:
                return loops([1, 2], 1)
            if '末尾' in option:
                return loops([1, 2], 2)
            # Merely containing -1 is insufficient: this legal counterexample
            # terminates successfully, so this option does not imply looping.
            return loops([-1], -1)
        return candidates(check, 4)
    if model == 'sample_014':
        probabilities = numbers(re.search(r'p=\{([^}]+)\}', prompt)[1])
        values = [i/10 for i in range(1, 11)]
        return output([values[math.ceil(p*9)] for p in probabilities])
    if model == 'sample_015':
        arrays = re.findall(r'\{([^}]+)\}', prompt)
        return output([min(numbers(part)) for part in arrays])
    if model == 'sample_016':
        def check(option):
            expression = option.replace('^', '**')
            for i in range(1, 4):
                divisor = evaluate(expression, {'i': i})
                for point in range(4096):
                    # Exhaustive two 6-bit chunks distinguish every candidate.
                    low = point % divisor
                    rest = point // divisor
                    if low != (point & 63) or rest != (point >> 6):
                        return False
            return True
        return candidates(check, 4096*3)
    raise ValueError('unimplemented semantic model: ' + model)
