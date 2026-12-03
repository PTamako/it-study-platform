-- IPA FE 科目A免除 修了認定試験 2022-06-12: reviewed 59 missing paper positions.
-- Educational adaptations, official source/answers and link provenance; no scanned figures re-hosted.
-- Printed page and official key checked against the independent IPA PDFs.
-- Source reuse terms https://www.ipa.go.jp/shiken/faq.html
-- Additive insert only; no learning records or existing question rows changed.

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q04', 'exam-fe', '隣接行列', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問4・学習用改編】6頂点a,b,c,d,e,fの無向グラフを考える。行・列をこの順に並べた隣接行列の各行は 010000 / 101100 / 010110 / 011000 / 001001 / 000010 である。1を辺ありとすると、対応する辺の集合はどれか。', '[{"id":"a","text":"a−b, b−d, c−d, c−e, d−e, e−f"},{"id":"b","text":"a−b, b−c, b−d, c−e, d−e, e−f"},{"id":"c","text":"a−b, b−c, b−d, c−d, c−e, e−f"},{"id":"d","text":"a−b, b−c, b−d, c−d, c−e, d−e, e−f"}]', '"c"', '対称な行列の上三角だけを読めば、1はab、bc、bd、cd、ce、efに対応する。

中文解析：无向图的矩阵是对称的，只读上三角即可得到这六条边。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=4', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 4, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=4', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q04' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 7, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=6', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20200726-q07' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 8, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=7', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-ipa-sample-2022-a-007' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q10', 'exam-fe', 'ループ終了条件', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問10・学習用改編】正整数Mに対し、第1の処理はxを1にしてn=M,M−1,…,1の順に x←x×n を行う。第2の処理は x←1、n←1 から始め、「x←x×n、n←n＋1、条件が真なら終了、偽なら繰返し」とする。同じ積を得る第2の終了条件はどれか。', '[{"id":"a","text":"n＜M"},{"id":"b","text":"n＞M−1"},{"id":"c","text":"n＞M"},{"id":"d","text":"n＞M＋1"}]', '"c"', '繰返しの末尾でnを増やす。Mを掛けた直後にn=M＋1となるので、その時点で終了する。

中文解析：先乘当前的 n，再加 1。乘到 M 后 n 才变为 M+1，因此要在 n＞M 时结束。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=8', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 10, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=8', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q10' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q13', 'exam-fe', '記憶階層', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問13・学習用改編】次の記憶装置のうち、CPUがデータにアクセスする時間が一般に最短なのはどれか。', '[{"id":"a","text":"CPUの2次キャッシュ"},{"id":"b","text":"CPUのレジスタ"},{"id":"c","text":"磁気ディスク"},{"id":"d","text":"主記憶"}]', '"b"', 'レジスタはCPU内部で演算に直接使う。通常、キャッシュや主記憶に取りに行くより速い。

中文解析：寄存器位于 CPU 内部，可直接用于运算，通常比缓存、内存和磁盘更快。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=9', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 13, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=9', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q13' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q14', 'exam-fe', 'レーザプリンタ評価', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問14・学習用改編】レーザプリンタの出力品質と印刷速度を比較する組として適切なものはどれか。', '[{"id":"a","text":"1インチ当たりのドット数と1分当たりのページ数"},{"id":"b","text":"1文字を構成する縦横のドット数と1秒当たりの文字数"},{"id":"c","text":"行送りの間隔と1秒当たりの行数"},{"id":"d","text":"印字可能な文字種と1秒当たりの文字数"}]', '"a"', '印刷解像度はdpi、ページ単位の印刷速度はppmで表す。

中文解析：用每英寸点数（dpi）评价分辨率，用每分钟页数（ppm）评价速度。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=9', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 14, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=9', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q14' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q15', 'exam-fe', '到着順のジョブ実行', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問15・学習用改編】処理装置は1台で、到着順に各ジョブを中断せず実行する。到着時刻と処理時間（秒）はA=(0,5)、B=(2,6)、C=(3,3)。OS処理時間を無視したとき、Cの到着から完了まで何秒か。', '[{"id":"a","text":"11"},{"id":"b","text":"12"},{"id":"c","text":"13"},{"id":"d","text":"14"}]', '"a"', 'Aは時刻0〜5、Bは5〜11、Cは11〜14に実行される。Cの到着から完了までは14−3=11秒。

中文解析：按到达顺序，C 在时刻 11 开始、14 完成，周转时间是 14−3=11 秒。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=9', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 15, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=9', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q15' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q16', 'exam-fe', 'フールプルーフ', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問16・学習用改編】次の信頼性設計のうち、フールプルーフを採用した例はどれか。', '[{"id":"a","text":"不注意による誤操作を避けるよう、操作の確認を組み込む"},{"id":"b","text":"一部が壊れた場合の影響を抑える"},{"id":"c","text":"定期保守によって装置の故障を予防する"},{"id":"d","text":"二重化し、故障した装置を切り離して運転を続ける"}]', '"a"', 'フールプルーフは人が誤って操作しにくくする設計。機器故障への備えや冗長化とは意図が異なる。

