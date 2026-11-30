#!/usr/bin/env bash
# B-10 recompute: regenerate Lane I CSVs from P probe files (facts only).
set -euo pipefail
STORE="${STORE:-/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0}"
P="$STORE/overnight-17-101-P"
OUT="$STORE/overnight-17-101-I"
python3 - "$P" "$OUT" <<'PY'
import csv, collections, statistics, sys
from pathlib import Path
P, OUT = Path(sys.argv[1]), Path(sys.argv[2])
COLD5 = ["PT-04","PT-05","PT-08","PT-09","PT-11"]
COLD5_SET = set(COLD5)
BANDS = list(range(5))
AGE_BINS = [("0-7",0,7),("8-14",8,14),("15-28",15,28),("29-56",29,56),("gt56",57,10**9)]
ARMS = {"A": P/"artifacts"/"p-TF-A-d360-s1"/"probe_p", "C": P/"artifacts"/"p-TF-C-d360-s1"/"probe_p"}

def load_csv(path):
    lines = path.read_text().splitlines()
    if lines and lines[0].endswith(".csv") and "," not in lines[0]:
        lines = lines[1:]
    return list(csv.DictReader(lines))

def age_bin(age):
    for name, lo, hi in AGE_BINS:
        if lo <= age <= hi:
            return name
    return "缺"

def parse_int(x):
    if x is None or x == "":
        return None
    try:
        return int(float(x))
    except Exception:
        return None

trips = {a: load_csv(d/"p-trips.csv") for a,d in ARMS.items()}
listings = {a: load_csv(d/"p-listings.csv") for a,d in ARMS.items()}
matrices = {}
for arm, rows in trips.items():
    for r in rows:
        if r["source"] != "T4":
            continue
        bb, sb, age = parse_int(r["board_band"]), parse_int(r["sell_band"]), parse_int(r["board_age"])
        if bb is None or sb is None or age is None or not (0 <= bb <= 4 and 0 <= sb <= 4):
            continue
        ab = age_bin(age)
        matrices.setdefault((arm,"ALL"), collections.Counter())[(bb,sb)] += 1
        matrices.setdefault((arm,ab), collections.Counter())[(bb,sb)] += 1

conf_rows = []
age_order = ["ALL"] + [b[0] for b in AGE_BINS]
for arm in ["A","C"]:
    for ab in age_order:
        ctr = matrices.get((arm,ab), collections.Counter())
        for bb in BANDS:
            for sb in BANDS:
                conf_rows.append({"arm":arm,"age_bin":ab,"board_band":bb,"sell_band":sb,"n":ctr.get((bb,sb),0)})
for ab in age_order:
    ca, cc = matrices.get(("A",ab), collections.Counter()), matrices.get(("C",ab), collections.Counter())
    for bb in BANDS:
        for sb in BANDS:
            conf_rows.append({"arm":"C-A","age_bin":ab,"board_band":bb,"sell_band":sb,"n":cc.get((bb,sb),0)-ca.get((bb,sb),0)})
with (OUT/"i-confusion.csv").open("w", newline="") as f:
    f.write("i-confusion.csv\n")
    w = csv.DictWriter(f, fieldnames=["arm","age_bin","board_band","sell_band","n"]); w.writeheader(); w.writerows(conf_rows)

supply_rows = []
for arm, rows in listings.items():
    by_week = collections.defaultdict(lambda: {"day":None,"deliverable_cands_sum":0,"exportable_goods_sum":0,"kept_listings_sum":0,"claims_sum":0,"ports":0})
    for r in rows:
        if not str(r.get("deliverable_cands","")).lstrip("-").isdigit():
            continue
        wi = int(r["week_index"]); s = by_week[wi]
        s["day"] = int(r["day"]) if s["day"] is None else s["day"]
        s["deliverable_cands_sum"] += int(r["deliverable_cands"])
        s["exportable_goods_sum"] += int(r["exportable_goods"])
        s["kept_listings_sum"] += int(r["kept_listings"])
        s["claims_sum"] += int(r["claims"]); s["ports"] += 1
    for wi in sorted(by_week):
        s = by_week[wi]
        supply_rows.append({"arm":arm,"week_index":wi,"day":s["day"],"ports":s["ports"],"deliverable_cands_sum":s["deliverable_cands_sum"],"cold5_dest_cands":"缺","cold5_dest_cands_reason":"p-listings無目的港分解","exportable_goods_sum":s["exportable_goods_sum"],"kept_listings_sum":s["kept_listings_sum"],"claims_sum":s["claims_sum"]})
by_a = {r["week_index"]: r for r in supply_rows if r["arm"]=="A"}
by_c = {r["week_index"]: r for r in supply_rows if r["arm"]=="C"}
for wi in sorted(set(by_a)|set(by_c)):
    a, c = by_a[wi], by_c[wi]
    supply_rows.append({"arm":"C-A","week_index":wi,"day":c["day"],"ports":c["ports"],"deliverable_cands_sum":c["deliverable_cands_sum"]-a["deliverable_cands_sum"],"cold5_dest_cands":"缺","cold5_dest_cands_reason":"p-listings無目的港分解","exportable_goods_sum":c["exportable_goods_sum"]-a["exportable_goods_sum"],"kept_listings_sum":c["kept_listings_sum"]-a["kept_listings_sum"],"claims_sum":c["claims_sum"]-a["claims_sum"]})
