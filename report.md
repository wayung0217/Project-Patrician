# 17-96 Lane DET DETERMINISM report

ASOF_HKT=2026-11-29 Asia/Hong_Kong  
Bounds: measure only / no tune / no PR / L-甲. Facts only (B-10). Do not touch 17-94/17-95.  
Purpose: Za_G0_A0 seed1 determinism across a1/b1/b2/b3 vs 17-92-P A0_d360_s1. Product pin `25a3984`.

## Tip / product

```
PRODUCT_COMMIT=25a398492fa568a223fb4802adbb4f15bc40bcbb
PRODUCT_TREE=adc21ebce033a02bd00f5225dca1d5a717fe0dc9
TRADER_REGISTRY_BLOB=bdb1601f212a2f286033596cddc2d0fbd5a1819c
WORKFLOW_BRANCH=det-1796-dt
WORKFLOW_A_COMMIT=9a53c510bbc695cd5b16d6ca09a921e9b91b92b0
WORKFLOW_B_COMMIT=b80613ce2a949c1089585f762f7e838340e53e7d
RUN_A=46228658933
RUN_B=46229564015
COMMAND=./godot --headless --path . -s res://sim/sim_runner.gd -- --scenario <json> --inline --season-progress --day-progress --days <N> --out-dir <out>
```

## Pin log (list only; not merged)

```
origin_main=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
e3f84aa 20261129 - 09:21 - docs
```

## Runs

| job | days | variant | conclusion | duration_s | CPU |
|---|---:|---|---|---:|---|
| a1 | 360 | same (workflow A) | success | 633 | AMD EPYC 9V45 96-Core Processor |
| b1 | 360 | same (workflow B) | success | 1137 | AMD EPYC 7763 64-Core Processor |
| b2 | 360 | env TZ=Pacific/Auckland LC_ALL=C.UTF-8 cwd=/tmp/det-b2-cwd HOME=/tmp/det-b2-godot-home XDG_DATA_HOME=/tmp/det-b2-xdg | success | 789 | Intel(R) Xeon(R) 6975P-C |
| b3 | 90 | same | success | 277 | AMD EPYC 9V74 80-Core Processor |

Method: push `det-1796-dt-a.yml` first (run A); after A success push `det-1796-dt-b.yml` (run B, max-parallel 2). Retries=0. Failed runs=none.  
★ Do not cross-CPU compare (B-11).

## DET3 strip (documented)

See `det-compare.txt` header. Summary: drop `elapsed_ms`; drop PROGRESS `elapsed=`/`eta=`; strip progress_timed ISO timestamps + START utc/epoch/commit/job/variant; (iv) season_index==0; DAY_PROGRESS day≤90 with `total=NORM`.

## DET3 compares (facts)

| pair | product CSVs after strip | first diff file/line | total diff lines |
|---|---|---|---:|
| (i) a1↔b1 | summary/season_ports/season_cells/trader_summary/obs_ext/combos/progress_snip/day_progress_all identical | progress_timed.txt / 372 (`out/m1b_det/a1` vs `.../b1` path) | 1 |
| (ii) a1↔b2 | same CSVs + progress_snip + day_progress identical | progress_timed.txt / 372 (`.../a1` vs `.../b2` path) | 1 |
| (iii) a1↔17-92-P A0_d360_s1 | summary/season_ports/season_cells/trader_summary/obs_ext/combos identical | progress_snip.log / 1 (`job` vs `Za_G0_A0` label) | 816 (+ day_progress_all.log 缺 in ref) |
| (iv) b3↔a1 season1 + first 90d | season_ports/cells/trader season_index==0 identical; progress_timed DAY_PROGRESS≤90 identical; day_progress_all≤90 identical | none | 0 |

Full lines: `det-compare.txt`, `det-first-diff.txt`. Env paste: `det-env.txt`. Runs: `det-runs.txt`.

## S9a A 基線

- Lane: DET DETERMINISM（orphan only; no product PR）
- Product: `#106` tip `25a3984` tree `adc21eb` trader_registry blob `bdb1601f…`
- Temp branch: `det-1796-dt` (workflow-only A then B)

## S9a B 變更清單

無產品碼／參數變更。僅臨時 workflows `.github/workflows/det-1796-dt-a.yml` then `.github/workflows/det-1796-dt-b.yml` on `det-1796-dt`.

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| Jobs | a1=360; b1=360; b2=360 env; b3=90; Za_G0_A0 seed1; cmd like 17-93 L; lscpu each | 4/4 success |
| Workflows | a then AFTER a done push b; separate runs; paths each; max-parallel 2 | RUN_A then RUN_B |
| DET3 | strip elapsed_ms + timing cols; (i)(ii)(iii)(iv); first diff + totals | det-compare / det-first-diff |
| Deliver | report lane det-runs det-env det-compare det-first-diff artifacts orphan FILES_TOTAL verify-branch-deleted | this pack |
| B-10 | no 17-94/17-95 | not touched |

## S9a D–G

無（不改碼／不改測／無信號變更）。

## S9a H 偏離與缺口

- CPUs differ across jobs; no cross-CPU compare (B-11).
- (i)(ii) sole remaining stripped diff = out-dir job path string in progress_timed footer.
- (iii) progress_snip label format differs vs 17-92-P explore-gap workflow (`job` vs `Za_G0_A0`); product CSVs match after elapsed_ms strip. day_progress_all.log 缺 in 17-92-P ref.
- summary.csv raw sha differs across runs solely by elapsed_ms; stripped identical.

## S9a I 格式／失敗執行

failed-runs=none. retries=0.

## Opinion (unlabeled; not numbered)

—
