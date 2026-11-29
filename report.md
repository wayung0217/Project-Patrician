# 17-96 Lane V VALIDATION-FUZZ report

ASOF_HKT=2026-11-29 Asia/Hong_Kong  
Bounds: measure only / no product code change / no PR / L-甲 / boot only (no Clock tick). Facts only.

## Tip / PIN

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_TREE=adc21ebce033a02bd00f5225dca1d5a717fe0dc9
origin_main=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
log_25a3984..origin_main=
  e3f84aa 20261129 - 09:21 - docs
BRANCH=fuzz-1796-v
WORKFLOW=.github/workflows/fuzz-1796-v.yml
WORKFLOW_HEAD=21a47b2bb03a7d20e90afc3261ba902a439c1c78
RUN=46229638377
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46229638377
MAX_PARALLEL=4
```

## V1 entry (sig + file:line)

See `v-entry.txt`.

| entry | file:line |
|---|---|
| Params.load_and_validate(params_path: String = PARAMS_PATH) -> Array | autoload/params.gd:43 |
| SimScenarioValidator.validate_file(scenario_path, ports_dir="") -> Dictionary | sim/scenario_validator.gd:57 |
| SimScenarioValidator.validate_dict(scenario, ports_dir="") -> Dictionary | sim/scenario_validator.gd:75 |
| SimLoop.boot(params_path=…, … demand_tables_path=…) -> Array | autoload/sim_loop.gd:78 |

Timing 20 mutants (Actions): mean_ms=912.9; est full @p4 = 165.5s < 5h → **cut=full** (M1–M5 kept).

## V3 matrix

| surface | keys/source | mutants ran |
|---|---|---:|
| params.json keys | 26 keys on merged Za baseline | 117 |
| Za_G0_A0 overrides | 104 override keys | 382 |
| scenario_*.json top-level keys | 8 files | 196 |
| dual-bad C-06 | 30 pairs | 30 |
| **planned ran** | | **725** |
| N/A (缺 min/max/int) | | 330 |
| cut unrun | | 0 |

Full table: `v-matrix.csv`. Method: `v-method.txt`.

## V4 results (facts)

| metric | value |
|---|---:|
| RAN_N | 725 |
| ERRORS_GE1 | 691 |
| ERRORS_0 (silent) | 34 |
| NONZERO_EXIT_N | 0 |
| DUAL_N | 30 |
| DUAL_MULTI_OK (error_count≥2) | 30 |
| DUAL_MULTI_LT2 | 0 |
| WALL_MS mean (Actions) | 791.1 |

Silent list (34): `v-silent.txt` — optional scenario keys deleted (grid/overrides/thresholds/daily_detail_ports) still validate ok; Za M1 delete of `PRM-SYS08-OPENING_STOCK_*` still ok because key remains in formal `params.json`.

Dual-bad: `v-multi.txt` — 30/30 collected ≥2 errors (C-06).

## S9a A 基線

- Lane V VALIDATION-FUZZ; orphan only; no product PR
- PIN `25a3984` tree `adc21ebc`
- Temp branch `fuzz-1796-v` (delete after orphan)

## S9a B 變更清單

僅 `fuzz-1796/` + `.github/workflows/fuzz-1796-v.yml`（用畢刪分支）。無 autoload/core/sim/tools/tests/docs/data 產品編輯。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| V1 | entry list + time 20; >5h→M1+M2 | `v-entry.txt` + timing_decision cut=full |
| V3 | params / Za overrides / other scenario keys; M1–M5 | `v-matrix.csv` |
| V4 | results + 30 dual-bad C-06 | `v-summary.txt` `v-silent.txt` `v-multi.txt` |

## S9a H 偏離與缺口

- 無 cut（est 165s ≪ 5h）
- SILENT_N=34（見 v-silent.txt；facts only，無 fix）
- DUAL 30/30 C06_MULTI_OK
- B-10：未觸碰 17-94/17-95 分支或 review/overnight-17-94-* / 17-95-*
