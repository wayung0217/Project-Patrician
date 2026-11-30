#!/usr/bin/env python3
"""B-10 recompute for overnight-17-101-W from overnight-17-101-P probe CSVs. Facts only."""
from __future__ import annotations

import csv
import io
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path
from statistics import mean

P = Path(
    sys.argv[1]
    if len(sys.argv) > 1
    else "/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-P"
)
OUT = Path(
    sys.argv[2]
    if len(sys.argv) > 2
    else "/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-W"
)
BATCH = sys.argv[3] if len(sys.argv) > 3 else "360"
ART = P / "artifacts"
RUNS_360 = [
    ("p-TF-A-d360-s1", "TF", "A", 1, 360),
    ("p-TF-C-d360-s1", "TF", "C", 1, 360),
    ("p-INT-d360-s1", "INT", "0", 1, 360),
    ("p-INT-d360-s2", "INT", "0", 2, 360),
    ("p-INT-d360-s3", "INT", "0", 3, 360),
]
RUNS_1800 = [
    ("p-TF-C-d1800-s1", "TF", "C", 1, 1800),
    ("p-INT-d1800-s1", "INT", "0", 1, 1800),
]
if BATCH in ("1800", "-2", "2"):
    RUNS = RUNS_1800
    SUFFIX = "-2"
else:
    RUNS = RUNS_360
    SUFFIX = ""
IDLE_COLS = [
    "idle_无掛單",
    "idle_掛單皆額滿",
    "idle_本港無可出口貨",
    "idle_量<1",
    "idle_吃水或進港不可",
    "idle_可交易不可",
    "idle_探訪上限",
    "idle_其他",
]
AGE_BINS = ["0-7", "8-14", "15-28", "29-56", ">56", "缺"]


def read_csv(path: Path):
    lines = path.read_text(encoding="utf-8").splitlines()
    # S9d: first line may be filename (p-cash.csv) even for root *-2 aliases
    if lines and (lines[0].strip() == path.name or lines[0].strip().endswith(".csv") and "," not in lines[0]):
        lines = lines[1:]
    return list(csv.DictReader(io.StringIO("\n".join(lines) + "\n")))


def age_bin(raw: str) -> str:
    if raw is None or str(raw).strip() == "":
        return "缺"
    a = int(float(raw))
    if a <= 7:
        return "0-7"
    if a <= 14:
        return "8-14"
    if a <= 28:
        return "15-28"
    if a <= 56:
        return "29-56"
    return ">56"


def classify(trips_n: int, sail_days: int, gross: float, net: float) -> str:
    if trips_n <= 5 or sail_days == 0:
        return "幾乎沒出航"
    if gross < 0:
        return "毛利為負"
    if gross > 0 and net <= 0:
        return "毛利為正但被薪資等費用吃掉"
    if net > 0:
        return "淨利為正"
    return "其他"


def write_named_csv(path: Path, fieldnames, rows):
    with path.open("w", encoding="utf-8", newline="") as f:
        f.write(path.name + "\n")
        w = csv.DictWriter(f, fieldnames=fieldnames, lineterminator="\n")
        w.writeheader()
        for r in rows:
            w.writerow(r)


