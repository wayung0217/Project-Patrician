report.md
# 17-93 Lane L LONG-RUN-2 report

ASOF_HKT=2026-11-29 Asia/Hong_Kong  
Bounds: no product code change / no param change / no PR / L-甲. Facts only (B-10).  
Purpose: Za_G0_A0 × --days 3600 × seeds 1/2/3 on product base 25a3984 (#106).

## Tip / product

```
PRODUCT_COMMIT=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_TREE=adc21ebce033a02bd00f5225dca1d5a717fe0dc9
TRADER_REGISTRY_BLOB=bdb1601f212a2f286033596cddc2d0fbd5a1819c
WORKFLOW_BRANCH=long-1793-l
WORKFLOW_COMMIT=fa90634f70c5da286adf8f5b560ed45a9f63fe52
AUTHORITATIVE_RUN=46156026136
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46156026136
COMMAND=./godot --headless --path . -s res://sim/sim_runner.gd -- --scenario <json> --inline --season-progress --day-progress --days 3600 --out-dir <out>
```

## Runs

| seed | job | conclusion | duration_s | ELAPSED_MS | CPU |
|---:|---|---|---:|---:|---|
| 1 | za-g0-a0-longrun (1) | success | 7520 | 7518253 | AMD EPYC 7763 64-Core Processor |
| 2 | za-g0-a0-longrun (2) | success | 4612 | 4611073 | AMD EPYC 9V45 96-Core Processor |
| 3 | za-g0-a0-longrun (3) | success | 5031 | 5029517 | AMD EPYC 9V74 80-Core Processor |

Method: push `long-1793-l` (paths filter `.github/workflows/long-1793-l.yml`). Retries=0. Failed runs=none.  
★ Do not cross-CPU compare (B-11).

## L3 sizes + sha256 (facts)

### d3600×s1

| file | bytes | sha256 |
|---|---:|---|
| summary.csv | 483 | 6b2a46d0df4e8dc87e7e7f939f312ef9ea9b4282a1238b567949e2f1135d21fd |
| season_ports.csv | 176757 | d35b44bf606fd95275b028082760dd935da45e86e1706556f5770d3724cd4477 |
| season_cells.csv | 875081 | 11fecc60f1e1ef430139f01baad6caedab0ab516a1cfaaaa9eff7ccf02232dd4 |
| trader_summary.csv | 91450 | 02a5e653f8650d73424b30692f45733745289dfeff3676df860a5ed9bb5218c0 |
| obs_ext.csv | 156714 | 2ac2023441ae24c2feb0ac7ccf0616147126e17d3f25e328b47650318972105c |

### d3600×s2

| file | bytes | sha256 |
|---|---:|---|
| summary.csv | 483 | 48226d29b56aaf7782559b2246762c5ced73a2e5d9d958e1922b8c08c3fe6087 |
| season_ports.csv | 176788 | 9bb74d3366a280f90b4e22566d660d96458df8194b58b556a8f6552bb5bc4e97 |
| season_cells.csv | 875941 | 78c8443a6af7d3751cb41f3f6a007b40f362a0074b22ae78466efe8c6b424aba |
| trader_summary.csv | 93631 | db03d14a10ca81c665930aeea2b33b5a98c9acc592ca74ebabf537b440712299 |
| obs_ext.csv | 156720 | d8ae43dd232018b3105f0549b8053c2c1cbddcace5ce4af9404d74280b20fc69 |

### d3600×s3

| file | bytes | sha256 |
|---|---:|---|
| summary.csv | 481 | ff62c9782bc0428e68f61512b067de8fc8d926f02241b50087dc99f77a23ec56 |
| season_ports.csv | 176834 | 7f49b0c277c13028c8a9bb08f575e4a3c49ecc7d6f2db10d5f72b1240d443220 |
| season_cells.csv | 873411 | a386912eafee8be158fb81aeb12d1d27feda0144ddd61d34f72a926e13f21285 |
| trader_summary.csv | 92223 | 896c24065df7fcde3c487ef6ec1d2130a5a4144414951014b932de608a0df21d |
| obs_ext.csv | 156709 | c2c51085cd03458e0563e3877f3a6d8b10bd7f851ebe65040255851e23b99e8a |

## MET-01..06 (final summary.csv only; raw)

| seed | MET-01 | MET-02 | MET-03 | MET-04 | MET-05a | MET-05b | MET-06 | ELAPSED_MS |
|---:|---|---:|---:|---:|---:|---|---:|---:|
| 1 | 0.05948653725736 | 15 | 0 | 202 | 0 | 6.62841302773958 | 0 | 7518253 |
| 2 | 0.06195965417867 | 15 | 0 | 263 | 0 | 11.748820749545 | 0 | 4611073 |
| 3 | 0.05901495713123 | 15 | 0 | 291 | 0 | 8.25774523537735 | 0 | 5029517 |

See `l-met.txt`. Per-90-day stamp averages: `l-timing.txt`. CPU start/end: `l-env.txt`.

## L4 compare seed1 vs 17-88 L d3600

Prior store present: `/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-88-L/`  
Prior orphan remote present: `review/overnight-17-88-L` @ `a1dc97eb88d173affca836cb4a7f0b7fe98b5d8c`.

| item | prior (#105) | this (#106) | equal |
|---|---|---|---|
| MET-01 | 0.05948653725736 | 0.05948653725736 | yes |
| MET-04 | 202 | 202 | yes |
| season_ports.csv sha256 | d35b44bf… | d35b44bf… | yes |
| season_cells.csv sha256 | 11fecc60… | 11fecc60… | yes |
| trader_summary.csv sha256 | 02a5e653… | 02a5e653… | yes |
| obs_ext.csv sha256 | 2ac20234… | 2ac20234… | yes |
| summary.csv (full) sha256 | 92b716b2… | 6b2a46d0… | no (elapsed_ms differs) |
| summary.csv sans elapsed_ms | c2a374b3… | c2a374b3… | yes |

Full lines: `l-compare-s1.txt`.

## S9a A 基線

- Lane: L LONG-RUN-2（orphan only; no product PR）
- Product: `#106` tip `25a3984` tree `adc21eb` trader_registry blob `bdb1601f…`
- Temp branch: `long-1793-l` @ `fa90634` (workflow-only)

## S9a B 變更清單

無產品碼／參數變更。僅臨時 workflow `.github/workflows/long-1793-l.yml` on `long-1793-l`。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| L1 | long-1793-l @25a3984；matrix 3600×s1/s2/s3；--season-progress + --day-progress；17-88 L 指令；timeout 340；首尾 lscpu | run 46156026136 success 3/3 |
| L2 | 不縮短；失敗最多重跑1次新檔名 | retries=0；failed-runs=none |
| L3 | 原始輸出；>40KB→artifacts/；l-timing／l-met／l-env／failed-runs | store overnight-17-93-L |
| L4 | s1 對照 17-88 L MET-01／MET-04＋可比檔 sha256 | `l-compare-s1.txt` |

## S9a D–G

無（不改碼／不改測／無信號變更）。

## S9a H 偏離與缺口

- CPUs differ across the three jobs; no cross-CPU compare (B-11).
- summary.csv full sha differs from 17-88 L s1 solely by elapsed_ms; sans elapsed_ms equal.

## S9a I 格式／失敗執行

Authoritative failures: none. Retries: 0. See `failed-runs.txt`.

---

## Orphan (S9d)

- Branch: `review/overnight-17-93-L`
- Full SHA: see `orphan_sha.txt`
- Branch tip: see `orphan_push.log` / `git ls-remote`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-93-L

## FILES_TOTAL

```
artifacts/_scenarios/Za_G0_A0_d3600_s1.json
artifacts/_scenarios/Za_G0_A0_d3600_s2.json
artifacts/_scenarios/Za_G0_A0_d3600_s3.json
artifacts/d3600-s1/combos.csv
artifacts/d3600-s1/commit_sha.txt
artifacts/d3600-s1/day_progress_tail.log
artifacts/d3600-s1/lscpu_end.txt
artifacts/d3600-s1/obs_ext.csv
artifacts/d3600-s1/product_base_sha.txt
artifacts/d3600-s1/product_tree_sha.txt
artifacts/d3600-s1/progress_snip.log
artifacts/d3600-s1/progress_timed.txt
artifacts/d3600-s1/runner_specs.txt
artifacts/d3600-s1/scenario.json
artifacts/d3600-s1/season_cells.csv
artifacts/d3600-s1/season_ports.csv
artifacts/d3600-s1/sim_runner.log
artifacts/d3600-s1/summary.csv
artifacts/d3600-s1/timing.txt
artifacts/d3600-s1/trader_registry_blob.txt
artifacts/d3600-s1/trader_summary.csv
artifacts/d3600-s2/combos.csv
artifacts/d3600-s2/commit_sha.txt
artifacts/d3600-s2/day_progress_tail.log
artifacts/d3600-s2/lscpu_end.txt
artifacts/d3600-s2/obs_ext.csv
artifacts/d3600-s2/product_base_sha.txt
artifacts/d3600-s2/product_tree_sha.txt
artifacts/d3600-s2/progress_snip.log
artifacts/d3600-s2/progress_timed.txt
artifacts/d3600-s2/runner_specs.txt
artifacts/d3600-s2/scenario.json
artifacts/d3600-s2/season_cells.csv
artifacts/d3600-s2/season_ports.csv
artifacts/d3600-s2/sim_runner.log
artifacts/d3600-s2/summary.csv
artifacts/d3600-s2/timing.txt
artifacts/d3600-s2/trader_registry_blob.txt
artifacts/d3600-s2/trader_summary.csv
artifacts/d3600-s3/combos.csv
artifacts/d3600-s3/commit_sha.txt
artifacts/d3600-s3/day_progress_tail.log
artifacts/d3600-s3/lscpu_end.txt
artifacts/d3600-s3/obs_ext.csv
artifacts/d3600-s3/product_base_sha.txt
artifacts/d3600-s3/product_tree_sha.txt
artifacts/d3600-s3/progress_snip.log
artifacts/d3600-s3/progress_timed.txt
artifacts/d3600-s3/runner_specs.txt
artifacts/d3600-s3/scenario.json
artifacts/d3600-s3/season_cells.csv
artifacts/d3600-s3/season_ports.csv
artifacts/d3600-s3/sim_runner.log
artifacts/d3600-s3/summary.csv
artifacts/d3600-s3/timing.txt
artifacts/d3600-s3/trader_registry_blob.txt
artifacts/d3600-s3/trader_summary.csv
dispatch-l1.txt
failed-runs.txt
l-compare-s1.txt
l-env.txt
l-met.txt
l-timing.txt
lane.txt
ls-tree.txt
orphan_push.log
orphan_sha.txt
report.md
verify-branch-deleted.txt
FILES_TOTAL=69
```
