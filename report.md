report.md
# 17-95 Lane Q QA-TRACE report

ASOF_HKT=2026-11-29 11:36:30 Asia/Hong_Kong  
main tip claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — **actual** `25a398492fa568a223fb4802adbb4f15bc40bcbb` (match=yes)  
ONELINE=`25a3984 Merge pull request #106 from wayung0217/perf-afford-1788`  
docs/spec B9=v6.99.350 commit `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` tree `b79ca4bde66e53b6a63bb9432ab23244e24196ce`  
product pin docs/spec B9 at 25a3984 = v6.99.293 (not used for ID inventory; prefer e3f84aa for B9=v6.99.350)  
Bounds: no code change / no PR / no merge / no sim run / facts only (L-甲). No C-03 judgments. Did not touch 17-94.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
DOCS_SPEC_COMMIT=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
DOCS_SPEC_TREE=b79ca4bde66e53b6a63bb9432ab23244e24196ce
B9=v6.99.350
PIN_DOCS_B9=v6.99.293
```

## Delivered

- q1-frm.csv / q1-err.csv / q1-prm.csv — per-ID ≤5 code/test/frm_examples sites
- q1-summary.txt / q1-unmatched.txt
- q2-prm-diff.csv
- q3-literals.csv
- q4-misc.csv
- q5-tests.txt + q5-tests-nomark-a.txt + q5-tests-nomark-b.txt
- q-method.txt / lane.txt / report.md / orphan_* / ls-tree.txt

## Counts (facts)

| Bucket | n_ids | in_code | in_test | in_frm_examples | unmatched_all_zero |
|--------|------:|--------:|--------:|----------------:|-------------------:|
| FRM | 233 | 100 | 33 | 12 | 131 |
| ERR+WRN | 183 | 90 | 53 | 3 | 92 |
| PRM | 188 | 128 | 92 | 2 | 54 |

- ID_TOTAL unique in 03_Systems = 604
- UNMATCHED_ALL_ZERO_TOTAL = 277
- Q2: params_n=26 scenario_prm_n=105 spec_prm_n=188 code_prm_n=128; params_not_in_03=0; scenario_not_in_03=0; 03_not_read_in_product=60
- Q3 literals rows = 67 (autoload+core; excl 0/1/0.0/1.0 + EX-01..06 lines)
- Q4: TODO/FIXME/HACK count=0; push_error_no_ERR_WRN = 90
- Q5: unit files=49 funcs=1304 names_without_TST_WP_redteam=810

## S9a A 基線

- Lane: Q QA-TRACE（orphan only）
- Product HEAD read: `25a398492fa568a223fb4802adbb4f15bc40bcbb`（read-only；no product branch）
- Base: pinned 25a3984
- docs/spec: B9 v6.99.350；commit e3f84aa；tree SHA `b79ca4bde66e53b6a63bb9432ab23244e24196ce`
- 本線未跑 CI／未改碼／未跑模擬

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 題 | 本線產出 |
|----|----|----------|
| q1 | 03_Systems FRM/ERR/WRN/PRM → code≤5 / tests / frm_examples | q1-*.csv + summary + unmatched |
| q2 | params/scenario PRM∉03；03有值程式不讀 | q2-prm-diff.csv |
| q3 | autoload/core numeric literals | q3-literals.csv |
| q4 | TODO/FIXME/HACK；push_error無ERR/WRN | q4-misc.csv |
| q5 | tests/unit file/func census；names無TST/WP/紅隊 | q5-tests*.txt |
| q-method | scan method | q-method.txt |

## S9a D–G

無產品碼／無測試／無信號變更。

## S9a H 偏離與缺口

- docs/spec B9 at product pin 25a3984 = v6.99.293；inventory used e3f84aa (v6.99.350) per brief.
- No other gaps for requested scans.

## S9a I 失敗執行

無。

## 執行者觀察

（無數字結論。）讀檔與掃程式皆只讀；C-03 字面量僅列清單、不判定違規。

## Orphan (S9d)

- Branch: `review/overnight-17-95-Q`
- Full SHA (orphan_sha.txt / payload): `17e0e36cb3b5e3d12f3edbe5fa7574ee44c8a218`
- Branch tip (ls-remote): `0d4e935484d3beef2d5723a881671488929f708e`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-95-Q
