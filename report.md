report.md
# 17-95 Lane A ECON-HEALTH report

ASOF_HKT=2026-11-29 Asia/Hong_Kong  
Bounds: offline only / no new sim / no code change / no merge / no PR / L-甲. Facts only.  
PIN=`25a398492fa568a223fb4802adbb4f15bc40bcbb`. Groups d3600（17-93-L）與 A0_d360（17-92-P）並列不混合。

## Tip / pin

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
MAIN_TIP=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MAIN_AHEAD_OF_PIN=1
MAIN_AHEAD_ONELINE=e3f84aa 20261129 - 09:21 - docs
MERGED_FORWARD=no
L_PRODUCT_BASE=25a398492fa568a223fb4802adbb4f15bc40bcbb
A0_PRODUCT_BASE=25a398492fa568a223fb4802adbb4f15bc40bcbb
```

## Sources（offline fetch）

| group | store | orphan | seeds |
|---|---|---|---|
| d3600 | `overnight-17-93-L/artifacts/d3600-s{1,2,3}` | `review/overnight-17-93-L` | 1,2,3 |
| A0_d360 | `overnight-17-92-P/artifacts/A0_d360_s{1,2,3}` + `*_full.zip` | `review/overnight-17-92-P` | 1,2,3 |

Store copies sha-matched orphan trees for checked files（L season_cells s1；A0 s1 full.zip）.

## Delivered

- a-schema.txt
- a-cash.csv
- a-goods.csv
- a-ports.csv
- a-routes.csv
- a-ships.csv
- a-noise.csv
- a-method.txt
- lane.txt
- report.md
- orphan_sha.txt / orphan_push.log / ls-tree.txt
- failed-runs.txt

## Coverage map（缺 = no numeric source in artifacts）

| deliverable | d3600 | A0_d360 |
|---|---|---|
| A1 cash sum／P10／P50／P90 | 缺 | 缺 |
| A1 frozen_traders_sum | trader_summary | trader_summary |
| A1 cum_exits／SOURCE／SINK | 缺 | 缺 |
| A2 goods stock／price÷base／stock0／abund | season_cells | season_cells（full.zip） |
| A3 ports pop／sat／sails／末−首 | season_ports＋trader_summary | same |
| A4 routes／top5／HHI | 缺 | departures（full.zip／probe） |
| A5 in_port_ratio | trader_summary／SHIP_MIX=83 | same |
| A5 per-ship sail P10／P50／P90 | 缺 | departures |
| A6 noise | on available metrics only | same |

## Row counts（data rows）

| file | rows |
|---|---:|
| a-cash.csv | 132 |
| a-goods.csv | 3696 |
| a-ports.csv | 2112 |
| a-routes.csv | 132 |
| a-ships.csv | 132 |
| a-noise.csv | 5402 |

## Method pointers

定義與口徑見 `a-method.txt`。HHI＝Σ (count_i/total)^2。ABUND_START_WEEKS＝8（scenario overrides）。基準價＝PIN 樹 `data/goods/GD-*.tres` 的 `base_price_li`。

## Orphan

```
ORPHAN_BRANCH=review/overnight-17-95-A
NO_PR=yes
NO_MERGE=yes
```

見 orphan_sha.txt／orphan_push.log／ls-tree.txt。

## 執行者觀察（無數字結論）

本線只離線彙整既有 d3600 與 A0_d360 輸出；散商現金、退場累計、SOURCE／SINK 與 d3600 航線／每船出航在既有 artifact 中無對應欄位，故標缺。未跑新模擬、未改碼、未開 PR、未前合併 main tip。

## ls（交付夾）

```
a-cash.csv
a-goods.csv
a-method.txt
a-noise.csv
a-ports.csv
a-routes.csv
a-schema.txt
a-ships.csv
failed-runs.txt
lane.txt
ls-tree.txt
orphan_push.log
orphan_sha.txt
report.md
```
