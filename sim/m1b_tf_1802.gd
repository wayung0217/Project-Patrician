class_name M1bTf1802
extends RefCounted
## 17-102 Lane B TF flags on exp-1802-tf2. Gated by env M1B_TF_1802.
## unset/empty＝all off（H3: product CSVs must match a9524fa arm C）.
## F0＝NO-GO (Q1); F0′＝D-152⑧ stock0+demand0 → floor mid (gated).
## L＝D-152⑨ origin-local claims only (no F2 share formula).
## Trial values only (D-152／C-03) — live in PARAM_TABLE alone; not recommendations.
## H1: no foreign real state / foreign claims as decision input.
## H2: no spread / wallet / wage in TF1802 decisions.


const ENV_FLAG := "M1B_TF_1802"
const PURPOSE_PICK := "TF1802_PICK"

## D-152／C-03: single param table for all 1802 trial literals (non-0/1).
## NEED unit = 船數 (Q2／A1). band4→3 ships, band3→1 ship.
## TOP_N = F3 weighted-pick pool. OUTBOUND_AGE_MAX = F4 carry window (days).
## SHARE_CEIL = 1 → Q=ceil(need/k); 0 → floor (unused; trial uses ceil).
const PARAM_TABLE := {
	"NEED_BAND4": 3,
	"NEED_BAND3": 1,
	"TOP_N": 5,
	"OUTBOUND_AGE_MAX": 28,
	"SHARE_CEIL": 1,
}

static var _checked: bool = false
static var _f0p: bool = false ## F0′ D-152⑧
static var _fl: bool = false ## L D-152⑨ local claims
static var _f1: bool = false
static var _f2: bool = false
static var _f3: bool = false
static var _f4: bool = false
static var _f5: bool = false
static var _f6: bool = false
## origin → {"dest|good" → used ship-claims this week}. Local only (H1／Q4／L).
static var _local_claims: Dictionary = {}
## port → Array[{dest,good,qty,day,voyage_days,ship_id}] outbound book (F4).
static var _outbound_at: Dictionary = {}
## ship_id → Array of outbound records carried (F4).
static var _carry: Dictionary = {}


static func begin_from_env() -> void:
	reset()
	_checked = false
	_parse_flags()


static func reset() -> void:
	_checked = false
	_f0p = false
	_fl = false
	_f1 = false
	_f2 = false
	_f3 = false
	_f4 = false
	_f5 = false
	_f6 = false
	_local_claims.clear()
	_outbound_at.clear()
	_carry.clear()


static func _parse_flags() -> void:
	_checked = true
	var s: String = String(OS.get_environment(ENV_FLAG)).strip_edges().to_upper()
	_f0p = false
	_fl = false
	_f1 = false
	_f2 = false
	_f3 = false
	_f4 = false
	_f5 = false
	_f6 = false
	if s.is_empty() or s == "0" or s == "OFF" or s == "NONE":
		return
	## Bitmask: bit0=F1 … bit5=F6, bit6=L, bit7=F0′ — or comma list.
	## ALL / F1-F6 = F1…F6; F0′／L opt-in (rematrix 戊=ALL,F0').
	var as_int: bool = true
	for ch in s:
		if ch < "0" or ch > "9":
			as_int = false
			break
	if as_int:
		var mask: int = int(s)
		_f1 = (mask & 1) != 0
		_f2 = (mask & 2) != 0
		_f3 = (mask & 4) != 0
		_f4 = (mask & 8) != 0
		_f5 = (mask & 16) != 0
		_f6 = (mask & 32) != 0
		_fl = (mask & 64) != 0
		_f0p = (mask & 128) != 0
	else:
		for part_v in s.replace(";", ",").replace(" ", ",").split(","):
			var p: String = String(part_v).strip_edges()
			## Normalize unicode prime ′ (U+2032) to ASCII for F0′.
			p = p.replace("′", "'").replace("＇", "'")
			if p == "ALL" or p == "F1-F6" or p == "F1..F6":
				_f1 = true
				_f2 = true
				_f3 = true
				_f4 = true
				_f5 = true
				_f6 = true
			elif p == "F1" or p == "1":
				_f1 = true
			elif p == "F2" or p == "2":
				_f2 = true
			elif p == "F3" or p == "3":
				_f3 = true
			elif p == "F4" or p == "4":
				_f4 = true
			elif p == "F5" or p == "5":
				_f5 = true
			elif p == "F6" or p == "6":
				_f6 = true
			elif p == "L":
				_fl = true
			elif p == "F0'" or p == "F0P" or p == "F0PRIME":
				_f0p = true
	## F6 only if F5 on (brief).
	if _f6 and not _f5:
		_f6 = false
	## F2 implies local claims (share formula + L book).
	if _f2:
		_fl = true
	if is_any_on():
		print(
			(
				"TF_1802: enabled F0'=%s L=%s F1=%s F2=%s F3=%s F4=%s F5=%s F6=%s (D-152 trial)"
				% [
					str(_f0p),
					str(_fl),
					str(_f1),
					str(_f2),
					str(_f3),
					str(_f4),
					str(_f5),
					str(_f6),
				]
			)
		)


