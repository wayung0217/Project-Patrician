report-2.md
# 17-97 Lane BUREAU report (Tier-2)

ASOF_HKT=2026-11-30 08:58 Asia/Hong_Kong  
Bounds: measure only / no merge / no PR / facts only. Do not claim optimized.

## Runs

```
TIER2_RUN=46311567648
WORKFLOW=bureau-1797-t2.yml
HEAD=f044ceec172fe3cf6b9314e2f44ffd52f04a7574
DAYS=1800
SEEDS=1,2
CONCLUSION=success 2/2
duration_s: s1=6697 s2=6227
y-replay cash_delta_all=0; check_conservation rc=0 (s1 sampled)
```

## Scorecard / paired

- `scorecard-2.csv`, `paired-2.csv`, `paired-by-seed-2.csv`
- Paired vs BASE INT d1800 when present (`scorecard-2.csv`); else 缺.

### Paired (BU-2 − BASE INT, scope=all)

metric | mean_diff | sd | n_same_sign | n
---|---|---|---|---
zero_stock_share | 0.00842633928571429 | 0.00023675450262951187 | 2 | 2
high_band_share | 0.0013950892857143016 | 0.0059188625657355205 | 1 | 2
surplus_share | 0.0046316964285714295 | 0.0018151178534922521 | 2 | 2
price_spread | -0.0023327054372472844 | 0.024924357659646172 | 1 | 2
total_sails | -4470.0 | 1360.4734470029175 | 2 | 2
cold5_sails | -1404.0 | 9.899494936611665 | 2 | 2
ports_with_sails | 0.0 | 0.0 | 0 | 2
trader_alive | -1.5 | 0.7071067811865476 | 2 | 2
frozen_sum | 222.5 | 81.31727983645297 | 2 | 2
map_sat | -30.03125 | 13.03728127812697 | 2 | 2
end_pop_poor | 1190.5 | 440.5275246792191 | 2 | 2
end_pop_citizen | -1124.0 | 370.5239533417509 | 2 | 2
end_pop_rich | -52.0 | 179.60512242138307 | 1 | 2
unmet_top3_shortfall_sum | 10070.5 | 21635.346183964793 | 1 | 2
s_per_day | 145.87638888888887 | 365.6225248368263 | 1 | 2

## 執行者觀察（標為意見）

Tier-2 為長窗量測；數字見 CSV。此節不下數字結論。
