class_name M1bProbe1801
extends RefCounted
## 17-101／17-102 P2 record-only probe. Gated by env M1B_PROBE_1801=1.
## unset/0＝off — early return only; must not change decisions／RNG／product CSVs (H3).
## Outputs under M1B_PROBE_1801_OUT: p-trips／p-shipdays／p-cash／p-listings／p-arrivals／p-pop／p-f2／p-f4.


const ENV_FLAG := "M1B_PROBE_1801"
const ENV_OUT := "M1B_PROBE_1801_OUT"

const CAUSE_NO_LIST := "无掛單"
const CAUSE_FULL := "掛單皆額滿"
const CAUSE_NO_EXPORT := "本港無可出口貨"
const CAUSE_QTY := "量<1"
const CAUSE_DRAFT := "吃水或進港不可"
const CAUSE_TRADE := "可交易不可"
const CAUSE_VISIT := "探訪上限"
const CAUSE_OTHER := "其他"

static var _checked: bool = false
static var _active: bool = false
static var _out_dir: String = ""
static var _connected: bool = false
static var _finished: bool = false

## Open trips: ship_id → stub Dictionary
static var _open_trips: Dictionary = {}
## Completed trip CSV lines (no header)
static var _trip_lines: Array = []

## ship_id → season counters Dictionary
static var _shipday: Dictionary = {}
## Pending idle cause for ship on current day (set during sail eval)
static var _idle_cause_today: Dictionary = {}
## Ships that sailed today
static var _sailed_today: Dictionary = {}

## Weekly listings rows (finalized)
static var _listing_lines: Array = []
## week|port → meta {day,exportable,cands,kept,visit_len}
static var _listing_meta: Dictionary = {}
## week|port → claim count this week
static var _week_claims: Dictionary = {}
## week|port → claim-full skip count
static var _week_full_skips: Dictionary = {}
## Board snapshot origin|dest|good → {mid,band,age}
static var _board_snap: Dictionary = {}

## Cash: season|trader_acct → {open, close, in_*, out_*}
static var _cash: Dictionary = {}
static var _cash_open_snap: Dictionary = {} ## acct → bal at season open
static var _season_cash_seen: Dictionary = {} ## season → bool opened

## Arrivals: season|port|good → {in,out,consume,shortfall}
static var _arrivals: Dictionary = {}

## Pop lines
static var _pop_lines: Array = []

## Season shipday sealed lines
static var _shipday_lines: Array = []
static var _cash_lines: Array = []
static var _arrival_lines: Array = []

## 17-102 P2: F2 per-listing (week|origin|dest|good → meta)
static var _f2_meta: Dictionary = {}
## week|origin|dest|good → claimed ship count this week
static var _f2_claims: Dictionary = {}
static var _f2_lines: Array = []

## 17-102 P2: F4 counters (season → {msgs, need_sub, publish})
static var _f4_season: Dictionary = {}
static var _f4_lines: Array = []

static var _cur_week: int = -1
static var _gaps: Array = []


static func is_active() -> bool:
	if not _checked:
		_checked = true
		_active = OS.get_environment(ENV_FLAG) == "1"
		_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
		if _active:
			var out_s: String = _out_dir if not _out_dir.is_empty() else "(stdout-only)"
			print("PROBE_1801: enabled out=%s" % out_s)
	return _active


static func reset() -> void:
	_checked = false
	_active = false
	_out_dir = ""
	_connected = false
	_finished = false
	_open_trips.clear()
	_trip_lines.clear()
	_shipday.clear()
	_idle_cause_today.clear()
	_sailed_today.clear()
	_listing_lines.clear()
	_listing_meta.clear()
	_week_claims.clear()
	_week_full_skips.clear()
	_board_snap.clear()
	_cash.clear()
	_cash_open_snap.clear()
	_season_cash_seen.clear()
	_arrivals.clear()
	_pop_lines.clear()
	_shipday_lines.clear()
	_cash_lines.clear()
	_arrival_lines.clear()
	_f2_meta.clear()
	_f2_claims.clear()
	_f2_lines.clear()
	_f4_season.clear()
	_f4_lines.clear()
	_cur_week = -1
	_gaps.clear()


static func begin_from_env() -> void:
	reset()
	_checked = false
	if not is_active():
		return
	_connect_signals()
	_gaps.append(
		"p-arrivals shortfall_poor/citizen/rich: DemandModel.demand_unmet is aggregate only — class columns=缺"
	)
	_gaps.append(
		"p-pop class_up/class_down: no dedicated counter beyond PF — columns=缺"
	)
	_gaps.append(
		"p-pop pf2–pf5: PopulationModel.season_flow_counts actual class mobility (up1/up2/dn2/dn1)"
	)