static func _ensure() -> void:
	if not _checked:
		_parse_flags()


static func is_any_on() -> bool:
	_ensure()
	return _f0p or _fl or _f1 or _f2 or _f3 or _f4 or _f5 or _f6


static func f0_prime() -> bool:
	## D-152⑧ F0′: stock0∧demand0 → floor mid (gated).
	_ensure()
	return _f0p


static func f_l() -> bool:
	## D-152⑨ L: origin-local claims book (no share formula unless F2).
	_ensure()
	return _fl


static func uses_local_claims() -> bool:
	## L and/or F2 — never week-global CAP as cross-port decision (H1).
	_ensure()
	return _fl or _f2


static func uses_share_formula() -> bool:
	## F2 only: Q=need/k. L alone uses arm CAP.
	_ensure()
	return _f2


static func f1() -> bool:
	_ensure()
	return _f1


static func f2() -> bool:
	_ensure()
	return _f2


static func f3() -> bool:
	_ensure()
	return _f3


static func f4() -> bool:
	_ensure()
	return _f4


static func f5() -> bool:
	_ensure()
	return _f5


static func f6() -> bool:
	_ensure()
	return _f6 and _f5


static func param(key: String) -> int:
	return int(PARAM_TABLE.get(key, 0))


static func on_week_rebuild(day: int) -> void:
	## Called from M1bTf1799._rebuild. Clears local weekly claims when L/F2.
	if not is_any_on():
		return
	if uses_local_claims():
		_local_claims.clear()
	if f4():
		_expire_outbound(day)


static func need_ships(band: int) -> int:
	## A1／D-152: ship-count need from dest band.
	if band == MarketPricer.BAND_VERY_HIGH:
		return param("NEED_BAND4")
	if band == MarketPricer.BAND_HIGH:
		return param("NEED_BAND3")
	return 0


static func supplier_k(origin: StringName, good: StringName, age_max: int) -> int:
	## F2: k = # ports on home board with good g band≤2 (incl home, ≥1). H1: intel at origin only.
	var k: int = 0
	if not PortRegistry.is_loaded() or not MarketPricer.is_loaded() or not GoodCatalog.is_loaded():
		return 1
	var gd: GoodDef = GoodCatalog.get_good(good)
	if gd == null or gd.base_price_li < 1:
		return 1
	var mid_home: float = MarketPricer.mid_price(origin, good)
	if mid_home > 0.0:
		var band_h: int = MarketPricer.indicator_band(mid_home / float(gd.base_price_li))
		if band_h <= MarketPricer.BAND_EQUILIBRIUM:
			k += 1
	var origin_s := String(origin)
	for pid_v in PortRegistry.all_ids():
		var d_s := String(pid_v)
		if d_s == origin_s:
			continue
		var board: Dictionary = IntelLedger.tf_public_board(
			origin, StringName(d_s), good, age_max
		)
		if board.is_empty() or int(board.get(IntelLedger.KEY_N, 0)) < 1:
			continue
		var cmid_v: Variant = board.get(IntelLedger.KEY_CONSENSUS_MID, null)
		if cmid_v == null or float(cmid_v) <= 0.0:
			continue
		var band_d: int = MarketPricer.indicator_band(float(cmid_v) / float(gd.base_price_li))
		if band_d <= MarketPricer.BAND_EQUILIBRIUM:
			k += 1
	if k < 1:
		k = 1
	return k