中文解析：防呆设计针对人的误操作；限制故障影响、定期维护和设备冗余侧重机器故障。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=10', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 16, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=10', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q16' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q18', 'exam-fe', 'ページ置換LRU', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問18・学習用改編】仮想記憶で空き枠がないとき、LRUが置換対象として選ぶページはどれか。', '[{"id":"a","text":"設定上の優先順位が最下位のページ"},{"id":"b","text":"主記憶に入ってから最も長く経過したページ"},{"id":"c","text":"主記憶に入ってからの時間が最も短いページ"},{"id":"d","text":"最後の参照から最も長く経過したページ"}]', '"d"', 'LRUでは入庫時刻ではなく、最後に使用された時刻を比べる。

中文解析：LRU 淘汰最久未被访问的页；不是淘汰最早调入的页。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=11', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 18, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=11', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q18' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q19', 'exam-fe', 'Hadoop', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問19・学習用改編】Apache Hadoopを適切に分類するとどれか。', '[{"id":"a","text":"Java EE準拠のアプリケーションサーバ"},{"id":"b","text":"複数のOSで動作する汎用Webサーバ"},{"id":"c","text":"機能を多く備える関係データベース管理システム"},{"id":"d","text":"大規模なデータ集合を複数の計算機で処理するためのソフトウェア基盤"}]', '"d"', 'Hadoopは大規模分散処理のための基盤で、分散ファイルシステムや処理フレームワークなどを含む。

中文解析：Hadoop 面向大规模数据的分布式处理，不是专用 Web 服务器或关系数据库。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=11', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 19, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=11', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q19' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q21', 'exam-fe', 'RFIDの用途', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問21・学習用改編】次のうち、RFIDの利用例として適切なものはどれか。', '[{"id":"a","text":"紙に刷ったコードを光学式リーダーで読み取る"},{"id":"b","text":"電話とヘッドフォンの間で音声を無線伝送する"},{"id":"c","text":"赤外線で近距離のデータ転送をする"},{"id":"d","text":"小型の無線タグで物品や人を識別し管理する"}]', '"d"', 'RFIDではタグに保持したIDなどを無線で読み取って識別する。

中文解析：RFID 用无线电读取电子标签，实现人员或物品识别，不同于光学条码。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=12', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 21, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=12', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q21' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q22', 'exam-fe', '全加算器の出力', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問22・学習用改編】1ビットの全加算器の入力をx=1、y=0、キャリー入力z=1とする。キャリー出力cと和の下位ビットsの組(c,s)はどれか。', '[{"id":"a","text":"(0,0)"},{"id":"b","text":"(0,1)"},{"id":"c","text":"(1,0)"},{"id":"d","text":"(1,1)"}]', '"c"', '1+0+1=2、2進数で10となるので、桁上がりは1、下位ビットは0。

中文解析：1+0+1 等于十进制 2，即二进制 10；进位 1、和位 0。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=12', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 22, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=12', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q22' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q23', 'exam-fe', '購買の二軸集計', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問23・学習用改編】最近1・2・3か月の各期間と、10万円以上・9万円以上など各金額基準を組み合わせ、優良顧客の基準を決めたい。例えば期間別の人数は10万円以上で550・700・850人、9万円以上で650・850・1,050人である。期間ごとに金額基準を比較するのに適した表はどれか。', '[{"id":"a","text":"金額基準ごとに、期間と人数を縦に並べる一覧"},{"id":"b","text":"期間ごとに、金額基準と人数を縦方向に繰り返す明細"},{"id":"c","text":"期間を行、金額基準を列とし、交点に人数を置くクロス集計"},{"id":"d","text":"顧客数を先頭列にし、件数を軸に期間と金額基準を並べる一覧"}]', '"c"', '期間と金額基準を別々の軸にすると、一つの期間内で基準を比較しやすく、期間の違いも同じ列で追える。

中文解析：用行表示期间、列表示金额门槛、单元格表示人数，两个维度都能直接比较。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=13', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 23, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=13', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q23' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q24', 'exam-fe', 'SVG画像形式', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問24・学習用改編】W3Cで仕様が定まっており、矩形や円、パス、文字をXMLで表してWebページで表示できる形式はどれか。', '[{"id":"a","text":"OpenGL"},{"id":"b","text":"PNG"},{"id":"c","text":"SVG"},{"id":"d","text":"TIFF"}]', '"c"', 'SVGはXMLで図形の形や配置を記述するベクター形式である。PNGやTIFFは基本的に画素による表現である。

中文解析：SVG 用 XML 描述矢量图形和文字，可以直接用于网页。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=13', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 24, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=13', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q24' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q25', 'exam-fe', '関係データベース', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問25・学習用改編】次のデータ表現のうち、関係データベースのモデルに相当するのはどれか。', '[{"id":"a","text":"属性値とレコードの格納位置の対応を索引として保存する"},{"id":"b","text":"データを表で表し、列の値によって表どうしを関連付ける"},{"id":"c","text":"レコードをポインタで結び、木構造として表す"},{"id":"d","text":"レコード間のリンクで網状の構造を表す"}]', '"b"', '関係モデルではデータを行と列からなる関係で表現し、列の値を使って表を結合できる。

