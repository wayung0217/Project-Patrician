# 17-102 Lane TM3 interleaved timing 甲 vs 戊

ASOF_HKT=2026-11-30 20:18:39 Asia/Hong_Kong
Bounds: no product PR / no merge / temp tm-1802 deleted after pack / L-甲 / facts only.
Purpose: same-job interleaved 甲 (all off F1–F6; TF1799=C) ×3 vs 戊 (ALL F1–F6; TF1799=C) ×3 on tip ceb808de; Za_G0_A0 seed1 --days 90; segments 2–27 / 28–90; sails>0 gate on each 戊 round.

## Pins

```
TIP=ceb808dec5312837c941be7b2fcee13bb5554385 tree=26b382fb2c6e052d370e4f9f75a24ce4011d4302
TIP_BRANCH=exp-1802-tf2
WORKFLOW_BRANCH=tm-1802
WORKFLOW_SHA=5793e2f71cfbd17f9a340628e6c463005653d985
AUTHORITATIVE_RUN=46412872543
URL=https://github.com/wayung0217/Project-Patrician/actions/runs/46412872543
SAILS_GATE=PASS OVERALL_VOID=0
CPU=AMD EPYC 7763 64-Core Processor
```

## Timing (same-job interleaved)

See `tm-timing.csv` and `artifacts/m1b-tm-1802-jia-wu/tm-timing-job.csv`.

### Job jia-wu (CPU=AMD EPYC 7763 64-Core Processor)

| label | r1 wall_s | r2 wall_s | r3 wall_s |
|---|---:|---:|---:|
| 甲 (jia) | 128 | 129 | 127 |
| 戊 (wu) | 348 | 349 | 352 |

mean_jia_avg_2_27=0.756410; mean_wu_avg_2_27=2.064103; pct_change_wu_vs_jia_avg_2_27=172.881356
mean_jia_avg_28_90=0.380952; mean_wu_avg_28_90=3.343915; pct_change_wu_vs_jia_avg_28_90=777.777778

NOTE: single job / single CPU — no cross-job compare (B-11).

## Sails gate

See `tm3-sails-gate.txt`. All 戊 rounds PASS (1321×3). OVERALL_VOID=0.

## S9a A 基線

- Lane TM3 L-甲; orphan review/overnight-17-102-TM3
- Product tip ceb808de (exp-1802-tf2)
- Temp: tm-1802 @ 5793e2f (workflow-only)

## S9a B 變更清單

無產品碼 on tm-1802（僅 `.github/workflows/tm-1802.yml`）。

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| 交錯 | 甲×3 vs 戊×3 same job tip ceb808de | tm-timing.csv + artifacts |
| 段 | 2–27 / 28–90 avg + % | tm-timing.csv |
| CPU | 標型號；不同 CPU 不互比 | AMD EPYC 7763 64-Core Processor |
| sails>0 | each 戊 → tm3-sails-gate.txt | PASS |
| 刪分支 | SHA/tree + ls-remote 空 | verify-branch-deleted.txt |

## S9a H 偏離與缺口

- RETRIES=0. Single interleaved job only (brief: same job).
- Probe left unset (timing TF1802 flags only).

## S9a I 失敗執行

none（failed-runs.txt）

## 執行者觀察（標為意見）

意見節不含數字結論。本線僅交付量測檔事實。戊 days 28–90 avg 明顯高於 甲（同 job 同 CPU）。

## Delivered

report.md lane.txt tm-timing.csv tm-method.txt tm3-sails-gate.txt verify-branch-deleted.txt failed-runs.txt orphan_* artifacts/
