# 17-107 報告（最終閘門待驗證）

## 摘要

船隻可選正常、快、最快或暫停；港口位置已修正。
船員數、週薪、成交紀錄與本趟帳可在面板查看；資料不足時顯示缺口。（前版畫面已實測，新版待截圖）

## 要求數字

| 項目 | 預期 | 實際 | 差異 |
|---|---:|---:|---|
| 新增介面測試 | 24 | 24 通過 | 0（本機執行；未推進遊戲日） |
| 最終 PR CI 介面測試 | 基底 6＋新增 24＝30 | 待執行 | 未驗證 |
| 最終 PR CI unit＋property | 669 | 待執行 | 未驗證 |
| 第 1 日秒數 | 試玩紀錄約 180～240 | 53.899 | 約 −186.101～−126.101（本機執行） |
| 第 2／3 日秒數 | 各量一次 | 0.124／0.257 | 無指定數值（本機執行） |
| G2 最終分支四檔 | 四檔相同、兩局正常結束 | 待驗證 | 未驗證 |

## 閘門

- 新基底 `a94f02f7711404e6091dc7ed3dc7e9d9a03b7f65` 已合併，PR 無衝突，合併提交 `81ee3c0f6fb6ae078b7be7cd62f8134ce3f4bafb` 的 [自動 PR CI](https://github.com/wayung0217/Project-Patrician/actions/runs/46808009490) 已啟動；此後程式修改尚待新的自動 CI（遠端檢查）。
- G1：新版程式的自動 PR CI 尚未驗證。此前空提交與重開 PR 未觸發的原因未查明（遠端檢查）。
- 手動 [CI 46805010713](https://github.com/wayung0217/Project-Patrician/actions/runs/46805010713) 針對 `0187e541871ec2c94dd7595e560ef8caae8ea432`：unit＋property 659、UI 30＝6＋24、移除名稱為空；golden 跳過，僅供參考，不能代替 G1（遠端執行）。
- G2：最終分支尚未驗證。D-159 [遠端執行](https://github.com/wayung0217/Project-Patrician/actions/runs/46802346746) 比對基底 `341b080ac1d2881601bbc7e855aad6248f2b2d08` 與舊提交 `720713302970459192e66cdf369c2857e6ab5443`，兩局 `EXIT_CODE=0`，`D159_G2_IDENTICAL=1`（遠端執行）；matrix 未強制逐局執行，且未涵蓋之後的程式修改，不能作為最終 G2 通過證據。四檔雜湊見 `cmp.txt`。
- G3：已有 G2 之前的三檔、船員／買入中本趟帳及海圖初步截圖；依 Owner 指示 G2 通過後須重拍，正式 G3 未驗證。完整結束一趟未實測。
- D：第 1／2／3 日依序為 53.899／0.124／0.257 秒；由按鈕送出至日數畫面更新，約 100 毫秒抽樣（本機執行）。

## 修改

- `ui/debug_config.gd`、`ui/debug_main.gd`：三檔與玩家面板改為預設，保留暫停與超時提示（新版聚焦測試已執行；畫面未驗證）。
- `ui/sea_map.gd`：按資料方向顯示海圖，擴大標籤邊距（新版聚焦測試已執行；畫面未驗證）。
- `ui/debug/debug_ship_trade_panel.gd`：船員、成交及本趟帳預設顯示，估算工資採既有兩額格式（新版聚焦測試已執行）。
- `tests/ui/test_17_107_*.gd` 和其 `.gd.uid`：介面測試（本機 24／24 通過）。
- `reports/17-107/`：盤點、閘門、比較及畫面；`diff.txt` 不含自身（已產生）。
- `STATUS.md`：記錄已測與未驗證狀態（已更新）。
- 分線由整合者彙整；合併 main 時 `STATUS.md` 衝突已保留 17-106 與 17-107 兩段（已檢查）。
- D-159 一次性 workflow 新增於 `b11cab5b20109774338e4ae8c6fa40a0f96580c2`，刪除於 `05d204b2410962cb8d160654870dc2dcb1c6a8d8`；與基底的 workflow 差異為空（已檢查）。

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
- [CI 46804731133](https://github.com/wayung0217/Project-Patrician/actions/runs/46804731133) 因截圖產生未追蹤 `.import` 而失敗，已加入 `reports/17-107/.gdignore`；修正後手動 CI 的匯入檢查通過（遠端執行），自動 PR CI 尚未驗證。
- 先前空提交及重開 PR 均未觸發自動 CI；原因未查明。合併 main 後已觸發（遠端檢查）。
- 兩個 17-107 UI 旗標已移除，三檔與本趟帳為預設；舊連續按鈕不保留（新版聚焦測試已執行）。
- 本趟帳僅觀測介面開啟後的玩家交易，無法可靠歸屬或核對貨艙、既有貨物、缺週薪或週薪變動時明示缺口；未觀測歷史不能補回（聚焦測試已執行）。估算工資以既有浮點厘轉兩顯示函式格式化，僅供顯示（聚焦測試已執行）。
- EX-07／D-157 核准牆鐘僅供 UI 排程與超時顯示，不傳入模擬、輸出及存檔（程式檢視；最終 G2 未驗證）。
- Owner 已核准在 CI 並行重跑基底與最終版本各一局；最終版本結果尚未驗證。
- 建議未來可重複雲端比對流程輸入基底 SHA、分支 SHA、情境、種子及天數；本工單未實作（僅建議）。
- 自行處理：補齊測試替身依賴、還原匯入改動的既有檔案行尾，並修正畫面驗證發現的貨艙查詢參數（已處理）。
