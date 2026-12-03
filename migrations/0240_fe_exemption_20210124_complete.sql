-- IPA FE 科目A免除 修了認定試験 2021-01-24 (fiscal year 2020): 79 source-reviewed missing paper positions.
-- Requires the June paper's approved migration 0239 for shared canonical IDs.
-- Official originals are linked; attributed educational adaptations, no scanned pages rehosted.
-- Source reuse/attribution terms https://www.ipa.go.jp/shiken/faq.html
-- INSERT only; old source occurrences and learner records are preserved.

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 1, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=3', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20230122-q01' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q02', 'exam-fe', 'ド・モルガンの法則', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問2・学習用改編】¬は否定、·は論理積、＋は論理和とする。¬[(¬A＋B)·(A＋¬C)] に等しい式はどれか。', '[{"id":"a","text":"A·¬B＋¬A·C"},{"id":"b","text":"¬A·B＋A·¬C"},{"id":"c","text":"(A＋¬B)·(¬A＋C)"},{"id":"d","text":"(¬A＋B)·(A＋¬C)"}]', '"a"', '全体の積を否定すると二因子の否定の論理和。各因子に再度適用して A·¬B＋¬A·C を得る。

中文解析：按德摩根律，先把积的否定化为两个否定项的和，再分别展开。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=3', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 2, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=3', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q02' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 3, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=4', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q04' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 4, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=5', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問4・学習用改編】AIのディープラーニングを説明するのはどれか。","options":[{"id":"a","text":"ニューラルネットを多層にして複雑な判断に必要な特徴を学ぶ"},{"id":"b","text":"外れ値を除きながら繰返し分析し、未知の規則や仮説を探す"},{"id":"c","text":"三段論法・統計・パターン認識の組合せそのものを指す"},{"id":"d","text":"規則で表現された知識から演繹推論で結論を導く"}],"explanation":"多層のニューラルネットワークを用いる点が、原問のディープラーニングの特徴。\n\n中文解析：深度学习使用多层神经网络学习复杂特征，并不等同于基于规则的演绎推理。"}'
FROM questions WHERE id='fe-exempt-2022-20220612-q06' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q05', 'exam-fe', '有限オートマトンの偶奇', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問5・学習用改編】初期・受理状態を「偶」、他方を「奇」とする。図で偶から偶は0、偶から奇は1。奇から偶の遷移ラベルaと、奇での自己ループのラベルbは何か。1を偶数個含むビット列だけを受理する。', '[{"id":"a","text":"(0,0)"},{"id":"b","text":"(0,1)"},{"id":"c","text":"(1,0)"},{"id":"d","text":"(1,1)"}]', '"c"', '1が来るたびに個数の偶奇が反転し、0なら変わらない。したがって奇→偶は1、奇→奇は0。

中文解析：读入 1 时奇偶翻转，读入 0 时保持不变，因此 a=1、b=0。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=5', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 5, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=5', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q05' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q06', 'exam-fe', '逆ポーランド表記', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問6・学習用改編】次の式と後置記法の組のうち正しいものはどれか。', '[{"id":"a","text":"((a+b)*c)−d ↔ abc*+d−"},{"id":"b","text":"(a+(b*c))−d ↔ ab+c*d−"},{"id":"c","text":"(a+b)*(c−d) ↔ abc*d−+"},{"id":"d","text":"a+(b*(c−d)) ↔ abcd−*+"}]', '"d"', '後置記法は演算子を対象の後ろに置く。最後の選択肢では c d −、b とその結果の *、最後に a との + の順になる。

中文解析：后缀表达式的运算符放在操作数之后，末项依次完成 c−d、乘 b、再加 a。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=6', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 6, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=6', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q06' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 7, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=6', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q07' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q08', 'exam-fe', 'クイックソート', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問8・学習用改編】クイックソートの動作として正しい記述はどれか。', '[{"id":"a","text":"基準を一つ選んで大小に分け、各部分で分割を繰り返す"},{"id":"b","text":"残った中で最小の要素を順に取り出す"},{"id":"c","text":"処理済みの整列部分に一要素ずつ正しい位置で挿入する"},{"id":"d","text":"隣どうしを比較し、順序が逆なら交換する"}]', '"a"', 'ピボットを用いた分割を小さな区間に対して再帰的に行うのがクイックソート。

中文解析：快速排序围绕枢轴分区，再递归排序各分区；其他选项分别描述选择、插入、冒泡。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=7', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 8, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=7', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q08' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q09', 'exam-fe', '衝突時のハッシュ位置', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問9・学習用改編】初期値0のA[0]〜A[9]へ 16,43,73,24,85 をこの順に入れる。各値xの候補は x mod 10、(x+1) mod 10、(x+4) mod 10 の順で、最初に空いている位置に置く。85の格納先はどれか。', '[{"id":"a","text":"A[3]"},{"id":"b","text":"A[5]"},{"id":"c","text":"A[6]"},{"id":"d","text":"A[9]"}]', '"d"', '先行する値は16→6、43→3、73→4、24→5。85では5と6が使用済みなので9。

