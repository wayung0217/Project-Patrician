m-dataflow.md
ASOF_HKT=2026-11-29 22:50:56 Asia/Hong_Kong
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
M=M6

## Idle docked ship daily eval (PIN)

```mermaid
flowchart TD
  SL[SimLoop.tick_day] --> TR[TraderRegistry.daily_step]
  TR --> FZ[_refresh_freeze_from_arrears CashLedger.arrears_seasons]
  TR --> EX[_pick_explore_traders Rng+EXPLORE_RATE]
  TR --> PS[_process_ship_day]
  PS --> SR[ShipRegistry.ship_info state/port]
  PS --> PL[t.plans private]
  PS -->|DOCKED and OUTBOUND| SELL[_try_sell]
  SELL --> GL[GoodsLedger HOLD qty]
  SELL --> MP[MarketPricer.quote SELL]
  SELL --> TD[TradeDesk.execute_trade]
  PS -->|DOCKED and phase NONE| EV[_evaluate_and_maybe_sail]
  EV --> PORTS[PortRegistry.all_ids]
  EV --> GOODS[GoodCatalog.all_ids]
  EV --> VD[_voyage_days private matrix]
  EV --> INTEL[_dest_intel IntelLedger.board_for or _intel_override]
  EV --> DM[DemandModel.weekly_potential_demand]
  EV --> AFF[CashLedger.max_affordable_qty]
  EV --> MID[MarketPricer.mid_price origin]
  EV --> TE[TradeEvaluator coarse_score daily_marginal_profit pick_best decide_sail_or_idle]
  EV -->|sail| BUY[TradeDesk.execute_trade BUY]
  BUY --> SAIL[ShipRegistry.sail]
  SAIL --> PLAN[t.plans phase OUTBOUND private]
  SAIL --> REC[_record_season_sail private season maps]
  SL --> FL[TraderRegistry.flush_signals]
```

## Reads (idle eval)
- ShipRegistry.ship_info: state, port_id, type (draft)
- ShipRegistry.SHIP_DRAFT / port_draft: _draft_ok
- GoodsLedger.get_qty MARKET origin + HOLD used
- IntelLedger.board_for(actor, present_port, dest, good): consensus_mid / weeks
- DemandModel.weekly_potential_demand(dest, good)
- CashLedger.balance / max_affordable_qty / is_frozen / arrears_seasons
- MarketPricer.quote BUY/SELL, mid_price, batch_area via TradeEvaluator.estimate_sell_revenue_li
- Params PRM-SYS17-* and CAPACITY / TICKS_PER_DAY / PPM / CREW / TPW
- PortRegistry.all_ids / SeaLanes.path+waypoints at boot into _voyage_days
- GoodCatalog.all_ids / get_good.base_price_li (explore no-board stand-in)
- Rng.derive_seed/next for explore lottery
- Clock.season_index in _record_season_sail

## Writes
- TradeDesk.execute_trade BUY then ShipRegistry.sail (cash/goods/ship ledgers)
- TradeDesk.execute_trade SELL on arrival (_try_sell)
- TraderRegistry private: _traders.plans/mode/idle_days, _season_sails/_season_cargo/_season_margin_*, _pending_signals, _day_errors, _frozen
- CashLedger.create_account + post GENESIS at boot only
- ShipRegistry.spawn_docked_ship at boot

## Private in TraderRegistry (PIN var _) 
_loaded _enabled _qual_open _genesis_granted _last_error _traders _frozen _voyage_days _curve_weeks _curve_mults _pending_signals _day_errors _rng_seed _intel_override _diag_z _season_sails _season_cargo _season_margin_sum _season_margin_n
ST-TRADER fields in _traders: trader_id account_id ship_ids home_port qualifications plans mode retired idle_days ship_count_planned

## In ShipRegistry (not duplicated as ship state)
ship_info state/port_id/type; sail mutates voyage; spawn_docked_ship at boot

## In IntelLedger
board_for snapshots; seed_opening_board at boot (SimLoop); traders do not write IntelLedger in trader_registry.gd

## Sampler after season
public queries season_sail_count ships_in_port_count frozen_trader_count season_cargo_dan season_avg_daily_margin_li → trader_summary.csv