static func share_cap(origin: StringName, dest: StringName, good: StringName, band: int, age_max: int) -> int:
	## F2: Q = need/k (ceil when SHARE_CEIL=1); minus F4 in-transit at origin board.
	var need: int = need_ships(band)
	if f4():
		need = need - in_transit_ships(origin, dest, good)
	if need < 1:
		return 0
	var k: int = supplier_k(origin, good, age_max)
	var q: int = need / k
	if param("SHARE_CEIL") == 1 and need % k != 0:
		q += 1
	if q < 1:
		q = 1
	return q


static func local_claim_remaining(
	origin: StringName, dest: StringName, good: StringName, band: int, age_max: int
) -> int:
	## L/F2: per-origin remaining. Else week-global CAP (legacy TF).
	if not uses_local_claims():
		return M1bTf1799.claim_remaining(dest, good)
	var cap: int = 0
	if uses_share_formula():
		cap = share_cap(origin, dest, good, band, age_max)
	else:
		## L only: arm CAP (no need/k). H1: still origin-local book.
		cap = M1bTf1799.claim_cap()
		if f4():
			## In-transit still subtracts from effective remaining under L+F4.
			var transit: int = in_transit_ships(origin, dest, good)
			cap = cap - transit
			if cap < 0:
				cap = 0
	var used: int = int((_local_claims.get(String(origin), {}) as Dictionary).get(_pg(dest, good), 0))
	var n: int = cap - used
	if n < 0:
		return 0
	return n


static func add_local_claim(origin: StringName, dest: StringName, good: StringName) -> void:
	if not uses_local_claims():
		M1bTf1799.add_claim(dest, good)
		return
	var o := String(origin)
	if not _local_claims.has(o):
		_local_claims[o] = {}
	var key := _pg(dest, good)
	var bucket: Dictionary = _local_claims[o]
	bucket[key] = int(bucket.get(key, 0)) + 1
	## H1: global _claims is SC13 counter only — never decision input across ports.
	M1bTf1799.add_claim(dest, good)


static func release_local_claim(origin: StringName, dest: StringName, good: StringName) -> void:
	## Release at sell dest; origin may be unknown — release global always; local best-effort.
	M1bTf1799.release_claim(dest, good)
	if not uses_local_claims():
		return
	var key := _pg(dest, good)
	for o_v in _local_claims.keys():
		var bucket: Dictionary = _local_claims[o_v]
		if not bucket.has(key):
			continue
		var cur: int = int(bucket.get(key, 0)) - 1
		if cur < 1:
			bucket.erase(key)
		else:
			bucket[key] = cur


static func filter_ranking(origin: StringName, items: Array, age_max: int) -> Array:
	## L/F2: unlist when local remaining < 1. Else caller uses global CAP filter.
	if not uses_local_claims():
		return items
	var out: Array = []
	for item_v in items:
		var item: Dictionary = item_v
		var dest: StringName = StringName(item.get("dest", ""))
		var good: StringName = StringName(item.get("good", ""))
		var band: int = int(item.get("band", item.get("sev", 0)))
		if local_claim_remaining(origin, dest, good, band, age_max) < 1:
			continue
		out.append(item)
	return out