static func finish() -> void:
	if not is_active():
		return
	if _finished:
		return
	_finished = true
	## Seal current season if any open shipdays remain.
	_seal_shipdays(_season_now())
	_seal_cash(_season_now())
	_seal_arrivals(_season_now())
	_seal_f4(_season_now())
	_flush_listings()
	_flush_f2()
	_disconnect_signals()
	print(
		(
			"PROBE_1801: writing trips=%d shipdays=%d cash=%d listings=%d arrivals=%d pop=%d f2=%d f4=%d"
			% [
				_trip_lines.size(),
				_shipday_lines.size(),
				_cash_lines.size(),
				_listing_lines.size(),
				_arrival_lines.size(),
				_pop_lines.size(),
				_f2_lines.size(),
				_f4_lines.size(),
			]
		)
	)
	var abs_dir: String = _out_dir
	if abs_dir.is_empty():
		print("PROBE_1801: no M1B_PROBE_1801_OUT; skip file write")
		return
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	_write_text(abs_dir.path_join("p-trips.csv"), _fmt_trips())
	_write_text(abs_dir.path_join("p-shipdays.csv"), _fmt_shipdays())
	_write_text(abs_dir.path_join("p-cash.csv"), _fmt_cash())
	_write_text(abs_dir.path_join("p-listings.csv"), _fmt_listings())
	_write_text(abs_dir.path_join("p-arrivals.csv"), _fmt_arrivals())
	_write_text(abs_dir.path_join("p-pop.csv"), _fmt_pop())
	_write_text(abs_dir.path_join("p-f2.csv"), _fmt_f2())
	_write_text(abs_dir.path_join("p-f4.csv"), _fmt_f4())
	_write_text(abs_dir.path_join("p-gaps.txt"), "p-gaps.txt\n" + "\n".join(_gaps) + "\n")
	print("PROBE_1801: wrote under %s" % abs_dir)


static func on_daily_step_begin(day: int) -> void:
	if not is_active():
		return
	_idle_cause_today.clear()
	_sailed_today.clear()
	_ensure_cash_season_open(_season_now())
	## Census all ACT-TR ships for shipday sailing/docked base.
	if not ShipRegistry.is_loaded() or not TraderRegistry.is_loaded():
		return
	for tid_v in TraderRegistry.all_trader_ids():
		var tv: Variant = TraderRegistry.get_trader(tid_v)
		if typeof(tv) != TYPE_DICTIONARY:
			continue
		var t: Dictionary = tv
		if bool(t.get("retired", false)):
			continue
		var acct: String = String(t.get("account_id", ""))
		var sids: Array = t.get("ship_ids", [])
		for sid_v in sids:
			var sid: String = String(sid_v)
			var info: Dictionary = ShipRegistry.ship_info(StringName(sid))
			if info.is_empty():
				continue
			var st: StringName = StringName(info.get("state", &""))
			var row: Dictionary = _shipday_row(sid, String(tid_v), acct)
			if st == Ship.STATE_SAILING:
				row["sail_days"] = int(row["sail_days"]) + 1
			elif st == Ship.STATE_DOCKED:
				row["dock_days"] = int(row["dock_days"]) + 1
			## Cargo-days: open trip or any hold qty > 0.
			if _open_trips.has(sid) or _hold_has_cargo(sid, acct):
				row["cargo_days"] = int(row.get("cargo_days", 0)) + 1


static func on_daily_step_end(_day: int) -> void:
	if not is_active():
		return
	## Apply idle causes for docked ships that did not sail and got a cause.
	for sid in _idle_cause_today.keys():
		if _sailed_today.has(sid):
			continue
		var cause: String = String(_idle_cause_today[sid])
		if not _shipday.has(sid):
			continue
		var row: Dictionary = _shipday[sid]
		_bump_cause(row, cause)


static func on_season_end(season_index: int) -> void:
	if not is_active():
		return
	_seal_shipdays(season_index)
	_seal_cash(season_index)
	_seal_arrivals(season_index)
	_seal_f4(season_index)
	_record_pop(season_index)
	## Prepare next season cash open from current balances.
	_cash_open_snap.clear()
	if CashLedger != null and CashLedger.is_loaded():
		for tid_v in TraderRegistry.all_trader_ids():
			var tv: Variant = TraderRegistry.get_trader(tid_v)
			if typeof(tv) != TYPE_DICTIONARY:
				continue
			var acct: String = String((tv as Dictionary).get("account_id", ""))
			if acct.is_empty():
				continue
			_cash_open_snap[acct] = int(CashLedger.balance(StringName(acct)))
	_season_cash_seen[season_index + 1] = true


