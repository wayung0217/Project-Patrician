class_name M1bTf1799
extends RefCounted
## 17-99 Lane TF 輸血者 v1 (exp-1799-tf). Gated by env M1B_TF_1799.
## unset/0＝off（C6: product CSVs must match INT minus elapsed_ms）.
## A/1 B/2 C/3 D/4＝arms. Experiment values only — not recommendations. Measure only.


const ENV_FLAG := "M1B_TF_1799"
const ENV_OUT := "M1B_TF_1799_OUT"
const PRM_DAYS_PER_WEEK := "PRM-SYS04-DAYS_PER_WEEK"
const PRM_TPW := "PRM-SYS13-TICKS_PER_WAYPOINT"
const PRM_TICKS_PER_DAY := "PRM-SYS00-TICKS_PER_DAY"
const PRM_CAPACITY := "PRM-SYS13-HOLD_CAPACITY"
const PRM_PUBLIC_DELAY := "PRM-SYS15-PUBLIC_DELAY_TICKS"

## Arm letter → code
const ARM_OFF := 0
const ARM_A := 1
const ARM_B := 2
const ARM_C := 3
const ARM_D := 4

static var _checked: bool = false
static var _arm: int = 0
static var _out_dir: String = ""
static var _wp: Dictionary = {} ## "from|to" → waypoints
static var _days: Dictionary = {} ## "from|to" → voyage days (SH-03 TPW baseline; overridden per-ship at sail)
static var _rank: Dictionary = {} ## origin → Array[{dest,good,sev,wp,weeks_x,band}]
static var _claims: Dictionary = {} ## "dest|good" → ship-claim count this week
static var _visit_used: Dictionary = {} ## origin → visit ships used this week
static var _last_visit_day: Dictionary = {} ## port → last day any ACT-TR docked
static var _rebuild_day: int = -1
static var _day_rebuild_calls: int = 0
static var _day_rebuild_usec: int = 0
static var _day_eval_calls: int = 0
static var _day_eval_usec: int = 0
static var _day_bsearch_calls: int = 0
static var _day_bsearch_usec: int = 0
static var _log_lines: Array = [] ## SC14 daily
static var _sc_rows: Array = [] ## SC10–13 seasonal
static var _season_claims: int = 0
static var _season_visits: int = 0
static var _season_wait_ship_days: int = 0
static var _season_port_docks: Dictionary = {} ## port → docks this season
static var _finished: bool = false
static var _params: Dictionary = {} ## K,CAP,STALE,VISIT_CAP,AGE_MAX,N_VISIT,t6,t7


static func arm() -> int:
	if not _checked:
		_checked = true
		var s: String = String(OS.get_environment(ENV_FLAG)).strip_edges().to_upper()
		if s == "A" or s == "1":
			_arm = ARM_A
		elif s == "B" or s == "2":
			_arm = ARM_B
		elif s == "C" or s == "3":
			_arm = ARM_C
		elif s == "D" or s == "4":
			_arm = ARM_D
		else:
			_arm = ARM_OFF
		_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
		_params = _params_for_arm(_arm)
		if _arm > 0:
			print(
				(
					"TF_1799: enabled arm=%s K=%d CAP=%d STALE=%d VISIT_CAP=%d AGE_MAX=%d T6=%s T7=%s out=%s"
					% [
						arm_letter(),
						int(_params["K"]),
						int(_params["CAP"]),
						int(_params["STALE_DAYS"]),
						int(_params["VISIT_CAP"]),
						int(_params["AGE_MAX"]),
						str(bool(_params["T6"])),
						str(bool(_params["T7"])),
						_out_dir if not _out_dir.is_empty() else "(stdout-only)",
					]
				)
			)
	return _arm


static func arm_letter() -> String:
	match arm():
		ARM_A:
			return "A"
		ARM_B:
			return "B"
		ARM_C:
			return "C"
		ARM_D:
			return "D"
		_:
			return "0"


static func is_on() -> bool:
	return arm() > 0


static func age_max() -> int:
	return int(_params_for_arm(arm()).get("AGE_MAX", 28))


static func retain_stale() -> bool:
	## T7
	return is_on() and bool(_params_for_arm(arm()).get("T7", false))