static func band_limited_qty_f1(port: StringName, good: StringName, free_cap: int, market_qty: int) -> int:
	## F1: max q with band_after ≤ EQUILIBRIUM (2); ≤ hold & stock.
	var hi_cap: int = mini(free_cap, market_qty)
	if hi_cap < 1:
		return 0
	var t0: int = Time.get_ticks_usec()
	var q1: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_BUY, 1)
	if q1.has(MarketPricer.KEY_ERROR):
		M1bTf1799.note_bsearch_usec(Time.get_ticks_usec() - t0)
		return 0
	var b1: int = int(q1.get(MarketPricer.KEY_BAND_AFTER, MarketPricer.BAND_EQUILIBRIUM))
	if b1 > MarketPricer.BAND_EQUILIBRIUM:
		M1bTf1799.note_bsearch_usec(Time.get_ticks_usec() - t0)
		return 0
	var lo: int = 1
	var hi: int = hi_cap + 1
	while lo + 1 < hi:
		var mid: int = floori((lo + hi) / 2)
		var qq: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_BUY, mid)
		if qq.has(MarketPricer.KEY_ERROR):
			hi = mid
			continue
		var bb: int = int(qq.get(MarketPricer.KEY_BAND_AFTER, MarketPricer.BAND_EQUILIBRIUM))
		if bb > MarketPricer.BAND_EQUILIBRIUM:
			hi = mid
		else:
			lo = mid
	M1bTf1799.note_bsearch_usec(Time.get_ticks_usec() - t0)
	return lo


static func home_band_ok(band_local: int) -> bool:
	## F1: exportable when home band ≤2; else legacy {0,1}.
	if f1():
		return band_local <= MarketPricer.BAND_EQUILIBRIUM
	return (
		band_local == MarketPricer.BAND_VERY_LOW or band_local == MarketPricer.BAND_LOW
	)


static func pick_weighted_listing(
	rng_seed: int, day: int, port: StringName, ship_id: StringName, ranking: Array
) -> Array:
	## F3: among top N by need, weighted pick; returns reordered ranking (picked first).
	## FRM-SYS23-10 purpose=TF1802_PICK keys seed,day,port,ship_id (item=ship_id).
	if not f3() or ranking.is_empty():
		return ranking
	var scored: Array = []
	for item_v in ranking:
		var item: Dictionary = item_v
		var band: int = int(item.get("band", item.get("sev", 0)))
		var n: int = need_ships(band)
		scored.append({"item": item, "need": n})
	scored.sort_custom(func(a, b):
		if int(a["need"]) != int(b["need"]):
			return int(a["need"]) > int(b["need"])
		var ia: Dictionary = a["item"]
		var ib: Dictionary = b["item"]
		if String(ia.get("dest", "")) != String(ib.get("dest", "")):
			return String(ia.get("dest", "")) < String(ib.get("dest", ""))
		return String(ia.get("good", "")) < String(ib.get("good", ""))
	)
	var top_n: int = param("TOP_N")
	var pool: Array = []
	var weight_sum: int = 0
	for i in range(mini(top_n, scored.size())):
		var row: Dictionary = scored[i]
		var w: int = int(row["need"])
		if w < 1:
			w = 1
		pool.append({"item": row["item"], "w": w})
		weight_sum += w
	if pool.is_empty() or weight_sum < 1:
		return ranking
	var der: int = Rng.derive_seed(
		rng_seed, day, String(port), String(ship_id), PURPOSE_PICK
	)
	var step: Array = Rng.next(der)
	var r: int = int(step[1])
	## uint64-ish abs mod weight_sum (C-08／FRM-SYS23-10).
	var u: int = r
	if u < 0:
		u = (-u) - 1
	var pick_i: int = u % weight_sum
	var acc: int = 0
	var chosen: Dictionary = pool[0]["item"]
	for row2 in pool:
		acc += int(row2["w"])
		if pick_i < acc:
			chosen = row2["item"]
			break
	var out: Array = [chosen]
	for item2_v in ranking:
		var item2: Dictionary = item2_v
		if (
			String(item2.get("dest", "")) == String(chosen.get("dest", ""))
			and String(item2.get("good", "")) == String(chosen.get("good", ""))
		):
			continue
		out.append(item2)
	return out


