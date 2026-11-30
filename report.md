report.md
# 17-99 Lane TF report (Tier-1)

ASOF_HKT=2026-11-30 13:30 Asia/Hong_Kong
Bounds: measure only / no merge / no PR / facts only.
Pin INT tree `ad2b684e9ab705f19c1670b68259dcfbd1196397`. Branch `exp-1799-tf`.

## Tip / INT
```
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH_BASE=yes
BRANCH=exp-1799-tf
HEAD=fa927106a3cc6b997bc067e5682173cfbb4f3c10
C6_PASS=True
GATE_RUN=46347433622
TIER1_FAIL_ZERO_SAIL=46349563613
TIER1_RETRY=46355467194
```

## Smoke / C6 / Budget
See `tf-c6.txt`, `tf-budget.txt`. y-replay conservation rc=0 on budget-90d-A.

## Fixlog
See `tf-fixlog.txt` Fix-1 (lazy SeaLanes waypoint fill). First Tier-1 matrix discarded for measurement (sail=0).

## Tier-1 arms A–D × seeds 1–8 × 360
Run [46355467194](https://github.com/wayung0217/Project-Patrician/actions/runs/46355467194) success 32/32.

| arm | seeds_ok | total_sails (scope=all) | trader_alive |
|-----|---------:|------------------------:|-------------:|
| A | 8 | 3007.0 | 42 |
| B | 8 | 3023.0 | 34 |
| C | 8 | 3023.0 | 34 |
| D | 8 | 3034.0 | 33 |

Full: `tf-runs.txt`. Scorecard: `scorecard.csv`. Paired vs BASE INT: `paired.csv` / `paired-agg.csv`.
SC10–SC14: `tf-sc10-14.csv`. T1 evidence: `tf-grep.txt`.

## Artifacts
Per-job zips under `artifacts/tf-*-d360-s*.zip` (sim_runner.log omitted).

## S9a
Tier-1 deliverable batch. Tier-2 complete: see `report-2.md` / run 46359766283.

## 執行者觀察（標為意見）
意見：第一批 Tier-1 因 boot 序 bug 航次為零，已修後重跑；本節不含數字結論。