static func allow_negative_trader_cash() -> bool:
	## T8
	return is_on()


static func begin_from_env() -> void:
	reset()
	_checked = false
	if not is_on():
		return
	## Waypoints require SeaLanes loaded (after SimLoop.boot). Lazy-fill on first daily_step.
	## Fix (tf-fixlog): early _ensure_wp here left _wp empty → zero sails Tier-1.


static func reset() -> void:
	_checked = false
	_arm = 0
	_out_dir = ""
	_wp.clear()
	_days.clear()
	_rank.clear()
	_claims.clear()
	_visit_used.clear()
	_last_visit_day.clear()
	_rebuild_day = -1
	_day_rebuild_calls = 0
	_day_rebuild_usec = 0
	_day_eval_calls = 0
	_day_eval_usec = 0
	_day_bsearch_calls = 0
	_day_bsearch_usec = 0
	_log_lines.clear()
	_sc_rows.clear()
	_season_claims = 0
	_season_visits = 0
	_season_wait_ship_days = 0
	_season_port_docks.clear()
	_finished = false
	_params = {}


static func finish() -> void:
	if not is_on():
		return
	if _finished:
		return
	_finished = true
	if _out_dir.is_empty():
		print("TF_1799: no M1B_TF_1799_OUT; stdout only sc14_rows=%d" % _log_lines.size())
		return
	var abs_dir: String = _out_dir
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var body14 := "day,arm,rebuild_calls,rebuild_usec,eval_calls,eval_usec,bsearch_calls,bsearch_usec,cpu\n"
	for row_v in _log_lines:
		body14 += String(row_v)
	_write_text(abs_dir.path_join("tf-sc14.csv"), body14)
	var body_sc := (
		"season,arm,trader_bal_sum,trader_bal_min,trader_neg_n,wage_sum,"
		+ "source_delta,sink_delta,all_bal_sum,"
		+ "fresh_share_15x28,cold5_age_median,cold5_age_max,"
		+ "claims,visits,wait_ship_days,cold5_docks,max_unvisited_days\n"
	)
	for row_v2 in _sc_rows:
		body_sc += String(row_v2)
	_write_text(abs_dir.path_join("tf-sc10-14.csv"), body_sc)
	print("TF_1799: wrote probes under %s" % abs_dir)


static func on_daily_step_begin(day: int) -> void:
	if not is_on():
		return
	_ensure_wp()
	_day_rebuild_calls = 0
	_day_rebuild_usec = 0
	_day_eval_calls = 0
	_day_eval_usec = 0
	_day_bsearch_calls = 0
	_day_bsearch_usec = 0
	_note_docks(day)
	if not _is_week_start(day):
		return
	var t0: int = Time.get_ticks_usec()
	_rebuild(day)
	_day_rebuild_calls = 1
	_day_rebuild_usec = Time.get_ticks_usec() - t0


static func on_daily_step_end(day: int) -> void:
	if not is_on():
		return
	var cpu: String = _cpu_label()
	var line := "%d,%s,%d,%d,%d,%d,%d,%d,%s\n" % [
		day,
		arm_letter(),
		_day_rebuild_calls,
		_day_rebuild_usec,
		_day_eval_calls,
		_day_eval_usec,
		_day_bsearch_calls,
		_day_bsearch_usec,
		cpu,
	]
	_log_lines.append(line)
	print(
		(
			"TF_1799 day=%d arm=%s rebuilds=%d usec_r=%d evals=%d usec_e=%d bsearch=%d usec_b=%d"
			% [
				day,
				arm_letter(),
				_day_rebuild_calls,
				_day_rebuild_usec,
				_day_eval_calls,
				_day_eval_usec,
				_day_bsearch_calls,
				_day_bsearch_usec,
			]
		)
	)


static func on_season_end(season_index: int) -> void:
	## SC10–SC13 snapshot at season close (called from TraderRegistry if hooked; else finish pads).
	if not is_on():
		return
	var row: String = _build_sc_row(season_index)
	_sc_rows.append(row)
	_season_claims = 0
	_season_visits = 0
	_season_wait_ship_days = 0
	_season_port_docks.clear()


