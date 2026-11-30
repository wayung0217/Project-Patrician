report.md
# 17-101 Lane P report (360d batch)

ASOF_HKT=2026-11-30 16:05 Asia/Hong_Kong
Bounds: measure only / no merge / no PR / facts only.
Probe branch `exp-1801-probe` from `a9524fa563b2b4fd0de802085d5642fc717d2e38` after proving `fa927106..a9524fa` workflow-only (`.github/workflows/tf-1799-2.yml` only). See `workflow_only_proof.txt`.

## Tip / INT / keep
```
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BRANCH=exp-1801-probe
HEAD=73e0dd764d0c9a55d977134870d355aa91b2284b
KEEP=exp-1799-tf,int-1797,exp-1801-probe
C6_PASS=True
RUN_360=46373621762
```

## P0 gate
Env `M1B_PROBE_1801=1`. Product CSVs vs refs after strip `seed` + `elapsed_ms`. All equal. Details + both sha256: `p-c6.txt`.

## P1 probe
Six CSVs under each job `artifacts/<slug>/probe_p/` and root copies from TF-A s1 (`probe_csv_source.txt`). Field definitions + idle order: `p-method.txt`.
缺: shortfall_poor/citizen/rich; class_up/class_down (see p-gaps / p-method).

## P2 360d Actions
Run [46373621762](https://github.com/wayung0217/Project-Patrician/actions/runs/46373621762) success 5/5. Max-parallel 3.
Jobs: TF A s1 360; TF C s1 360; INT s1/s2/s3 360. See `p-runs.txt`.

## Artifacts
Per-job zips + unpacked dirs under `artifacts/`.

## 1800d
Complete as `-2` files. See `report-2.md` / `p-runs-2.txt` / run 46378879558.

## 執行者觀察（標為意見）
意見：P0 通過後才組 orphan；本節不含數字結論。
