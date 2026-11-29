report.md
# 17-97 Lane WORLD W1–W5 report

ASOF_HKT=2026-11-29 23:00:06 Asia/Hong_Kong  
PIN `25a398492fa568a223fb4802adbb4f15bc40bcbb` readonly · origin/main `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` · ahead=1 docs-only  
docs/spec 03_Systems @e3f84aa B9=v6.99.350 (PIN docs B9=v6.99.293)  
Owner WORLD W1–W5 from brief-17-97-lane-WORLD.md. No code change / no PR / no merge / no sim. Measure only.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MAIN_AHEAD_OF_PIN=1
git log --oneline 25a3984..origin/main:
e3f84aa 20261129 - 09:21 - docs
B9_PIN=v6.99.293
B9_TIP=v6.99.350
```

## Delivered

- w-balance-good.csv — W1 good×season produced/consumed/excess_consumed/stock_end/stock_change
- w-balance-port.csv — W1 port×good 季平均 net (produced−consumed)
- w-flow-need.csv — W2 surplus/deficit/flow/ton_waypoints per good×season
- w-flow-pairs.csv — W2 port-pair flows
- w-method.txt — Dijkstra + Hitchcock + CURVE_W3/W4 sources
- w-capacity.csv — W3 A0/INT ×1/2/4 bidir vs oneway
- w-used.csv — W3 3600/360 actual cargo_dan; ton_waypoints_actual=缺
- w-goods.csv — W4 producers/terminals/consumers + six zero-cargo
- w-ports.csv — W5 nearest3 + origin_min + cold5_origin_min
- lane.txt report.md orphan trio ls-tree.txt FILES_TOTAL.txt

## Counts (facts)

| Item | Value |
|------|------:|
| runs | 25 |
| cells_missing | 0 |
| traders_missing | 0 |
| w-balance-good rows | 8848 |
| w-balance-port rows | 11200 |
| w-flow-need rows | 8848 |
| w-flow-pairs rows | 38903 |
| w-capacity rows | 15 |
| w-used rows | 25 |
| w-goods rows | 28 |
| w-ports rows | 636 (nearest3=48 origin_min=448 cold5_origin_min=140) |
| K4 align | 256/256 |
| CURVE_W3 | 3 |
| CURVE_W4 | 6 |
| weeks_per_season | 90/7 = 12.857142857142858 |
| A0 SHIP_MIX sum | 83 (all SH-03) |
| INT | 115 SH-01 + 76 SH-03 |
| CAPACITY | SH-01=150 SH-03=250 |
| TPW | SH-01=12 SH-03=12 |
| waypoints_per_ship_season | 90×24/12 = 180 |
| ton_waypoints_actual | 缺 (all 25) |

## Sources (store copies of orphans)

| pack | paths | orphan_sha.txt |
|------|-------|----------------|
| 17-93-L | d3600-s1..s3 | c7ac83db0872ba1b512841fc6b77eb4a218908db |
| 17-92-P | A0_d360_s1..s3 `_full.zip` season_cells (extracted tree 缺 season_cells.csv) | d65413cf62b71e28aebbc0545554a8582a80c1d6 |
| 17-96-N | d360-s4..s13 | 6491b579c2ba55c5e99a833be5c1843d8d609cca |
| 17-94-DS | dm-d360-s1..s3, dmx-d360-s1..s3, dmx-d3600-s1..s3 | 64af49260354e8923f47b9893407e0436fd39562 |
| 17-96-K | k-distance.csv | 4b64e053d9e5c3f7443d8865a3dc0875d441db7f |
| Za_G0_A0 | overnight-17-96-N/artifacts/_scenarios/Za_G0_A0_d360_s4.json | (N pack) |

Za_G0_A0 overrides 缺 PRM-SYS04-CURVE_W3 / CURVE_W4.

## W1 sample (from w-balance-good.csv / w-balance-port.csv)

17-93-L/d3600-s1 GD-001 米 n_port_rows=16:

| season_index | produced | consumed | excess_consumed | stock_end | stock_change |
|-------------:|---------:|---------:|----------------:|----------:|-------------:|
| 0 | 77069 | 49681 | 6220 | 21168 | 缺 |
| 39 | 55448 | 43057 | 12205 | 20484 | -564 |

PT-01 月港 × GD-001 米, same run, n_seasons=40: produced_sum=154459 consumed_sum=213665 excess_consumed_sum=23 net_sum=-59206 produced_mean=3861.475 consumed_mean=5341.625 net_mean=-1480.15

## W2 sample

CURVE_W3=3 CURVE_W4=6. Method: w-method.txt. K4 256/256.

17-93-L/d3600-s1 season 0 GD-001: surplus_sum=8614.4 deficit_sum=4548.366666666667 flow_sum=4548.366 unmet=0 leftover_surplus=4066.034 ton_waypoints=44459.693 n_pairs=8

Pairs (flow, waypoints, ton_waypoints):

| from | to | flow | wp | ton_wp |
|------|----|-----:|---:|-------:|
| PT-03 | PT-01 | 1300.333 | 6 | 7801.9980000000005 |
| PT-04 | PT-12 | 1493.3 | 17 | 25386.1 |
| PT-04 | PT-15 | 207.733 | 18 | 3739.194 |
| PT-07 | PT-06 | 24.133 | 2 | 48.266 |
| PT-09 | PT-11 | 159.6 | 13 | 2074.7999999999997 |
| PT-14 | PT-12 | 590.267 | 5 | 2951.335 |
| PT-14 | PT-13 | 469 | 2 | 938 |
| PT-16 | PT-12 | 304 | 5 | 1520 |

## W3 capacity (w-capacity.csv)

Formula: `n*cap*(90*24/TPW)*mult` ; oneway = that/2. ALL INT = SH-01 row + SH-03 row.

| fleet | mult | type | n_ships | cap_dan | bidir | oneway |
|-------|-----:|------|--------:|---------|------:|-------:|
| A0 | 1 | SH-03/ALL | 83 | 250 | 3735000 | 1867500 |
| INT | 1 | SH-01 | 115 | 150 | 3105000 | 1552500 |
| INT | 1 | SH-03 | 76 | 250 | 3420000 | 1710000 |
| INT | 1 | ALL | 191 | 36250 | 6525000 | 3262500 |
| A0 | 2 | SH-03/ALL | 166 | 250 | 7470000 | 3735000 |
| INT | 2 | ALL | 382 | 36250 | 13050000 | 6525000 |
| A0 | 4 | SH-03/ALL | 332 | 250 | 14940000 | 7470000 |
| INT | 4 | ALL | 764 | 36250 | 26100000 | 13050000 |

w-used.csv cargo_dan_sum (trader_summary cargo_dan_json); ton_waypoints_actual=缺 every row. Six listed goods cargo_dan=0 on every used row.

| source | days | seed | n_seasons | sail_sum | cargo_dan_sum |
|--------|-----:|-----:|----------:|---------:|--------------:|
| 17-93-L/d3600-s1 | 3600 | 1 | 40 | 37048 | 5679419 |
| 17-93-L/d3600-s2 | 3600 | 2 | 40 | 37778 | 5753927 |
| 17-93-L/d3600-s3 | 3600 | 3 | 40 | 36101 | 5432259 |
| 17-92-P/A0_d360_s1 | 360 | 1 | 4 | 4054 | 622737 |
| 17-92-P/A0_d360_s2 | 360 | 2 | 4 | 4073 | 609082 |
| 17-92-P/A0_d360_s3 | 360 | 3 | 4 | 4079 | 629966 |
| 17-96-N/d360-s4 | 360 | 4 | 4 | 4032 | 614954 |
| 17-96-N/d360-s5 | 360 | 5 | 4 | 4192 | 629323 |
| 17-96-N/d360-s6 | 360 | 6 | 4 | 4487 | 635273 |
| 17-96-N/d360-s7 | 360 | 7 | 4 | 4363 | 621659 |
| 17-96-N/d360-s8 | 360 | 8 | 4 | 4061 | 625135 |
| 17-96-N/d360-s9 | 360 | 9 | 4 | 4263 | 613349 |
| 17-96-N/d360-s10 | 360 | 10 | 4 | 3879 | 591225 |
| 17-96-N/d360-s11 | 360 | 11 | 4 | 4143 | 616734 |
| 17-96-N/d360-s12 | 360 | 12 | 4 | 4000 | 596581 |
| 17-96-N/d360-s13 | 360 | 13 | 4 | 4284 | 622949 |
| 17-94-DS/dm-d360-s1 | 360 | 1 | 4 | 10075 | 828711 |
| 17-94-DS/dm-d360-s2 | 360 | 2 | 4 | 10843 | 843542 |
| 17-94-DS/dm-d360-s3 | 360 | 3 | 4 | 10507 | 833853 |
| 17-94-DS/dmx-d360-s1 | 360 | 1 | 4 | 6631 | 746355 |
| 17-94-DS/dmx-d360-s2 | 360 | 2 | 4 | 7776 | 800385 |
| 17-94-DS/dmx-d360-s3 | 360 | 3 | 4 | 7194 | 777078 |
| 17-94-DS/dmx-d3600-s1 | 3600 | 1 | 40 | 60205 | 6485952 |
| 17-94-DS/dmx-d3600-s2 | 3600 | 2 | 40 | 63316 | 6885445 |
| 17-94-DS/dmx-d3600-s3 | 3600 | 3 | 40 | 62406 | 6694863 |

## W4 goods (w-goods.csv)

role_cells PRODUCER / TERMINAL. consume_gt0 = union of 17-93-L d3600-s1..s3 ports with consumed>0. has_any_consumer_demand_rates = 1 iff any of poor/citizen/rich jin_per_week > 0.

Trader dest filter (PIN blob bdb1601f212a2f286033596cddc2d0fbd5a1819c) autoload/trader_registry.gd:816-820:

```
			var weekly: int = 0
			if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
				weekly = DemandModel.weekly_potential_demand(dest, good)
			if weekly < 1:
				continue ## D-110(g)
