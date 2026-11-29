report.md
# 17-94 Lane Q QA-READONLY-8 report

ASOF_HKT=2026-11-29 09:29:36 Asia/Hong_Kong  
main tip claimed `25a398492fa568a223fb4802adbb4f15bc40bcbb` — **actual** `25a398492fa568a223fb4802adbb4f15bc40bcbb` (match=yes)  
ONELINE=`25a3984 Merge pull request #106 from wayung0217/perf-afford-1788`  
docs/spec B9=v6.99.293 tree `cb4e2c04da3db42696644474f6c0d27c6b862c22`  
origin/main at pin; log 25a3984..origin/main empty.  
Bounds: no code change / no PR / no merge / no sim run / facts only (L-甲). Readonly ASAP lane. CSV-free dispatch (brief-17-94-lane-Q.md).

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
LOG_25a3984_to_origin_main=(empty)
```

## Delivered

- q1-trader.txt — functions + score/PRM-SYS17 + DemandModel.weekly_potential_demand
- q2-cols.txt — season_ports/cells/trader_summary/obs_ext/summary column defs + write sites
- q3-intel.txt — ship-report publish path, _summarize_board, WINDOW/DECAY reads; n0_pairs/intel_coverage 无法取得 in product
- q4-ships.txt — SHIP_MIX scenario inventory + SHIP_TYPE uses + opening 83×SH-03=20750 dan
- q5-met.txt — MET-01..06 OBS-01..03 TH-01..05a + summary.csv sources
- lane.txt / report.md / orphan_* / ls-tree.txt

## S9a A 基線

- Lane: Q QA-READONLY-8（orphan only）
- Product HEAD read: `25a398492fa568a223fb4802adbb4f15bc40bcbb`（read-only；no product branch）
- Base: pinned 25a3984（不得用最新 main）
- docs/spec: B9 v6.99.293；tree SHA `cb4e2c04da3db42696644474f6c0d27c6b862c22`
- 本線未跑 CI／未改碼／未跑模擬

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 題 | 本線產出 |
|----|----|----------|
| q1-trader | 七函全文＋score/PRM-SYS17＋weekly_potential_demand | q1-trader.txt |
| q2-cols | 五 CSV 欄位定義與寫入；sat_weighted／avg_daily_margin_li／cargo_dan_json／sail_count | q2-cols.txt |
| q3-intel | 船報產生發布；_summarize_board；n0_pairs／intel_coverage；WINDOW/DECAY | q3-intel.txt |
| q4-ships | SHIP_MIX 情境清單；MERCHANT_COUNT_MAX／TIER_MIX／SHIP_TYPE；開局艘數運力 | q4-ships.txt |
| q5-met | MET-01..06 OBS-01..03 TH；summary 欄來源 | q5-met.txt |

## S9a D–G

無產品碼／無測試／無信號變更。

## S9a H 偏離與缺口

- n0_pairs、intel_coverage：product *.gd @25a3984 無符號 → 无法取得（見 q3-intel.txt）。
- OBS-03：碼與 03_Systems 皆為空白輸出至精確定義補齊。
- params_schema.json 含 PRM-SYS17-SHIP_MIX 鍵但是 schema 物件，非艦隊陣列（q4 分開列出）。

## S9a I 失敗執行

無。

## Orphan (S9d)

- Branch: `review/overnight-17-94-Q`
- Full SHA (orphan_sha.txt / payload): `a73e4afbdfafebb245d9de07376cdd5ca3bff923`
- Branch tip (ls-remote): `25d80845352fbccd8d00da63a899536ac9fe6b4b`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-94-Q

## FILES_TOTAL

```
lane.txt
ls-tree.txt
orphan_push.log
orphan_sha.txt
q1-trader.txt
q2-cols.txt
q3-intel.txt
q4-ships.txt
q5-met.txt
report.md
FILES_TOTAL=10
```
