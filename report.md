report.md
# 17-93 Lane T TIMING-PAIR report

ASOF_HKT=2026-11-28 23:15:16 Asia/Hong_Kong  
Bounds: no product code / no PR / no force-push / L-甲 / facts only (B-10).  
Purpose: same-job interleaved 甲(#105) vs 乙(#106) Za_G0_A0 --days 90 seed 1 ×3.

## Tip / SHAs

```
WORKFLOW_BRANCH=timing-1793-t
WORKFLOW_COMMIT=3c4acb484033bd6f6ec442e47707ddafbbd3ad81
WORKFLOW_TREE=4e0333cd6165543e6d175e60b30307414a94859a
DIFF_VS_25a3984=A .github/workflows/timing-1793-t.yml (only)
JIA_SHA=aa098a8425a4c9d3e10a860a77a40c3f9b3878a6
YI_SHA=25a398492fa568a223fb4802adbb4f15bc40bcbb
AUTHORITATIVE_RUN=46156131868
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46156131868
ARTIFACT=timing-1793-t id=15268757093
```

## Method (T1)

1. Branch `timing-1793-t` @ `25a3984` + workflow only; paths filter on `.github/workflows/timing-1793-t.yml`.
2. One job: two git worktrees 甲=`aa098a8`、乙=`25a3984`; Godot import each; scenario Za_G0_A0 seeds=[1].
3. Interleave 甲、乙、甲、乙、甲、乙 — each `sim_runner --inline --season-progress --day-progress --days 90`.
4. UTC-stamp every stdout line → `progress_timed.txt`; lscpu full at job start and end.
5. Analyze step in workflow failed (`IndentationError`); sims 6/6 exit=0; analysis re-run on Actions artifact (script+outputs in pack). Retries=0.

## Runs (raw)

```
jia_r1 exit=0 wall_s=287 commit=aa098a8425a4c9d3e10a860a77a40c3f9b3878a6
yi_r1 exit=0 wall_s=245 commit=25a398492fa568a223fb4802adbb4f15bc40bcbb
jia_r2 exit=0 wall_s=297 commit=aa098a8425a4c9d3e10a860a77a40c3f9b3878a6
yi_r2 exit=0 wall_s=225 commit=25a398492fa568a223fb4802adbb4f15bc40bcbb
jia_r3 exit=0 wall_s=297 commit=aa098a8425a4c9d3e10a860a77a40c3f9b3878a6
yi_r3 exit=0 wall_s=249 commit=25a398492fa568a223fb4802adbb4f15bc40bcbb
```

CPU (same job): `AMD EPYC 9V45 96-Core Processor` — no cross-CPU compare (T4 / B-11).

## T2 per-run segments (seconds)

See `t-per-run.txt` (verbatim):

```
t-per-run.txt
NOTE=seconds from progress_timed DAY_PROGRESS UTC stamps; same job same machine; analyzed post-artifact after workflow Analyze step IndentationError
SEG_1_27=epoch(day27)-start; SEG_28_90=epoch(day90)-epoch(day27); FULL=epoch(day90)-start
AUTHORITATIVE_RUN=46156131868
CPU=AMD EPYC 9V45 96-Core Processor
label	round	commit	s_1_27	s_28_90	s_full	avg_1_27	avg_28_90	avg_full	n_day_stamps
jia	1	aa098a8425a4c9d3e10a860a77a40c3f9b3878a6	147	140	287	5.444444	2.222222	3.188889	90
yi	1	25a398492fa568a223fb4802adbb4f15bc40bcbb	124	121	245	4.592593	1.920635	2.722222	90
jia	2	aa098a8425a4c9d3e10a860a77a40c3f9b3878a6	155	142	297	5.740741	2.253968	3.300000	90
yi	2	25a398492fa568a223fb4802adbb4f15bc40bcbb	117	108	225	4.333333	1.714286	2.500000	90
jia	3	aa098a8425a4c9d3e10a860a77a40c3f9b3878a6	146	150	296	5.407407	2.380952	3.288889	90
yi	3	25a398492fa568a223fb4802adbb4f15bc40bcbb	128	121	249	4.740741	1.920635	2.766667	90
```

## T2 ratios 乙/甲

See `t-ratios.txt` (verbatim):

```
t-ratios.txt
NOTE=ratio = yi/jia (乙/甲); raw pairs by round + mean of 3; same job AMD EPYC 9V45
AUTHORITATIVE_RUN=46156131868
metric	r1_jia	r1_yi	r1_ratio	r2_jia	r2_yi	r2_ratio	r3_jia	r3_yi	r3_ratio	mean_jia	mean_yi	mean_ratio
seg_1_27_s	147.000000	124.000000	0.843537	155.000000	117.000000	0.754839	146.000000	128.000000	0.876712	149.333333	123.000000	0.823661
seg_28_90_s	140.000000	121.000000	0.864286	142.000000	108.000000	0.760563	150.000000	121.000000	0.806667	144.000000	116.666667	0.810185
full_90_s	287.000000	245.000000	0.853659	297.000000	225.000000	0.757576	296.000000	249.000000	0.841216	293.333333	239.666667	0.817045
avg_daily_1_27	5.444444	4.592593	0.843537	5.740741	4.333333	0.754839	5.407407	4.740741	0.876712	5.530864	4.555556	0.823661
avg_daily_28_90	2.222222	1.920635	0.864286	2.253968	1.714286	0.760563	2.380952	1.920635	0.806667	2.285714	1.851852	0.810185
avg_daily_full	3.188889	2.722222	0.853659	3.300000	2.500000	0.757576	3.288889	2.766667	0.841216	3.259259	2.662963	0.817045
```

## T3 output hashes

See `t-output-hash.txt`. Fact: for all three rounds, 甲 vs 乙 `summary_no_elapsed.csv`, `season_ports.csv`, `season_cells.csv`, `trader_summary.csv`, `obs_ext.csv` are `byte_identical=True`. Within each label, all three rounds identical for those five files.

## Env (lscpu)

Full start+end in `t-env.txt` / `artifacts/lscpu_start.txt` / `artifacts/lscpu_end.txt`.

## S9a A 基線（L-甲簡化）

- Lane T TIMING-PAIR; orphan `review/overnight-17-93-T`
- Product pins: 甲 `aa098a8` (#105 merge)、乙 `25a3984` (#106 merge)
- Temp branch `timing-1793-t` @ `3c4acb4` (workflow-only; deleted after pack)

## S9a B 變更清單

無產品碼。僅臨時 `.github/workflows/timing-1793-t.yml` on `timing-1793-t`。  
`git diff --name-status 25a3984..3c4acb4` → `A .github/workflows/timing-1793-t.yml`

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| T1 | worktrees 甲乙；交錯×3；days90 seed1；lscpu | run 46156131868 sim step success |
| T2 | 1–27 / 28–90 / full + 乙÷甲 | `t-per-run.txt` `t-ratios.txt` |
| T3 | summary(no elapsed_ms)+可比輸出 hash | `t-output-hash.txt`；byte_identical=True |
| T4 | 不跨 job/CPU | single job EPYC 9V45 |

## S9a D 介面清單

無（不改碼）。

## S9a E 自查掃描

N/A（無 .gd 變更）。

## S9a F 測試

未改測。計時為 Actions M1b-Timing-1793-T（非 gut）。

## S9a G 排程與信號

無。

## S9a H 偏離與缺口

- Analyze step IndentationError → job conclusion=failure；sim 6/6 ok；analysis from artifact；retries=0。見 `failed-runs.txt`。
- 不重跑 6×90d（sim 已完整）。

## S9a I 失敗執行

| run | step | reason |
|-----|------|--------|
| 46156131868 | Analyze day segments + hashes | IndentationError: unexpected indent |

## Delivered

- report.md, lane.txt, t-env.txt, t-per-run.txt, t-ratios.txt, t-output-hash.txt
- failed-runs.txt, verify-branch-deleted.txt, orphan_sha.txt, orphan_push.log
- artifacts/（per-run progress_timed、day_epochs、CSVs、lscpu、run_index、shas、scenario）

ORPHAN=`review/overnight-17-93-T` @ `d76260ff6b2324b6b7ac02a765eab5ce674eeb0b` (B-13 orphan_sha.txt)

## FILES_TOTAL

FILES_TOTAL=87

- `artifacts/analyze_timing_1793_t.py.txt`
- `artifacts/branch_meta_before_delete.txt`
- `artifacts/branch_sha_before_delete.txt`
- `artifacts/branch_tree_before_delete.txt`
- `artifacts/jia_r1/commit_sha.txt`
- `artifacts/jia_r1/day_epochs.txt`
- `artifacts/jia_r1/meta.txt`
- `artifacts/jia_r1/obs_ext.csv`
- `artifacts/jia_r1/progress_timed.txt`
- `artifacts/jia_r1/season_cells.csv`
- `artifacts/jia_r1/season_ports.csv`
- `artifacts/jia_r1/summary.csv`
- `artifacts/jia_r1/summary_no_elapsed.csv`
- `artifacts/jia_r1/timing.txt`
- `artifacts/jia_r1/trader_summary.csv`
- `artifacts/jia_r2/commit_sha.txt`
- `artifacts/jia_r2/day_epochs.txt`
- `artifacts/jia_r2/meta.txt`
- `artifacts/jia_r2/obs_ext.csv`
- `artifacts/jia_r2/progress_timed.txt`
- `artifacts/jia_r2/season_cells.csv`
- `artifacts/jia_r2/season_ports.csv`
- `artifacts/jia_r2/summary.csv`
- `artifacts/jia_r2/summary_no_elapsed.csv`
- `artifacts/jia_r2/timing.txt`
- `artifacts/jia_r2/trader_summary.csv`
- `artifacts/jia_r3/commit_sha.txt`
- `artifacts/jia_r3/day_epochs.txt`
- `artifacts/jia_r3/meta.txt`
- `artifacts/jia_r3/obs_ext.csv`
- `artifacts/jia_r3/progress_timed.txt`
- `artifacts/jia_r3/season_cells.csv`
- `artifacts/jia_r3/season_ports.csv`
- `artifacts/jia_r3/summary.csv`
- `artifacts/jia_r3/summary_no_elapsed.csv`
- `artifacts/jia_r3/timing.txt`
- `artifacts/jia_r3/trader_summary.csv`
- `artifacts/lscpu_end.txt`
- `artifacts/lscpu_start.txt`
- `artifacts/run_index.txt`
- `artifacts/scenario.json`
- `artifacts/shas.txt`
- `artifacts/timing-1793-t.yml.txt`
- `artifacts/yi_r1/commit_sha.txt`
- `artifacts/yi_r1/day_epochs.txt`
- `artifacts/yi_r1/meta.txt`
- `artifacts/yi_r1/obs_ext.csv`
- `artifacts/yi_r1/progress_timed.txt`
- `artifacts/yi_r1/season_cells.csv`
- `artifacts/yi_r1/season_ports.csv`
- `artifacts/yi_r1/summary.csv`
- `artifacts/yi_r1/summary_no_elapsed.csv`
- `artifacts/yi_r1/timing.txt`
- `artifacts/yi_r1/trader_summary.csv`
- `artifacts/yi_r2/commit_sha.txt`
- `artifacts/yi_r2/day_epochs.txt`
- `artifacts/yi_r2/meta.txt`
- `artifacts/yi_r2/obs_ext.csv`
- `artifacts/yi_r2/progress_timed.txt`
- `artifacts/yi_r2/season_cells.csv`
- `artifacts/yi_r2/season_ports.csv`
- `artifacts/yi_r2/summary.csv`
- `artifacts/yi_r2/summary_no_elapsed.csv`
- `artifacts/yi_r2/timing.txt`
- `artifacts/yi_r2/trader_summary.csv`
- `artifacts/yi_r3/commit_sha.txt`
- `artifacts/yi_r3/day_epochs.txt`
- `artifacts/yi_r3/meta.txt`
- `artifacts/yi_r3/obs_ext.csv`
- `artifacts/yi_r3/progress_timed.txt`
- `artifacts/yi_r3/season_cells.csv`
- `artifacts/yi_r3/season_ports.csv`
- `artifacts/yi_r3/summary.csv`
- `artifacts/yi_r3/summary_no_elapsed.csv`
- `artifacts/yi_r3/timing.txt`
- `artifacts/yi_r3/trader_summary.csv`
- `failed-runs.txt`
- `lane.txt`
- `ls-tree.txt`
- `orphan_push.log`
- `orphan_sha.txt`
- `report.md`
- `t-env.txt`
- `t-output-hash.txt`
- `t-per-run.txt`
- `t-ratios.txt`
- `verify-branch-deleted.txt`