static func record_outbound(
	origin: StringName,
	dest: StringName,
	good: StringName,
	qty: int,
	day: int,
	voyage_days: int,
	ship_id: StringName
) -> void:
	if not f4():
		return
	var rec := {
		"dest": String(dest),
		"good": String(good),
		"qty": qty,
		"day": day,
		"voyage_days": voyage_days,
		"ship_id": String(ship_id),
	}
	var o := String(origin)
	if not _outbound_at.has(o):
		_outbound_at[o] = []
	(_outbound_at[o] as Array).append(rec)
	## Carrier: this ship + any other docked ACT-TR at origin carries last 28d book.
	_carry[String(ship_id)] = _snapshot_outbound(o, day)
	_hand_carry_to_docked(origin, day)


static func _snapshot_outbound(origin_s: String, day: int) -> Array:
	var age_max: int = param("OUTBOUND_AGE_MAX")
	var src: Array = _outbound_at.get(origin_s, [])
	var out: Array = []
	for rec_v in src:
		var rec: Dictionary = rec_v
		var d0: int = int(rec.get("day", 0))
		if day - d0 < 0 or day - d0 > age_max:
			continue
		out.append(rec.duplicate(true))
	return out


static func _hand_carry_to_docked(origin: StringName, day: int) -> void:
	if not ShipRegistry.is_loaded() or not TraderRegistry.is_loaded():
		return
	var snap: Array = _snapshot_outbound(String(origin), day)
	var origin_s := String(origin)
	for tid_v in TraderRegistry.all_trader_ids():
		var tv: Variant = TraderRegistry.get_trader(tid_v)
		if typeof(tv) != TYPE_DICTIONARY:
			continue
		var acct: StringName = StringName((tv as Dictionary).get("account_id", &""))
		if not String(acct).begins_with("ACT-TR-"):
			continue
		for sid_v in ShipRegistry.ship_ids(acct):
			var info: Dictionary = ShipRegistry.ship_info(sid_v)
			if info.is_empty():
				continue
			if StringName(info.get("state", &"")) != Ship.STATE_DOCKED:
				continue
			if String(info.get("port_id", "")) != origin_s:
				continue
			_carry[String(sid_v)] = snap.duplicate(true)


static func on_ship_arrive_publish(ship_id: StringName, port: StringName, day: int) -> int:
	## F4: deliver carried outbound into arrival port board (receiver view).
	## Returns published record count (0 if none) — probe may record; no decision change.
	if not f4():
		return 0
	var sid := String(ship_id)
	if not _carry.has(sid):
		return 0
	var bag: Array = _carry[sid]
	_carry.erase(sid)
	var p := String(port)
	if not _outbound_at.has(p):
		_outbound_at[p] = []
	var bucket: Array = _outbound_at[p]
	for rec_v in bag:
		var rec: Dictionary = rec_v.duplicate(true)
		## Stamp publish day for age; keep original depart day in "day".
		rec["published_day"] = day
		bucket.append(rec)
	_expire_outbound(day)
	return bag.size()


static func in_transit_ships(at_port: StringName, dest: StringName, good: StringName) -> int:
	## Count outbound ship records visible at at_port for dest|good (F4 subtract from need).
	if not f4():
		return 0
	var today: int = Clock.day if Clock != null else 0
	var age_max: int = param("OUTBOUND_AGE_MAX")
	var dest_s := String(dest)
	var good_s := String(good)
	var n: int = 0
	var seen: Dictionary = {}
	for rec_v in _outbound_at.get(String(at_port), []):
		var rec: Dictionary = rec_v
		if String(rec.get("dest", "")) != dest_s or String(rec.get("good", "")) != good_s:
			continue
		var d0: int = int(rec.get("day", 0))
		var voyage: int = int(rec.get("voyage_days", 0))
		## Expire after depart+voyage or 28d.
		if voyage > 0 and today > d0 + voyage:
			continue
		if today - d0 > age_max:
			continue
		var sid: String = String(rec.get("ship_id", ""))
		if sid.is_empty() or seen.has(sid):
			continue
		seen[sid] = true
		n += 1
	return n