中文解析：前四个数已占 6、3、4、5。85 的首选 5 和次选 6 都被占用，因此落在 9。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=7', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 9, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=7', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q09' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q10', 'exam-fe', '減算による互除法', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問10・学習用改編】L=876、S=204から始め、比較のたびに L＞SならL←L−S、L＜SならS←S−L、等しければ終了する。等しいことを確かめる最後の判定も含めて、比較は何回か。', '[{"id":"a","text":"4"},{"id":"b","text":"9"},{"id":"c","text":"10"},{"id":"d","text":"11"}]', '"d"', '比較のたびに大きい側を減らす。10回の減算後に(12,12)になり、11回目の比較で終了する。

中文解析：循环做了 10 次减法，两数都变成 12，第 11 次比较确认相等。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=8', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 10, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=8', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q10' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 11, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=8', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q11' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q12', 'exam-fe', '外部割込み', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問12・学習用改編】プロセッサで外部割込みの要因になるものはどれか。', '[{"id":"a","text":"主記憶にない仮想ページにアクセスする"},{"id":"b","text":"システムコール命令を発行する"},{"id":"c","text":"ゼロ除算を実行する"},{"id":"d","text":"入出力機器が処理の終了を通知する"}]', '"d"', '外部機器から非同期に通知される入出力完了が外部割込み。例外やシステムコールとは発生元が異なる。

中文解析：I/O 完成由外设异步通知；缺页、除零和系统调用由指令执行过程引起。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=9', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 12, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=9', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q12' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q13', 'exam-fe', 'キャッシュ書込み方針', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問13・学習用改編】CPUキャッシュについて適切な説明はどれか。', '[{"id":"a","text":"キャッシュミスの度に、プログラムが割込みで主記憶から転送する"},{"id":"b","text":"主記憶と仮想記憶の容量差を埋める目的の記憶である"},{"id":"c","text":"書込み時に主記憶も同時に更新する方式と、キャッシュから追い出すときに反映する方式がある"},{"id":"d","text":"半導体メモリの高速化によりキャッシュの必要性は低くなっている"}]', '"c"', '同時更新はライトスルー、変更された行を後で下位へ反映するのがライトバック。

中文解析：直写会同时更新下级存储；回写可在缓存行换出时再写回。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=9', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 13, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=9', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q13' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q14', 'exam-fe', 'ディスクストライピング', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問14・学習用改編】一定長のデータブロックを複数の磁気ディスクへ分散し、並列アクセスで高速化する方式はどれか。', '[{"id":"a","text":"ディスクアットワンス"},{"id":"b","text":"ディスクキャッシュ"},{"id":"c","text":"ディスクストライピング"},{"id":"d","text":"ディスクミラーリング"}]', '"c"', 'ストライピングではブロックを複数ドライブに分散する。ミラーリングは複製による冗長性が目的。

中文解析：条带化把连续数据块分布在多个磁盘上，以并行 I/O 提升速度。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=9', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 14, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=9', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q14' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 15, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=10', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20230122-q15' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q16', 'exam-fe', 'キャパシティプランニング', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問16・学習用改編】監視してきた既存システムに新業務を加える。作業を①構成の妥当性を評価して見直す、②サーバ台数・分散処理など構成案を作る、③既存の性能と環境を把握する、④想定処理量など新業務の要件を調べる、としたとき適切な順序はどれか。', '[{"id":"a","text":"③→②→④→①"},{"id":"b","text":"③→④→②→①"},{"id":"c","text":"④→②→①→③"},{"id":"d","text":"④→③→①→②"}]', '"b"', '現状と追加要件を把握してから構成案を作り、その案を最後に評価する。

中文解析：先掌握现状和新需求，再拟定容量方案，最后评估与调整。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=10', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 16, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=10', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q16' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q17', 'exam-fe', '仮想記憶のスラッシング', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問17・学習用改編】仮想記憶で多重度を高くした結果、ページの入出が頻発して処理速度が急に低下した。この現象は何か。', '[{"id":"a","text":"オーバレイ"},{"id":"b","text":"スラッシング"},{"id":"c","text":"メモリコンパクション"},{"id":"d","text":"ロールアウト"}]', '"b"', '実行よりページ交換に時間が費やされる現象をスラッシングと呼ぶ。

中文解析：系统大部分时间花在页面换入换出而非实际执行，这就是抖动。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=11', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 17, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=11', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q17' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q18', 'exam-fe', 'LRUの追跡', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問18・学習用改編】最初は空の4枠にページ1,2,3,4,5,2,1,3,2,6をこの順に参照する。LRUで6を読むときに追い出されるページはどれか。', '[{"id":"a","text":"1"},{"id":"b","text":"2"},{"id":"c","text":"4"},{"id":"d","text":"5"}]', '"d"', '6直前の最近使用順を古い方から並べると5,1,3,2。最古の5を置換する。

