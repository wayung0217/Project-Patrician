#!/usr/bin/env python3
"""17-97 BASE scorecard SC1-SC9. Facts only. Missing=缺."""
from __future__ import annotations

import csv
import hashlib
from collections import defaultdict
from pathlib import Path

COLD5 = ["PT-04", "PT-05", "PT-08", "PT-09", "PT-11"]
# SC3: stock_weeks >= 10. PRM-SYS04-CURVE_W5 key absent from data/params/params.json.
# price_curve.tres last weeks breakpoint = 10; spec default = 10.
W5 = 10.0
UNMET_DEF = (
    "SimSampler._unmet_season accumulates DemandModel.demand_unmet shortfall "
    "per (port,good) within a season; season_ports exports unmet_{poor,citizen,rich}_top3 "
    "as top-3 goods (sat_weight>0 for class) by that shortfall as 'GD:amt|...'. "
    "Full unmet map is not in CSV."
)


def sha256(p: Path):
    h = hashlib.sha256()
    h.update(p.read_bytes())
    return h.hexdigest(), p.stat().st_size


def load_goods(path: Path) -> dict[str, int]:
    out = {}
    with path.open(encoding="utf-8-sig", newline="") as f:
        for row in csv.DictReader(f):
            gid = row.get("good_id") or row.get("\ufeffgood_id")
            out[gid] = int(row["base_price_li"])
    return out


def read_csv(p: Path):
    if not p.is_file():
        return None
    with p.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def fnum(s, default=None):
    if s is None or str(s).strip() == "":
        return default
    try:
        return float(s)
    except Exception:
        return default


def inum(s, default=None):
    v = fnum(s, default)
    if v is None:
        return default
    return int(v)


def cell_metrics(subset, goods: dict[str, int]):
    if subset is None:
        return {
            "zero_stock_share": "缺",
            "high_band_share": "缺",
            "surplus_share": "缺",
            "price_spread": "缺",
            "n_cells": "缺",
        }
    n = len(subset)
    if n == 0:
        return {
            "zero_stock_share": "缺",
            "high_band_share": "缺",
            "surplus_share": "缺",
            "price_spread": "缺",
            "n_cells": 0,
        }
    z = sum(1 for r in subset if inum(r.get("stock"), 0) == 0)
    hi = sum(1 for r in subset if inum(r.get("band"), -1) in (3, 4))
    sur = 0
    for r in subset:
        w = fnum(r.get("stock_weeks"))
        if w is not None and w >= W5:
            sur += 1
    by_good = defaultdict(list)
    for r in subset:
        gid = r.get("good_id")
        mid = fnum(r.get("mid_li"))
        bp = goods.get(gid)
        if mid is None or not bp or bp <= 0:
            continue
        by_good[gid].append(mid / float(bp))
    spreads = [max(vals) - min(vals) for vals in by_good.values() if vals]
    ps = (sum(spreads) / len(spreads)) if spreads else "缺"
    return {
        "zero_stock_share": z / n,
        "high_band_share": hi / n,
        "surplus_share": sur / n,
        "price_spread": ps,
        "n_cells": n,
    }


def sail_metrics(trows):
    if trows is None:
        return {
            "ports_with_sails": "缺",
            "cold5_sails": "缺",
            "total_sails": "缺",
            "frozen_sum": "缺",
        }
    by_port = defaultdict(int)
    cold = 0
    total = 0
    frozen = 0
    for r in trows:
        s = inum(r.get("sail_count"), 0)
        total += s
        by_port[r.get("port_id")] += s
        if r.get("port_id") in COLD5:
            cold += s
        frozen += inum(r.get("frozen_traders"), 0)
    pws = sum(1 for _p, s in by_port.items() if s >= 1)
    return {
        "ports_with_sails": pws,
        "cold5_sails": cold,
        "total_sails": total,
        "frozen_sum": frozen,
    }


def pop_metrics(prows, last_only=False):
    if prows is None:
        return {
            "map_sat": "缺",
            "end_pop_poor": "缺",
            "end_pop_citizen": "缺",
            "end_pop_rich": "缺",
        }
    rows = prows
    if last_only and rows:
        mx = max(int(r["season_index"]) for r in rows)
        rows = [r for r in rows if int(r["season_index"]) == mx]
    if not rows:
        return {
            "map_sat": "缺",
            "end_pop_poor": "缺",
            "end_pop_citizen": "缺",
            "end_pop_rich": "缺",
        }
    sats = [fnum(r.get("sat_weighted"), 0.0) for r in rows]
    nports = len(rows)
    return {
        "map_sat": sum(sats) / nports,
        "end_pop_poor": sum(inum(r.get("poor"), 0) for r in rows),
        "end_pop_citizen": sum(inum(r.get("citizen"), 0) for r in rows),
        "end_pop_rich": sum(inum(r.get("rich"), 0) for r in rows),
    }


def parse_top3(s: str):
    if not s:
        return [], 0
    items = []
    tot = 0
    for part in s.split("|"):
        if ":" not in part:
            continue
        _g, a = part.rsplit(":", 1)
        try:
            amt = int(a)
        except Exception:
            continue
        items.append(amt)
        tot += amt
    return items, tot