static func on_week_listings(
	day: int,
	port: String,
	exportable: int,
	candidates: int,
	kept: int,
	visit_len: int,
	board_rows: Array
) -> void:
	if not is_active():
		return
	var week: int = _week_of(day)
	## New week → flush prior week listing rows (claims finalized).
	if _cur_week >= 0 and week != _cur_week:
		_flush_listings()
		_flush_f2()
	_cur_week = week
	for br in board_rows:
		var d: Dictionary = br
		var key := "%s|%s|%s" % [port, String(d.get("dest", "")), String(d.get("good", ""))]
		_board_snap[key] = {
			"mid": d.get("mid", ""),
			"band": d.get("band", ""),
			"age": d.get("age", ""),
		}
	var mk := "%d|%s" % [week, port]
	_listing_meta[mk] = {
		"week": week,
		"day": day,
		"port": port,
		"exportable": exportable,
		"cands": candidates,
		"kept": kept,
		"visit_len": visit_len,
	}


static func on_claim(origin: String, dest: String, good: String, day: int) -> void:
	if not is_active():
		return
	var week: int = _week_of(day)
	var key := "%d|%s" % [week, origin]
	_week_claims[key] = int(_week_claims.get(key, 0)) + 1
	var fk := "%d|%s|%s|%s" % [week, origin, dest, good]
	_f2_claims[fk] = int(_f2_claims.get(fk, 0)) + 1


static func on_claim_full_skip(origin: String, day: int) -> void:
	if not is_active():
		return
	var week: int = _week_of(day)
	var key := "%d|%s" % [week, origin]
	_week_full_skips[key] = int(_week_full_skips.get(key, 0)) + 1


static func on_f2_listing(
	day: int,
	origin: String,
	dest: String,
	good: String,
	band: Variant,
	need: Variant,
	k: Variant,
	q_share: Variant,
	in_transit: Variant,
	need_after: Variant
) -> void:
	## 17-102 P2: per kept listing at rebuild (F2 fields; 缺 when F2 off).
	if not is_active():
		return
	var week: int = _week_of(day)
	if _cur_week >= 0 and week != _cur_week:
		_flush_f2()
	var fk := "%d|%s|%s|%s" % [week, origin, dest, good]
	_f2_meta[fk] = {
		"week": week,
		"day": day,
		"origin": origin,
		"dest": dest,
		"good": good,
		"band": band,
		"need": need,
		"k": k,
		"Q": q_share,
		"in_transit": in_transit,
		"need_after": need_after,
	}


static func note_f4_outbound_msg() -> void:
	## One F4 outbound record at depart (message count).
	if not is_active():
		return
	var row: Dictionary = _f4_row(_season_now())
	row["msgs"] = int(row["msgs"]) + 1


static func note_f4_need_sub(n: int) -> void:
	## Ships subtracted from need via in_transit at listing rebuild／share.
	if not is_active() or n <= 0:
		return
	var row: Dictionary = _f4_row(_season_now())
	row["need_sub"] = int(row["need_sub"]) + n


static func note_f4_publish(n: int) -> void:
	## Carried outbound records published at arrival port.
	if not is_active() or n <= 0:
		return
	var row: Dictionary = _f4_row(_season_now())
	row["publish"] = int(row["publish"]) + n


static func note_idle(tid: String, sid: String, cause: String) -> void:
	if not is_active():
		return
	_idle_cause_today[sid] = cause
	## Ensure shipday row exists.
	_shipday_row(sid, tid, "")


static func note_sailed(sid: String) -> void:
	if not is_active():
		return
	_sailed_today[sid] = true


static func note_reroute(tid: String, sid: String, acct: String) -> void:
	## F6 reroute event — bump ship×season counter.
	if not is_active():
		return
	var row: Dictionary = _shipday_row(sid, tid, acct)
	row["reroute_count"] = int(row.get("reroute_count", 0)) + 1


static func on_reroute_leg(
	sid: String,
	from_port: String,
	to_port: String,
	day: int,
	qty: int,
	tid: String = "",
	good_id: String = "",
	acct: String = "",
	ship_type: String = "",
	hold_cap: int = 0
) -> void:
	## F6: retarget open trip without closing (no sell) OR after partial already closed.
	if not is_active():
		return
	if _open_trips.has(sid):
		var t: Dictionary = _open_trips[sid]
		t["to_port"] = to_port
		t["from_port"] = from_port
		t["depart_day"] = day
		t["qty"] = qty
		if good_id != "":
			t["good_id"] = good_id
		t["source"] = "F6"
		t["tf_kind"] = "reroute_dump"
		t["reroute_legs"] = int(t.get("reroute_legs", 0)) + 1
		t["board_mid"] = ""
		t["board_band"] = ""
		t["board_age"] = ""
		return
	## Partial-sell path already closed stub — open a cargo-only leg.
	_open_trips[sid] = {
		"trader_id": tid,
		"ship_id": sid,
		"ship_type": ship_type,
		"hold_cap": hold_cap,
		"depart_day": day,
		"from_port": from_port,
		"to_port": to_port,
		"good_id": good_id,
		"qty": qty,
		"buy_total_li": 0,
		"buy_avg_li": 0.0,
		"band_before": "",
		"band_after": "",
		"source": "F6",
		"board_mid": "",
		"board_band": "",
		"board_age": "",
		"acct": acct,
		"buy_stock": "",
		"tf_kind": "reroute_dump",
		"reroute_legs": 1,
		"wage_li": 0,
		"repair_li": 0,
		"other_fee_li": 0,
	}