中文解析：在读 6 前，驻留页按最后使用时间从旧到新为 5、1、3、2，故淘汰 5。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=11', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 18, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=11', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q18' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q19', 'exam-fe', 'OSSと再配布（出題当時）', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問19・学習用改編】OSIのオープンソース定義に関する旧試験の問題として、一般的な扱いを正しく述べているのはどれか。', '[{"id":"a","text":"特定業界向けのOSSは、その業界だけにソースの公開範囲を限定できる"},{"id":"b","text":"OSSを変更して配る場合には、すべてのOSSで必ず同一ライセンスの適用が必要である"},{"id":"c","text":"原開発者は第三者が再配布するたびにライセンス料を請求できる"},{"id":"d","text":"社内利用など変更後のプログラムを再配布しない場合、変更箇所のソースコードを一般へ公開する必要はない"}]', '"d"', '原問は社内使用と一般再配布を区別する。具体的な公開義務は個々のライセンス条項を確認し、原問の一般論を個別事案の判断に置き換えない。

中文解析：本题区分内部使用与对外再分发。实际有无披露义务，应核对具体许可证及使用方式。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=11', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 19, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=11', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q19' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q20', 'exam-fe', 'D/A変換器のLSB', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問20・学習用改編】8ビットD/A変換器で入力0のとき0V、入力128のとき2.5Vとなる。線形として最下位1ビット分の出力変化は何Vか。', '[{"id":"a","text":"2.5/128"},{"id":"b","text":"2.5/255"},{"id":"c","text":"2.5/256"},{"id":"d","text":"2.5/512"}]', '"a"', '128刻みで2.5V上がるため、1刻みの変化は2.5/128V。

中文解析：128 个步进对应 2.5 V，每个步进为 2.5/128 V。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=12', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 20, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=12', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q20' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q21', 'exam-fe', 'SRAMセル', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問21・学習用改編】電源が供給される間、フリップフロップ型の回路でビットを保持するメモリはどれか。', '[{"id":"a","text":"DRAM"},{"id":"b","text":"EEPROM"},{"id":"c","text":"SDRAM"},{"id":"d","text":"SRAM"}]', '"d"', 'SRAMはラッチ等で状態を保つ。DRAMの容量素子のような周期的なリフレッシュは要らない。

中文解析：SRAM 以双稳态电路存储位，无需像 DRAM 那样定期刷新。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=12', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 21, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=12', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q21' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q22', 'exam-fe', '半加算器', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問22・学習用改編】1ビット入力x,yを半加算する。図では両入力が素子AとBに入り、Aは和の下位ビットzを、Bは桁上がりcを出力する。素子AとBの組はどれか。', '[{"id":"a","text":"XOR、AND"},{"id":"b","text":"NAND、NOR"},{"id":"c","text":"NOR、XOR"},{"id":"d","text":"AND、OR"}]', '"a"', '和の下位ビットは入力の片方だけが1のとき1。桁上がりは両方が1の場合だけ発生する。

中文解析：半加器的低位和是异或；只有两输入都为 1 才进位，因此进位是与。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=12', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 22, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=12', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q22' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 23, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=13', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-ipa-sample-2022-a-020' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q24', 'exam-fe', 'H.264/AVC', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問24・学習用改編】H.264（MPEG-4 AVC）はどういう規格か。', '[{"id":"a","text":"動画・音声のストリーミング配信を制御する通信方式"},{"id":"b","text":"ビデオ会議で双方向配信を制御する通信方式"},{"id":"c","text":"電子番組案内の番組メタデータ記述方式"},{"id":"d","text":"ワンセグやインターネット等で使う動画の圧縮符号化方式"}]', '"d"', 'AVCは動画の符号化・圧縮規格。配信制御方式でも番組メタデータ形式でもない。

中文解析：H.264/AVC 是视频编码与压缩标准，不是流媒体控制协议或节目元数据格式。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=13', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 24, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=13', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q24' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q25', 'exam-fe', 'ストアドプロシージャ', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問25・学習用改編】DBMSに処理のまとまりを登録してストアドプロシージャとして呼び出す利点はどれか。', '[{"id":"a","text":"アプリとDBMSが通信でやり取りする要求数や通信量を減らせる"},{"id":"b","text":"一連の処理をまとめるだけでDBMSの実行計画数が必ず減る"},{"id":"c","text":"一括化するだけでDBMSの必要バッファ数が必ず減る"},{"id":"d","text":"格納ディスクの入出力回数が必ず減る"}]', '"a"', '複数の処理をDBMS側でまとめて呼び出せば、アプリとの要求・応答の往復を省けることがある。

中文解析：将一组操作封装在数据库侧可能减少通信往返，但不必然减少执行计划、缓冲区或磁盘 I/O。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=13', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 25, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=13', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q25' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q26', 'exam-fe', '会計データモデルと複式記録', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問26・学習用改編】勘定コードは208=売上、510=現金、511=預金、812=旅費。一取引の借方合計と貸方合計は等しい。2020-04-04にA社への現金売上5万円を記録する取引0122では、移動表に (208,貸方,50000,0122) がある。もう一方の移動行は (a,b,50000,0122)。別の取引0124（同日、同じ摘記）には現金貸方と旅費借方の行が既にある。a,bの組はどれか。', '[{"id":"a","text":"208、貸方"},{"id":"b","text":"208、借方"},{"id":"c","text":"510、貸方"},{"id":"d","text":"510、借方"}]', '"d"', '現金売上は現金を借方、売上を貸方に計上する。適用対象は行が同じ取引番号0122の組。