中文解析：关系模型以表来表示数据，通过列值建立表间联系，不依赖物理记录指针。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=14', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 25, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=14', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q25' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q26', 'exam-fe', 'E-R図', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問26・学習用改編】データモデルを記述するE-R図について、正しい説明はどれか。', '[{"id":"a","text":"関係データベースの物理表として実装することを前提に作成する"},{"id":"b","text":"管理対象を実体で、実体どうしの対応を関連で示す"},{"id":"c","text":"データの作成から削除までの操作手順を示す"},{"id":"d","text":"実体間の関連によって業務手順の実行順を示す"}]', '"b"', 'E-R図は業務で扱う実体と関係を表す。処理の時間順や物理実装を定める図ではない。

中文解析：E-R 图描述实体及实体之间的关系，不是业务流程图或物理实现方案。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=14', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 26, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=14', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q26' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q27', 'exam-fe', '関係演算の射影', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問27・学習用改編】関係データベースの表から、指定した列だけを取り出す関係演算はどれか。', '[{"id":"a","text":"結合"},{"id":"b","text":"削除"},{"id":"c","text":"射影"},{"id":"d","text":"選択"}]', '"c"', '射影は列を取り出し、選択は条件に合う行を取り出す。

中文解析：投影提取列，选择筛取满足条件的行。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=14', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 27, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=14', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q27' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q28', 'exam-fe', '二相コミット', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問28・学習用改編】分散DBの更新に参加する各サイトへまず確定可能かを問い合わせ、全サイトが確定可能なときに更新の確定を指示する方式はどれか。', '[{"id":"a","text":"二相コミット"},{"id":"b","text":"排他制御"},{"id":"c","text":"ロールバック"},{"id":"d","text":"ロールフォワード"}]', '"a"', '準備・投票の段階と、全参加者へ確定又は取消しを通知する段階に分かれる。

中文解析：两阶段提交先确认各参与方是否准备好，再统一提交或取消。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=15', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 28, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=15', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q28' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q30', 'exam-fe', '伝送時間', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問30・学習用改編】1.5 Mbit/sの回線で12 MBを送信する。伝送の有効効率が50%なら、送信に何秒必要か。', '[{"id":"a","text":"16"},{"id":"b","text":"32"},{"id":"c","text":"64"},{"id":"d","text":"128"}]', '"d"', 'データ量は12×8=96 Mbit、実効速度は1.5×0.5=0.75 Mbit/s。96÷0.75=128秒。

中文解析：先把 12 MB 换成 96 Mbit，再除以 0.75 Mbit/s 的有效传输速率。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=15', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 30, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=15', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q30' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q31', 'exam-fe', 'OSIの経路選択', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問31・学習用改編】OSI参照モデルで第3層に当たり、宛先に向かう経路の選択や中継を担当するのはどの層か。', '[{"id":"a","text":"セッション層"},{"id":"b","text":"データリンク層"},{"id":"c","text":"トランスポート層"},{"id":"d","text":"ネットワーク層"}]', '"d"', 'ネットワーク層はネットワーク間の経路選択を扱う。データリンク層は隣接区間での伝送を扱う。

中文解析：OSI 第三层是网络层，负责跨网络的路由与中继。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 31, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q31' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 32, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20200614-q34' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q33', 'exam-fe', 'プロキシサーバ', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問33・学習用改編】組織内のWebアクセスを代理して中継し、キャッシュで応答を速め、アクセス制御にも使える仕組みはどれか。', '[{"id":"a","text":"DMZ"},{"id":"b","text":"NAPT（IPマスカレード）"},{"id":"c","text":"ファイアウォール"},{"id":"d","text":"プロキシサーバ"}]', '"d"', 'プロキシは利用者側の代わりに上流へ要求し、取得した応答の保持やアクセス制御ができる。

中文解析：代理服务器代替客户端请求上游，可缓存 Web 内容并执行访问策略。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 33, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q33' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q34', 'exam-fe', 'メール送受信のプロトコル', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問34・学習用改編】PCのメールソフトがメールを送信するときと、受信メールをサーバ上から取得するときのプロトコルを、この順に並べた適切な組はどれか。', '[{"id":"a","text":"IMAP4、POP3"},{"id":"b","text":"IMAP4、SMTP"},{"id":"c","text":"POP3、IMAP4"},{"id":"d","text":"SMTP、IMAP4"}]', '"d"', 'SMTPは送信経路のプロトコルで、IMAP4やPOP3は受信済みメールの取得に用いられる。

中文解析：SMTP 用于发送；IMAP4 和 POP3 用于访问或取回邮件。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 34, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=16', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q34' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q35', 'exam-fe', 'CAPTCHA', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問35・学習用改編】変形・遮蔽された文字を人に読み取ってもらい、単純なプログラムの自動投稿を抑える仕組みはどれか。', '[{"id":"a","text":"CAPTCHA"},{"id":"b","text":"QRコード"},{"id":"c","text":"短縮URL"},{"id":"d","text":"トラックバックping"}]', '"a"', '人と自動プログラムを区別するためのチャレンジの一例が画像文字型CAPTCHAである。

