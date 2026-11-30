# 17-101 Lane G report-2（貨流；1800d append）

ASOF_HKT=2026-11-30 17:55 Asia/Hong_Kong  
Bounds: measure only／readonly P／no PR／no merge／no sim／facts only.  
Append-only `-2` on same orphan；360d files not rewritten.

## Tip / pin

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=08b3d84941f40208c71a08aedb6e44b1e48dba9d
P_RUN_1800=46378879558
TF_PRIMARY_1800=p-TF-C-d1800-s1
TF_A_1800=缺（P2 未跑 TF-A 1800）
INT_1800=p-INT-d1800-s1（單種子；s2/s3=缺）
SEASONS=0..19
PORTS=16
GOODS=28
G_ORPHAN=review/overnight-17-101-G
G_ORPHAN_SHA=8c38752af8a5cf8f5579ce4b3ba4a6a69289a0d2
```

## Method（-2 差異）

同 `g-method.txt`，例外：
- 運量／缺口主比較＝**TF-C** vs **INT s1**（非 TF-A；非三種子 mean）。
- `tf_a_*`／`int_s2`／`int_s3` 欄＝缺。
- G3 掛單判定用 TF-C `p-trips`（T4 board_band∈{3,4}）。
- 重算：`python3 g-recompute-2.txt`

## Delivered（-2）

| file | note |
|------|------|
| g-goods-2.csv | G1；560 rows（28×20） |
| g-portgood-2.csv | G2；40 rows；delta 用 TF-C−INT |
| g-gap-2.csv | G3；20 rows；tf_c_shortfall + delta_tf_c |
| g-recompute-2.txt report-2.md | |

## G1 摘要（四季→20 季 Σ trader_in；TF-C vs INT s1）

### 四剛需

| good | name | tf_c | int_s1 | tf_c−int |
|------|------|-----:|-------:|---------:|
| GD-001 | 米 | 129883 | 295062 | −165179 |
| GD-002 | 鹽 | 77423 | 248147 | −170724 |
| GD-003 | 木材 | 38384 | 102952 | −64568 |
| GD-014 | 魚乾 | 101233 | 400618 | −299385 |

### 六無消費者（CONS）

| good | name | tf_c | int_s1 | tf_c−int |
|------|------|-----:|-------:|---------:|
| GD-008 | 鐵 | 122213 | 0 | 122213 |
| GD-009 | 硫磺 | 10587 | 0 | 10587 |
| GD-012 | 生絲 | 337 | 0 | 337 |
| GD-017 | 繩索 | 8865 | 0 | 8865 |
| GD-023 | 火藥 | 19421 | 0 | 19421 |
| GD-026 | 武器 | 4957 | 0 | 4957 |

## G2 摘要（TF-C−INT；(port,good) 20 季合計）

少運入 #1：`PT-02,GD-013` 木炭 delta=−71478  
多運入 #1：`PT-06,GD-008` 鐵 delta=+24250  
Full：`g-portgood-2.csv`.

## G3 摘要（shortfall_total 增幅；TF-C−INT）

#1：`PT-12,GD-001` 米 delta=+43458；on_tf_listing=yes  
on_tf_listing：yes×19／no×1（`無船報`）  
class shortfall 欄＝缺。

## Spec gaps（C-05）

- 同 360d：階級 shortfall 缺；p-listings 無 per-(dest,good)。
- 本批另缺：TF-A 1800、INT s2/s3 1800（P2 範圍）。

## B-10 / B-11

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-G/g-recompute-2.txt
```

- GD-001 season0 TF-C Σ trader_in：csv 與 ports sum＝7609。
- g-portgood-2 / g-gap-2 argmin/argmax 自核通過。

## S9a

- Lane G append `-2`；orphan `review/overnight-17-101-G`；無 product PR。

## 執行者觀察（標為意見）

意見：本節不含數字結論。
