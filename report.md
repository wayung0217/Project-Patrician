report.md
# 17-97 Lane FLEET report (Tier-1 batch)

ASOF_HKT=2026-11-30 09:55 Asia/Hong_Kong  
Bounds: measure only / no merge / no PR / no force-push / facts only. Prefer scenario overrides. No decision-rule edits.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. INT tree `ad2b684e9ab705f19c1670b68259dcfbd1196397`. Branch `exp-1797-fleet` kept.

## Tip / INT

```
INT_COMMIT=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
X_108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
BRANCH=exp-1797-fleet
FLEET_TIP=1b64234a0edab26b37c6c85a0f82796a0401a2ed
F1_HEAD=c61dda7bdf2cd71965ddfd3cce9bbc65cf1c8450
PROBE_SIM_ENGINE_CONFLICT=none
SWITCH=M1B_FLEET_1797=off|x2|x4 (prepared JSON copy only)
```

## SHIP_MIX INT vs F1

| arm | N | mix | SH-01 / SH-03 | capacity_dan |
|---|---:|---|---|---:|
| INT | 191 | `[4×47, 3]` | 115 / 76 | 36250 |
| F1 x2 | 382 | `[8×47, 6]` | 230 / 152 | 72500 |

See `ship_mix_values.txt` / `fleet-design.txt`.

## Wave0 / C6

Run: [46275020845](https://github.com/wayung0217/Project-Patrician/actions/runs/46275020845) success 6/6.  
C6_EQUAL=True — see `c6-equal.txt`.  
Measured: x2≈19.42 s/day; x4≈74.96 s/day (same CPU AMD EPYC 9V74). ★ Do not cross-CPU compare.

## F1 Tier-1 (x2 × seeds 1–8 × 360d)

Run: [46287694518](https://github.com/wayung0217/Project-Patrician/actions/runs/46287694518) success 8/8. max-parallel 2. timeout 345. Retries=0.

| seed | duration_s | elapsed_ms | CPU | total_sails | trader_alive |
|---:|---:|---:|---|---:|---:|
| 1 | 5964 | 5962144 | Intel(R) Xeon(R) 6975P-C | 11257 | 27 |
| 2 | 8151 | (summary) | AMD EPYC 7763 64-Core Processor | 12678 | 18 |
| 3 | 8008 | | AMD EPYC 7763 64-Core Processor | 12674 | 14 |
| 4 | 7943 | | AMD EPYC 7763 64-Core Processor | 13173 | 23 |
| 5 | 6447 | | Intel(R) Xeon(R) 6975P-C | 13099 | 14 |
| 6 | 8167 | | AMD EPYC 7763 64-Core Processor | 12138 | 21 |
| 7 | 6503 | | AMD EPYC 9V74 80-Core Processor | 13036 | 16 |
| 8 | 5756 | | Intel(R) Xeon(R) 6973P-C | 11501 | 19 |

Full: `fleet-runs.txt`. Artifacts: `artifacts/f1-x2-d360-s1..s8/`. Conservation: y-replay gate in workflow (equal=no fail).  
Scorecard: `scorecard.csv` (per season + all).

## Paired F1 − BASE INT

BASE Tier-1 orphan tip `73a8c89fe8f45fc4110a855063518f60617210dd` (`review/overnight-17-97-BASE`).  
`paired.csv` + `paired-agg.csv`. Sample all-scope mean_diff (F1−BASE):

| metric | n | mean_diff | same_sign_count |
|---|---:|---:|---:|
| total_sails | 8 | 5368.625 | 8 |
| cold5_sails | 8 | 1333.0 | 8 |
| zero_stock_share | 8 | -0.032784598214285726 | 8 |
| map_sat | 8 | 42.6953125 | 8 |
| trader_alive | 8 | -22.0 | 8 |

## F2 plan (after this orphan)

seeds 1–2 only (seed 3 cut); --days 360; timeout-minutes 345; arm x4. See `f2-cut-note.txt` / `fleet-budget.txt`.

## Deliverables (Tier-1)

`report.md` `lane.txt` `fleet-design.txt` `fleet-budget.txt` `ship_mix_values.txt` `c6-equal.txt` `fleet-runs.txt` `scorecard.csv` `paired.csv` `paired-agg.csv` `failed-runs.txt` `artifacts/` orphan_* `FILES_TOTAL.txt`

## Executor notes (opinion; no numbered conclusions)

F1 Actions queue sat ~1h before runners; wall spanned multiple CPU models.
