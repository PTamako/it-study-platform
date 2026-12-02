#!/usr/bin/env python3
"""Independent, executable checks for the computable parts of the FE tech batch.

This does not label conceptual questions as automatically proved. The independent
AI review of all 130 items is recorded separately in docs; human review remains
a distinct process. Only synthetic fixtures are used here.
"""
from __future__ import annotations

import json
import math
from collections import Counter, OrderedDict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import sqlite3
import tempfile
import threading
import unicodedata

from fe_original_numeric_proofs import content_hash

ROOT = Path(__file__).resolve().parents[1]
QUESTIONS = json.loads((ROOT / "scripts/data/fe-original-20261202-tech.json").read_text())
CONTRACTS = json.loads((ROOT / "scripts/data/fe-original-20261202-proof-contracts.json").read_text())
EVIDENCE = []


def verify(number, actual, expected, answer_text, method):
    row = QUESTIONS[number - 1]
    assert row["id"] == f"fe-ai-20261202-tech-{number:03d}"
    assert CONTRACTS.get(row["id"]) == content_hash(row), row["id"] + ": execution fixture requires renewed content review"
    assert actual == expected, (row["id"], actual, expected)
    assert row["options"][row["answer"]] == answer_text, row["id"]
    EVIDENCE.append({"id": row["id"], "method": method, "result": "passed", "observed": actual, "content_sha256": content_hash(row)})


db = sqlite3.connect(":memory:", isolation_level=None)
db.execute("PRAGMA foreign_keys=ON")
db.executescript("""
CREATE TABLE training(score INTEGER);
INSERT INTO training VALUES (80),(NULL),(0);
CREATE TABLE customer(id INTEGER PRIMARY KEY);
INSERT INTO customer VALUES (1),(2),(3);
CREATE TABLE orders(id INTEGER PRIMARY KEY, customer_id INTEGER, month INTEGER);
INSERT INTO orders VALUES (1,1,12),(2,1,12),(3,2,11);
CREATE TABLE sales(store TEXT, amount INTEGER NOT NULL, returned INTEGER NOT NULL);
INSERT INTO sales VALUES ('A',90000,0),('A',30000,0),('A',50000,1),('B',70000,0);
CREATE TABLE attendance(status TEXT NOT NULL);
INSERT INTO attendance VALUES ('出席'),('欠席'),('欠席'),('未入力');
CREATE TABLE result(id INTEGER PRIMARY KEY, score INTEGER NOT NULL);
INSERT INTO result VALUES (2,90),(1,90),(3,70);
""")
verify(1, list(db.execute("SELECT COUNT(*),COUNT(score) FROM training").fetchone()),
       [3, 2], "3、2", "SQLite COUNT over 80, NULL and 0")
joined = db.execute("SELECT c.id,o.id FROM customer c LEFT JOIN orders o ON c.id=o.customer_id AND o.month=12 ORDER BY c.id,o.id").fetchall()
wrong_where = db.execute("SELECT c.id FROM customer c LEFT JOIN orders o ON c.id=o.customer_id WHERE o.month=12").fetchall()
verify(2, [sorted({x[0] for x in joined}), sorted({x[0] for x in wrong_where})],
       [[1, 2, 3], [1]], "顧客ID一致と共にON句へ置く", "SQLite ON versus WHERE with customers lacking current-month orders")
verify(3, [db.execute("SELECT 2 NOT IN (1,NULL)").fetchone()[0], len(db.execute("SELECT 2 WHERE 2 NOT IN (1,NULL)").fetchall())],
       [None, 0], "条件がUNKNOWNとなり行は選択されない", "SQLite NULL three-valued logic")
verify(4, db.execute("SELECT store,SUM(amount) FROM sales WHERE returned=0 GROUP BY store HAVING SUM(amount)>=100000").fetchall(),
       [("A", 120000)], "返品除外をWHERE、SUM金額の条件をHAVINGに置く", "SQLite pre-aggregation and post-aggregation predicates")
