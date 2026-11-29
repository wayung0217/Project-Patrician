class_name M1bOrac1797
extends RefCounted
## 17-97 Lane ORAC: gated by env M1B_ORAC_1797 in {O1,O2,O3,O3u}.
## Empty/unset = OFF (C6: must not change INT outputs).


const ENV_FLAG := "M1B_ORAC_1797"
const REQUESTER_SYS23 := &"SYS-23"
const PRM_PPM_SCALE := "PRM-SYS06-PPM_SCALE"
const PRM_SHIP_MIX := "PRM-SYS17-SHIP_MIX"
const PRM_CAPACITY := "PRM-SYS13-CAPACITY"
const PRM_SHALLOW := "PRM-SYS17-SHALLOW_SHARE_PPM"
const PRM_START_CASH := "PRM-SYS17-START_CASH"
const PRM_ARREARS := "PRM-SYS05-ARREARS_SEASONS_TO_BANKRUPT"

static var _checked: bool = false
static var _arm: String = ""
## dest|good → claimed qty (in-transit + same-day assigns)
static var _claimed: Dictionary = {}
static var _day_seeded: int = -1
static var _fleet_cap_cached: int = -1


static func reset() -> void:
	_checked = false
	_arm = ""
	_claimed.clear()
	_day_seeded = -1
	_fleet_cap_cached = -1


static func arm() -> String:
	if not _checked:
		_checked = true
		_arm = String(OS.get_environment(ENV_FLAG)).strip_edges()
		if not _arm.is_empty():
			print("ORAC_1797: arm=%s" % _arm)
	return _arm


static func is_off() -> bool:
	return arm().is_empty()


static func is_omniscient() -> bool:
	var a: String = arm()
	return a == "O1" or a == "O2"


static func is_relocator() -> bool:
	var a: String = arm()
	return a == "O3" or a == "O3u"


static func is_o3u() -> bool:
	return arm() == "O3u"


static func apply_scenario_overrides(scenario: Dictionary) -> void:
	## O2: START_CASH ×10 + arrears never-bankrupt. O3/O3u: TRADERS=false.
	var a: String = arm()
	if a.is_empty():
		return
	var layers: Dictionary = scenario.get("layers", {}) as Dictionary
	var overrides: Dictionary = scenario.get("overrides", {}) as Dictionary
	if a == "O2":
		var cur: int = int(overrides.get(PRM_START_CASH, 1000000))
		overrides[PRM_START_CASH] = cur * 10
		overrides[PRM_ARREARS] = 999999
		scenario["overrides"] = overrides
		print("ORAC_1797 O2: START_CASH=%s ARREARS=%s" % [str(overrides[PRM_START_CASH]), str(overrides[PRM_ARREARS])])
	if a == "O3" or a == "O3u":
		layers["TRADERS"] = false
		layers["RELOCATE"] = false
		scenario["layers"] = layers
		print("ORAC_1797 %s: TRADERS=false RELOCATE=false" % a)


static func begin_day(day: int, traders: Dictionary) -> void:
	## Seed in-transit claims; call once per day before omniscient ship loop.
	if not is_omniscient():
		return
	if _day_seeded == day:
		return
	_day_seeded = day
	_claimed.clear()
	if not GoodCatalog.is_loaded():
		return
	var goods: PackedStringArray = GoodCatalog.all_ids()
	for tid_k in traders.keys():
		var t: Dictionary = traders[tid_k]
		if bool(t.get("retired", false)):
			continue
		var plans: Dictionary = t.get("plans", {}) as Dictionary
		for sid_v in t.get("ship_ids", []):
			var sid: StringName = sid_v
			var info: Dictionary = ShipRegistry.ship_info(sid)
			if info.is_empty():
				continue
			var state: StringName = StringName(info.get("state", &""))
			var hold: Dictionary = GoodsLedger.make_hold(String(sid), String(t["account_id"]))
			if state == Ship.STATE_SAILING:
				var dest: String = String(info.get("dest_port", ""))
				if dest.is_empty():
					continue
				for g in goods:
					var q: int = GoodsLedger.get_qty(hold, g)
					if q > 0:
						_claim_add(dest, String(g), q)
			elif state == Ship.STATE_DOCKED:
				var plan: Dictionary = plans.get(String(sid), {}) as Dictionary
				if StringName(plan.get("phase", &"")) != TradeEvaluator.PHASE_OUTBOUND:
					continue
				var to_p: String = String(plan.get("to_port", ""))
				var good: String = String(plan.get("good_id", ""))
				if to_p.is_empty() or good.is_empty():
					continue
				var q2: int = GoodsLedger.get_qty(hold, StringName(good))
				if q2 > 0:
					_claim_add(to_p, good, q2)


