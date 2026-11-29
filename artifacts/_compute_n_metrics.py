#!/usr/bin/env python3
"""Compute N2/N3 metrics for 17-96 Lane N. Facts only."""
from __future__ import annotations

import csv
import math
import statistics
from collections import defaultdict
from pathlib import Path

OUT = Path("/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-96-N")
ART = OUT / "artifacts"
COLD = ["PT-04", "PT-05", "PT-08", "PT-09", "PT-11"]
ALL_PORTS_N = 16  # map sat over 16 ports
SEEDS = list(range(1, 14))


def read_csv(path: Path) -> list[dict]:
    if not path.is_file():
        return []
    with path.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def fnum(x, default=None):
    if x is None or x == "":
        return default
    try:
        return float(x)
    except Exception:
        return default


def percentile_linear(sorted_vals: list[float], p: float) -> float:
    """State interpolation / linear percentile (inclusive)."""
    n = len(sorted_vals)
    if n == 1:
        return sorted_vals[0]
    if n == 0:
        return float("nan")
    # Hyndman-Fan type 7 / numpy default: h = 1 + (n-1)*p
    h = 1.0 + (n - 1) * p
    lo = int(math.floor(h)) - 1
    hi = int(math.ceil(h)) - 1
    lo = max(0, min(n - 1, lo))
    hi = max(0, min(n - 1, hi))
    if lo == hi:
        return sorted_vals[lo]
    w = h - math.floor(h)
    return sorted_vals[lo] * (1 - w) + sorted_vals[hi] * w


def seed_paths(seed: int) -> Path:
    if seed <= 3:
        return ART / f"A0_d360_s{seed}"
    return ART / f"d360-s{seed}"


def unique_routes(seed_dir: Path) -> str | int:
    dep = seed_dir / "probe" / "diag_info_departures.csv"
    if not dep.is_file():
        # also check nested from zip extract
        return "缺"
    rows = read_csv(dep)
    pairs = set()
    for r in rows:
        a = r.get("from_port") or r.get("origin") or r.get("port_id")
        b = r.get("dest") or r.get("dest_port") or r.get("to_port")
        if a and b:
            pairs.add((a, b))
    return len(pairs)


def ms_per_day(seed_dir: Path) -> tuple[str | float, str]:
    timing = seed_dir / "timing.txt"
    summary = seed_dir / "summary.csv"
    cpu = "缺"
    ms = "缺"
    if timing.is_file():
        kv = {}
        for line in timing.read_text(encoding="utf-8", errors="replace").splitlines():
            if "=" in line:
                k, v = line.split("=", 1)
                kv[k.strip()] = v.strip()
        cpu = kv.get("cpu_model", "缺")
        if "duration_s" in kv:
            try:
                ms = float(kv["duration_s"]) * 1000.0 / 360.0
            except Exception:
                pass
    if ms == "缺" and summary.is_file():
        rows = read_csv(summary)
        if rows:
            em = fnum(rows[0].get("elapsed_ms"))
            if em is not None:
                ms = em / 360.0
    return ms, cpu