static func raw_ranking_for(origin: StringName) -> Array:
	## Unfiltered weekly listings for origin (17-102 F2 local-claim filter).
	if not is_on():
		return []
	var v: Variant = _rank.get(String(origin), [])
	if typeof(v) != TYPE_ARRAY:
		return []
	return (v as Array).duplicate()


static func ranking_for(origin: StringName) -> Array:
	if not is_on():
		return []
	var v: Variant = _rank.get(String(origin), [])
	if typeof(v) != TYPE_ARRAY:
		return []
	## 17-102 L/F2: local per-origin claims (H1); skip week-global CAP filter.
	if M1bTf1802.uses_local_claims():
		var age_max: int = int(_params["AGE_MAX"])
		return M1bTf1802.filter_ranking(origin, v as Array, age_max)
	## Filter out claim-full listings.
	var cap: int = int(_params["CAP"])
	var out: Array = []
	for item_v in v as Array:
		var item: Dictionary = item_v
		var key := _pg(StringName(item.get("dest", "")), StringName(item.get("good", "")))
		if int(_claims.get(key, 0)) >= cap:
			continue
		out.append(item)
	return out


static func claim_cap() -> int:
	## Arm CAP for L-only local book (D-152⑨); experiment value from arm params.
	return int(_params_for_arm(arm()).get("CAP", 1))


static func claim_remaining(dest: StringName, good: StringName) -> int:
	var cap: int = int(_params["CAP"])
	var used: int = int(_claims.get(_pg(dest, good), 0))
	var n: int = cap - used
	if n < 0:
		return 0
	return n


static func add_claim(dest: StringName, good: StringName) -> void:
	var key := _pg(dest, good)
	_claims[key] = int(_claims.get(key, 0)) + 1
	_season_claims += 1


static func release_claim(dest: StringName, good: StringName) -> void:
	var key := _pg(dest, good)
	var cur: int = int(_claims.get(key, 0)) - 1
	if cur < 1:
		_claims.erase(key)
	else:
		_claims[key] = cur


static func note_wait() -> void:
	_season_wait_ship_days += 1


static func note_visit(origin: StringName) -> void:
	var o := String(origin)
	_visit_used[o] = int(_visit_used.get(o, 0)) + 1
	_season_visits += 1


static func visit_remaining(origin: StringName) -> int:
	var cap: int = int(_params["VISIT_CAP"])
	var used: int = int(_visit_used.get(String(origin), 0))
	var n: int = cap - used
	if n < 0:
		return 0
	return n


static func stale_ports(origin: StringName) -> Array:
	## T5 list (+ T6 prepend). Returns Array[StringName] port ids.
	if not is_on() or not PortRegistry.is_loaded():
		return []
	var stale_days: int = int(_params["STALE_DAYS"])
	var today: int = Clock.day if Clock != null else 0
	var origin_s := String(origin)
	var stale: Array = []
	var floor_ports: Array = []
	for pid_v in PortRegistry.all_ids():
		var d := String(pid_v)
		if d == origin_s:
			continue
		var stats: Dictionary = IntelLedger.origin_report_stats(origin, StringName(d))
		var newest: int = int(stats.get("newest_age_days", -1))
		var is_stale: bool = newest < 0 or newest > stale_days
		var wp: int = waypoints_between(origin, StringName(d))
		if wp < 1:
			continue
		if bool(_params.get("T6", false)):
			var last: int = int(_last_visit_day.get(d, -999999))
			if today - last > int(_params["N_VISIT"]):
				floor_ports.append({"port": d, "wp": wp})
				continue
		if is_stale:
			stale.append({"port": d, "wp": wp})
	floor_ports.sort_custom(func(a, b):
		if int(a["wp"]) != int(b["wp"]):
			return int(a["wp"]) < int(b["wp"])
		return String(a["port"]) < String(b["port"])
	)
	stale.sort_custom(func(a, b):
		if int(a["wp"]) != int(b["wp"]):
			return int(a["wp"]) < int(b["wp"])
		return String(a["port"]) < String(b["port"])
	)
	var out: Array = []
	var seen: Dictionary = {}
	for row in floor_ports:
		var p: String = String(row["port"])
		if seen.has(p):
			continue
		seen[p] = true
		out.append(StringName(p))
	for row2 in stale:
		var p2: String = String(row2["port"])
		if seen.has(p2):
			continue
		seen[p2] = true
		out.append(StringName(p2))
	return out


