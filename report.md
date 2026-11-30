report.md
# 17-102 Lane B report — F0–F6 on exp-1802-tf2

ASOF_HKT=2026-11-30 19:18:50 Asia/Hong_Kong  
Bounds: no PR / no merge main / no docs/spec. Branch `exp-1802-tf2` from `796e043`.  
Q feed: overnight-17-102-Q (F0 NO-GO; A1=船數; claims → per-origin).

## Tip / pin

```
BRANCH=exp-1802-tf2
HEAD=52aac137e48cae643086c8a64c71eff54c3e5b91
PROBE_PIN=796e043a04a180cde6e5f7c70dbe7aa58b850c0a
ARM_C_BASE=a9524fa563b2b4fd0de802085d5642fc717d2e38
ORPHAN=review/overnight-17-102-B
ORPHAN_SHA=c9ea7d4fe08882ed35652f14432f51030b4a7e0b
ORPHAN_TIP=3bf027f16d258124ea9de6ad5168e5c4ce5807e7
NO_PR=yes
ENV=M1B_TF_1802 (unset=all off)
```

## F0

**NO-GO** — documented in `f0-gap.txt`. No MarketPricer floor fix.

## Flags (D-152 trial)

| F | status | one-line |
|---|--------|----------|
| F0 | NO-GO | gap only |
| F1 | on | home band≤2; qty band_after≤2 |
| F2 | on | Q=ceil(need/k); local claims; need band4=3 / band3=1 船數 |
| F3 | on | top N=5 weighted pick; TF1802_PICK |
| F4 | on | outbound book + 28d carry; subtract in-transit |
| F5 | on | sell to band_after≤2 |
| F6 | on | reroute leftover; 2nd dump; requires F5 |

Param table: `param-table.txt`. Design: `tools/tf_1802_design.txt` @ tip. Flags encoding: `flags.txt`.

## Hard

| H | result |
|---|--------|
| H1 | local claims / home intel only |
| H2 | no profit path |
| H3 | **PASS** 90d s1 all-off vs a9524fa arm C (`h3-c6.txt`) |
| H4 | FRM-SYS23-10 TF1802_PICK |
| H5 | PARAM_TABLE only + D-152 annotate |

## Code

- `sim/m1b_tf_1802.gd` — flags, local claims, outbound, F1 qty, F3 pick, F5 sell-qty, F6 dest
- hooks: `sim/m1b_tf_1799.gd`, `autoload/trader_registry.gd`, `sim/sim_engine.gd`

## H3

Za_G0_A0 seed1 days90; `M1B_TF_1799=C`; `M1B_TF_1802` unset; strip `elapsed_ms`.  
season_ports / season_cells / trader_summary / summary → equal tip vs a9524fa.  
Smoke: `M1B_TF_1802=ALL` days1 — no SCRIPT ERROR.

## P2

**READY** — tip `52aac137e48cae643086c8a64c71eff54c3e5b91` for P2 probe merge/check later.

## Delivered

report.md, lane.txt, flags.txt, param-table.txt, f0-gap.txt, hard.txt, h3-c6.txt, h3-tip-stdout.txt, orphan trio, FILES_TOTAL.txt, ls-tree.txt.

## 執行者觀察（標為意見）

意見：F2 k scans all ports via home `tf_public_board` (band≤2) — H1-safe but rebuild-day cost may matter on longer arms; P2 can measure.