def compute_seed(seed: int) -> dict:
    d = seed_paths(seed)
    traders = read_csv(d / "trader_summary.csv")
    ports = read_csv(d / "season_ports.csv")
    # sail_count sum across all seasons/ports
    sail_sum = 0.0
    margin_w_num = 0.0
    margin_w_den = 0.0
    for r in traders:
        sc = fnum(r.get("sail_count"), 0.0) or 0.0
        sail_sum += sc
        m = fnum(r.get("avg_daily_margin_li"))
        if m is not None and sc > 0:
            margin_w_num += m * sc
            margin_w_den += sc
    sail_w_margin = (margin_w_num / margin_w_den) if margin_w_den > 0 else "缺"

    # end season = max season_index
    end_si = max((int(float(r["season_index"])) for r in ports if r.get("season_index") not in (None, "")), default=None)
    seasons = sorted({int(float(r["season_index"])) for r in traders if r.get("season_index") not in (None, "")})

    cold = {}
    for pid in COLD:
        end_sats = []
        sail_total = 0.0
        zero_seasons = 0
        for si in seasons:
            sc_rows = [r for r in traders if r.get("port_id") == pid and int(float(r["season_index"])) == si]
            sc = sum(fnum(r.get("sail_count"), 0.0) or 0.0 for r in sc_rows)
            sail_total += sc
            if sc == 0:
                zero_seasons += 1
        end_rows = [r for r in ports if r.get("port_id") == pid and end_si is not None and int(float(r["season_index"])) == end_si]
        # end sat mean: mean of sat_poor/sat_citizen/sat_rich if present, else sat_weighted
        if end_rows:
            er = end_rows[0]
            comps = [fnum(er.get(k)) for k in ("sat_poor", "sat_citizen", "sat_rich")]
            comps = [c for c in comps if c is not None]
            if comps:
                end_sat_mean = sum(comps) / len(comps)
            else:
                end_sat_mean = fnum(er.get("sat_weighted"), "缺")
        else:
            end_sat_mean = "缺"
        cold[pid] = {
            "end_sat_mean": end_sat_mean,
            "sail_sum": sail_total,
            "zero_sail_seasons": zero_seasons,
        }

    # map sat 16 simple + pop-weighted at end season
    end_ports = [r for r in ports if end_si is not None and int(float(r["season_index"])) == end_si]
    sats = []
    pop_w_num = 0.0
    pop_w_den = 0.0
    end_poor = end_cit = end_rich = 0.0
    for r in end_ports:
        sw = fnum(r.get("sat_weighted"))
        poor = fnum(r.get("poor"), 0.0) or 0.0
        cit = fnum(r.get("citizen"), 0.0) or 0.0
        rich = fnum(r.get("rich"), 0.0) or 0.0
        pop = poor + cit + rich
        end_poor += poor
        end_cit += cit
        end_rich += rich
        if sw is not None:
            sats.append(sw)
            pop_w_num += sw * pop
            pop_w_den += pop
    map_sat_simple = (sum(sats) / len(sats)) if sats else "缺"
    map_sat_popw = (pop_w_num / pop_w_den) if pop_w_den > 0 else "缺"

    # end frozen traders sum
    end_frozen = 0.0
    for r in traders:
        if end_si is not None and int(float(r["season_index"])) == end_si:
            end_frozen += fnum(r.get("frozen_traders"), 0.0) or 0.0

    routes = unique_routes(d)
    msday, cpu = ms_per_day(d)

    return {
        "seed": seed,
        "source": str(d.relative_to(ART)) if d.exists() else "缺",
        "sail_count_sum": sail_sum if traders else "缺",
        "sail_weighted_avg_daily_margin_li": sail_w_margin,
        "cold": cold,
        "map_sat_simple_16": map_sat_simple,
        "map_sat_pop_weighted_16": map_sat_popw,
        "end_pop_poor": end_poor if end_ports else "缺",
        "end_pop_citizen": end_cit if end_ports else "缺",
        "end_pop_rich": end_rich if end_ports else "缺",
        "unique_origin_dest_routes": routes,
        "end_frozen_traders": end_frozen if traders else "缺",
        "ms_per_game_day": msday,
        "cpu_model": cpu,
        "end_season_index": end_si if end_si is not None else "缺",
        "n_port_rows_end": len(end_ports),
    }


def ports_by_season_rows() -> list[dict]:
    rows_out = []
    for seed in SEEDS:
        d = seed_paths(seed)
        traders = read_csv(d / "trader_summary.csv")
        ports = read_csv(d / "season_ports.csv")
        if not ports:
            continue
        # index sail by (season, port)
        sail = defaultdict(float)
        for r in traders:
            si = int(float(r["season_index"]))
            sail[(si, r["port_id"])] += fnum(r.get("sail_count"), 0.0) or 0.0
        for r in ports:
            si = int(float(r["season_index"]))
            pid = r["port_id"]
            rows_out.append(
                {
                    "seed": seed,
                    "season_index": si,
                    "port_id": pid,
                    "sail_count": sail.get((si, pid), 0.0),
                    "sat_weighted": r.get("sat_weighted", ""),
                    "poor": r.get("poor", ""),
                    "citizen": r.get("citizen", ""),
                    "rich": r.get("rich", ""),
                    "frozen_traders": "",  # filled below if available
                }
            )
        # attach frozen from traders
        froz = {(int(float(r["season_index"])), r["port_id"]): r.get("frozen_traders", "") for r in traders}
        for row in rows_out:
            if row["seed"] != seed:
                continue
            row["frozen_traders"] = froz.get((row["season_index"], row["port_id"]), "")
    return rows_out