static func on_trip_depart(
	tid: String,
	sid: String,
	ship_type: String,
	hold_cap: int,
	depart_day: int,
	from_port: String,
	to_port: String,
	good_id: String,
	qty: int,
	buy_total_li: int,
	buy_avg_li: float,
	band_before: Variant,
	band_after: Variant,
	source: String,
	board_mid: Variant,
	board_band: Variant,
	board_age: Variant,
	acct: String,
	buy_stock: Variant = "",
	tf_kind: String = ""
) -> void:
	if not is_active():
		return
	note_sailed(sid)
	_open_trips[sid] = {
		"trader_id": tid,
		"ship_id": sid,
		"ship_type": ship_type,
		"hold_cap": hold_cap,
		"depart_day": depart_day,
		"from_port": from_port,
		"to_port": to_port,
		"good_id": good_id,
		"qty": qty,
		"buy_total_li": buy_total_li,
		"buy_avg_li": buy_avg_li,
		"band_before": band_before,
		"band_after": band_after,
		"source": source,
		"board_mid": board_mid,
		"board_band": board_band,
		"board_age": board_age,
		"acct": acct,
		"buy_stock": buy_stock,
		"tf_kind": tf_kind,
		"reroute_legs": 0,
		"wage_li": 0,
		"repair_li": 0,
		"other_fee_li": 0,
	}


static func on_trip_arrive_sell(
	sid: String,
	arrive_day: int,
	sell_mid: Variant,
	sell_band_post: Variant,
	sell_qty: int,
	sell_total_li: int,
	unsold_qty: int,
	unsold_disp: String,
	sell_band_pre: Variant = "",
	sell_stock: Variant = ""
) -> void:
	if not is_active():
		return
	if not _open_trips.has(sid):
		return
	var t: Dictionary = _open_trips[sid]
	_open_trips.erase(sid)
	var cargo_days: int = int(arrive_day) - int(t.get("depart_day", arrive_day))
	if cargo_days < 0:
		cargo_days = 0
	_trip_lines.append(
		_csv_join(
			[
				t["trader_id"],
				t["ship_id"],
				t["ship_type"],
				t["hold_cap"],
				t["depart_day"],
				t["from_port"],
				t["to_port"],
				t["good_id"],
				t["qty"],
				t["buy_total_li"],
				t["buy_avg_li"],
				t["band_before"],
				t["band_after"],
				t["source"],
				t["board_mid"],
				t["board_band"],
				t["board_age"],
				arrive_day,
				sell_mid,
				sell_band_pre,
				sell_band_post,
				sell_qty,
				sell_total_li,
				unsold_qty,
				unsold_disp,
				t["wage_li"],
				t["repair_li"],
				t["other_fee_li"],
				t.get("buy_stock", ""),
				sell_stock,
				cargo_days,
				t.get("tf_kind", ""),
				t.get("reroute_legs", 0),
			]
		)
	)


static func market_stock(port: String, good: String) -> Variant:
	## Read-only MARKET qty; probe ON only.
	if not is_active():
		return ""
	if not GoodsLedger.is_loaded():
		return ""
	return GoodsLedger.get_qty(GoodsLedger.make_market(port), StringName(good))


static func lookup_board(origin: String, dest: String, good: String) -> Dictionary:
	## Read-only probe map — no IntelLedger calls.
	var key := "%s|%s|%s" % [origin, dest, good]
	if _board_snap.has(key):
		return _board_snap[key]
	return {}


static func band_from_mid(port: String, good: String) -> Variant:
	## Optional: mid_price after product path done. Mutates MarketPricer.last_error only.
	if not is_active():
		return ""
	if not MarketPricer.is_loaded() or not GoodCatalog.is_loaded():
		return ""
	var gd: GoodDef = GoodCatalog.get_good(StringName(good))
	if gd == null or gd.base_price_li < 1:
		return ""
	var mid: float = MarketPricer.mid_price(StringName(port), StringName(good))
	if mid <= 0.0:
		return ""
	return MarketPricer.indicator_band(mid / float(gd.base_price_li))


## --- signals ---


static func _connect_signals() -> void:
	if _connected:
		return
	if CashLedger != null:
		if not CashLedger.cash_changed.is_connected(_on_cash_changed):
			CashLedger.cash_changed.connect(_on_cash_changed)
	if GoodsLedger != null:
		if not GoodsLedger.goods_transferred.is_connected(_on_goods_transferred):
			GoodsLedger.goods_transferred.connect(_on_goods_transferred)
	if DemandModel != null:
		if not DemandModel.demand_unmet.is_connected(_on_demand_unmet):
			DemandModel.demand_unmet.connect(_on_demand_unmet)
	_connected = true


