report-2.md
# 17-97 Lane RULE report (Tier-2 batch)

ASOF_HKT=2026-11-30 09:36 Asia/Hong_Kong  
Bounds: measure only; no PR; no merge; keep exp-1797-rule. Append-only to Tier-1 orphan. Intel/fleet unchanged.

## Tip / pin

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BRANCH=exp-1797-rule HEAD=8e217ea34b5391022acec3fde5ff6bfa72df2dcb
ENV=M1B_RULE_1797 R1|R2
BASE_PAIRED_TIP_T2=b04930fd7ff06c5b28c4ad7be314f82e6480ec0e (review/overnight-17-97-BASE scorecard-2)
T2_DAYS=1800 CUT=no (max job ~152 min <345)
```

## Tier-2 runs

Run [46307758295](https://github.com/wayung0217/Project-Patrician/actions/runs/46307758295) conclusion=success 4/4. Retries=0. Failed=none. max-parallel=2.

| arm | seed | days | duration_s | CPU | conservation equal=no |
|---|---:|---:|---:|---|---:|
| R1 | 1 | 1800 | 6262 | AMD EPYC 9V74 80-Core | 0 |
| R1 | 2 | 1800 | 9116 | INTEL XEON PLATINUM 8573C | 0 |
| R2 | 1 | 1800 | 7556 | AMD EPYC 9V45 96-Core | 0 |
| R2 | 2 | 1800 | 8165 | AMD EPYC 9V74 80-Core | 0 |

★ Do not cross-CPU compare (C8).

## Deliverables (-2)

- `scorecard-2.csv` — R1/R2, seasons + all, seeds 1–2, days 1800
- `paired-2.csv` — arm − BASE INT (tip b04930fd scorecard-2)
- `rule-runs-2.txt` / `rule-r3-2.txt` / `failed-runs-2.txt`
- `artifacts/tier2/{R1,R2}-d1800-s{1,2}/`
- `report-2.md`

Tier-1 files untouched. New orphan commit only.