def analyze_run(slug, family, arm, seed, days):
    probe = ART / slug / "probe_p"
    cash = read_csv(probe / "p-cash.csv")
    trips = read_csv(probe / "p-trips.csv")
    ships = read_csv(probe / "p-shipdays.csv")
    with (ART / slug / "trader_summary.csv").open(encoding="utf-8") as f:
        tsum = list(csv.DictReader(f))

    last = {}
    open0 = {}
    seasons_seen = defaultdict(set)
    sums = defaultdict(
        lambda: dict(
            in_sell=0.0,
            out_buy=0.0,
            out_wage=0.0,
            out_repair=0.0,
            out_other=0.0,
            in_other=0.0,
        )
    )
    for r in cash:
        a = r["account_id"]
        last[a] = r
        seasons_seen[a].add(int(r["season_index"]))
        if r["season_index"] == "0":
            open0[a] = float(r["open"])
        for k in sums[a]:
            sums[a][k] += float(r[k])
    run_max_season = max((int(r["season_index"]) for r in cash), default=-1)

    tcount = Counter(t["trader_id"] for t in trips)
    out_name = f"w-traders{SUFFIX}.csv"
    tprofit = defaultdict(float)
    types = defaultdict(set)
    for t in trips:
        tr = t["trader_id"]
        tprofit[tr] += float(t["sell_total_li"]) - float(t["buy_total_li"])
        types[tr].add(t["ship_type"])

    idle = defaultdict(int)
    sail = defaultdict(int)
    dock = defaultdict(int)
    shipset = defaultdict(set)
    for r in ships:
        tr = r["trader_id"]
        shipset[tr].add(r["ship_id"])
        sail[tr] += int(r["sail_days"])
        dock[tr] += int(r["dock_days"])
        for c in IDLE_COLS:
            idle[tr] += int(r[c])

    traders = []
    for a in sorted(last.keys()):
        tr = a.replace("ACT-", "")
        g_cash = sums[a]["in_sell"] - sums[a]["out_buy"]
        fee = sums[a]["out_wage"] + sums[a]["out_repair"] + sums[a]["out_other"]
        net = g_cash - fee
        trips_n = tcount[tr]
        sail_d = sail[tr]
        cls = classify(trips_n, sail_d, g_cash, net)
        last_season = int(last[a]["season_index"])
        traders.append(
            {
                "file": out_name,
                "run": slug,
                "family": family,
                "arm": arm,
                "seed": seed,
                "days": days,
                "account_id": a,
                "trader_id": tr,
                "n_ships": len(shipset[tr]),
                "ship_types": ",".join(sorted(types[tr])) if types[tr] else "缺",
                "close_li": f"{float(last[a]['close']):.0f}",
                "last_season_index": last_season,
                "cash_seasons_n": len(seasons_seen[a]),
                "open0_li": f"{open0.get(a, float('nan')):.0f}",
                "trips_n": trips_n,
                "gross_cash_li": f"{g_cash:.0f}",
                "gross_trip_li": f"{tprofit[tr]:.0f}",
                "wage_li": f"{sums[a]['out_wage']:.0f}",
                "repair_li": f"{sums[a]['out_repair']:.0f}",
                "other_out_li": f"{sums[a]['out_other']:.0f}",
                "fee_li": f"{fee:.0f}",
                "net_after_fee_li": f"{net:.0f}",
                "in_other_li": f"{sums[a]['in_other']:.0f}",
                "idle_days": idle[tr],
                "sail_days": sail_d,
                "dock_days": dock[tr],
                "class": cls,
            }
        )

    # W2 / W3 trip aggregates
    trip_rows = []
    margins = []
    by_age = defaultdict(list)
    by_src = defaultdict(list)
    hit = 0
    eligible = 0
    for t in trips:
        m = float(t["sell_total_li"]) - float(t["buy_total_li"])
        margins.append(m)
        ab = age_bin(t.get("board_age", ""))
        by_age[ab].append(m)
        src = t["source"]
        by_src[src].append(m)
        bb = str(t.get("board_band", "")).strip()
        sb = str(t.get("sell_band", "")).strip()
        if bb != "" and sb != "":
            eligible += 1
            if int(float(bb)) in (3, 4) and int(float(sb)) <= 2:
                hit += 1

    n = len(trips)
    lose_n = sum(1 for m in margins if m < 0)

    trips_out = f"w-trips{SUFFIX}.csv"

    def agg_row(row_kind, group, vals):
        nn = len(vals)
        return {
            "file": trips_out,
            "run": slug,
            "family": family,
            "arm": arm,
            "seed": seed,
            "days": days,
            "row_kind": row_kind,
            "group": group,
            "trips_n": nn if row_kind != "run_summary" else n,
            "lose_n": sum(1 for m in vals if m < 0) if row_kind != "run_summary" else lose_n,
            "lose_share": (sum(1 for m in vals if m < 0) / nn) if nn else "",
            "mean_margin_li": (mean(vals) if nn else ""),
            "sum_margin_li": (sum(vals) if nn else ""),
            "w3_hit_n": hit if row_kind == "run_summary" else "",
            "w3_eligible_n": eligible if row_kind == "run_summary" else "",
            "w3_hit_share_all": (hit / n) if row_kind == "run_summary" and n else "",
            "w3_hit_share_eligible": (hit / eligible)
            if row_kind == "run_summary" and eligible
            else ("" if row_kind == "run_summary" else ""),
        }

    trip_rows.append(agg_row("run_summary", "ALL", margins))
    for ab in AGE_BINS:
        trip_rows.append(agg_row("board_age_bin", ab, by_age.get(ab, [])))
    for src in sorted(by_src.keys()):
        trip_rows.append(agg_row("source", src, by_src[src]))

    # class counts
    cls_counts = Counter(r["class"] for r in traders)
    class_lines = [
        f"run={slug} family={family} arm={arm} seed={seed} days={days} traders_n={len(traders)}"
    ]
    for k in [
        "幾乎沒出航",
        "毛利為負",
        "毛利為正但被薪資等費用吃掉",
        "淨利為正",
        "其他",
    ]:
        class_lines.append(f"  {k}={cls_counts.get(k, 0)}")
    neg_close = sum(1 for r in traders if float(r["close_li"]) < 0)
    class_lines.append(f"  neg_close_li={neg_close}")
    class_lines.append(
        "  rules=見 w-method.txt Classification（first-match；trips_n<=5 OR sail_days==0 → 幾乎沒出航）"
    )

    # W5 concentration
    closes = sorted((float(r["close_li"]) for r in traders), reverse=True)
    tot = sum(closes)
    top5 = sum(closes[:5])
    top5_share = (top5 / tot) if tot != 0 else float("nan")

    frozen_vals = [int(r["frozen_traders"]) for r in tsum]
    frozen_max = max(frozen_vals) if frozen_vals else 0
    frozen_by_season = {}
    for r in tsum:
        s = r["season_index"]
        frozen_by_season[s] = max(frozen_by_season.get(s, 0), int(r["frozen_traders"]))

    # Proxy: accounts whose last p-cash season < run max and close==0 (drop out)
    stop_accounts = [
        r
        for r in traders
        if int(r["last_season_index"]) < run_max_season and float(r["close_li"]) == 0.0
    ]
    bankrupt_stop_n = len(stop_accounts)
    stop_seasons = sorted({int(r["last_season_index"]) for r in stop_accounts})

    int_row = {
        "file": f"w-int{SUFFIX}.csv",
        "run": slug,
        "family": family,
        "arm": arm,
        "seed": seed,
        "days": days,
        "traders_n": len(traders),
        "trips_n": n,
        "run_max_season": run_max_season,
        "neg_close_n": neg_close,
        "class_幾乎沒出航": cls_counts.get("幾乎沒出航", 0),
        "class_毛利為負": cls_counts.get("毛利為負", 0),
        "class_毛利為正但被薪資等費用吃掉": cls_counts.get("毛利為正但被薪資等費用吃掉", 0),
        "class_淨利為正": cls_counts.get("淨利為正", 0),
        "class_其他": cls_counts.get("其他", 0),
        "lose_trip_n": lose_n,
        "lose_trip_share": (lose_n / n) if n else "",
        "mean_trip_margin_li": mean(margins) if margins else "",
        "w3_hit_n": hit,
        "w3_eligible_n": eligible,
        "w3_hit_share_all": (hit / n) if n else "",
        "w3_hit_share_eligible": (hit / eligible) if eligible else "",
        "sum_close_li": f"{tot:.0f}",
        "top5_close_sum_li": f"{top5:.0f}",
        "top5_share": top5_share,
        "frozen_traders_max": frozen_max,
        "frozen_by_season": ";".join(
            f"{k}:{frozen_by_season[k]}" for k in sorted(frozen_by_season, key=lambda x: int(x))
        ),
        "bankrupt_stop_n": bankrupt_stop_n,
        "bankrupt_stop_last_seasons": ";".join(str(s) for s in stop_seasons) if stop_seasons else "",
        "bankrupt_stop_day": "缺",
        "bankrupt_note": "bankrupt_stop_n=accounts with last p-cash season<run_max and close==0; day clock 缺 (season×port frozen_traders only)",
    }

    summary = {
        "slug": slug,
        "traders_n": len(traders),
        "trips_n": n,
        "neg_close": neg_close,
        "cls": dict(cls_counts),
        "lose_n": lose_n,
        "lose_share": (lose_n / n) if n else None,
        "mean_margin": mean(margins) if margins else None,
        "w3_hit": hit,
        "w3_elig": eligible,
        "w3_share_all": (hit / n) if n else None,
        "w3_share_elig": (hit / eligible) if eligible else None,
        "top5": top5,
        "tot_close": tot,
        "top5_share": top5_share,
        "frozen_max": frozen_max,
        "frozen_by_season": frozen_by_season,
        "bankrupt_stop_n": bankrupt_stop_n,
        "run_max_season": run_max_season,
    }
    return traders, trip_rows, class_lines, int_row, summary


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    all_traders = []
    all_trips = []
    class_name = f"w-class{SUFFIX}.txt"
    all_class = [
        class_name,
        f"PACK=17-101 LANE=W Classification counts (rules in w-method.txt) BATCH={BATCH} SUFFIX={SUFFIX or '(none/360d)'}",
    ]
    all_int = []
    summaries = {}
    for slug, family, arm, seed, days in RUNS:
        traders, trip_rows, class_lines, int_row, summary = analyze_run(
            slug, family, arm, seed, days
        )
        all_traders.extend(traders)
        all_trips.extend(trip_rows)
        all_class.append("")
        all_class.extend(class_lines)
        all_int.append(int_row)
        summaries[slug] = summary
        print(
            f"=== {slug} traders={summary['traders_n']} trips={summary['trips_n']} "
            f"neg_close={summary['neg_close']} lose_share={summary['lose_share']:.6f} "
            f"top5_share={summary['top5_share']:.6f} frozen_max={summary['frozen_max']} "
            f"bankrupt_stop_n={summary['bankrupt_stop_n']}"
        )
        print(f"  class={summary['cls']}")
        print(
            f"  w3_hit={summary['w3_hit']}/{summary['w3_elig']} "
            f"share_all={summary['w3_share_all']} share_elig={summary['w3_share_elig']}"
        )

    t_fields = [
        "file",
        "run",
        "family",
        "arm",
        "seed",
        "days",
        "account_id",
        "trader_id",
        "n_ships",
        "ship_types",
        "close_li",
        "last_season_index",
        "cash_seasons_n",
        "open0_li",
        "trips_n",
        "gross_cash_li",
        "gross_trip_li",
        "wage_li",
        "repair_li",
        "other_out_li",
        "fee_li",
        "net_after_fee_li",
        "in_other_li",
        "idle_days",
        "sail_days",
        "dock_days",
        "class",
    ]
    traders_path = OUT / f"w-traders{SUFFIX}.csv"
    write_named_csv(traders_path, t_fields, all_traders)

    trip_fields = [
        "file",
        "run",
        "family",
        "arm",
        "seed",
        "days",
        "row_kind",
        "group",
        "trips_n",
        "lose_n",
        "lose_share",
        "mean_margin_li",
        "sum_margin_li",
        "w3_hit_n",
        "w3_eligible_n",
        "w3_hit_share_all",
        "w3_hit_share_eligible",
    ]
    for r in all_trips:
        for k in (
            "lose_share",
            "mean_margin_li",
            "sum_margin_li",
            "w3_hit_share_all",
            "w3_hit_share_eligible",
        ):
            v = r[k]
            if v == "" or v is None:
                r[k] = ""
            else:
                r[k] = f"{float(v):.8f}"
    trips_path = OUT / f"w-trips{SUFFIX}.csv"
    write_named_csv(trips_path, trip_fields, all_trips)

    class_path = OUT / class_name
    class_path.write_text("\n".join(all_class) + "\n", encoding="utf-8")

    int_fields = list(all_int[0].keys())
    for r in all_int:
        for k in (
            "lose_trip_share",
            "mean_trip_margin_li",
            "w3_hit_share_all",
            "w3_hit_share_eligible",
            "top5_share",
        ):
            v = r[k]
            if v == "" or v is None:
                r[k] = ""
            else:
                r[k] = f"{float(v):.8f}"
    int_path = OUT / f"w-int{SUFFIX}.csv"
    write_named_csv(int_path, int_fields, all_int)

    checks_name = f"_checks{SUFFIX}.json" if SUFFIX else "_checks.json"
    (OUT / checks_name).write_text(
        json.dumps(summaries, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    print("BATCH", BATCH, "SUFFIX", repr(SUFFIX))
    print("WROTE", traders_path)
    print("WROTE", trips_path)
    print("WROTE", class_path)
    print("WROTE", int_path)


if __name__ == "__main__":
    main()

