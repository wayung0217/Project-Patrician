report.md
# 17-97 Lane RULE report

ASOF_HKT=2026-11-30 04:30 Asia/Hong_Kong  
Bounds: measure only; no PR; no merge; keep exp-1797-rule. Intel/fleet unchanged. PROFIT_MIN_LI feasibility kept.

## Tip / pin

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
INT_TREE=ad2b684e9ab705f19c1670b68259dcfbd1196397 MATCH=yes
#108=e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
BRANCH=exp-1797-rule HEAD=c5724a378fb8175f9b04bd7575131386cd334dfb
Y_REF=2ce0b28f91e84a3dd6452f15ebd9b3fd618e9bbf
ENV=M1B_RULE_1797 R1|R2; off=C6
BASE_PAIRED_TIP=73a8c89fe8f45fc4110a855063518f60617210dd (review/overnight-17-97-BASE scorecard-INT)
```

## C6 / smoke

- C6 seed1 days90 strip elapsed_ms: season_ports/trader_summary/season_cells/summary equal=True vs INT+Y. See `artifacts/c6/c6-equal.txt`.
- smoke 1d R1 ok; budget 90d R1 duration_s=969 ms_per_day=10766 cpu=AMD EPYC 7763; R2 duration_s=722 ms_per_day=8022 cpu=Intel Xeon 6975P-C (different CPUs — no cross-CPU compare).

## Tier-1 runs

Run [46275286869](https://github.com/wayung0217/Project-Patrician/actions/runs/46275286869) conclusion=success 20/20. Retries=0. Failed=none. max-parallel=2.

| arm | seeds | days | status |
|---|---|---:|---|
| R1 | 1–8 | 360 | 8/8 ok |
| R2 | 1–8 | 360 | 8/8 ok |

Durations (s) and CPUs: `rule-runs.txt`. Conservation: all 16 jobs y-replay equal=no count=0.

## Scorecard / paired

- `scorecard.csv`: SC1–SC9 per season + all; arms R1/R2; schema aligned to BASE.
- `paired.csv`: arm − INT (BASE tip 73a8c89) per seed/scope; plus cross-seed mean/stdev/min/max/same_sign_n for scope=all.
- SC3 threshold=10; PRM-SYS04-CURVE_W5 key 缺.
- SC9: unmet_*_top3 counts/sums from season_ports; full unmet map 缺 (def in column).

## R3

Per-job `artifacts/tier1/*/probe/rule-eval.csv` + summary; pack rollup `rule-r3.txt`.

## S9a A 基線

- Lane RULE decision-objective ablation (L-丙); orphan only; no product PR.
- INT tree match; Y probe on; C6 pass.

## S9a B 變更清單

- rule-design.txt (C5)
- Y probe m1b_flow_1796 + sim_engine hooks
- M1bRule1797 env arms; TradeEvaluator pick_by_key; TraderRegistry relief sort + R2 in-transit; workflow rule-1797.yml; scorecard tool

## S9a C 規格對照

| 項 | 要求 | 本線 |
|----|------|------|
| R1 | sort relief/travel_days; PROFIT_MIN keep; trader intel | rule-design + M1B_RULE_1797=R1 |
| R2 | R1 − in-transit via public Ship/Trader APIs | M1B_RULE_1797=R2 |
| R3 | eval counts/timing | rule-eval.csv |
| C5/C6 | design first; off=INT bytes | design commit; c6-equal True |
| Deliver | report lane design budget scorecard paired artifacts orphan | this pack |

## S9a D–G

無（不解讀／不建議；無產品 PR）。

## S9a H 偏離與缺口

- CPUs differ across jobs; no cross-CPU compare.
- R2 gap ships counted when plan/ship_info incomplete (design); see r2_gap_ships in rule-r3.
- dest stock from weeks×weekly_potential (min assumption in rule-design); board has no stock_dan.
- BASE orphan tip later moved past 73a8c89 (Tier-2); paired uses instructed T1 tip 73a8c89 scorecard-INT.

## S9a I

failed-runs.txt=none; retries=0.

## Orphan

- Orphan: `review/overnight-17-97-RULE`
- Keep: exp-1797-rule, int-1797. No PR.

## 執行者觀察（標為意見）

意見：本線只交付量測與配對差；不對優劣下結論。R3 檔供後續讀耗時，不當作排序依據。
