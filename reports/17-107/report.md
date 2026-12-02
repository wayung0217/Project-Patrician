# 17-107 報告

## 摘要

船隻可選正常、快、最快或暫停；港口位置已修正。
船員數、週薪、成交紀錄與本趟帳可在面板查看；資料不足時顯示缺口。（新版畫面已實測）

## 要求數字

| 項目 | 預期 | 實際 | 差異 |
|---|---:|---:|---|
| 新增介面測試 | 24 | 24 通過 | 0（本機執行；未推進遊戲日） |
| 最終程式 PR CI 介面測試 | 基底 6＋新增 24＝30 | 30 | 0（遠端執行） |
| 最終程式 PR CI unit＋property | 669 | 669 | 0（遠端執行） |
| 第 1 日秒數 | 試玩紀錄約 180～240 | 53.899 | 約 −186.101～−126.101（本機執行） |
| 第 2／3 日秒數 | 各量一次 | 0.124／0.257 | 無指定數值（本機執行） |
| G2 最終分支四檔 | 四檔相同、兩局正常結束 | 四檔相同、兩局 exit 0 | 0（遠端執行） |
| 實際完整本趟 | 在別港賣完 | 買入 0.99 兩、賣出 1.1 兩、差額 0.09 兩；3 日、估算工資 10.7 兩 | 顯示金額依既有格式各自取位（畫面已實測） |

## 閘門

