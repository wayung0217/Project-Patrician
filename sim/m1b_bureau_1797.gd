class_name M1bBureau1797
extends RefCounted
## 17-97 Lane BUREAU experiment (exp-1797-bureau). Gated by env M1B_BUREAU_1797.
## 0／unset＝off（C6: product CSVs must match INT minus elapsed_ms）.
## 1＝arm BU（ACT-BUREAU + 24×SH-03 + weekly W2 min-cost assign）. Traders unchanged.


const ENV_FLAG := "M1B_BUREAU_1797"
const ENV_OUT := "M1B_BUREAU_1797_OUT"
const ACCOUNT_ID := &"ACT-BUREAU"
const REQUESTER := &"SYS-17-BUREAU-1797"
const SHIP_TYPE := &"SH-03"
const SHIP_COUNT := 24
const GRANT_MULT := 10
const SHORTAGE_WEEKS := 3
const SURPLUS_WEEKS := 6
const MICRO := 1000
const MAX_AUGMENT := 256
const PRM_DAYS_PER_WEEK := "PRM-SYS04-DAYS_PER_WEEK"
const PRM_WEEKS_SCALE := "PRM-SYS15-WEEKS_SCALE"
const PRM_START_CASH := "PRM-SYS17-START_CASH"
const PRM_CAPACITY := "PRM-SYS13-CAPACITY"
const PRM_CREW := "PRM-SYS13-CREW"
const PRM_TPW := "PRM-SYS13-TICKS_PER_WAYPOINT"
const PRM_TICKS_PER_DAY := "PRM-SYS00-TICKS_PER_DAY"
## PT-05／PT-10 draft_limit_class=1 — SH-03 (draft 2) cannot enter at base.
const ENTERABLE := [
	"PT-01", "PT-02", "PT-03", "PT-04", "PT-06", "PT-07", "PT-08", "PT-09",
	"PT-11", "PT-12", "PT-13", "PT-14", "PT-15", "PT-16",
]
const INT_FLEET_CAP_DAN := 36250
const BUREAU_CAP_DAN := 6000 ## 24×250

static var _checked: bool = false
static var _arm: int = 0
static var _out_dir: String = ""
static var _booted: bool = false
static var _wp: Dictionary = {} ## "from|to" → waypoints
static var _claims: Dictionary = {} ## "dest|good" → int
static var _remaining: Dictionary = {} ## "src|dst|good" → qty left this week
static var _plans: Dictionary = {} ## ship_id → {phase,from,to,good,qty}
static var _ship_ids: Array = [] ## StringName list
static var _rebuild_day: int = -1
static var _day_assign: int = 0
static var _day_sail: int = 0
static var _day_sell: int = 0
static var _day_msec: int = 0
static var _log_lines: Array = []
static var _finished: bool = false
static var _flow_snip: Array = []


static func arm() -> int:
	if not _checked:
		_checked = true
		var s: String = String(OS.get_environment(ENV_FLAG)).strip_edges()
		_arm = 1 if s == "1" else 0
		_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
		if _arm > 0:
			print(
				(
					"BUREAU_1797: enabled arm=%d cap_ratio=%d/%d out=%s"
					% [
						_arm,
						BUREAU_CAP_DAN,
						INT_FLEET_CAP_DAN,
						_out_dir if not _out_dir.is_empty() else "(stdout-only)",
					]
				)
			)
	return _arm


static func is_on() -> bool:
	return arm() > 0


static func begin_from_env() -> void:
	reset()
	_checked = false
	if not is_on():
		return
	_ensure_wp()


static func reset() -> void:
	_checked = false
	_arm = 0
	_out_dir = ""
	_booted = false
	_wp.clear()
	_claims.clear()
	_remaining.clear()
	_plans.clear()
	_ship_ids.clear()
	_rebuild_day = -1
	_day_assign = 0
	_day_sail = 0
	_day_sell = 0
	_day_msec = 0
	_log_lines.clear()
	_flow_snip.clear()
	_finished = false


static func capacity_ratio_text() -> String:
	## BU4: bureau hold / INT fleet capacity.
	return "%d/%d" % [BUREAU_CAP_DAN, INT_FLEET_CAP_DAN]