中文解析：验证码利用挑战来区分人和自动化程序，扭曲字符是传统做法之一。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=17', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 35, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q35' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q38', 'exam-fe', 'メッセージ認証符号', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問38・学習用改編】メッセージの完全性を確認するため、共有する鍵とブロック暗号を使ってメッセージから算出できる値はどれか。', '[{"id":"a","text":"PKI"},{"id":"b","text":"パリティビット"},{"id":"c","text":"メッセージ認証符号"},{"id":"d","text":"ルート証明書"}]', '"c"', 'MACはメッセージと鍵から得る認証用の値。CMACのようにブロック暗号を使う方式もある。

中文解析：消息认证码利用共享密钥验证消息是否被篡改；CMAC 等方案可使用分组密码。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=18', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 38, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=18', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q38' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q40', 'exam-fe', 'ICカードとPINの配送', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問40・学習用改編】ICカードとPINで利用者を認証する運用について、適切なものはどれか。', '[{"id":"a","text":"管理を簡単にするため、全利用者に同じPINを割り当てる"},{"id":"b","text":"紛失カードは代替カードを発行しPINを再設定した後で失効させる"},{"id":"c","text":"カード表面の番号を組み合わせてPINにする"},{"id":"d","text":"カードとは別の経路でPINを知らせる"}]', '"d"', 'カードとPINの同時流出を避けるため、配送や通知を分ける。紛失時は速やかに失効させる。

中文解析：把卡与 PIN 分开传递，降低同时被截获的风险；遗失卡应尽快停用。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=18', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 40, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=18', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q40' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q41', 'exam-fe', 'Web脅威と防御', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問41・学習用改編】Webアプリケーションの脅威と主な予防策を正しく組み合わせたものはどれか。', '[{"id":"a","text":"OSコマンドインジェクション：推測されにくいセッションIDを割り当てる"},{"id":"b","text":"SQLインジェクション：データベースへの照会にプレースホルダを使う"},{"id":"c","text":"クロスサイトスクリプティング：サーバ内ファイルへの直接アクセスを制限する"},{"id":"d","text":"セッションハイジャック：アプリケーションからのシェル起動を止める"}]', '"b"', 'プレースホルダに入力値を束縛すると、命令の構造と値を分離できる。残りの組は対策の対象が一致しない。

中文解析：参数化查询把 SQL 结构与输入值分开，是防止 SQL 注入的主要手段；其他选项的威胁和防护不对应。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=19', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 41, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q41' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q42', 'exam-fe', 'ログアウトとセッション', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問42・学習用改編】利用者が自分のブラウザでWebサービスからログアウトした。セッションの不正利用を防ぐため、最も重要な処理はどれか。', '[{"id":"a","text":"サーバの内蔵ストレージへセッションIDを保存する"},{"id":"b","text":"サーバ側でセッションIDを失効させる"},{"id":"c","text":"ブラウザにキャッシュしたページを消去する"},{"id":"d","text":"ブラウザの内蔵ストレージへセッションIDを保存する"}]', '"b"', '認証状態を管理しているサーバでトークンを無効にする。表示のキャッシュを消す処理だけではセッションは失効しない。

中文解析：应在服务端使会话失效；仅删除客户端页面缓存并不会终止服务器上的会话。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=19', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 42, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q42' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q43', 'exam-fe', '第三者メール中継の監査', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問43・学習用改編】会社の中継サーバのログを点検する。列は（接続元IPの区分、送信側ドメイン、受信側ドメイン）。自社はI1・I2および corp、社外はE1・E2および other1・other2で、識別情報の偽装はない。社外から社外宛ての第三者中継に当たる記録はどれか。', '[{"id":"a","text":"I1、corp、other1"},{"id":"b","text":"I2、corp、corp"},{"id":"c","text":"E1、other1、other2"},{"id":"d","text":"E2、other1、corp"}]', '"c"', '社外の接続元から、社外の送信者ドメインと社外の受信者ドメインを指定しているのはCだけである。

中文解析：检测未授权的第三方转发时，C 的连接来源、发件域和收件域均在组织外部。这里仅做防御性日志判读。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=20', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 43, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=20', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q43' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q44', 'exam-fe', '耐タンパ性', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問44・学習用改編】ICカード内の情報が物理的な解析で取り出されにくくなる対策はどれか。', '[{"id":"a","text":"非接触認証に変え、利用者の操作を簡単にする"},{"id":"b","text":"故障時にすぐ交換できる予備カードを置く"},{"id":"c","text":"読み出し用の器具による物理的干渉を検知したら、チップ内の情報を消去する保護回路を設ける"},{"id":"d","text":"退職した利用者のカードを業務システム側で失効させる"}]', '"c"', '耐タンパ性はチップに対する解析・改変に抵抗する性質である。検知と保護回路は直接これを高める。