verify(5, [len(db.execute("SELECT 1 UNION ALL SELECT 1").fetchall()), len(db.execute("SELECT 1 UNION SELECT 1").fetchall())],
       [2, 1], "UNION ALL", "SQLite multiset versus duplicate elimination")
verify(6, db.execute("SELECT SUM(CASE WHEN status='出席' THEN 1 ELSE 0 END) FROM attendance").fetchone()[0],
       1, "SUM(CASE WHEN status='出席' THEN 1 ELSE 0 END)", "SQLite attendance conditional aggregate; complement gives 3")
verify(7, [x[0] for x in db.execute("SELECT id FROM result ORDER BY score DESC,id ASC")],
       [1, 2, 3], "score DESC, id ASC", "SQLite explicit tie-breaker on equal scores")
verify(8, [x[0] for x in db.execute("SELECT c.id FROM customer c WHERE EXISTS(SELECT 1 FROM orders o WHERE o.customer_id=c.id) ORDER BY c.id")],
       [1, 2], "顧客表に対して注文の存在をEXISTSで調べる", "SQLite correlated EXISTS with multiple orders for one customer")
verify(9, [x[0] for x in db.execute("SELECT id FROM result WHERE score=(SELECT MAX(score) FROM result) ORDER BY id")],
       [1, 2], "score = (SELECT MAX(score) FROM result)", "SQLite MAX equality preserves both top-score ties")
db.execute("CREATE TABLE reservation(room INTEGER NOT NULL,start INTEGER NOT NULL,UNIQUE(room,start))")
db.executemany("INSERT INTO reservation VALUES (?,?)", [(1, 10), (1, 11), (2, 10)])
duplicate_rejected = False
try:
    db.execute("INSERT INTO reservation VALUES (1,10)")
except sqlite3.IntegrityError:
    duplicate_rejected = True
verify(10, [db.execute("SELECT COUNT(*) FROM reservation").fetchone()[0], duplicate_rejected],
       [3, True], "UNIQUE(room_id, start_at)", "SQLite composite unique accepts either-column difference and rejects identical pair")
db.execute("CREATE TABLE enrollment(student INTEGER,course INTEGER,PRIMARY KEY(student,course))")
db.executemany("INSERT INTO enrollment VALUES (?,?)", [(1, 10), (1, 20), (2, 10)])
duplicate_rejected = False
try:
    db.execute("INSERT INTO enrollment VALUES (1,10)")
except sqlite3.IntegrityError:
    duplicate_rejected = True
verify(12, [db.execute("SELECT COUNT(*) FROM enrollment").fetchone()[0], duplicate_rejected],
       [3, True], "履修(学生ID,講座ID)を作り、この組を主キーにする", "SQLite many-to-many pair uniqueness")

with tempfile.TemporaryDirectory(prefix="fe-stock-check-") as directory:
    stock_path = str(Path(directory) / "stock.sqlite")
    connection = sqlite3.connect(stock_path)
    connection.execute("CREATE TABLE stock(id INTEGER PRIMARY KEY, qty INTEGER NOT NULL)")
    connection.execute("INSERT INTO stock VALUES (1,1)")
    connection.commit()
    connection.close()
    barrier = threading.Barrier(2)

    def purchase(_):
        connection = sqlite3.connect(stock_path, timeout=10, isolation_level=None)
        try:
            barrier.wait(timeout=10)
            return connection.execute("UPDATE stock SET qty=qty-1 WHERE id=? AND qty>=1", (1,)).rowcount
        finally:
            connection.close()

    with ThreadPoolExecutor(max_workers=2) as pool:
        affected = sorted(pool.map(purchase, range(2)))
    connection = sqlite3.connect(stock_path)
    quantity = connection.execute("SELECT qty FROM stock WHERE id=1").fetchone()[0]
    connection.close()
    verify(14, [affected, quantity], [[0, 1], 0],
           "UPDATE stock SET qty=qty-1 WHERE id=? AND qty>=1 を実行し更新1行なら成立とする",
           "Two concurrent SQLite connections, barrier before atomic conditional decrement")

