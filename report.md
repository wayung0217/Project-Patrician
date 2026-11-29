report.md
# 17-95 Lane S SENS-SWEEP report

ASOF_HKT=2026-11-29 Asia/Hong_Kong  
Bounds: no product code change / no merge / no PR / L-甲. Facts only.  
Purpose: single-factor PRM sweep on Za_G0_A0 × --days 360 × seeds 1/2/3 (15 arms × 3 = 45 jobs).

## Tip / product

```
PRODUCT_COMMIT=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_TREE=adc21ebce033a02bd00f5225dca1d5a717fe0dc9
TRADER_REGISTRY_BLOB=bdb1601f212a2f286033596cddc2d0fbd5a1819c
WORKFLOW_BRANCH=sens-1795-s
WORKFLOW_COMMIT=ebf2d7f8bbb916e1982a977ac091d34ff9eeb01e
AUTHORITATIVE_RUN=46222109380
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46222109380
COMMAND=./godot --headless --path . -s res://sim/sim_runner.gd -- --scenario <json> --inline --season-progress --day-progress --days 360 --out-dir <out>
MAX_PARALLEL=6
TIMEOUT_MIN=345
MATRIX_ORDER=B0,F1,F5,F6,F2,F3,F4,F7
```

## S0

- Path: `docs/spec/scenario_M1b_G0.json` via `tools/m1b_prepare_scenario.py --group Za_G0_A0`
- Factor keys/types/baselines: see `s-schema.txt`
- Variants: `sens-1795/*.json` (15) — see `s-variants.txt`
- Local 1d×seed1 smoke: 15/15 ok — see `s-smoke.txt`
- Unregistered PRM labels: none attempted (all keys already in overrides)

## Runs

- 45/45 success. Retries=0. Failed=none. See `s-runs.txt` / `failed-runs.txt`.
- First wave (observed): B0×3 + F1lo×3.

## S3 B0 vs overnight-17-92-P A0_d360

`B0_MATCH_ALL=True` for `trader_summary.csv` + `season_ports.csv` × seeds 1/2/3 (byte-wise sha256). See `s-b0-match.txt`.

## S4 metrics

Per arm×seed: `s-metrics.csv`  
口径: ①`sail_sum`=sum sail_count all seasons; ②sail-weighted avg_daily_margin_li; ③五港 PT-04/05/08/09/11 last-season sat_weighted mean + all-season five sail; ④全图 last-season sat simple/weighted/pop-weighted; ⑤poor/citizen/rich totals last season; ⑥route_count=缺; ⑦frozen_sum_last; cash_p50=缺; ⑧duration_s+cpu.

## S5 vs B0 (3-seed means)

`s-compare.csv`: delta / B0 min-max / outside_b0_range. No significance claims.

sail_sum outside_b0_range arms: F1lo, F1hi, F5hi, F6lo, F6hi, F2lo, F3lo, F3hi, F4lo, F4hi, F7lo, F7hi

## S9a A 基線

- Lane: S SENS-SWEEP（orphan only; no product PR）
- Product: `#106` tip `25a3984` tree `adc21eb`
- Temp branch: `sens-1795-s` @ `ebf2d7f` (workflow + sens-1795/ only)

## S9a B 變更清單

無產品碼變更。臨時檔：`.github/workflows/sens-1795-s.yml` + `sens-1795/*.json`（15）。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| S0 | path/overrides/keys/types; 1d smoke; refuse unregistered | s-schema / s-variants / s-smoke 15/15 |
| S1 | 15 arms × seeds 1/2/3; days 360; 17-93 L flags | run 46222109380 |
| S2 | max-parallel 6; timeout 345; lscpu; order B0,F1,F5,F6,F2,F3,F4,F7 | yes |
| S3 | B0 vs 17-92-P A0_d360 trader_summary+season_ports | B0_MATCH_ALL=True |
| S4–S5 | metrics + vs B0 means/min/max/outside | s-metrics.csv / s-compare.csv |

## S9a D–G

無（不改碼／不改測／無信號變更）。

## S9a H 偏離與缺口

- route_count=缺（無 origin-dest 航線輸出）
- cash_p50=缺（trader_summary 無現金欄）
- CPUs differ across jobs; no cross-CPU compare

## S9a I 格式／失敗執行

Authoritative failures: none. Retries: 0.

---

## Orphan (S9d)

- Branch: `review/overnight-17-95-S`
- Full SHA: `e13f38f9c68c4227d2132146bf316b4dfc839f18` (see orphan_sha.txt)
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-95-S