static func _disconnect_signals() -> void:
	if not _connected:
		return
	if CashLedger != null:
		if CashLedger.cash_changed.is_connected(_on_cash_changed):
			CashLedger.cash_changed.disconnect(_on_cash_changed)
	if GoodsLedger != null:
		if GoodsLedger.goods_transferred.is_connected(_on_goods_transferred):
			GoodsLedger.goods_transferred.disconnect(_on_goods_transferred)
	if DemandModel != null:
		if DemandModel.demand_unmet.is_connected(_on_demand_unmet):
			DemandModel.demand_unmet.disconnect(_on_demand_unmet)
	_connected = false


static func _on_cash_changed(
	id: StringName, _new_balance: int, delta: int, reason: StringName
) -> void:
	if not is_active():
		return
	var acct: String = String(id)
	if not acct.begins_with("ACT-TR-"):
		return
	var season: int = _season_now()
	_ensure_cash_season_open(season)
	var key := "%d|%s" % [season, acct]
	var row: Dictionary = _cash_row(key, acct, season)
	var rs: String = String(reason)
	if rs == "TRADE":
		if delta < 0:
			row["out_buy"] = int(row["out_buy"]) + (-delta)
		elif delta > 0:
			row["in_sell"] = int(row["in_sell"]) + delta
	elif rs == "CREW_WAGE":
		row["out_wage"] = int(row["out_wage"]) + maxi(-delta, 0)
		row["in_wage"] = int(row["in_wage"]) + maxi(delta, 0)
		_attr_trip_fee(acct, "wage_li", maxi(-delta, 0))
	elif rs == "SHIP_REPAIR":
		row["out_repair"] = int(row["out_repair"]) + maxi(-delta, 0)
		row["in_repair"] = int(row["in_repair"]) + maxi(delta, 0)
		_attr_trip_fee(acct, "repair_li", maxi(-delta, 0))
	else:
		if delta < 0:
			row["out_other"] = int(row["out_other"]) + (-delta)
			_attr_trip_fee(acct, "other_fee_li", -delta)
		elif delta > 0:
			row["in_other"] = int(row["in_other"]) + delta
	row["close"] = int(_new_balance)


static func _attr_trip_fee(acct: String, field: String, amt: int) -> void:
	if amt <= 0:
		return
	for sid in _open_trips.keys():
		var t: Dictionary = _open_trips[sid]
		if String(t.get("acct", "")) == acct:
			t[field] = int(t.get(field, 0)) + amt


static func _on_goods_transferred(event: TransferEvent) -> void:
	if not is_active():
		return
	var season: int = _season_now()
	var reason_s: String = String(event.reason)
	var good_s: String = String(event.good_id)
	var qty: int = int(event.qty)
	if reason_s == "CONSUME":
		var port_c: String = _port_of(event.from)
		if not port_c.is_empty():
			var row_c: Dictionary = _arrival_row(season, port_c, good_s)
			row_c["consume"] = int(row_c["consume"]) + qty
		return
	if reason_s != "TRADE":
		return
	## Buy: market → hold = 运出; Sell: hold → market = 运入. Only ACT-TR holds.
	var from_d: Dictionary = event.from if typeof(event.from) == TYPE_DICTIONARY else {}
	var to_d: Dictionary = event.to if typeof(event.to) == TYPE_DICTIONARY else {}
	var from_k: String = String(from_d.get(GoodsLedger.KEY_KIND, ""))
	var to_k: String = String(to_d.get(GoodsLedger.KEY_KIND, ""))
	if from_k == GoodsLedger.KIND_MARKET and to_k == GoodsLedger.KIND_HOLD:
		var owner_b: String = String(to_d.get(GoodsLedger.KEY_OWNER, ""))
		if owner_b.begins_with("ACT-TR-"):
			var port_b: String = String(from_d.get(GoodsLedger.KEY_PORT, ""))
			if not port_b.is_empty():
				var row_b: Dictionary = _arrival_row(season, port_b, good_s)
				row_b["out"] = int(row_b["out"]) + qty
	elif from_k == GoodsLedger.KIND_HOLD and to_k == GoodsLedger.KIND_MARKET:
		var owner_s: String = String(from_d.get(GoodsLedger.KEY_OWNER, ""))
		if owner_s.begins_with("ACT-TR-"):
			var port_s: String = String(to_d.get(GoodsLedger.KEY_PORT, ""))
			if not port_s.is_empty():
				var row_s: Dictionary = _arrival_row(season, port_s, good_s)
				row_s["in"] = int(row_s["in"]) + qty


static func _on_demand_unmet(port_id: StringName, good_id: StringName, shortfall: int) -> void:
	if not is_active():
		return
	var row: Dictionary = _arrival_row(_season_now(), String(port_id), String(good_id))
	row["shortfall"] = int(row["shortfall"]) + int(shortfall)


## --- helpers ---