中文解析：抗篡改措施针对芯片遭物理探测或修改的风险；故障备件、无接触读卡和账户停用属于其他目标。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=20', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 44, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=20', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q44' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q45', 'exam-fe', 'クラスとインスタンス', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問45・学習用改編】オブジェクト指向で、クラスとインスタンスの関係を正しく表す説明はどれか。', '[{"id":"a","text":"インスタンスによってクラスの仕様を定義する"},{"id":"b","text":"クラスの定義に従って具体的なインスタンスを生成する"},{"id":"c","text":"一つのインスタンスには必ず複数のクラスが対応する"},{"id":"d","text":"一つのクラスから存在できるインスタンスは一つだけ"}]', '"b"', 'クラスは属性や振る舞いを定める型で、インスタンスはその定義に基づく個々のオブジェクト。

中文解析：类定义属性与行为，实例是按该类创建出来的具体对象。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=21', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 45, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=21', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q45' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 46, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=21', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-48' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q48', 'exam-fe', 'エラー埋込み法', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問48・学習用改編】テスト前に48個の既知の誤りを埋め込んだ。36個の埋込み誤りと42個の本来の誤りを発見した。テストが十分に進み両者の発見率が等しいと仮定すると、まだ残る本来の誤りは何個か。', '[{"id":"a","text":"6"},{"id":"b","text":"14"},{"id":"c","text":"54"},{"id":"d","text":"56"}]', '"b"', '発見率36÷48=0.75を用いる。もとの真の誤りは42÷0.75=56個と推定され、残りは56−42=14個。

中文解析：植入错误发现率是 75%。据此估计原有真实错误 56 个，扣除已找到的 42 个，剩 14 个。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=22', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 48, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=22', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q48' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q49', 'exam-fe', 'エクストリーム・プログラミング', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問49・学習用改編】XP（エクストリーム・プログラミング）の代表的な実践に当たるのはどれか。', '[{"id":"a","text":"インスペクション"},{"id":"b","text":"構造化設計"},{"id":"c","text":"ペアプログラミング"},{"id":"d","text":"ユースケースの活用"}]', '"c"', 'XPでは一つの実装を二人で進めるペアプログラミングを代表的な実践に挙げる。

中文解析：结对编程是 XP 的代表性实践；两人协作开发和审查同一段代码。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=22', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 49, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=22', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q49' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q51', 'exam-fe', 'ファンクションポイント法', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問51・学習用改編】入力、出力、内部論理ファイル、外部インタフェースファイル、照会の五つの機能分類ごとに件数を重み付けし、合計から開発規模を見積もる手法はどれか。', '[{"id":"a","text":"COCOMO"},{"id":"b","text":"Dotyモデル"},{"id":"c","text":"Putnamモデル"},{"id":"d","text":"ファンクションポイント法"}]', '"d"', '実装コードの行数ではなく、利用者から見える機能を分類して数え、規模を見積もる。

中文解析：功能点法从用户可识别的功能出发，对五类功能计权，不以已编写的代码行数为基础。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=23', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 51, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=23', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q51' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q52', 'exam-fe', 'プロジェクトの日程計画', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問52・学習用改編】作業の依存関係や所要時間を使ってプロジェクトの日程を組むのに適した技法はどれか。', '[{"id":"a","text":"PERT"},{"id":"b","text":"回帰分析"},{"id":"c","text":"時系列分析"},{"id":"d","text":"線形計画法"}]', '"a"', 'PERTは作業の前後関係をネットワークで表して、工程上の所要期間などを見積もる。

中文解析：PERT 用网络表示任务依赖，可分析工期和关键路径。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=23', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 52, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=23', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q52' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q53', 'exam-fe', 'クリティカルパスの短縮', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問53・学習用改編】図を工程の依存関係で表す。A(5日)の後にB(8日)とC(7日)を開始する。B→D(7日)→G(7日)は一方の完了経路。B→E(9日)とC→F(5日)が両方終了してからH(4日)→I(2日)を行う。変更後はEをE1(3日)とE2(4日)に並列分割し、その両方が終わってからE3(2日)を実行する。E3が元のEの終了に当たり、他の条件は変えない。全体の工期は何日短縮されるか。', '[{"id":"a","text":"1"},{"id":"b","text":"2"},{"id":"c","text":"3"},{"id":"d","text":"4"}]', '"a"', '変更前は5+8+9+4+2=28日、D・G経路は27日。変更後、H・I経路は25日まで縮むが、D・G経路の27日が残る。全体の短縮は1日。

中文解析：原总工期为 28 天。并行拆分后该路径缩到 25 天，但另一条路径仍需 27 天，因此总工期只减 1 天。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=24', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 53, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q53' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q54', 'exam-fe', '二人ずつの組合せ', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問54・学習用改編】16人のメンバーについて、重複なしに全ての二人組で顔合わせをする。各回0.5時間としたとき、延べ何時間か。', '[{"id":"a","text":"8"},{"id":"b","text":"16"},{"id":"c","text":"30"},{"id":"d","text":"60"}]', '"d"', '順序を区別しない二人組は16×15÷2=120組。120×0.5=60時間となる。

