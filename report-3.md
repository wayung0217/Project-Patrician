# 17-103 補派二：V1PATH 診斷

## 1. 摘要
船隊沿用舊港口路線後，甲′型供貨仍高於參照，乙型供貨較低。
乙型運送無人消費貨占航次 2.027%，年末市民較參照多 449 人。
本次只作診斷比較，沒有調整試驗值。

## 2. A：旗標執行差異（程式核對）

| 項目 | 全關／v1 | 旗標開啟 | 證據 |
|---|---|---|---|
| 路線索引 | 每日呼叫 `_ensure_wp`；空索引時按排序港口建立 `_wp`、`_days` | 一般 17-103 旗標略過；V1PATH 恢復呼叫 | `sim/m1b_tf_1799.gd`：`on_daily_step_begin`、`_ensure_wp` |
| `_wp`／`_days` | `waypoints_between` 讀 `_wp`；`_days` 只寫入，沒有讀取點 | 一般旗標由 `SeaLanes.path` 即時計算 `_wp`；V1PATH 讀索引；`_days` 仍無讀取點 | 同檔：`waypoints_between`、`_ensure_wp` |
| 航程日數 | `voyage_days_for_type` 從航點及參數重算 | 同樣重算，該方法在程式庫無呼叫者；`TraderRegistry._voyage_days` 是獨立的啟動期矩陣 | `sim/m1b_tf_1799.gd`：`voyage_days_for_type`；`autoload/trader_registry.gd`：`_build_voyage_matrix` |
| 排名 | 每週 `_rebuild` 全港重建；本港候選 band 僅 0/1 | 一般旗標每週清空後由 `ranking_for` 首次呼叫才建本港排名；V1PATH 每週走 v1 全港重建。V1PATH+F1 的本港候選含 band 0/1/2 | `sim/m1b_tf_1799.gd`：`on_daily_step_begin`、`ranking_for`、`_rebuild`、`_rebuild_origin` |
| 認領／探訪 | 每週重建清空 `_claims`、`_visit_used`；未開 L 的認領鍵為目的港＋貨 | 每週清空時機不變；L 把起運港加入認領鍵；`_last_visit_day` 只於 reset 清空，季節靠港統計另於 reset／季末清空 | 同檔：`_claim_key`、`_rebuild`、`reset`、`on_season_end` |
| IntelLedger 新介面 | v1 全港 `_rebuild` 不呼叫新介面 | `_rebuild_origin` 呼叫 `tf_public_boards_at(origin, age_max)`；只讀該港延遲公開板，排序鍵並套用延遲與年齡條件；方法會清 `_last_error`，不改船報 | `autoload/intel_ledger.gd`：`tf_public_boards_at`、`_clear_last`；全庫唯一呼叫點為 `_rebuild_origin` |

`waypoints_between` 的呼叫點為 `stale_ports`、`_rebuild`、`_rebuild_origin` 和 `voyage_days_for_type`；另以全庫搜尋確認 `_days` 無讀取點、`voyage_days_for_type` 無呼叫者。舊版的 T5 全港探訪 fallback 及 `_note_docks` 每日全散商／船隻掃描依先前指示保留，詳見第 7 節。

## 3. B：診斷結果（已實測／run）

| 組別 | flags | 航次 | 剛需運入 | 年底市民 | 無人消費六貨航次 | claim / visit / 空白 | 耗時／日均 |
|---|---|---:|---:|---:|---:|---:|---:|
| B3 | L,V1PATH | 3,305 | 94,084 | 9,085 | 590（17.852%） | 2,267 / 1,038 / 0 | 573.097 秒／1.592 秒 |
| B4 | L,F0P,F1,V1PATH | 5,180 | 159,745 | 10,906 | 105（2.027%） | 4,189 / 991 / 0 | 754.009 秒／2.094 秒 |

兩局 arm C、種子 1、360 日；機器均為 Snapdragon(R) X 10-core X1P64100 @ 3.40 GHz。剛需 `sell_qty` 與 `p-arrivals.csv` 的 `trader_in` 兩局均完全相同。B3 的 `p-trips.csv`、`p-pop.csv` 與 B1 逐位元組相同，SHA-256 分別為 `42F562931753D7C3607BE860AFF3474C9F3B50F994E8EA295A37821DCD545CA9`、`395496BFB6C94499A0C2A63BCD6C47427036BEED73E0A57B3D3D582F7B84451F`。

## 4. 主要指標差距（已實測）

| 組別／參照 | 航次差 | 剛需運入差 | 市民差 | 判定 |
|---|---:|---:|---:|---|
| B3／17-102 甲′ | +375（+12.80%） | +4,816（+5.39%） | +195（+2.19%） | 不一致：2 項超過 3% |
| B3／正式 JIA | +304（+10.13%） | +4,616（+5.16%） | +233（+2.63%） | 不一致：2 項超過 3% |
| B3／正式 JIAP | +286（+9.47%） | +2,888（+3.17%） | +92（+1.02%） | 不一致：2 項超過 3% |
| B4／17-102 乙 | -157（-2.94%） | -5,015（-3.04%） | +449（+4.29%） | 不一致：2 項超過 3% |
| B4／正式 YI | -762（-12.82%） | -23,051（-12.61%） | -5（-0.05%） | 不一致：2 項超過 3% |

## 5. 執行閘門與證據（已實測）

| 檢查 | 結果 | 證據 |
|---|---|---|
| B3 | 完成 | 360 日輸出齊全、summary `aborted=0`、3,305 筆航次；timing 註明 detached launcher 未保留 OS exit code |
| B4 | 通過 | runner `exit_code=0`、`aborted=0`、`sails=5180`；探針輸出 5,180 筆航次 |
| B3/B1 | 完全相同 | trips/pop CSV SHA-256 見第 3 節 |
| 重算 | 通過 | CMP 腳本成功執行；五組剛需 `sell_qty` 與 arrivals 交叉核對一致 |

## 6. 變更與交付

- `sim/m1b_tf_1803.gd`、`sim/m1b_tf_1799.gd`：新增僅供診斷的 V1PATH 分流；完整增量差異見 `diff-3.txt`。
- `reports/17-103/cmp-3.txt`：重算腳本、指標差距與各局耗時。
- 本次工作分支：`wayung0217-exp-1803-yi`；獨立交付分支：`review/17-103-supp2`。
- Review 分支包含指定各局 `p-trips.csv`、`p-pop.csv`、兩份 seedcheck、此報告及 cmp/diff；逐檔 SHA-256 見 `FILES_TOTAL.txt`。所有檔案均小於 20 MiB；manifest 不自列自身雜湊。

## 7. 未完成與疑問

- 未完成項目：無。失敗啟動嘗試：B3 曾有一次命令變數錯誤而未啟動，後續有效 B3 已完整輸出；該次未納入結果。
- 未核實（H1）：保留的 T5 `stale_ports` 遍歷全港 ID，並讀取所在港的各目的港報告；若啟用 T6，另讀全域 `_last_visit_day`。`TraderRegistry` 呼叫此 fallback 作目的港選擇。
- 未核實（H1）：`_note_docks` 每日遍歷全散商與船隻並更新各港到訪日，資料會被上述 fallback 使用。兩項均依補派要求保留，未修改。
- 未核實：V1PATH 對照後，B3、B4 與 R9-156 的主要差異仍存在；本次沒有隔離更深層原因，也未調整值。
