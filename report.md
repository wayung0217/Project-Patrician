report.md
# 17-100 Lane CONS report（六種無消費者貨物消費路徑查核）

ASOF_HKT=2026-11-30 11:59:58 Asia/Hong_Kong  
Bounds: readonly／measure only／no code・param・spec・workbook change／no new sim／no PR／L-甲／B-1…B-5. Facts only.  
Goods: GD-008 鐵、GD-009 硫磺、GD-012 生絲、GD-017 繩索、GD-023 火藥、GD-026 武器.

## Tip / pin

```
CLAIMED_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
ACTUAL_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH=yes
INT_COMMIT=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7
ONELINE=ed088d1 Merge commit 'e84ba7c…' into int-1797
ORIGIN_MAIN=211cee0438f1ee45fba4f7d959361a0091489639
ORIGIN_MAIN_ONELINE=211cee0 Merge pull request #109 from wayung0217/ship-mix-1794-m
B9_AT_PIN=v6.99.282
B9_AT_ORIGIN_MAIN=v6.99.350
17_98_MERGE=partial — #107 f951f67 + #109 211cee0 on main; #108/#110 未見於 overnight-17-98-MG/mg-merges.txt（未整包合併；依派工只註 SHA、不重查）
```

## Method

- Spec：int-1797 `docs/spec/*.csv`；`Project Patrician.xlsx`＝CDFV2 Encrypted → 04_Content／04A／04B／03A 原文＝缺，改用匯出鏡像 CSV＋03_Systems 引用。
- Code：`git archive origin/int-1797` 唯讀樹（不改 product）。
- Scenario：`overnight-17-93-L/artifacts/_scenarios/Za_G0_A0_d3600_s1.json`（與 17-96-N Za 同結構）。
- K5：既有 `overnight-17-93-L/artifacts/d3600-s1/season_cells.csv`（review/overnight-17-93-L）；不新跑。

## Delivered

| file | note |
|------|------|
| k1-spec.csv | 42 rows；good_id, 消耗類別, 規格 ID, 原文, 來源 |
| k2-code.csv | 34 rows；狀態四類 |
| k3-scenario.csv | 16 rows；Za_G0_A0 啟用證據 |
| k4-garrison.txt | CB-09 八港＋FRM/PRM＋程式＋Za |
| k5-consumed.csv | 3840 rows（6×16×40）；consumed／excess_consumed |
| lane.txt report.md orphan trio FILES_TOTAL.txt ls-tree.txt | |

## K2 status counts（rows）

| 狀態 | n |
|------|--:|
| 已實作且生效 | 17 |
| 已實作但未接上 | 4 |
| 未實作 | 5 |
| 規格沒寫 | 8 |

（散商 D-110(g) 門檻 6 列計入「已實作且生效」，屬對照非消耗。）

## K5 map totals（d3600-s1；excess 全 0）

| good_id | consumed_sum | ports_nonzero |
|---------|-------------:|---------------|
| GD-008 | 59683 | PT-02 |
| GD-009 | 0 | （無） |
| GD-012 | 10568 | PT-04,PT-05 |
| GD-017 | 0 | （無） |
| GD-023 | 0 | （無） |
| GD-026 | 160 | PT-12 |

## K1–K5 對照摘要（事實）

| good | 規格主消耗口 | 程式 | Za | K5 consumed |
|------|-------------|------|----|-------------|
| GD-008 | 鐵器工坊 100% | BuildingEconomy CONSUME 已接 | PT-02 有 IB-21 開局 | PT-02 only 59683 |
| GD-009 | 火藥工坊 100% | CONSUME 已接 | 產 PT-15／坊 PT-13 | 0 |
| GD-012 | 絲織 40%＋中轉 60% | 工坊已接；TRANSIT 未實作 | PT-04/05 有絲織 | PT-04/05 10568 |
| GD-017 | 造船與維修 100% | ShipRegistry 無取料 | BUILD_MATERIALS 有鍵 | 0 |
| GD-023 | 城防 100% | garrison 已接 | ARMS/POWDER=0.01；CB-09≠PT-13 | 0 |
| GD-026 | 城防 100% | garrison 已接 | PT-12 有產＋CB-09 | PT-12 160 |

weekly_potential_demand：六貨居民 rates=0 且工坊／營房不進 DemandModel → 對散商 D-110(g) 皆 <1。

## S9a（簡化 S9j）

- Lane CONS；orphan `review/overnight-17-100-CONS`；無 product PR。
- Pin int-1797 tree 吻合；origin/main=211cee0（17-98 未整包合併）。

## 執行者觀察（標為意見）

意見：K5 非零消耗僅出現在「產地與下游工坊或營房同港」的格子；規格上的跨港終端（城防八港、造船、中轉）在 Za＋現碼下未形成可被散商看見的 weekly_potential_demand≥1。