中文解析：现金销售使现金增加，借记现金 510，贷记销售 208。必须按交易编号而非日期匹配两行。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=14', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 26, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=14', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q26' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q27', 'exam-fe', '正規化と推移従属', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問27・学習用改編】従業員番号を主キーとする表があり、列は氏名、入社年、職位、職位手当。例として部長の手当は90,000、課長は50,000で、職位が同じ従業員の手当は同じとする。この表はどこまで正規化されているか。', '[{"id":"a","text":"第2正規形"},{"id":"b","text":"第3正規形"},{"id":"c","text":"第4正規形"},{"id":"d","text":"非正規形"}]', '"a"', '単一列の主キーなので部分従属はないが、従業員番号→職位→職位手当の推移従属がある。第3正規形には達していない。

中文解析：主键只有一列，没有部分依赖；但岗位津贴通过岗位传递依赖于员工编号，因此只到第二范式。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=15', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 27, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=15', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q27' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q28', 'exam-fe', '内部結合の結果', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問28・学習用改編】注文（製品コード,数量）は P2/120、P1/100、P4/50、P8/80、P1/100、P3/70。製品表はP1=PC、P2=テレビ、P3=掃除機、P4=冷蔵庫、P5=エアコン、P6=電話機、P7=時計。製品コードを等号で内部結合して製品名と数量だけを選ぶ。次のうち結果の行の組（行順不問）はどれか。', '[{"id":"a","text":"テレビ120、PC100、冷蔵庫50、掃除機70"},{"id":"b","text":"テレビ120、PC200、冷蔵庫50、掃除機70"},{"id":"c","text":"テレビ120、PC100、冷蔵庫50、PC100、掃除機70"},{"id":"d","text":"テレビ120、PC100、冷蔵庫50、NULL80、PC100、掃除機70"}]', '"c"', '製品表にないP8は内部結合で落ちる。DISTINCTや集計をしないので、P1の二行は両方残る。

中文解析：内连接去掉找不到产品的 P8；没有去重或聚合，所以 PC100 出现两次。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=16', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 28, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=16', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q28' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 29, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q27' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q30', 'exam-fe', '回線利用率', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問30・学習用改編】10 Mbit/sの回線で、平均1 MBのファイルを10秒ごとに送る。ファイルサイズの20%を制御情報として加えるとき、回線の平均利用率は何%か。', '[{"id":"a","text":"12"},{"id":"b","text":"6.4"},{"id":"c","text":"8.0"},{"id":"d","text":"9.6"}]', '"d"', '1回の通信量は1×8×1.2=9.6 Mbit。10秒で使える100 Mbitに対して9.6%。

中文解析：每 10 秒传 9.6 Mbit（含开销），线路在 10 秒内可传 100 Mbit，利用率 9.6%。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=17', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 30, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q30' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q31', 'exam-fe', '異種LANの相互接続', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問31・学習用改編】異なるLANシステムを接続し、OSI参照モデルでトランスポート層以上の違いを吸収してプロトコルを変換する機器はどれか。', '[{"id":"a","text":"ゲートウェイ"},{"id":"b","text":"ブリッジ"},{"id":"c","text":"リピータ"},{"id":"d","text":"ルータ"}]', '"a"', '異なる上位手順の変換はゲートウェイが行う。ルータは主にネットワーク層で経路を選ぶ。

中文解析：网关在此指可转换传输层及以上协议的设备；路由器主要在网络层转发。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=17', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 31, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q31' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q32', 'exam-fe', 'IPv4 NAT', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問32・学習用改編】インターネットに接続するIPv4ルータのNATの働きはどれか。', '[{"id":"a","text":"取得したWebコンテンツをキャッシュする"},{"id":"b","text":"通過するパケットを調べて攻撃を検出する"},{"id":"c","text":"決められた端末宛ての通信だけを通す"},{"id":"d","text":"内部のプライベートアドレスとインターネット側アドレスを対応付けて変換する"}]', '"d"', 'NATはネットワークアドレス変換。キャッシュ、侵入検知、フィルタリングとは別の機能である。

中文解析：NAT 将内外网络中的地址进行映射和转换，不是内容缓存或入侵检测。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=18', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 32, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=18', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q32' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q33', 'exam-fe', 'サブネットアドレス', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問33・学習用改編】端末のIPv4アドレスが10.170.70.19、サブネットマスクが255.255.255.240である。ネットワークアドレスはどれか。', '[{"id":"a","text":"10.170.70.0"},{"id":"b","text":"10.170.70.16"},{"id":"c","text":"10.170.70.31"},{"id":"d","text":"10.170.70.255"}]', '"b"', 'マスクは /28。末尾19と240のビットANDは16になる。31はこの範囲のブロードキャストアドレス。

