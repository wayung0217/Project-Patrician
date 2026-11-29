report.md
# 17-96 Lane Y FLOW-PROBE report

ASOF_HKT=2026-11-29 14:56 Asia/Hong_Kong  
Bounds: probe only (M1B_FLOW_1796=1); public signals/queries only (C-07); no decision/RNG/output changes; no PR; no merge; facts only.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. origin/main at dispatch was `e3f84aa` (1 docs commit ahead — listed only, not merged).

## Delivered

- y-probe-diff.txt, y-pin.txt, y-equal.txt, y-runs.txt
- y-cash-by-reason.txt, y-goods-by-reason.txt, y-balances.txt, y-cities.txt, y-signals.txt, y-dormant.txt, y-state.txt, y-replay.txt, y-gaps.txt (header=orig name; body from Y-a probe)
- artifacts/y-d3600-s1 (+ `_full.zip`), artifacts/y-d360-s2 (+ `_full.zip`)
- failed-runs.txt, lane.txt, report.md, verify-branch-deleted.txt, orphan_*

## Runs

| job | branch | head | run | days | seed | duration_s | CPU | status |
|-----|--------|------|-----|-----:|-----:|----------:|-----|--------|
| Y-a | flow-1796-y | e571d635 | [46229008705](https://github.com/wayung0217/Project-Patrician/actions/runs/46229008705) | 3600 | 1 | 5465 | Intel Xeon 6975P-C | success |
| Y-b | flow-1796-y | e571d635 | [46229008705](https://github.com/wayung0217/Project-Patrician/actions/runs/46229008705) | 360 | 2 | 749 | Intel Xeon 6975P-C | success |

Retries=0. Failed runs=none.  
★ Do not cross-CPU compare (B-11). Both jobs same CPU model this run.

## Y4 equal

### Y-a vs overnight-17-93-L d3600-s1

| file | equal |
|------|-------|
| season_ports.csv | yes |
| season_cells.csv | yes |
| trader_summary.csv | yes |
| obs_ext.csv | yes |
| summary.csv (full) | no (elapsed_ms differs) |
| summary.csv sans elapsed_ms | yes |

### Y-b vs overnight-17-92-P A0_d360_s2

| file | equal |
|------|-------|
| season_ports.csv | yes |
| trader_summary.csv | yes |
| summary.csv (full) | no (elapsed_ms differs) |
| summary.csv sans elapsed_ms | yes |
| season_cells.csv / obs_ext.csv | baseline absent (缺 on P pack) |

`Y4_STANDARD_OUTPUT_EQUAL=True` — see `y-equal.txt`.

## Probe (Y2)

Env `M1B_FLOW_1796=1` → `sim/m1b_flow_1796.gd` + begin/finish hooks in `sim_engine.gd` only.  
Public signals: cash_changed, arrears_changed, bankruptcy_referred, season_ledger_closed, goods_transferred, conservation_violated.  
Public queries: last_posting_seq, sum_all_balances, check_conservation, total, GoodCatalog.all_ids, SeasonLedgerReport.accounts.  
No quote / mid_price / max_affordable_qty. No `_` private.

Y-a state facts: seasons_closed=40; sum_all_balances=0; check_conservation_rc=0; cash_delta_all=0; frm_sys05_01_post_ok=93723; post_fail=0; dormant_rows=0 (def: credit=debit=charges=arrears_new=0 and opening=closing).  
Y-b state facts: seasons_closed=4; same conservation/cash balance zeros; post_ok=10203; post_fail=0; dormant_rows=0.

y-replay independent FRM-SYS03-01 expected==actual for sampled goods at season closes; FRM-SYS05-01 post groups sum=0 (post_fail=0).

## S9a A 基線

- Lane: Y FLOW-PROBE（orphan only; no product PR）
- Product pin: `#106` tip `25a3984` tree `adc21eb`
- Temp branch: `flow-1796-y` @ `e571d635` (delete after pack)

## S9a B 變更清單

Probe-only on temp branch. No param/scenario/golden changes. No PR merge.

## Orphan

`review/overnight-17-96-Y` — see orphan_sha.txt / orphan_push.log / FILES_TOTAL.