static func now_usec() -> int:
	return Time.get_ticks_usec()


static func note_eval_usec(usec: int) -> void:
	_day_eval_calls += 1
	if usec > 0:
		_day_eval_usec += usec


static func note_bsearch_usec(usec: int) -> void:
	_day_bsearch_calls += 1
	if usec > 0:
		_day_bsearch_usec += usec


static func waypoints_between(from_port: StringName, dest: StringName) -> int:
	return int(_wp.get("%s|%s" % [String(from_port), String(dest)], 0))


static func voyage_days_for_type(from_port: StringName, dest: StringName, ship_type: String) -> int:
	var wp: int = waypoints_between(from_port, dest)
	if wp < 1:
		return 0
	var tpd: int = 1
	if Params.is_loaded() and Params.has_prm(StringName(PRM_TICKS_PER_DAY)):
		tpd = Params.get_int(StringName(PRM_TICKS_PER_DAY))
	if tpd < 1:
		tpd = 1
	var tpw: int = 1
	if Params.is_loaded() and Params.has_prm(StringName(PRM_TPW)):
		var tpw_map: Dictionary = Params.get_value(StringName(PRM_TPW))
		tpw = int(tpw_map.get(ship_type, tpw_map.get("SH-03", 1)))
		if tpw < 1:
			tpw = 1
	var days: int = ceili(float(wp * tpw) / float(tpd))
	if days < 1:
		days = 1
	return days


static func band_limited_qty(port: StringName, good: StringName, free_cap: int, market_qty: int) -> int:
	## Max q with band_after ∈ {0,1}; binary search; counts SC14 bsearch.
	## 17-102 F1: relax to band_after ≤ EQUILIBRIUM (2).
	if M1bTf1802.f1():
		return M1bTf1802.band_limited_qty_f1(port, good, free_cap, market_qty)
	var hi_cap: int = mini(free_cap, market_qty)
	if hi_cap < 1:
		return 0
	var t0: int = Time.get_ticks_usec()
	## Check q=1 first
	var q1: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_BUY, 1)
	if q1.has(MarketPricer.KEY_ERROR):
		note_bsearch_usec(Time.get_ticks_usec() - t0)
		return 0
	var b1: int = int(q1.get(MarketPricer.KEY_BAND_AFTER, MarketPricer.BAND_EQUILIBRIUM))
	if b1 >= MarketPricer.BAND_EQUILIBRIUM:
		note_bsearch_usec(Time.get_ticks_usec() - t0)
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
		if bb >= MarketPricer.BAND_EQUILIBRIUM:
			hi = mid
		else:
			lo = mid
	note_bsearch_usec(Time.get_ticks_usec() - t0)
	return lo


static func local_export_good(port: StringName) -> Dictionary:
	## Among band 0/1 at port, pick max stock_weeks; tie good_id asc.
	## 17-102 F1: among band ≤2. Returns {good, weeks} or empty.
	var best_g := &""
	var best_w: float = -1.0
	if not GoodCatalog.is_loaded() or not MarketPricer.is_loaded():
		return {}
	for g_v in GoodCatalog.all_ids():
		var g: StringName = g_v
		var gd: GoodDef = GoodCatalog.get_good(g)
		if gd == null or gd.base_price_li < 1:
			continue
		var mid: float = MarketPricer.mid_price(port, g)
		if mid <= 0.0:
			continue
		var band: int = MarketPricer.indicator_band(mid / float(gd.base_price_li))
		if not M1bTf1802.home_band_ok(band):
			continue
		var weeks_v: Variant = MarketPricer.stock_weeks(port, g)
		if weeks_v == null:
			continue
		var w: float = float(weeks_v)
		if w > best_w or (is_equal_approx(w, best_w) and (best_g == &"" or String(g) < String(best_g))):
			best_w = w
			best_g = g
	if best_g == &"":
		return {}
	return {"good": best_g, "weeks": best_w}


static func tf_board_summary(port_id: StringName, origin_port: StringName, good_id: StringName, max_age: int) -> Dictionary:
	## A1: PUBLIC_DELAY only; age ≤ max_age; no actor_present; no broker skip.
	return IntelLedger.tf_public_board(port_id, origin_port, good_id, max_age)