中文解析：用地址与掩码按位与。末字节 19 AND 240=16；31 是该子网的广播地址。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=18', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 33, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=18', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q33' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q34', 'exam-fe', 'ネットワーク管理プロトコル', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問34・学習用改編】TCP/IPネットワークで機器の状態や障害情報を収集し、機器を監視するための管理用プロトコルはどれか。', '[{"id":"a","text":"NNTP"},{"id":"b","text":"NTP"},{"id":"c","text":"SMTP"},{"id":"d","text":"SNMP"}]', '"d"', 'SNMPは管理対象機器の状態や統計の取得、通知などに使われる。

中文解析：SNMP 用于查询和监控网络设备；NTP 用于时间同步，SMTP 用于邮件发送。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=18', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 34, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=18', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q34' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 35, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q35' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q36', 'exam-fe', 'WPA3の対象', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問36・学習用改編】WPA3が保護する対象として正しいものはどれか。', '[{"id":"a","text":"HTTPの暗号化規格"},{"id":"b","text":"TCP/IP全体の汎用暗号化規格"},{"id":"c","text":"Webサーバ証明書の規格"},{"id":"d","text":"無線LANのセキュリティ規格"}]', '"d"', 'WPA3はWi-Fiネットワークの認証・暗号化を扱う。アプリケーション層のTLSとは異なる。

中文解析：WPA3 是 Wi‑Fi 安全标准，不是 HTTP 加密协议或 Web 证书规范。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=19', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 36, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q36' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q37', 'exam-fe', 'チャレンジ応答認証', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問37・学習用改編】認証方式の説明のうち、サーバのチャレンジに対する応答で本人確認する例はどれか。', '[{"id":"a","text":"固定したパスワードをTLSで暗号化して送る"},{"id":"b","text":"毎回同じ端末番号を秘密鍵で処理して送る"},{"id":"c","text":"トークンに都度表示される値をワンタイムパスワードとして送る"},{"id":"d","text":"その回のランダム値をサーバが提示し、利用者側は秘密情報に基づく応答を返す"}]', '"d"', 'サーバがセッションごとに変わるチャレンジを示し、対応する応答を検証するのがこの方式。

中文解析：挑战应答由服务器发出本次挑战，并验证依据秘密信息计算的响应；不是直接发送固定密码。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=19', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 37, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q37' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q38', 'exam-fe', '検体の動的解析', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問38・学習用改編】セキュリティ調査で検体を調べる方法のうち、動的解析に分類されるものはどれか。', '[{"id":"a","text":"既知の検体のハッシュ値と突き合わせる"},{"id":"b","text":"隔離された解析環境で検体が示す動作や通信の観測結果を調べる"},{"id":"c","text":"実行せずコードを読み解いて機能を調べる"},{"id":"d","text":"ファイルの拡張子とヘッダ形式の食い違いを調べる"}]', '"b"', '動的解析は検体が動作した結果を観察する。ハッシュ、形式、コードを実行せずに調べる手法とは区別する。

中文解析：动态分析看的是样本运行时的行为；哈希比对和不运行程序的代码检查不属于动态分析。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=20', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 38, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=20', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q38' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 39, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=20', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q40' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q40', 'exam-fe', 'SIEMの役割', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問40・学習用改編】情報セキュリティ運用でSIEMが担当する機能はどれか。', '[{"id":"a","text":"隔離した実行環境でファイルの振る舞いを観測する"},{"id":"b","text":"異なる機器から集めたログやイベントを関連付け、調査・対応を支援する"},{"id":"c","text":"通信機器を集中制御してネットワーク構成と設定を変更する"},{"id":"d","text":"アプリケーションの種類を特定して通信を許可・遮断する"}]', '"b"', 'SIEMはログ等を集約して相関分析し、セキュリティ運用担当者が対応しやすくする。

中文解析：SIEM 集中收集日志并关联事件，帮助安全人员发现和处理异常。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=21', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 40, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=21', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q40' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 41, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=21', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-ipa-sample-2022-a-036' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q42', 'exam-fe', '防御的ソフトウェア試験', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問42・学習用改編】次のうち、ソフトウェアを防御目的で検査するファジングに相当するものはどれか。', '[{"id":"a","text":"ネットワーク応答から稼働するサービスを把握する"},{"id":"b","text":"システムログ・操作履歴から既存ファイルの不正変更を検知する"},{"id":"c","text":"検査対象のソフトウェアに多様な試験入力を与え、異常な動作がないか確かめる"},{"id":"d","text":"通過通信を既知の攻撃の特徴と照合し警告する"}]', '"c"', 'ファジングは入力の多様性と異常の観測を組み合わせる品質・防御テスト。ログ監査やネットワーク監視とは異なる。

中文解析：模糊测试通过多样化测试输入观察异常；它不同于日志审计或监控网络流量。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=22', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 42, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=22', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q42' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 43, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=22', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q43' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q45', 'exam-fe', 'E-R図の表現対象', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問45・学習用改編】E-R図の関連が主に結び付ける対象はどれか。', '[{"id":"a","text":"実体と実体"},{"id":"b","text":"実体の型と一つのインスタンス"},{"id":"c","text":"データと処理の手順"},{"id":"d","text":"処理と処理"}]', '"a"', 'E-R図はデータの世界を実体とそれら相互の関連として表す。処理順は別の図で表現する。

