report.md
# 17-97 Lane BASE report (Tier-1 batch)

ASOF_HKT=2026-11-30 02:15 Asia/Hong_Kong  
Bounds: measure only / no merge / no PR / no force-push / facts only.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. INT tree `ad2b684e9ab705f19c1670b68259dcfbd1196397`.

## Tip / INT

```
origin/main=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
git_log_25a3984..origin/main=e3f84aa 20261129 - 09:21 - docs
X_108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
MERGE=#107 abcce0e → #109 de2ab9b → #108 e84ba7c
CONFLICT=none
INT_BRANCH=int-1797
INT_HEAD=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH_OTHER_LANES=yes
WORKFLOW_BRANCH=base-1797
PROBE_SIM_ENGINE_CONFLICT=none
```

See `int-tree.txt` / `lane.txt`.

## Smoke / C6

| job | days | seed | probe | duration_s | CPU | status |
|-----|-----:|-----:|------:|----------:|-----|--------|
| smoke-1d | 1 | 1 | 1 | 62 | AMD EPYC 9V74 80-Core Processor | success |
| smoke-90d | 90 | 1 | 1 | 505 | AMD EPYC 9V45 96-Core Processor | success |
| c6-off | 90 | 1 | 0 | 515 | AMD EPYC 9V45 96-Core Processor | success |
| c6-int | 90 | 1 | 0 | 882 | AMD EPYC 7763 64-Core Processor | success |

Run: [46274862223](https://github.com/wayung0217/Project-Patrician/actions/runs/46274862223)  
C6_PASS=True — season_ports/cells/trader_summary/obs_ext byte-equal; summary sans elapsed_ms equal.  
y-replay equal_no=0; check_conservation_rc=0. See `base-c6.txt`.

## B1 Tier-1 INT+probe

Run: [46277620616](https://github.com/wayung0217/Project-Patrician/actions/runs/46277620616) success 8/8. Retries=0.

| seed | duration_s | elapsed_ms | CPU | total_sails | trader_alive |
|---:|---:|---:|---|---:|---:|
| 1 | 2635 | 2634178 | AMD EPYC 7763 64-Core Processor | 6631 | 47 |
| 2 | 2611 | 2609578 | AMD EPYC 7763 64-Core Processor | 7776 | 38 |
| 3 | 1865 | 1863538 | AMD EPYC 9V74 80-Core Processor | 7194 | 37 |
| 4 | 2729 | 2727838 | AMD EPYC 7763 64-Core Processor | 6972 | 42 |
| 5 | 2600 | 2599007 | AMD EPYC 7763 64-Core Processor | 6863 | 46 |
| 6 | 1851 | 1850205 | Intel(R) Xeon(R) 6975P-C | 6938 | 41 |
| 7 | 2783 | 2781729 | AMD EPYC 7763 64-Core Processor | 7185 | 40 |
| 8 | 2055 | 2053719 | INTEL(R) XEON(R) PLATINUM 8573C | 7048 | 37 |

Full: `base-runs.txt`. Conservation: all 8 seeds equal_no=0, check_conservation_rc=0.  
★ Do not cross-CPU compare (C8).

## B2 A0 scorecard (not re-run)

Sources: review/overnight-17-92-P A0_d360_s1–s3 (season_cells/obs_ext from `*_full.zip`); review/overnight-17-96-N d360-s4–s13.  
sha256: `base-a0-sha256.txt`. Rows in `scorecard.csv` arm=A0. trader_alive=缺 (no Y balances on A0/N).

## B3 paired INT−A0 seeds 1–8

`paired-vs-A0.csv` + `paired-vs-A0-agg.csv`. Sample all-scope mean_diff (INT−A0):

| metric | n | mean_diff | sample_sd | same_sign_count |
|---|---:|---:|---:|---:|
| total_sails | 8 | 2908.25 | (file) | 8 |
| cold5_sails | 8 | 1432.75 | | 8 |
| zero_stock_share | 8 | -0.05329241071428571 | | 8 |
| map_sat | 8 | 118.890625 | | 8 |
| trader_alive | 0 | 缺 | 缺 | 缺 |

## B4 sail_count

`base-ports-by-season.csv` — INT season×port sail_count (512 rows).  
`base-cold-ports.csv` — PT-04/05/08/09/11 per seed per season (160 rows).

## Budget

`base-budget.txt` — smoke s/day then Tier-1 actual mean 6.642 s/day; Tier-2 keep 1800 (max est 231.9 min < 345).

## S9a simplified

- Lane BASE L-甲; orphan review/overnight-17-97-BASE; int-1797 kept; base-1797 workflow branch.
- No product PR; no merge; no touch 17-94/95/96 branches.
- Tier-1 orphan first; Tier-2 later as -2 files new commit.

## 执行者观察（标为意见）

本批仅交付 Tier-1 度量与记分卡；Tier-2 另批。意见节不含数字结论。
