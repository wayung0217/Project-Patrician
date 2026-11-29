report.md
# 17-97 Lane LINER report

ASOF_HKT=2026-11-30 02:20 Asia/Hong_Kong  
Bounds: no PR / no merge / facts only. Keep `exp-1797-liner`.

## Tip / INT

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
D=#107 abcce0e0ad0e6bbe08236012226d5f8a7f8d4510
M=#109 de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99
X=#108 e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397 (matches BASE)
BRANCH=exp-1797-liner HEAD=cd7a31a74b4a8823067abbb63094ad51381f7f8e
INT_Y_REF=354e0c1e96022d3c120f462e9ee92a7eb53dba88
```

## Design (C5)

`liner-design.txt` committed before L1 product change. Routes R1–R8 locked; COLD5=PT-04/05/08/09/11 each ≥2. Not revised after scores. Bug fixes in `liner-fixlog.txt` (scorecard SC4/SC5; LN4 day flush).

## C6

`c6-equal.txt`: seed1 --days 90, arm unset, strip elapsed_ms — season_ports / trader_summary / season_cells / summary all equal=True vs INT+Y (reconfirmed on Tier-2 CI run).

## Runs Tier-1

| job | days | seed | arm | duration_s | cpu | status |
|---|---:|---:|---|---:|---|---|
| smoke | 1 | 1 | L1 | 38 | AMD EPYC 9V45 | ok |
| budget | 90 | 1 | L1 | 63 | AMD EPYC 9V45 | ok |
| Tier-1 | 360 | 1–8 | L1 | 128–226 | (per timing.txt) | ok |

Actions Tier-1: [46275220645](https://github.com/wayung0217/Project-Patrician/actions/runs/46275220645) success. Retries=0. max-parallel=1.

## Runs Tier-2 (-2 filenames)

| job | days | seed | arm | duration_s | cpu | status |
|---|---:|---:|---|---:|---|---|
| Tier-2 | 1800 | 1 | L1 | 570 | Intel Xeon 6975P-C | ok |
| Tier-2 | 1800 | 2 | L1 | 500 | AMD EPYC 9V45 | ok |

Actions Tier-2: [46282593525](https://github.com/wayung0217/Project-Patrician/actions/runs/46282593525) success (smoke+C6+tier2; tier1 skipped). Artifacts `L1-d1800-s{1,2}-2`.

## Scorecard Tier-1 full scope (seeds 1–8 identical on measured fields)

| metric | value |
|---|---|
| SC1_zero_stock_share | 0.6473214285714286 |
| SC2_high_band_share | 0.7946428571428571 |
| SC3_surplus_share | 0.033482142857142856 (CURVE_W5=缺 threshold=10) |
| SC4_price_spread | 1.1684954340431823 |
| SC5_ports_with_sails | 16 |
| SC5_cold5_sails | 4938 |
| SC5_total_sails | 17879 |
| SC6_trader_alive | 41 |
| SC6_frozen_sum | 0 |
| SC7_map_sat | 662.25 |
| SC7_end_pop poor/citizen/rich | 17733 / 11882 / 1697 |
| SC8_s_per_day | ~0.35–0.62 (CPU-labeled) |
| SC9_unmet | 缺 |

## Scorecard Tier-2 full scope (seeds 1–2 identical on measured fields)

| metric | value |
|---|---|
| SC1_zero_stock_share | (see scorecard.csv days=1800) |
| SC5_cold5_sails | 22916 |
| SC5_total_sails | 83146 |
| SC6_trader_alive | 37 |
| SC8_s_per_day | s1=0.3157 (Xeon 6975P-C); s2=0.2771 (EPYC 9V45) |

LN4: `artifacts/L1-d1800-s*-2/probe/liner-decisions.csv` has per-day rows (1800 days + total); Tier-1 packs predate LN4 day-flush fix.

## Paired

`paired.csv`: filled arm−BASE INT (C7) for Tier-1 seeds 1–8 × seasons+full. Source=`overnight-17-97-BASE/scorecard-INT.csv` (BASE orphan tip `73a8c89fe8f45fc4110a855063518f60617210dd`). base=ok for 40/40 rows. Cross-seed stats appended. Tier-2 paired still 缺 (no BASE Tier-2 INT scorecard in store). SC9_unmet=缺 (defs differ). SC8_s_per_day uses BASE `all.s_per_day` as published.

## S9a 簡化

- Lane: LINER L-丙 circular routes prototype (orphan; no product PR)
- Product: INT + Y probe + env M1B_LINER_ARM=L1
- Branch kept: exp-1797-liner
- Tier-1 + Tier-2 (-2) delivered

## 執行者觀察（標為意見）

本節不含數字結論。航線設計在看結果前鎖定；關閉開關時輸出與 INT 探針基準一致。配對差待 BASE 記分卡齊後補。