```

Six 10y-list goods (鐵/硫磺/生絲/繩索/火藥/武器):

| good | name | producers | terminals | consume_gt0 L3600 | has_rate | cargo s1/s2/s3 | origin_stock last s1/s2/s3 | map_consumed_sum s1/s2/s3 |
|------|------|-----------|-----------|------------------:|---------:|----------------|------------------------------|---------------------------|
| GD-008 | 鐵 | PT-02 | 15 others | PT-02 (n=1) | 0 | 0/0/0 | 216932/215208/225374 | 59683/61407/51241 |
| GD-009 | 硫磺 | PT-15 | 15 others | (empty n=0) | 0 | 0/0/0 | 18423/18423/18423 | 0/0/0 |
| GD-012 | 生絲 | PT-04\|PT-05 | 14 others | PT-04\|PT-05 (n=2) | 0 | 0/0/0 | 0/0/0 | 10568/10568/10568 |
| GD-017 | 繩索 | PT-13 | 15 others | (empty n=0) | 0 | 0/0/0 | 19429/18720/19494 | 0/0/0 |
| GD-023 | 火藥 | PT-13 | 15 others | (empty n=0) | 0 | 0/0/0 | 58/58/58 | 0/0/0 |
| GD-026 | 武器 | PT-12 | 15 others | PT-12 (n=1) | 0 | 0/0/0 | 0/0/0 | 160/146/148 |

has_any_consumer_demand_rates=1 for the other 22 goods. Full producer/terminal lists in w-goods.csv.

## W5 ports (w-ports.csv)

Dijkstra same as W2; k_distance_equal=1 on every row. nearest3 (waypoints, hops):

| port | name | r1 | r2 | r3 |
|------|------|----|----|----|
| PT-01 | 月港 | PT-02 2/1 | PT-06 5/2 | PT-03 6/2 |
| PT-02 | 安海 | PT-01 2/1 | PT-03 3/1 | PT-06 3/1 |
| PT-03 | 福州 | PT-02 3/1 | PT-06 5/2 | PT-08 5/2 |
| PT-04 | 寧波 | PT-05 3/1 | PT-03 13/3 | PT-08 13/3 |
| PT-05 | 松江 | PT-04 3/1 | PT-03 14/3 | PT-08 14/3 |
| PT-06 | 澎湖 | PT-07 2/1 | PT-10 2/1 | PT-02 3/1 |
| PT-07 | 大員 | PT-10 1/1 | PT-06 2/1 | PT-02 5/2 |
| PT-08 | 雞籠 | PT-09 1/1 | PT-03 5/2 | PT-02 8/3 |
| PT-09 | 淡水 | PT-08 1/1 | PT-03 5/2 | PT-02 8/3 |
| PT-10 | 魍港 | PT-07 1/1 | PT-06 2/1 | PT-02 5/2 |
| PT-11 | 那霸 | PT-08 11/3 | PT-15 12/3 | PT-12 13/3 |
| PT-12 | 長崎 | PT-13 2/1 | PT-15 3/1 | PT-14 5/2 |
| PT-13 | 平戶 | PT-12 2/1 | PT-14 2/1 | PT-16 3/1 |
| PT-14 | 博多 | PT-13 2/1 | PT-16 4/2 | PT-12 5/2 |
| PT-15 | 鹿兒島 | PT-12 3/1 | PT-13 6/2 | PT-14 9/3 |
| PT-16 | 釜山倭館 | PT-13 3/1 | PT-14 4/2 | PT-12 5/2 |

cold5 origin_min GD-001 米 (producer includes self → 0): PT-04→PT-04 0; PT-05→PT-05 0; PT-08→PT-09 1/1; PT-09→PT-09 0; PT-11→PT-15 12/3. Other goods: w-ports.csv row_kind=cold5_origin_min.

## S9a A 基線

- Lane: WORLD（orphan only）
- Product HEAD read: `25a398492fa568a223fb4802adbb4f15bc40bcbb`（read-only；no product branch）
- Base: pinned 25a3984
- docs/spec B9 tip v6.99.350 / PIN v6.99.293
- 本線未跑模擬／未改產品碼／未開 PR／未合併
- 未碰 17-94/95/96 分支與 D/M/X/TD-04 PR（只讀 store orphan 副本）

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| 項 | 產出 |
|----|------|
| W1 | w-balance-good.csv w-balance-port.csv |
| W2 | w-flow-need.csv w-flow-pairs.csv w-method.txt |
| W3 | w-capacity.csv w-used.csv |
| W4 | w-goods.csv |
| W5 | w-ports.csv |

## S9a D–G

無產品碼／無測試／無信號變更。自查掃描未跑（無 diff）。

## S9a H 偏離與缺口

- ton_waypoints_actual = 缺（trader_summary cargo_dan_json 無 OD）
- 17-92-P extracted tree 缺 season_cells.csv；本線用 A0_d360_s*_full.zip
- Za_G0_A0 overrides 缺 CURVE_W3/W4；值取 spec CSV / tres / TechSpec 現值 3 與 6
- INT 115+76 取自 Owner W3 原文（非 Za_G0_A0 SHIP_MIX，該檔全 SH-03 共 83）
- scipy/networkx/pulp 缺；W2 用自寫 millidan SSP（w-method.txt）
- 審查 .txt/.md 均 <40KB；未拆檔。CSV 保留 .csv

## S9a I 失敗執行

- 初版 MCF cap=1e18 + 無界增廣曾掛起約 180s（PID 2702），已殺。後改有限 cap 與 256 增廣上限。
- 單元測試 surplus 2+1 / deficit 2+1 曾得 ton=2（prev 在 0-reduced-cost 殘餘上成環 D1↔S1）。改為 settled 節點不重設 parent 後 ton=13。
- 重跑 `_compute_w.py` EXIT=0；MCF_SELFTEST_OK；K_ALIGN 256/256。

---

## Orphan (S9d)

見 orphan_sha.txt / orphan_tip.txt / orphan_push.log。URL 於 orphan_push.log。

---

## 執行者觀察（標為意見）

本節不含數字結論。離線加總既有 season_cells 與 Dijkstra，沒有新模擬。運力公式是靜態上界，不是航次還原。缺 OD 時實際噸·航點維持缺，沒有用平均航程去填。