verify(15, [db.execute("SELECT COALESCE(SUM(amount),0) FROM sales WHERE 0").fetchone()[0], db.execute("SELECT COALESCE(SUM(amount),0) FROM sales WHERE store='B'").fetchone()[0]],
       [0, 70000], "COALESCE(SUM(amount),0)", "SQLite empty and nonempty NOT NULL amount aggregates")
db.execute("CREATE TABLE checkpoint(value TEXT)")
db.execute("BEGIN")
db.execute("INSERT INTO checkpoint VALUES ('A')")
db.execute("SAVEPOINT s")
db.execute("INSERT INTO checkpoint VALUES ('B')")
db.execute("ROLLBACK TO s")
verify(23, [x[0] for x in db.execute("SELECT value FROM checkpoint")], ["A"],
       "ROLLBACK TO s", "SQLite savepoint rollback preserves A and removes B")
db.execute("COMMIT")
db.executescript("CREATE TABLE processed(id TEXT PRIMARY KEY); CREATE TABLE balance(amount INTEGER); INSERT INTO balance VALUES (0);")
for _ in range(2):
    db.execute("BEGIN")
    inserted = db.execute("INSERT INTO processed VALUES ('stable-id') ON CONFLICT DO NOTHING").rowcount
    if inserted:
        db.execute("UPDATE balance SET amount=amount+7")
    db.execute("COMMIT")
verify(24, [db.execute("SELECT COUNT(*) FROM processed").fetchone()[0], db.execute("SELECT amount FROM balance").fetchone()[0]],
       [1, 7], "処理済み表の通知IDを一意にする", "SQLite duplicate stable notification ID and transactionally coupled balance update")
db.executescript("CREATE TABLE optional_order(customer_id INTEGER REFERENCES customer(id)); CREATE TABLE required_order(customer_id INTEGER NOT NULL REFERENCES customer(id));")
db.execute("INSERT INTO optional_order VALUES (NULL)")
null_rejected = False
try:
    db.execute("INSERT INTO required_order VALUES (NULL)")
except sqlite3.IntegrityError:
    null_rejected = True
verify(25, [db.execute("SELECT COUNT(*) FROM optional_order").fetchone()[0], null_rejected],
       [1, True], "customer_idのNOT NULL", "SQLite foreign key alone accepts NULL; NOT NULL rejects it")
db.execute("CREATE TABLE prices(price INTEGER CHECK(price>=0))")
db.execute("INSERT INTO prices VALUES (NULL)")
negative_rejected = False
try:
    db.execute("INSERT INTO prices VALUES (-1)")
except sqlite3.IntegrityError:
    negative_rejected = True
verify(26, [db.execute("SELECT COUNT(*) FROM prices").fetchone()[0], negative_rejected],
       [1, True], "ならない。NULLを拒むにはNOT NULLも必要である", "SQLite CHECK accepts UNKNOWN but rejects FALSE")
verify(28, db.execute("WITH colors(c) AS (VALUES(1),(2),(3)), sizes(s) AS (VALUES(1),(2)) SELECT COUNT(*) FROM colors CROSS JOIN sizes").fetchone()[0],
       6, "6", "SQLite three-by-two Cartesian product")
db.close()

verify(33, int(math.log2(4 * 1024)), 12, "12ビット", "4096 byte positions require 12 binary bits")
frames = OrderedDict()
evicted = []
for page in ["A", "B", "C", "A", "D"]:
    if page in frames:
        frames.move_to_end(page)
    else:
        if len(frames) == 3:
            evicted.append(frames.popitem(last=False)[0])
        frames[page] = True
