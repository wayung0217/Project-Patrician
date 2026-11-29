#!/usr/bin/env python3
"""17-97 FLEET scorecard SC1–SC9 from standard CSVs + optional y-balances."""
from __future__ import annotations

import argparse
import csv
import json
import re
import statistics
from pathlib import Path

CURVE_W5 = 10.0  # PRM-SYS04-CURVE_W5 spec default; Za_G0_A0 has no override
COLD5 = ("PT-04", "PT-05", "PT-08", "PT-09", "PT-11")
TR_RE = re.compile(r"^ACT-TR-")


def _f(v):
    if v is None or v == "":
        return None
    try:
        return float(v)
    except ValueError:
        return None


def _i(v):
    f = _f(v)
    return None if f is None else int(f)


def read_csv(path: Path) -> list[dict]:
    if not path.is_file():
        return []
    with path.open(encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def load_base_prices(repo: Path) -> dict[str, int]:
    out: dict[str, int] = {}
    gdir = repo / "data" / "goods"
    if not gdir.is_dir():
        return out
    for p in sorted(gdir.glob("GD-*.tres")):
        text = p.read_text(encoding="utf-8")
        m = re.search(r"base_price_li\s*=\s*(\d+)", text)
        if m:
            out[p.stem] = int(m.group(1))
    return out


def y_alive(rows: list[dict], season: int | None) -> str:
    if not rows:
        return "缺"
    if season is None:
        seasons = [_i(r.get("season")) for r in rows if _i(r.get("season")) is not None]
        if not seasons:
            return "缺"
        season = max(seasons)
    n = 0
    hit = False
    for r in rows:
        if _i(r.get("season")) != season:
            continue
        acc = str(r.get("account", ""))
        if not TR_RE.match(acc):
            continue
        hit = True
        cl = _i(r.get("closing"))
        if cl is not None and cl > 0:
            n += 1
    return str(n) if hit else "缺"


def sc_for_cells(cells: list[dict], bases: dict[str, int]) -> dict:
    n = len(cells)
    if n == 0:
        return {
            "n_cells": 0,
            "SC1_zero_stock_share": "缺",
            "SC2_high_band_share": "缺",
            "SC3_surplus_share": "缺",
            "SC4_price_spread": "缺",
        }
    z = sum(1 for r in cells if _i(r.get("stock")) == 0)
    hi = sum(1 for r in cells if _i(r.get("band")) in (3, 4))
    sur = 0
    sur_n = 0
    by_g: dict[str, list[float]] = {}
    for r in cells:
        w = _f(r.get("stock_weeks"))
        if w is not None:
            sur_n += 1
            if w >= CURVE_W5:
                sur += 1
        gid = str(r.get("good_id", ""))
        mid = _f(r.get("mid_li"))
        bp = bases.get(gid)
        if mid is not None and bp and bp > 0:
            by_g.setdefault(gid, []).append(mid / float(bp))
    spreads = []
    for gid, xs in by_g.items():
        if not xs:
            continue
        spreads.append(max(xs) - min(xs))
    sc4 = statistics.fmean(spreads) if spreads else "缺"
    return {
        "n_cells": n,
        "SC1_zero_stock_share": z / n,
        "SC2_high_band_share": hi / n,
        "SC3_surplus_share": (sur / sur_n) if sur_n else "缺",
        "SC4_price_spread": sc4,
        "SC3_curve_w5": CURVE_W5,
        "SC4_n_goods": len(spreads),
    }


def sc_sails(trader: list[dict]) -> dict:
    if not trader:
        return {
            "SC5_ports_with_sails": "缺",
            "SC5_cold5_sails": "缺",
            "SC5_total_sails": "缺",
            "SC6_frozen_sum": "缺",
        }
    ports = {}
    cold = 0.0
    total = 0.0
    frozen = 0.0
    for r in trader:
        pid = str(r.get("port_id", ""))
        s = _f(r.get("sail_count")) or 0.0
        ports[pid] = ports.get(pid, 0.0) + s
        total += s
        if pid in COLD5:
            cold += s
        fr = _f(r.get("frozen_traders"))
        if fr is not None:
            frozen += fr
    with_sails = sum(1 for v in ports.values() if v >= 1)
    return {
        "SC5_ports_with_sails": with_sails,
        "SC5_cold5_sails": cold,
        "SC5_total_sails": total,
        "SC6_frozen_sum": frozen,
    }


def sc_ports(ports: list[dict]) -> dict:
    if not ports:
        return {
            "SC7_map_sat": "缺",
            "SC7_end_pop_poor": "缺",
            "SC7_end_pop_citizen": "缺",
            "SC7_end_pop_rich": "缺",
        }
    sats = [_f(r.get("sat_weighted")) for r in ports]
    sats = [x for x in sats if x is not None]
    poor = sum((_f(r.get("poor")) or 0) for r in ports)
    cit = sum((_f(r.get("citizen")) or 0) for r in ports)
    rich = sum((_f(r.get("rich")) or 0) for r in ports)
    return {
        "SC7_map_sat": statistics.fmean(sats) if sats else "缺",
        "SC7_end_pop_poor": poor,
        "SC7_end_pop_citizen": cit,
        "SC7_end_pop_rich": rich,
        "SC7_n_ports": len(ports),
    }


def elapsed_ms(summary: list[dict]) -> str:
    if not summary:
        return "缺"
    v = _i(summary[0].get("elapsed_ms"))
    return "缺" if v is None else str(v)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", required=True, help="job out dir with CSVs")
    ap.add_argument("--repo", default=".")
    ap.add_argument("--out", required=True)
    ap.add_argument("--arm", default="")
    ap.add_argument("--days", type=int, default=0)
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--cpu", default="")
    args = ap.parse_args()
    d = Path(args.dir)
    repo = Path(args.repo)
    bases = load_base_prices(repo)
    cells = read_csv(d / "season_cells.csv")
    ports = read_csv(d / "season_ports.csv")
    trader = read_csv(d / "trader_summary.csv")
    summary = read_csv(d / "summary.csv")
    yb = read_csv(d / "probe" / "y-balances.csv")
    ems = elapsed_ms(summary)
    s_per_day = "缺"
    if ems != "缺" and args.days > 0:
        s_per_day = (float(ems) / 1000.0) / float(args.days)

    seasons = sorted(
        {
            _i(r.get("season_index"))
            for r in (cells + ports + trader)
            if _i(r.get("season_index")) is not None
        }
    )
    rows = []
    meta = {
        "arm": args.arm,
        "seed": args.seed,
        "days": args.days,
        "cpu_model": args.cpu,
        "SC3_curve_w5": CURVE_W5,
        "SC9_unmet": "缺",
        "SC9_unmet_def": "sampler._unmet_season from DemandModel.demand_unmet; not in standard CSVs",
        "SC6_frozen_unit": "待定義",
        "elapsed_ms": ems,
        "SC8_s_per_day": s_per_day,
        "n_base_prices": len(bases),
    }

    def pack(label, csub, psub, tsub, season_for_alive):
        rec = {"row": label, **meta}
        rec.update(sc_for_cells(csub, bases))
        rec.update(sc_sails(tsub))
        rec.update(sc_ports(psub))
        rec["SC6_trader_alive"] = y_alive(yb, season_for_alive)
        rec["SC9_unmet"] = "缺"
        return rec

    for si in seasons:
        rows.append(
            pack(
                str(si),
                [r for r in cells if _i(r.get("season_index")) == si],
                [r for r in ports if _i(r.get("season_index")) == si],
                [r for r in trader if _i(r.get("season_index")) == si],
                si,
            )
        )
    last = seasons[-1] if seasons else None
    rows.append(pack("ALL", cells, ports, trader, last))

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    if not rows:
        out.write_text("row\n缺\n", encoding="utf-8")
        print("wrote empty", out)
        return 0
    keys = list(rows[0].keys())
    with out.open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=keys)
        w.writeheader()
        for r in rows:
            w.writerow(r)
    (out.with_suffix(".meta.json")).write_text(
        json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    print("wrote", out, "rows", len(rows))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
