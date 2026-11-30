#!/usr/bin/env python3
"""B-10 recompute for overnight-17-101-L from overnight-17-101-P probe CSVs. Facts only."""
import csv, io, math, sys
from pathlib import Path
from collections import Counter, defaultdict
from statistics import mean

args = [a for a in sys.argv[1:] if not a.startswith('--')]
P = Path(args[0] if args else
         '/cursor/stores/bc-384468d1-b190-4297-a5ea-281d48ea7ac0/overnight-17-101-P')
ART = P / 'artifacts'
batch = '360'
if '--batch' in sys.argv:
    i = sys.argv.index('--batch')
    batch = sys.argv[i + 1]
RUNS_360 = [
    ('p-TF-A-d360-s1', 'TF', 'A', 1),
    ('p-TF-C-d360-s1', 'TF', 'C', 1),
    ('p-INT-d360-s1', 'INT', '0', 1),
    ('p-INT-d360-s2', 'INT', '0', 2),
    ('p-INT-d360-s3', 'INT', '0', 3),
]
RUNS_1800 = [
    ('p-TF-C-d1800-s1', 'TF', 'C', 1),
    ('p-INT-d1800-s1', 'INT', '0', 1),
]
RUNS = RUNS_1800 if batch in ('1800', '2', '-2') else RUNS_360
CAUSES = ['idle_无掛單','idle_掛單皆額滿','idle_本港無可出口貨','idle_量<1',
          'idle_吃水或進港不可','idle_可交易不可','idle_探訪上限','idle_其他']

def read_csv(path: Path):
    lines = path.read_text(encoding='utf-8').splitlines()
    if lines and lines[0].strip() == path.name:
        lines = lines[1:]
    return list(csv.DictReader(io.StringIO('\n'.join(lines) + '\n')))

def ship_port_on_day(trips, day):
    if not trips:
        return None
    loc = trips[0]['from_port']
    for t in trips:
        d, a = int(t['depart_day']), int(t['arrive_day'])
        if day < d:
            return loc
        if d <= day < a:
            return None
        loc = t['to_port']
    return loc

for slug, family, arm, seed in RUNS:
    probe = ART / slug / 'probe_p'
    sd = read_csv(probe / 'p-shipdays.csv')
    tr = read_csv(probe / 'p-trips.csv')
    li = read_csv(probe / 'p-listings.csv')
    tot = {c: sum(int(r[c]) for r in sd) for c in CAUSES}
    idle = sum(tot.values())
    sail = sum(int(r['sail_days']) for r in sd)
    dock = sum(int(r['dock_days']) for r in sd)
    print(f'=== {slug} L1 idle_tot={idle} sail={sail} dock={dock}')
    for c in CAUSES:
        share = 100.0 * tot[c] / idle if idle else 0
        print(f'  {c[5:]}={tot[c]} share_pct={share:.6f}')
    ratios = [int(r['qty'])/int(r['hold_cap']) for r in tr if int(r['hold_cap'])]
    tdays = [int(r['arrive_day'])-int(r['depart_day']) for r in tr]
    lamp = sum(1 for r in tr if int(r['qty']) < int(r['hold_cap']) and int(float(r['band_after'])) == 1) if family == 'TF' else '缺'
    print(f'L2 trips={len(tr)} load_mean={mean(ratios):.8f} full={sum(1 for x in ratios if x>=1)} qty_lt_hold={sum(1 for r in tr if int(r["qty"])<int(r["hold_cap"]))} lamp_proxy={lamp}')
    print(f'L4 trip_days_mean={mean(tdays):.8f} p50={sorted(tdays)[len(tdays)//2]} min={min(tdays)} max={max(tdays)}')
    usable = [r for r in li if r.get('port_id') and r['port_id'] != '缺' and r.get('kept_listings','') != '']
    if family == 'INT' or not usable:
        print('L3 listings=缺 claim_full=缺 visit_cap_idle_days=', tot['idle_探訪上限'])
        continue
    tbs = defaultdict(list)
    for t in tr:
        tbs[t['ship_id']].append(t)
    for sid in tbs:
        tbs[sid].sort(key=lambda r: (int(r['depart_day']), int(r['arrive_day'])))
    ratios_wp = []
    for r in usable:
        day = int(r['day']); port = r['port_id']; kept = int(r['kept_listings'])
        docked = sum(1 for tlist in tbs.values() if ship_port_on_day(tlist, day) == port)
        if docked:
            ratios_wp.append(kept / docked)
    print(f'L3 week_port={len(usable)} claim_full_sum={sum(int(r["claim_full_skips"]) for r in usable)} visit_cap_idle_days={tot["idle_探訪上限"]} listings_per_docked_mean={mean(ratios_wp):.8f}')
