report-2.md
# 17-97 Lane ORAC report (Tier-2)

ASOF_HKT=2026-11-30 06:55 Asia/Hong_Kong  
Bounds: measure ceiling only / no merge / no PR / facts only. Append-only (-2); T1 untouched.

## Tip

```
BRANCH=exp-1797-orac
HEAD=412d3d4f9891ef8d7bad01890bc59618331fca96
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BASE_ORPHAN_TIP=73a8c89fe8f45fc4110a855063518f60617210dd
T1_ORPHAN_TIP=4311f58536511ac24e3282d877714e9674a2f9a4
```

## Days

| arm | days | note |
|-----|-----:|------|
| O1 | 1800 | |
| O2 | 1800 | START_CASH engine×10 once (=1e7); T1 had double×10 |
| O3 | 1080 | CUT; T1 max 4758s/360 → 1800≈397min>345 |
| O3u | 1800 | |

See `orac-budget-2.txt`.

## Runs

[46303257256](https://github.com/wayung0217/Project-Patrician/actions/runs/46303257256) success 8/8. Conservation equal_no=0.  
Full: `orac-runs-2.txt`. ★ No cross-CPU compare (C8).

| arm | seed | days | duration_s | total_sails (all) | trader_alive | zero_stock_share (all) | map_sat (all) |
|-----|-----:|-----:|----------:|------------------:|-------------:|-----------------------:|--------------:|
| O1 | 1 | 1800 | 1873 | (mean 44217) | 44 | 0.5873883928571428 | 627.875 |
| O1 | 2 | 1800 | 2685 | | 44 | | |
| O2 | 1 | 1800 | 1837 | (mean 44602) | 48 | 0.5857142857142857 | 624.375 |
| O2 | 2 | 1800 | 2406 | | 48 | | |
| O3 | 1 | 1080 | 6861 | 0 | 0 | 0.47470238095238093 | 750.9375 |
| O3 | 2 | 1080 | 7782 | 0 | 0 | | |
| O3u | 1 | 1800 | 296 | 0 | 0 | 0.5765625 | 719.125 |
| O3u | 2 | 1800 | 285 | 0 | 0 | | |

## Scorecard / paired (-2)

- `scorecard-2.csv` — seasons + all (152 rows).
- `paired-2.csv` / `paired-agg-2.csv` — arm−BASE INT seeds 1–2; note BASE_INT is 360d (scope all).

Sample mean_diff (arm−BASE), n=2:

| arm | metric | mean_diff | same_sign |
|-----|--------|----------:|----------:|
| O1 | zero_stock_share | -0.011662946428571463 | 2 |
| O1 | total_sails | 37013.5 | 2 |
| O2 | zero_stock_share | -0.013337053571428559 | 2 |
| O2 | trader_alive | 5.5 | 2 |
| O3 | zero_stock_share | -0.12434895833333337 | 2 |
| O3u | zero_stock_share | -0.022488839285714324 | 2 |

## 執行者觀察（標為意見）

Tier-2 僅量測與追加交付；不對結果做優化結論。
