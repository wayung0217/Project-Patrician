report-2.md
# 17-102 Lane B report-2 — D-152 ⑧⑨ F0′ + L

ASOF_HKT=2026-11-30 21:40:00 Asia/Hong_Kong  
Continue `exp-1802-tf2` from `a035617` → tip below. No PR / no merge main / no docs/spec.

## Tip

```
BRANCH=exp-1802-tf2
HEAD=6597ed60f9897eb760ff60f98ad1f0715a6af152
PRE_SUPP1=a035617
ARM_C_BASE=a9524fa563b2b4fd0de802085d5642fc717d2e38
ORPHAN=review/overnight-17-102-B
NO_PR=yes
```

## New flags (D-152)

| Flag | meaning |
|------|---------|
| **F0′** | stock＝0 ∧ weekly_basis＝0 → floor mid (null w → M_n); gated in `MarketPricer._stock_weeks_raw` |
| **L** | origin-local claims only; cap＝arm CAP; **no** F2 share Q=need/k. F2 implies L |

Encoding: `flags-2.txt`. Rematrix for RUN: 甲 / 甲′=L / 乙=L+F0′+F1 / 丙=乙+F2+F3+F4 / 丁=乙+F5+F6 / 戊=ALL,F0′ ×360×s1–3.

## H3

All-off 90d s1 vs a9524fa arm C → **H3_PASS=True** (`h3-c6-2.txt`).

## H1 / H2 proof (S9a D/E)

| Hard | evidence |
|------|----------|
| H1 | `uses_local_claims()` / `_local_claims[origin]`; ranking never uses foreign origin claim counts; intel via `tf_public_board` at origin only — `h1-h2-proof.txt` + diffs |
| H2 | no HALF_SPREAD / CashLedger / wage / PROFIT_MIN in `m1b_tf_1802.gd` decisions — `h1-h2-proof.txt` |

## Diffs / full source

| file | note |
|------|------|
| `m1b_tf_1802.gd.txt` | full text |
| `diff-m1b_tf_1802.gd.txt` | a035617..6597ed6 |
| `diff-m1b_tf_1799.gd.txt` | L wire into ranking_for + claim_cap |
| `diff-trader_registry.gd.txt` | uses_local_claims in sail claim check |
| `diff-sim_engine.gd.txt` | empty (no supp1 change) |
| `diff-market_pricer.gd.txt` | F0′ gate (extra; required for ⑧) |

## Delivered (this pack)

report-2.md, flags-2.txt, h3-c6-2.txt, h3-tip-stdout-2.txt, h1-h2-proof.txt, m1b_tf_1802.gd.txt, five diffs, orphan refresh, FILES_TOTAL.

## P2 / RUN

**READY for rematrix** — tip `6597ed60f9897eb760ff60f98ad1f0715a6af152`.

## 執行者觀察（標為意見）

意見：F0′ changes live mid/quote at empty zero-demand ports; board consensus still lags until new ship reports carry floor mids.
