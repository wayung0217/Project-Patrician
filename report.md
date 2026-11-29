report.md
# 17-97 Lane MAP TraderRegistry coupling report

ASOF_HKT=2026-11-29 22:50:56 Asia/Hong_Kong  
PIN `25a398492fa568a223fb4802adbb4f15bc40bcbb` readonly · origin/main `e3f84aa7597bf7f7335ef7cdd587f0c76bfae320` · ahead=1 docs-only  
docs/spec 03_Systems @e3f84aa B9=v6.99.350 (PIN docs B9=v6.99.293)  
Owner MAP M1–M7 from brief-17-97-lane-MAP.md. No code change / no PR / no merge / no sim. INT not merged; m-int-diff.txt.

## Tip check

```
CLAIMED=25a398492fa568a223fb4802adbb4f15bc40bcbb
ACTUAL=25a398492fa568a223fb4802adbb4f15bc40bcbb
ONELINE=25a3984 Merge pull request #106 from wayung0217/perf-afford-1788
MATCH=yes
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MAIN_AHEAD_OF_PIN=1
git log --oneline 25a3984..origin/main:
e3f84aa 20261129 - 09:21 - docs
```

## Delivered

- m-loc.txt — M1 loc + public/signal signatures
- m-api-callers.csv — M1 callers by layer
- m-api-callees.csv — M2 callee module.method call_n sites
- m-spec-vs-code.csv — M3 17.1 vs PIN status 已實作/未實作/與規格不同
- m-tests.csv — M4 tests
- m-outputs.txt — M5 sampler/engine/csv_out/MET/OBS
- m-dataflow.md — M6 idle-ship flow
- m-min-interface.txt — M7 list from M1+M5
- m-int-diff.txt — INT D/M/X vs PIN
- lane.txt report.md orphan trio ls-tree.txt FILES_TOTAL.txt

## Counts (facts)

| Item | Value |
|------|------:|
| trader_registry.gd lines | 1180 |
| trade_evaluator.gd lines | 115 |
| intel_ledger.gd lines | 873 |
| ship_registry.gd lines | 872 |
| trade_desk.gd lines | 430 |
| sampler.gd lines | 343 |
| sim_engine.gd lines | 479 |
| sim_loop.gd lines | 405 |
| public funcs | 24 |
| private funcs | 35 |
| signals | 2 |
| caller rows | 183 |
| callee unique | 75 |
| spec-vs-code rows | 75 |
| spec 已實作 | 59 |
| spec 未實作 | 9 |
| spec 與規格不同 | 7 |
| test function rows | 72 |

### M1 related loc

| path | lines |
|------|------:|
| `autoload/trader_registry.gd` | 1180 |
| `core/trade_evaluator.gd` | 115 |
| `autoload/intel_ledger.gd` | 873 |
| `autoload/ship_registry.gd` | 872 |
| `autoload/trade_desk.gd` | 430 |
| `sim/sampler.gd` | 343 |
| `sim/sim_engine.gd` | 479 |
| `autoload/sim_loop.gd` | 405 |

TraderRegistry autoload `project.godot:30` index 15/16 between IntelLedger and SimLoop.

### M1 public product_call_n (autoload/core/sim/tools/project, exclude self)

| func | line | n |
|------|-----:|--:|
| `season_sail_count` | 82 | 2 |
| `season_cargo_dan` | 87 | 2 |
| `season_avg_daily_margin_li` | 95 | 2 |
| `ships_in_port_count` | 103 | 2 |
| `frozen_trader_count` | 123 | 2 |
| `set_layers` | 164 | 1 |
| `set_rng_seed` | 170 | 1 |
| `set_diag_z` | 174 | 4 |
| `set_intel_override` | 179 | 0 |
| `clear_intel_overrides` | 188 | 0 |
| `mark_frozen` | 192 | 0 |
| `is_frozen` | 201 | 0 |
| `is_loaded` | 207 | 3 |
| `is_enabled` | 211 | 5 |
| `last_error` | 215 | 0 |
| `take_day_errors` | 219 | 0 |
| `load_and_validate` | 225 | 1 |
| `apply_boot_steps` | 269 | 1 |
| `grant_genesis_cash` | 295 | 0 |
| `get_trader` | 333 | 1 |
| `all_trader_ids` | 343 | 1 |
| `retire` | 349 | 0 |
| `daily_step` | 369 | 1 |
| `flush_signals` | 423 | 1 |

tools/ TraderRegistry grep at PIN: 0 files.
core/ TraderRegistry grep at PIN: 0 (TradeEvaluator is callee, not caller).

### M2 callee modules

- Account: Kind×1
- CashLedger: ID_SOURCE×1, REASON_GENESIS_CASH×1, REQUESTER_TRADER_GENESIS_GRANT×1, arrears_seasons×1, balance×1, create_account×1, has_method×1, is_frozen×1, is_loaded×2, last_error×2, make_actor_id×1, make_entry×2, max_affordable_qty×1, post×1
- Clock: season_index×1
- DemandModel: has_potential_demand_provider×1, is_loaded×1, weekly_potential_demand×1
- ErrorInfoUtil: make_validation×2
- GoodCatalog: all_ids×2, get_good×2, is_loaded×4
- GoodsLedger: CONTAINER_ID_FMT_HOLD×2, get_qty×3, make_hold×2, make_market×1, offtake_snapshot×1
- IntelLedger: KEY_CONSENSUS_MID×2, KEY_CONSENSUS_WEEKS×1, KEY_N×1, board_for×1, is_loaded×1
- MarketPricer: KEY_ERROR×1, KEY_TOTAL_LI×3, SIDE_BUY×4, SIDE_SELL×3, is_loaded×1, mid_price×1, quote×3
- Params: get_float×1, get_int×13, get_value×7, has_prm×3, is_loaded×1
- PopulationModel: beggars×2, is_loaded×3, population×1
- PortRegistry: all_ids×3, is_loaded×3
- Rng: derive_seed×1, next×1
- SeaLanes: is_loaded×1, path×1, waypoints×1
- Ship: STATE_DOCKED×3, STATE_SAILING×1
- ShipRegistry: SHIP_DRAFT×2, is_loaded×2, port_draft×1, sail×1, ship_info×6, spawn_docked_ship×1
- TradeDesk: execute_trade×2, has_method×1, has_qualification_provider×1, last_error×2
- TradeEvaluator: PHASE_NONE×1, PHASE_OUTBOUND×3, coarse_score×1, daily_marginal_profit×1, decide_sail_or_idle×1, empty_plan×4, estimate_sell_revenue_li×1, pick_best_candidate×1