static func boot_after_sim_boot() -> void:
	## Call once after successful SimLoop.boot when arm on.
	if not is_on():
		return
	if _booted:
		return
	_booted = true
	_ensure_wp()
	if not CashLedger.is_loaded() or not ShipRegistry.is_loaded() or not Params.is_loaded():
		push_error("m1b_bureau_1797: boot deps not loaded")
		return
	if CashLedger.has_account(ACCOUNT_ID):
		push_error("m1b_bureau_1797: ACT-BUREAU already exists")
		return
	var rc: Error = CashLedger.create_account(ACCOUNT_ID, Account.Kind.ACTOR)
	if rc != OK:
		push_error("m1b_bureau_1797: create_account failed")
		return
	var start_cash: int = Params.get_int(StringName(PRM_START_CASH))
	var grant: int = SHIP_COUNT * start_cash * GRANT_MULT
	if grant < 1:
		push_error("m1b_bureau_1797: grant < 1")
		return
	var err: Error = CashLedger.post(
		[
			CashLedger.make_entry(CashLedger.ID_SOURCE, 0 - grant),
			CashLedger.make_entry(ACCOUNT_ID, grant),
		],
		CashLedger.REASON_GENESIS_CASH,
		REQUESTER
	)
	if err != OK:
		push_error("m1b_bureau_1797: SOURCE grant failed")
		return
	var crew_map: Dictionary = Params.get_value(StringName(PRM_CREW))
	var crew_n: int = int(crew_map.get(String(SHIP_TYPE), 8))
	if crew_n < 1:
		crew_n = 8
	_ship_ids.clear()
	for i in range(SHIP_COUNT):
		var port_s: String = String(ENTERABLE[i % ENTERABLE.size()])
		var sid: StringName = ShipRegistry.spawn_docked_ship(
			SHIP_TYPE, ACCOUNT_ID, StringName(port_s), crew_n
		)
		if String(sid).is_empty():
			push_error("m1b_bureau_1797: spawn failed i=%d port=%s" % [i, port_s])
			continue
		_ship_ids.append(sid)
	_ship_ids.sort_custom(func(a, b): return String(a) < String(b))
	print(
		(
			"BUREAU_1797_BOOT ships=%d grant=%d ratio=%s ports_rr=%d"
			% [_ship_ids.size(), grant, capacity_ratio_text(), ENTERABLE.size()]
		)
	)


static func on_after_tick_day(day: int) -> void:
	## After SimLoop.tick_day (traders already processed). Traders untouched.
	if not is_on():
		return
	if not _booted:
		boot_after_sim_boot()
	_day_assign = 0
	_day_sail = 0
	_day_sell = 0
	var t0: int = Time.get_ticks_msec()
	_process_sells()
	if _is_week_start(day):
		_rebuild_week(day)
	_assign_idle_ships()
	_day_msec = Time.get_ticks_msec() - t0
	var line := "%d,%d,%d,%d,%d,%d,%s\n" % [
		day,
		_arm,
		1 if _rebuild_day == day else 0,
		_day_msec,
		_day_assign,
		_day_sail,
		_day_sell,
	]
	_log_lines.append(line)
	print(
		(
			"BUREAU_1797 day=%d rebuild=%d msec=%d assign=%d sail=%d sell=%d ships=%d ratio=%s"
			% [
				day,
				1 if _rebuild_day == day else 0,
				_day_msec,
				_day_assign,
				_day_sail,
				_day_sell,
				_ship_ids.size(),
				capacity_ratio_text(),
			]
		)
	)


static func finish() -> void:
	if not is_on():
		return
	if _finished:
		return
	_finished = true
	if _out_dir.is_empty():
		print("BUREAU_1797: no M1B_BUREAU_1797_OUT; stdout only rows=%d" % _log_lines.size())
		return
	var abs_dir: String = _out_dir
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var body := "day,arm,rebuild,msec,assign,sail,sell\n"
	for row_v in _log_lines:
		body += String(row_v)
	var f := FileAccess.open(abs_dir.path_join("bureau-eval.csv"), FileAccess.WRITE)
	if f == null:
		push_error("m1b_bureau_1797: cannot write bureau-eval.csv")
		return
	f.store_string(body)
	f.close()
	var snip := "week_day,good,src,dst,qty,wp\n"
	for s_v in _flow_snip:
		snip += String(s_v)
	var f2 := FileAccess.open(abs_dir.path_join("bureau-flow-snip.csv"), FileAccess.WRITE)
	if f2 != null:
		f2.store_string(snip)
		f2.close()
	var meta := (
		"bureau_cap_dan=%d\nint_fleet_cap_dan=%d\nratio=%s\nships=%d\n"
		% [BUREAU_CAP_DAN, INT_FLEET_CAP_DAN, capacity_ratio_text(), _ship_ids.size()]
	)
	var f3 := FileAccess.open(abs_dir.path_join("bureau-capacity.txt"), FileAccess.WRITE)
	if f3 != null:
		f3.store_string(meta)
		f3.close()
	print("BUREAU_1797: wrote probe under %s rows=%d" % [abs_dir, _log_lines.size()])


