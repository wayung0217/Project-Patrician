# 17-101 Lane TM2 fixed-tip interleaved timing

ASOF_HKT=2026-11-30 16:36:14 Asia/Hong_Kong
Bounds: no product PR / no merge / temp tm-1801 deleted after pack / L-甲 / facts only.
Purpose: same-job interleaved int-1797 (M1B_TF_1799 unset) vs fixed TF tip a9524fa arm C ×3 and arm A ×3; Za_G0_A0 seed1 --days 90; segments 2–27 / 28–90; sails>0 gate; plus TF arm C 360d tf-sc14 decision/wall ratio.

## Pins

```
INT=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7 tree=ad2b684e9ab705f19c1670b68259dcfbd1196397
TF_PIN=a9524fa563b2b4fd0de802085d5642fc717d2e38 tree=186749c2a1be73c596c1271514c4bdef7f1213e6
TF_TIP_NOTE=default a9524fa; fa927106..a9524fa workflow-only; Lane P tip swap not needed
WORKFLOW_BRANCH=tm-1801
WORKFLOW_SHA=dcf63c82354f518fbd8e6a1a26f93cdc896c41f9
AUTHORITATIVE_RUN=46370778111
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46370778111
SAILS_GATE=PASS OVERALL_VOID=0
```

## Timing (same-job interleaved)

See `tm-timing.csv` and per-job `artifacts/m1b-tm-1801-arm-*/tm-timing-job.csv`.

### Job arm-c (CPU=AMD EPYC 9V45 96-Core Processor)

| label | r1 wall_s | r2 wall_s | r3 wall_s |
|---|---:|---:|---:|
| int | 541 | 550 | 526 |
| tf (C) | 63 | 62 | 64 |

mean_int_avg_2_27=8.269231; mean_tf_avg_2_27=0.448718; pct_change_tf_vs_int_avg_2_27=-94.573643
mean_int_avg_28_90=4.433862; mean_tf_avg_28_90=0.227513; pct_change_tf_vs_int_avg_28_90=-94.868735

### Job arm-a (CPU=AMD EPYC 7763 64-Core Processor)

| label | r1 wall_s | r2 wall_s | r3 wall_s |
|---|---:|---:|---:|
| int | 900 | 888 | 879 |
| tf (A) | 116 | 115 | 116 |

mean_int_avg_2_27=13.641026; mean_tf_avg_2_27=0.769231; pct_change_tf_vs_int_avg_2_27=-94.360902
mean_int_avg_28_90=7.142857; mean_tf_avg_28_90=0.380952; pct_change_tf_vs_int_avg_28_90=-94.666667

NOTE: arm-c and arm-a are different jobs / different CPU models — do not cross-compare (B-11).

## Sails gate

See `tm2-sails-gate.txt`. All TF rounds PASS (arm-C 866×3; arm-A 924×3; sc14-360 3023). OVERALL_VOID=0.

## SC14 360d ratio (TF arm C seed1)

See `tm2-sc14-ratio.txt`.
decision_s=92.082451; wall_s=206; decision_wall_ratio=0.447002; CPU=AMD EPYC 7763 64-Core Processor.

## S9a A 基線

- Lane TM2 L-甲; orphan review/overnight-17-101-TM2
- Product: INT as above; TF tip a9524fa fixed (both jobs)
- Temp: tm-1801 @ dcf63c8 (workflow-only)

## S9a B 變更清單

無產品碼 on tm-1801（僅 `.github/workflows/tm-1801.yml`）。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| 交錯 | INT(off)×3 vs TF arm C×3 same job; same for arm A | tm-timing.csv + artifacts |
| 段 | 2–27 / 28–90 avg + % | tm-timing.csv |
| CPU | 標型號；不同 CPU 不互比 | arm-c=9V45; arm-a=7763 |
| sails>0 | each TF → tm2-sails-gate.txt | PASS |
| sc14 360d | decision/wall ratio | tm2-sc14-ratio.txt |
| 刪分支 | SHA/tree + ls-remote 空 | verify-branch-deleted.txt |

## S9a H 偏離與缺口

- Fixed tip a9524fa used for both jobs (no tip drift). RETRIES=0.
- Two interleaved jobs landed on different CPU models; within-job INT vs TF only.
- Lane P had not proven need for fa92710; fa927106..a9524fa is workflow-only so default tip kept.

## S9a I 失敗執行

none（failed-runs.txt）

## 執行者觀察（標為意見）

意見節不含數字結論。本線僅交付量測檔事實。

## Delivered

report.md lane.txt tm-timing.csv tm-method.txt tm2-sails-gate.txt tm2-sc14-ratio.txt verify-branch-deleted.txt failed-runs.txt orphan_* artifacts/
