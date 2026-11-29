report.md
# 17-97 Lane SOLV report (Tier-1 batch)

ASOF_HKT=2026-11-30 07:40 Asia/Hong_Kong  
Bounds: measure only / no merge / no PR / no force-push / facts only.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. INT tree `ad2b684e9ab705f19c1670b68259dcfbd1196397`.

## Tip / INT

```
X_108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
MERGE=#107 abcce0e → #109 de2ab9b → #108 e84ba7c
CONFLICT=none
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH_BASE=yes
BRANCH=exp-1797-solv
HEAD=83d1bc1f15ddbd54d1d7d71ea7e4dc3f9f19a7b4
Y_REF=508a86929923702a23c7563d9c632d6673bb8ff5
```

## Smoke / C6

| job | days | seed | arm | duration_s | status |
|-----|-----:|-----:|-----|----------:|--------|
| smoke-1d | 1 | 1 | S0 | 83 | success |
| budget-90d | 90 | 1 | S0 | 861 | success |
| c6-off | 90 | 1 | (unset) | (see solv-c6.txt) | success |
| c6-int | 90 | 1 | INT+Y | (see solv-c6.txt) | success |

Run: [46274883379](https://github.com/wayung0217/Project-Patrician/actions/runs/46274883379)  
C6_PASS=True — season_ports/trader_summary/season_cells/summary(sans elapsed_ms) byte-equal. See `solv-c6.txt`.

## Tier-1 arms S0–S4 × seeds 1–8 × 360

Run same [46274883379](https://github.com/wayung0217/Project-Patrician/actions/runs/46274883379) success 40/40 tier1 + 3 smoke/c6. Retries=0.

| arm | seeds_ok | total_sails mean (scope=all) | trader_alive mean |
|-----|---------:|-----------------------------:|------------------:|
| S0 | 8 | 7075.875 | 41.0 |
| S1 | 8 | 5879.25 | 47.375 |
| S2 | 8 | 5445.75 | 47.5 |
| S3 | 8 | 7075.875 | 41.0 |
| S4 | 8 | 7075.875 | 41.0 |

Full: `solv-runs.txt`. Scorecard: `scorecard.csv`. Paired vs BASE INT: `paired.csv` / `paired-agg.csv` (BASE scorecard-INT.csv; orphan tip note 73a8c89).

Probe v2 concat: `solv-cashflow.csv`, `solv-trader-season.csv`, `solv-alive-curve.csv`.

y-replay: per-job `probe/y-state.txt` post_fail (see solv-runs). Conservation required; see run log.

## Budget

See `solv-budget.txt`.

## Artifacts

Per-job slim zips under `artifacts/*.zip` (sim_runner.log omitted).

## S9a

- Lane: SOLV (exp-1797-solv kept; no PR)
- Product INT tree ad2b684…
- Tier-1 orphan: review/overnight-17-97-SOLV
- Tier-2: pending (-2 filenames)

## 執行者觀察（標為意見）

（無數字結論）Tier-2 尚未開跑。