static func _is_week_start(day: int) -> bool:
	if day < 1:
		return false
	if not Params.is_loaded() or not Params.has_prm(StringName(PRM_DAYS_PER_WEEK)):
		return false
	var dpw: int = Params.get_int(StringName(PRM_DAYS_PER_WEEK))
	if dpw < 1:
		return false
	return ((day - 1) % dpw) + 1 == 1


static func _process_sells() -> void:
	if not TradeDesk.is_loaded() or not GoodsLedger.is_loaded() or not ShipRegistry.is_loaded():
		return
	for sid_v in _ship_ids:
		var sid: StringName = sid_v
		var plan: Dictionary = _plans.get(String(sid), {}) as Dictionary
		if plan.is_empty():
			continue
		if StringName(plan.get("phase", &"")) != TradeEvaluator.PHASE_OUTBOUND:
			continue
		var info: Dictionary = ShipRegistry.ship_info(sid)
		if info.is_empty():
			continue
		if StringName(info.get("state", &"")) != Ship.STATE_DOCKED:
			continue
		var port: StringName = StringName(info.get("port_id", &""))
		var dest: StringName = StringName(plan.get("to", &""))
		if String(port) != String(dest):
			continue
		var good: StringName = StringName(plan.get("good", &""))
		var hold: Dictionary = GoodsLedger.make_hold(String(sid), String(ACCOUNT_ID))
		var hold_id: StringName = StringName(GoodsLedger.CONTAINER_ID_FMT_HOLD % String(sid))
		var qty: int = GoodsLedger.get_qty(hold, good)
		if qty < 1:
			_plans.erase(String(sid))
			continue
		var quote: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_SELL, qty)
		var preview: int = int(quote.get(MarketPricer.KEY_TOTAL_LI, 0))
		var seq: int = TradeDesk.execute_trade(
			ACCOUNT_ID, hold_id, port, good, MarketPricer.SIDE_SELL, qty, preview
		)
		if seq < 1:
			continue
		_release_claim(dest, good, qty)
		_plans.erase(String(sid))
		_day_sell += 1


static func _rebuild_week(day: int) -> void:
	_rebuild_day = day
	_remaining.clear()
	_seed_claims_from_fleet()
	_ensure_wp()
	if not PortRegistry.is_loaded() or not GoodCatalog.is_loaded() or not IntelLedger.is_loaded():
		return
	var ports: Array = []
	for p in PortRegistry.all_ids():
		ports.append(String(p))
	ports.sort()
	var goods: Array = []
	for g in GoodCatalog.all_ids():
		goods.append(String(g))
	goods.sort()
	var scale: int = 1
	if Params.has_prm(StringName(PRM_WEEKS_SCALE)):
		scale = Params.get_int(StringName(PRM_WEEKS_SCALE))
	if scale < 1:
		scale = 1
	var snip_n: int = 0
	for g_s in goods:
		var g: StringName = StringName(g_s)
		var surplus: Dictionary = {} ## port → qty
		var deficit: Dictionary = {}
		for p_s in ports:
			var p: StringName = StringName(p_s)
			var weekly: int = 0
			if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
				weekly = DemandModel.weekly_potential_demand(p, g)
			## Surplus from REAL stock (loadable).
			var real_stock: int = 0
			if GoodsLedger.is_loaded():
				real_stock = GoodsLedger.get_qty(GoodsLedger.make_market(p_s), g)
			var sur: int = real_stock - SURPLUS_WEEKS * weekly
			if sur > 0:
				surplus[p_s] = sur
			## Shortage from I1 reports (BOARD口径).
			if weekly < 1:
				continue
			var board: Dictionary = IntelLedger.i1_merged_board(p, g)
			var inferred: int = 0
			if not board.is_empty() and int(board.get(IntelLedger.KEY_N, 0)) > 0:
				var weeks_x: Variant = board.get(IntelLedger.KEY_CONSENSUS_WEEKS, null)
				if weeks_x != null and typeof(weeks_x) == TYPE_INT:
					inferred = int((int(weeks_x) * weekly) / scale)
			var raw: int = SHORTAGE_WEEKS * weekly - inferred
			if raw < 0:
				raw = 0
			var net: int = raw - int(_claims.get(_pg(p, g), 0))
			if net > 0:
				deficit[p_s] = net
		var flows: Dictionary = _min_cost_flow(surplus, deficit)
		for k_v in flows.keys():
			var k: String = String(k_v)
			var qty: int = int(flows[k])
			if qty < 1:
				continue
			var parts: PackedStringArray = k.split("|")
			if parts.size() != 2:
				continue
			var src: String = parts[0]
			var dst: String = parts[1]
			var fk := "%s|%s|%s" % [src, dst, g_s]
			_remaining[fk] = qty
			if snip_n < 64:
				var wp: int = int(_wp.get("%s|%s" % [src, dst], 0))
				_flow_snip.append("%d,%s,%s,%s,%d,%d\n" % [day, g_s, src, dst, qty, wp])
				snip_n += 1


