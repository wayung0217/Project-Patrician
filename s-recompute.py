#!/usr/bin/env python3
"""B-10 recompute for 17-101 Lane S (360d). Writes s-sat.csv s-pf.csv s-pop.csv beside this file."""
from __future__ import annotations
import csv, pathlib, statistics
from collections import defaultdict

STORE = pathlib.Path(__file__).resolve().parents[1]
P = STORE / "overnight-17-101-P" / "artifacts"
G = STORE / "overnight-17-101-G"
OUT = pathlib.Path(__file__).resolve().parent

JOBS = {
    "tf_a": "p-TF-A-d360-s1",
    "tf_c": "p-TF-C-d360-s1",
    "int_s1": "p-INT-d360-s1",
    "int_s2": "p-INT-d360-s2",
    "int_s3": "p-INT-d360-s3",
}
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
    keys = sorted(idx["tf_a"].keys())

    cands = []
    for season, port in keys:
        for clazz, scol in CLASSES:
            vals = {k: int(idx[k][(season, port)][scol]) for k in JOBS}
            int_vals = [vals["int_s1"], vals["int_s2"], vals["int_s3"]]
            int_mean = statistics.mean(int_vals)
            cands.append(
                {
                    "season_index": season,
                    "port_id": port,
                    "class": clazz,
                    "tf_a_sat": vals["tf_a"],
                    "tf_c_sat": vals["tf_c"],
                    "int_mean_sat": rnd(int_mean),
                    "int_min_sat": min(int_vals),
                    "int_max_sat": max(int_vals),
                    "int_s1_sat": vals["int_s1"],
                    "int_s2_sat": vals["int_s2"],
                    "int_s3_sat": vals["int_s3"],
                    "delta_tf_a_minus_int_mean": rnd(vals["tf_a"] - int_mean),
                    "delta_tf_c_minus_int_mean": rnd(vals["tf_c"] - int_mean),
                }
            )
    cands.sort(key=lambda r: (r["delta_tf_a_minus_int_mean"], r["season_index"], r["port_id"], r["class"]))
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

    g3_lines = (G / "g-gap.csv").read_text(encoding="utf-8").splitlines()
    g3 = list(csv.DictReader(g3_lines[1:]))
    g3_by_port = defaultdict(list)
    g3_keys = set()
    for r in g3:
        g3_by_port[r["port_id"]].append(r)
        g3_keys.add((r["port_id"], r["good_id"]))

    def shortfall(job, season, port, g):
        row = arr[job].get((season, port, g))
        if not row:
            return 0
        v = row["shortfall_total"]
        return 0 if v in ("", "缺", None) else int(v)

    for r in top10:
        season, port = r["season_index"], r["port_id"]
        goods = set()
        for k in JOBS:
            for s, p, g in arr[k]:
                if s == season and p == port:
                    goods.add(g)
        stats = []
        for g in goods:
            iv = [shortfall(f"int_s{i}", season, port, g) for i in (1, 2, 3)]
            mean = statistics.mean(iv)
            ta = shortfall("tf_a", season, port, g)
            stats.append((ta - mean, g, ta, mean))
        stats.sort(key=lambda x: (-x[0], x[1]))
        top_pos = [x for x in stats if x[0] > 0][:5]
        r["shortfall_class_split"] = "缺"
        r["top5_shortfall_goods_delta"] = (
            ";".join(
                f"{g}|{goods_name.get(g, g)}|{rnd(d)}|in_g3={'yes' if (port, g) in g3_keys else 'no'}"
                for d, g, ta, m in top_pos
            )
            or "none"
        )
        r["g3_same_port"] = (
            ";".join(
                f"#{x['rank']}|{x['good_id']}|{x['name_zh']}|{x['delta_tf_a_minus_int_mean']}"
                for x in g3_by_port.get(port, [])
            )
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
    ]
    with (OUT / "s-sat.csv").open("w", encoding="utf-8", newline="") as f:
        f.write("s-sat.csv\n")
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
        a = pf_map("tf_a", season, port)
        c = pf_map("tf_c", season, port)
        ints = [pf_map(f"int_s{i}", season, port) for i in (1, 2, 3)]
        out = {"rank": r["rank"], "season_index": season, "port_id": port, "class": r["class"]}
        for col in PFCOLS:
            iv = [d[col] for d in ints]
            mean = statistics.mean(iv)
            out[f"{col}_tf_a"] = a[col]
            out[f"{col}_tf_c"] = c[col]
            out[f"{col}_int_mean"] = rnd(mean)
            out[f"{col}_int_min"] = min(iv)
            out[f"{col}_int_max"] = max(iv)
            out[f"delta_{col}"] = rnd(a[col] - mean)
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
    with (OUT / "s-pf.csv").open("w", encoding="utf-8", newline="") as f:
        f.write("s-pf.csv\n")
        w = csv.DictWriter(f, fieldnames=pf_fields)
        w.writeheader()
        for r in pf_rows:
            w.writerow({k: r[k] for k in pf_fields})

    pop_rows = []
    for r in top10:
        season, port = r["season_index"], r["port_id"]
        a = idx["tf_a"][(season, port)]
        ints = [idx[f"int_s{i}"][(season, port)] for i in (1, 2, 3)]

        def mean_f(field, _ints=ints):
            vs = [int(x[field]) for x in _ints]
            return rnd(statistics.mean(vs))

        pop_rows.append(
            {
                "rank": r["rank"],
                "season_index": season,
                "port_id": port,
                "class": r["class"],
                "class_up": "缺",
                "class_down": "缺",
                "class_up_down_reason": "p-pop 無專用階級升降計數；五 job 之 class_up/class_down 皆為「缺」（P p-method）",
                "poor_tf_a": int(a["poor"]),
                "citizen_tf_a": int(a["citizen"]),
                "rich_tf_a": int(a["rich"]),
                "poor_int_mean": mean_f("poor"),
                "citizen_int_mean": mean_f("citizen"),
                "rich_int_mean": mean_f("rich"),
                "delta_poor": rnd(int(a["poor"]) - mean_f("poor")),
                "delta_citizen": rnd(int(a["citizen"]) - mean_f("citizen")),
                "delta_rich": rnd(int(a["rich"]) - mean_f("rich")),
            }
        )
    pop_fields = list(pop_rows[0].keys())
    with (OUT / "s-pop.csv").open("w", encoding="utf-8", newline="") as f:
        f.write("s-pop.csv\n")
        w = csv.DictWriter(f, fieldnames=pop_fields)
        w.writeheader()
        for r in pop_rows:
            w.writerow(r)

    print("OK", "rank1", top10[0]["port_id"], top10[0]["class"], top10[0]["delta_tf_a_minus_int_mean"])


if __name__ == "__main__":
    main()