static func _season_now() -> int:
	if Clock != null:
		return int(Clock.season_index)
	return 0


static func _week_of(day: int) -> int:
	var dpw: int = 7
	if Params != null and Params.is_loaded() and Params.has_prm(&"PRM-SYS04-DAYS_PER_WEEK"):
		dpw = Params.get_int(&"PRM-SYS04-DAYS_PER_WEEK")
	if dpw < 1:
		dpw = 7
	return int((day - 1) / dpw)


static func _shipday_row(sid: String, tid: String, acct: String) -> Dictionary:
	if not _shipday.has(sid):
		_shipday[sid] = {
			"trader_id": tid,
			"ship_id": sid,
			"acct": acct,
			"sail_days": 0,
			"dock_days": 0,
			"cargo_days": 0,
			"reroute_count": 0,
			"idle_无掛單": 0,
			"idle_掛單皆額滿": 0,
			"idle_本港無可出口貨": 0,
			"idle_量<1": 0,
			"idle_吃水或進港不可": 0,
			"idle_可交易不可": 0,
			"idle_探訪上限": 0,
			"idle_其他": 0,
		}
	else:
		var r: Dictionary = _shipday[sid]
		if tid != "" and String(r.get("trader_id", "")) == "":
			r["trader_id"] = tid
		if acct != "" and String(r.get("acct", "")) == "":
			r["acct"] = acct
	return _shipday[sid]


static func _hold_has_cargo(sid: String, acct: String) -> bool:
	if not GoodsLedger.is_loaded() or not GoodCatalog.is_loaded():
		return false
	if acct.is_empty():
		return false
	var hold_dict: Dictionary = GoodsLedger.make_hold(sid, acct)
	for g in GoodCatalog.all_ids():
		if GoodsLedger.get_qty(hold_dict, g) > 0:
			return true
	return false


static func _f4_row(season: int) -> Dictionary:
	if not _f4_season.has(season):
		_f4_season[season] = {"season": season, "msgs": 0, "need_sub": 0, "publish": 0}
	return _f4_season[season]


static func _bump_cause(row: Dictionary, cause: String) -> void:
	var key := "idle_%s" % cause
	if row.has(key):
		row[key] = int(row[key]) + 1
	else:
		row["idle_其他"] = int(row.get("idle_其他", 0)) + 1


static func _cash_row(key: String, acct: String, season: int) -> Dictionary:
	if not _cash.has(key):
		var open_bal: int = int(_cash_open_snap.get(acct, 0))
		if not _cash_open_snap.has(acct) and CashLedger != null and CashLedger.is_loaded():
			open_bal = int(CashLedger.balance(StringName(acct)))
		_cash[key] = {
			"season": season,
			"acct": acct,
			"open": open_bal,
			"close": open_bal,
			"in_sell": 0,
			"out_buy": 0,
			"in_wage": 0,
			"out_wage": 0,
			"in_repair": 0,
			"out_repair": 0,
			"in_other": 0,
			"out_other": 0,
		}
	return _cash[key]


static func _ensure_cash_season_open(season: int) -> void:
	if _season_cash_seen.get(season, false):
		return
	_season_cash_seen[season] = true
	if CashLedger == null or not CashLedger.is_loaded() or not TraderRegistry.is_loaded():
		return
	for tid_v in TraderRegistry.all_trader_ids():
		var tv: Variant = TraderRegistry.get_trader(tid_v)
		if typeof(tv) != TYPE_DICTIONARY:
			continue
		var acct: String = String((tv as Dictionary).get("account_id", ""))
		if acct.is_empty():
			continue
		if not _cash_open_snap.has(acct):
			_cash_open_snap[acct] = int(CashLedger.balance(StringName(acct)))


static func _arrival_row(season: int, port: String, good: String) -> Dictionary:
	var key := "%d|%s|%s" % [season, port, good]
	if not _arrivals.has(key):
		_arrivals[key] = {
			"season": season,
			"port": port,
			"good": good,
			"in": 0,
			"out": 0,
			"consume": 0,
			"shortfall": 0,
		}
	return _arrivals[key]


static func _port_of(container: Variant) -> String:
	if typeof(container) != TYPE_DICTIONARY:
		return ""
	var d: Dictionary = container
	if String(d.get(GoodsLedger.KEY_KIND, "")) != GoodsLedger.KIND_MARKET:
		return ""
	return String(d.get(GoodsLedger.KEY_PORT, ""))


static func _seal_shipdays(season_index: int) -> void:
	var keys: Array = _shipday.keys()
	keys.sort()
	for sid in keys:
		var r: Dictionary = _shipday[sid]
		_shipday_lines.append(
			_csv_join(
				[
					season_index,
					r.get("trader_id", ""),
					r.get("ship_id", ""),
					r.get("sail_days", 0),
					r.get("dock_days", 0),
					r.get("cargo_days", 0),
					r.get("reroute_count", 0),
					r.get("idle_无掛單", 0),
					r.get("idle_掛單皆額滿", 0),
					r.get("idle_本港無可出口貨", 0),
					r.get("idle_量<1", 0),
					r.get("idle_吃水或進港不可", 0),
					r.get("idle_可交易不可", 0),
					r.get("idle_探訪上限", 0),
					r.get("idle_其他", 0),
				]
			)
		)
	_shipday.clear()


