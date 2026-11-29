class_name M1bBoard1797
extends RefCounted
## 17-97 Lane BOARD experiment (exp-1797-board). Gated by env M1B_BOARD_1797.
## 0／unset＝off（C6: product CSVs must match INT minus elapsed_ms）.
## 1＝arm B1（BD1–BD3 weekly notice board）. 2＝arm B2（B1 + 20% city freight subsidy）.
## 20% is an experiment value, not a recommendation. Measure only.


const ENV_FLAG := "M1B_BOARD_1797"
const ENV_OUT := "M1B_BOARD_1797_OUT"
const REQUESTER := &"SYS-17-BOARD-1797"
const REASON_SUBSIDY := &"BOARD_FREIGHT_SUBSIDY_1797"
## BD4: 20% × base_price × qty — experiment, not a recommendation.
const SUBSIDY_NUM := 20
const SUBSIDY_DEN := 100
const TOP_N := 5
const SHORTAGE_WEEKS := 3
const SURPLUS_WEEKS := 6
const PRM_DAYS_PER_WEEK := "PRM-SYS04-DAYS_PER_WEEK"
const PRM_WEEKS_SCALE := "PRM-SYS15-WEEKS_SCALE"
const PRM_PUBLIC_DELAY := "PRM-SYS15-PUBLIC_DELAY_TICKS"
const PRM_TPW := "PRM-SYS13-TICKS_PER_WAYPOINT"
const PRM_TICKS_PER_DAY := "PRM-SYS00-TICKS_PER_DAY"

static var _checked: bool = false
static var _arm: int = 0
static var _out_dir: String = ""
static var _wp: Dictionary = {} ## "from|to" → waypoints int
static var _days: Dictionary = {} ## "from|to" → voyage days
static var _shortage_raw: Dictionary = {} ## "dest|good" → int
static var _rank: Dictionary = {} ## origin:String → Array[Dictionary]
static var _claims: Dictionary = {} ## "dest|good" → int
static var _rebuild_day: int = -1
static var _day_eval_calls: int = 0
static var _day_eval_msec: int = 0
static var _day_rebuild_calls: int = 0
static var _day_rebuild_msec: int = 0
static var _log_lines: Array = [] ## daily BD5 rows
static var _finished: bool = false


static func arm() -> int:
	if not _checked:
		_checked = true
		var s: String = String(OS.get_environment(ENV_FLAG)).strip_edges()
		if s == "1":
			_arm = 1
		elif s == "2":
			_arm = 2
		else:
			_arm = 0
		_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
		if _arm > 0:
			print("BOARD_1797: enabled arm=%d out=%s" % [_arm, _out_dir if not _out_dir.is_empty() else "(stdout-only)"])
	return _arm


static func is_on() -> bool:
	return arm() > 0


static func subsidy_on() -> bool:
	return arm() == 2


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
	_wp.clear()
	_days.clear()
	_shortage_raw.clear()
	_rank.clear()
	_claims.clear()
	_rebuild_day = -1
	_day_eval_calls = 0
	_day_eval_msec = 0
	_day_rebuild_calls = 0
	_day_rebuild_msec = 0
	_log_lines.clear()
	_finished = false


static func finish() -> void:
	if not is_on():
		return
	if _finished:
		return
	_finished = true
	if _out_dir.is_empty():
		print("BOARD_1797: no M1B_BOARD_1797_OUT; stdout only rows=%d" % _log_lines.size())
		return
	var abs_dir: String = _out_dir
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var body := "day,arm,rebuild_calls,rebuild_msec,eval_calls,eval_msec,cpu\n"
	for row_v in _log_lines:
		body += String(row_v)
	var f := FileAccess.open(abs_dir.path_join("board-eval.csv"), FileAccess.WRITE)
	if f == null:
		push_error("m1b_board_1797: cannot write board-eval.csv")
		return
	f.store_string(body)
	f.close()
	print("BOARD_1797: wrote board-eval.csv rows=%d under %s" % [_log_lines.size(), abs_dir])


