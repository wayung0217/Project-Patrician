report.md
# 17-97 Lane PROF — decision-loop profile

ASOF_HKT=2026-11-29 23:20 Asia/Hong_Kong  
ACTIONS=[46275319264](https://github.com/wayung0217/Project-Patrician/actions/runs/46275319264) success (2/2)  
BRANCH=`spd-1797-p` @ `70e3369636582aeca17021c34b27a6fe4967a636` (delete after pack)  
Bounds: no PR / no merge / probe counts+timings only / facts only.

## Delivered

- `lane.txt` `p-method.txt` `p-probe-diff.txt` `p-days.csv` `p-calls.csv` `p-self.csv` `report.md`
- `artifacts/m1b-prof-p-int-d90-s1/` `artifacts/m1b-prof-p-main-d90-s1/`
- orphan triptych + `FILES_TOTAL.txt` + `verify-branch-deleted.txt`

## P2 runs

| arm | product | ships_d1 | duration_s | elapsed_ms | cpu |
|-----|---------|----------|------------|------------|-----|
| P-int | INT tree ad2b684… + probe | 191 | 976 | 974815 | AMD EPYC 7763 |
| P-main | 25a3984 + probe-main.patch | 83 | 443 | 442287 | AMD EPYC 7763 |

## P3 totals (from probe files)

| metric | INT | MAIN |
|--------|-----|------|
| ships_eval | 12250 | 6399 |
| sailed | 1579 | 1024 |
| no_cand | 43 | 8 |
| no_cand_after_draft | 0 | 0 |
| idle | 10671 | 5375 |
| inner_loop | 4869620 | 2687580 |
| board_for | 2865559 | 1484655 |
| board_for_empty | 944425 | 660541 |
| visible_pairs | 144223417 | 49255635 |
| weekly_potential_demand | 3186663 | 1737574 |
| max_affordable_qty | 199097 | 97370 |
| mid_price | 241733 | 124925 |
| get_qty | 6699414 | 3910815 |
| opening_usec | 68916177 | 68703267 |
| boot_usec | 537454 | 534084 |

Stage-day rows (1,2,10,20,27,28,29,60,90) in `p-days.csv` / `p-calls.csv` / `p-self.csv`; full 90-day series under `artifacts/*/probe/`.

## P4

`avg_usec_per_eval = sum(traders.eval_sail usec_exc) / ships_eval`

- INT: 14682883 / 12250 = **1198.602694**
- MAIN: 7175114 / 6399 = **1121.286764**

## Notes (facts)

- `no_cand_after_draft=0` both arms (no eval returned with zero draft-pass dests).
- Probe gated by `PROF_PROBE=1`; product outputs are standard sim CSVs unchanged in schema.
- `opening.place` / `engine.boot` raw self TOTAL calls were double-instrumented; review uses `prof_meta.txt` usec (see `p-method.txt`).

## 執行者觀察（標為意見）

探針掛在決策迴圈與相關 API 外層，只寫探針目錄；兩臂同 CPU 序跑，可對照呼叫結構與自耗時，不宜跨機比絕對毫秒。