# --- internals ---


static func _params_for_arm(a: int) -> Dictionary:
	## Defaults = arm A; mutate for B/C/D.
	var p := {
		"K": 5,
		"CAP": 1,
		"STALE_DAYS": 28,
		"VISIT_CAP": 2,
		"AGE_MAX": 28,
		"N_VISIT": 60,
		"T6": false,
		"T7": false,
	}
	if a == ARM_B:
		p["T7"] = true
		p["AGE_MAX"] = 56
	elif a == ARM_C:
		p["T7"] = true
		p["AGE_MAX"] = 56
		p["T6"] = true
	elif a == ARM_D:
		p["T7"] = true
		p["AGE_MAX"] = 56
		p["T6"] = true
		p["K"] = 3
		p["CAP"] = 2
	elif a != ARM_A:
		pass
	return p


static func _is_week_start(day: int) -> bool:
	var dpw: int = 7
	if Params.is_loaded() and Params.has_prm(StringName(PRM_DAYS_PER_WEEK)):
		dpw = Params.get_int(StringName(PRM_DAYS_PER_WEEK))
	if dpw < 1:
		dpw = 7
	var diw: int = ((day - 1) % dpw) + 1
	return diw == 1


static func _rebuild(day: int) -> void:
	_rebuild_day = day
	_claims.clear()
	_visit_used.clear()
	_rank.clear()
	## 17-102: clear local claims / expire outbound when flags on (no-op if all off).
	M1bTf1802.on_week_rebuild(day)
	if not PortRegistry.is_loaded() or not GoodCatalog.is_loaded() or not MarketPricer.is_loaded():
		return
	var k: int = int(_params["K"])
	var age_max: int = int(_params["AGE_MAX"])
	var ports: Array = []
	for pid_v in PortRegistry.all_ids():
		ports.append(String(pid_v))
	ports.sort()
	var goods: Array = []
	for g_v in GoodCatalog.all_ids():
		goods.append(String(g_v))
	goods.sort()
	for p_s in ports:
		var P: StringName = StringName(p_s)
		var cands: Array = []
		var exportable_n: int = 0
		var board_by_key: Dictionary = {}
		for g_s in goods:
			var g: StringName = StringName(g_s)
			var gd: GoodDef = GoodCatalog.get_good(g)
			if gd == null or gd.base_price_li < 1:
				continue
			## T1: local market only at P
			var mid_local: float = MarketPricer.mid_price(P, g)
			if mid_local <= 0.0:
				continue
			var band_local: int = MarketPricer.indicator_band(mid_local / float(gd.base_price_li))
			## 17-102 F1: home band≤2 exportable; else {0,1} only.
			if not M1bTf1802.home_band_ok(band_local):
				continue
			exportable_n += 1
			for d_s in ports:
				if d_s == p_s:
					continue
				var D: StringName = StringName(d_s)
				var wp: int = waypoints_between(P, D)
				if wp < 1:
					continue
				var board: Dictionary = tf_board_summary(P, D, g, age_max)
				if board.is_empty() or int(board.get(IntelLedger.KEY_N, 0)) < 1:
					continue
				var newest: Variant = board.get(IntelLedger.KEY_NEWEST_AGE, null)
				if newest == null or int(newest) > age_max:
					continue
				var cmid_v: Variant = board.get(IntelLedger.KEY_CONSENSUS_MID, null)
				if cmid_v == null:
					continue
				var cmid: float = float(cmid_v)
				if cmid <= 0.0:
					continue
				var band_d: int = MarketPricer.indicator_band(cmid / float(gd.base_price_li))
				if band_d != MarketPricer.BAND_HIGH and band_d != MarketPricer.BAND_VERY_HIGH:
					continue
				var weeks_v: Variant = board.get(IntelLedger.KEY_CONSENSUS_WEEKS, null)
				var weeks_x: int = 999999999
				if weeks_v != null:
					weeks_x = int(weeks_v)
				cands.append({
					"dest": d_s,
					"good": g_s,
					"sev": band_d,
					"wp": wp,
					"weeks_x": weeks_x,
					"band": band_d,
				})
				board_by_key["%s|%s" % [d_s, g_s]] = {
					"dest": d_s,
					"good": g_s,
					"mid": cmid,
					"band": band_d,
					"age": newest,
				}
		cands.sort_custom(func(a, b):
			## severity/wp via cross-multiply; higher better
			var ascore: int = int(a["sev"]) * int(b["wp"])
			var bscore: int = int(b["sev"]) * int(a["wp"])
			if ascore != bscore:
				return ascore > bscore
			if int(a["weeks_x"]) != int(b["weeks_x"]):
				return int(a["weeks_x"]) < int(b["weeks_x"])
			if String(a["dest"]) != String(b["dest"]):
				return String(a["dest"]) < String(b["dest"])
			return String(a["good"]) < String(b["good"])
		)
		var keep: Array = []
		for i in range(mini(k, cands.size())):
			keep.append(cands[i])
		_rank[p_s] = keep
		if M1bProbe1801.is_active():
			var board_rows: Array = []
			for it in keep:
				var bk := "%s|%s" % [String(it.get("dest", "")), String(it.get("good", ""))]
				if board_by_key.has(bk):
					board_rows.append(board_by_key[bk])
			## stale_ports is read-only sort of ages; length only for probe.
			var visit_len: int = stale_ports(P).size()
			M1bProbe1801.on_week_listings(
				day, p_s, exportable_n, cands.size(), keep.size(), visit_len, board_rows
			)
			## 17-102 P2: F2 per-listing Q/k/claimed (+ F4 in-transit) — record-only.
			for it2 in keep:
				var d2: String = String(it2.get("dest", ""))
				var g2: String = String(it2.get("good", ""))
				var band2: int = int(it2.get("band", it2.get("sev", 0)))
				if M1bTf1802.f2():
					var need0: int = M1bTf1802.need_ships(band2)
					var itin: int = M1bTf1802.in_transit_ships(P, StringName(d2), StringName(g2))
					if itin > 0:
						M1bProbe1801.note_f4_need_sub(itin)
					var need1: int = need0 - itin
					var k2: int = M1bTf1802.supplier_k(P, StringName(g2), age_max())
					var q2: int = M1bTf1802.share_cap(P, StringName(d2), StringName(g2), band2, age_max())
					M1bProbe1801.on_f2_listing(
						day, p_s, d2, g2, band2, need0, k2, q2, itin, need1
					)
				else:
					M1bProbe1801.on_f2_listing(
						day, p_s, d2, g2, band2, "缺", "缺", "缺", "缺", "缺"
					)


