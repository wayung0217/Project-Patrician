report.md
# 17-92 Lane P EXPLORE-GAP report

ASOF_HKT=2026-11-28 23:13 Asia/Hong_Kong  
Bounds: no merge / no PR / no force-push / facts only (B-7). No judgment on adopting A1/A2.  
Product pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. Trial branch `explore-gap-1792` (delete after pack).

## Delivered

- p0-baseline.txt, p1-probe-diff(+parts), p1-probe-rebuild-compare.txt, a2-gap.txt
- p2-determinism.txt … p9-timing.txt, failed-runs.txt, lane.txt, report.md
- artifacts/A{0,1,2}_d360_s{1,2,3} thin + `*_full.zip` raw
- orphan_sha.txt / orphan_push.log / verify-branch-deleted.txt (S9d)

## Actions

| what | id | status |
|------|-----|--------|
| M1b-Explore-Gap-1792 | [46155180331](https://github.com/wayung0217/Project-Patrician/actions/runs/46155180331) | failure (parse) |
| M1b-Explore-Gap-1792b | [46156236464](https://github.com/wayung0217/Project-Patrician/actions/runs/46156236464) | success 9/9 |

## Trial branch

- Created `explore-gap-1792` from `25a398492fa568a223fb4802adbb4f15bc40bcbb`
- Final SHA `b59368dcf4970821eaf4e5e26ac09872494ba90f`
- Workflows `.github/workflows/explore-gap-1792.yml` then retry `.github/workflows/explore-gap-1792b.yml`
- No PR opened; no force-push
- Deleted after pack assembly (authorized B-5)

## A2

STATUS=STOPPED  
GAP=OPENING never pruned / never invisible by age ONLY blocked when WINDOW_DAYS==DECAY_DAYS==28 (weight=decay-age≤0; mixed samples can corrupt consensus). Requires price/weight/age math change → stop, do not invent.  
Matrix A2×seeds emit gap artifact only (no sim).

## P0 baseline

```
PRODUCT_BASE=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_TREE=adc21ebce033a02bd00f5225dca1d5a717fe0dc9
TRADER=bdb1601f212a2f286033596cddc2d0fbd5a1819c
INTEL=bf057cf9551c155b6117425e30fb572a3e0d28d8
GOODS=c41cd983db11cf280a6939cd14a0dcfdbadc6bb1
BLOB_MATCH=yes (all three)
PROBE_2e5e7ec_REACHABLE=no; rebuild from overnight-17-91-P diffs identical_norm=yes
```

## P2 determinism vs overnight-17-91-P A0

```
P2_DETERMINISM=PASS
A0 s1/s2/s3 season_ports.csv + trader_summary.csv byte_identical=True vs artifacts/d360_s*
```

## Five-port / explore (from p3)

```
A0,1 total_sailed=4054 explore=1076 explore_to_five=72 five_out_sum=276 five_in_sum=252 Naha_in=0
A0,2 total_sailed=4073 explore=1047 explore_to_five=136 five_out_sum=595
A0,3 total_sailed=4079 explore=1073 explore_to_five=109 five_out_sum=433
A1,1 total_sailed=3148 explore=802 explore_to_five=337 five_out_sum=794 Naha_in=127
A1,2 total_sailed=3334 explore=787 explore_to_five=309 five_out_sum=801
A1,3 total_sailed=3290 explore=813 explore_to_five=425 five_out_sum=826
```

## Coverage sample (p4 A0 s1 / A1 s1)

See p4-coverage.txt. Excerpt A0 seed1 / A1 seed1 day 360:

```
## arm=A0 seed=1
day=1 n0_pairs=0 five_D_pairs=75 five_n1=75
day=30 n0_pairs=198 five_D_pairs=75 five_n1=11
day=60 n0_pairs=205 five_D_pairs=75 five_n1=5
day=90 n0_pairs=202 five_D_pairs=75 five_n1=8
day=180 n0_pairs=205 five_D_pairs=75 five_n1=3
day=270 n0_pairs=200 five_D_pairs=75 five_n1=5
day=360 n0_pairs=209 five_D_pairs=75 five_n1=2

## arm=A1 seed=1
day=1 n0_pairs=0 five_D_pairs=75 five_n1=75
day=30 n0_pairs=200 five_D_pairs=75 five_n1=9
day=60 n0_pairs=198 five_D_pairs=75 five_n1=9
day=90 n0_pairs=179 five_D_pairs=75 five_n1=18
day=180 n0_pairs=199 five_D_pairs=75 five_n1=13
day=270 n0_pairs=193 five_D_pairs=75 five_n1=16
day=360 n0_pairs=190 five_D_pairs=75 five_n1=18

```

## Timing (p9)

```

arm=A0 seed=1 duration_s=902 status=ok cpu_model=AMD EPYC 9V74 80-Core Processor
arm=A0 seed=2 duration_s=882 status=ok cpu_model=AMD EPYC 9V74 80-Core Processor
arm=A0 seed=3 duration_s=1139 status=ok cpu_model=INTEL(R) XEON(R) PLATINUM 8573C
arm=A1 seed=1 duration_s=905 status=ok cpu_model=AMD EPYC 7763 64-Core Processor
arm=A1 seed=2 duration_s=942 status=ok cpu_model=AMD EPYC 7763 64-Core Processor
arm=A1 seed=3 duration_s=601 status=ok cpu_model=Intel(R) Xeon(R) 6973P-C
arm=A2 seed=1 duration_s=0 status=stopped_gap cpu_model=AMD EPYC 7763 64-Core Processor
arm=A2 seed=2 duration_s=0 status=stopped_gap cpu_model=AMD EPYC 9V74 80-Core Processor
arm=A2 seed=3 duration_s=0 status=stopped_gap cpu_model=Intel(R) Xeon(R) 6975P-C
```

## S9a A 基線

```
BRANCH=explore-gap-1792 (temp; deleted)
HEAD_SHA=b59368dcf4970821eaf4e5e26ac09872494ba90f
BASE_SHA=25a398492fa568a223fb4802adbb4f15bc40bcbb
NO_PR=yes
NO_FORCE_PUSH=yes
A2=STOPPED
```

## Orphan

```
ORPHAN_BRANCH=review/overnight-17-92-P
ORPHAN_SHA=d65413cf62b71e28aebbc0545554a8582a80c1d6
TIP=see orphan_push.log tip=
FILES_TOTAL=see FILES_TOTAL.txt
P2_DETERMINISM=PASS
```
