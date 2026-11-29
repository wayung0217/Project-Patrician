report.md
# 17-97 Lane ORAC report (Tier-1)

ASOF_HKT=2026-11-30 03:35 Asia/Hong_Kong  
Bounds: measure ceiling only / no merge / no PR / no force-push / facts only.  
Do not claim optimized.

## Tip / INT

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
X_108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH_BASE=yes
BRANCH=exp-1797-orac
HEAD=9f17990ec3cc93e81d35c508d18e0cc28ff3fa06
PROBE_SHA=795000a5d395420d09bce6633d922d1da0680a24
BASE_ORPHAN_TIP=73a8c89fe8f45fc4110a855063518f60617210dd
```

## Relocator / design

- `orac-relocator.txt`: stock SimRelocator = FRM-SYS23-04; Za RELOCATE=false; not drop-in for O3 thresholds+budget.
- `orac-design.txt` committed before runs (C5). `orac-fixlog.txt`: O2 START_CASH double×10 as-run.

## C6

Run B [46276879189](https://github.com/wayung0217/Project-Patrician/actions/runs/46276879189) after A fail (compare strip).  
`c6_result.txt`=PASS. season_ports/cells/trader_summary/obs_ext equal; summary sans elapsed_ms equal.  
y-replay equal_no=0 both sides.

## Tier-1 arms × seeds 1–8 × 360d

Run B success 32/32. max-parallel 3. Retries=1 (workflow filename). Conservation: all jobs y_replay equal_no=0.  
Full table: `orac-runs.txt`. ★ No cross-CPU compare (C8).

| arm | duration_s min–max (mean) | mean zero_stock_share (all) | mean total_sails | trader_alive (all seeds) | mean map_sat |
|-----|--------------------------:|----------------------------:|-----------------:|--------------------------:|-------------:|
| O1 | 328–519 (432) | 0.5479910714285714 | 8772 | 48 | 791.9375 |
| O2 | 312–504 (395) | 0.5479910714285714 | 8772 | 48 | 791.9375 |
| O3 | 2894–4758 (3654) | 0.4107142857142857 | 0 | 0 | 903.0 |
| O3u | 78–166 (115) | 0.4174107142857143 | 0 | 0 | 922.625 |

Facts: O1/O2 season_ports sha256 equal seeds 1–8. O2 log START_CASH=1e8 (fixlog). O3/O3u TRADERS=false; O3 fleet_capacity_sum=36250.

## Scorecard / paired

- `scorecard.csv` — SC1–SC9 per season + all (160 rows).
- `paired.csv` — arm−BASE INT per seed; `paired-agg.csv` cross-seed mean/sd/min/max/same_sign.
- BASE reference: review/overnight-17-97-BASE tip `73a8c89` scorecard-INT all-scope.

Sample all-scope mean_diff (arm−BASE), n=8:

| arm | metric | mean_diff | same_sign_count |
|-----|--------|----------:|----------------:|
| O1 | zero_stock_share | -0.05608258928571433 | 8 |
| O1 | total_sails | 1696.125 | 8 |
| O1 | map_sat | 70.2421875 | 8 |
| O1 | unmet_top3_shortfall_sum | -159496.625 | 8 |
| O2 | zero_stock_share | -0.05608258928571433 | 8 |
| O3 | zero_stock_share | -0.19335937500000003 | 8 |
| O3 | map_sat | 181.3046875 | 8 |
| O3u | zero_stock_share | -0.18666294642857142 | 8 |
| O3u | map_sat | 200.9296875 | 8 |

## Budget

See `orac-budget.txt`. Tier-2 not in this orphan batch (B-11 Tier-1 first).

## S9a A–C

- Lane ORAC L-丙; branch kept; no PR.
- Deliverables: report lane design budget relocator fixlog scorecard paired runs c6 artifacts orphan.

## 執行者觀察（標為意見）

本批只做天花板量測與交付打包；不對結果做優化結論。
