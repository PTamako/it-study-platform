# Source review: IPA FE exemption paper, 2022-06-12

- [Public IPA question PDF](https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_Mondai_20220612_FE.pdf), SHA-256 `a58ad24b45e2627bfc00a45932fde1f80be85060998dd9f5e7ebcc5a284990a5`.
- [Official answer key, PDF p. 2](https://www.ipa.go.jp/shiken/about/ug65p90000001bq0-att/tokurei_ans_20220612_FE.pdf#page=2), SHA-256 `e8a511ff06ac4ef390d9afa48218cd0871967663673e2b0f895caf2f1904dd7c`.
- [IPA educational reuse and attribution terms](https://www.ipa.go.jp/shiken/faq.html). This is a published exemption exam, not an unpublished FE CBT paper. New items show year, sitting, source question, and study adaptation status. No scanned exam figures/pages are rehosted.
- Deduplication: candidate search across 12 public exemption papers using normalized local OCR and across the existing licensed/official FE canonical inventory by Japanese topic/prompt. Retained six canonical IDs only after checking source options/answer semantics. Similar concepts with different material or distractors are not treated as exact duplicates; one use has a source-specific option-text overlay.
- Verify locally after the existing migration generators: `node --test scripts/fe-exemption-20220612-complete.test.mjs`. Test replays the previous migration chain, preserves 21 original positions and learners' existing records, checks 80 official answer keys, four option IDs, correct page links, overlay route and replay idempotence.

| Question | PDF page | Official key | Disposition |
|---:|---:|:---:|---|
| 4 | 4 | ウ | Attributable study adaptation |
| 7 | 6 | ウ | `fe-exempt-2020-20200726-q07` |
| 8 | 7 | イ | `fe-ipa-sample-2022-a-007` |
| 10 | 8 | ウ | Attributable study adaptation |
| 13 | 9 | イ | Attributable study adaptation |
| 14 | 9 | ア | Attributable study adaptation |
| 15 | 9 | ア | Attributable study adaptation |
| 16 | 10 | ア | Attributable study adaptation |
| 18 | 11 | エ | Attributable study adaptation |
| 19 | 11 | エ | Attributable study adaptation |
| 21 | 12 | エ | Attributable study adaptation |
| 22 | 12 | ウ | Attributable study adaptation |
| 23 | 13 | ウ | Attributable study adaptation |
| 24 | 13 | ウ | Attributable study adaptation |
| 25 | 14 | イ | Attributable study adaptation |
| 26 | 14 | イ | Attributable study adaptation |
| 27 | 14 | ウ | Attributable study adaptation |
| 28 | 15 | ア | Attributable study adaptation |
| 30 | 15 | エ | Attributable study adaptation |
| 31 | 16 | エ | Attributable study adaptation |
| 32 | 16 | イ | `fe-exempt-2020-20200614-q34` |
| 33 | 16 | エ | Attributable study adaptation |
| 34 | 16 | エ | Attributable study adaptation |
| 35 | 17 | ア | Attributable study adaptation |
| 38 | 18 | ウ | Attributable study adaptation |
| 40 | 18 | エ | Attributable study adaptation |
| 41 | 19 | イ | Attributable study adaptation |
| 42 | 19 | イ | Attributable study adaptation |
| 43 | 20 | ウ | Attributable study adaptation |
| 44 | 20 | ウ | Attributable study adaptation |
| 45 | 21 | イ | Attributable study adaptation |
| 46 | 21 | ウ | `fe-ipa-2019-spring-am-adapt-48` |
| 48 | 22 | イ | Attributable study adaptation |
| 49 | 22 | ウ | Attributable study adaptation |
| 51 | 23 | エ | Attributable study adaptation |
| 52 | 23 | ア | Attributable study adaptation |
| 53 | 24 | ア | Attributable study adaptation |
| 54 | 24 | エ | Attributable study adaptation |
| 55 | 25 | イ | Attributable study adaptation |
| 56 | 25 | ア | Attributable study adaptation |
| 57 | 25 | ウ | Attributable study adaptation |
| 58 | 26 | ア | Attributable study adaptation |
| 60 | 27 | ウ | Attributable study adaptation |
| 61 | 27 | イ | Attributable study adaptation |
| 62 | 27 | エ | Attributable study adaptation |
| 63 | 28 | ア | Attributable study adaptation |
| 64 | 28 | エ | `fe-exempt-2020-20201213-q69` + source-specific options |
| 65 | 28 | エ | Attributable study adaptation |
| 68 | 30 | ウ | Attributable study adaptation |
| 69 | 30 | ウ | Attributable study adaptation |
| 70 | 31 | エ | Attributable study adaptation |
| 71 | 31 | イ | Attributable study adaptation |
| 72 | 32 | エ | Attributable study adaptation |
| 75 | 33 | ウ | Attributable study adaptation |
| 76 | 33 | ウ | Attributable study adaptation |
| 77 | 34 | ウ | Attributable study adaptation |
| 78 | 34 | イ | Attributable study adaptation |
| 79 | 34 | ウ | Attributable study adaptation |
| 80 | 35 | エ | `fe-exempt-2020-20200726-q80` |

## Figure/table equivalents and spot checks

| Question | Check |
|---:|---|
| 4 | Adjacency matrix row strings and all four graph options transcribed as ordered undirected edge sets. Upper-triangle result ab/bc/bd/cd/ce/ef. |
| 7 | Existing textual tree matches the scanned tree (root +, left a, right × with left − subtree for b/c and right d). Postorder `abc-d*+`. |
| 8 | Hash positions numbered from 0; digit sum 15 mod 13 = 2. |
| 10 | First flowchart decreases from M to 1; second multiplies then increments from 1. Check `n > M` and M=1 boundary. |
| 15 | Original job table (start, duration): A 0/5, B 2/6, C 3/3. C finishes at 14, turns around in 11. |
| 22 | Full-adder block and truth alternatives expressed as tuples; carry/sum = 1/0 for 1/0/1 inputs. |
| 23 | Original period/amount figures and four layout styles recast as text; cross-table example rows 550/650, 700/850, 850/1050. |
| 30 | 12 MB is 96 Mbit; 1.5 Mbit/s × 0.5 = 0.75 Mbit/s, 128 s. |
| 34 | The protocol table uses (send, receive) tuples; SMTP, IMAP4 is the verified pair. |
| 43 | Mail-log table translated to organization/external tokens without changing the roles of the four rows. Correct case uses an external connection and two external domains; defensive audit only. |
| 48 | Seed discovery rate 36/48, original defects estimated 56, residual 14. |
| 53 | Both schedule drawings encoded as exact dependency chains and task durations, including the zero-duration link that forces both E1/E2 before E3. Old/new critical durations 28/27. |
| 54 | 16 choose 2 is 120 meetings; half-hour each gives 60 hours. |
| 56 | Branch-topology drawings converted to named edges and their original recurring costs. Old lines 86, new lines 61, lease 12 (all monthly ten-thousand-yen units). |
| 68 | All four marketing rows retained with yen/thousand-yen conversions; profit by option is 5,200/6,000/6,400/5,200 thousand yen. |
| 78 | Scanned amount is 100 (not the OCR's 160): variable expense 60, fixed 30, target 18. Required sales 120; option B is 120. |
| 79 | The diagram's solid edge connects the receiving business and worker, not the worker and their employer. This is historical exam content, not case-specific legal advice. |