static func _expire_outbound(day: int) -> void:
	var age_max: int = param("OUTBOUND_AGE_MAX")
	for p_v in _outbound_at.keys():
		var kept: Array = []
		for rec_v in _outbound_at[p_v]:
			var rec: Dictionary = rec_v
			var d0: int = int(rec.get("day", 0))
			var voyage: int = int(rec.get("voyage_days", 0))
			if voyage > 0 and day > d0 + voyage:
				continue
			if day - d0 > age_max:
				continue
			kept.append(rec)
		_outbound_at[p_v] = kept


static func sell_qty_to_equilibrium(port: StringName, good: StringName, hold_qty: int) -> int:
	## F5: min qty such that band_after ≤ EQUILIBRIUM (2). If already ≤2 → 0 (→ F6).
	if hold_qty < 1:
		return 0
	if not GoodCatalog.is_loaded() or not MarketPricer.is_loaded():
		return hold_qty
	var gd: GoodDef = GoodCatalog.get_good(good)
	if gd == null or gd.base_price_li < 1:
		return hold_qty
	var mid: float = MarketPricer.mid_price(port, good)
	if mid <= 0.0:
		return hold_qty
	var band_now: int = MarketPricer.indicator_band(mid / float(gd.base_price_li))
	if band_now <= MarketPricer.BAND_EQUILIBRIUM:
		return 0
	var t0: int = Time.get_ticks_usec()
	var min_ok: int = 0
	var lo: int = 1
	var hi: int = hold_qty + 1
	while lo < hi:
		var mid_q: int = floori((lo + hi) / 2)
		var qq: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_SELL, mid_q)
		if qq.has(MarketPricer.KEY_ERROR):
			hi = mid_q
			continue
		var bb: int = int(qq.get(MarketPricer.KEY_BAND_AFTER, MarketPricer.BAND_VERY_HIGH))
		if bb <= MarketPricer.BAND_EQUILIBRIUM:
			min_ok = mid_q
			hi = mid_q
		else:
			lo = mid_q + 1
	M1bTf1799.note_bsearch_usec(Time.get_ticks_usec() - t0)
	if min_ok < 1:
		## Cannot reach ≤2 even with full sell — sell all.
		return hold_qty
	return min_ok


static func pick_reroute_dest(
	here: StringName, origin: StringName, good: StringName, age_max: int
) -> StringName:
	## F6: max need among band 3/4 on **this** port board (excl origin & here).
	if not f6():
		return &""
	var ranking: Array = M1bTf1799.raw_ranking_for(here)
	if uses_local_claims():
		ranking = filter_ranking(here, ranking, age_max)
	var here_s := String(here)
	var origin_s := String(origin)
	var good_s := String(good)
	var best_dest := &""
	var best_need: int = -1
	for item_v in ranking:
		var item: Dictionary = item_v
		var d_s := String(item.get("dest", ""))
		var g_s := String(item.get("good", ""))
		if g_s != good_s:
			continue
		if d_s == here_s or d_s == origin_s or d_s.is_empty():
			continue
		var band: int = int(item.get("band", item.get("sev", 0)))
		if band != MarketPricer.BAND_HIGH and band != MarketPricer.BAND_VERY_HIGH:
			continue
		var n: int = need_ships(band)
		if f4():
			n = n - in_transit_ships(here, StringName(d_s), good)
		if n > best_need or (n == best_need and (best_dest == &"" or d_s < String(best_dest))):
			best_need = n
			best_dest = StringName(d_s)
	if best_need < 1:
		return &""
	return best_dest


static func _pg(dest: StringName, good: StringName) -> String:
	return "%s|%s" % [String(dest), String(good)]
