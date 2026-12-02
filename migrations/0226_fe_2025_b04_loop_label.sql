-- Restore the alpha label to the inner j loop, as printed on page 10 of the IPA 2025 FE B paper.
-- Official key remains ク (h); preserve question ID, choices and learner history.
-- https://www.ipa.go.jp/shiken/mondai-kaiotu/sg_fe/koukai/tbl5kb0000005r9r-att/2025r07_fe_kamoku_b_qs.pdf
UPDATE questions SET prompt=REPLACE(prompt,'  // α
    for (j を 1 から lenKey まで 1 ずつ増やす)','
    for (j を 1 から lenKey まで 1 ずつ増やす)  // α'), explanation='i=1で先頭2文字一致、i=3で3文字一致、i=6で3文字一致する。β の真は合計2+3+3=8回。
中文解析：α标在内层j循环。某个起点出现不匹配时，只终止本次内层比较，外层i仍继续检查下一起点。i=1、3、6时分别有2、3、3次字符比较为真，合计8次；若误把α放到外层，会在第一个不匹配处提前结束整个搜索。' WHERE id='fe-ipa-official-2025-b-04' AND track_id='exam-fe' AND INSTR(prompt,'  // α
    for (j を 1 から lenKey まで 1 ずつ増やす)')>0;