def unmet_metrics(prows):
    if prows is None:
        return {
            "unmet_poor_top3_n": "缺",
            "unmet_citizen_top3_n": "缺",
            "unmet_rich_top3_n": "缺",
            "unmet_top3_shortfall_sum": "缺",
        }
    np = nc = nr = 0
    sm = 0
    for r in prows:
        _, a = parse_top3(r.get("unmet_poor_top3") or "")
        _, b = parse_top3(r.get("unmet_citizen_top3") or "")
        _, c = parse_top3(r.get("unmet_rich_top3") or "")
        if r.get("unmet_poor_top3"):
            np += 1
        if r.get("unmet_citizen_top3"):
            nc += 1
        if r.get("unmet_rich_top3"):
            nr += 1
        sm += a + b + c
    return {
        "unmet_poor_top3_n": np,
        "unmet_citizen_top3_n": nc,
        "unmet_rich_top3_n": nr,
        "unmet_top3_shortfall_sum": sm,
    }


def trader_alive(yrows, season=None):
    if yrows is None:
        return "缺"
    rows = yrows
    if season is not None:
        rows = [r for r in rows if str(r.get("season")) == str(season)]
        if not rows:
            return "缺"
    elif rows:
        mx = max(int(r["season"]) for r in rows if str(r.get("season")).isdigit())
        rows = [r for r in rows if str(r.get("season")) == str(mx)]
    n = 0
    for r in rows:
        acc = r.get("account", "")
        if acc.startswith("ACT-TR-") and inum(r.get("closing"), 0) > 0:
            n += 1
    return n


def score_dir(d: Path, arm: str, seed: int, days: int, goods: dict[str, int]):
    cells = read_csv(d / "season_cells.csv")
    ports = read_csv(d / "season_ports.csv")
    traders = read_csv(d / "trader_summary.csv")
    summary = read_csv(d / "summary.csv")
    timing = (d / "timing.txt").read_text(encoding="utf-8") if (d / "timing.txt").is_file() else ""
    ybal_p = d / "probe" / "y-balances.csv"
    ybal = read_csv(ybal_p)

    elapsed_ms = "缺"
    cpu = "缺"
    if summary:
        elapsed_ms = summary[0].get("elapsed_ms", "") or "缺"
    for line in timing.splitlines():
        if line.startswith("cpu_model="):
            cpu = line.split("=", 1)[1]
        if line.startswith("duration_s=") and elapsed_ms == "缺":
            elapsed_ms = str(int(line.split("=", 1)[1]) * 1000)

    seasons = sorted(
        {int(r["season_index"]) for r in (ports or [])}
        | {int(r["season_index"]) for r in (traders or [])}
        | {int(r["season_index"]) for r in (cells or [])}
    )

    def s_per_day():
        if elapsed_ms == "缺":
            return "缺"
        try:
            return float(elapsed_ms) / float(days)
        except Exception:
            return "缺"

    rows_out = []

    def pack(scope, cm, sm, pm, um, alive, spd, el, cpu_v):
        rec = {
            "arm": arm,
            "seed": seed,
            "days": days,
            "scope": scope,
            **cm,
            "ports_with_sails": sm.get("ports_with_sails", "缺"),
            "cold5_sails": sm.get("cold5_sails", "缺"),
            "total_sails": sm.get("total_sails", "缺"),
            "trader_alive": alive,
            "frozen_sum": sm.get("frozen_sum", "缺"),
            **pm,
            "s_per_day": spd,
            "elapsed_ms": el,
            "cpu_model": cpu_v,
            **um,
            "prm_sys04_curve_w5": "缺_key;threshold=10",
            "unmet_def": UNMET_DEF,
        }
        rows_out.append(rec)

    for si in seasons:
        csub = [r for r in cells if int(r["season_index"]) == si] if cells is not None else None
        tsub = [r for r in traders if int(r["season_index"]) == si] if traders is not None else None
        psub = [r for r in ports if int(r["season_index"]) == si] if ports is not None else None
        pack(
            f"season_{si}",
            cell_metrics(csub, goods),
            sail_metrics(tsub),
            pop_metrics(psub, last_only=False),
            unmet_metrics(psub),
            trader_alive(ybal, season=si),
            "缺",
            "缺",
            "缺",
        )
    pack(
        "all",
        cell_metrics(cells, goods),
        sail_metrics(traders),
        pop_metrics(ports, last_only=True),
        unmet_metrics(ports),
        trader_alive(ybal, season=None),
        s_per_day(),
        elapsed_ms,
        cpu,
    )
    return rows_out


FIELDS = [
    "arm",
    "seed",
    "days",
    "scope",
    "zero_stock_share",
    "high_band_share",
    "surplus_share",
    "price_spread",
    "n_cells",
    "ports_with_sails",
    "cold5_sails",
    "total_sails",
    "trader_alive",
    "frozen_sum",
    "map_sat",
    "end_pop_poor",
    "end_pop_citizen",
    "end_pop_rich",
    "s_per_day",
    "elapsed_ms",
    "cpu_model",
    "unmet_poor_top3_n",
    "unmet_citizen_top3_n",
    "unmet_rich_top3_n",
    "unmet_top3_shortfall_sum",
    "prm_sys04_curve_w5",
    "unmet_def",
]


def write_csv(path: Path, rows: list[dict]):
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=FIELDS)
        w.writeheader()
        for r in rows:
            w.writerow({k: r.get(k, "") for k in FIELDS})
