#!/usr/bin/env python3
"""17-97 LINER scorecard SC1–SC9 from standard sim CSVs (+ optional Y probe). Facts only."""
from __future__ import annotations

import argparse
import csv
import math
import statistics
from pathlib import Path


COLD5 = ("PT-04", "PT-05", "PT-08", "PT-09", "PT-11")
CURVE_W5_NOTE = "缺"  # not in params.json / Za overrides; SC3 uses literal threshold 10


def _read_csv(path: Path) -> list[dict]:
    if not path.is_file():
        return []
    with path.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def _load_base_prices(repo: Path) -> dict[str, float]:
    goods = repo / "docs" / "spec" / "goods.csv"
    out: dict[str, float] = {}
    if not goods.is_file():
        return out
    # BOM-tolerant header (docs/spec/goods.csv may start with \ufeff)
    text = goods.read_text(encoding="utf-8-sig")
    rows = list(csv.DictReader(text.splitlines()))
    for r in rows:
        gid = (r.get("good_id") or "").strip()
        try:
            out[gid] = float(r.get("base_price_li") or "nan")
        except ValueError:
            continue
    return out


def _f(row: dict, key: str, default: float = float("nan")) -> float:
    v = row.get(key, "")
    if v is None or v == "":
        return default
    try:
        return float(v)
    except ValueError:
        return default


def _i(row: dict, key: str, default: int = 0) -> int:
    v = row.get(key, "")
    if v is None or v == "":
        return default
    try:
        return int(float(v))
    except ValueError:
        return default


def score_season(
    season: int,
    cells: list[dict],
    ports: list[dict],
    traders: list[dict],
    summary: dict,
    balances: list[dict],
    days: int,
    cpu: str,
    base_prices: dict[str, float],
) -> dict:
    scells = [r for r in cells if _i(r, "season_index", -1) == season]
    sports = [r for r in ports if _i(r, "season_index", -1) == season]
    straders = [r for r in traders if _i(r, "season_index", -1) == season]

    n_cells = len(scells)
    zero_stock = sum(1 for r in scells if _i(r, "stock", 1) == 0)
    high_band = sum(1 for r in scells if _i(r, "band", -1) in (3, 4))
    surplus = sum(1 for r in scells if _f(r, "stock_weeks") >= 10.0)

    by_good: dict[str, list[float]] = {}
    for r in scells:
        g = r.get("good_id") or ""
        mid = _f(r, "mid_li")
        base = base_prices.get(g, float("nan"))
        if not g or math.isnan(mid) or math.isnan(base) or base == 0:
            continue
        by_good.setdefault(g, []).append(mid / base)
    spreads = [max(ratios) - min(ratios) for ratios in by_good.values() if ratios]
    price_spread = sum(spreads) / len(spreads) if spreads else float("nan")

    # SC5: sail_count lives on trader_summary.csv (not season_ports).
    total_sails = sum(_i(r, "sail_count") for r in straders)
    ports_with_sails = sum(1 for r in straders if _i(r, "sail_count") >= 1)
    cold5 = sum(_i(r, "sail_count") for r in straders if r.get("port_id") in COLD5)

    frozen_sum = sum(_i(r, "frozen_traders") for r in straders)

    bal_s = [r for r in balances if _i(r, "season", -999) == season]
    if not bal_s:
        bal_s = [r for r in balances if _i(r, "season_index", -999) == season]
    alive: int | str = "缺"
    if bal_s:
        alive = sum(
            1
            for r in bal_s
            if str(r.get("account", "")).startswith("ACT-TR-") and _i(r, "closing", 0) > 0
        )

    sats = [_f(r, "sat_weighted") for r in sports if not math.isnan(_f(r, "sat_weighted"))]
    map_sat = sum(sats) / len(sats) if sats else float("nan")

    poor = sum(_i(r, "poor") for r in sports)
    citizen = sum(_i(r, "citizen") for r in sports)
    rich = sum(_i(r, "rich") for r in sports)
    has_pop = any(k in (sports[0] if sports else {}) for k in ("poor", "citizen", "rich"))

    elapsed = _f(summary, "elapsed_ms")
    s_per_day = elapsed / 1000.0 / days if days > 0 and not math.isnan(elapsed) else float("nan")

    # SC9: season_ports unmet_*_top3 are string tops — numeric unmet 缺 unless cell column exists
    unmet: float | str = "缺"
    unmet_keys = [k for r in scells for k in r.keys() if "unmet" in (k or "").lower()]
    if unmet_keys:
        unmet = 0.0
        for r in scells:
            for k in r.keys():
                if "unmet" in (k or "").lower():
                    v = _f(r, k)
                    if not math.isnan(v):
                        unmet += v

    return {
        "season": season,
        "scope": "season",
        "SC1_zero_stock_share": (zero_stock / n_cells) if n_cells else float("nan"),
        "SC2_high_band_share": (high_band / n_cells) if n_cells else float("nan"),
        "SC3_surplus_share": (surplus / n_cells) if n_cells else float("nan"),
        "SC3_CURVE_W5": CURVE_W5_NOTE,
        "SC3_threshold": 10,
        "SC4_price_spread": price_spread,
        "SC5_ports_with_sails": ports_with_sails,
        "SC5_cold5_sails": cold5,
        "SC5_total_sails": total_sails,
        "SC6_trader_alive": alive,
        "SC6_frozen_sum": frozen_sum,
        "SC6_frozen_sum_unit": "sum_trader_summary_frozen_traders_待定義",
        "SC7_map_sat": map_sat,
        "SC7_end_pop_poor": poor if has_pop else "缺",
        "SC7_end_pop_citizen": citizen if has_pop else "缺",
        "SC7_end_pop_rich": rich if has_pop else "缺",
        "SC8_s_per_day": s_per_day,
        "SC8_cpu": cpu,
        "SC9_unmet": unmet,
        "n_cells": n_cells,
    }


