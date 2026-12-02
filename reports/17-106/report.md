# 17-106 技術債清理與盤點報告

## 1. 白話摘要

【實測】港口購貨帳目不變，貨品選擇一致。
【實測】船舶、貨品、港口和價格的模擬輸出相同。

## 2. 數字

| 項目 | 預期 | 實際 | 差異 |
|---|---:|---:|---:|
| 【實測】基底 unit／property 測試 | 659 | 659 | 0 |
| 【實測】本分支 unit／property 測試 | 669（659＋10） | 669 | 0 |
| 【靜態核對】正式貨物輸出定義 | 不指定 | 28 種，各 1 筆 | 不適用 |
| 【實測】360 日輸出相同檔數 | 4 | 4 | 0 |

【靜態核對】GD-001–012 各對應 IB-01–12（IND1）、GD-013–025 各對應 IB-13–25（IND2）、GD-026–028 各對應 IB-26–28（IND3）；每個 good_id 都只有一筆，無兩筆以上者，正式資料新舊選法相同。

## 3. 閘門

- 【實測】G1 **通過**：[CI run 46784253218](https://github.com/wayung0217/Project-Patrician/actions/runs/46784253218) 全部 jobs success；unit/property `TOTAL_PASSING=669`、`SEEN_NAMES=669`、`BASELINE_NAMES=555`、`REMOVED_NAMES` 無。30 日 CI golden `IDENTICAL=1`、`GOLDEN_CELLS_IDENTICAL=1`。
- 【實測】G2 **通過**：基底與分支各跑一局 Za_G0_A0／seed 1／360 日，exit 0；四檔除 summary 的 `elapsed_ms` 外 SHA-256 相同，詳見 `gate.txt`、`cmp.txt`。
- 【執行】基底 CI：[run 46577794649](https://github.com/wayung0217/Project-Patrician/actions/runs/46577794649)，`TOTAL_PASSING=659`，`REMOVED_NAMES: 無`。

## 4. 變更

【實測】基底為 `341b080ac1d2881601bbc7e855aad6248f2b2d08`；分支 `wayung0217-td-1806`；PR [#115](https://github.com/wayung0217/Project-Patrician/pull/115) 未合併。合併衝突：無。禁止修改的 `market_pricer.gd`、`trader_registry.gd`、`intel_ledger.gd`、`cash_ledger.gd`、`params.json` 與 schema 均未出現在基底差異中。

- 【執行】`autoload/building_economy.gd`：TD-02 預檢及沖銷（commit `c024b2cb93730fb0ba81d252bc36871f113d6bf3`）、TD-19 依建築 ID 升序選取（commit `249469f1322232d1868ee8fd1b5c7eefc827312b`）。
- 【執行】`sim/sim_engine.gd`、`sim/sim_runner.gd`：TD-21 共用完整摘要並保留可取得的 child abort reason；commit `d4dbe026c1648945c973138e493ca62453ba5b5e`。
- 【執行】`tests/unit/test_csv_import_td_04_lane_b.gd`：TD-04 驗證測試 4/4 通過；commit `9476a5858e0d8e8d7beff4b9695a427c5350c8b6`。TD-04 產品碼已由基底前的 `df93b8c` 修復。
- 【執行】`tests/unit/test_td_02_build_material_transfer.gd`、`test_td_19_output_good_order.gd`：兩個專用測試各 1/1 通過。
- 【執行】`tests/unit/test_td_21_child_abort.gd`、`test_td_21_subprocess_integration.gd`：摘要 3/3、隔離 profile 子程序 boot failure 1/1 通過。
- 【執行】五個測試 `.gd.uid` 僅以 commit `d452057aab440617f28f273a51502afe591cfc22` 提交；import 產生的其他檔均未提交，工作樹乾淨。
- 【靜態核對】`d1-error-codes.txt`、`d2-rounding.txt`、`d3-container-register.txt`、`d4-silent-defaults.txt`：四份第二批基底盤點；commits `191c5d16c1b4bd07b80d3e2972f59515d48212fa`、`b4f5b93046b48902ec6bbfd275e1559abde9593b`、`1dee26d9983da605587a70a8441ff34e5b3d6238`、`630c110e5a9a5dc371efd7d0b17bd846359449c1`。
- 【實測】`gate.txt`、`cmp.txt` 記錄 G1/G2；`diff.txt` 為相對基底的完整差異（排除 diff.txt 自身）；`STATUS.md` 區分實作與驗證狀態。
- 【實測】修正 UID 及首次報告的提交為 `d452057aab440617f28f273a51502afe591cfc22`、`d5b1bfcbadbc3b993d233c1910270aaa4ddaae27`；TD-04 不修改產品行為。

【靜態核對】TD-04 已由基底前的 `df93b8c` 修復，本工單無需重改產品碼。原截斷轉型現為驗證 `_row_int`（zone/rings/slots/open_at_start、tier/max_workers、count、step/target_level、poor/citizen/rich、waypoints、public_slots、level）或寫入 `_row_int_write`（上述欄位及 x/y、base_price_li、season_mask、base_output_per_season、draft_limit_class），兩者均經 `_expect_int`。

【靜態核對】TD-02 沿用 GoodsLedger 的 `last_error`／`push_error` 與 CashLedger.post；TD-04 沿用原檔錯誤字串及 errors；TD-21 沿用 sim_runner 的 push_error。未新增 ERR／WRN 碼。新測試名稱含 TD 編號；本工單未提供 TST ID。

## 5. 全知性自檢

【靜態核對】本次未變更散商決策點。TD-02 購料邏輯屬建築施工，不是散商決策；TD-19 建築定義選取亦非散商決策；TD-21 是 runner 錯誤處理。散商決策點 → 本次變更讀取資料 → (a)/(b)/(c)：無變更點；因此本工單沒有新增跨港讀取或利潤決策。

## 6. 驗證範圍

【實測】Godot console 為 `4.7.2.stable.official.ed1daf0bf`；G2 情境由與基底相同的 `tools/m1b_prepare_scenario.py` 及 `docs/spec/scenario_M1b_G0.json` 產生，scenario `Za_G0_A0`、seed 1；兩次均 `--days 360 --inline`、jobs=1。基底跑時 `09:27:57–09:56:56 +08:00`，分支跑時 `09:57:09–10:27:36 +08:00`，依序執行。
【執行】第一次基底啟動嘗試在 import 前因缺 `GoodDef` parse error，未進模擬；完成 `--import` 後按原設定只執行一局成功 run。import 產生其他 `.import` 修改已還原。
【實測】summary.csv 的 raw SHA 不同只因 elapsed_ms；移除末欄 elapsed_ms 後位元組相同。其餘三檔原始位元組相同。
【未驗證】當非零子程序沒有可用 result 時，具體原因無法恢復；摘要保留 exit code，stdout 指向 child log。TD-21 整合測試驗證的是可用 child summary 的 boot failure 分支。

## 7. 失敗與待釐清

【執行】首次 G1（CI 46677679238）因 UID 缺漏失敗；UID 僅以五檔提交後，G1 46784253218 全綠。
【執行】首次基底 runner 啟動在 import 前因 `GoodDef` 未載入而失敗，並非模擬；import 後基底局 exit 0，分支局 exit 0。
【執行】局部 GUT 結束時有 Godot 資源洩漏警告，GUT 測試均通過、process exit 0。
【實測】open questions：none。PR 不合併。