static func on_daily_step_begin(day: int) -> void:
	if not is_on():
		return
	_day_eval_calls = 0
	_day_eval_msec = 0
	_day_rebuild_calls = 0
	_day_rebuild_msec = 0
	if not _is_week_start(day):
		return
	var t0: int = Time.get_ticks_msec()
	_rebuild(day)
	_day_rebuild_calls = 1
	_day_rebuild_msec = Time.get_ticks_msec() - t0


static func on_daily_step_end(day: int) -> void:
	if not is_on():
		return
	var cpu: String = _cpu_label()
	var line := "%d,%d,%d,%d,%d,%d,%s\n" % [
		day,
		_arm,
		_day_rebuild_calls,
		_day_rebuild_msec,
		_day_eval_calls,
		_day_eval_msec,
		cpu,
	]
	_log_lines.append(line)
	print(
		(
			"BOARD_1797 day=%d arm=%d rebuilds=%d msec_rebuild=%d evals=%d msec_eval=%d cpu=%s"
			% [
				day,
				_arm,
				_day_rebuild_calls,
				_day_rebuild_msec,
				_day_eval_calls,
				_day_eval_msec,
				cpu,
			]
		)
	)


static func ranking_for(origin: StringName) -> Array:
	if not is_on():
		return []
	var v: Variant = _rank.get(String(origin), [])
	if typeof(v) != TYPE_ARRAY:
		return []
	return v as Array


static func remaining_shortage(dest: StringName, good: StringName) -> int:
	var key := _pg(dest, good)
	var raw: int = int(_shortage_raw.get(key, 0))
	var cl: int = int(_claims.get(key, 0))
	var n: int = raw - cl
	if n < 0:
		return 0
	return n


static func add_claim(dest: StringName, good: StringName, qty: int) -> void:
	if qty < 1:
		return
	var key := _pg(dest, good)
	_claims[key] = int(_claims.get(key, 0)) + qty


static func release_claim(dest: StringName, good: StringName, qty: int) -> void:
	if qty < 1:
		return
	var key := _pg(dest, good)
	var cur: int = int(_claims.get(key, 0)) - qty
	if cur < 1:
		_claims.erase(key)
	else:
		_claims[key] = cur


static func now_msec() -> int:
	return Time.get_ticks_msec()


static func note_eval_msec(msec: int) -> void:
	_day_eval_calls += 1
	if msec > 0:
		_day_eval_msec += msec


static func voyage_days(from_port: StringName, dest: StringName) -> int:
	return int(_days.get("%s|%s" % [String(from_port), String(dest)], 0))


static func waypoints_between(from_port: StringName, dest: StringName) -> int:
	return int(_wp.get("%s|%s" % [String(from_port), String(dest)], 0))


static func preview_delivery_subsidy(
	dest: StringName, trader_acct: StringName, good: StringName, qty: int
) -> Dictionary:
	## B2: snapshot dest REAL band／stock_weeks before sell. Does not post.
	var out := {"eligible": false, "want": 0, "skip_reason": ""}
	if not subsidy_on():
		out["skip_reason"] = "arm_not_b2"
		return out
	if qty < 1:
		out["skip_reason"] = "qty<1"
		return out
	if not MarketPricer.is_loaded() or not GoodCatalog.is_loaded() or not CashLedger.is_loaded():
		out["skip_reason"] = "not_loaded"
		return out
	var weeks_v: Variant = MarketPricer.stock_weeks(dest, good)
	if weeks_v == null:
		out["skip_reason"] = "stock_weeks_null"
		return out
	if float(weeks_v) >= 1.0:
		out["skip_reason"] = "stock_weeks>=1"
		return out
	var gd: GoodDef = GoodCatalog.get_good(good)
	if gd == null or gd.base_price_li < 1:
		out["skip_reason"] = "no_base"
		return out
	var mid: float = MarketPricer.mid_price(dest, good)
	if mid <= 0.0:
		out["skip_reason"] = "mid<=0"
		return out
	var ratio: float = mid / float(gd.base_price_li)
	var band: int = MarketPricer.indicator_band(ratio)
	## Owner BD4 band＝4 ≡ FRM-SYS04-10 VERY_HIGH（0 過低 … 4 過高）.
	if band != MarketPricer.BAND_VERY_HIGH:
		out["skip_reason"] = "band!=4"
		return out
	var want: int = int((gd.base_price_li * qty * SUBSIDY_NUM) / SUBSIDY_DEN)
	if want < 1:
		out["skip_reason"] = "want<1"
		return out
	var city: StringName = CashLedger.make_city_id(String(dest))
	if not CashLedger.has_account(city):
		out["skip_reason"] = "no_city"
		return out
	if not CashLedger.has_account(trader_acct):
		out["skip_reason"] = "no_trader"
		return out
	out["eligible"] = true
	out["want"] = want
	return out


