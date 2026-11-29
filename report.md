report.md
# 17-97 Lane BOARD report (Tier-1)

ASOF_HKT=2026-11-30 04:21 Asia/Hong_Kong
Bounds: measure ceiling only / no merge / no PR / no force-push / facts only.  
Do not claim optimized.

## Tip / INT

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
X_108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH_BASE=yes
BRANCH=exp-1797-board
HEAD=dd8ed0747013aaa7fcad212df2f67f2042398c2c
BASE_ORPHAN_TIP=73a8c89fe8f45fc4110a855063518f60617210dd
TIER1_RUN=46275218127
```

## Design / budget (C5)

- `board-design.txt` committed before runs (commit `35c1d60`).
- `board-budget.txt`: max-parallel 2; Tier-1 = B1×8 + B2×8 @ 360d + C6×2 @ 90d.
- B2 20% city freight subsidy = experiment value, not a recommendation (BD4).
- CashLedger allowlist `SYS-17-BOARD-1797` on this experiment branch only.

## C6

Run [46275218127](https://github.com/wayung0217/Project-Patrician/actions/runs/46275218127) SUCCESS 18/18.  
`c6-result.txt`=PASS. season_ports/cells/trader_summary/obs_ext EQ; summary sans elapsed_ms EQ.  
C6 jobs have no probe/ in artifact; Tier-1 B1/B2 y-replay `cash_delta_all=0` all 16 runs.

## Scorecard / paired (C7)

- `scorecard.csv`: 80 rows = 16 runs × (4 seasons + all); columns match BASE `_scorecard.py` FIELDS.
- `paired.csv`: per-seed arm−BASE INT on scope=all; source=`overnight-17-97-BASE/scorecard-INT.csv` (orphan tip `73a8c89`).
- `paired-agg.csv`: mean / sample_sd / min / max / same_sign_count across seeds 1–8.

### Paired agg (scope=all, arm − BASE INT)

| metric | B1 mean_diff (n=8, ss) | B2 mean_diff (n=8, ss) |
|---|---|---|
| zero_stock_share | -0.064174 (ss=8) | -0.055455 (ss=8) |
| high_band_share | 0.012695 (ss=7) | 0.009626 (ss=7) |
| surplus_share | -0.007045 (ss=8) | -0.005232 (ss=8) |
| price_spread | -0.002611 (ss=4) | 0.007895 (ss=5) |
| cold5_sails | 451.500 (ss=8) | 303.750 (ss=8) |
| total_sails | 2779.125 (ss=8) | 1697.625 (ss=8) |
| trader_alive | -10.375 (ss=8) | 2.25 (ss=2) |
| map_sat | 63.46875 (ss=8) | 55.585938 (ss=8) |
| end_pop_poor | -2091.500 (ss=8) | -2074.875 (ss=8) |
| end_pop_citizen | 1743.000 (ss=8) | 1743.875 (ss=8) |
| end_pop_rich | 186.250 (ss=8) | 174.250 (ss=8) |
| unmet_top3_shortfall_sum | -109462.250 (ss=8) | -107793.500 (ss=8) |

SC8 `s_per_day` diffs present in paired files but **C8: do not cross-CPU compare** (runners mix EPYC 7763 / 9V74 / Xeon — see per-run `timing.txt` / `board-bd5.csv`).

## BD5 eval call/msec

Source=`artifacts/board-*/board/board-eval.csv` → `board-bd5.csv`.

| arm | evals/day mean [min,max] | msec_eval/day mean [min,max] |
|---|---|---|
| B1 | 105.57 [102.81, 107.22] | 585.25 [375.18, 737.15] |
| B2 | 108.77 [106.38, 111.62] | 537.51 [473.21, 639.96] |

CPU labeled per run in `board-bd5.csv` / `timing.txt`.

## Failed runs

See `failed-runs.txt`: none (retries=0).

## Orphan

See `orphan_sha.txt` / `orphan_tip.txt` / `orphan_push.log` / `ls-tree.txt` after push.  
Branch `review/overnight-17-97-BOARD`. Keep `exp-1797-board`. No PR.

## Tier-2

Pending after Tier-1 orphan: seeds 1–2 @ 1800d (cut 1080 if est>345 min); -2 filenames; new commit.