static func _note_docks(day: int) -> void:
	## Record DOCKED ACT-TR ships via TraderRegistry.get_trader → account_id → ShipRegistry.ship_ids.
	if not ShipRegistry.is_loaded() or not TraderRegistry.is_loaded():
		return
	for tid_v in TraderRegistry.all_trader_ids():
		var tv: Variant = TraderRegistry.get_trader(tid_v)
		if typeof(tv) != TYPE_DICTIONARY:
			continue
		var t: Dictionary = tv
		var acct: StringName = StringName(t.get("account_id", &""))
		if not String(acct).begins_with("ACT-TR-"):
			continue
		for sid_v in ShipRegistry.ship_ids(acct):
			var info: Dictionary = ShipRegistry.ship_info(sid_v)
			if info.is_empty():
				continue
			if StringName(info.get("state", &"")) != Ship.STATE_DOCKED:
				continue
			var port_s: String = String(info.get("port_id", ""))
			if port_s.is_empty():
				continue
			_last_visit_day[port_s] = day
			_season_port_docks[port_s] = int(_season_port_docks.get(port_s, 0)) + 1


static func note_arrival_port(port: StringName, day: int) -> void:
	var p := String(port)
	_last_visit_day[p] = day
	_season_port_docks[p] = int(_season_port_docks.get(p, 0)) + 1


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


static func _pg(dest: StringName, good: StringName) -> String:
	return "%s|%s" % [String(dest), String(good)]


static func _cpu_label() -> String:
	## Best-effort; Actions also write lscpu externally.
	return "Actions"