中文解析：E-R 图用实体及实体间关系来描述数据，不是处理流程图。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=23', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 45, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=23', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q45' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q46', 'exam-fe', 'モジュール結合度', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問46・学習用改編】二つのモジュール間の結合を最も弱くできる方法はどれか。', '[{"id":"a","text":"一つのモジュールに多くの機能を統合する"},{"id":"b","text":"必要なデータ項目だけを引数で受け渡す"},{"id":"c","text":"グローバル領域を設けてデータを共有する"},{"id":"d","text":"呼出し先の内部ロジックを制御する引数を渡す"}]', '"b"', '必要情報だけを引数で渡すデータ結合は、共有領域を使う共通結合や制御結合より依存が小さい。

中文解析：仅传递所需的数据参数可降低依赖，不必共享全局数据或控制对方内部逻辑。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=23', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 46, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=23', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q46' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q47', 'exam-fe', '状態遷移図の適用', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問47・学習用改編】設計に状態遷移図を使うのが最も適したシステムはどれか。', '[{"id":"a","text":"月末と決算に在庫を集計する"},{"id":"b","text":"毎日リソース稼働実績を帳票に出す"},{"id":"c","text":"検針値から水道料金を計算する"},{"id":"d","text":"センサーの情報に応じて温室の制御状態を切り替える"}]', '"d"', 'センサー値などのイベントにより異なる運転状態へ移る対象には、状態遷移図が適する。

中文解析：温室控制要根据传感输入切换运行状态，适合用状态转换图建模。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=24', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 47, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q47' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q48', 'exam-fe', '複数条件網羅', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問48・学習用改編】処理1の後に (A>6) OR (B=0) を判断し、真の場合だけ処理2を実施する。判定条件網羅のテストは (A,B)=(4,1),(5,0)。原子条件の全真偽組合せを覆うため追加する二組はどれか。', '[{"id":"a","text":"(3,0) と (7,2)"},{"id":"b","text":"(3,2) と (8,0)"},{"id":"c","text":"(4,0) と (8,0)"},{"id":"d","text":"(7,0) と (8,2)"}]', '"d"', '既存は(偽,偽)と(偽,真)。残る(真,真)と(真,偽)を両方満たすのはD。

中文解析：现有测试只覆盖 A>6 为假的两种组合；补 (7,0) 和 (8,2) 才能覆盖剩下两种。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=24', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 48, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q48' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 49, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q49' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 50, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問50・学習用改編】既存のソースコードや目的コードを解析し、設計や仕様に関する情報を取り出す手法はどれか。","options":[{"id":"a","text":"リエンジニアリング"},{"id":"b","text":"リストラクチャリング"},{"id":"c","text":"リバースエンジニアリング"},{"id":"d","text":"リファクタリング"}],"explanation":"実装から仕様・設計という上位の情報を取り戻す方向がリバースエンジニアリング。\n\n中文解析：逆向工程由已经存在的实现推导设计、规格等上层信息，不以改写代码为目的。"}'
FROM questions WHERE id='fe-exempt-2020-20200726-q50' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 51, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-ipa-sample-2022-a-042' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 52, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q52' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 53, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=26', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20230122-q52' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q54', 'exam-fe', '工程別の要員追加効果', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問54・学習用改編】設計、作成・単体テスト、結合テストを順番に実施する。上級者換算の工数は順に6、12、12人月。現状の（上級者数、初級者数）は(2,0)、(2,2)、(2,0)。作成・単体テストでは上級者一人が初級者二人分の生産性。各人は月1人月を投入し、各工程に上級者を一人ずつ加えると、全工期が何か月縮むか。', '[{"id":"a","text":"1"},{"id":"b","text":"2"},{"id":"c","text":"3"},{"id":"d","text":"4"}]', '"d"', '現状は6/2＋12/3＋12/2＝13か月。追加後は6/3＋12/4＋12/3＝9か月。差は4か月。

中文解析：三阶段原需 3、4、6 个月，增员后需 2、3、4 个月，总计节省 4 个月。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=27', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 54, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q54' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q55', 'exam-fe', 'SLA稼働率', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問55・学習用改編】営業日が週5日で、提供時間は各日9時から19時。提供時間中に計画停止はなく、サービス停止は週2回以下かつ合計1時間以内。合意条件から求めた稼働率の下限はどれか。', '[{"id":"a","text":"96.0%以上"},{"id":"b","text":"97.8%以上"},{"id":"c","text":"98.0%以上"},{"id":"d","text":"99.8%以上"}]', '"c"', '提供予定は週50時間で、最長停止は1時間。最低でも49/50＝98%の稼働となる。

中文解析：每周应服务 50 小时，最多停 1 小时，最低可用率为 49/50=98%。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=27', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 55, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q55' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 56, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=28', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20221211-q57' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 57, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=28', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q57' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q58', 'exam-fe', 'システムテストの監査', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問58・学習用改編】システムテストの計画・実施を監査する際に、優先して確かめる項目はどれか。', '[{"id":"a","text":"テストケースが適切に網羅されている"},{"id":"b","text":"テスト計画を利用部門責任者だけが承認した"},{"id":"c","text":"実業務そのものの環境でテストした"},{"id":"d","text":"利用部門の担当者だけがテストを実施した"}]', '"a"', '関係する要件・条件がテストケースで十分覆われているかは重要な確認事項。単独部門による実施や本番環境は一般的な必須条件ではない。

