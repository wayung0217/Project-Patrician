report.md
# 17-97 Lane BUREAU report (Tier-1)

ASOF_HKT=2026-11-30 05:20 Asia/Hong_Kong  
Bounds: measure only / no merge / no PR / no force-push / facts only.  
Do not claim optimized. Traders unchanged.

## Tip / INT

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
X_108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397
MATCH_BASE=yes
BRANCH=exp-1797-bureau
HEAD=a934ece7299b40d00e9924e9e03293d377373a2e
BASE_ORPHAN_TIP=73a8c89fe8f45fc4110a855063518f60617210dd
TIER1_RUN=46278546643
FAIL_THEN_RETRY=46276496946 → fix hold_id → bureau-1797-b.yml
```

## Design / budget (C5)

- `bureau-design.txt` committed before measure runs (C5; design lock).
- ACT-BUREAU + 24×SH-03; SOURCE grant 24×START_CASH×10; weekly W2 Hitchcock; claims; bankruptcy skip ACT-BUREAU only.
- BU4 capacity ratio **6000/36250** (bureau hold / INT fleet).
- Starting ports: enterable draft≥2 round-robin i%14 (PT-05/PT-10 excluded).
- `bureau-budget.txt`: max-parallel 1; Wave0 budget-d90=920s ≈10.2 s/day (AMD EPYC 7763).
- Tier-1 durations_s (do not cross-CPU compare): s1=2016 s2=2123 s3=2066 s4=1804 s5=1776 s6=2753 s7=2097 s8=2814.

## C6

`c6-result.txt`=PASS on run 46278546643.  
summary (−elapsed_ms) / season_ports / season_cells / trader_summary byte-identical INT vs OFF.

## Scorecard / paired (C7)

- `scorecard.csv`: 40 rows = 8 seeds × (4 seasons + all); BASE `_scorecard.py` FIELDS.
- `paired.csv` / `paired-by-seed.csv`: BU − BASE INT (scope=all); source=`overnight-17-97-BASE/scorecard-INT.csv` (orphan tip `73a8c89`).

### Paired (scope=all, BU − BASE INT)

metric | mean_diff | sd | n_same_sign | n
---|---|---|---|---
zero_stock_share | -0.012276785714285726 | 0.014527313704765815 | 7 | 8
high_band_share | 0.0028599330357142877 | 0.01151169075794576 | 4 | 8
surplus_share | -0.0016043526785714272 | 0.0036095588379879704 | 2 | 8
price_spread | -0.009826630742876846 | 0.020484775204026015 | 5 | 8
total_sails | 330.0 | 323.1023721007676 | 7 | 8
cold5_sails | 44.125 | 192.95183521875535 | 3 | 8
ports_with_sails | 0.0 | 0.0 | 0 | 8
trader_alive | -4.0 | 6.928203230275509 | 6 | 8
frozen_sum | 0.0 | 0.0 | 0 | 8
map_sat | 16.984375 | 21.894168897138538 | 5 | 8
end_pop_poor | -367.625 | 282.752763028056 | 8 | 8
end_pop_citizen | 289.875 | 307.21069433580226 | 6 | 8
end_pop_rich | 21.625 | 24.465354512628085 | 2 | 8
unmet_top3_shortfall_sum | -22727.5 | 9728.182622815895 | 8 | 8
s_per_day | -583.6756944444442 | 2020.1821226603258 | 5 | 8

SC8 `s_per_day` listed but **C8: do not cross-CPU compare**.

## BU4

bureau_cap_dan=6000; int_fleet_cap_dan=36250; ratio=6000/36250 ≈0.16551724137931034.

## Failed runs

`failed-runs.txt`: Tier-1 none after retry. First matrix failed parse (execute_trade hold Dictionary); fixed.

## Orphan

See `orphan_sha.txt` / `orphan_tip.txt` / `orphan_push.log` / `ls-tree.txt` after push.  
Branch `review/overnight-17-97-BUREAU`. Keep `exp-1797-bureau`. No PR.

## Tier-2

Done. Run 46311567648 success 2/2; days=1800; duration_s s1=6697 s2=6227.  
Files: scorecard-2.csv, paired-2.csv, paired-by-seed-2.csv, report-2.md, artifacts/m1b-bureau-bu-d1800-s*.

## 執行者觀察（標為意見）

公營貨運行以獨立帳戶並列散商；本線未改散商決策路徑。結果數字見上表與 CSV，此節不下數字結論。
