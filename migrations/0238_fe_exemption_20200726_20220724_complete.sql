-- IPA FE 科目A免除・修了認定試験（2020-07-26 / 2022-07-24）。

-- Source reuse: https://www.ipa.go.jp/shiken/faq.html

-- Source pages and official keys verified separately against the IPA PDFs. Adapted educational wording; no full PDF is re-hosted.

-- Insert-only; no canonical question changes, no learning-history edits.

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 32, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-33' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 33, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-34' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 34, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=17', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-35' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 36, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=18', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-sample-2022-a-030' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 38, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2020-07-26 問38・学習用改編】パスワードリスト攻撃として分類される事例はどれか。","options":[{"id":"a","text":"一般的な語を基にパスワード候補を推測する"},{"id":"b","text":"ハッシュ値の対応表で候補を照合する"},{"id":"c","text":"別のサービスから漏えいしたアカウントとパスワードの組が再利用される"},{"id":"d","text":"画面ロックのジェスチャーを見られて認証情報が漏れる"}],"explanation":"他のサービスで流出したIDとパスワードの組を使った認証試行は、クレデンシャルスタッフィングに分類される。サービスごとのパスワードと多要素認証が対策になる。\n\n中文解析：撞库的特征是复用其他服务已泄漏的账号密码组合；为不同服务使用独立密码并启用多因素认证可以降低风险。"}'
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-37' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 39, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=19', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-39' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 43, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=22', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2022-20221211-q42' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 47, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-48' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 49, 2020, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=25', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-49' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 52, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=26', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-53' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 53, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-54' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 67, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', '{"prompt":"【IPA 2020年度 基本情報技術者試験 科目A免除 修了認定試験 2020-07-26 問67・学習用改編】コトラーの競争上の地位の分類で、業界全体のシェアは大きくないが、限られた製品・サービスに資源を集中して独自の地位と収益を確保する企業はどれか。","options":[{"id":"a","text":"マーケットチャレンジャー"},{"id":"b","text":"マーケットニッチャー"},{"id":"c","text":"マーケットフォロワー"},{"id":"d","text":"マーケットリーダー"}],"explanation":"ニッチャーは限られた市場に特化して独自の価値を提供する。業界全体の支配や上位企業への追随とは異なる。\n\n中文解析：利基企业集中资源服务细分市场，通过差异化获利，而不是追求整个行业的份额。"}'
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-68' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 71, 2020, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-72' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 74, 2020, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=36', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-74' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2020-07-26', 76, 2020, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20200726_FE.pdf#page=37', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20200726_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-sample-2022-a-058' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220724-q22','exam-fe','NAND回路','standard','single_choice','【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-07-24 問22・学習用改編】2入力NANDゲートだけで4入力NANDを構成したい。N(x,y)はNAND、I(x)=N(x,x)、P=N(A,B)、Q=N(C,D)、R=N(I(A),I(B))、S=N(I(C),I(D))とすると、原図の4構成を等価な式に直したうち正しいものはどれか。','[{"id":"a","text":"N(P,Q)"},{"id":"b","text":"N(I(P),I(Q))"},{"id":"c","text":"I(N(R,S))"},{"id":"d","text":"I(N(I(R),I(S)))"}]','"b"','同じ信号を2入力に入れたNANDは反転になる。I(P)=A∧B、I(Q)=C∧Dなので、最後のNANDの出力は¬(A∧B∧C∧D)。

中文解析：把同一信号接入 NAND 的两个输入即可实现反相。先获得 A∧B 和 C∧D，再做一次 NAND，只有四个输入都为 1 时输出 0。','licensed','https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=11','ja','A','explicit','standard','fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 22, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=11', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q22' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 44, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=21', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2020-20200614-q43' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220724-q50','exam-fe','ペアプログラミング','standard','single_choice','【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-07-24 問50・学習用改編】アジャイル開発で採用されるペアプログラミングとは、どのような作業方法か。','[{"id":"a","text":"利用者と開発者が試作品を見て初期要件を確認する"},{"id":"b","text":"二人の開発者が主処理と副処理を別々に実装する"},{"id":"c","text":"二人が作業と休憩を交互に行い長時間開発を続ける"},{"id":"d","text":"二人が一つのプログラムを共同で作り、その場で相談やレビューを行う"}]','"d"','二人は同じ実装に取り組む。入力を担当する人と設計・確認を担当する人に分かれ、役割を交代して品質や知識共有を高められる。

