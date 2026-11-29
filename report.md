report.md
# 17-97 Lane VER equality + interleaved timing

ASOF_HKT=2026-11-30 04:34:02 Asia/Hong_Kong
Bounds: no product PR / no merge / temp ver-1797-v (+ mainopt helper) deleted after pack / L-甲 / facts only.
Purpose: V1 per-OPT-commit byte equality vs INT; V2 cumulative OPT vs INT d360 + 25a3984 vs 25a3984+OPT; V3 same-job interleaved timing.

## Pins

```
INT=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7 tree=ad2b684e9ab705f19c1670b68259dcfbd1196397
OPT_TIP=61f7cc7b18146515d28823a8bf8841f5a4485120 tree=36ef2e40f45cf555a94276e1e8c8b8e7a738601a
OPT_PR=https://github.com/wayung0217/Project-Patrician/pull/111 (not merged)
MAIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
MAINOPT=7d824c87df2a682231f1f3b8c831e71744598712 (ver-1797-v-mainopt)
WORKFLOW_BRANCH=ver-1797-v
WORKFLOW_SHA=8b904badf56812a167a51f64dfa9fae1655f12f3
AUTHORITATIVE_RUN=46275725506
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46275725506
```

## V1 (per OPT commit vs INT, 90d seed1)

See `v-bytes.txt`. RESULT=ALL_OPT_COMMITS_IDENTICAL_TO_INT for O1/O2/O3/O6/tip vs INT on COMPARE_FILES (summary sans elapsed_ms + season_ports/cells + trader_summary + obs_ext).

## V2

See `v-v2.txt`.
- A INT vs OPT tip d360 seeds 1–3: ALL_IDENTICAL
- B 25a3984 vs 25a3984+OPT d90 seed1: ALL_IDENTICAL

## V3 (same-job interleaved)

See `v-timing.csv`. CPU=AMD EPYC 9V45 96-Core Processor (same job).

| label | r1 wall_s | r2 wall_s | r3 wall_s |
|---|---:|---:|---:|
| int | 544 | 542 | 561 |
| opt | 514 | 522 | 536 |

mean_int_avg_2_27=8.423077; mean_opt_avg_2_27=8.102564; pct_change_opt_vs_int_avg_2_27=-3.805175
mean_int_avg_28_90=4.513228; mean_opt_avg_28_90=4.264550; pct_change_opt_vs_int_avg_28_90=-5.509965

## S9a A 基線

- Lane VER L-甲; orphan review/overnight-17-97-VER
- Product: INT / OPT tip / MAIN / MAINOPT as above
- Temp: ver-1797-v @ 8b904ba (workflow-only); ver-1797-v-mainopt @ 7d824c8

## S9a B 變更清單

無產品碼 on ver-1797-v（僅 workflow）。mainopt = 25a3984 + OPT O1/O2/O3/O6/tests port（O1 衝突：只加 _eval_*，不加 INT-only _gap_*）。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| V1 | 逐 OPT commit vs INT 90d s1 sha256（去 elapsed_ms） | v-bytes.txt ALL_IDENTICAL |
| V2 | OPT/INT d360 s123；25a3984 vs +OPT 90d | v-v2.txt ALL_IDENTICAL |
| V3 | 同機交錯；2–27 / 28–90 avg + % | v-timing.csv |

## S9a H 偏離與缺口

無失敗。RETRIES=0。不同 job CPU 不同；不跨 CPU 比（B-11）；V3 同 job。

## S9a I 失敗執行

none（failed-runs.txt）

## 執行者觀察（標為意見）

意見節不含數字結論。本線僅交付量測檔與位元組比對事實。

## Delivered

report.md lane.txt v-bytes.txt v-v2.txt v-timing.csv v-method.txt failed-runs.txt orphan_* verify-branch-deleted.txt artifacts/