verify(35, evicted, ["B"], "B", "Independent LRU OrderedDict simulation of A,B,C,A,D")
verify(36, 8 - 5, 3, "3KiB", "Allocated block minus used portion")
shared = 0
first_read = shared
second_read = shared
shared = first_read + 1
shared = second_read + 1
verify(38, shared, 1, "1", "Explicit read/read/write/write schedule, no language data-race assumptions")
verify(49, 1 / 0.5, 2, "2倍", "Reciprocal of the nonparallelizable half after the parallel part tends to zero")
end = [0, 0, 0]
finished = []
for _ in range(6):
    for stage, duration in enumerate([2, 5, 3]):
        end[stage] = max(end[stage], end[stage - 1] if stage else 0) + duration
    finished.append(end[-1])
verify(50, [finished[0], [b - a for a, b in zip(finished, finished[1:])]],
       [10, [5] * 5], "5秒に1件", "Six-item independent three-stage pipeline simulation")
verify(56, [f"{b:02X}" for b in (0x12345678).to_bytes(4, "little")],
       ["78", "56", "34", "12"], "78、56、34、12", "Integer conversion to actual little-endian bytes")
verify(66, min(4, 6), 4, "4TB", "Full mirror capacity constrained by each physical disk")
verify(68, 4 / 16, 0.25, "0.25V", "Defined input interval divided by 16 bins")
verify(86, 40 * 30 * 4 * 8 // 8, 4800, "4800バイト", "RGBA width times height times four bytes")
verify(87, 200 * 0.25 + 100 * 0.75, 125, "125", "Specified linear alpha-composition formula")
verify(90, [(1200 / 150) / (1200 / 300), (600 / 150) / (600 / 300)],
       [2, 2], "それぞれ2倍になる", "Physical width and height computed for 300 and 150 ppi")
verify(91, 10 / 2, 5, "5秒", "Buffered bits divided by bits consumed per second")
verify(94, ["é" == "e\u0301", unicodedata.normalize("NFC", "é") == unicodedata.normalize("NFC", "e\u0301")],
       [False, True], "NFCなどの正規化規則を決めて比較用の表現をそろえる", "Python Unicode NFC applied to precomposed and combining forms")
b_evaluations = []

def condition(a, b):
    def eval_b():
        b_evaluations.append(b)
        return b
    return a and eval_b()

condition(False, False)
condition(True, True)
verify(97, b_evaluations, [True], "A=trueのときB=falseとなる状況", "Instrumented short-circuit AND confirms B=false never evaluated")
verify(100, len([(a, b) for a in [False, True] for b in [False, True]]), 4,
       "4列", "Enumerate independent Boolean condition combinations")
source = [1, 2, 2, 4]
length_only_counterexample = [1, 2, 3, 4]
minmax_only_counterexample = [1, 4]
verify(104, [len(source) == len(length_only_counterexample), Counter(source) == Counter(length_only_counterexample),
             (min(source), max(source)) == (min(minmax_only_counterexample), max(minmax_only_counterexample)), Counter(source) == Counter(minmax_only_counterexample)],
       [True, False, True, False], "入力と出力の要素と出現回数が一致する", "Construct counterexamples to length-only and min/max-only invariants")
original = [[1, 2, 3], [4, 5, 6]]
rotated = original
for _ in range(4):
    rotated = [list(row) for row in zip(*rotated[::-1])]
verify(105, rotated, original, "同じ向きへ4回回すと元の画素配置へ戻る", "Four 90-degree pixel permutations of a non-square asymmetric image")
verify(109, [[x >= 10, x > 10] for x in [9, 10, 11]],
       [[False, False], [True, False], [True, True]], "閾値ちょうどの振る舞いを検証していない可能性",
       "Boundary evaluation before, at and after the mutated comparison")

print(json.dumps({"schema_version": 1, "checked_question_count": len(EVIDENCE), "status": "passed", "checks": EVIDENCE}, ensure_ascii=False, indent=2))
