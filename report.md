# 17-102 Lane P2 report — probe extend

ASOF_HKT=2026-11-30 19:41:40 Asia/Hong_Kong  
Bounds: no PR / no merge main / no docs/spec. Continue `exp-1802-tf2` from B tip `52aac137`.

## Tip / pin

```
BRANCH=exp-1802-tf2
HEAD=ceb808dec5312837c941be7b2fcee13bb5554385
TREE=26b382fb2c6e052d370e4f9f75a24ce4011d4302
B_TIP=52aac137e48cae643086c8a64c71eff54c3e5b91
ARM_C_BASE=a9524fa563b2b4fd0de802085d5642fc717d2e38
ORPHAN=review/overnight-17-102-P2
ORPHAN_SHA=e409cd4a6b26b01a4db40805945156155e92364b
ORPHAN_TIP=03829a5bcf40ca55287c78cb891748b2cc9b2260
NO_PR=yes
ENV=M1B_PROBE_1801 (unset=off)
```

## Fields added

| field | where | note |
|-------|-------|------|
| sell_band_pre / sell_band_post | p-trips | pre=mid band; post=KEY_BAND_AFTER |
| buy_stock / sell_stock | p-trips | MARKET qty at trade moment |
| cargo_days | p-trips + p-shipdays | trip leg Δday; ship×season hold/open |
| reroute_count / reroute_legs | p-shipdays / p-trips | F6 |
| PF-2..PF-5 mobility | p-pop | actual moves via season_flow_counts |
| shortfall by class | p-arrivals | 缺 (aggregate only) |
| F4 msgs + need_sub | p-f4 | outbound / in-transit subtract / publish |
| F2 Q, claimed, k | p-f2 | live when F2 on; else 缺 |

Method: `p2-method.txt`. Gaps: probe `p-gaps.txt` schema.

## H3

**PASS** — details `p2-c6.txt`.  
(1) tip all-off vs a9524fa arm C 90d s1 (strip elapsed_ms).  
(2) tip probe ON vs OFF same products (strip seed+elapsed_ms).  
Smoke: `M1B_TF_1802=ALL` + probe days1 — no SCRIPT ERROR; F2 Q/k populated.

## Code

- `sim/m1b_probe_1801.gd` — fields + p-f2/p-f4
- hooks: `autoload/trader_registry.gd`, `sim/m1b_tf_1799.gd`
- `sim/m1b_tf_1802.gd` — `on_ship_arrive_publish` returns publish count (read-only)

## RUN

**READY** — tip `ceb808dec5312837c941be7b2fcee13bb5554385` for RUN/TM3.
