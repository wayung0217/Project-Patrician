report-2.md
# 17-101 Lane L report (-2 / 1800d)

ASOF_HKT=2026-11-30 17:55:00 Asia/Hong_Kong
Bounds: measure only / no PR / no merge / no sim / readonly on P 1800d `-2` products. Facts only.
Append-only to `review/overnight-17-101-L` / store overnight-17-101-L. 360d files not rewritten.

## Tip / pin

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA_2=08b3d84941f40208c71a08aedb6e44b1e48dba9d
P_RUN_1800=46378879558
EXP_BRANCH=exp-1801-probe
EXP_HEAD=796e043a04a180cde6e5f7c70dbe7aa58b850c0a
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BATCH=1800d
JOBS=TF-C-s1-1800; INT-s1-1800
```

## Method

Same as `report.md` (360d). Inputs: `overnight-17-101-P/artifacts/{p-TF-C-d1800-s1,p-INT-d1800-s1}/probe_p/{p-shipdays,p-trips,p-listings}.csv`.
L2 lamp_stuck_exact still **缺** (no market_qty). INT listings still **缺**.

## B-10 recompute command

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-L/l-recompute.py \
  /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-P \
  --batch 1800
```

## Delivered (-2)

| file | note |
|------|------|
| l-idle-2.csv | L1 TF-C + INT s1 ×1800d |
| l-load-2.csv | L2 + L4 |
| l-supply-2.csv | L3; INT 缺 |
| report-2.md | this file |

## L1 idle cause shares (1800d)

| run | idle_tot | sail | dock | top cause | share |
|-----|---------|:----:|:----:|-----------|------:|
| p-TF-C-d1800-s1 | 313736 | 19656 | 324144 | 量<1 | 81.971785% |
| p-INT-d1800-s1 | 141066 | 93032 | 250768 | 其他 | 100.000000% |

TF-C detail: 量<1=257175 (81.971785%); 无掛單=50717 (16.165502%); 吃水或進港不可=5844 (1.862713%).
INT s1: idle causes available; mass in `其他` (100%).

## L2 load / lamp proxy

| run | trips | load_mean | load_p50 | full_share% | qty_lt_hold% | lamp_proxy% | lamp_exact |
|-----|------:|----------:|---------:|------------:|-------------:|------------:|------------|
| p-TF-C-d1800-s1 | 10393 | 0.73779595 | 1.00000000 | 57.480997 | 42.519003 | 38.429712 | 缺 |
| p-INT-d1800-s1 | 38226 | 0.51759068 | 0.33333333 | 33.296709 | 66.703291 | — | 缺 |

## L3 supply / claim_full / visit cap

| run | listings | claim_full_sum | visit_cap_idle_days | listings_per_docked_mean |
|-----|----------|---------------:|--------------------:|-------------------------:|
| p-TF-C-d1800-s1 | ok | 0 | 0 | 0.56758687 |
| p-INT-d1800-s1 | 缺 | 缺 | 0 | 缺 |

## L4 trip_days (arrive−depart)

| run | mean | p50 | min | max |
|-----|-----:|----:|----:|----:|
| p-TF-C-d1800-s1 | 2.89031079 | 2.00000000 | 1 | 17 |
| p-INT-d1800-s1 | 3.42847800 | 2.00000000 | 1 | 17 |

## Spec gaps (C-05; listed, not filled)

Same as 360d report: market_qty absent; shipdays no port_id; INT listings 缺.

## B-11 self-check

- Re-summed TF-C / INT s1 p-shipdays idle vs l-idle-2.csv: match (313736 / 141066).
- TF-C trips=10393, lamp_proxy=3994 vs l-load-2 summary: match.
- TF-C claim_full_skips sum=0 vs l-supply-2 run_agg: match.

## S9a

- Lane L; orphan `review/overnight-17-101-L`; no product PR.
- Append-only `-2`; 360d artifacts unchanged.

## 執行者觀察（標為意見）

意見：本節不含數字結論；方法與 360d 批相同。