static func _write_text(path: String, body: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("m1b_tf_1799: cannot write %s" % path)
		return
	f.store_string(body)
	f.close()


static func _build_sc_row(season_index: int) -> String:
	## SC10 wallet / SC11 money / SC12 freshness / SC13 actions
	var bal_sum := 0
	var bal_min := 0
	var neg_n := 0
	var first := true
	var wage_sum := "缺"
	var source_delta := "缺"
	var sink_delta := "缺"
	var all_bal := 0
	if CashLedger.is_loaded() and TraderRegistry.is_loaded():
		all_bal = CashLedger.sum_all_balances()
		if CashLedger.has_account(CashLedger.ID_SOURCE):
			source_delta = str(CashLedger.balance(CashLedger.ID_SOURCE))
		if CashLedger.has_account(CashLedger.ID_SINK):
			sink_delta = str(CashLedger.balance(CashLedger.ID_SINK))
		for tid_v in TraderRegistry.all_trader_ids():
			var tv: Variant = TraderRegistry.get_trader(tid_v)
			if typeof(tv) != TYPE_DICTIONARY:
				continue
			var acct: StringName = StringName((tv as Dictionary).get("account_id", &""))
			if not String(acct).begins_with("ACT-TR-"):
				continue
			if not CashLedger.has_account(acct):
				continue
			var b: int = CashLedger.balance(acct)
			bal_sum += b
			if first or b < bal_min:
				bal_min = b
				first = false
			if b < 0:
				neg_n += 1
	if first:
		bal_min = 0
	## SC12
	var fresh_share := "缺"
	var cold_med := "缺"
	var cold_max := "缺"
	var fresh_n := 0
	var fresh_d := 0
	var cold_ages: Array = []
	var cold5 := ["PT-04", "PT-05", "PT-08", "PT-09", "PT-11"]
	if PortRegistry.is_loaded() and GoodCatalog.is_loaded() and IntelLedger.is_loaded():
		var ports: Array = []
		for p in PortRegistry.all_ids():
			ports.append(String(p))
		ports.sort()
		var goods: Array = []
		for g in GoodCatalog.all_ids():
			goods.append(String(g))
		goods.sort()
		for p_s in ports:
			for d_s in ports:
				if d_s == p_s:
					continue
				for g_s in goods:
					fresh_d += 1
					var board: Dictionary = IntelLedger.tf_public_board(
						StringName(p_s), StringName(d_s), StringName(g_s), 28
					)
					if int(board.get(IntelLedger.KEY_N, 0)) >= 1:
						var age_v: Variant = board.get(IntelLedger.KEY_NEWEST_AGE, null)
						if age_v != null and int(age_v) <= 28:
							fresh_n += 1
		if fresh_d > 0:
			fresh_share = str(float(fresh_n) / float(fresh_d))
		for c in cold5:
			for p2 in ports:
				if p2 == c:
					continue
				var st2: Dictionary = IntelLedger.origin_report_stats(StringName(p2), StringName(c))
				var na: int = int(st2.get("newest_age_days", -1))
				if na >= 0:
					cold_ages.append(na)
		if not cold_ages.is_empty():
			cold_ages.sort()
			var mid_i: int = floori(cold_ages.size() / 2)
			cold_med = str(cold_ages[mid_i])
			cold_max = str(cold_ages[cold_ages.size() - 1])
	## SC13
	var cold5_docks := 0
	for c2 in cold5:
		cold5_docks += int(_season_port_docks.get(c2, 0))
	var max_unvis := 0
	var today: int = Clock.day if Clock != null else 0
	if PortRegistry.is_loaded():
		for p3 in PortRegistry.all_ids():
			var last: int = int(_last_visit_day.get(String(p3), 0))
			var gap: int = today - last
			if gap > max_unvis:
				max_unvis = gap
	return "%d,%s,%d,%d,%d,%s,%s,%s,%d,%s,%s,%s,%d,%d,%d,%d,%d\n" % [
		season_index,
		arm_letter(),
		bal_sum,
		bal_min,
		neg_n,
		wage_sum,
		source_delta,
		sink_delta,
		all_bal,
		fresh_share,
		cold_med,
		cold_max,
		_season_claims,
		_season_visits,
		_season_wait_ship_days,
		cold5_docks,
		max_unvis,
	]
