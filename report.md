# 17-96 Lane H TEST-HEALTH report

ASOF_HKT=2026-11-29 15:02:24 Asia/Hong_Kong  
Bounds: measure only; workflow-only branch; no tests/ci.yml edits; no PR; no fixes; facts only (L-甲 / B-10).  
PIN `25a398492fa568a223fb4802adbb4f15bc40bcbb`. origin/main at start `e3f84aa` (1 docs commit ahead — listed only, not merged).

## Tip / SHAs

```
WORKFLOW_BRANCH=tests-1796-h
WORKFLOW_COMMIT=570075cfd28e972c8596fdd1134d839cf6f1319e
WORKFLOW_TREE=f1cb9bcad852c543da90a4b2cf8535dd1f61cca4
DIFF_VS_25a3984=A .github/workflows/tests-1796-h.yml (only)
AUTHORITATIVE_RUN=46228898727
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46228898727
MATRIX_CELLS=53 max-parallel=3 timeout-minutes=345
```

## Method (H2)

1. Branch `tests-1796-h` @ PIN + workflow only; paths filter on `.github/workflows/tests-1796-h.yml`.
2. Single matrix job `h2` max-parallel 3:
   - (a) suite ×3 independent cells: all `tests/unit/test_*.gd` (n=49) via `-gtest` asc_name
   - (b) each unit file solo (49 cells)
   - (c) reverse once: same 49 files via `-gtest` desc_name
3. GUT invoke mirrors ci.yml: `godot --headless -s addons/gut/gut_cmdln.gd -gconfig= -gtest=... -gexit` (Godot 4.7.2-stable). See `h-ci-excerpt.txt`.
4. Cells force exit 0 after capture so artifacts always upload; use CSV `exit_code` / `all_passed` / `failing` for GUT outcome.

## Runs (raw pointers)

See `h-runs.txt`, `h-suite-3x.csv`, `h-standalone.csv`, `h-reverse.csv`, `artifacts/cells/`.

## H2a suite ×3

| rep | exit_code | passing | failing_raw | wall_s | cpu |
|----:|----------:|--------:|------------:|------:|-----|
| 1 | 0 | 614 | -1 | 2298 | AMD EPYC 9V74 80-Core |
| 2 | 0 | 614 | -1 | 2258 | AMD EPYC 9V74 80-Core |
| 3 | 0 | 614 | -1 | 2690 | Intel Xeon Platinum 8370C |

`passing_all_equal=True`. `all_passed=1` each. ★ Do not cross-CPU compare (B-11).

## H2b standalone (49)

- `all_passed_sum=48` / 49
- Fail file: `test_trader_registry_wp36.gd` — exit=1 passing=19 failing=2  
  Tests: `test_EX_17_02_02_depth_sell_brick`, `test_EX_17_02_03_depth_sell_silk`  
  Error fact: `PARAMS_NOT_LOADED` (MarketPricer) — see `artifacts/standalone-trader-registry-fail.txt`
- Wall: min=1 max=769 (`test_sys23_wp26_b.gd`) mean≈43.1s p50=2 p90=4

## H2c reverse

- Supported via `-gtest` desc_name (not GUT native reverse flag).
- exit=1 passing=608 failing=6 script_error=1 wall_s=1671 cpu=AMD EPYC 9V45
- Failed tests (all in `test_market_pricer.gd`):  
  `test_TST_SYS04_02_mid_multiplier_platform`, `test_TST_SYS04_04_split_vs_batch_extra_in_0_1`, `test_TST_SYS04_05_roundtrip_loss`, `test_TST_SYS04_06_min_half_spread_still_loss`, `test_TST_SYS04_07_zero_consumption_floor`, `test_TST_SYS04_10_qty_rejects_no_state_change`
- Same file solo: all_passed=1. Suite×3: all_passed=1.

## H3 deps / H4 stats

- `h-deps.txt`: static extends/preload/load/autoload refs + observed order/isolation facts.
- `h-stats.txt`: aggregate walls / pass counts / CPU histogram.

## Delivered

report.md lane.txt h-ci-excerpt.txt h-runs.txt h-suite-3x.csv h-standalone.csv h-reverse.csv h-deps.txt h-stats.txt artifacts/ failed-runs.txt orphan* verify-branch-deleted FILES_TOTAL ls-tree.txt

## S9a A 基線

- Lane H TEST-HEALTH; orphan `review/overnight-17-96-H`
- Product pin: `25a3984` tree `adc21eb`
- Temp branch `tests-1796-h` @ `570075c` (delete after pack)

## S9a B 變更清單

無產品碼。僅臨時 `.github/workflows/tests-1796-h.yml`。  
`git diff --name-status 25a3984..570075c` → `A .github/workflows/tests-1796-h.yml`

## Opinion (unlabeled; no numbers)

Order and isolation matter for a small set of MarketPricer / trader_registry cases; suite green alone does not prove standalone or reverse green.
