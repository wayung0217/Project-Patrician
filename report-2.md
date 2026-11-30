report-2.md
# 17-101 Lane P report (-2 / 1800d)

ASOF_HKT=2026-11-30 17:50 Asia/Hong_Kong
Bounds: measure only / no merge / no PR / facts only.
Append-only to `review/overnight-17-101-P` / store overnight-17-101-P. 360d files not rewritten.

## Tip
```
BRANCH=exp-1801-probe
HEAD=796e043a04a180cde6e5f7c70dbe7aa58b850c0a
RUN_1800=46378879558
C6_PASS=True (360d gate; unchanged)
B2_CUT_1080=no
```

## Jobs
Run [46378879558](https://github.com/wayung0217/Project-Patrician/actions/runs/46378879558) success 2/2.
- TF arm C seed1 1800d — duration_s=659 — cpu AMD EPYC 9V74 80-Core Processor
- INT seed1 1800d — duration_s=5987 — cpu AMD EPYC 9V45 96-Core Processor

Full: `p-runs-2.txt`. Artifacts: `artifacts/p-TF-C-d1800-s1.zip`, `artifacts/p-INT-d1800-s1.zip`.
Root probe CSV aliases: `p-*-2.csv` from TF-C d1800 (`probe_csv_source-2.txt`).

## 執行者觀察（標為意見）
意見：1800 日批未觸發 B-2 縮日；本節不含數字結論。
