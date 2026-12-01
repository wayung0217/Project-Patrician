# 17-106 技術債清理：中止報告

## 1. 白話摘要

【未驗證】港口購貨和貨物選擇的調整尚未完成完整驗收。

## 2. 數字

| 項目 | 預期 | 實際 | 差異 |
|---|---:|---:|---:|
| 【實測】基底 unit／property 測試 | 659 | 659 | 0 |
| 【未驗證】本分支 unit／property 測試 | 669（659＋10） | CI 未執行 | 未知 |
| 【靜態核對】正式貨物輸出定義 | 不指定 | 28 種，各 1 筆 | 不適用 |
| 【未驗證】360 日輸出相同檔數 | 4 | 未執行 | 未知 |

【靜態核對】GD-001–012 各對應 IB-01–12（IND1）、GD-013–025 各對應 IB-13–25（IND2）、GD-026–028 各對應 IB-26–28（IND3）；每個 good_id 都只有一筆，無兩筆以上者，正式資料新舊選法相同。

## 3. 閘門

- 【執行】G1 **失敗**：CI 在測試前的 import clean-tree 檢查發現五個新測試缺 `.gd.uid`；[CI run](https://github.com/wayung0217/Project-Patrician/actions/runs/46677679238)。測試總數與 REMOVED_NAMES 未產生。
- 【未驗證】G2 **未執行**：依前一關未通過不得進入下一關；四檔雜湊及 CI golden 比對均未產生。
- 【執行】基底 CI：[run 46577794649](https://github.com/wayung0217/Project-Patrician/actions/runs/46577794649)，`TOTAL_PASSING=659`，`REMOVED_NAMES: 無`。

## 4. 變更

【靜態核對】基底為 `341b080ac1d2881601bbc7e855aad6248f2b2d08`；分支合併衝突：無。禁止修改的四個 autoload、params 與 schema 均未出現在差異中。

- 【已實作】`autoload/building_economy.gd`：TD-02 預檢及沖銷，TD-19 依建築 ID 排序選取。
- 【已實作】`sim/sim_engine.gd`：共用中止摘要建構。
- 【已實作】`sim/sim_runner.gd`：TD-21 合成完整摘要並保留子程序提供的原因。
- 【執行】`tests/unit/test_csv_import_td_04_lane_b.gd`：TD-04 非整數驗證測試 4/4 通過。
- 【執行】`tests/unit/test_td_02_build_material_transfer.gd`：搬貨失敗沖銷測試通過。
- 【執行】`tests/unit/test_td_19_output_good_order.gd`：插入次序測試通過。
- 【執行】`tests/unit/test_td_21_child_abort.gd`：摘要與原因測試 3/3 通過。
- 【執行】`tests/unit/test_td_21_subprocess_integration.gd`：隔離使用者資料目錄中，人為造成子程序 boot 失敗，摘要與 stdout 均含原因，1/1 通過。
- 【靜態核對】`reports/17-106/d1-error-codes.txt`、`d2-rounding.txt`、`d3-container-register.txt`、`d4-silent-defaults.txt`：第二批四項基底只讀盤點。
- 【執行】`reports/17-106/gate.txt`、`cmp.txt`：停止時閘門證據；`diff.txt` 記錄本報告提交前已暫存的完整差異，不含 diff.txt 自身。
- 【靜態核對】`STATUS.md`：區分局部已測、未完成驗收與規格／盤點。

【靜態核對】TD-04 已由基底前的 `df93b8c` 修復，本工單無需重改產品碼。原截斷轉型現為驗證 `_row_int`（zone/rings/slots/open_at_start、tier/max_workers、count、step/target_level、poor/citizen/rich、waypoints、public_slots、level）或寫入 `_row_int_write`（上述欄位及 x/y、base_price_li、season_mask、base_output_per_season、draft_limit_class），兩者均經 `_expect_int`。

【靜態核對】TD-02 沿用 GoodsLedger 的 `last_error`／`push_error` 與 CashLedger.post；TD-04 沿用原檔錯誤字串及 errors；TD-21 沿用 sim_runner 的 push_error。未新增 ERR／WRN 碼。新測試名稱含 TD 編號；本工單未提供 TST ID。

## 5. 全知性自檢

【靜態核對】本次沒有變更散商決策點；既有各決策點逐一資料來源尚未驗證，因此不宣稱已逐點通過 (a)/(b)/(c)。

## 6. 驗證範圍

【執行】本機 Godot console 為 `4.7.2.stable.official.ed1daf0bf`。局部測試非 G1 全套 CI，不能代替閘門。
【未驗證】G2 情境預定採基底 `m1b_prepare_scenario.py` 的 Za_G0_A0／種子 1；尚未產生情境或執行 360 日。
【未驗證】子程序未產生可用結果時，摘要只有退出碼，stdout 指向日誌；不能保證還原進程崩潰的具體原因。

## 7. 失敗與待釐清

【執行】G1 因五個新增測試缺 `.gd.uid` 而停止；尚未補檔或重跑，未執行 G2。
【執行】本機局部 GUT 結束時印出資源洩漏警告；測試退出碼為 0。
【執行】一次 `gh api --jq` 查詢因 PowerShell 引號解析失敗，後以 PowerShell JSON 解析成功確認基底 golden artifact。
【未驗證】待處理：補齊五個 Godot UID 後重新執行 G1；通過後才能執行 G2。沒有其他待釐清問題。
