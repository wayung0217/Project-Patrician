report.md
# 17-99 Lane TM same-job interleaved timing

ASOF_HKT=2026-11-30 13:18:50 Asia/Hong_Kong
Bounds: no product PR / no merge / temp tm-1799 deleted after pack / L-甲 / facts only.
Purpose: same-job interleaved int-1797 (M1B_TF_1799 unset) vs exp-1799-tf arm C ×3 and arm A ×3; Za_G0_A0 seed1 --days 90; segments 2–27 / 28–90.

## Pins

```
INT=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7 tree=ad2b684e9ab705f19c1670b68259dcfbd1196397
TF_ARM_C_JOB=6be4d6dd3ba133c75adae9c8d545591028f4209f tree=be261eca63b92b3dad0b1f1cffdaa58c3fe927e0
TF_ARM_A_JOB=a51fcf38c9decedb804e913665c744eeb5ee8be4 tree=a53d3958022998d1133d184b0b116ed5c7a80bf4
WORKFLOW_BRANCH=tm-1799
WORKFLOW_SHA=04877bbb01e370f3f6ddc0d059e8d341fd31eefa
AUTHORITATIVE_RUN=46349051399
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46349051399
TF_C6_GATE=46347433622 PASS
```

## Timing (same-job interleaved)

See `tm-timing.csv` and per-job `artifacts/m1b-tm-1799-arm-*/tm-timing-job.csv`.

### Job arm-c (CPU=AMD EPYC 7763 64-Core Processor)

| label | r1 wall_s | r2 wall_s | r3 wall_s |
|---|---:|---:|---:|
| int | 874 | 872 | 869 |
| tf (C) | 137 | 137 | 138 |

mean_int_avg_2_27=13.333333; mean_tf_avg_2_27=0.705128; pct_change_tf_vs_int_avg_2_27=-94.711538
mean_int_avg_28_90=7.015873; mean_tf_avg_28_90=0.746032; pct_change_tf_vs_int_avg_28_90=-89.366516

### Job arm-a (CPU=AMD EPYC 9V74 80-Core Processor)

| label | r1 wall_s | r2 wall_s | r3 wall_s |
|---|---:|---:|---:|
| int | 620 | 621 | 620 |
| tf (A) | 102 | 100 | 101 |

mean_int_avg_2_27=9.384615; mean_tf_avg_2_27=0.500000; pct_change_tf_vs_int_avg_2_27=-94.672131
mean_int_avg_28_90=4.978836; mean_tf_avg_28_90=0.513228; pct_change_tf_vs_int_avg_28_90=-89.691817

NOTE: arm-c and arm-a are different jobs / different CPU models — do not cross-compare (B-11).

## S9a A 基線

- Lane TM L-甲; orphan review/overnight-17-99-TM
- Product: INT as above; TF tips as above (arm-a tip = arm-c tip + workflow-only tf-1799.yml)
- Temp: tm-1799 @ 04877bb (workflow-only)

## S9a B 變更清單

無產品碼 on tm-1799（僅 `.github/workflows/tm-1799.yml`）。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| 交錯 | INT(off)×3 vs TF arm C×3 same job; same for arm A | tm-timing.csv + artifacts |
| 段 | 2–27 / 28–90 avg + % | tm-timing.csv |
| CPU | 標型號；不同 CPU 不互比 | arm-c=7763; arm-a=9V74 |
| 刪分支 | SHA/tree + ls-remote 空 | verify-branch-deleted.txt |

## S9a H 偏離與缺口

- Arm-c job fetched TF=6be4d6d; arm-a job fetched TF=a51fcf3 (Tier-1 workflow push mid-pack). Diff = `.github/workflows/tf-1799.yml` only; sim/autoload product identical. RETRIES=0.
- Two matrix jobs landed on different CPU models; within-job INT vs TF only.

## S9a I 失敗執行

none（failed-runs.txt）

## 執行者觀察（標為意見）

意見節不含數字結論。本線僅交付量測檔事實。

## Delivered

report.md lane.txt tm-timing.csv tm-method.txt verify-branch-deleted.txt failed-runs.txt orphan_* artifacts/