static func _seal_f4(season_index: int) -> void:
	if not _f4_season.has(season_index):
		_f4_lines.append(_csv_join([season_index, 0, 0, 0]))
		return
	var r: Dictionary = _f4_season[season_index]
	_f4_lines.append(
		_csv_join([season_index, r.get("msgs", 0), r.get("need_sub", 0), r.get("publish", 0)])
	)
	_f4_season.erase(season_index)


static func _seal_cash(season_index: int) -> void:
	var keys: Array = []
	for k in _cash.keys():
		var row: Dictionary = _cash[k]
		if int(row.get("season", -1)) == season_index:
			keys.append(k)
	keys.sort()
	for k in keys:
		var r: Dictionary = _cash[k]
		var close_bal: int = int(r.get("close", 0))
		if CashLedger != null and CashLedger.is_loaded():
			close_bal = int(CashLedger.balance(StringName(String(r["acct"]))))
			r["close"] = close_bal
		var sigma: int = (
			int(r["open"])
			+ int(r["in_sell"])
			- int(r["out_buy"])
			+ int(r["in_wage"])
			- int(r["out_wage"])
			+ int(r["in_repair"])
			- int(r["out_repair"])
			+ int(r["in_other"])
			- int(r["out_other"])
		)
		var check_ok: String = "1" if sigma == close_bal else "0"
		_cash_lines.append(
			_csv_join(
				[
					season_index,
					r["acct"],
					r["open"],
					r["in_sell"],
					r["out_buy"],
					r["in_wage"],
					r["out_wage"],
					r["in_repair"],
					r["out_repair"],
					r["in_other"],
					r["out_other"],
					close_bal,
					sigma,
					check_ok,
				]
			)
		)
		_cash.erase(k)


static func _seal_arrivals(season_index: int) -> void:
	var keys: Array = []
	for k in _arrivals.keys():
		var row: Dictionary = _arrivals[k]
		if int(row.get("season", -1)) == season_index:
			keys.append(k)
	keys.sort()
	for k in keys:
		var r: Dictionary = _arrivals[k]
		_arrival_lines.append(
			_csv_join(
				[
					season_index,
					r["port"],
					r["good"],
					r["in"],
					r["out"],
					r["consume"],
					r["shortfall"],
					"缺",
					"缺",
					"缺",
				]
			)
		)
		_arrivals.erase(k)


static func _record_pop(season_index: int) -> void:
	if not PopulationModel.is_loaded() or not PortRegistry.is_loaded():
		return
	var ports: Array = []
	for p in PortRegistry.all_ids():
		ports.append(String(p))
	ports.sort()
	for port in ports:
		var pid := StringName(port)
		var poor: int = PopulationModel.population(pid, PopulationModel.CLASS_POOR)
		var cit: int = PopulationModel.population(pid, PopulationModel.CLASS_CITIZEN)
		var rich: int = PopulationModel.population(pid, PopulationModel.CLASS_RICH)
		var sat_p: int = PopulationModel.satisfaction(pid, PopulationModel.CLASS_POOR)
		var sat_c: int = PopulationModel.satisfaction(pid, PopulationModel.CLASS_CITIZEN)
		var sat_r: int = PopulationModel.satisfaction(pid, PopulationModel.CLASS_RICH)
		var flows: Dictionary = PopulationModel.season_flow_counts(pid, season_index)
		_pop_lines.append(
			_csv_join(
				[
					season_index,
					port,
					poor,
					cit,
					rich,
					sat_p,
					sat_c,
					sat_r,
					int(flows.get("PF-1", 0)),
					int(flows.get("PF-2", 0)),
					int(flows.get("PF-3", 0)),
					int(flows.get("PF-4", 0)),
					int(flows.get("PF-5", 0)),
					int(flows.get("PF-6", 0)),
					"缺",
					"缺",
				]
			)
		)