- 新基底 `a94f02f7711404e6091dc7ed3dc7e9d9a03b7f65` 已合併，PR 無衝突，合併提交 `81ee3c0f6fb6ae078b7be7cd62f8134ce3f4bafb` 的 [自動 PR CI](https://github.com/wayung0217/Project-Patrician/actions/runs/46808009490) 通過（遠端執行）。
- G1：通過。最終程式提交 `e12b438e1136642ac6dda25fa9c335737741b53a` 的 [自動 PR CI](https://github.com/wayung0217/Project-Patrician/actions/runs/46810574037) `TOTAL_PASSING=669`、UI 30、`REMOVED_NAMES` 空、golden `DIFF_CELLS=0`（遠端執行）。此前空提交與重開 PR 未觸發的原因未查明（遠端檢查）。
- 手動 [CI 46805010713](https://github.com/wayung0217/Project-Patrician/actions/runs/46805010713) 針對 `0187e541871ec2c94dd7595e560ef8caae8ea432`：unit＋property 659、UI 30＝6＋24、移除名稱為空；golden 跳過，僅供參考，不能代替 G1（遠端執行）。
- G2：通過。[遠端執行](https://github.com/wayung0217/Project-Patrician/actions/runs/46812613734) 比對新基底 `a94f02f7711404e6091dc7ed3dc7e9d9a03b7f65` 與最終程式 `e12b438e1136642ac6dda25fa9c335737741b53a`；兩局 `EXIT_CODE=0`、`D159_G2_IDENTICAL=1`（遠端執行）。四檔雙方 SHA256 見 `cmp.txt`。
- 舊版 D-159 [遠端執行](https://github.com/wayung0217/Project-Patrician/actions/runs/46802346746) 比對舊基底 `341b080ac1d2881601bbc7e855aad6248f2b2d08` 與舊提交 `720713302970459192e66cdf369c2857e6ab5443`，兩局 `EXIT_CODE=0`、四檔相同；不能代替新版 G2（遠端執行）。
- G3：通過。G2 後重拍三檔、海圖全圖與船員／本趟帳；同一局從鯤港買入、航行 3 日、月港賣完，紀錄買入與賣出（本機執行；見截圖）。
- D：第 1／2／3 日依序為 53.899／0.124／0.257 秒；由按鈕送出至日數畫面更新，約 100 毫秒抽樣（本機執行）。

## 修改

- `ui/debug_config.gd`：定義三檔與海圖邊距（新版聚焦測試及畫面已執行）。
- `ui/debug_main.gd`：三檔與玩家面板改為預設，保留暫停與超時提示（新版聚焦測試及畫面已執行）。
- `ui/sea_map.gd`：按資料方向顯示海圖，擴大標籤邊距（新版聚焦測試及畫面已執行）。
- `ui/debug/debug_ship_trade_panel.gd`：船員、成交及本趟帳預設顯示，估算工資採既有兩額格式（新版聚焦測試及完整本趟已執行）。
- `ui/debug/debug_ship_trade_panel.gd.uid`：新增面板腳本的 Godot 識別碼（匯入及 CI 已執行）。
- `tests/ui/test_17_107_speed.gd`：檢查三檔、暫停及超時（本機測試已執行）。
- `tests/ui/test_17_107_speed.gd.uid`：新增速度測試識別碼（匯入及 CI 已執行）。
- `tests/ui/test_17_107_sea_map.gd`：檢查座標方向及標籤範圍（本機測試已執行）。
- `tests/ui/test_17_107_sea_map.gd.uid`：新增海圖測試識別碼（匯入及 CI 已執行）。
- `tests/ui/test_17_107_ship_trade_panel.gd`：檢查船員與本趟帳資料（本機測試已執行）。
- `tests/ui/test_17_107_ship_trade_panel.gd.uid`：新增面板測試識別碼（匯入及 CI 已執行）。
- `reports/17-107/.gdignore`：避免截圖觸發 Godot 匯入（自動 CI 已執行）。
- `reports/17-107/r-inventory.txt`：記錄介面及資料來源盤點（已檢視）。
- `reports/17-107/gate.txt`：記錄驗收閘門與執行連結（已檢視）。
- `reports/17-107/cmp.txt`：記錄新舊 G2 四檔雜湊（遠端執行）。
- `reports/17-107/report.md`：記錄本次結果與限制（已檢視）。
- `reports/17-107/diff.txt`：記錄相對新基底的完整差異，不含自身（已產生）。
- `reports/17-107/sea-map.png`：記錄修正後海圖（畫面已實測）。
- `reports/17-107/speed-normal.png`：記錄正常檔（畫面已實測）。
- `reports/17-107/speed-fast.png`：記錄快檔（畫面已實測）。
- `reports/17-107/speed-fastest.png`：記錄最快檔（畫面已實測）。
- `reports/17-107/trip-start.png`：記錄本趟買入（畫面已實測）。
- `reports/17-107/player-account.png`：記錄船員與本趟賣出結果（畫面已實測）。
- `STATUS.md`：記錄已測與未驗證狀態（已更新）。
- 分線由整合者彙整；合併 main 時 `STATUS.md` 衝突已保留 17-106 與 17-107 兩段（已檢查）。
- D-159 一次性 workflow 新增於 `b11cab5b20109774338e4ae8c6fa40a0f96580c2`，刪除於 `05d204b2410962cb8d160654870dc2dcb1c6a8d8`；與基底的 workflow 差異為空（已檢查）。
- 補派二一次性 workflow 新增於 `87c9acaaa8f16341f63f5f73f8d9956c6bba6302`，刪除於 `c230a8e195bbf04dfa5d039dbbfa407c2d17a52d`；與新基底的 workflow 差異為空（已檢查）。

### 舊測試處置表

| 舊測試或斷言 | 處置 | 驗證 |
|---|---|---|
| `test_flag_off_preserves_previous_continuous_clock` | 改為 `test_default_ui_has_speed_controls_and_ship_panel`，驗證三檔與面板預設存在、舊按鈕不存在。 | 本機執行 |
| `test_flag_off_preserves_previous_vertical_mapping` | 改為 `test_port_labels_fit_within_map_at_minimum_and_wide_sizes`；既有方向測試保留。 | 本機執行 |
| `test_fractional_wages_are_exact_and_missing_or_changed_wage_stays_gap` | 改為 `test_fractional_wages_use_tael_and_missing_or_changed_wage_stays_gap`，使用既有兩額格式並保留缺口檢查。 | 本機執行 |
| `test_ui_callback_uses_public_container_ship_not_selection_and_rejects_duplicates` 的旗標關閉斷言 | 移除旗標關閉斷言；保留歸屬、成交與重複回呼檢查。 | 本機執行 |

## 散商全知自查

- 未修改散商任何決策點，故沒有新增決策讀取資料的 (a)／(b)／(c) 分類；禁改路徑與基底無差異（差異檢查已執行）。

## 失敗執行及開放問題

- 本機 G2 分支局寫完四檔後以 `0xc0000005` 結束；依 Owner 指示不查根因，根因未驗證。本機兩局四檔內容相同但此異常使該次 G2 未通過（本機執行）。
- 初次單日量測遭其他視窗遮擋，0.590 秒無效；經許可從新局重試。既有日誌無分步耗時，無法指出第 1 日最耗時步驟（本機執行／未驗證）。
- Godot 測試退出有資源釋放訊息；既有純單元測試亦有同類訊息，根因未驗證（本機執行）。
- [CI 46804731133](https://github.com/wayung0217/Project-Patrician/actions/runs/46804731133) 因截圖產生未追蹤 `.import` 而失敗，已加入 `reports/17-107/.gdignore`；修正後自動 PR CI 通過（遠端執行）。
- 先前空提交及重開 PR 均未觸發自動 CI；原因未查明。合併 main 後已觸發（遠端檢查）。
- 兩個 17-107 UI 旗標已移除，三檔與本趟帳為預設；舊連續按鈕不保留（新版聚焦測試已執行）。
- 本趟帳僅觀測介面開啟後的玩家交易，無法可靠歸屬或核對貨艙、既有貨物、缺週薪或週薪變動時明示缺口；未觀測歷史不能補回（聚焦測試已執行）。估算工資以既有浮點厘轉兩顯示函式格式化，僅供顯示（聚焦測試已執行）。
- EX-07／D-157 核准牆鐘僅供 UI 排程與超時顯示，不傳入模擬、輸出及存檔（程式檢視；最終程式 G2 已執行）。
- 新基底及最終程式兩局依 Owner 核准在 CI 並行，兩者均正常結束（遠端執行）。
- 建議未來可重複雲端比對流程輸入基底 SHA、分支 SHA、情境、種子及天數；本工單未實作（僅建議）。
- 自行處理：補齊測試替身依賴、還原匯入改動的既有檔案行尾，並修正畫面驗證發現的貨艙查詢參數（已處理）。
