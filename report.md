report.md
# 17-101 Lane L report（運力與閒置）

ASOF_HKT=2026-11-30 16:23:34 Asia/Hong_Kong
Bounds: measure only / no PR / no merge / no sim / readonly on P 360d products. Facts only.

## Tip / pin

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=417212d9d839bf85eed4263d3fe2b1ceace3e388
P_RUN_360=46373621762
EXP_BRANCH=exp-1801-probe
EXP_HEAD=73e0dd764d0c9a55d977134870d355aa91b2284b
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BATCH=360d (1800d -2 pending)
```

## Method

- Inputs: `overnight-17-101-P/artifacts/<slug>/probe_p/{p-shipdays,p-trips,p-listings}.csv` for slugs TF-A/C s1 + INT s1/s2/s3 ×360d.
- CSV first line = filename (S9d/B-4).
- L1: sum idle_* over p-shipdays; share = cause / Σidle_*. Primary-cause order: P `p-method.txt`. INT wait reasons present as idle_* (here nearly all `其他` per P mapping).
- L2: load_ratio = qty/hold_cap. `lamp_stuck_proxy` (TF only) = trips with qty < hold_cap AND band_after == 1 (band enums: 0 VERY_LOW … 2 EQUILIBRIUM; TF buys via band_limited_qty keep band_after∈{0,1}). Exact Owner criterion also needs qty < market stock → **缺** (`market_qty` not in p-trips). INT lamp-stuck → **缺** (non-TF path).
- L3: per week×port from p-listings: kept_listings, claim_full_skips, visit_list_len. Docked ships on listings.day reconstructed from p-trips timeline (transit = [depart_day, arrive_day); location = last to_port / initial from_port). Ships with zero trips excluded from docked count (counted in ships_no_trip_n). Ratio = kept_listings / docked_ships_on_day (blank if docked=0). 探訪上限觸頂 = Σ idle_探訪上限 (shipdays). INT listings → **缺**.
- L4: trip_days = arrive_day − depart_day; bins in l-load.csv row_kind=trip_days_bin; TF vs INT in summary means.

## B-10 recompute command

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-L/l-recompute.py \
  /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-P
```

## Delivered

| file | note |
|------|------|
| l-idle.csv | L1 cause shares per run |
| l-load.csv | L2 load + lamp proxy; L4 trip_days bins |
| l-supply.csv | L3 week×port ratios + run_agg; INT 缺 |
| l-recompute.py | B-10 |
| report.md lane.txt orphan trio FILES_TOTAL.txt ls-tree.txt | |

## L1 idle cause shares (360d)

| run | idle_tot | sail | dock | top cause | share |
|-----|---------|:----:|:----:|-----------|------:|
| p-TF-A-d360-s1 | 61023 | 4730 | 64030 | 量<1 | 90.406896% |
| p-TF-C-d360-s1 | 59668 | 6069 | 62691 | 量<1 | 82.933901% |
| p-INT-d360-s1 | 40392 | 21704 | 47056 | 其他 | 100.000000% |
| p-INT-d360-s2 | 37771 | 23183 | 45577 | 其他 | 100.000000% |
| p-INT-d360-s3 | 38014 | 23522 | 45238 | 其他 | 100.000000% |

TF-A detail: 量<1=55169 (90.406896%); 无掛單=5525 (9.053963%); 吃水或進港不可=329 (0.539141%).
TF-C detail: 量<1=49485 (82.933901%); 无掛單=9335 (15.644902%); 吃水或進港不可=848 (1.421197%).
INT s1/s2/s3: idle causes available; observed mass in `其他` (s1 share 100.000000%).

## L2 load / lamp proxy

| run | trips | load_mean | load_p50 | full_share% | qty_lt_hold% | lamp_proxy% | lamp_exact |
|-----|------:|----------:|---------:|------------:|-------------:|------------:|------------|
| p-TF-A-d360-s1 | 2991 | 0.66076630 | 0.91600000 | 47.308592 | 52.691408 | 46.807088 | 缺 |
| p-TF-C-d360-s1 | 3001 | 0.69407975 | 1.00000000 | 51.882706 | 48.117294 | 42.019327 | 缺 |
| p-INT-d360-s1 | 6561 | 0.60769903 | 0.60000000 | 44.825484 | 55.174516 | — | 缺 |
| p-INT-d360-s2 | 7701 | 0.55019002 | 0.33333333 | 37.891183 | 62.108817 | — | 缺 |
| p-INT-d360-s3 | 7097 | 0.58057095 | 0.47333333 | 40.453713 | 59.546287 | — | 缺 |

## L3 supply / claim_full / visit cap

| run | listings | claim_full_sum | visit_cap_idle_days | listings_per_docked_mean |
|-----|----------|---------------:|--------------------:|-------------------------:|
| p-TF-A-d360-s1 | ok | 0 | 0 | 0.66945945 |
| p-TF-C-d360-s1 | ok | 0 | 0 | 0.56602302 |
| p-INT-d360-s1 | 缺 | 缺 | 0 | 缺 |
| p-INT-d360-s2 | 缺 | 缺 | 0 | 缺 |
| p-INT-d360-s3 | 缺 | 缺 | 0 | 缺 |

## L4 trip_days (arrive−depart)

| run | mean | p50 | min | max |
|-----|-----:|----:|----:|----:|
| p-TF-A-d360-s1 | 2.56970913 | 2.00000000 | 1 | 16 |
| p-TF-C-d360-s1 | 3.00933022 | 3.00000000 | 1 | 16 |
| p-INT-d360-s1 | 4.26962353 | 2.00000000 | 1 | 17 |
| p-INT-d360-s2 | 3.97117257 | 2.00000000 | 1 | 17 |
| p-INT-d360-s3 | 4.26208257 | 2.00000000 | 1 | 17 |

## Spec gaps (C-05; listed, not filled)

- p-trips 無 market_qty／庫存欄 → L2 exact「qty＝燈號上限且 qty<艙容且 qty<庫存」不可閉合驗證（僅 proxy）。
- p-shipdays 無 port_id → L3 在港閒船依 p-trips 時間線重建；零出航船無法定位。
- INT p-listings 為缺列 → L3 掛單供給／額滿下架對 INT 為缺。

## B-11 self-check

- Re-summed p-shipdays idle columns vs l-idle.csv for all 5 runs: match.
- Re-counted TF-A trips=2991, lamp_proxy=1400 vs l-load summary: match.
- TF-A/C claim_full_skips sum=0 vs l-supply run_agg: match.
- trip_days_mean float printed to 8dp (abs err <1e-8 vs statistics.mean).

## S9a

- Lane L; orphan `review/overnight-17-101-L`; no product PR.
- 360d first; 1800d `-2` complete — see `report-2.md` / `l-*-2.csv`.

## 執行者觀察（標為意見）

意見：本節不含數字結論；L2 exact 燈號卡住因缺庫存欄僅能 proxy。