def flatten_metrics(m: dict) -> dict:
    flat = {
        "seed": m["seed"],
        "source": m["source"],
        "sail_count_sum": m["sail_count_sum"],
        "sail_weighted_avg_daily_margin_li": m["sail_weighted_avg_daily_margin_li"],
        "map_sat_simple_16": m["map_sat_simple_16"],
        "map_sat_pop_weighted_16": m["map_sat_pop_weighted_16"],
        "end_pop_poor": m["end_pop_poor"],
        "end_pop_citizen": m["end_pop_citizen"],
        "end_pop_rich": m["end_pop_rich"],
        "unique_origin_dest_routes": m["unique_origin_dest_routes"],
        "end_frozen_traders": m["end_frozen_traders"],
        "ms_per_game_day": m["ms_per_game_day"],
        "cpu_model": m["cpu_model"],
        "end_season_index": m["end_season_index"],
    }
    for pid in COLD:
        c = m["cold"].get(pid, {})
        flat[f"cold_{pid}_end_sat_mean"] = c.get("end_sat_mean", "缺")
        flat[f"cold_{pid}_sail_sum"] = c.get("sail_sum", "缺")
        flat[f"cold_{pid}_zero_sail_seasons"] = c.get("zero_sail_seasons", "缺")
    return flat


def stats_for(values: list[float]) -> dict:
    values = [v for v in values if isinstance(v, (int, float)) and not math.isnan(v)]
    n = len(values)
    if n == 0:
        return {k: "缺" for k in ("n", "min", "max", "mean", "sample_sd", "P10", "P50", "P90", "CV", "range_13", "range_first3", "share_range_first3_of_13")}
    mn = min(values)
    mx = max(values)
    mean = sum(values) / n
    sd = statistics.stdev(values) if n >= 2 else 0.0
    sv = sorted(values)
    p10 = percentile_linear(sv, 0.10)
    p50 = percentile_linear(sv, 0.50)
    p90 = percentile_linear(sv, 0.90)
    cv = (sd / mean) if mean != 0 else ("inf" if sd != 0 else 0.0)
    return {
        "n": n,
        "min": mn,
        "max": mx,
        "mean": mean,
        "sample_sd": sd,
        "P10": p10,
        "P50": p50,
        "P90": p90,
        "CV": cv,
        "range_13": mx - mn,
    }


def main() -> None:
    metrics = [compute_seed(s) for s in SEEDS]
    flats = [flatten_metrics(m) for m in metrics]
    # write n-metrics.csv
    keys = list(flats[0].keys())
    with (OUT / "n-metrics.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=keys)
        w.writeheader()
        for row in flats:
            w.writerow(row)

    # ports by season
    pbs = ports_by_season_rows()
    with (OUT / "n-ports-by-season.csv").open("w", newline="", encoding="utf-8") as f:
        fields = ["seed", "season_index", "port_id", "sail_count", "sat_weighted", "poor", "citizen", "rich", "frozen_traders"]
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for row in pbs:
            w.writerow({k: row.get(k, "") for k in fields})

    # N3 stats for numeric metric columns
    metric_cols = [k for k in keys if k not in ("seed", "source", "cpu_model", "end_season_index")]
    stat_rows = []
    for col in metric_cols:
        vals13 = []
        vals3 = []
        for row in flats:
            v = row[col]
            if v == "缺" or v is None or v == "":
                continue
            try:
                fv = float(v)
            except Exception:
                continue
            vals13.append(fv)
            if int(row["seed"]) <= 3:
                vals3.append(fv)
        st = stats_for(vals13)
        if vals3:
            r3 = max(vals3) - min(vals3)
        else:
            r3 = "缺"
        st["range_first3"] = r3
        if isinstance(st.get("range_13"), (int, float)) and isinstance(r3, (int, float)) and st["range_13"] != 0:
            st["share_range_first3_of_13"] = r3 / st["range_13"]
        elif st.get("range_13") == 0 and r3 == 0:
            st["share_range_first3_of_13"] = 0.0
        else:
            st["share_range_first3_of_13"] = "缺"
        st["metric"] = col
        stat_rows.append(st)

    sfields = ["metric", "n", "min", "max", "mean", "sample_sd", "P10", "P50", "P90", "CV", "range_13", "range_first3", "share_range_first3_of_13"]
    with (OUT / "n-stats.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=sfields)
        w.writeheader()
        for row in stat_rows:
            w.writerow({k: row.get(k, "缺") for k in sfields})
    print("wrote n-metrics.csv n-stats.csv n-ports-by-season.csv")


if __name__ == "__main__":
    main()
