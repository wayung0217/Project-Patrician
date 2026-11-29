# 17-94 Lane DS INTEG-SIM report

ASOF_HKT=2026-11-29 14:09:40 Asia/Hong_Kong  
Bounds: no PR / no merge to main / no force-push / facts only. Workflow-only on temp integ branches.  
Pin product `25a398492fa568a223fb4802adbb4f15bc40bcbb` (do not merge origin/main docs tip `e3f84aa`).

## Tip / merges

```
PIN=25a398492fa568a223fb4802adbb4f15bc40bcbb
ORIGIN_MAIN=e3f84aa7597bf7f7335ef7cdd587f0c76bfae320
MAIN_AHEAD=e3f84aa 20261129 - 09:21 - docs (listed only; not merged)
D=#107 abcce0e0ad0e6bbe08236012226d5f8a7f8d4510
M=#109 de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99
X=#108 e84ba7c3ca061f630ccce7eb14ab32a1731d28fb
integ-dm-1794 WORKFLOW_HEAD=48ef3a2e35b7052bf3530016e140c9f04c9fb946 CONFLICT=none
integ-dmx-1794 WORKFLOW_HEAD=e07ff8cd4121ee403bb6862932d8ece061c11ba5 CONFLICT=none
```

See `ds-merge.txt`.

## Runs

| integ | matrix | Actions run | conclusion |
|---|---|---|---|
| dm | 360×s123 | [46214921158](https://github.com/wayung0217/Project-Patrician/actions/runs/46214921158) | success 3/3 |
| dmx | 360×s123 + 3600×s123 | [46214972177](https://github.com/wayung0217/Project-Patrician/actions/runs/46214972177) | success 6/6 |

Retries=0. Failed runs=none. Timeout=345. Command pattern=17-93 L / 17-88 L.  
★ Do not cross-CPU compare (B-11). Full table: `ds-runs.txt`.

### durations (facts)

| integ | days | seed | duration_s | cpu |
|---|---:|---:|---:|---|
| dm | 360 | 1 | 3714 | AMD EPYC 7763 64-Core Processor |
| dm | 360 | 2 | 3826 | AMD EPYC 7763 64-Core Processor |
| dm | 360 | 3 | 3736 | Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz |
| dmx | 360 | 1 | 1822 | AMD EPYC 9V74 80-Core Processor |
| dmx | 360 | 2 | 2664 | AMD EPYC 7763 64-Core Processor |
| dmx | 360 | 3 | 1880 | Intel(R) Xeon(R) 6975P-C |
| dmx | 3600 | 1 | 13423 | AMD EPYC 7763 64-Core Processor |
| dmx | 3600 | 2 | 10510 | AMD EPYC 9V74 80-Core Processor |
| dmx | 3600 | 3 | 10880 | AMD EPYC 9V74 80-Core Processor |

### MET (dmx d3600 only; d360 MET blank/N/A as years window)

| seed | MET-01 | MET-04 | elapsed_ms |
|---:|---|---:|---:|
| 1 | 0.07818647349029 | 366 | 13420627 |
| 2 | 0.08032479700187 | 267 | 10508104 |
| 3 | 0.07887341535003 | 269 | 10877326 |

## Fleet / draft (static on integ-dm tree)

- `ds-fleet.txt`: SHIP_MIX_sum=191; ceili SH-01=115 SH-03=76; capacity_dan=36250; all verify=True
- `ds-draft-ports.txt`: D-149 SHIP_DRAFT SH-01=1 SH-02/03=2 SH-04=3; PT-05/PT-10 shallow → only SH-01 enterable

## Baselines (not re-run) — `ds-baselines.txt`

- overnight-17-92-P A0_d360_s* sha256 listed
- overnight-17-93-L d3600-s* sha256 listed
- Compare: dm/dmx season_ports ≠ A0_d360; dmx d3600 ≠ 17-93 L (expected product change; facts only)

## Ports-by-season

`ds-ports-by-season.txt` — all 9 runs: seasons×ports complete; sail_count sums recorded.

## Artifacts

`artifacts/{dm-d360-s1..3,dmx-d360-s1..3,dmx-d3600-s1..3}/` raw outputs (summary, season_ports, trader_summary, timing, lscpu start/end, progress).

## S9a A 基線

- Lane: DS INTEG-SIM（orphan only; no product PR）
- Product pin: `25a3984`; PR heads D/M/X OPEN unmerged
- Temp: `integ-dm-1794` @ `48ef3a2`; `integ-dmx-1794` @ `e07ff8c` (workflow-only; deleted after pack)

## S9a B 變更清單

無產品碼變更 on temp beyond merge of OPEN PR heads + one workflow file each.

## S9a C 規格對照

| 項 | 要求 | 本線產出 |
|----|------|----------|
| DS1 | integ-dm=25a3984+D+M; integ-dmx=dm+X; conflict→stop | CONFLICT=none; ds-merge.txt |
| DS2 | Za_G0_A0 dm×360×s123; dmx×360×s123 + ×3600×s123; season+day progress; timeout 345; lscpu | 9/9 success |
| DS3 | baselines 17-92 A0 d360 + 17-93 L d3600 sha256; no re-run | ds-baselines.txt |
| Deliverables | report lane ds-runs ds-ports-by-season ds-draft-ports ds-fleet ds-merge artifacts; delete integ; orphan | this pack |

## S9a D–G

無（不解讀／不建議；無產品 PR）。

## S9a H 偏離與缺口

- CPUs differ across jobs; no cross-CPU compare (B-11).
- d360 MET columns blank (pass=N/A) — scenario years window; facts only.
- season_ports ≠ prior A0/L baselines (product changed by D+M(+X)).

## S9a I 格式／失敗執行

failed-runs.txt=none; retries=0.

## Orphan / cleanup

- Orphan: `review/overnight-17-94-DS`
- orphan_sha (payload)=`64af49260354e8923f47b9893407e0436fd39562`
- orphan_tip=`72c04ab8a47a641408523c08cf778917b18a3b7d`
- URL: https://github.com/wayung0217/Project-Patrician/tree/review/overnight-17-94-DS
- Temp branches deleted after pack: `integ-dm-1794`, `integ-dmx-1794` (ls-remote empty)
- PR branches NOT deleted: fix-draft-1794-d / ship-mix-1794-m / a1-explore-1794-x