static func _seed_claims_from_fleet() -> void:
	_claims.clear()
	if not GoodsLedger.is_loaded() or not ShipRegistry.is_loaded() or not GoodCatalog.is_loaded():
		return
	var goods: PackedStringArray = GoodCatalog.all_ids()
	for sid_v in _ship_ids:
		var sid: StringName = sid_v
		var info: Dictionary = ShipRegistry.ship_info(sid)
		if info.is_empty():
			continue
		var hold: Dictionary = GoodsLedger.make_hold(String(sid), String(ACCOUNT_ID))
		var state: StringName = StringName(info.get("state", &""))
		if state == Ship.STATE_SAILING:
			var dest: String = String(info.get("dest_port", ""))
			if dest.is_empty():
				continue
			for g in goods:
				var q: int = GoodsLedger.get_qty(hold, g)
				if q > 0:
					_add_claim(StringName(dest), g, q)
		elif state == Ship.STATE_DOCKED:
			var plan: Dictionary = _plans.get(String(sid), {}) as Dictionary
			if StringName(plan.get("phase", &"")) != TradeEvaluator.PHASE_OUTBOUND:
				continue
			var to_p: String = String(plan.get("to", ""))
			var good: String = String(plan.get("good", ""))
			if to_p.is_empty() or good.is_empty():
				continue
			var q2: int = GoodsLedger.get_qty(hold, StringName(good))
			if q2 > 0:
				_add_claim(StringName(to_p), StringName(good), q2)


