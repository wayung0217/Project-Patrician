report-2.md
# 17-101 Lane S report（-2 / 1800d）

ASOF_HKT=2026-11-30 17:55 Asia/Hong_Kong  
Bounds: measure only／readonly P／no PR／no merge／no sim／facts only.  
Append-only to `overnight-17-101-S` / orphan `review/overnight-17-101-S`. 360d files not rewritten.

## Tip / pin

```
P_ORPHAN=review/overnight-17-101-P
P_ORPHAN_SHA=08b3d84941f40208c71a08aedb6e44b1e48dba9d
P_RUN_1800=46378879558
TF=p-TF-C-d1800-s1
INT=p-INT-d1800-s1
TF_A=缺（P 1800 批無 TF-A job）
INT_S2_S3=缺（P 1800 批僅種子 1）
SEASONS=0..19
PORTS=16
CLASSES=poor,citizen,rich
UNIVERSE=960
```

## Method delta vs 360d

- Primary delta = **TF-C sat − INT-s1 sat**（單種子；int_mean=min=max=s1；s2/s3＝缺；tf_a／delta_tf_a＝缺）。
- Ranking unit unchanged: (season, port, class); top 10 most negative.
- G3-2：`overnight-17-101-G` 尚無 `-2` → `g3_same_port=缺`。另列 `gap20_self_same_port`＝由同批 P `p-arrivals` 以 G3 同口徑自算的 (port,good) 四季…二十年合計 shortfall_total 增幅前 20（**非** G orphan 產物）。
- 其餘見 `s-method.txt`；本批詳見 `s-method-2.txt`。

## Delivered (-2)

| file | note |
|------|------|
| s-sat-2.csv | S1 top10＋S4；g3=缺；gap20_self 自算 |
| s-pf-2.csv | S2；spec_id FRM-SYS07-05…10 |
| s-pop-2.csv | S3 class_up/down＝缺 |
| report-2.md s-method-2.txt s-recompute-2.py | |

## pf1–pf6 IDs（同 360d）

U-02；FRM-SYS07-05…10（見 360d `report.md` 原文表）。

## S1 摘要（TF-C − INT-s1；降幅前 10）

| rank | season | port | class | tf_c | int_s1 | delta |
|-----:|-------:|------|-------|------:|-------:|------:|
| 1 | 9 | PT-12 | poor | 90 | 970 | −880 |
| 2 | 9 | PT-12 | citizen | 90 | 887 | −797 |
| 3 | 12 | PT-12 | poor | 180 | 950 | −770 |
| 4 | 11 | PT-01 | poor | 70 | 826 | −756 |
| 5 | 13 | PT-12 | poor | 180 | 930 | −750 |
| 6 | 14 | PT-12 | poor | 220 | 940 | −720 |
| 7 | 15 | PT-12 | poor | 250 | 960 | −710 |
| 8 | 8 | PT-12 | poor | 300 | 960 | −660 |
| 9 | 10 | PT-12 | poor | 310 | 970 | −660 |
| 10 | 19 | PT-12 | poor | 317 | 964 | −647 |

## S2

同十組 pf1–pf6 變化：`s-pf-2.csv`（Δ = TF-C − INT-s1）。

## S3

class_up＝缺；class_down＝缺（兩 job 皆「缺」）。

## S4

shortfall class-split＝缺。G3-2＝缺。  
本季 top5 shortfall 增幅貨見 `s-sat-2.csv`；`gap20_self` #1＝PT-12 GD-001（自算，非 G orphan）。

## Spec gaps（C-05；只列）

- TF-A／INT 多種子 absent in P 1800 batch
- class_up/down counters absent
- class-split shortfall absent
- G3-2 not yet in overnight-17-101-G

## B-10 重算

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-S/s-recompute-2.py
```

## B-11 自核

- Universe 960；#1 delta＝−880＝90−970（PT-12 poor s9）。
- 重跑 `s-recompute-2.py` 後三 CSV sha256 不變。

## S9a

- Append `-2` on orphan `review/overnight-17-101-S`；無 product PR。

## 執行者觀察（標為意見）

意見：本節不含數字結論；G3-2 缺已標明。
