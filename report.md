report.md
# 17-94 Lane O OBSERVE-PROBE report

ASOF_HKT=2026-11-29 11:45 Asia/Hong_Kong  
Bounds: probe only (M1B_DIAG_1794=1); no decision/RNG/output changes; no PR; no merge; facts only.  
Pin `25a398492fa568a223fb4802adbb4f15bc40bcbb`. origin/main at dispatch was `e3f84aa` (1 docs commit ahead — listed only, not merged).

## Delivered

- o-probe-diff.txt, o-pin.txt, o-equal.txt, o-runs.txt, o-a-hashes.txt, o-b-hashes.txt, o-dm-merge.txt
- o-reasons-*.txt, o-reasons-detail-*.txt, o-candidates.txt, o-naha.txt, o-draft-rejections.txt, o-stays-*.txt (O-a primary)
- o-*-ob* counterparts for O-b summaries
- artifacts/o-d3600-s1 (+ `_full.zip`), artifacts/o-d360-s1-dm (+ `_full.zip`)
- failed-runs.txt, lane.txt, report.md, verify-branch-deleted.txt, orphan_*

## Runs

| job | branch | head | run | days | seed | duration_s | CPU | status |
|-----|--------|------|-----|-----:|-----:|----------:|-----|--------|
| O-a | observe-1794-o | cad04749 | [46211561245](https://github.com/wayung0217/Project-Patrician/actions/runs/46211561245) | 3600 | 1 | 7846 | AMD EPYC 7763 64-Core | success |
| O-b | observe-1794-o-b | c50c220 | [46214823330](https://github.com/wayung0217/Project-Patrician/actions/runs/46214823330) | 360 | 1 | 2366 | AMD EPYC 9V45 96-Core | success |

Retries=0. Failed runs=none.  
★ Do not cross-CPU compare (B-11).

## O4 equal (O-a vs overnight-17-93-L d3600-s1)

| file | equal |
|------|-------|
| season_ports.csv | yes |
| season_cells.csv | yes |
| trader_summary.csv | yes |
| obs_ext.csv | yes |
| summary.csv (full) | no (elapsed_ms differs) |
| summary.csv sans elapsed_ms | yes |

`O4_STANDARD_OUTPUT_EQUAL=True` — see `o-equal.txt`.

## O-b merge source

integ-dm-1794 absent on remote at O-b start. Local merge on `observe-1794-o-b` only (DS-owned name not pushed):

- BASE=25a3984
- D=abcce0e0ad0e6bbe08236012226d5f8a7f8d4510
- M=de2ab9bc310a8f58bcc70db0e9c65ec35b78ad99

See `o-dm-merge.txt`.

## Probe (O2 a–e)

Env `M1B_DIAG_1794=1` → `sim/m1b_diag_1794.gd` + hooks in trader_registry / intel_ledger / sim_engine.  
Outputs: o-reasons-by-good, o-reasons-detail (seasons 0/4/19/39), o-candidates (sample days), o-naha, o-draft-rejections, o-stays.  
O-a draft-rejections CSV header-only (count rows=0). O-b (post D-149 draft 1/2/3) has non-zero R_DRAFT rows — facts in artifacts.

## S9a A 基線

- Lane: O OBSERVE-PROBE（orphan only; no product PR）
- Product pin: `#106` tip `25a3984` tree `adc21eb`
- Temp branches: `observe-1794-o` @ `cad04749`; `observe-1794-o-b` @ `c50c220` (delete after pack)

## S9a B 變更清單

Probe-only on temp branches. No param/scenario/golden changes. No PR merge.

## Orphan

`review/overnight-17-94-O` — see orphan_sha.txt / orphan_push.log / FILES_TOTAL.
