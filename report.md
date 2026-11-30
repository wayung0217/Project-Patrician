report.md
# 17-101 Lane S report（滿意度／人口；360d）

ASOF_HKT=2026-11-30 16:33 Asia/Hong_Kong  
Bounds: measure only／readonly P／no PR／no merge／no sim／facts only.  
Inputs: `overnight-17-101-P`（orphan sha `417212d9…`）；G3 `overnight-17-101-G/g-gap.csv`.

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
CLASSES=poor,citizen,rich
UNIVERSE=192
```

## Method

見 `s-method.txt`。主比較 TF-A − INT mean；TF-C 並列。單位 (season, port, class)；前 10＝delta 最負。

## Delivered

| file | note |
|------|------|
| s-sat.csv | S1 top10＋S4 shortfall/G3 欄 |
| s-pf.csv | S2 pf1–pf6＋spec_id |
| s-pop.csv | S3 class_up/down＝缺；人口快照 |
| s-method.txt report.md lane.txt s-recompute.py | |
| orphan trio FILES_TOTAL.txt ls-tree.txt | |

## pf1–pf6 規格 ID（03_Systems 原文）

U-02：「PF-1 外部→貧民、PF-2 貧民→市民、PF-3 市民→富人、PF-4 富人→市民、PF-5 市民→貧民、PF-6 貧民→外部；向上難、向下快」

| col | ID | 原文摘要（首句） |
|-----|-----|------------------|
| pf1 | FRM-SYS07-05 | PF-1 移入：…移入者一律成為乞丐（OQ-13k） |
| pf2 | FRM-SYS07-06 | PF-2 貧民 → 市民：streak_up1 ≥ UP1_STREAK_DAYS 且開工中第 2 層工坊 ≥ TIER2_MIN_ACTIVE |
| pf3 | FRM-SYS07-07 | PF-3 市民 → 富人：streak_up2 ≥ UP2_STREAK_DAYS 且（第 3 層工坊或書院＋會館） |
| pf4 | FRM-SYS07-08 | PF-4 富人 → 市民：富人 sat < SAT_DOWN_MAX |
| pf5 | FRM-SYS07-09 | PF-5 市民 → 貧民：市民 sat < SAT_DOWN_MAX |
| pf6 | FRM-SYS07-10 | PF-6 離城（乞丐與在職貧民分開算） |

（四種人口改版後 PF-1 終點為乞丐；U-02 仍寫「外部→貧民」。）

## S1 摘要（TF-A sat − INT mean；降幅前 10）

| rank | season | port | class | tf_a | int_mean | delta |
|-----:|-------:|------|-------|------:|---------:|------:|
| 1 | 3 | PT-01 | poor | 150 | 660 | −510 |
| 2 | 2 | PT-12 | citizen | 326 | 813.3333 | −487.3333 |
| 3 | 2 | PT-01 | citizen | 180 | 656 | −476 |
| 4 | 2 | PT-12 | poor | 480 | 950 | −470 |
| 5 | 3 | PT-01 | citizen | 200 | 639 | −439 |
| 6 | 2 | PT-01 | poor | 196 | 577.3333 | −381.3333 |
| 7 | 1 | PT-12 | citizen | 457 | 836.6667 | −379.6667 |
| 8 | 0 | PT-01 | citizen | 410 | 762.6667 | −352.6667 |
| 9 | 1 | PT-12 | poor | 570 | 917.6667 | −347.6667 |
| 10 | 1 | PT-01 | citizen | 260 | 599 | −339 |

十組皆 PT-01 或 PT-12。TF-C delta 見 `s-sat.csv`。

## S2 摘要（同十組；Δpf = TF-A − INT mean）

| rank | port×season | Δpf1 | Δpf2 | Δpf3 | Δpf4 | Δpf5 | Δpf6 |
|-----:|-------------|-----:|-----:|-----:|-----:|-----:|-----:|
| 1 | PT-01 s3 | −3.6667 | −75 | 0 | 0 | 91 | 0.6667 |
| 2／4 | PT-12 s2 | 0 | −188 | −69 | 60 | 174 | −1 |
| 3／6 | PT-01 s2 | −4 | −25.3333 | 0 | 0 | 118 | 2 |
| 5 | PT-01 s3 | （同 #1） | | | | | |
| 7／9 | PT-12 s1 | 0 | −48 | −62 | 18 | 0 | 1 |
| 8 | PT-01 s0 | 0 | −60 | −16 | 0 | 0 | 0 |
| 10 | PT-01 s1 | −3 | −72.3333 | −10 | 0 | 136 | 0 |

Full per-seed min/max：`s-pf.csv`。

## S3 階級升降

class_up＝缺；class_down＝缺（五 job `p-pop` 皆「缺」；P `p-method`：無專用計數器）。  
人口快照（非升降計數）見 `s-pop.csv`。

## S4 需求缺口貨 × G3

shortfall_poor/citizen/rich＝缺。用 shortfall_total。  
十組所在港僅 PT-01、PT-12；二者皆出現在 G3 前 20：

- PT-12：G3 #1 米、#3 木炭、#7 鹽、#13 陶器、#15 魚乾
- PT-01：G3 #8 魚乾、#9 木炭、#14 鹽、#19 米、#20 陶器

每組本季 top5 shortfall 增幅貨與 in_g3 標記：`s-sat.csv` 欄 `top5_shortfall_goods_delta`／`g3_same_port`。

## Spec gaps（C-05；只列）

- Dedicated class_up/class_down counter absent
- DemandModel class-split shortfall absent

## B-10 重算指令

```
python3 /cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-S/s-recompute.py
```

## B-11 自核

- Universe 192；top1 delta＝−510＝150−660（PT-01 poor s3）。
- 重跑 `s-recompute.py` 後 s-sat／s-pf／s-pop sha256 不變。
- s-pf #1 Δpf5＝91；s-pop #1 class_up/down＝缺。

## S9a

- Lane S；orphan `review/overnight-17-101-S`；無 product PR。
- 360d only；1800d `-2` 待 P 補交後另批。

## 執行者觀察（標為意見）

意見：本節不含數字結論；缺欄與方法已上列。