中文解析：不区分顺序的两人组合有 C(16,2)=120 个，每组半小时，共 60 小时。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=24', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 54, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q54' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q55', 'exam-fe', '利用部門の運用テスト', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問55・学習用改編】利用部門の利用者と情報システム部門の運用担当者が共同で運用テストを実施する。利用部門の人が優先して確かめる項目はどれか。', '[{"id":"a","text":"オンライン処理とバッチ処理が運用手順に従って稼働する"},{"id":"b","text":"定められた業務手順に沿ってシステムを利用できる"},{"id":"c","text":"定められた性能目標を満たす"},{"id":"d","text":"全アプリケーションプログラムが内部仕様どおり動作する"}]', '"b"', '利用部門の主な関心は実際の業務の進め方に合っているかである。運用手順や負荷、内部仕様の確認と区別する。

中文解析：业务用户首先确认系统能按实际业务流程操作，而不是优先验证批处理或程序内部规格。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=25', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 55, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q55' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q56', 'exam-fe', '回線集約後の月額費用', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問56・学習用改編】旧回線は東京から名古屋・京都・大阪へ月26・30・30万円。新回線は東京―京都37万円、京都―名古屋15万円、京都―大阪9万円。300万円の多重化装置を2台、月2%でリースし、他の装置は費用に入れない。月額費用は何万円減るか。', '[{"id":"a","text":"13"},{"id":"b","text":"16"},{"id":"c","text":"19"},{"id":"d","text":"25"}]', '"a"', '旧回線は86万円、新回線は61万円、装置リースは月12万円。86−(61+12)=13万円。

中文解析：旧费用 86 万日元，新线路 61 万加上设备租赁 12 万，每月节省 13 万。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=25', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 56, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q56' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q57', 'exam-fe', '無停電電源装置', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問57・学習用改編】電源の瞬断を補い、停電時にはシステムを安全に終了させる時間だけ給電できる機器はどれか。', '[{"id":"a","text":"AVR"},{"id":"b","text":"CVCF"},{"id":"c","text":"UPS"},{"id":"d","text":"自家発電装置"}]', '"c"', 'UPSは蓄電池などを利用して、商用電源が断たれた直後も短時間給電できる。

中文解析：UPS 能在市电中断后立即短时供电，为系统正常关机争取时间。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=25', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 57, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q57' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q58', 'exam-fe', '監査における可用性', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問58・学習用改編】マスタファイル管理の監査項目のうち、可用性の向上を直接検証するものはどれか。', '[{"id":"a","text":"ファイルを置くサーバを冗長化し、一方の故障時にも提供を続けられるか"},{"id":"b","text":"一括検索や一括加工を行う機能を備えるか"},{"id":"c","text":"特権利用者だけがマスタファイルを変更できるか"},{"id":"d","text":"マスタファイルへの入力チェックを備えるか"}]', '"a"', '可用性は必要なときに利用できること。冗長化で単一機器の障害による停止を防ぎやすくなる。

中文解析：可用性关注需要用时能否继续用。服务器冗余可降低单机故障导致的停机。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=26', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 58, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=26', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q58' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q60', 'exam-fe', '受注入力の網羅性と重複', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問60・学習用改編】受注伝票が全件、一回ずつ販売システムに入力されたかを確認するシステム監査手続として適切なものはどれか。', '[{"id":"a","text":"値引きなど例外取引を抽出し、承認記録を調べる"},{"id":"b","text":"テストデータで入力時の論理チェックと形式チェックを試す"},{"id":"c","text":"出力した入力照合用リストと原伝票との照合記録を確認する"},{"id":"d","text":"並行シミュレーションで処理プログラムの計算ロジックを比較する"}]', '"c"', '原始伝票をシステムの結果リストと突き合わせた証拠を確認すれば、入力漏れや重複の統制を検証できる。

中文解析：应查看原始订单与系统输出的核对证据；程序逻辑正确并不自动证明输入不漏不重。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=27', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 60, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q60' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q61', 'exam-fe', 'エンタープライズアーキテクチャ', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問61・学習用改編】エンタープライズアーキテクチャで、業務や情報システムの目指す将来像を表すモデルはどれか。', '[{"id":"a","text":"EA参照モデル"},{"id":"b","text":"To-Beモデル"},{"id":"c","text":"ザックマンモデル"},{"id":"d","text":"データモデル"}]', '"b"', 'As-Isは現状、To-Beは目標とする姿を表す。

中文解析：As-Is 表示现状，To-Be 表示目标状态。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=27', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 61, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q61' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q62', 'exam-fe', '投資利益率', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問62・学習用改編】情報戦略の投資効果を、利益額を投資額で割って評価する指標はどれか。', '[{"id":"a","text":"EVA"},{"id":"b","text":"IRR"},{"id":"c","text":"NPV"},{"id":"d","text":"ROI"}]', '"d"', 'ROIは投下した資金に対して、どれだけ利益を得たかを示す比率。

中文解析：ROI 是收益或利润相对于投资金额的比率；NPV 则是净现值。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=27', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 62, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q62' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q63', 'exam-fe', 'オムニチャネル', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問63・学習用改編】小売でオムニチャネルを採用した場合の特徴はどれか。', '[{"id":"a","text":"実店舗、ネット通販、カタログなどのどの窓口からも同様の利便性で購入できる"},{"id":"b","text":"実店舗とネット店舗の品揃えや顧客対応を互いに独立させる"},{"id":"c","text":"来店した人にだけ適用する値引きをWeb上で告知する"},{"id":"d","text":"人件費削減のためネット販売だけに絞る"}]', '"a"', '複数の接点を連携して、どのチャネルからも一貫した購入体験を提供する。

