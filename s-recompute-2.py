#!/usr/bin/env python3
"""B-10 recompute for 17-101 Lane S -2 (1800d). Writes s-*-2.csv beside this file."""
from __future__ import annotations
import csv, pathlib
from collections import defaultdict

STORE = pathlib.Path(__file__).resolve().parents[1]
P = STORE / "overnight-17-101-P" / "artifacts"
OUT = pathlib.Path(__file__).resolve().parent

JOBS = {"tf_c": "p-TF-C-d1800-s1", "int_s1": "p-INT-d1800-s1"}
CLASSES = [("poor", "sat_poor"), ("citizen", "sat_citizen"), ("rich", "sat_rich")]
PFCOLS = [f"pf{i}" for i in range(1, 7)]
PF_SPEC = {
    "pf1": ("FRM-SYS07-05", "PF-1 移入（外部→乞丐）"),
    "pf2": ("FRM-SYS07-06", "PF-2 貧民→市民"),
    "pf3": ("FRM-SYS07-07", "PF-3 市民→富人"),
    "pf4": ("FRM-SYS07-08", "PF-4 富人→市民"),
    "pf5": ("FRM-SYS07-09", "PF-5 市民→貧民"),
    "pf6": ("FRM-SYS07-10", "PF-6 離城"),
}


def read_probe_csv(path: pathlib.Path):
    lines = path.read_text(encoding="utf-8").splitlines()
    return list(csv.DictReader(lines[1:]))


def rnd(x):
    if isinstance(x, float):
        if x == int(x):
            return int(x)
        return round(x, 4)
    return x