static func claim_after_assign(dest: String, good: String, qty: int) -> void:
	if qty > 0:
		_claim_add(dest, good, qty)


static func claimed_qty(dest: String, good: String) -> int:
	return int(_claimed.get(_ck(dest, good), 0))


static func _ck(dest: String, good: String) -> String:
	return "%s|%s" % [dest, good]


static func _claim_add(dest: String, good: String, qty: int) -> void:
	var k: String = _ck(dest, good)
	_claimed[k] = int(_claimed.get(k, 0)) + qty


static func pick_omniscient_candidate(
	from_port: StringName,
	acct: StringName,
	sid: StringName,
	free_cap: int,
	voyage_days: Dictionary,
	can_enter: Callable,
	draft_ok: Callable
) -> Dictionary:
	## Returns best {port_id, good_id, qty, voyage_days, relief} or {}.
	var empty := {}
	if free_cap < 1:
		return empty
	if not GoodCatalog.is_loaded() or not PortRegistry.is_loaded():
		return empty
	var goods: Array = []
	for g in GoodCatalog.all_ids():
		goods.append(g)
	goods.sort_custom(func(a, b): return String(a) < String(b))
	var ports: Array = []
	for p in PortRegistry.all_ids():
		ports.append(p)
	ports.sort_custom(func(a, b): return String(a) < String(b))
	var afford_by_good: Dictionary = {}
	var best: Dictionary = {}
	var best_relief: int = 0
	for dest_v in ports:
		var dest: StringName = dest_v
		if String(dest) == String(from_port):
			continue
		if not bool(can_enter.call(acct, dest)):
			continue
		if not bool(draft_ok.call(sid, dest)):
			continue
		var days: int = int(voyage_days.get("%s|%s" % [String(from_port), String(dest)], 0))
		if days < 1:
			continue
		for good_v in goods:
			var good: StringName = good_v
			var weekly_from: int = 0
			var weekly_to: int = 0
			if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
				weekly_from = DemandModel.weekly_potential_demand(from_port, good)
				weekly_to = DemandModel.weekly_potential_demand(dest, good)
			if weekly_to < 1 or weekly_from < 1:
				continue
			var stock_from: int = GoodsLedger.get_qty(GoodsLedger.make_market(String(from_port)), good)
			var stock_to: int = GoodsLedger.get_qty(GoodsLedger.make_market(String(dest)), good)
			var surplus_head: int = stock_from - 6 * weekly_from
			if surplus_head < 1:
				continue
			var deficit_raw: int = 3 * weekly_to - stock_to
			if deficit_raw < 1:
				continue
			var deficit_rem: int = deficit_raw - claimed_qty(String(dest), String(good))
			if deficit_rem < 1:
				continue
			var afford: int = 0
			if afford_by_good.has(String(good)):
				afford = int(afford_by_good[String(good)])
			else:
				afford = CashLedger.max_affordable_qty(acct, from_port, good)
				afford_by_good[String(good)] = afford
			if afford < 1:
				continue
			var qty: int = afford
			if free_cap < qty:
				qty = free_cap
			if surplus_head < qty:
				qty = surplus_head
			if deficit_rem < qty:
				qty = deficit_rem
			if qty < 1:
				continue
			var relief: int = qty
			var take := false
			if best.is_empty() or relief > best_relief:
				take = true
			elif relief == best_relief:
				var bp: String = String(best["port_id"])
				var dp: String = String(dest)
				if dp < bp:
					take = true
				elif dp == bp:
					var bg: String = String(best["good_id"])
					var dg: String = String(good)
					if dg < bg:
						take = true
					elif dg == bg:
						if days < int(best["voyage_days"]):
							take = true
						elif days == int(best["voyage_days"]) and qty > int(best["qty"]):
							take = true
			if take:
				best_relief = relief
				best = {
					"port_id": dest,
					"good_id": good,
					"qty": qty,
					"voyage_days": days,
					"relief": relief,
					"daily_profit_li": 0,
					"buy_cost_li": 0,
					"sell_revenue_li": 0,
				}
	return best