中文解析：系统测试审计应重视用例是否覆盖关键需求与条件，而不是要求单一部门或直接在生产环境执行。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=28', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 58, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=28', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q58' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 59, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=29', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q58' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 60, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=29', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q60' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 61, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=30', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問61・学習用改編】ソフトウェア設計の考え方であるSOAを説明したものはどれか。","options":[{"id":"a","text":"営業にITを用い、商談の効率や品質を高める"},{"id":"b","text":"中核以外の社内業務を委託して経営資源を集中する"},{"id":"c","text":"コストや品質を改善するため既存業務プロセスを設計し直す"},{"id":"d","text":"機能をサービスと呼ぶ部品に分け、それらを組み合わせてシステムを作る"}],"explanation":"SOAはサービス指向アーキテクチャ。独立したサービスを組み合わせて業務機能を構成する。\n\n中文解析：SOA 把应用功能视为可组合的服务，再通过服务组合构建系统。"}'
FROM questions WHERE id='fe-exempt-2020-20201213-q62' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 62, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=30', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q63' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 63, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=31', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問63・学習用改編】企業がマーケティングでビッグデータを活用する。データの特徴に即した取扱いはどれか。","options":[{"id":"a","text":"ソーシャルメディアの利用者から寄せられた商品の不満は、分析対象としない"},{"id":"b","text":"蓄積データに加えWebサイトのアクセス履歴などリアルタイム性の高いデータも扱う"},{"id":"c","text":"全体像を見るため無作為抽出した一部だけを分析の対象とする"},{"id":"d","text":"音声や画像は非構造化データなので分析の対象としない"}],"explanation":"データの量だけでなく、到着の速さや、構造化・非構造化を含む形式の多様さも扱う。\n\n中文解析：大数据不只指数量，还强调速度与多样性，可以同时纳入历史和实时数据。"}'
FROM questions WHERE id='fe-exempt-2022-20220724-q63' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 64, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=31', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q64' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 65, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=31', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問65・学習用改編】UMLで、業務要件の処理フローを表現するときに、分岐、並行処理、同期を表せる図はどれか。","options":[{"id":"a","text":"アクティビティ図"},{"id":"b","text":"クラス図"},{"id":"c","text":"状態マシン図"},{"id":"d","text":"ユースケース図"}],"explanation":"アクティビティ図は一連の業務を実行の流れとして描き、判断、並列化・合流なども表現する。\n\n中文解析：活动图可以表示业务流的分支、并行以及汇合，不是类结构或用例图。"}'
FROM questions WHERE id='fe-exempt-2021-20210613-q64' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 66, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=32', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20230122-q66' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q67', 'exam-fe', 'BSCの戦略マップ', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問67・学習用改編】バランススコアカードにおける戦略マップの説明はどれか。', '[{"id":"a","text":"二つの市場評価軸で自社製品の位置を描く"},{"id":"b","text":"財務、顧客、内部プロセス、学習と成長の視点から課題・施策・目標の因果関係を示す"},{"id":"c","text":"市場の魅力度と優位性の二軸によって事業を四つのセルに分ける"},{"id":"d","text":"狙う顧客、使う経営資源、提供する製品やサービスの組合せを示す"}]', '"b"', '戦略マップはBSCの視点をまたいで、行動が顧客価値や財務結果につながる因果関係を整理する。

中文解析：战略地图以平衡计分卡的四个视角连接举措和目标，描绘因果关系。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=32', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 67, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=32', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q67' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 68, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=32', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20230122-q68' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q69', 'exam-fe', 'プロダクトイノベーション', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問69・学習用改編】技術を経営に活用する場面で、プロダクトイノベーションとはどれか。', '[{"id":"a","text":"新商品や他社と差別化できる商品を生み出す"},{"id":"b","text":"技術開発成果によって事業利益を得ること全般"},{"id":"c","text":"技術を軸に事業を戦略的に運営すること全般"},{"id":"d","text":"既存の業務プロセスを抜本的に改革する"}]', '"a"', 'プロダクトは提供する製品・サービスに焦点を当てる。作り方や業務手順の革新はプロセスイノベーション。

中文解析：产品创新针对对外提供的产品或服务；革新生产或作业方式属于流程创新。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=33', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 69, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=33', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q69' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 70, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=33', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q72' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q71', 'exam-fe', '逆オークション', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問71・学習用改編】ネット上で買い手が欲しい商品と購入条件を示し、複数または一つの売り手が応じる取引方式はどれか。', '[{"id":"a","text":"BtoB"},{"id":"b","text":"GtoC"},{"id":"c","text":"逆オークション"},{"id":"d","text":"バーチャルモール"}]', '"c"', '通常のオークションと違い、ここでは買い手が条件を提示し、売り手が供給条件や価格を提案する。

