report-2.md
# 17-101 Lane W report（-2 / 1800d）

ASOF_HKT=2026-11-30 17:53:01 Asia/Hong_Kong
Bounds: measure only / no PR / no merge / no sim / readonly on P 1800d products. Facts only.
Append-only: 360d W files not rewritten.

## Tip / pin

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=08b3d84941f40208c71a08aedb6e44b1e48dba9d
P_RUN_1800=46378879558
EXP_BRANCH=exp-1801-probe
EXP_HEAD=796e043a04a180cde6e5f7c70dbe7aa58b850c0a
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
BATCH=1800d
RUNS=p-TF-C-d1800-s1,p-INT-d1800-s1
ROOT_PROBE_ALIAS=p-TF-C-d1800-s1 (probe_csv_source-2.txt)
```

## Method

Same as `w-method.txt` (+ Batch -2 section). Classification unchanged.
close_li = last p-cash row per account (INT may exit before season 19).
bankrupt_stop_n = last_season < run_max_season ∧ close==0; day=缺.

## B-10 recompute command

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-W/w-recompute.py \
  /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-P \
  /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-W \
  -2
```

## Delivered (-2)

| file | note |
|------|------|
| w-traders-2.csv | W1 per trader × TF-C/INT 1800 |
| w-trips-2.csv | W2/W3 aggregates |
| w-class-2.txt | W1 class counts |
| w-int-2.csv | W4/W5 + frozen/破产 proxy |
| report-2.md | this file |

## W1 class counts (1800d)

| run | traders | 幾乎沒出航 | 毛利為負 | 毛利為正被費用吃掉 | 淨利為正 | 其他 | neg_close |
|-----|--------:|----------:|--------:|-------------------:|--------:|-----:|----------:|
| p-TF-C-d1800-s1 | 48 | 0 | 2 | 40 | 6 | 0 | 40 |
| p-INT-d1800-s1 | 48 | 0 | 0 | 37 | 11 | 0 | 0 |

## W2 trip margin

| run | trips | lose_n | lose_share | mean_margin_li |
|-----|------:|-------:|-----------:|---------------:|
| p-TF-C-d1800-s1 | 10393 | 3001 | 0.28875204 | 179105.75002405 |
| p-INT-d1800-s1 | 38226 | 13795 | 0.36088003 | 20639.47122377 |

TF-C by board_age (numeric ages 1…27; bins 29–56 / >56 empty):

| bin | n | lose_share | mean_margin_li |
|-----|--:|-----------:|---------------:|
| 0-7 | 4627 | 0.20942295 | 231109.02917657 |
| 8-14 | 1736 | 0.19700461 | 209326.16013825 |
| 15-28 | 1051 | 0.24452902 | 103608.85632731 |
| 29-56 | 0 | — | — |
| >56 | 0 | — | — |
| 缺 | 2979 | 0.48103390 | 107358.66398120 |

TF-C by source: T4 n=7414 lose_share=0.21149177 mean=207934.25950904; T5 n=2979 lose_share=0.48103390 mean=107358.66398120.
INT by source: INT_PROFIT n=31610 lose_share=0.34792787 mean=25879.79452705; INT_EXPLORE n=6616 lose_share=0.42276300 mean=-4397.80501814.

## W3 band gap

| run | hit_n | eligible_n | hit/all | hit/eligible |
|-----|------:|-----------:|--------:|-------------:|
| p-TF-C-d1800-s1 | 4241 | 7414 | 0.40806312 | 0.57202590 |
| p-INT-d1800-s1 | 0 | 0 | 0.00000000 | 缺 |

## W4 INT frozen / 破產停擺 proxy

| run | frozen_traders_max | bankrupt_stop_n | bankrupt_stop_last_seasons | bankrupt_stop_day |
|-----|-------------------:|----------------:|----------------------------|-------------------|
| p-TF-C-d1800-s1 | 0 | 0 | (empty) | 缺 |
| p-INT-d1800-s1 | 9 | 22 | 5;7;8;9;10;12;13;14 | 缺 |

INT frozen_by_season peaks at 9 from season 16–19. bankrupt_stop_n=22 accounts with last cash season < 19 and close==0.

## W5 money concentration (last close per account)

| run | sum_close_li | top5_close_sum_li | top5_share |
|-----|-------------:|------------------:|-----------:|
| p-TF-C-d1800-s1 | 864516799 | 1355152295 | 1.56752569 |
| p-INT-d1800-s1 | 98550858 | 41184337 | 0.41789932 |

TF-C top5_share > 1 because denominator includes negative closes (Σpos=1430633224; Σneg=-566116425).

## Spec gaps (C-05; listed, not filled)

- Day-level 破產停擺時刻仍缺；僅 season 級 frozen_traders 與 p-cash 缺席 proxy.
- board_age 仍無 >28 觀測（1800d TF-C max=27）.
- INT board_band/age 全空白 → W3 eligible 缺.

## B-11 self-check

- Re-ran `w-recompute.py … -2`; TF-C trips=10393 lose=3001 hit=4241/7414; neg_close=40; INT bankrupt_stop_n=22 match files.
- 360d outputs (`w-traders.csv` etc.) not overwritten (mtime retained).

## 執行者觀察（標為意見）

意見：本節不含數字結論；-2 僅追加檔名、方法與 360d 同口徑。