static func _csv_join(vals: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for v in vals:
		var s: String = str(v)
		if s.find(",") >= 0 or s.find("\"") >= 0:
			s = "\"%s\"" % s.replace("\"", "\"\"")
		parts.append(s)
	return ",".join(parts)


static func _fmt_trips() -> String:
	var h := (
		"p-trips.csv\n"
		+ "trader_id,ship_id,ship_type,hold_cap,depart_day,from_port,to_port,good_id,qty,"
		+ "buy_total_li,buy_avg_li,band_before,band_after,source,"
		+ "board_mid,board_band,board_age,arrive_day,sell_mid,sell_band_pre,sell_band_post,"
		+ "sell_qty,sell_total_li,"
		+ "unsold_qty,unsold_disposition,wage_li,repair_li,other_fee_li,"
		+ "buy_stock,sell_stock,cargo_days,tf_kind,reroute_legs\n"
	)
	return h + "\n".join(_trip_lines) + ("\n" if not _trip_lines.is_empty() else "")


static func _fmt_shipdays() -> String:
	var h := (
		"p-shipdays.csv\n"
		+ "season_index,trader_id,ship_id,sail_days,dock_days,cargo_days,reroute_count,"
		+ "idle_无掛單,idle_掛單皆額滿,idle_本港無可出口貨,idle_量<1,"
		+ "idle_吃水或進港不可,idle_可交易不可,idle_探訪上限,idle_其他\n"
	)
	return h + "\n".join(_shipday_lines) + ("\n" if not _shipday_lines.is_empty() else "")


static func _fmt_cash() -> String:
	var h := (
		"p-cash.csv\n"
		+ "season_index,account_id,open,"
		+ "in_sell,out_buy,in_wage,out_wage,in_repair,out_repair,in_other,out_other,"
		+ "close,sigma,check\n"
	)
	return h + "\n".join(_cash_lines) + ("\n" if not _cash_lines.is_empty() else "")


static func _flush_listings() -> void:
	var keys: Array = _listing_meta.keys()
	keys.sort()
	for mk in keys:
		var m: Dictionary = _listing_meta[mk]
		var claims: int = int(_week_claims.get(mk, 0))
		var fulls: int = int(_week_full_skips.get(mk, 0))
		_listing_lines.append(
			"%d,%d,%s,%d,%d,%d,%d,%d,%d"
			% [
				int(m["week"]),
				int(m["day"]),
				String(m["port"]),
				int(m["exportable"]),
				int(m["cands"]),
				int(m["kept"]),
				claims,
				fulls,
				int(m["visit_len"]),
			]
		)
	_listing_meta.clear()
	## Keep claim maps only for current accumulating week; clear flushed keys' claim tallies.
	_week_claims.clear()
	_week_full_skips.clear()


static func _fmt_listings() -> String:
	var h := (
		"p-listings.csv\n"
		+ "week_index,day,port_id,exportable_goods,deliverable_cands,kept_listings,"
		+ "claims,claim_full_skips,visit_list_len\n"
	)
	if _listing_lines.is_empty():
		return h + "缺,,,,,,,,INT或TF未重建掛單\n"
	return h + "\n".join(_listing_lines) + "\n"


static func _fmt_arrivals() -> String:
	var h := (
		"p-arrivals.csv\n"
		+ "season_index,port_id,good_id,trader_in,trader_out,local_consume,shortfall_total,"
		+ "shortfall_poor,shortfall_citizen,shortfall_rich\n"
	)
	return h + "\n".join(_arrival_lines) + ("\n" if not _arrival_lines.is_empty() else "")


static func _fmt_pop() -> String:
	var h := (
		"p-pop.csv\n"
		+ "season_index,port_id,poor,citizen,rich,sat_poor,sat_citizen,sat_rich,"
		+ "pf1,pf2,pf3,pf4,pf5,pf6,class_up,class_down\n"
	)
	return h + "\n".join(_pop_lines) + ("\n" if not _pop_lines.is_empty() else "")


static func _flush_f2() -> void:
	var keys: Array = _f2_meta.keys()
	keys.sort()
	for fk in keys:
		var m: Dictionary = _f2_meta[fk]
		var claimed: int = int(_f2_claims.get(fk, 0))
		_f2_lines.append(
			_csv_join(
				[
					m.get("week", ""),
					m.get("day", ""),
					m.get("origin", ""),
					m.get("dest", ""),
					m.get("good", ""),
					m.get("band", ""),
					m.get("need", ""),
					m.get("k", ""),
					m.get("Q", ""),
					claimed,
					m.get("in_transit", ""),
					m.get("need_after", ""),
				]
			)
		)
	_f2_meta.clear()
	_f2_claims.clear()


static func _fmt_f2() -> String:
	var h := (
		"p-f2.csv\n"
		+ "week_index,day,origin,dest,good,band,need,k,Q,claimed,in_transit,need_after\n"
	)
	if _f2_lines.is_empty():
		return h + "缺,,,,,,,,,,,F2 off或無掛單\n"
	return h + "\n".join(_f2_lines) + "\n"


static func _fmt_f4() -> String:
	var h := "p-f4.csv\n" + "season_index,outbound_msgs,need_subtracted,publish_msgs\n"
	return h + "\n".join(_f4_lines) + ("\n" if not _f4_lines.is_empty() else "")


static func _write_text(path: String, body: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("PROBE_1801: write fail %s err=%s" % [path, FileAccess.get_open_error()])
		return
	f.store_string(body)
	f.close()