中文解析：全渠道强调线上线下各接点协同，为用户提供一致的购买体验。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=28', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 63, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=28', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q63' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 64, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=28', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', '{"prompt":"【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問64・学習用改編】電子機器分野でいうEMSは、企業間でどのような役割を担うか。","options":[{"id":"a","text":"依頼先のブランド製品の設計だけを請け負い、製造は相手が行う"},{"id":"b","text":"外から買った製品に価値を加え、自社ブランドで販売する"},{"id":"c","text":"機器のソフトウェア開発だけを外注し、ハードウェアは社内で作る"},{"id":"d","text":"製造設備を持つ企業が他社の依頼を受けて電子機器を生産する"}],"explanation":"EMSは電子機器の受託製造サービス。自社ブランドで仕入品を売る事業や、設計だけの受託とは異なる。\n\n中文解析：EMS 指拥有制造能力的企业接受委托生产电子设备，不是仅受托设计或经营自有品牌。"}'
FROM questions WHERE id='fe-exempt-2020-20201213-q69' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q65', 'exam-fe', 'ファブレス半導体企業', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問65・学習用改編】半導体分野のファブレス企業を説明しているものはどれか。', '[{"id":"a","text":"自社工場で受託した半導体の製造に専念する"},{"id":"b","text":"自社で設計・製造し、取引先のブランドで納める"},{"id":"c","text":"設計から生産までを自社設備で行い、自社名義で販売する"},{"id":"d","text":"企画や設計、開発を担うが、半導体製造工場は持たない"}]', '"d"', 'ファブレスは製造設備を自社保有せず、製品企画・設計を軸にして、製造をファウンドリなどへ委託する。

中文解析：无晶圆厂企业负责产品设计开发，将晶圆制造委托给代工厂。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=28', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 65, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=28', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q65' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q68', 'exam-fe', '市場施策と利益比較', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問68・学習用改編】一個当たりの変動費を1,000円とする。施策別の（単価円、広告費千円、販促費千円、売上数量）は a=(1,600,1,000,1,000,12,000)、b=(1,600,1,000,5,000,20,000)、c=(2,400,1,000,1,000,6,000)、d=(2,400,5,000,1,000,8,000)。利益が最大になる施策はどれか。', '[{"id":"a","text":"施策a"},{"id":"b","text":"施策b"},{"id":"c","text":"施策c"},{"id":"d","text":"施策d"}]', '"c"', '（単価−単位変動費）×数量から固定費を引く。a,b,c,dの利益は順に5,200、6,000、6,400、5,200千円。

中文解析：用单位贡献乘销量再扣广告和促销费。四案分别盈利 5,200、6,000、6,400、5,200 千日元。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=30', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 68, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=30', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q68' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q69', 'exam-fe', 'CRM', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問69・学習用改編】四つの考え方のうち、顧客関係管理（CRM）を説明しているものはどれか。', '[{"id":"a","text":"卸売業者などが小売店の活動を支援し、自社との取引を伸ばす"},{"id":"b","text":"企業全体の経営資源をまとめて計画・管理し、業務を効率化する"},{"id":"c","text":"顧客接点ごとに持つ情報を共有し、顧客満足や長期的な関係を高める"},{"id":"d","text":"調達や生産、物流などの情報をリアルタイムで共有し、供給網全体を効率化する"}]', '"c"', 'CRMは顧客との関係やロイヤルティの維持・向上を目的とする。経営資源管理ERPや供給網管理SCMとは焦点が異なる。

中文解析：CRM 聚焦客户关系、满意度和忠诚度；ERP 管理企业资源，SCM 优化供应链。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=30', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 69, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=30', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q69' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q70', 'exam-fe', 'サイバーフィジカルシステム', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問70・学習用改編】サイバーフィジカルシステム（CPS）の応用例として、2022年の原問が挙げるのはどれか。', '[{"id":"a","text":"標準の仮想化資源を用意し、ソフトウェアで業務別に構成する"},{"id":"b","text":"貸した機器のセンサーで利用時間を検知し、料金を計算する"},{"id":"c","text":"処理や保存はサーバに集め、クライアントを最小構成にする"},{"id":"d","text":"都市の構造・活動データで仮想の都市を作り、外乱や時間の条件を変えて模擬実験する"}]', '"d"', '現実の都市をデータからモデル化して、実環境では難しい条件をサイバー空間で検証するのが本問の例である。

中文解析：把现实城市数据映射到数字模型，再在虚拟环境中改变条件做模拟，是本题考查的物理空间与数字空间结合。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=31', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 70, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=31', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q70' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q71', 'exam-fe', '超スマート社会', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問71・学習用改編】IoTなどを活用し、現実空間とサイバー空間を融合して人々に必要なサービスを届けるという、日本で示された「超スマート社会」の構想を指す呼称はどれか。', '[{"id":"a","text":"e-Gov"},{"id":"b","text":"Society 5.0"},{"id":"c","text":"Web 2.0"},{"id":"d","text":"ダイバーシティ社会"}]', '"b"', '原問のいう超スマート社会の構想名はSociety 5.0。行政の電子窓口やWebの世代を示す語とは異なる。