static func _assign_idle_ships() -> void:
	if _remaining.is_empty():
		return
	if not TradeDesk.is_loaded() or not ShipRegistry.is_loaded() or not CashLedger.is_loaded():
		return
	var cap_map: Dictionary = Params.get_value(StringName(PRM_CAPACITY))
	var hold_cap: int = int(cap_map.get(String(SHIP_TYPE), 250))
	if hold_cap < 1:
		hold_cap = 250
	for sid_v in _ship_ids:
		var sid: StringName = sid_v
		if _plans.has(String(sid)):
			continue
		var info: Dictionary = ShipRegistry.ship_info(sid)
		if info.is_empty():
			continue
		if StringName(info.get("state", &"")) != Ship.STATE_DOCKED:
			continue
		var from_port: StringName = StringName(info.get("port_id", &""))
		var from_s: String = String(from_port)
		## Pick max remaining flow with src==present port.
		var best_k: String = ""
		var best_qty: int = 0
		var best_dst: String = ""
		var best_good: String = ""
		for k_v in _remaining.keys():
			var k: String = String(k_v)
			var qty: int = int(_remaining[k])
			if qty < 1:
				continue
			var parts: PackedStringArray = k.split("|")
			if parts.size() != 3:
				continue
			if parts[0] != from_s:
				continue
			var take := false
			if best_k.is_empty() or qty > best_qty:
				take = true
			elif qty == best_qty:
				if parts[1] < best_dst:
					take = true
				elif parts[1] == best_dst and parts[2] < best_good:
					take = true
			if take:
				best_k = k
				best_qty = qty
				best_dst = parts[1]
				best_good = parts[2]
		if best_k.is_empty() or best_qty < 1:
			continue
		var dest: StringName = StringName(best_dst)
		var good: StringName = StringName(best_good)
		## Draft／path.
		if int(_wp.get("%s|%s" % [from_s, best_dst], 0)) < 1:
			continue
		var ship_draft: int = int(ShipRegistry.SHIP_DRAFT.get(String(SHIP_TYPE), 2))
		var dest_draft: int = ShipRegistry.port_draft(dest)
		if dest_draft < ship_draft:
			continue
		var hold: Dictionary = GoodsLedger.make_hold(String(sid), String(ACCOUNT_ID))
		var hold_id: StringName = StringName(GoodsLedger.CONTAINER_ID_FMT_HOLD % String(sid))
		var used: int = 0
		if GoodCatalog.is_loaded():
			for g in GoodCatalog.all_ids():
				used += GoodsLedger.get_qty(hold, g)
		var free_cap: int = hold_cap - used
		if free_cap < 1:
			continue
		var market_qty: int = GoodsLedger.get_qty(GoodsLedger.make_market(from_s), good)
		if market_qty < 1:
			continue
		var weekly_o: int = 0
		if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
			weekly_o = DemandModel.weekly_potential_demand(from_port, good)
		var surplus_head: int = market_qty - SURPLUS_WEEKS * weekly_o
		if surplus_head < 1:
			continue
		var afford: int = CashLedger.max_affordable_qty(ACCOUNT_ID, from_port, good)
		if afford < 1:
			continue
		var qty: int = best_qty
		if free_cap < qty:
			qty = free_cap
		if market_qty < qty:
			qty = market_qty
		if surplus_head < qty:
			qty = surplus_head
		if afford < qty:
			qty = afford
		if qty < 1:
			continue
		var buy: Dictionary = MarketPricer.quote(from_port, good, MarketPricer.SIDE_BUY, qty)
		var preview: int = int(buy.get(MarketPricer.KEY_TOTAL_LI, 0))
		var seq: int = TradeDesk.execute_trade(
			ACCOUNT_ID, hold_id, from_port, good, MarketPricer.SIDE_BUY, qty, preview
		)
		if seq < 1:
			continue
		var arrival: int = ShipRegistry.sail(ACCOUNT_ID, sid, dest)
		if arrival < 1:
			## Leave goods in hold at origin; clear attempt.
			continue
		_plans[String(sid)] = {
			"phase": TradeEvaluator.PHASE_OUTBOUND,
			"from": from_s,
			"to": best_dst,
			"good": best_good,
			"qty": qty,
		}
		_add_claim(dest, good, qty)
		_remaining[best_k] = int(_remaining.get(best_k, 0)) - qty
		if int(_remaining[best_k]) < 1:
			_remaining.erase(best_k)
		_day_assign += 1
		_day_sail += 1