def score_run(out_dir: Path, days: int, cpu: str, repo: Path) -> list[dict]:
    cells = _read_csv(out_dir / "season_cells.csv")
    ports = _read_csv(out_dir / "season_ports.csv")
    traders = _read_csv(out_dir / "trader_summary.csv")
    summaries = _read_csv(out_dir / "summary.csv")
    summary = summaries[0] if summaries else {}
    balances = _read_csv(out_dir / "probe" / "y-balances.csv")
    base_prices = _load_base_prices(repo)
    seasons = sorted({_i(r, "season_index") for r in ports} | {_i(r, "season_index") for r in cells})
    seasons = [s for s in seasons if s >= 0]
    rows = [
        score_season(s, cells, ports, traders, summary, balances, days, cpu, base_prices)
        for s in seasons
    ]
    if rows:
        last = dict(rows[-1])
        last["season"] = -1
        last["scope"] = "full"
        last["SC5_total_sails"] = sum(_i(r, "sail_count") for r in traders)
        last["SC5_cold5_sails"] = sum(
            _i(r, "sail_count") for r in traders if r.get("port_id") in COLD5
        )
        last["SC5_ports_with_sails"] = len(
            {r.get("port_id") for r in traders if _i(r, "sail_count") >= 1}
        )
        rows.append(last)
    return rows


def write_scorecard(rows: list[dict], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if not rows:
        path.write_text("缺\n", encoding="utf-8")
        return
    keys = list(rows[0].keys())
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=keys)
        w.writeheader()
        for r in rows:
            w.writerow(r)


def paired(arm_rows: list[dict], base_rows: list[dict]) -> list[dict]:
    bmap = {(int(float(r["season"])), r["scope"]): r for r in base_rows if "season" in r}
    out = []
    skip = {
        "season",
        "scope",
        "SC3_CURVE_W5",
        "SC3_threshold",
        "SC6_frozen_sum_unit",
        "SC8_cpu",
        "n_cells",
    }
    for a in arm_rows:
        key = (int(a["season"]), a["scope"])
        b = bmap.get(key)
        row: dict = {"season": a["season"], "scope": a["scope"]}
        if b is None:
            row["base"] = "缺"
            out.append(row)
            continue
        row["base"] = "ok"
        for k, v in a.items():
            if k in skip or k in row:
                continue
            if isinstance(v, str) or isinstance(b.get(k), str):
                row[k] = "缺"
                continue
            try:
                row[k] = float(v) - float(b[k])
            except (TypeError, ValueError):
                row[k] = "缺"
        out.append(row)
    return out


def paired_seed_stats(paired_by_seed: dict[int, list[dict]]) -> list[dict]:
    """Cross-seed mean/stdev/min/max/same_sign_n for full-scope numeric deltas."""
    metrics: dict[str, list[float]] = {}
    for _seed, rows in paired_by_seed.items():
        full = next((r for r in rows if r.get("scope") == "full"), None)
        if not full or full.get("base") == "缺":
            continue
        for k, v in full.items():
            if k in ("season", "scope", "base") or isinstance(v, str):
                continue
            try:
                metrics.setdefault(k, []).append(float(v))
            except (TypeError, ValueError):
                continue
    out = []
    for k, vals in sorted(metrics.items()):
        if not vals:
            continue
        same = sum(1 for x in vals if (x > 0 and vals[0] > 0) or (x < 0 and vals[0] < 0) or x == 0)
        # same_sign vs majority sign
        pos = sum(1 for x in vals if x > 0)
        neg = sum(1 for x in vals if x < 0)
        majority = 1 if pos >= neg else -1
        same_n = sum(1 for x in vals if (x > 0 and majority > 0) or (x < 0 and majority < 0) or x == 0)
        out.append(
            {
                "metric": k,
                "n_seeds": len(vals),
                "mean": statistics.fmean(vals),
                "stdev": statistics.stdev(vals) if len(vals) > 1 else 0.0,
                "min": min(vals),
                "max": max(vals),
                "same_sign_n": same_n,
            }
        )
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--days", type=int, required=True)
    ap.add_argument("--cpu", default="")
    ap.add_argument("--scorecard", required=True)
    ap.add_argument("--repo", default=".")
    ap.add_argument("--base-scorecard", default="")
    ap.add_argument("--paired", default="")
    args = ap.parse_args()
    rows = score_run(Path(args.out_dir), args.days, args.cpu, Path(args.repo))
    write_scorecard(rows, Path(args.scorecard))
    if args.base_scorecard and args.paired:
        base = _read_csv(Path(args.base_scorecard))
        for r in base:
            if "season" in r and r["season"] != "":
                r["season"] = int(float(r["season"]))
        write_scorecard(paired(rows, base), Path(args.paired))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
