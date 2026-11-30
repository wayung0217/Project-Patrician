# 17-101 Lane R — impl vs design（L-甲, readonly）

ASOF_HKT=2026-11-30 15:06:45 Asia/Hong_Kong  
Bounds: read-only product diff `int-1797` (`ed088d1`) .. `a9524fa`; no PR / no merge / no behavior change. Facts only.

## Tip / pin

```
INT_COMMIT=ed088d1b1fe96e2c312a8b4ece9bbdc1b8268da7
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
IMPL_COMMIT=a9524fa563b2b4fd0de802085d5642fc717d2e38
IMPL_TREE=186749c2a1be73c596c1271514c4bdef7f1213e6
IMPL_ONELINE=a9524fa 17-99 TF: Tier-2 Actions arm C seeds 1–2 d1800
EXP_BRANCH=origin/exp-1799-tf
DESIGN=overnight-17-99-TF/tf-design.txt (byte-identical to tools/tf_1799_design.txt @ a9524fa)
```

## Method

- Design: store `tf-design.txt` T1–T9 (+ A1/A6 where cited).
- Impl: `git archive a9524fa` for `sim/m1b_tf_1799.gd`, `autoload/{cash_ledger,trade_desk,intel_ledger,trader_registry}.gd`, `sim/sim_engine.gd`; wage/repair from `ship_registry.gd` at same tip (unchanged by TF diff).
- Diff bounds: `git diff ed088d1..a9524fa` (15 paths; TF product + workflows + design copy).
- Status labels: 一致／不一致／設計沒寫 only.

## Delivered

| file | note |
|------|------|
| r-rules.csv | T1–T9; all 一致; file:line + design quote + impl fact |
| r-cash.txt | CashLedger.post/charge_mandatory/close_season + TradeDesk BUY branches; wage/repair/sell/neg-buy/qty facts |
| r-qty.txt | band_limited_qty bounds; min(free_cap,stock,band_cap) order; A6 lo=0 vs impl lo=1 |
| r-literals.txt | C-03 hits; C-12 public hits; Params read sites |
| report.md orphan trio FILES_TOTAL.txt | |

## R1 status counts

| status | n |
|--------|--:|
| 一致 | 9 |
| 不一致 | 0 |
| 設計沒寫 | 0 |

## R2 wallet (one-liners)

- Idle-ship crew wage + ship repair: still charged (ShipRegistry daily accrual + cutoff `charge_mandatory`; TF does not skip).
- Double-charge wage/repair via TF: no.
- Sell credit: TradeDesk SELL → `actor_id` (ACT-TR-*).
- Buy with balance already &lt; 0 under T8: yes (TradeDesk + CashLedger gates skipped).
- Price/qty formula change when wallet negative: no (`band_limited_qty` / quote ignore balance; no `max_affordable_qty` on TF path).

## R3 qty

`band_limited_qty`: `hi_cap=min(free_cap,market_qty)`; reject `band_after >= EQUILIBRIUM`; return max q∈{0}∪[1,hi_cap]. Call sites pass `(free_cap, market_qty)` → result = min(hold, stock, lamp-cap). Design A6 `lo=0`; impl post-probe `lo=1`.

## R4 literals

C-03 non-0/1 in `m1b_tf_1799.gd` include arm ids 2–4, experiment params 5/28/2/28/60/56/3/2, week fallback 7, sentinels −1/−999999/−1.0/999999999, mid `/2`, SC12 age `28`. C-12: all public `M1bTf1799.*` + `IntelLedger.tf_public_board` lack FRM/ERR/PRM ID comments.

## S9a

- Lane R; orphan `review/overnight-17-101-R`; no product PR.
- Pin/impl SHAs above; measure-only.