def main() -> None:
    pop = {k: read_probe_csv(P / slug / "probe_p" / "p-pop.csv") for k, slug in JOBS.items()}
    idx = {k: {(int(r["season_index"]), r["port_id"]): r for r in rows} for k, rows in pop.items()}
    keys = sorted(idx["tf_c"].keys())
    seasons = sorted({s for s, _ in keys})

    cands = []
    for season, port in keys:
        for clazz, scol in CLASSES:
            tc = int(idx["tf_c"][(season, port)][scol])
            i1 = int(idx["int_s1"][(season, port)][scol])
            cands.append(
                {
                    "season_index": season,
                    "port_id": port,
                    "class": clazz,
                    "tf_a_sat": "缺",
                    "tf_c_sat": tc,
                    "int_mean_sat": i1,
                    "int_min_sat": i1,
                    "int_max_sat": i1,
                    "int_s1_sat": i1,
                    "int_s2_sat": "缺",
                    "int_s3_sat": "缺",
                    "delta_tf_a_minus_int_mean": "缺",
                    "delta_tf_c_minus_int_mean": rnd(tc - i1),
                }
            )
    cands.sort(
        key=lambda r: (
            r["delta_tf_c_minus_int_mean"],
            r["season_index"],
            r["port_id"],
            r["class"],
        )
    )
    top10 = cands[:10]
    for i, r in enumerate(top10, 1):
        r["rank"] = i

    arr = {}
    for k, slug in JOBS.items():
        d = {}
        for r in read_probe_csv(P / slug / "probe_p" / "p-arrivals.csv"):
            d[(int(r["season_index"]), r["port_id"], r["good_id"])] = r
        arr[k] = d

    goods_name = {}
    goods_path = pathlib.Path("/agent/repos/Project-Patrician/docs/spec/goods.csv")
    if goods_path.exists():
        with goods_path.open(encoding="utf-8-sig") as f:
            for r in csv.DictReader(f):
                goods_name[r["good_id"]] = r["name_zh"]

    def shortfall(job, season, port, g):
        row = arr[job].get((season, port, g))
        if not row:
            return 0
        v = row["shortfall_total"]
        return 0 if v in ("", "缺", None) else int(v)

    all_pg = set()
    for k in JOBS:
        for s, p, g in arr[k]:
            all_pg.add((p, g))
    gap_scores = {}
    for p, g in all_pg:
        tf_sum = sum(shortfall("tf_c", s, p, g) for s in seasons)
        int_sum = sum(shortfall("int_s1", s, p, g) for s in seasons)
        gap_scores[(p, g)] = tf_sum - int_sum
    gap_ranked = sorted(gap_scores.items(), key=lambda kv: (-kv[1], kv[0][0], kv[0][1]))
    gap_top20 = gap_ranked[:20]
    gap_keys = {pg for pg, _ in gap_top20}
    gap_by_port = defaultdict(list)
    for i, ((p, g), delta) in enumerate(gap_top20, 1):
        gap_by_port[p].append((i, g, goods_name.get(g, g), delta))

    for r in top10:
        season, port = r["season_index"], r["port_id"]
        goods = set()
        for k in JOBS:
            for s, p, g in arr[k]:
                if s == season and p == port:
                    goods.add(g)
        stats = []
        for g in goods:
            tc = shortfall("tf_c", season, port, g)
            i1 = shortfall("int_s1", season, port, g)
            stats.append((tc - i1, g))
        stats.sort(key=lambda x: (-x[0], x[1]))
        top_pos = [x for x in stats if x[0] > 0][:5]
        r["shortfall_class_split"] = "缺"
        r["top5_shortfall_goods_delta"] = (
            ";".join(
                f"{g}|{goods_name.get(g, g)}|{rnd(d)}|in_gap20_self={'yes' if (port, g) in gap_keys else 'no'}"
                for d, g in top_pos
            )
            or "none"
        )
        r["g3_same_port"] = "缺"
        r["g3_note"] = "G lane -2 尚未交付；g3_same_port=缺"
        r["gap20_self_same_port"] = (
            ";".join(f"#{i}|{g}|{name}|{rnd(delta)}" for i, g, name, delta in gap_by_port.get(port, []))
            or "none"
        )

    sat_fields = [
        "rank",
        "season_index",
        "port_id",
        "class",
        "tf_a_sat",
        "tf_c_sat",
        "int_mean_sat",
        "int_min_sat",
        "int_max_sat",
        "int_s1_sat",
        "int_s2_sat",
        "int_s3_sat",
        "delta_tf_a_minus_int_mean",
        "delta_tf_c_minus_int_mean",
        "shortfall_class_split",
        "top5_shortfall_goods_delta",
        "g3_same_port",
        "g3_note",
        "gap20_self_same_port",
    ]
    with (OUT / "s-sat-2.csv").open("w", encoding="utf-8", newline="") as f:
        f.write("s-sat-2.csv\n")
        w = csv.DictWriter(f, fieldnames=sat_fields)
        w.writeheader()
        for r in top10:
            w.writerow({k: r[k] for k in sat_fields})

    def pf_map(job, season, port):
        r = idx[job][(season, port)]
        return {c: int(r[c]) for c in PFCOLS}

    pf_rows = []
    for r in top10:
        season, port = r["season_index"], r["port_id"]
        c = pf_map("tf_c", season, port)
        i1 = pf_map("int_s1", season, port)
        out = {"rank": r["rank"], "season_index": season, "port_id": port, "class": r["class"]}
        for col in PFCOLS:
            out[f"{col}_tf_a"] = "缺"
            out[f"{col}_tf_c"] = c[col]
            out[f"{col}_int_mean"] = i1[col]
            out[f"{col}_int_min"] = i1[col]
            out[f"{col}_int_max"] = i1[col]
            out[f"delta_{col}"] = rnd(c[col] - i1[col])
            sid, label = PF_SPEC[col]
            out[f"{col}_spec_id"] = sid
            out[f"{col}_u02_flow"] = label
        pf_rows.append(out)

    pf_fields = ["rank", "season_index", "port_id", "class"]
    for col in PFCOLS:
        pf_fields += [
            f"{col}_tf_a",
            f"{col}_tf_c",
            f"{col}_int_mean",
            f"{col}_int_min",
            f"{col}_int_max",
            f"delta_{col}",
            f"{col}_spec_id",
            f"{col}_u02_flow",
        ]
    with (OUT / "s-pf-2.csv").open("w", encoding="utf-8", newline="") as f:
        f.write("s-pf-2.csv\n")
        w = csv.DictWriter(f, fieldnames=pf_fields)
        w.writeheader()
        for r in pf_rows:
            w.writerow({k: r[k] for k in pf_fields})

    pop_rows = []
    for r in top10:
        season, port = r["season_index"], r["port_id"]
        a = idx["tf_c"][(season, port)]
        i1 = idx["int_s1"][(season, port)]
        pop_rows.append(
            {
                "rank": r["rank"],
                "season_index": season,
                "port_id": port,
                "class": r["class"],
                "class_up": "缺",
                "class_down": "缺",
                "class_up_down_reason": "p-pop 1800d 兩 job class_up/class_down 皆「缺」（P p-method）",
                "poor_tf_c": int(a["poor"]),
                "citizen_tf_c": int(a["citizen"]),
                "rich_tf_c": int(a["rich"]),
                "poor_int_s1": int(i1["poor"]),
                "citizen_int_s1": int(i1["citizen"]),
                "rich_int_s1": int(i1["rich"]),
                "delta_poor_tf_c_minus_int_s1": int(a["poor"]) - int(i1["poor"]),
                "delta_citizen_tf_c_minus_int_s1": int(a["citizen"]) - int(i1["citizen"]),
                "delta_rich_tf_c_minus_int_s1": int(a["rich"]) - int(i1["rich"]),
            }
        )
    pop_fields = list(pop_rows[0].keys())
    with (OUT / "s-pop-2.csv").open("w", encoding="utf-8", newline="") as f:
        f.write("s-pop-2.csv\n")
        w = csv.DictWriter(f, fieldnames=pop_fields)
        w.writeheader()
        for r in pop_rows:
            w.writerow(r)

    print("OK", "rank1", top10[0]["port_id"], top10[0]["class"], top10[0]["delta_tf_c_minus_int_mean"])


if __name__ == "__main__":
    main()
