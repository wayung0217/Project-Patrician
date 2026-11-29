#!/usr/bin/env python3
"""17-97 INFO scorecard SC1–SC9 from standard CSVs + optional y-balances."""
from __future__ import annotations

import argparse
import csv
import statistics
from collections import defaultdict
from pathlib import Path

COLD5 = ("PT-04", "PT-05", "PT-08", "PT-09", "PT-11")
CURVE_W5 = 10.0
BASE_PRICE = {
    "GD-001": 1000, "GD-002": 1200, "GD-003": 800, "GD-004": 600,
    "GD-005": 1500, "GD-006": 1100, "GD-007": 3000, "GD-008": 4000,
    "GD-009": 5000, "GD-010": 6000, "GD-011": 8000, "GD-012": 60000,
    "GD-013": 2000, "GD-014": 2000, "GD-015": 2300, "GD-016": 2500,
    "GD-017": 3000, "GD-018": 3500, "GD-019": 4000, "GD-020": 7000,
    "GD-021": 10500, "GD-022": 12000, "GD-023": 15000, "GD-024": 20000,
    "GD-025": 120000, "GD-026": 30000, "GD-027": 45000, "GD-028": 220000,
}


def _f(v: str):
    s = (v or "").strip()
    if s == "":
        return None
    try:
        return float(s)
    except ValueError:
        return None


def _i(v: str) -> int:
    s = (v or "").strip()
    if s == "":
        return 0
    return int(float(s))


def parse_top3_qty(s: str) -> int:
    if not s:
        return 0
    tot = 0
    for part in s.split("|"):
        if ":" not in part:
            continue
        try:
            tot += int(part.split(":", 1)[1])
        except ValueError:
            continue
    return tot


def load_csv(path: Path) -> list[dict]:
    if not path.is_file():
        return []
    with path.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def season_rows(cells, ports, traders):
    seasons = set()
    for r in cells + ports + traders:
        if "season_index" in r and r["season_index"] != "":
            seasons.add(int(r["season_index"]))
    return sorted(seasons)


