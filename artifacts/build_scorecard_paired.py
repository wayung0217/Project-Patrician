#!/usr/bin/env python3
"""17-97 BOARD: scorecard.csv + paired.csv vs BASE INT. Facts only."""
from __future__ import annotations

import csv
import math
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _scorecard import FIELDS, load_goods, score_dir, write_csv  # noqa: E402

STORE = Path(__file__).resolve().parents[1]
ART = STORE / "artifacts"
REPO_GOODS = Path("/agent/repos/Project-Patrician/docs/spec/goods.csv")
BASE_INT = Path(
    "/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-97-BASE/scorecard-INT.csv"
)

NUM_KEYS = [
    "zero_stock_share",
    "high_band_share",
    "surplus_share",
    "price_spread",
    "ports_with_sails",
    "cold5_sails",
    "total_sails",
    "trader_alive",
    "frozen_sum",
    "map_sat",
    "end_pop_poor",
    "end_pop_citizen",
    "end_pop_rich",
    "unmet_poor_top3_n",
    "unmet_citizen_top3_n",
    "unmet_rich_top3_n",
    "unmet_top3_shortfall_sum",
    "s_per_day",
]


def fnum(s):
    if s is None or str(s).strip() in ("", "缺"):
        return None
    try:
        return float(s)
    except Exception:
        return None


def find_runs():
    out = []
    for d in sorted(ART.iterdir()):
        if not d.is_dir():
            continue
        m = re.match(r"^board-(b[12])-d(\d+)-s(\d+)$", d.name)
        if not m:
            continue
        arm = m.group(1).upper()  # B1 / B2
        days = int(m.group(2))
        seed = int(m.group(3))
        if not (d / "season_cells.csv").is_file():
            continue
        out.append((arm, seed, days, d))
    return out


def load_base_int():
    """(seed, days, scope) -> row for arm=INT."""
    rows = list(csv.DictReader(BASE_INT.open(encoding="utf-8-sig")))
    out = {}
    for r in rows:
        if str(r.get("arm", "")).upper() != "INT":
            continue
        try:
            seed = int(r["seed"])
            days = int(r["days"])
        except Exception:
            continue
        out[(seed, days, r["scope"])] = r
    return out


def paired_stats(diffs: list[float]) -> dict:
    if not diffs:
        return {
            "n": 0,
            "mean_diff": "缺",
            "sample_sd": "缺",
            "min_diff": "缺",
            "max_diff": "缺",
            "same_sign_count": "缺",
            "pos": 0,
            "neg": 0,
            "zero": 0,
        }
    n = len(diffs)
    mean = sum(diffs) / n
    if n >= 2:
        var = sum((x - mean) ** 2 for x in diffs) / (n - 1)
        sd = math.sqrt(var)
    else:
        sd = "缺"
    pos = sum(1 for x in diffs if x > 0)
    neg = sum(1 for x in diffs if x < 0)
    zero = sum(1 for x in diffs if x == 0)
    nz = [1 if x > 0 else -1 for x in diffs if x != 0]
    if not nz:
        nss = zero  # all zero → same sign vacuously as zeros
    else:
        nss = sum(1 for s in nz if s == nz[0])
    return {
        "n": n,
        "mean_diff": mean,
        "sample_sd": sd,
        "min_diff": min(diffs),
        "max_diff": max(diffs),
        "same_sign_count": nss,
        "pos": pos,
        "neg": neg,
        "zero": zero,
    }


def main():
    goods = load_goods(REPO_GOODS) if REPO_GOODS.is_file() else {}
    runs = find_runs()
    all_rows = []
    for arm, seed, days, d in runs:
        all_rows.extend(score_dir(d, arm, seed, days, goods))
    sc_path = STORE / "scorecard.csv"
    write_csv(sc_path, all_rows)
    print(f"wrote {sc_path} rows={len(all_rows)} runs={len(runs)}")

    base = load_base_int()
    pair_rows = []
    by_arm_metric: dict[tuple[str, str], list[float]] = {}

    # Per-seed diffs on scope=all (C7)
    for arm, seed, days, _d in runs:
        if days != 360:
            continue
        arm_all = [
            r
            for r in all_rows
            if r["arm"] == arm and int(r["seed"]) == seed and r["scope"] == "all"
        ]
        if not arm_all:
            continue
        av = arm_all[0]
        ref = base.get((seed, 360, "all"))
        for k in NUM_KEYS:
            bv = fnum(av.get(k))
            rv = fnum(ref.get(k)) if ref else None
            if bv is None or rv is None:
                diff = None
                diff_s = "缺"
            else:
                diff = bv - rv
                diff_s = diff
                by_arm_metric.setdefault((arm, k), []).append(diff)
            pair_rows.append(
                {
                    "arm": arm,
                    "metric": k,
                    "seed": seed,
                    "BASE": ref.get(k, "缺") if ref else "缺",
                    "arm_val": av.get(k, "缺"),
                    "diff_arm_minus_BASE": diff_s,
                }
            )

    pair_path = STORE / "paired.csv"
    with pair_path.open("w", encoding="utf-8", newline="") as f:
        fields = ["arm", "metric", "seed", "BASE", "arm_val", "diff_arm_minus_BASE"]
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for r in pair_rows:
            w.writerow(r)
    print(f"wrote {pair_path} rows={len(pair_rows)}")

    agg_path = STORE / "paired-agg.csv"
    with agg_path.open("w", encoding="utf-8", newline="") as f:
        fields = [
            "arm",
            "metric",
            "n",
            "mean_diff",
            "sample_sd",
            "min_diff",
            "max_diff",
            "same_sign_count",
            "pos",
            "neg",
            "zero",
        ]
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for arm in ("B1", "B2"):
            for k in NUM_KEYS:
                st = paired_stats(by_arm_metric.get((arm, k), []))
                w.writerow({"arm": arm, "metric": k, **st})
    print(f"wrote {agg_path}")


if __name__ == "__main__":
    main()