中文解析：结对编程是两人协作完成同一项代码任务，一人输入、另一人同时审视思路和代码，并可交换角色。','licensed','https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=23','ja','A','explicit','standard','fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 50, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=23', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q50' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 51, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2020-20200614-q51' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 52, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=24', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-53' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 60, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=27', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2020-20200726-q59' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 66, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=30', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2020-20200614-q66' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 67, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=30', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2020-20200726-q68' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220724-q75','exam-fe','二工程の生産日程','standard','single_choice','【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-07-24 問75・学習用改編】製品A・B・CはそれぞれM1で加工した後にM2を使う。工程ごとの時間(M1,M2)はA=(7,3)、B=(5,6)、C=(4,2)。各機械は同時に一製品を処理でき、M2での加工中にM1を別の製品に使える。全品が完了するまでの時間を最小にする順序はどれか。','[{"id":"a","text":"A→C→B"},{"id":"b","text":"B→A→C"},{"id":"c","text":"B→C→A"},{"id":"d","text":"C→B→A"}]','"b"','M2はその製品のM1終了と前製品のM2終了の遅い方から始める。4案の完了時刻は順に22、18、19、19。最短はB→A→C。

中文解析：第二台机器的开工时刻取本件第一道工序结束与上一件第二道工序结束中的较大值。四种顺序的总耗时分别为 22、18、19、19。','licensed','https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=34','ja','A','explicit','standard','fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 75, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q75' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 76, 2022, id, 'd', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=34', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', '{"prompt":"【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-07-24 問76・学習用改編】製造条件xと品質指標yの観測値を散布図にした。横軸がx、縦軸がyで、点は左上から右下へ散らばる。図から判断できるものはどれか。","options":[{"id":"a","text":"yを推定するには必ず二次回帰が要る"},{"id":"b","text":"xでyを見積もる回帰式と、yでxを見積もる式は同じ"},{"id":"c","text":"xとyの相関係数は正"},{"id":"d","text":"xとyの相関係数は負"}],"explanation":"右側ほど点が低い位置に多く、xが増えるとyが小さくなる傾向を示す。回帰の次数や、変数を入れ替えた式の一致はこれだけでは決まらない。\n\n中文解析：点云由左上向右下说明两变量呈负相关；不能仅凭该图断定必须用二次回归，也不能认为两种回归方向相同。"}'
FROM questions WHERE id='fe-ipa-official-2024-a-19' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"d"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 77, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-ipa-2019-spring-am-adapt-77' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220724-q78','exam-fe','限界利益と目標利益','standard','single_choice','【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-07-24 問78・学習用改編】今期の売上高は10,000、固定費は2,000、変動費は6,000、利益は2,000（単位：千円）。1個当たりの売価は5千円で、来期も単価・単位変動費・固定費は同じとする。今期の2倍以上の利益を得るために必要な最少販売数はどれか。','[{"id":"a","text":"2,400個"},{"id":"b","text":"2,500個"},{"id":"c","text":"3,000個"},{"id":"d","text":"4,000個"}]','"c"','今期は2,000個を販売し、1個当たりの変動費は3千円。限界利益は2千円。固定費2,000千円と目標利益4,000千円の合計を2で割ると3,000個。

中文解析：本期销售 2,000 件，单位变动成本为 3 千日元，单位边际贡献为 2 千日元。固定费用和目标利润共 6,000 千日元，需售 3,000 件。','licensed','https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=35','ja','A','explicit','standard','fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 78, 2022, id, 'c', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=35', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q78' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"c"';

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 79, 2022, id, 'b', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=36', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2020-20200726-q79' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"b"';

INSERT OR IGNORE INTO questions (id,track_id,topic,difficulty,question_type,prompt,options_json,answer_json,explanation,source_type,source_reference,language,exam_section,exam_section_method,question_kind,exam_origin) VALUES
  ('fe-exempt-2022-20220724-q80','exam-fe','情報システムと法令（出題当時）','standard','single_choice','【IPA 2022年度 基本情報技術者試験 科目A免除 修了認定試験 2022-07-24 問80・学習用改編】公開ウェブページが無断で書き換えられ、情報システムの本来の運用が妨げられて企業の業務に支障が生じた。2022年の原問で、このような業務妨害を処罰する根拠として問われた法令はどれか。','[{"id":"a","text":"刑法"},{"id":"b","text":"特定商取引法"},{"id":"c","text":"不正競争防止法"},{"id":"d","text":"プロバイダ責任制限法（出題当時の名称）"}]','"a"','IPAの公表解答は刑法。原問が問うのは電子計算機損壊等業務妨害に関する試験知識であり、個別事件への法律の適用を判定するものではない。

中文解析：IPA 当时的公布答案是刑法。本题考查妨害使用计算机开展业务的考试知识，不是对现实案件的法律判断。','licensed','https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=36','ja','A','explicit','standard','fe_exemption');

INSERT OR IGNORE INTO fe_exemption_occurrences
  (sitting_date,original_question,fiscal_year,canonical_question_id,official_answer,question_url,answer_url,presentation_json)
SELECT '2022-07-24', 80, 2022, id, 'a', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220724_FE.pdf#page=36', 'https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220724_FE.pdf', NULL
FROM questions WHERE id='fe-exempt-2022-20220724-q80' AND track_id='exam-fe' AND exam_section='A' AND answer_json='"a"';
