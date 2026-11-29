report.md
# 17-97 OPT 輸出逐位元組不變的優化

ASOF_HKT=2026-11-29 Asia/Hong_Kong
LANE=OPT L-丙
Branch=`opt-1797-o`
BASE INT=`ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7` tree=`ad2b684e9ab705f19c1670b68259dcfbd1196397`
OPT tip=`61f7cc7b18146515d28823a8bf8841f5a4485120` tree=`36ef2e40f45cf555a94276e1e8c8b8e7a738601a`
PR：見 o-ci.txt（開、不合併；C-15 等 Owner）
Merge：**no**

## S9a A 基線

- Branch: `opt-1797-o`
- Head SHA: `61f7cc7b18146515d28823a8bf8841f5a4485120`
- Tree: `36ef2e40f45cf555a94276e1e8c8b8e7a738601a`
- Base SHA: `ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7`（origin/int-1797；INT tree ad2b684e 與 BASE 相同）
- docs/spec B9（INT 樹上 AI_README 版本列）: **v6.99.293**
- docs/spec tree: `a3e99c74e9173c143771773e087663514ee14b65`
- 本包指定 v6.99.350 在 origin/main docs-only 提交；INT 未併入該 docs 提交。程式碼與 25a3984＋D/M/X 相同。
- BASELINE_COUNT=555；TOTAL_PASSING=639；REMOVED_NAMES=無
- CI run 46275478928：**success**（7 success／3 skipped／0 failed）→ o-ci.txt

## S9a B 變更清單

```
git diff --stat origin/int-1797...HEAD
 autoload/intel_ledger.gd             |  68 +++++++---
 autoload/trader_registry.gd          |  80 +++++++++---
 tests/unit/test_perf_opt_1797.gd     | 240 +++++++++++++++++++++++++++++++++++
 tests/unit/test_perf_opt_1797.gd.uid |   1 +
 4 files changed, 358 insertions(+), 31 deletions(-)
```

- 產品碼：`autoload/trader_registry.gd`（O1、O6）、`autoload/intel_ledger.gd`（O2、O3）
- 測試：`tests/unit/test_perf_opt_1797.gd`（+ `.uid`）
- 2.1 目錄以外：無（tests/ 為測試）
- 全文：o-diff.txt

## S9a C 規格對照

| 項 | 規格／裁決 | 實作 | 測試 |
|----|------------|------|------|
| O1 目的港無關量外提 | FRM-SYS17-02、D-104(c)④、C-08 | market_qty／buy_ok 區域字典；貨港靜態表 daily_step | 缺口：無私有計數；既有 trader＋VER |
| O2 pair 鍵排序 | FRM-SYS15-06、C-08 | `_sorted_board_pair_keys` | WP-40 既有＋新測 repeated equal |
| O3 _ids_ok | FRM-SYS15-06、ERR-SYS15-04、C-07 | 靜態 id Dictionary | test_wp40_frm_sys15_06_17_97_opt_O3_* |
| O3 _actor_present | D-104(c)④ | **不做** | — |
| O4 excl_dests | 發現 | **不改**；o-decisions.txt | — |
| O5 缺料表 | FRM-SYS08-25、C-07 | **不做** | — |
| O6 空艙總量 | D-95(d)、WP-62 | container_used | test_wp62_d95d_17_97_opt_O6_* |
| C-14 | 不新增／不改公開簽名 | 無公開方法／信號 diff | S9a D |

## S9a D 介面清單

- 無新增公開方法
- 無變更公開方法簽名
- 無新增／變更信號
- 無 Autoload／project.godot 變更
- `IntelLedger.board_for` 簽名未改
- `GoodsLedger.container_used` 既有公開查詢，簽名未改
- `DemandModel.weekly_potential_demand` 未改

## S9a E 自查掃描

命令與輸出（origin/int-1797...HEAD）：

E(1) 產品碼新增列非 0／1 數字字面量：無

E(2) 新測試跨模組 _ 成員：無

E(2b) 產品新增列跨模組 _ 存取：無

E(3) int(／round(／roundi(：產品新增 `return int(cache[key])`（與既有 _afford_qty_cached 同型轉換，非字面量）。測試輔助 Params.get_int 若干（fixture 建檔，同 17-88）。

E(4) await、call_deferred、process_priority、Timer、randi、randf、Time.、OS.get_ticks：無

E(5) Dictionary 遍歷：O2 `for k_v in _sorted_pairs` 遍歷**已排序 Array**，非 Dictionary 插入序。`board.keys()` 後 `sort()` 與舊 _visible_samples 相同。O1／O3 快取以 String 鍵 has／取值，不依插入序遍歷。

E(6) 改動處註解 FRM／D／C-08／D-104(c)④／D-95(d)：有（見 o-diff.txt）

## S9a F 測試

新增 3：見 o-tests.txt。刪除 0。改既有 0。REMOVED_NAMES 預期空。TOTAL_PASSING=639；BASELINE_COUNT=555；REMOVED_NAMES=無。見 o-ci.txt。

## S9a G 排程與信號

未改 SimLoop、未改任何 signal emit。IntelLedger.board_updated 未動。

## S9a H 偏離與缺口

- O3 只減少 _ids_ok，不減少 _actor_present（原因見 o-decisions.txt）。
- O5 不做（C-07／D-104(c)④）。
- O1 呼叫次數無公開計數測試。
- golden-30d-compare 對 **main** artifact：INT 已含 D＋M＋X，相對 main 預期 DIFF；本 PR 不以更新基準「修正」。OPT 對 INT 位元組等同交 lane VER（種子 1 --days 90 去 elapsed_ms）。
- docs/spec 在 INT 為 v6.99.293，派工寫 v6.99.350（main docs-only）；未併 docs。

## S9a I 格式

CI 綠後只回報，等 Owner 批准（C-15）。不合併。分支保留。

## O1–O6 摘要

見 o-decisions.txt。做：O1 O2 O3(_ids_ok) O6。不做：O4（只報）、O5。

## 特別證據

1. o-diff.txt 全文
2. o-commits.txt 逐 commit
3. o-decisions.txt
4. 本節 E 掃描
5. o-tests.txt
6. o-ci.txt（終態）

## 執行者觀察（標為意見）

本節不含數字結論。O2 排序視圖以 _rec 鍵集合連貫性失效，避免與 WP-40 直接寫 _rec 的測試分叉。O5 若要做需 Owner 裁決：允許 DemandModel 公開缺料快取、或允許評估內注入而不算新公開方法。

## FILES_TOTAL

FILES_TOTAL=13
orphan_sha=ba5a9ff4c007b6584b4bdd9bcd303f3868b48f0b（payload；orphan_sha.txt 為準）
orphan_tip：見 orphan_tip.txt（B-6 tip＝ls-remote）
見 FILES_TOTAL.txt／ls-tree.txt／orphan_sha.txt。本報告計入。