static func fleet_capacity_sum() -> int:
	if _fleet_cap_cached >= 0:
		return _fleet_cap_cached
	var mix_v: Variant = Params.get_value(StringName(PRM_SHIP_MIX))
	var cap_map: Dictionary = Params.get_value(StringName(PRM_CAPACITY))
	var shallow: int = Params.get_int(StringName(PRM_SHALLOW))
	var ppm: int = Params.get_int(StringName(PRM_PPM_SCALE))
	if ppm < 1:
		ppm = 1
	var total_ships: int = 0
	if typeof(mix_v) == TYPE_ARRAY or typeof(mix_v) == TYPE_PACKED_INT32_ARRAY:
		for x in mix_v:
			total_ships += int(x)
	var sum: int = 0
	for k in range(total_ships):
		var t: String = _ship_type_for_index(k, shallow, ppm)
		sum += int(cap_map.get(t, 0))
	_fleet_cap_cached = sum
	print("ORAC_1797: fleet_capacity_sum=%s ships=%s" % [str(sum), str(total_ships)])
	return sum


static func _ship_type_for_index(k: int, shallow_share_ppm: int, ppm_scale: int) -> String:
	var cur: int = _ceili_mul_div(k + 1, shallow_share_ppm, ppm_scale)
	var prev: int = _ceili_mul_div(k, shallow_share_ppm, ppm_scale)
	if cur - prev == 1:
		return "SH-01"
	return "SH-03"


static func _ceili_mul_div(n: int, num: int, den: int) -> int:
	if den <= 0:
		return 0
	return int(ceil(float(n) * float(num) / float(den)))


static func port_waypoint_distance(from_p: String, to_p: String) -> int:
	if from_p == to_p:
		return 0
	if not SeaLanes.is_loaded():
		return 0
	var path: Array = SeaLanes.path(from_p, to_p)
	if path.is_empty():
		return 0
	var wp: int = 0
	for hop_v in path:
		wp += SeaLanes.waypoints(String((hop_v as Dictionary).get("lane_id", "")))
	return wp


static func run_day_relocator(acc: SimTransferAcc = null) -> Dictionary:
	## O3 budgeted threshold moves; O3u unbounded FRM-SYS23-04 f=1 flatten.
	if is_o3u():
		return _run_o3u(acc)
	return _run_o3_budgeted(acc)


