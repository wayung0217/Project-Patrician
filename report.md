report.md
# 17-92 Lane Q QA-READONLY-6 report

ASOF_HKT=2026-11-28 22:27:18 Asia/Hong_Kong  
main tip claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — **actual** `25a398492fa568a223fb4802adbb4f15bc40bcbb` (match=yes)  
ONELINE=`25a3984 Merge pull request #106 from wayung0217/perf-afford-1788`  
docs/spec B9=v6.99.293 tree `cb4e2c04da3db42696644474f6c0d27c6b862c22`  
Bounds: no code change / no PR / no merge / no sim run / facts only (L-甲). Readonly ASAP lane.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
```

## Delivered

- q1-source-a/b/c-*.txt — Q1 原文分檔（≤40KB）
- q2-answers.txt — Q2(a)–(e)
- lane.txt / report.md / orphan_* / ls-tree.txt

## S9a A 基線

- Lane: Q QA-READONLY-6（orphan only）
- Product HEAD read: `25a398492fa568a223fb4802adbb4f15bc40bcbb`（read-only；no product branch）
- Base: pinned 25a3984（不得用最新 main）
- docs/spec: B9 v6.99.293；tree SHA `cb4e2c04da3db42696644474f6c0d27c6b862c22`
- 本線未跑 CI／未改碼／未跑模擬
- 交叉核對來源（未改）：store `overnight-17-91-Q`、`overnight-17-91-P`

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 題 | 本線產出 |
|----|----|----------|
| Q1(a) | intel_ledger daily_step／board_for／可見樣本／seed_opening_board／on_arrivals | q1-source-a-*.txt |
| Q1(b) | trader_registry _dest_intel／_build_board_cache_day／_estimate_sell_revenue＋weeks／age 行 | q1-source-b-*.txt |
| Q1(c) | market_pricer 日齡／weeks→價格函式 | q1-source-c-*.txt |
| Q2(a)–(e) | OPENING 修剪／日齡流入／PRM_TOP_N／粗篩上限／PT-11 剔除 | q2-answers.txt |
| Q3 | 答案＋原文；不下判斷 | 上列 |

## S9a D–G

無產品碼／無測試／無信號變更。

## S9a H 偏離與缺口

- Q2(e) 出發港庫存、可負擔量＝需執行；週潛在需求除 opening 靜態可判外，後續日人口／缺料＝需執行。
- market_pricer 無 sample age_days；Q1(c) 僅 stock／curve weeks→價。
- trader_registry 無日齡／age_days 行（僅 weeks）。

## S9a I 失敗執行

無。

---

## Q2 摘要（細節見 q2-answers.txt）

- Q2(a) OPENING 同走 daily_step 修剪與 _visible_samples 不可見（day_taken＝0）；無 OPENING 專用例外。
- Q2(b) 日齡→age_days→共識權重→mid／weeks／mean_age／newest_age→_dest_intel→賣出收入估計；無可信度欄；MarketPricer 市價不讀船報日齡。
- Q2(c) PRM_TOP_N＝3；來源 scenario_M1b_G0.json（Za_G0_A0）PRM-SYS17-TOP_N_PRECISE。
- Q2(d) coarse 無其他大小上限；僅 PRM_TOP_N 切片進精算。
- Q2(e) QUAL_OPEN／draft／voyage 對 PT-11 不觸發；週需求對部分貨可觸發；庫存／可負擔＝需執行。

## Orphan (S9d)

- Branch: `review/overnight-17-92-Q`
- Full SHA (orphan_sha.txt): `b99ce615c6559545a4f6e5df3defc919dc79e845`
- Branch tip: see `orphan_push.log` / `git ls-remote`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-92-Q

## FILES_TOTAL

```
lane.txt
ls-tree.txt
orphan_push.log
orphan_sha.txt
q1-source-a-1.txt
q1-source-b-1.txt
q1-source-c-1.txt
q2-answers.txt
report.md
FILES_TOTAL=9
```