中文解析：题中所指的日本超智慧社会构想是 Society 5.0，而不是电子政务门户或 Web 世代。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=31', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 71, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=31', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q71' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q72', 'exam-fe', 'デジタル格差', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問72・学習用改編】情報通信の利用に関する説明のうち、デジタルディバイドの意味を示すものはどれか。', '[{"id":"a","text":"機器を使えず情報取得が難しい人々だけを指す名称"},{"id":"b","text":"誰もが通信サービスを利用できるよう整えた環境"},{"id":"c","text":"さまざまな利用者が機器やサービスを利用しやすい度合い"},{"id":"d","text":"情報活用能力やITを使える環境の違いがもたらす経済的・社会的な格差"}]', '"d"', 'デジタルディバイドは利用機会や活用力の差に由来する格差そのものを指す。

中文解析：数字鸿沟是接入条件或信息素养差异造成的社会、经济差距，并不是某类人的名称。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=32', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 72, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=32', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q72' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q75', 'exam-fe', 'ワークシェアリング', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問75・学習用改編】従業員一人当たりの労働時間を減らして、社会全体で雇用を維持したり就業機会を増やしたりする考え方はどれか。', '[{"id":"a","text":"カフェテリアプラン"},{"id":"b","text":"フリーエージェント制"},{"id":"c","text":"ワークシェアリング"},{"id":"d","text":"ワークライフバランス"}]', '"c"', '労働時間や仕事を分け合い雇用機会の維持・拡大を図るのがワークシェアリング。

中文解析：工作分享通过分摊工作与工时来维持或增加就业机会。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=33', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 75, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=33', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q75' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q76', 'exam-fe', 'ABC分析の使い方', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問76・学習用改編】販売や在庫管理で行うABC分析の利用例はどれか。', '[{"id":"a","text":"地域を格子に分け、人口や購買力を細かく地図上で比べる"},{"id":"b","text":"同じ回答者に何度も調査して、購買層の変化を把握する"},{"id":"c","text":"商品を売上額や粗利益額の多い順に置き、累積構成比で段階に分類して重点商品を管理する"},{"id":"d","text":"複数の調査データを要因別に区切り、集計表で販売状況を比較する"}]', '"c"', 'ABC分析は金額などの累積構成比で対象を重要度別に分け、重点管理に使う。

中文解析：ABC 分析按销售额或利润额排序，再按累计占比分层，找出应优先管理的商品。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=33', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 76, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=33', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q76' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q77', 'exam-fe', 'ゲーム理論', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問77・学習用改編】次の業務のうち、ゲーム理論を活用して検討するのに適しているものはどれか。', '[{"id":"a","text":"催事場に設ける入場ゲート数を決める"},{"id":"b","text":"よく売れる商品の要因を分析する"},{"id":"c","text":"競合企業も営業している地域の販売戦略を決める"},{"id":"d","text":"新商品の需要を見積もる"}]', '"c"', '競合が取る戦略も自社の利益に影響し、自社の選択も競合へ影響するので、相互依存をゲームとして扱える。

中文解析：制定竞争地区的销售策略时，各方的选择相互影响收益，适合用博弈论分析。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=34', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 77, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q77' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q78', 'exam-fe', '目標利益を満たす売上高', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問78・学習用改編】売上高100百万円に対する変動費は60百万円で、固定費は30百万円。変動費率と固定費が一定なら、利益18百万円を得るために必要な売上高は何百万円か。', '[{"id":"a","text":"108"},{"id":"b","text":"120"},{"id":"c","text":"156"},{"id":"d","text":"180"}]', '"b"', '限界利益率は1−60/100=0.4。固定費と目標利益を足した48百万円を0.4で割ると120百万円。

中文解析：边际贡献率是 40%；要覆盖 30 百万固定成本并获得 18 百万利润，销售额需 48÷0.4=120 百万。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=34', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 78, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q78' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220612-q79', 'exam-fe', '労働者派遣の関係（出題当時）', 'standard', 'single_choice', '【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-06-12 問79・学習用改編】原図には派遣元企業、派遣先企業と労働者の三者がある。実線が結ぶ派遣先企業と労働者の間は、2022年の原問でどの関係に当たるか。', '[{"id":"a","text":"請負契約関係"},{"id":"b","text":"雇用契約関係"},{"id":"c","text":"指揮命令関係"},{"id":"d","text":"労働者派遣契約関係"}]', '"c"', '典型的な労働者派遣では雇用契約は派遣元と結び、就業時の指揮命令は派遣先が行う。本問は出題当時の区分の確認である。

中文解析：典型派遣中，劳动者与派遣公司签劳动合同，到派遣用工单位后接受其工作指挥。这是对该历史试题的解释。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=34', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 79, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q79' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-06-12', 80, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20200726-q80' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';
