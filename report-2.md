report-2.md
# 17-97 Lane BASE report (Tier-2 batch)

ASOF_HKT=2026-11-30 04:05 Asia/Hong_Kong  
Bounds: measure only / no merge / no PR / facts only. Append-only to Tier-1 orphan.  
INT tree `ad2b684e9ab705f19c1670b68259dcfbd1196397` unchanged.

## Tier-2 runs

Run: [46293996751](https://github.com/wayung0217/Project-Patrician/actions/runs/46293996751) success 2/2. Retries=0.  
HEAD=`70b00891188c047e24c1c2393fe3179894c26204`. days=1800. Probe=M1B_FLOW_1796=1.

| seed | duration_s | elapsed_ms | CPU | total_sails | trader_alive |
|---:|---:|---:|---|---:|---:|
| 1 | 5969 | 5967242 | AMD EPYC 9V45 96-Core Processor | 38296 | 24 |
| 2 | 6430 | 6428333 | AMD EPYC 9V74 80-Core Processor | 37737 | 26 |

See `base-runs-2.txt` for exact elapsed_ms.  
Conservation: equal_no=0; check_conservation_rc=0 (both).  
★ Do not cross-CPU compare (C8).

## Deliverables (-2)

- `scorecard-2.csv` — INT arm, seasons + all, seeds 1–2, days 1800
- `base-runs-2.txt`
- `base-ports-by-season-2.csv` / `base-cold-ports-2.csv`
- `base-int-sha256-2.txt`
- `artifacts/t2-d1800-s1/` `artifacts/t2-d1800-s2/`
- `report-2.md`

Tier-1 files untouched. New orphan commit only.