static func _run_o3_budgeted(acc: SimTransferAcc) -> Dictionary:
	var budget: int = fleet_capacity_sum() ## ×2×0.5 → ×1
	var goods: PackedStringArray = GoodCatalog.all_ids()
	var ports: PackedStringArray = PortRegistry.all_ids()
	var port_list: Array = []
	for p in ports:
		port_list.append(String(p))
	port_list.sort()
	var move_count: int = 0
	var budget_left: int = budget
	## Repeat greedy until stuck.
	while budget_left > 0:
		var best: Dictionary = {}
		var best_qty: int = 0
		var best_cost: int = 0
		for gi in range(goods.size()):
			var good_s: String = String(goods[gi])
			var good: StringName = StringName(good_s)
			for fi in range(port_list.size()):
				var from_s: String = String(port_list[fi])
				var weekly_f: int = DemandModel.weekly_potential_demand(StringName(from_s), good)
				if weekly_f < 1:
					continue
				var stock_f: int = GoodsLedger.get_qty(GoodsLedger.make_market(from_s), good)
				var export_max: int = stock_f - 6 * weekly_f
				if export_max < 1:
					continue
				for ti in range(port_list.size()):
					var to_s: String = String(port_list[ti])
					if to_s == from_s:
						continue
					var weekly_t: int = DemandModel.weekly_potential_demand(StringName(to_s), good)
					if weekly_t < 1:
						continue
					var stock_t: int = GoodsLedger.get_qty(GoodsLedger.make_market(to_s), good)
					var import_max: int = 3 * weekly_t - stock_t
					if import_max < 1:
						continue
					var dist: int = port_waypoint_distance(from_s, to_s)
					if dist < 1:
						continue
					var qty: int = export_max if export_max < import_max else import_max
					var max_by_budget: int = budget_left / dist
					if max_by_budget < qty:
						qty = max_by_budget
					if qty < 1:
						continue
					var take := false
					if best.is_empty() or qty > best_qty:
						take = true
					elif qty == best_qty:
						if from_s < String(best["from"]):
							take = true
						elif from_s == String(best["from"]):
							if to_s < String(best["to"]):
								take = true
							elif to_s == String(best["to"]) and good_s < String(best["good"]):
								take = true
					if take:
						best_qty = qty
						best_cost = qty * dist
						best = {"from": from_s, "to": to_s, "good": good_s, "qty": qty}
		if best.is_empty():
			break
		var applied: Dictionary = _apply_move(
			String(best["from"]), String(best["to"]), String(best["good"]), int(best["qty"]), acc
		)
		if not bool(applied.get("ok", false)):
			return applied
		move_count += 1
		budget_left -= best_cost
	return {"ok": true, "error": "", "move_count": move_count, "budget": budget, "budget_left": budget_left}


static func _run_o3u(acc: SimTransferAcc) -> Dictionary:
	var ppm_scale: int = Params.get_int(PRM_PPM_SCALE)
	var f_ppm: int = ppm_scale ## relocate_f = 1.0
	var goods: PackedStringArray = GoodCatalog.all_ids()
	var ports: PackedStringArray = PortRegistry.all_ids()
	var move_count: int = 0
	for gi in range(goods.size()):
		var good_s: String = String(goods[gi])
		var stocks: Dictionary = {}
		var pots: Dictionary = {}
		for pi in range(ports.size()):
			var pid: String = String(ports[pi])
			var mkt: Dictionary = GoodsLedger.make_market(pid)
			stocks[pid] = GoodsLedger.get_qty(mkt, StringName(good_s))
			pots[pid] = DemandModel.weekly_potential_demand(StringName(pid), StringName(good_s))
		var plan: Dictionary = SimRelocator.plan_one_good(stocks, pots, f_ppm, ppm_scale)
		if not bool(plan.get("ok", false)):
			return {
				"ok": false,
				"error": String(plan.get("error", "ORAC O3u plan failed")),
				"move_count": move_count,
			}
		for mv_v in plan["moves"]:
			var mv: Dictionary = mv_v
			var qty: int = int(mv["qty"])
			if qty <= 0:
				continue
			var applied: Dictionary = _apply_move(String(mv["from"]), String(mv["to"]), good_s, qty, acc)
			if not bool(applied.get("ok", false)):
				return applied
			move_count += 1
	return {"ok": true, "error": "", "move_count": move_count}


static func _apply_move(from_s: String, to_s: String, good_s: String, qty: int, acc: SimTransferAcc) -> Dictionary:
	var from_c: Dictionary = GoodsLedger.make_market(from_s)
	var to_c: Dictionary = GoodsLedger.make_market(to_s)
	var seq: int = GoodsLedger.transfer(
		from_c,
		to_c,
		StringName(good_s),
		qty,
		GoodsLedger.REASON_SIM_RELOCATE,
		REQUESTER_SYS23
	)
	if seq <= 0:
		var le: Dictionary = GoodsLedger.last_error()
		return {"ok": false, "error": "ORAC relocate transfer failed %s" % str(le), "move_count": 0}
	if acc != null:
		acc.note_relocate(from_s, to_s, good_s, qty)
	return {"ok": true, "error": ""}
