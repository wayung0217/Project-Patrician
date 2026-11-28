report.md
# 17-93 Lane C CALLCOUNT-PROBE report

ASOF_HKT=2026-11-28 23:15:57 Asia/Hong_Kong  
Bounds: no merge / no PR / no force-push / facts only (B-10). Trial; S9h full-read materials.  
Product pin tip `25a398492fa568a223fb4802adbb4f15bc40bcbb`. Probe branch `count-1793-c` (delete after pack).

## Delivered

- `report.md` — this file
- `lane.txt`
- `c-probe-diff.txt` — full probe diff
- `c-counts.txt` — (a)(b)(c) totals × 4 jobs + 17-87 P juxtaposition
- `c-perday-tip_env1.txt` / `c-perday-tip_noenv.txt` / `c-perday-aa098a8_ported.txt` / `c-perday-dcea87f_ported.txt`
- `c-equal.txt` — ①↔② identity + ①③④ hashes
- `c-ancestors.txt` — merge-base --is-ancestor
- `failed-runs.txt`
- `verify-branch-deleted.txt` (after delete)
- `orphan_sha.txt` / `orphan_push.log` (S9d)
- `artifacts/` — tip_env1 / tip_noenv / aa098a8_ported / dcea87f_ported

## Actions

| what | id | status |
|------|-----|--------|
| M1b-Callcount-1793-C | [46156628640](https://github.com/wayung0217/Project-Patrician/actions/runs/46156628640) | completed success (4/4) |

## Ancestors (C2 first report)

```
git merge-base --is-ancestor aa098a8425a4c9d3e10a860a77a40c3f9b3878a6 25a398492fa568a223fb4802adbb4f15bc40bcbb → exit 0
git merge-base --is-ancestor dcea87f338f3bea4b49197ce3cbb1c407a28a250 25a398492fa568a223fb4802adbb4f15bc40bcbb → exit 0
git merge-base --is-ancestor aa098a8 origin/main → exit 0
git merge-base --is-ancestor dcea87f origin/main → exit 0
```

Raw: `c-ancestors.txt` / each job `artifacts/*/ancestors.txt`.

## Probe branch

- Created `count-1793-c` from `25a398492fa568a223fb4802adbb4f15bc40bcbb`
- SHA Actions `e25264093bd35e264c803b919400a680103f8eec`
- Tree `0f3a6e826e228274461bd74e905fe7bde23101c8`
- Workflow `.github/workflows/count-1793-c.yml` (paths filter; matrix 4)
- Env gate `M1B_CALLCOUNT=1` (仿 M1B_DIAG_INFO); unset on tip_noenv
- No PR opened
- Delete after orphan push (authorized B-9)

## CPU (B-11; do not cross-compare timings)

| job | product | callcount | cpu_model | duration_s |
|-----|---------|-----------|-----------|------------|
| tip_env1 | 25a3984 | 1 | AMD EPYC 9V74 80-Core Processor | 218 |
| tip_noenv | 25a3984 | unset | AMD EPYC 9V45 96-Core Processor | 197 |
| aa098a8_ported | aa098a8 | 1 | AMD EPYC 7763 64-Core Processor | 391 |
| dcea87f_ported | dcea87f | 1 | AMD EPYC 9V74 80-Core Processor | 1077 |

## C3 equality

① tip_env1 vs ② tip_noenv: summary (elapsed_ms removed) / season_ports / season_cells / trader_summary / obs_ext — all `byte_identical=True`.

①③④ stripped summary + season_ports/cells/trader_summary/obs_ext — all identical across tip_env1 / aa098a8_ported / dcea87f_ported (see `c-equal.txt`).

## C4 counts (a)(b)(c) — facts only

```
(a)(b)(c) totals =====
job	afford_total	s0_stock0
eq_stock	r0_stock_ge1	rest	fast_path	search_path	search_quotes	mid_price	quote
tip_env1	69748	0	46046	212	23490	46046	23702	412514	87216	497654
tip_noenv	(probe inactive)
aa098a8_ported	69748	0	46046	212	23490	0	69748	1040055	676111	1055447
dcea87f_ported	1069350	0	705180	3270	360900	0	1069350	15944205	676111	15959597
```

17-87 P reference (dcea87f `--days60`, probe口径与提交不同，仅供参考，不相除):

```
max_affordable_qty total=1069350; s0=0; all_s=705180; cant1=3270; search=360900; mid_price=676111
```

dcea87f_ported this pack: afford_total=1069350; s0_stock0=0; eq_stock=705180; r0_stock_ge1=3270; rest=360900; mid_price=676111; fast_path=0; search_path=1069350.

Per-day CSV days 1–60: `c-perday-*.txt` / `artifacts/*/probe/callcount_perday.csv`.

## C5 probe SHA + full diff

- Probe SHA: `e25264093bd35e264c803b919400a680103f8eec`
- Full diff: `c-probe-diff.txt` (3903 lines; `git diff 25a3984..e252640`)

## S9a (trial; facts)

### A 基線

```
BRANCH=count-1793-c (temp)
HEAD_SHA=e25264093bd35e264c803b919400a680103f8eec
BASE_SHA=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_TREE_TIP=adc21ebce033a02bd00f5225dca1d5a717fe0dc9
AI_README.csv_sha256=416b5779803bc16d2923e62f65bc54513fd26e34cfd39b33a3adb681c8e97d06
docs/spec_latest_mentioned=v6.99.293 (from AI_README changelog text; B9 cell not separately resolved in this checkout)
MAIN_BASELINE_TESTS=not run this lane (trial probe; GHA sim only)
```

### B 變更清單

`git diff --stat 25a3984..e252640`:

```
.github/workflows/count-1793-c.yml             |  244 +
autoload/cash_ledger.gd                        |   31 +
autoload/market_pricer.gd                      |    6 +
sim/callcount_ports/*                          | (ported copies + README)
sim/m1b_callcount.gd                           |  250 +
sim/m1b_callcount.gd.uid                       |    1 +
sim/sim_engine.gd                              |   11 +
```

產品碼：`autoload/cash_ledger.gd`, `autoload/market_pricer.gd`, `sim/sim_engine.gd`, `sim/m1b_callcount.gd` (+uid), `sim/callcount_ports/*`.  
測試與 fixture：無.  
2.1 以外：`.github/workflows/count-1793-c.yml`.

### C 規格對照

Trial probe; no FRM/ERR/TST implementation claim. Counters observe existing FRM-SYS05-09 / FRM-SYS04-03/04 paths only.

### D 介面清單

- New `class_name M1bCallcount` static API (`begin_from_env`, `is_active`, `note_afford`, `note_mid_price`, `note_quote`, `close_day`, `finish`) — 未經裁決；env-gated trial only.
- No Autoload / `project.godot` / signal changes.
- No public CashLedger / MarketPricer signature changes.

### E 自查掃描（probe delta only）

Commands on range `25a3984..e252640` product `.gd` (excluding ports copies of full files):

(1) non-0/1 literals in new probe logic: day bounds `60` appear in `m1b_callcount.gd` CSV filter `d <= 60` — probe-only constant matching `--days 60` brief; not product gameplay.
(2) cross-module `_` private access: none added.
(3) `int(`/`round(`/`roundi(`: existing MarketPricer unchanged aside from note_* lines; probe uses `int(row[...])` for CSV write only.
(4) await/call_deferred/Timer/randi/randf: none in probe. `Time.` / `OS.get_environment` / `OS.get_ticks` not used in counter path; `OS.get_environment` for gate only.
(5) Dictionary traverse in probe: `_day_rows` Array append only; no Dictionary key iteration for gameplay.
(6) FRM/ERR/PRM comment coverage: existing comments retained; probe comments cite 17-93 C.

### F 測試

新增／刪除／改內容：無. CI = sim workflow only (not GUT). Run `46156628640` success @ `e252640`.

### G 排程與信號

`sim_engine.gd`: `begin_from_env` after diag_z; `close_day(0)` after boot; `close_day(Clock.day)` after day writes; `finish` on all exits. No SimLoop step order change. No new signals.

### H 偏離與缺口

- Workflow matrix uses `callcount: "0"` for tip_noenv then **unsets** `M1B_CALLCOUNT` in the run step (env not set), matching brief「探針碼但不設 env」.
- pre106 port: same cash_ledger blob for aa098a8 and dcea87f (diff empty on that file); fast_path counter always 0 on those jobs.
- Classification uses GoodsLedger stock already read on the normal path; on early `bal<=0` / missing provider, probe may call `_callcount_stock` (GoodsLedger only — not quote/mid_price).
- `sim_engine.gd` hooks included (仿 M1B_DIAG_INFO); brief listed cash_ledger / market_pricer / sim probe + workflow.

### I 格式

逐點附證據；不解讀、不建議、不排優先序. No merge.

## Failed runs

None (`failed-runs.txt`).

## Orphan (S9d)

- branch: `review/overnight-17-93-C`
- branch: `review/overnight-17-93-C`
- full SHA: `07ad6c704d9275a7b367bcee7416819c122d8842`
- `orphan_sha.txt` / `orphan_push.log` / `ls-tree.txt`


## B-7 FILES_TOTAL

```
artifacts/_scenarios/Za_G0_A0_d60_s1.json
artifacts/aa098a8_ported/ancestors.txt
artifacts/aa098a8_ported/callcount_env.txt
artifacts/aa098a8_ported/callcount_lines.txt
artifacts/aa098a8_ported/callcount_matrix.txt
artifacts/aa098a8_ported/combos.csv
artifacts/aa098a8_ported/job_id.txt
artifacts/aa098a8_ported/obs_ext.csv
artifacts/aa098a8_ported/port_kind.txt
artifacts/aa098a8_ported/probe/callcount_job.txt
artifacts/aa098a8_ported/probe/callcount_perday.csv
artifacts/aa098a8_ported/product_base_sha.txt
artifacts/aa098a8_ported/product_tree_sha.txt
artifacts/aa098a8_ported/progress_snip.log
artifacts/aa098a8_ported/progress_timed.txt
artifacts/aa098a8_ported/runner_specs.txt
artifacts/aa098a8_ported/scenario.json
artifacts/aa098a8_ported/season_cells.csv
artifacts/aa098a8_ported/season_ports.csv
artifacts/aa098a8_ported/sim_runner.log
artifacts/aa098a8_ported/summary.csv
artifacts/aa098a8_ported/timing.txt
artifacts/aa098a8_ported/trader_summary.csv
artifacts/dcea87f_ported/ancestors.txt
artifacts/dcea87f_ported/callcount_env.txt
artifacts/dcea87f_ported/callcount_lines.txt
artifacts/dcea87f_ported/callcount_matrix.txt
artifacts/dcea87f_ported/combos.csv
artifacts/dcea87f_ported/job_id.txt
artifacts/dcea87f_ported/obs_ext.csv
artifacts/dcea87f_ported/port_kind.txt
artifacts/dcea87f_ported/probe/callcount_job.txt
artifacts/dcea87f_ported/probe/callcount_perday.csv
artifacts/dcea87f_ported/product_base_sha.txt
artifacts/dcea87f_ported/product_tree_sha.txt
artifacts/dcea87f_ported/progress_snip.log
artifacts/dcea87f_ported/progress_timed.txt
artifacts/dcea87f_ported/runner_specs.txt
artifacts/dcea87f_ported/scenario.json
artifacts/dcea87f_ported/season_cells.csv
artifacts/dcea87f_ported/season_ports.csv
artifacts/dcea87f_ported/sim_runner.log
artifacts/dcea87f_ported/summary.csv
artifacts/dcea87f_ported/timing.txt
artifacts/dcea87f_ported/trader_summary.csv
artifacts/tip_env1/ancestors.txt
artifacts/tip_env1/callcount_env.txt
artifacts/tip_env1/callcount_lines.txt
artifacts/tip_env1/callcount_matrix.txt
artifacts/tip_env1/combos.csv
artifacts/tip_env1/job_id.txt
artifacts/tip_env1/obs_ext.csv
artifacts/tip_env1/port_kind.txt
artifacts/tip_env1/probe/callcount_job.txt
artifacts/tip_env1/probe/callcount_perday.csv
artifacts/tip_env1/product_base_sha.txt
artifacts/tip_env1/product_tree_sha.txt
artifacts/tip_env1/progress_snip.log
artifacts/tip_env1/progress_timed.txt
artifacts/tip_env1/runner_specs.txt
artifacts/tip_env1/scenario.json
artifacts/tip_env1/season_cells.csv
artifacts/tip_env1/season_ports.csv
artifacts/tip_env1/sim_runner.log
artifacts/tip_env1/summary.csv
artifacts/tip_env1/timing.txt
artifacts/tip_env1/trader_summary.csv
artifacts/tip_noenv/ancestors.txt
artifacts/tip_noenv/callcount_env.txt
artifacts/tip_noenv/callcount_lines.txt
artifacts/tip_noenv/callcount_matrix.txt
artifacts/tip_noenv/combos.csv
artifacts/tip_noenv/job_id.txt
artifacts/tip_noenv/obs_ext.csv
artifacts/tip_noenv/port_kind.txt
artifacts/tip_noenv/product_base_sha.txt
artifacts/tip_noenv/product_tree_sha.txt
artifacts/tip_noenv/progress_snip.log
artifacts/tip_noenv/progress_timed.txt
artifacts/tip_noenv/runner_specs.txt
artifacts/tip_noenv/scenario.json
artifacts/tip_noenv/season_cells.csv
artifacts/tip_noenv/season_ports.csv
artifacts/tip_noenv/sim_runner.log
artifacts/tip_noenv/summary.csv
artifacts/tip_noenv/timing.txt
artifacts/tip_noenv/trader_summary.csv
c-ancestors.txt
c-counts.txt
c-equal.txt
c-perday-aa098a8_ported.txt
c-perday-dcea87f_ported.txt
c-perday-tip_env1.txt
c-perday-tip_noenv.txt
c-probe-diff.txt
failed-runs.txt
lane.txt
ls-tree.txt
orphan_push.log
orphan_sha.txt
report.md
verify-branch-deleted.txt

FILES_TOTAL=102
```

FILES_TOTAL=102
