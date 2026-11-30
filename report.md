# 17-102 Lane Q report（readonly；feeds B）

ASOF_HKT=2026-11-30 18:36:43 Asia/Hong_Kong  
Bounds: read-only / no PR / no merge / no behavior change / facts only.  
Pin: `exp-1801-probe` @ `796e043a04a180cde6e5f7c70dbe7aa58b850c0a` (base `a9524fa563b2b4fd0de802085d5642fc717d2e38`).  
Probe ref: overnight-17-101-P p-method + p-trips. Spec: FRM-SYS04-09（改）／D-96(a)；goods GD-008/009/012/017/023/026.

## Tip / pin
```
BRANCH=exp-1801-probe
HEAD=796e043a04a180cde6e5f7c70dbe7aa58b850c0a
BASE=a9524fa563b2b4fd0de802085d5642fc717d2e38
ORPHAN=review/overnight-17-102-Q
NO_PR=yes
```

## F0 go/no-go (from Q1) — for B line
**F0=NO-GO**

Empty no-consumer dests showing board band 3/4 matches amended FRM-SYS04-09／D-96(a) (stock＝0 → ceiling M1 → band 4), not a MarketPricer deviation from「零需求＝地板」. Do not open a floor-bug fix as F0. Detail: `q1-band.txt`.

## A1 need unit (from Q2) — for B line
**A1_NEED_UNIT=船數**

TF claim book / CAP is ship-count; board listing has no stock or weekly-demand 擔 field. Detail: `q2-listing-fields.txt`.

## Q1–Q4
| Q | file | one-line |
|---|------|----------|
| Q1 | q1-band.txt | 規格本身如此；empty+zero-basis→ceiling band4 |
| Q2 | q2-listing-fields.txt | fields listed; stock/weekly demand 缺; need＝船數 |
| Q3 | q3-sell-timing.txt | mid_after/band_after; quote→execute→probe |
| Q4 | q4-claim-book.txt | `_claims` key dest\|good; not per-origin |

Also: `q-answers.txt`, `q-method.txt`, `lane.txt`.

## Delivered
report.md, lane.txt, q-answers.txt, q1–q4 files, q-method.txt, orphan trio, FILES_TOTAL, ls-tree.

## 執行者觀察（標為意見）
意見：B 若要壓無消費者假短缺訊號，應改 listing／claim 規則或需求口徑，而非改 _stock_weeks_raw 地板條件（該條件已符合 D-96(a)）。