中文解析：反向拍卖由采购方先提出所需商品和条件，再由供应商响应或竞价。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=33', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 71, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=33', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q71' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 72, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問72・学習用改編】オンライン販売におけるロングテール現象はどれか。","options":[{"id":"a","text":"テキスト・画像などの制作物を一括管理して配信する"},{"id":"b","text":"少量しか売れない商品を集計すると、売上全体に対して無視できない比率を占める"},{"id":"c","text":"商品への紹介リンクから購買が起きた場合に紹介料が発生する"},{"id":"d","text":"卸売業者が顧客へ直送するため、販売者が在庫を持たずに済む"}],"explanation":"個別には低頻度の商品でも、種類が多ければ合計が大きくなる。売上分布の長い裾に着目する。\n\n中文解析：单品销量小的长尾商品品类很多，合计贡献仍可占总销售的显著比例。"}'
FROM questions WHERE id='fe-exempt-2020-20200614-q74' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 73, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q74' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 74, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20221211-q74' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 75, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2022-20220612-q76' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q76', 'exam-fe', 'OC曲線', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問76・学習用改編】抜取り検査で、ロットの不良率とそのロットが合格する確率の関係を表す曲線はどれか。', '[{"id":"a","text":"OC曲線"},{"id":"b","text":"ゴンペルツ曲線"},{"id":"c","text":"バスタブ曲線"},{"id":"d","text":"ロジスティック曲線"}]', '"a"', 'OCは検査特性曲線。定められた抜取り方式の下で、不良率ごとの合格確率を示す。

中文解析：抽样检验的 OC 曲线显示不同批次不良率下的接受概率。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=35', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 76, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q76' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q77', 'exam-fe', '投資利益率の定義', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問77・学習用改編】投資評価の指標ROIを説明しているのはどれか。', '[{"id":"a","text":"期間内の現金収支を現在価値へ換算して合計する"},{"id":"b","text":"割引後の現金収支の合計がゼロになる割引率を求める"},{"id":"c","text":"利益額を投資額で割って、投資に対する収益性を評価する"},{"id":"d","text":"便益で初期投資を回収するまでの期間を評価する"}]', '"c"', 'ROIは利益の対投資比率。AはNPV、BはIRR、Dは投資回収期間を表す。

中文解析：ROI 用利润除以投资；其余选项分别说明净现值、内部收益率、回收期。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=36', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 77, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=36', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q77' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q78', 'exam-fe', '先入先出法の期末評価', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問78・学習用改編】期首は10個・単価10千円。仕入は時系列順に4月1個・11千円、6月2個・12千円、7月3個・13千円、9月4個・14千円。期末在庫が12個のとき、FIFOで計算した期末評価額は何千円か。', '[{"id":"a","text":"132"},{"id":"b","text":"138"},{"id":"c","text":"150"},{"id":"d","text":"168"}]', '"c"', '20個から古い8個が先に出る。期首層の残り2個と各仕入の全数量を評価すると20＋11＋24＋39＋56＝150千円。

中文解析：20 件商品销售了 8 件，先从最旧的期初库存扣除。期末余下各批价值相加为 150 千日元。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=36', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 78, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=36', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q78' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2020-20210124-q79', 'exam-fe', '受託開発と著作権（出題当時）', 'standard', 'single_choice', '【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問79・学習用改編】A社は仕様を示して販売管理プログラムの制作をB社に委託したが、権利移転について別の取決めをしなかった。プログラム著作権の原始的な帰属について、2021年の試験で適切とされたものはどれか。', '[{"id":"a","text":"両社の話合いで帰属が初めて生じる"},{"id":"b","text":"両社が当然に共有する"},{"id":"c","text":"発注者であるA社に帰属する"},{"id":"d","text":"制作を受託したB社に帰属する"}]', '"d"', '出題の前提では、仕様の提示と制作委託だけで発注者へ権利が移るわけではない。実案件では制作関係と契約条項等の確認を要する。

中文解析：按该历史试题的条件，提出需求并委托制作不等于著作权转移；题设选择受托制作方。现实案件应另核合同等事实。', 'licensed', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=37', 'ja', 'A', 'explicit', 'standard', 'fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 79, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=37', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', NULL
FROM questions WHERE id='fe-exempt-2020-20210124-q79' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2021-01-24', 80, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20210124_FE.pdf#page=37', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20210124_FE.pdf#page=2', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2021-01-24 問80・学習用改編】派遣元企業、派遣先企業、労働者を結ぶ原図で、太線が示す派遣先企業と労働者の間は何の関係か。","options":[{"id":"a","text":"請負契約関係"},{"id":"b","text":"雇用契約関係"},{"id":"c","text":"指揮命令関係"},{"id":"d","text":"労働者派遣契約関係"}],"explanation":"原問の想定では雇用契約は労働者と派遣元の間にあり、派遣先は就業時に労働者へ指示する。\n\n中文解析：本历史试题中，劳动者受雇于派遣公司；派遣用工单位负责现场指挥命令。"}'
FROM questions WHERE id='fe-exempt-2022-20220612-q79' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';