def sc_for_season(si, cells, ports, traders, balances, elapsed_ms, days, cpu) -> dict:
    csub = [r for r in cells if _i(r.get("season_index", "")) == si] if si != "all" else list(cells)
    psub = [r for r in ports if _i(r.get("season_index", "")) == si] if si != "all" else list(ports)
    tsub = [r for r in traders if _i(r.get("season_index", "")) == si] if si != "all" else list(traders)
    n = len(csub)
    z = sum(1 for r in csub if _i(r.get("stock", "0")) == 0)
    hi = sum(1 for r in csub if _i(r.get("band", "-1")) in (3, 4))
    weeks_vals = []
    surplus = 0
    for r in csub:
        w = _f(r.get("stock_weeks", ""))
        if w is None:
            continue
        weeks_vals.append(w)
        if w >= CURVE_W5:
            surplus += 1
    # SC4
    by_g: dict[str, list[float]] = defaultdict(list)
    for r in csub:
        g = r.get("good_id", "")
        mid = _f(r.get("mid_li", ""))
        bp = BASE_PRICE.get(g)
        if mid is None or not bp:
            continue
        by_g[g].append(mid / float(bp))
    spreads = []
    for g, xs in by_g.items():
        if xs:
            spreads.append(max(xs) - min(xs))
    price_spread = statistics.mean(spreads) if spreads else None
    # SC5 — last season only for "all" uses all seasons summed
    sails_by_port: dict[str, int] = defaultdict(int)
    frozen_sum = 0
    for r in tsub:
        pid = r.get("port_id", "")
        sails_by_port[pid] += _i(r.get("sail_count", "0"))
        frozen_sum += _i(r.get("frozen_traders", "0"))
    ports_with = sum(1 for v in sails_by_port.values() if v >= 1)
    cold5 = sum(sails_by_port.get(p, 0) for p in COLD5)
    total_sails = sum(sails_by_port.values())
    # SC6 trader_alive from y-balances closing>0 ACT-TR-*
    alive = "缺"
    if balances:
        if si == "all":
            max_s = max(_i(r.get("season", "0")) for r in balances)
            bsub = [r for r in balances if _i(r.get("season", "0")) == max_s]
        else:
            bsub = [r for r in balances if _i(r.get("season", "0")) == si]
        n_alive = 0
        saw = False
        for r in bsub:
            acct = r.get("account", "")
            if not acct.startswith("ACT-TR-"):
                continue
            saw = True
            if _f(r.get("closing", "0")) not in (None, 0.0) and _f(r.get("closing", "0")) > 0:
                n_alive += 1
        if saw:
            alive = str(n_alive)
    # SC7 — for all: last season ports
    if si == "all" and ports:
        last = max(_i(r.get("season_index", "0")) for r in ports)
        p_end = [r for r in ports if _i(r.get("season_index", "0")) == last]
    else:
        p_end = psub
    sats = [_f(r.get("sat_weighted", "")) for r in p_end]
    sats = [x for x in sats if x is not None]
    map_sat = statistics.mean(sats) if sats else None
    poor = sum(_i(r.get("poor", "0")) for r in p_end)
    cit = sum(_i(r.get("citizen", "0")) for r in p_end)
    rich = sum(_i(r.get("rich", "0")) for r in p_end)
    s_per_day = None
    if elapsed_ms is not None and days:
        s_per_day = (elapsed_ms / 1000.0) / float(days)
    unmet_qty = 0
    unmet_p = []
    unmet_c = []
    unmet_r = []
    for r in p_end:
        unmet_p.append(r.get("unmet_poor_top3", ""))
        unmet_c.append(r.get("unmet_citizen_top3", ""))
        unmet_r.append(r.get("unmet_rich_top3", ""))
        unmet_qty += parse_top3_qty(r.get("unmet_poor_top3", ""))
        unmet_qty += parse_top3_qty(r.get("unmet_citizen_top3", ""))
        unmet_qty += parse_top3_qty(r.get("unmet_rich_top3", ""))
    return {
        "season": si,
        "n_cell_rows": n,
        "SC1_zero_stock_share": (z / n) if n else "",
        "SC2_high_band_share": (hi / n) if n else "",
        "SC3_surplus_share": (surplus / len(weeks_vals)) if weeks_vals else "",
        "SC3_curve_w5": CURVE_W5,
        "SC4_price_spread": price_spread if price_spread is not None else "",
        "SC5_ports_with_sails": ports_with,
        "SC5_cold5_sails": cold5,
        "SC5_total_sails": total_sails,
        "SC6_trader_alive": alive,
        "SC6_frozen_sum": frozen_sum,
        "SC6_frozen_unit": "待定義:sum trader_summary.frozen_traders",
        "SC7_map_sat": map_sat if map_sat is not None else "",
        "SC7_end_poor": poor,
        "SC7_end_citizen": cit,
        "SC7_end_rich": rich,
        "SC8_s_per_day": s_per_day if s_per_day is not None else "",
        "SC8_cpu": cpu or "",
        "SC9_unmet_top3_qty_sum": unmet_qty,
        "SC9_unmet_def": "sampler DemandModel.demand_unmet top3 per class; full total 缺",
    }


def elapsed_from_summary(summary: list[dict]):
    if not summary:
        return None
    return _f(summary[0].get("elapsed_ms", ""))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", required=True)
    ap.add_argument("--arm", default="")
    ap.add_argument("--seed", default="")
    ap.add_argument("--days", type=int, default=0)
    ap.add_argument("--cpu", default="")
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    d = Path(args.dir)
    cells = load_csv(d / "season_cells.csv")
    ports = load_csv(d / "season_ports.csv")
    traders = load_csv(d / "trader_summary.csv")
    summary = load_csv(d / "summary.csv")
    balances = load_csv(d / "probe" / "y-balances.csv")
    elapsed = elapsed_from_summary(summary)
    days = args.days
    if not days:
        # infer: max season_index + 1 * 90 if cells else 0
        if ports:
            days = (max(_i(r.get("season_index", "0")) for r in ports) + 1) * 90
    seasons = season_rows(cells, ports, traders)
    rows = []
    for si in seasons:
        rec = sc_for_season(si, cells, ports, traders, balances, elapsed, days, args.cpu)
        rec["arm"] = args.arm
        rec["seed"] = args.seed
        rec["days"] = days
        rec["elapsed_ms"] = elapsed if elapsed is not None else ""
        rows.append(rec)
    rec_all = sc_for_season("all", cells, ports, traders, balances, elapsed, days, args.cpu)
    rec_all["arm"] = args.arm
    rec_all["seed"] = args.seed
    rec_all["days"] = days
    rec_all["elapsed_ms"] = elapsed if elapsed is not None else ""
    rows.append(rec_all)
    outp = Path(args.out)
    outp.parent.mkdir(parents=True, exist_ok=True)
    if not rows:
        outp.write_text("缺\n", encoding="utf-8")
        print("scorecard empty", d)
        return 0
    cols = list(rows[0].keys())
    with outp.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        w.writerows(rows)
    print("wrote", outp, "rows", len(rows))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