for arm in ["A","C"]:
    sub = [r for r in supply_rows if r["arm"]==arm]
    supply_rows.append({"arm":arm,"week_index":"ALL","day":"","ports":"","deliverable_cands_sum":sum(r["deliverable_cands_sum"] for r in sub),"cold5_dest_cands":"缺","cold5_dest_cands_reason":"p-listings無目的港分解","exportable_goods_sum":sum(r["exportable_goods_sum"] for r in sub),"kept_listings_sum":sum(r["kept_listings_sum"] for r in sub),"claims_sum":sum(r["claims_sum"] for r in sub)})
a_all = next(r for r in supply_rows if r["arm"]=="A" and r["week_index"]=="ALL")
c_all = next(r for r in supply_rows if r["arm"]=="C" and r["week_index"]=="ALL")
supply_rows.append({"arm":"C-A","week_index":"ALL","day":"","ports":"","deliverable_cands_sum":c_all["deliverable_cands_sum"]-a_all["deliverable_cands_sum"],"cold5_dest_cands":"缺","cold5_dest_cands_reason":"p-listings無目的港分解","exportable_goods_sum":c_all["exportable_goods_sum"]-a_all["exportable_goods_sum"],"kept_listings_sum":c_all["kept_listings_sum"]-a_all["kept_listings_sum"],"claims_sum":c_all["claims_sum"]-a_all["claims_sum"]})
with (OUT/"i-supply.csv").open("w", newline="") as f:
    f.write("i-supply.csv\n")
    fields=["arm","week_index","day","ports","deliverable_cands_sum","cold5_dest_cands","cold5_dest_cands_reason","exportable_goods_sum","kept_listings_sum","claims_sum"]
    w=csv.DictWriter(f, fieldnames=fields); w.writeheader(); w.writerows(supply_rows)

cold_rows=[]
for arm, rows in trips.items():
    pairs=collections.defaultdict(list)
    for r in rows:
        if r["from_port"] not in COLD5_SET: continue
        ad=parse_int(r["arrive_day"])
        if ad is None: continue
        pairs[(r["from_port"], r["to_port"])].append(ad)
    for cold in COLD5:
        for dest in [f"PT-{i:02d}" for i in range(1,17)]:
            days=sorted(pairs.get((cold,dest), []))
            gaps=[days[i]-days[i-1] for i in range(1,len(days))]
            cold_rows.append({"arm":arm,"cold_port":cold,"dest_port":dest,"n_trips":len(days),"first_arrive_day":days[0] if days else "缺","last_arrive_day":days[-1] if days else "缺","mean_gap_days":round(statistics.mean(gaps),6) if gaps else "缺","median_gap_days":statistics.median(gaps) if gaps else "缺"})
    dest_sum=collections.Counter(); 
    for (cold,dest), days in pairs.items(): dest_sum[dest]+=len(days)
    for dest in [f"PT-{i:02d}" for i in range(1,17)]:
        cold_rows.append({"arm":arm,"cold_port":"ALL_COLD5","dest_port":dest,"n_trips":dest_sum.get(dest,0),"first_arrive_day":"缺","last_arrive_day":"缺","mean_gap_days":"缺","median_gap_days":"缺"})
    cold_rows.append({"arm":arm,"cold_port":"ALL_COLD5","dest_port":"ALL","n_trips":sum(len(v) for v in pairs.values()),"first_arrive_day":"缺","last_arrive_day":"缺","mean_gap_days":"缺","median_gap_days":"缺"})
pair_a={(r["cold_port"],r["dest_port"]):r for r in cold_rows if r["arm"]=="A"}
pair_c={(r["cold_port"],r["dest_port"]):r for r in cold_rows if r["arm"]=="C"}
for key in sorted(set(pair_a)|set(pair_c)):
    a,c=pair_a.get(key),pair_c.get(key)
    cold_rows.append({"arm":"C-A","cold_port":key[0],"dest_port":key[1],"n_trips":(c["n_trips"] if c else 0)-(a["n_trips"] if a else 0),"first_arrive_day":"缺","last_arrive_day":"缺","mean_gap_days":"缺","median_gap_days":"缺"})
with (OUT/"i-cold.csv").open("w", newline="") as f:
    f.write("i-cold.csv\n")
    fields=["arm","cold_port","dest_port","n_trips","first_arrive_day","last_arrive_day","mean_gap_days","median_gap_days"]
    w=csv.DictWriter(f, fieldnames=fields); w.writeheader(); w.writerows(cold_rows)
print("RECOMPUTE_OK", OUT)
PY
