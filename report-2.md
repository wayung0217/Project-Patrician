report-2.md
# 17-97 Lane BOARD report (Tier-2)

ASOF_HKT=2026-11-30 09:25 Asia/Hong_Kong  
Bounds: measure ceiling only / no merge / no PR / facts only. Append-only (-2); T1 untouched.

## Tip

```
BRANCH=exp-1797-board
HEAD=13e29b502fec954fa20c231648ef7b2ccf8ff49a
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BASE_ORPHAN_TIP=73a8c89fe8f45fc4110a855063518f60617210dd
T1_ORPHAN_TIP=09499547a7da650b229d4de6ac3b093880f7a93e
TIER2_RUN=46307519903
```

## Days

| arm | seeds | days | note |
|-----|------:|-----:|------|
| B1 | 1–2 | 1800 | est max ~225 min from T1; kept 1800 (no 1080 cut) |
| B2 | 1–2 | 1800 | same |

Workflow: `board-1797-2.yml`. Run [46307519903](https://github.com/wayung0217/Project-Patrician/actions/runs/46307519903) SUCCESS 4/4.

## Scorecard / paired

- `scorecard-2.csv`: 84 rows = 4 runs × (20 seasons + all).
- `paired-2.csv` / `paired-agg-2.csv`: arm − BASE INT 1800d (`overnight-17-97-BASE/scorecard-2.csv`).

| metric | B1 mean_diff (n=2, ss) | B2 mean_diff (n=2, ss) |
|---|---|---|
| zero_stock_share | -0.023828 (ss=2) | -0.039453 (ss=2) |
| high_band_share | 0.003683 (ss=2) | 0.019643 (ss=2) |
| surplus_share | 0.005357 (ss=2) | -0.004632 (ss=2) |
| price_spread | 0.019741 (ss=2) | 0.018225 (ss=2) |
| cold5_sails | -561.000 (ss=2) | 1705.000 (ss=2) |
| total_sails | -1923.500 (ss=1) | 3651.000 (ss=2) |
| trader_alive | -4 (ss=2) | 18 (ss=2) |
| map_sat | 14.59375 (ss=1) | 79.25 (ss=2) |
| end_pop_poor | -4052.500 (ss=2) | -5830.000 (ss=2) |
| end_pop_citizen | 4522.500 (ss=2) | 5072.000 (ss=2) |
| end_pop_rich | -517.000 (ss=2) | 643.500 (ss=2) |
| unmet_top3_shortfall_sum | -146956.000 (ss=2) | -291619.000 (ss=2) |

SC8 s_per_day in paired files; C8: do not cross-CPU compare (see `board-bd5-2.csv` / timing.txt).

## BD5

Source=`board-bd5-2.csv`.

| run | evals/day | msec_eval/day | cpu |
|---|---:|---:|---|
| board-b1-d1800-s1-2 | 66.36 | 329.51 | AMD EPYC 7763 64-Core Processor |
| board-b1-d1800-s2-2 | 66.79 | 389.31 | Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz |
| board-b2-d1800-s1-2 | 101.71 | 658.70 | AMD EPYC 7763 64-Core Processor |
| board-b2-d1800-s2-2 | 103.44 | 586.15 | INTEL(R) XEON(R) PLATINUM 8573C |

## Y probe

All 4 Tier-2 runs: y-replay `cash_delta_all=0`.

## Failed runs

See `failed-runs-2.txt`: none.

## Orphan

Append -2 files onto `review/overnight-17-97-BOARD`. Keep `exp-1797-board`. No PR.