static func pay_delivery_subsidy(
	dest: StringName, trader_acct: StringName, want: int
) -> Dictionary:
	## After a successful sell. Pay min(want, city balance); remainder if city short.
	var out := {"paid": 0, "skip_reason": ""}
	if want < 1:
		out["skip_reason"] = "want<1"
		return out
	if not CashLedger.is_loaded():
		out["skip_reason"] = "not_loaded"
		return out
	var city: StringName = CashLedger.make_city_id(String(dest))
	if not CashLedger.has_account(city) or not CashLedger.has_account(trader_acct):
		out["skip_reason"] = "no_account"
		return out
	var city_bal: int = CashLedger.balance(city)
	var pay: int = want
	if city_bal < pay:
		pay = city_bal
	if pay < 1:
		out["skip_reason"] = "city_bal<1"
		return out
	var err: Error = CashLedger.post(
		[CashLedger.make_entry(city, 0 - pay), CashLedger.make_entry(trader_acct, pay)],
		REASON_SUBSIDY,
		REQUESTER
	)
	if err != OK:
		out["skip_reason"] = "post_fail"
		return out
	out["paid"] = pay
	return out


static func _is_week_start(day: int) -> bool:
	if day < 1:
		return false
	if not Params.is_loaded() or not Params.has_prm(StringName(PRM_DAYS_PER_WEEK)):
		return false
	var dpw: int = Params.get_int(StringName(PRM_DAYS_PER_WEEK))
	if dpw < 1:
		return false
	## day_in_week＝((day−1) mod DAYS_PER_WEEK)+1 ；＝1 → days 1,8,15,…
	return ((day - 1) % dpw) + 1 == 1


