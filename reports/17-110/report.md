# 17-110 開局居民比例安置

## 1. 摘要

【已量測／執行】富人先向內環入住，市民與貧民按比例入住。
【已量測／執行】兩局的居民、航次及米、鹽、木材、魚乾成交數已列出。
【未驗證】開局各環富人人數未取得；第一日畫面秒數未量測。

## 2. 數字

| 項目 | 預期 | 實際 | 差異 |
|---|---:|---:|---:|
| 【已量測／執行】單元與性質測試數 | 669＋6＝675 | 675 | 0 |
| 【已量測／執行】REMOVED_NAMES | 空 | 空 | 0 |
| 【已量測／執行】第 1 日各港人口符合開局表 | 16／16 港 | 0／16 港 | −16 港 |
| 【未驗證】G3 第 1 日按鈕至首幀 | ≤3 秒 | 未執行 | — |

## 3. 閘門

- 【已量測／執行】G1 PR CI：[46822085818](https://github.com/wayung0217/Project-Patrician/actions/runs/46822085818)，head `73ce87e9bb6c06bbe8fffb21c640ef6aeffff16c`。單元／性質測試、UI 測試及 `gut-unit-gate` 通過；整體結論因 golden 工作失敗而為 failure。
- 【已量測／執行】報告提交 head `231b3b41705f095d91b0a04890ce03d37e850f94` 的 CI run [46827989934](https://github.com/wayung0217/Project-Patrician/actions/runs/46827989934) 未進入測試：`timing.csv` 被 Godot 當作翻譯資源匯入，三個乾淨工作樹檢查因此失敗。已加入 `reports/.gdignore` 排除非遊戲報告；修正後 CI 待確認。
- 【已量測／執行】修正後 final runtime head `b67eac08d043531eab94a167149eb3376a122a01` 的 CI run [46828412768](https://github.com/wayung0217/Project-Patrician/actions/runs/46828412768)：import-clean-tree、四個 GUT unit shard、UI 及 `gut-unit-gate` 均通過；`TOTAL_PASSING=675`、`REMOVED_NAMES` 空。唯一失敗為 golden 比對，仍為 10,013 格中 510 格不同，依 D-162 保留 golden。
- 【已量測／執行】測試閘門輸出 `TOTAL_PASSING=675`、基底 669、新增 6、`REMOVED_NAMES: 無`。新增 6 項包含五項指定測試及一項無床位 ERR-SYS07-09 測試。
- 【已量測／執行】golden 比對 527×19＝10,013 格，510 格不同；第 1 日 `buildings_json` 30 格、`residences_json` 480 格不同。首個住宅差異為 PT-01 住宅 0001：基底 `p65:c29:r4`，分支 `p67:c24:r7`。依 D-162 未刷新基準。基底／分支 CSV SHA-256 分別為 `cb4288967c1ef79844c672a906b1ddfd02843d841b1710517c39e2e733167bf7`／`372a6068602d5f08950ba04933cba0b25c852c6c2199d7627460258580dc1839`。
- 【已量測／執行】G2 workflow [46822082158](https://github.com/wayung0217/Project-Patrician/actions/runs/46822082158) 的基底及分支 job 均 failure；兩局各自完成模擬並產生輸出，但 shape 檢查因 `P17_110_OPEN` 皆為 0 行（預期 16 行）失敗，逐環富人數不可取得。
- 【已量測／執行】G2 的 `summary.csv` 均為 seed 1、`aborted=0`；四項輸出 shape 均完整。D1_END、D360 人口、航次及四項指定貨物 SELL 量兩局相同，見 `cmp.txt`。D1_END 與開局表僅 0／16 港相符。
- 【未驗證】G3 依停止條件未執行；本機第一日計時及前三大耗時步驟均未量測。
- 【已查閱】最終 runtime 程式仍以 `57c6dd2d3a154acf08fa970713ef30c2e133d21f` 為程式內容；之後只改測試名稱、工作流程／報告及合併 main 指示文件，沒有改 runtime 檔案。

## 4. 變更

【已量測／執行】初始工單基底 `a94f02f7711404e6091dc7ed3dc7e9d9a03b7f65`；PR #116 合併後 G2 基底 `b75aff21826510bf8223af21a18ed4189f605dd2`。後續 main 指示文件提交 `5745749cfc19458fe9d0a2ac2344c5729c7b30ef` 已合併；人口模型在 a94 與 b75 間未變。完整差異見 `diff.txt`（不含自身）。

- 【已查閱】`autoload/population_model.gd`：移除旗標及逐人開局抽籤路徑，按富人、市民、貧民及剩餘床位比例安置；日常流量路徑未改。
- 【已量測／執行】`tests/unit/test_population_opening_17_110.gd` 與 `.gd.uid`：新增 6 項安置測試，含兩港逐棟、封頂遞補、內環偏好、無床錯誤、開局表及確定性／無抽籤。
- 【已量測／執行】`tests/unit/test_population_model_wp51.gd`：保留既有測試名稱，驗證不同種子開局入住相同。
- 【已查閱】`tests/fixtures/population_opening_rng_counter_17_110.gd` 與 `.gd.uid`：計數開局抽籤入口與序號呼叫；不攔截任意直接 RNG 呼叫。
- 【已查閱】`reports/17-110/r-opening.txt`：記錄基底候選住宅、舊權重與舊階層順序。
- 【已量測／執行】`reports/17-110/gate.txt`、`cmp.txt`、`timing.csv`、`report.md`、`diff.txt`：保存閘門、可取得的模擬數字、G3 未執行狀態及差異。
- 【已量測／執行】`STATUS.md`：更新本次已驗證與未完成狀態。
- 【已量測／執行】`reports/.gdignore`：阻止 Godot 將報告 CSV 匯入為遊戲資源，避免測試前產生未追蹤匯入檔。
- 【已量測／執行】暫時 G2 workflow 已刪除；最終 PR 不保留該 workflow。

## 5. 散商全知自查

【未驗證／靜態程式盤點，未執行】本次未改散商程式。`_pick_explore_traders` 讀全域散商 ID 及 seeded RNG；不讀市場或獲利，但不屬 (a)／(b)／(c)。`_process_ship_day` 讀自家船舶狀態及計畫；`_try_sell` 只讀本港賣價及自家貨艙，屬 (a)／(c)。`_evaluate_and_maybe_sail` 讀本港市場及牙行目的港報告（(a)／(b)），同時查全域港口／貨物清單、目的港需求、資格、錢包及利潤，與全域資訊／非獲利決策限制衝突；其精算 helper 亦讀錢包及利潤。`_cache_explore_gaps` 以全域港口清單查所有港對的船報；不受限於當前港口。`_refresh_freeze_from_arrears` 讀全部散商欠款。這些既有行為依工單未修改，僅列報。

## 6. 失敗執行與待釐清問題

- 【已量測／執行】本機 headless import 與 17-109 UI script check-only 載入成功；Godot 結束時有資源洩漏警告。這不是 G3 計時。
- 【已量測／執行】G1 golden 比對失敗是開局入住變更造成的預期差異；未刷新 golden。
- 【已量測／執行】報告提交的 G1 run `46827989934` 在 `godot --import` 後因新增 `timing.csv.import` 及兩個 `.translation` sidecar 未追蹤而 fail；已透過 `reports/.gdignore` 修正，final runtime head 的 import-clean-tree 與所有測試 job 於 run `46828412768` 通過。
- 【已量測／執行】G2 兩個 job 均在完成模擬後因開局探針 shape gate 失敗；基底與分支 `P17_110_OPEN`／`P17_110_OPEN_RING` 均為 0 行，故 G3 依停止條件未執行。
- 【未驗證】開局抽籤計數替身未攔截任意直接 RNG 呼叫；無床 ERR-SYS07-09 已測試。
- 【未驗證】G3 第一日按鈕至首幀、人口步驟時間與前三大耗時步驟。
- 【未驗證】其他既有散商決策點的資料來源限制；本報僅完成靜態盤點，且列出疑似不符項。
- 【待釐清】無。
