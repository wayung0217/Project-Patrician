report.md
# 17-101 Lane W report（錢包）

ASOF_HKT=2026-11-30 16:26:16 Asia/Hong_Kong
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

- Rules + field defs: `w-method.txt` (classification written before apply).
- Inputs: `overnight-17-101-P/artifacts/<slug>/probe_p/{p-cash,p-trips,p-shipdays}.csv` + `trader_summary.csv` for TF-A/C s1 + INT s1/s2/s3 ×360d.
- CSV first line = filename (S9d/B-4).
- W1 gross = Σ(in_sell−out_buy) cash; fee = Σ(out_wage+out_repair+out_other); class first-match.
- W2 trip_margin = sell_total_li−buy_total_li; board_age bins; source groups.
- W3 hit = board_band∈{3,4} ∧ sell_band≤2 among trips with both bands filled.
- W4 INT same口径 in `w-int.csv`; frozen_traders_max from trader_summary; bankrupt stop clock → 缺.
- W5 top5_share = Σ top-5 final close_li / Σ all final close_li.

## B-10 recompute command

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-W/w-recompute.py \
  /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-P \
  /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-W
```

## Delivered

| file | note |
|------|------|
| w-traders.csv | W1 per trader × 5 runs |
| w-trips.csv | W2/W3 aggregates (run_summary + age bins + source) |
| w-class.txt | W1 class counts |
| w-int.csv | W4/W5 run-level (TF+INT) + frozen/破产欄 |
| w-method.txt w-recompute.py | method + B-10 |
| report.md lane.txt orphan trio FILES_TOTAL.txt ls-tree.txt | |

## W1 class counts (360d)

| run | traders | 幾乎沒出航 | 毛利為負 | 毛利為正被費用吃掉 | 淨利為正 | 其他 | neg_close |
|-----|--------:|----------:|--------:|-------------------:|--------:|-----:|----------:|
| p-TF-A-d360-s1 | 48 | 2 | 1 | 30 | 15 | 0 | 6 |
| p-TF-C-d360-s1 | 48 | 2 | 1 | 29 | 16 | 0 | 14 |
| p-INT-d360-s1 | 48 | 0 | 1 | 35 | 12 | 0 | 0 |
| p-INT-d360-s2 | 48 | 0 | 10 | 34 | 4 | 0 | 0 |
| p-INT-d360-s3 | 48 | 0 | 10 | 34 | 4 | 0 | 0 |

## W2 trip margin

| run | trips | lose_n | lose_share | mean_margin_li |
|-----|------:|-------:|-----------:|---------------:|
| p-TF-A-d360-s1 | 2991 | 861 | 0.28786359 | 110090.81043129 |
| p-TF-C-d360-s1 | 3001 | 905 | 0.30156614 | 112228.12495835 |
| p-INT-d360-s1 | 6561 | 2580 | 0.39323274 | 28650.71086725 |
| p-INT-d360-s2 | 7701 | 2965 | 0.38501493 | 17295.08180756 |
| p-INT-d360-s3 | 7097 | 2670 | 0.37621530 | 22912.01324503 |

TF-A by board_age (numeric ages observed 1…27; bins 29–56 / >56 empty):

| bin | n | lose_share | mean_margin_li |
|-----|--:|-----------:|---------------:|
| 0-7 | 1384 | 0.24638728 | 129231.41040462 |
| 8-14 | 541 | 0.24214418 | 110800.19223660 |
| 15-28 | 249 | 0.24899598 | 85864.72690763 |
| 29-56 | 0 | — | — |
| >56 | 0 | — | — |
| 缺 | 817 | 0.40024480 | 84580.31946144 |

TF-A by source: T4 n=2174 lose_share=0.24563017 mean=119677.77966881; T5 n=817 lose_share=0.40024480 mean=84580.31946144.

## W3 band gap (掛牌 3/4 → 到港 ≤2)

| run | hit_n | eligible_n | hit/all | hit/eligible |
|-----|------:|-----------:|--------:|-------------:|
| p-TF-A-d360-s1 | 1187 | 2174 | 0.39685724 | 0.54599816 |
| p-TF-C-d360-s1 | 1229 | 2084 | 0.40953016 | 0.58973129 |
| p-INT-d360-s1 | 0 | 0 | 0.00000000 | 缺 |
| p-INT-d360-s2 | 0 | 0 | 0.00000000 | 缺 |
| p-INT-d360-s3 | 0 | 0 | 0.00000000 | 缺 |

INT: board_band / board_age blank on all trips (p-method: INT/T5 visit blank) → eligible_n=0.

## W4 INT frozen / 破產停擺

| run | frozen_traders_max | frozen_by_season | bankrupt_stop_n | bankrupt_stop_day |
|-----|-------------------:|------------------|-----------------|-------------------|
| p-INT-d360-s1 | 0 | 0:0;1:0;2:0;3:0 | 缺 | 缺 |
| p-INT-d360-s2 | 0 | 0:0;1:0;2:0;3:0 | 缺 | 缺 |
| p-INT-d360-s3 | 0 | 0:0;1:0;2:0;3:0 | 缺 | 缺 |

TF-A/C frozen_traders_max=0 likewise. Day-level bankruptcy stop clock not in P products.

## W5 money concentration (final close)

| run | sum_close_li | top5_close_sum_li | top5_share |
|-----|-------------:|------------------:|-----------:|
| p-TF-A-d360-s1 | 267768395 | 154902159 | 0.57849306 |
| p-TF-C-d360-s1 | 291541408 | 173283746 | 0.59437096 |
| p-INT-d360-s1 | 125429946 | 30604109 | 0.24399364 |
| p-INT-d360-s2 | 72037368 | 26203623 | 0.36375042 |
| p-INT-d360-s3 | 84330711 | 30655393 | 0.36351399 |

## Spec gaps (C-05; listed, not filled)

- Day-level 破產停擺時刻／人數：P 僅有 trader_summary.frozen_traders（季×港快照）→ bankrupt_stop_* = 缺.
- p-cash season0：48/48 check=0；in_other 多為 4000000（1 戶 3000000）；season1–3 check=1.
- p-shipdays 無 ship_type → 無出航船的 ship_types=缺.
- INT／T5：board_band／board_age 空白 → W3 eligible 與 age 數值分箱對這些趟為缺／空.

## B-11 self-check

- Re-ran `w-recompute.py`; class counts match `w-class.txt`; TF-A trips=2991 lose=861 hit=1187/2174 match `w-trips` run_summary.
- Independent recount TF-A top5_share=0.5784930630069318 vs w-int 0.57849306.
- INT s1–s3 frozen_max=0 vs trader_summary max.

## 執行者觀察（標為意見）

意見：本節不含數字結論；分類規則與重算指令已固定於方法檔與 B-10 指令。