static func _rebuild(day: int) -> void:
	_rebuild_day = day
	_shortage_raw.clear()
	_rank.clear()
	_ensure_wp()
	if not PortRegistry.is_loaded() or not GoodCatalog.is_loaded():
		return
	if not IntelLedger.is_loaded():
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
	## BD1: per dest×good shortage from I1 merged ship reports (not real dest stock).
	for d_s in ports:
		var d: StringName = StringName(d_s)
		for g_s in goods:
			var g: StringName = StringName(g_s)
			var weekly: int = 0
			if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
				weekly = DemandModel.weekly_potential_demand(d, g)
			if weekly < 1:
				continue
			var board: Dictionary = IntelLedger.i1_merged_board(d, g)
			var inferred: int = 0
			if not board.is_empty() and int(board.get(IntelLedger.KEY_N, 0)) > 0:
				var weeks_x: Variant = board.get(IntelLedger.KEY_CONSENSUS_WEEKS, null)
				if weeks_x != null and typeof(weeks_x) == TYPE_INT:
					inferred = int((int(weeks_x) * weekly) / scale)
			var raw: int = SHORTAGE_WEEKS * weekly - inferred
			if raw < 0:
				raw = 0
			_shortage_raw[_pg(d, g)] = raw
	## BD2: per origin ranking.
	for o_s in ports:
		var o: StringName = StringName(o_s)
		var rows: Array = []
		for g_s2 in goods:
			var g2: StringName = StringName(g_s2)
			var weekly_o: int = 0
			if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
				weekly_o = DemandModel.weekly_potential_demand(o, g2)
			var real_stock: int = 0
			if GoodsLedger.is_loaded():
				real_stock = GoodsLedger.get_qty(GoodsLedger.make_market(o_s), g2)
			## 本港真實庫存 > 6 週消耗量（週消耗＝0 時 6×0＝0，須庫存>0）.
			if real_stock <= SURPLUS_WEEKS * weekly_o:
				continue
			for d_s2 in ports:
				if d_s2 == o_s:
					continue
				var d2: StringName = StringName(d_s2)
				var wp: int = waypoints_between(o, d2)
				if wp < 1:
					continue
				var sh: int = remaining_shortage(d2, g2)
				if sh < 1:
					continue
				rows.append({
					"dest": d_s2,
					"good": g_s2,
					"shortage_raw": int(_shortage_raw.get(_pg(d2, g2), 0)),
					"net": sh,
					"wp": wp,
					"days": voyage_days(o, d2),
				})
		rows.sort_custom(func(a, b):
			var sa: int = int(a["net"])
			var wa: int = int(a["wp"])
			var sb: int = int(b["net"])
			var wb: int = int(b["wp"])
			## score = shortage÷waypoints ； integer cross-multiply, desc.
			var left: int = sa * wb
			var right: int = sb * wa
			if left != right:
				return left > right
			var ad: String = String(a["dest"])
			var bd: String = String(b["dest"])
			if ad != bd:
				return ad < bd
			return String(a["good"]) < String(b["good"])
		)
		var kept: Array = rows.slice(0, mini(TOP_N, rows.size()))
		_rank[o_s] = kept


static func _ensure_wp() -> void:
	if not _wp.is_empty():
		return
	if not SeaLanes.is_loaded() or not PortRegistry.is_loaded():
		return
	var tpd: int = 1
	if Params.is_loaded() and Params.has_prm(StringName(PRM_TICKS_PER_DAY)):
		tpd = Params.get_int(StringName(PRM_TICKS_PER_DAY))
	if tpd < 1:
		tpd = 1
	var tpw: int = 1
	if Params.is_loaded() and Params.has_prm(StringName(PRM_TPW)):
		var tpw_map: Dictionary = Params.get_value(StringName(PRM_TPW))
		tpw = int(tpw_map.get("SH-03", 1))
		if tpw < 1:
			tpw = 1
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
			var days: int = ceili(float(wp * tpw) / float(tpd))
			if days < 1:
				days = 1
			_days["%s|%s" % [a, b]] = days


static func _pg(port: StringName, good: StringName) -> String:
	return "%s|%s" % [String(port), String(good)]


static func _cpu_label() -> String:
	## BD5 標 CPU — runner 在 timing.txt 另寫 lscpu；此欄僅標記探針側.
	return "job"


static func i1_mid_weeks(dest: StringName, good: StringName) -> Dictionary:
	## I1 merged board → {mid_li, weeks} or empty.
	var out := {}
	if not IntelLedger.is_loaded():
		return out
	var board: Dictionary = IntelLedger.i1_merged_board(dest, good)
	if board.is_empty() or int(board.get(IntelLedger.KEY_N, 0)) < 1:
		return out
	if board.get(IntelLedger.KEY_CONSENSUS_MID, null) == null:
		return out
	var weeks_x: Variant = board.get(IntelLedger.KEY_CONSENSUS_WEEKS, null)
	var weeks_f: Variant = 0.0
	if weeks_x != null and typeof(weeks_x) == TYPE_INT and Params.has_prm(PRM_WEEKS_SCALE):
		var scale: int = Params.get_int(StringName(PRM_WEEKS_SCALE))
		if scale > 0:
			weeks_f = float(int(weeks_x)) / float(scale)
	out["mid_li"] = int(board[IntelLedger.KEY_CONSENSUS_MID])
	out["weeks"] = weeks_f
	return out