### M4 TST-SYS17-01..12

| TST | n | tests |
|-----|--:|-------|
| TST-SYS17-01 | 1 | test_TST_SYS17_01_same_quote_path_player_and_trader |
| TST-SYS17-02 | 1 | test_TST_SYS17_02_decision_uses_override_not_foreign_stock |
| TST-SYS17-03 | 1 | test_TST_SYS17_03_qual_open_allows_ports |
| TST-SYS17-04 | 1 | test_TST_SYS17_04_insufficient_cash_rejects_whole |
| TST-SYS17-05 | 1 | test_TST_SYS17_05_deterministic_explore_pick |
| TST-SYS17-06 | 1 | test_TST_SYS17_06_genesis_twice_rejects |
| TST-SYS17-07 | 1 | test_TST_SYS17_07_ships_full_crew_no_beggar_drain |
| TST-SYS17-08 | 1 | test_TST_SYS17_08_retire_sets_retired_only |
| TST-SYS17-09 | 1 | test_TST_SYS17_09_genesis_entries_sum_zero |
| TST-SYS17-10 | 1 | test_TST_SYS17_10_explore_rate_positive_selects |
| TST-SYS17-11 | 1 | test_TST_SYS17_11_profit_below_min_stays_idle |
| TST-SYS17-12 | 1 | test_TST_SYS17_12_tie_breaks_port_good_asc |

### M4 replace-set (files that mention TraderRegistry or TradeEvaluator in tests)

- `tests/unit/test_trader_registry_wp36.gd` test_fn=21 private_call_tokens_sum=7
- `tests/unit/test_lane_f_wp36_1758.gd` test_fn=12 private_call_tokens_sum=4
- `tests/unit/test_d123_opening_board_1766.gd` test_fn=8 private_call_tokens_sum=5
- `tests/unit/test_perf_afford_1787.gd` test_fn=4 private_call_tokens_sum=0
- `tests/unit/test_perf_afford_1788.gd` test_fn=4 private_call_tokens_sum=0
- `tests/unit/test_sim_loop.gd` test_fn=23 private_call_tokens_sum=0
- INT-only tests 缺 on PIN: tests/unit/test_ship_mix_1794_m.gd (M), tests/unit/test_a1_explore_gap_1794.gd (X)
- golden-30d `out/golden/30d.csv` path has no trader_summary in tools/ci grep (m-outputs.txt)
- fixtures: tests/fixtures/params_all_keys.json has PRM-SYS17-* keys; scenario_M1b_G*.json layers.TRADERS=true

### M5

trader_summary header `run_id,seed,season_index,port_id,sail_count,ships_in_port,frozen_traders,cargo_dan_json,avg_daily_margin_li`
summary MET/OBS and obs_ext: no TraderRegistry token in sim/metrics.gd.

## S9a A 基線

- Lane: MAP（orphan only）
- Product read: PIN `25a398492fa568a223fb4802adbb4f15bc40bcbb`
- docs/spec B9 v6.99.350 @e3f84aa for 03_Systems 17.1
- 未跑 CI／未改碼／未跑模擬／未合併 INT

## S9a B 變更清單

無產品碼變更。

## S9a C 規格對照

| Owner | 產出 |
|-------|------|
| M1 | m-loc.txt m-api-callers.csv |
| M2 | m-api-callees.csv |
| M3 | m-spec-vs-code.csv |
| M4 | m-tests.csv |
| M5 | m-outputs.txt |
| M6 | m-dataflow.md |
| M7 | m-min-interface.txt |

## S9a D–G

無產品碼／測試／信號變更。本線未跑 GUT。

## S9a H 偏離與缺口

- INT 未合併；見 m-int-diff.txt
- 17.1 取 TIP v6.99.350；PIN docs v6.99.293
- status 欄 已實作/未實作/與規格不同 = token/signature evidence in m-spec-vs-code.csv, not a quality score

## S9a I 失敗執行

無（先前 /tmp/map1797.py 無限迴圈已中止，未寫出檔）。

## Orphan (S9d)

- Branch: `review/overnight-17-97-MAP`
- Content tree (orphan_sha.txt): `6c6fc883bca71093e18831aa1cd61f101937e338`
- Content commit: `964333c5f95ab84835a12ac8deb6dc927d3c9c2d`
- Tip (orphan_tip.txt): `8f79f4c22abd55daaf1ec1aa9f8b47fa9a4c390d`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-97-MAP

## 執行者觀察

（無數字結論）17.1 H 列名在 PIN 都有同名公開方法；sampler／sim_engine 另呼叫一組 H 未列的公開查詢。MET/OBS 與 obs_ext 不讀 TraderRegistry。INT 的 M 與 X 都改 trader_registry.gd，本線未合併。
