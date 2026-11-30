# 17-101 Lane G report（貨流；360d）

ASOF_HKT=2026-11-30 16:30 Asia/Hong_Kong  
Bounds: measure only／readonly P／no PR／no merge／no sim／facts only.  
Inputs: `overnight-17-101-P`（orphan sha `417212d9…`）；CONS six `GD-008/009/012/017/023/026`.

## Tip / pin

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=417212d9d839bf85eed4263d3fe2b1ceace3e388
P_RUN=46373621762
TF_PRIMARY=p-TF-A-d360-s1
TF_SECONDARY=p-TF-C-d360-s1
INT=p-INT-d360-s{1,2,3}
SEASONS=0..3
PORTS=16
GOODS=28
G_ORPHAN=review/overnight-17-101-G
G_ORPHAN_SHA=9cc2626776641ae7a40809eb7afd5cd32b15863b
```

## Method

見 `g-method.txt`。運量＝`p-arrivals.trader_in`；INT＝三種子 mean/min/max；主比較 TF-A。

## Delivered

| file | note |
|------|------|
| g-goods.csv | G1；112 rows（28×4）；tag staple／no_consumer／other |
| g-portgood.csv | G2；40 rows（少運入20＋多運入20） |
| g-gap.csv | G3；20 rows；class shortfall＝缺 |
| g-method.txt report.md lane.txt | |
| orphan trio FILES_TOTAL.txt ls-tree.txt g-recompute.txt | |

## G1 摘要（全季 Σ trader_in；TF-A vs INT mean）

### 四剛需（四季 Σ trader_in）

| good | name | tf_a | tf_c | int_mean | int range | tf_a−int_mean |
|------|------|-----:|-----:|---------:|-----------|--------------:|
| GD-001 | 米 | 31705 | 31902 | 55901.6667 | 49186–63364 | −24196.6667 |
| GD-002 | 鹽 | 19241 | 20316 | 53910.6667 | 50410–56078 | −34669.6667 |
| GD-003 | 木材 | 11129 | 12611 | 23573 | 22148–24484 | −12444 |
| GD-014 | 魚乾 | 24440 | 24639 | 74772.6667 | 71355–80258 | −50332.6667 |

Per-season + INT s1/s2/s3: `g-goods.csv`（tag=staple）.

### 六無消費者（CONS；四季 Σ）

| good | name | tf_a | tf_c | int_mean | int range | tf_a−int_mean |
|------|------|-----:|-----:|---------:|-----------|--------------:|
| GD-008 | 鐵 | 28738 | 47252 | 0 | 0–0 | 28738 |
| GD-009 | 硫磺 | 2539 | 3801 | 0 | 0–0 | 2539 |
| GD-012 | 生絲 | 446 | 337 | 0 | 0–0 | 446 |
| GD-017 | 繩索 | 10469 | 6969 | 0 | 0–0 | 10469 |
| GD-023 | 火藥 | 7080 | 3435 | 0 | 0–0 | 7080 |
| GD-026 | 武器 | 2351 | 1898 | 0 | 0–0 | 2351 |

## G2 摘要（TF-A−INT mean；(port,good) 四季合計）

少運入 #1：`PT-13,GD-018` 清油 delta=−10245.3333  
多運入 #1：`PT-03,GD-004` 磚石 delta=+5317.6667  
Full top 20 each direction: `g-portgood.csv`.

## G3 摘要（shortfall_total 增幅最大 20；(port,good)）

#1：`PT-12,GD-001` 米 delta=+5276；on_tf_listing=yes  
on_tf_listing：yes×17／no×3（皆 `無船報`：PT-04 GD-013；PT-05 GD-014；PT-05 GD-018）  
shortfall_poor/citizen/rich_delta＝缺（P 探針無階級分列）。

## Spec gaps（C-05；只列）

- DemandModel class-split shortfall → g-gap 三階級欄缺
- p-listings 無 per-(dest,good) 掛單列；G3 掛單判定依 p-trips T4 board

## B-10 重算指令

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-G/g-recompute.txt
```

（檔首為註解；本體可 `python3 g-recompute.txt`；或見同目錄已生成之三 CSV。）

## B-11 自核

- GD-001 season0 TF-A Σ trader_in：csv=8120；重算 ports sum=8120。
- g-portgood least/most delta 與全組合 argmin/argmax 一致。
- g-gap #1 delta 與全組合 argmax 一致。

## S9a

- Lane G；orphan `review/overnight-17-101-G`；ORPHAN_SHA=see orphan_sha.txt；無 product PR。
- 360d 本檔；1800d 見 `report-2.md` / `g-*-2.csv`（已 append）。

## 執行者觀察（標為意見）

意見：本節不含數字結論；方法與缺欄已上列。
