report.md
# 17-97 Lane LINER report

ASOF_HKT=2026-11-29 23:55 Asia/Hong_Kong  
Bounds: no PR / no merge / no force-push / facts only. Keep `exp-1797-liner`.

## Tip / INT

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
D=#107 abcce0e0ad0e6bbe08236012226d5f8a7f8d4510
M=#109 de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99
X=#108 e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397 (matches BASE)
BRANCH=exp-1797-liner HEAD=6907b18a3c5a87047b96c87f559aba066e0fcd69
INT_Y_REF=354e0c1e96022d3c120f462e9ee92a7eb53dba88
```

## Design (C5)

`liner-design.txt` committed before L1 product change. Routes R1–R8 locked; COLD5=PT-04/05/08/09/11 each ≥2. Not revised after scores.

## C6

`c6-equal.txt`: seed1 --days 90, arm unset, strip elapsed_ms — season_ports / trader_summary / season_cells / summary all equal=True vs INT+Y.

## Runs

| job | days | seed | arm | duration_s | cpu | status |
|---|---:|---:|---|---:|---|---|
| smoke | 1 | 1 | L1 | 38 | AMD EPYC 9V45 | ok |
| budget | 90 | 1 | L1 | 63 | AMD EPYC 9V45 | ok |
| C6-off | 90 | 1 | (off) | ~882 | (job) | ok |
| C6-int | 90 | 1 | (off@INT_Y) | ~936 | (job) | ok |
| Tier-1 | 360 | 1 | L1 | 163 | Intel Xeon 6975P-C | ok |
| Tier-1 | 360 | 2 | L1 | 178 | Xeon Platinum 8573C | ok |
| Tier-1 | 360 | 3 | L1 | 162 | Intel Xeon 6975P-C | ok |
| Tier-1 | 360 | 4 | L1 | 134 | AMD EPYC 9V45 | ok |
| Tier-1 | 360 | 5 | L1 | 167 | Intel Xeon 6975P-C | ok |
| Tier-1 | 360 | 6 | L1 | 128 | AMD EPYC 9V45 | ok |
| Tier-1 | 360 | 7 | L1 | 225 | AMD EPYC 7763 | ok |
| Tier-1 | 360 | 8 | L1 | 226 | AMD EPYC 7763 | ok |

Actions: [46275220645](https://github.com/wayung0217/Project-Patrician/actions/runs/46275220645) success 11/11. Retries=0. max-parallel=1.

## Scorecard (full scope; SC1–SC9)

All 8 seeds identical on measured full-scope fields (liner path skips explore RNG):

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
| SC8_s_per_day | ~0.35–0.63 (CPU-labeled; seed1=0.4504) |
| SC9_unmet | 缺 |

LN4: liner-decisions.csv per job under artifacts/*/probe/ (total decisions=17879 usec recorded).

## Paired

`paired.csv`: BASE INT Tier-1 artifacts not yet in store (BASE run 46277620616 queued at pack time) → base=缺 for all seeds. Update when BASE scorecards land.

## S9a 簡化

- Lane: LINER L-丙 circular routes prototype (orphan; no product PR)
- Product: INT + Y probe + env M1B_LINER_ARM=L1
- Branch kept: exp-1797-liner

## 執行者觀察（標為意見）

本節不含數字結論。航線設計在看結果前鎖定；關閉開關時輸出與 INT 探針基準一致。配對差待 BASE 記分卡齊後補。
