"""Independent calculations for reviewed numeric items in the 2026-12-02 batch.

Input numbers were read from each question by a second AI review. Exact prompt
and choice hashes bind these models to that review (never the answer key).
These bounded checks do not certify the other conceptual questions or claim
human review. Every offered answer is compared with the computed result.
"""
from collections import Counter
from fractions import Fraction
import hashlib
import ipaddress
import json
import math
from pathlib import Path
import re
import sqlite3
import statistics
import unicodedata


def content_hash(row):
    return hashlib.sha256(json.dumps([row['prompt'], row['options']], ensure_ascii=False, sort_keys=True, separators=(',', ':')).encode()).hexdigest()


def numbers(value):
    value = unicodedata.normalize('NFKC', value).replace('−', '-')
    return [float(token) for token in re.findall(r'-?\d+(?:\.\d+)?', value)]


def key(domain, number):
    return 'fe-ai-20261202-%s-%03d' % (domain, number)


def models():
    return {
        key('foundations', 6): ('scalar', lambda: 3*4, 'Cartesian product of 3 languages and 4 independent notification modes'),
        key('foundations', 10): ('numbers', lambda: [(2**8-1)/16, 1/16], '8-bit unsigned range scaled by 1/16'),
        key('foundations', 13): ('scalar', lambda: -3 >> 1, 'Arithmetic right shift with sign extension'),
        key('foundations', 15): ('scalar', lambda: (3-1)//2, 'Disjoint Hamming balls: largest integer t with 2t < 3'),
        key('foundations', 16): ('scalar', lambda: (8-1).bit_length(), 'Minimum fixed width for eight distinct symbols'),
        key('foundations', 21): ('fraction', lambda: Fraction(9, 9+99), 'True alerts divided by all alerts'),
        key('foundations', 22): ('scalar', lambda: 1*Fraction(8,10)+11*Fraction(2,10), 'Expected duration across mutually exclusive weighted paths'),
        key('foundations', 23): ('scalar', lambda: statistics.median([10,11,12,13,500]), 'Median of the five displayed timings'),
        key('foundations', 25): ('fraction', lambda: Fraction(1,2)*Fraction(3,4)/(Fraction(1,2)*Fraction(1,4)+Fraction(1,2)*Fraction(3,4)), 'Bayes posterior of box B after observing red'),
        key('foundations', 26): ('scalar', lambda: 2**20*8/10**6, 'Binary MiB to decimal bit rate, with byte-bit conversion'),
        key('foundations', 27): ('scalar', lambda: len({n%3 for n in range(30)}), 'Reachable distinct residues for count modulo three'),
        key('foundations', 29): ('scalar', lambda: 50-(30+25-10), 'Inclusion-exclusion and complement in 50-person universe'),
        key('foundations', 30): ('scalar', lambda: (16-1).bit_length(), 'Binary decision-tree lower bound'),
        key('foundations', 35): ('numbers', coin_counts, 'Greedy simulation versus exact dynamic-programming coin optimum'),
        key('foundations', 66): ('text', lambda: str(ipaddress.ip_network('192.0.2.130/26', strict=False).network_address), 'CIDR network boundary using address arithmetic'),
        key('foundations', 67): ('text', longest_prefix, 'Enumerate matching routes and maximize prefix length'),
        key('foundations', 72): ('scalar', lambda: ipaddress.IPv6Address('::').max_prefixlen, 'IPv6 address type bit length'),
        key('foundations', 99): ('numbers', lambda: [100*.1, 100*.1/8], 'Bandwidth-delay product and bit-to-byte conversion'),
        key('tech', 1): ('numbers', sql_counts, 'Execute actual COUNT(*) and COUNT(nullable column) on supplied three values'),
        key('tech', 28): ('scalar', sql_cross_join, 'Execute three-by-two Cartesian product'),
        key('tech', 33): ('scalar', lambda: (4*1024-1).bit_length(), 'Address bits needed for all byte offsets in a 4-KiB page'),
        key('tech', 35): ('text', lru_victim, 'Execute LRU references A B C A D with three frames'),
        key('tech', 36): ('scalar', lambda: 8-5, 'Allocated fixed block minus requested bytes'),
        key('tech', 49): ('scalar', lambda: 1/Fraction(1,2), 'Sequential fraction bounds infinite parallel speedup'),
        key('tech', 50): ('numbers', lambda: [max(2,5,3), 1], 'Independent pipeline steady-state interval per completed item'),
        key('tech', 56): ('hexbytes', lambda: list((0x12345678).to_bytes(4, 'little')), 'Serialize the stated word as little-endian bytes'),
        key('tech', 66): ('scalar', lambda: min(4,6), 'Whole-content mirror must fit the smaller drive'),
        key('tech', 68): ('scalar', lambda: Fraction(4,16), 'Equal quantization intervals across the stated voltage range'),
        key('tech', 86): ('scalar', lambda: 40*30*(4*8)//8, 'Four 8-bit components for each of 40 by 30 pixels'),
        key('tech', 87): ('scalar', lambda: Fraction(1,4)*200+Fraction(3,4)*100, 'Displayed linear alpha-compositing rule'),
        key('tech', 90): ('scalar', lambda: 300/150, 'Print dimensions vary inversely with density at fixed pixel counts'),
        key('tech', 91): ('scalar', lambda: 10/2, 'Buffered bits divided by consumption bits per second'),
        key('tech', 100): ('scalar', lambda: len([(a,b) for a in [False,True] for b in [False,True]]), 'Enumerate all two-condition decision-table combinations'),
        key('projects', 5): ('scalar', lambda: max(4+5, max(4,6)+2), 'Earliest completion of both dependent paths with no resource constraints'),
        key('projects', 6): ('progress', lambda: (Fraction(80,100) < 1, Fraction(80,90) > 1), 'Compare independently computed SPI and CPI to one'),
        key('projects', 8): ('scalar', lambda: Fraction(3+4*6+15,6), 'Apply the stated three-point weighted estimate'),
        key('projects', 9): ('numbers', lambda: [9+2, max(12,9+2)], 'Recompute the delayed parallel path and unchanged project finish'),
        key('projects', 11): ('scalar', lambda: min(6,Fraction(10,2)), 'Compare permitted one-day reductions on the unique critical path'),
        key('projects', 29): ('scalar', lambda: (Fraction(100-5)-Fraction(19,10))/(100-5)*100, 'Agreed SLA denominator excludes planned outage'),
        key('projects', 30): ('scalar', lambda: 2000000*(1-Fraction(999,1000))-1800, 'Remaining error budget with exact rational arithmetic'),
        key('projects', 38): ('recovery', lambda: ((11*60+10)-(10*60) <= 90, (10*60)-(9*60+50) <= 10), 'Compare measured recovery duration and data-loss window separately'),
        key('management', 13): ('scalar', lambda: Fraction(120-100,100)/Fraction(1000-900,1000), 'Demand elasticity with expressly stated pre-change denominators'),
        key('management', 38): ('scalar', lambda: Fraction(480)/(1-Fraction(60,100)), 'Zero-profit sales from contribution margin ratio'),
        key('management', 39): ('scalar', lambda: Fraction(240000+120000,3000-1800), 'Units needed for fixed cost plus target profit'),
        key('management', 40): ('numbers', lambda: [1, max(Fraction(900,3),Fraction(700,2))], 'Compare contribution per constrained machine minute'),
        key('management', 41): ('scalar', lambda: abs(60-80), 'Incremental completion loss excluding sunk cost'),
        key('management', 42): ('scalar', lambda: Fraction(110)/(1+Fraction(10,100))-100, 'Discount the single future receipt then subtract initial cost'),
        key('management', 43): ('scalar', payback, 'Accumulate annual totals and interpolate only the recovery year'),
        key('management', 44): ('scalar', lambda: Fraction(500-320,600)*100, 'Stated annual-profit ROI definition'),
        key('management', 45): ('scalar', lambda: Fraction(80,Fraction(900+1100,2))*100, 'Return on average opening/closing assets'),
        key('management', 47): ('scalar', lambda: Fraction(600,400)*100, 'Current assets divided by current liabilities'),
        key('management', 48): ('scalar', lambda: Fraction(960,Fraction(200+280,2)), 'Cost of goods divided by mean inventory'),
        key('management', 49): ('scalar', lambda: 120-Fraction(120-0,5)*3, 'Straight-line remaining book value after three years'),
        key('management', 51): ('scalar', lambda: Fraction(4,10)*300+Fraction(6,10)*50, 'Expected profit from mutually exclusive outcomes, exceeds certain 140'),
        key('management', 52): ('scalar', lambda: max(min(200,-80),min(90,30)), 'Maximize the worst of the two scenario profits'),
        key('management', 53): ('scalar', lambda: Fraction(100*20+160*30,20+30), 'Weighted procurement unit cost'),
        key('management', 56): ('linear_constraint', lambda: (3,2,120), 'Check material feasibility against all nonnegative integer pairs through 80'),
        key('management', 57): ('scalar', lambda: Fraction(18,12*2), 'Average arrivals divided by combined service capacity'),
    }


def coin_counts():
    coins, target = [1,3,4], 6
    remaining, greedy = target, 0
    for coin in reversed(coins):
        greedy += remaining//coin
        remaining %= coin
    best = [0]+[math.inf]*target
    for amount in range(1, target+1):
        best[amount] = min(best[amount-coin]+1 for coin in coins if coin <= amount)
    return [greedy, best[target]]


def longest_prefix():
    target = ipaddress.ip_address('10.2.3.8')
    routes = [ipaddress.ip_network(v) for v in ['10.0.0.0/8','10.2.0.0/16','10.2.3.0/24']]
    return str(max((route for route in routes if target in route), key=lambda route: route.prefixlen))


def payback():
    remaining = 240
    for year, cash in enumerate([80,100,120]):
        if cash >= remaining:
            return year+Fraction(remaining,cash)
        remaining -= cash
    raise AssertionError('not recovered within supplied cash-flow horizon')


def sql_counts():
    db = sqlite3.connect(':memory:')
    db.executescript('CREATE TABLE training(score); INSERT INTO training VALUES(80),(NULL),(0);')
    result = list(db.execute('SELECT COUNT(*), COUNT(score) FROM training').fetchone())
    db.close()
    return result


def sql_cross_join():
    db = sqlite3.connect(':memory:')
    result = db.execute('SELECT COUNT(*) FROM (SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3) CROSS JOIN (SELECT 1 UNION ALL SELECT 2)').fetchone()[0]
    db.close()
    return result


def lru_victim():
    frames = []
    victim = None
    for page in ['A','B','C','A','D']:
        if page in frames:
            frames.remove(page)
        elif len(frames) == 3:
            victim = frames.pop(0)
        frames.append(page)
    return victim


def match_result(value, mode, expected):
    value = unicodedata.normalize('NFKC', value).replace('−','-')
    if mode == 'progress':
        return ('下回' in value, '良い' in value) == expected
    if mode == 'recovery':
        statements = {
            'RPOだけを満たし、RTOは満たさない。': (False,True),
            'RTOもRPOも満たす。': (True,True),
            'RTOだけを満たし、RPOは満たさない。': (True,False),
            'RTOもRPOも満たさない。': (False,False),
        }
        return statements.get(value) == expected
    if mode == 'linear_constraint':
        from audit_question_bank import Pseudocode
        expression = re.sub(r'(\d)([xy])', r'\1*\2', value)
        machine = Pseudocode()
        for x in range(81):
            for y in range(81):
                machine.steps = 0
                machine.env.update({'x':x,'y':y})
                if machine.expression(expression) != (expected[0]*x+expected[1]*y <= expected[2]):
                    return False
        return True
    if mode == 'text':
        return value == str(expected)
    if mode == 'hexbytes':
        try:
            return [int(token, 16) for token in re.findall(r'[0-9A-Fa-f]{2}', value)] == expected
        except ValueError:
            return False
    if mode == 'fraction':
        try:
            return Fraction(value) == expected
        except ValueError:
            return False
    parsed = numbers(value)
    expected = [expected] if mode == 'scalar' else expected
    return len(parsed) == len(expected) and all(math.isclose(actual, float(wanted), rel_tol=1e-12, abs_tol=1e-12) for actual, wanted in zip(parsed, expected))


def verify(rows, enforce_contracts=True):
    contracts = json.loads((Path(__file__).parent/'data/fe-original-20261202-proof-contracts.json').read_text()) if enforce_contracts else {}
    by_id = {row['id']: row for row in rows}
    reports = []
    for ident, (mode, calculate, description) in models().items():
        row = by_id[ident]
        digest = content_hash(row)
        if enforce_contracts and contracts.get(ident) != digest:
            raise AssertionError(ident + ': numeric proof requires renewed content review')
        expected = calculate()
        matching = [option for option, value in row['options'].items() if match_result(value, mode, expected)]
        if matching != [row['answer']]:
            raise AssertionError('%s: independently computed %s matches %s, key is %s' % (ident, expected, matching, row['answer']))
        reports.append({'id': ident, 'method': description, 'computed': str(expected), 'matching_option': matching[0], 'content_sha256': digest, 'status': 'bounded_independent_calculation_passed'})
    return reports