static func _min_cost_flow(surplus: Dictionary, deficit: Dictionary) -> Dictionary:
	## WORLD W2 Hitchcock SSP + potentials. Returns "src|dst" → qty (original units).
	var S: Dictionary = {}
	var D: Dictionary = {}
	for k in surplus.keys():
		var v: int = int(surplus[k]) * MICRO
		if v > 0:
			S[String(k)] = v
	for k2 in deficit.keys():
		var v2: int = int(deficit[k2]) * MICRO
		if v2 > 0:
			D[String(k2)] = v2
	var out_flows: Dictionary = {}
	if S.is_empty() or D.is_empty():
		return out_flows
	var SS := "_SS"
	var TT := "_TT"
	var srcs: Array = S.keys()
	srcs.sort()
	var dsts: Array = D.keys()
	dsts.sort()
	var nodes: Array = [SS, TT]
	for a in srcs:
		nodes.append(a)
	for b in dsts:
		if not S.has(b):
			nodes.append(b)
	var tot: int = 0
	for sv in S.values():
		tot += int(sv)
	for dv in D.values():
		tot += int(dv)
	var BIG: int = tot + 1
	var cap: Dictionary = {}
	var cst: Dictionary = {}
	var set_edge := func(u: String, v: String, c: int, w: int) -> void:
		cap["%s>%s" % [u, v]] = c
		cst["%s>%s" % [u, v]] = w
		var rk := "%s>%s" % [v, u]
		if not cap.has(rk):
			cap[rk] = 0
		if not cst.has(rk):
			cst[rk] = 0 - w
	for p in srcs:
		set_edge.call(SS, p, int(S[p]), 0)
	for q in dsts:
		set_edge.call(q, TT, int(D[q]), 0)
	for a2 in srcs:
		for b2 in dsts:
			if a2 == b2:
				continue
			var w: int = int(_wp.get("%s|%s" % [a2, b2], 0))
			if w < 1:
				continue
			set_edge.call(a2, b2, BIG, w)
	var pot: Dictionary = {}
	for n in nodes:
		pot[n] = 0
	var sent_on: Dictionary = {}
	var sent_total: int = 0
	for _aug in range(MAX_AUGMENT):
		var dist: Dictionary = {}
		var prev: Dictionary = {}
		var INF: int = 1000000000000000
		for n2 in nodes:
			dist[n2] = INF
			prev[n2] = null
		dist[SS] = 0
		var used: Dictionary = {}
		for _i in range(nodes.size()):
			var u = null
			var best: int = INF
			for cand_v in nodes:
				var cand: String = String(cand_v)
				if used.has(cand):
					continue
				var d0: int = int(dist[cand])
				if d0 < best or (d0 == best and u != null and cand < String(u)):
					best = d0
					u = cand
			if u == null or int(dist[u]) >= INF:
				break
			used[String(u)] = true
			for v_v in nodes:
				var v: String = String(v_v)
				if used.has(v):
					continue
				var ek := "%s>%s" % [String(u), v]
				var ccap: int = int(cap.get(ek, 0))
				if ccap <= 0:
					continue
				var rc: int = int(cst.get(ek, 0)) + int(pot[String(u)]) - int(pot[v])
				var nd: int = int(dist[String(u)]) + rc
				var take2 := false
				if nd < int(dist[v]):
					take2 = true
				elif nd == int(dist[v]) and prev[v] != null:
					## Tie-break: smaller from-id (WORLD W2).
					take2 = String(u) < String(prev[v])
				if take2:
					dist[v] = nd
					prev[v] = u
		if int(dist.get(TT, INF)) >= INF:
			break
		for n3 in nodes:
			var ns: String = String(n3)
			if int(dist[ns]) < INF:
				pot[ns] = int(pot[ns]) + int(dist[ns])
		var add: int = BIG
		var chain: Array = []
		var vcur: String = TT
		var hops: int = 0
		var seen_chain: Dictionary = {}
		while vcur != SS and hops <= nodes.size() + 2:
			if seen_chain.has(vcur):
				add = 0
				break
			seen_chain[vcur] = true
			var u2 = prev.get(vcur, null)
			if u2 == null:
				add = 0
				break
			chain.append([String(u2), vcur])
			add = mini(add, int(cap.get("%s>%s" % [String(u2), vcur], 0)))
			vcur = String(u2)
			hops += 1
		if vcur != SS or add <= 0:
			break
		for edge_v in chain:
			var eu: String = String(edge_v[0])
			var ev: String = String(edge_v[1])
			var fk := "%s>%s" % [eu, ev]
			var rk2 := "%s>%s" % [ev, eu]
			cap[fk] = int(cap.get(fk, 0)) - add
			cap[rk2] = int(cap.get(rk2, 0)) + add
			if not cst.has(rk2):
				cst[rk2] = 0 - int(cst.get(fk, 0))
			if eu != SS and eu != TT and ev != SS and ev != TT:
				var sk := "%s|%s" % [eu, ev]
				sent_on[sk] = int(sent_on.get(sk, 0)) + add
				var rsk := "%s|%s" % [ev, eu]
				sent_on[rsk] = int(sent_on.get(rsk, 0)) - add
		sent_total += add
	for sk2 in sent_on.keys():
		var q: int = int(sent_on[sk2])
		if q > 0:
			out_flows[String(sk2)] = int(q / MICRO)
	return out_flows


static func _ensure_wp() -> void:
	if not _wp.is_empty():
		return
	if not SeaLanes.is_loaded() or not PortRegistry.is_loaded():
		return
	var ids: Array = []
	for pid_v in PortRegistry.all_ids():
		ids.append(String(pid_v))
	ids.sort()
	for a in ids:
		for b in ids:
			if a == b:
				continue
			var path: Array = SeaLanes.path(a, b)
			if path.is_empty():
				continue
			var wp: int = 0
			for hop_v in path:
				wp += SeaLanes.waypoints(String((hop_v as Dictionary).get("lane_id", "")))
			if wp < 1:
				continue
			_wp["%s|%s" % [a, b]] = wp


static func _pg(port: StringName, good: StringName) -> String:
	return "%s|%s" % [String(port), String(good)]


static func _add_claim(dest: StringName, good: StringName, qty: int) -> void:
	if qty < 1:
		return
	var key := _pg(dest, good)
	_claims[key] = int(_claims.get(key, 0)) + qty


static func _release_claim(dest: StringName, good: StringName, qty: int) -> void:
	if qty < 1:
		return
	var key := _pg(dest, good)
	var cur: int = int(_claims.get(key, 0)) - qty
	if cur < 1:
		_claims.erase(key)
	else:
		_claims[key] = cur
