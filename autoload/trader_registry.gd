extends Node
## Autoload: TraderRegistry — SYS-17 ST-TRADER (03_Systems 17.1／WP-36／D-104(c)／D-109).
## _ready() only clears fields; load／boot steps via SimLoop (2.2-01／D-23g).
## Cash／goods／ships stay in their ledgers (D-23b). Bankruptcy liquidation is SYS-22 (D-50);
## M1b only freezes (D-109(d)).

signal trader_plan_set(trader_id: StringName, ship_id: StringName, plan: Dictionary)
signal trader_retired(trader_id: StringName)

const SYS_ID := &"SYS-17"
const SCRIPT_PATH := "res://autoload/trader_registry.gd"
const CURVE_PATH := "res://data/market/price_curve.tres"

const ERR_SYS17_01 := &"ERR-SYS17-01"
const ERR_SYS17_02 := &"ERR-SYS17-02"
const ERR_SYS17_03 := &"ERR-SYS17-03"
const ERR_SYS17_04 := &"ERR-SYS17-04"
const ERR_SYS17_05 := &"ERR-SYS17-05"
const ERR_SYS17_06 := &"ERR-SYS17-06"
const ERR_SYS17_07 := &"ERR-SYS17-07"

const PRM_COUNT := "PRM-SYS17-MERCHANT_COUNT_MAX"
const PRM_START_CASH := "PRM-SYS17-START_CASH"
const PRM_SHIP_MIX := "PRM-SYS17-SHIP_MIX"
const PRM_TIER_MIX := "PRM-SYS17-TIER_MIX"
const PRM_EXPLORE_RATE := "PRM-SYS17-EXPLORE_RATE"
const PRM_EXPLORE_QTY := "PRM-SYS17-EXPLORE_QTY"
const PRM_PROFIT_MIN := "PRM-SYS17-PROFIT_MIN_LI"
const PRM_IDLE_MAX := "PRM-SYS17-IDLE_DAYS_MAX"
const PRM_LOSS_TOL := "PRM-SYS17-LOSS_TOL_PPM"
const PRM_SHALLOW_SHARE := "PRM-SYS17-SHALLOW_SHARE_PPM" ## D-150④
const PRM_PPM := "PRM-SYS06-PPM_SCALE"
const PRM_TICKS_PER_DAY := "PRM-SYS00-TICKS_PER_DAY"
const PRM_ARREARS_LIM := "PRM-SYS05-ARREARS_SEASONS_TO_BANKRUPT"
const PRM_TPW := "PRM-SYS13-TICKS_PER_WAYPOINT"
const PRM_CAPACITY := "PRM-SYS13-CAPACITY"
const PRM_CREW := "PRM-SYS13-CREW"

const MODE_IDLE := &"IDLE"
const MODE_SAILING := &"SAILING"
const MODE_RETIRED := &"RETIRED"

const SHIP_TYPE := &"SH-03" ## D-104(c)／D-94 third type (250 擔); non-shallow slot
const SHIP_TYPE_SHALLOW := &"SH-01" ## D-150④ 沙船 slot
const TRADER_ID_FMT := "TR-%03d"
const ACCOUNT_TOKEN_FMT := "TR-%03d"
const PURPOSE_EXPLORE := "EXPLORE"
const TAX_LI := 0 ## D-109(b) until WP-39
const PRM_TOP_N := "PRM-SYS17-TOP_N_PRECISE"
## D-150④ Owner range for PRM-SYS17-SHALLOW_SHARE_PPM (ppm).
const SHALLOW_SHARE_PPM_MIN := 600000
const SHALLOW_SHARE_PPM_MAX := 1000000

## CashLedger second genesis exception (D-23c); AUTHORIZED_REQUESTERS unchanged.

var _loaded: bool = false
var _enabled: bool = false
var _qual_open: bool = false
var _genesis_granted: bool = false
var _last_error: Dictionary = {}
var _traders: Dictionary = {} ## trader_id:String → Dictionary
var _frozen: Dictionary = {} ## account_id:String → true (D-109(d) M1b)
var _voyage_days: Dictionary = {} ## "from|to" → int days
var _curve_weeks: PackedFloat64Array = PackedFloat64Array()
var _curve_mults: PackedFloat64Array = PackedFloat64Array()
var _pending_signals: Array = []
var _day_errors: Array = []
## Explore seed from scenario (FRM-SYS23-03／FRM-SYS17-04). No module-fixed default (F3).
var _rng_seed: int = 0
## Test-only destination intel inject (F2: product／sim must not depend on this; default empty).
## Key "port|good" → {mid_li:int, weeks:float}；null mid → no candidate.
var _intel_override: Dictionary = {}
## 17-63 Z2: optional M1bDiagZ (null = off).
var _diag_z: RefCounted = null
## D-123(c)／K3: per-season sail count and cargo by departure port.
## Key "season_index|port_id" → int sails / Dictionary good→dan / margin accumulators.
var _season_sails: Dictionary = {}
var _season_cargo: Dictionary = {}
var _season_margin_sum: Dictionary = {}
var _season_margin_n: Dictionary = {}
## FRM-SYS17-04（D-150）：explore gap(D) 日內快取（當日散商處理前牙行板；日內不更新）。
var _gap_by_dest: Dictionary = {} ## dest:String → int
var _gap_day: int = -1


func _ready() -> void:
	_clear_runtime()


func season_sail_count(port_id: StringName, season_index: int) -> int:
	## D-123(c): sails departed from port_id during season_index.
	return int(_season_sails.get(_season_port_key(season_index, port_id), 0))


func season_cargo_dan(port_id: StringName, season_index: int) -> Dictionary:
	## D-123(c): good_id → dan departed from port_id during season_index.
	var v: Variant = _season_cargo.get(_season_port_key(season_index, port_id), {})
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	return (v as Dictionary).duplicate(true)


func season_avg_daily_margin_li(port_id: StringName, season_index: int) -> int:
	var key := _season_port_key(season_index, port_id)
	var n: int = int(_season_margin_n.get(key, 0))
	if n < 1:
		return 0
	return int(_season_margin_sum.get(key, 0)) / n


func ships_in_port_count(port_id: StringName) -> int:
	## Docked trader ships currently at port_id.
	if not _enabled or not _loaded or not ShipRegistry.is_loaded():
		return 0
	var n := 0
	for tid in all_trader_ids():
		var t: Dictionary = _traders[String(tid)]
		if bool(t.get("retired", false)):
			continue
		for sid_v in t["ship_ids"]:
			var info: Dictionary = ShipRegistry.ship_info(sid_v)
			if info.is_empty():
				continue
			if StringName(info.get("state", &"")) != Ship.STATE_DOCKED:
				continue
			if String(info.get("port_id", "")) == String(port_id):
				n += 1
	return n


func frozen_trader_count(port_id: StringName) -> int:
	## Frozen traders that have at least one ship at port_id (docked or any).
	if not _enabled or not _loaded:
		return 0
	var n := 0
	for tid in all_trader_ids():
		var t: Dictionary = _traders[String(tid)]
		if not is_frozen(t["account_id"]):
			continue
		var at_port := false
		for sid_v in t["ship_ids"]:
			var info: Dictionary = ShipRegistry.ship_info(sid_v)
			if info.is_empty():
				continue
			if String(info.get("port_id", "")) == String(port_id):
				at_port = true
				break
		if at_port:
			n += 1
	return n


func _season_port_key(season_index: int, port_id: StringName) -> String:
	return "%d|%s" % [season_index, String(port_id)]


func _record_season_sail(
	from_port: StringName, good_id: StringName, qty: int, daily_margin_li: int
) -> void:
	var si: int = Clock.season_index if Clock != null else 0
	var key := _season_port_key(si, from_port)
	_season_sails[key] = int(_season_sails.get(key, 0)) + 1
	if not _season_cargo.has(key):
		_season_cargo[key] = {}
	var cargo: Dictionary = _season_cargo[key]
	var g_s := String(good_id)
	cargo[g_s] = int(cargo.get(g_s, 0)) + qty
	_season_margin_sum[key] = int(_season_margin_sum.get(key, 0)) + daily_margin_li
	_season_margin_n[key] = int(_season_margin_n.get(key, 0)) + 1


func set_layers(traders_on: bool, qual_open: bool) -> void:
	## D-109(e)／scenario layers.TRADERS／QUAL_OPEN. Call before apply_boot_steps.
	_enabled = traders_on
	_qual_open = qual_open


func set_rng_seed(seed: int) -> void:
	_rng_seed = seed


func set_diag_z(diag: RefCounted) -> void:
	## 17-63 Z2: attach gated diag sink (M1bDiagZ) or null to clear.
	_diag_z = diag


func set_intel_override(port_id: StringName, good_id: StringName, mid_li: Variant, weeks: Variant = null) -> void:
	## Test／fixture only (F2): product／sim paths use IntelLedger.board_for(actor, P, O, g).
	var key := "%s|%s" % [String(port_id), String(good_id)]
	if mid_li == null:
		_intel_override.erase(key)
		return
	_intel_override[key] = {"mid_li": int(mid_li), "weeks": weeks}


func clear_intel_overrides() -> void:
	_intel_override.clear()


func mark_frozen(account_id: StringName, frozen: bool = true) -> void:
	## D-109(d): M1b freeze until SYS-22. Also used by freeze-skip tests.
	var k := String(account_id)
	if frozen:
		_frozen[k] = true
	else:
		_frozen.erase(k)


func is_frozen(account_id: StringName) -> bool:
	if CashLedger.has_method("is_frozen"):
		return CashLedger.is_frozen(account_id)
	return _frozen.has(String(account_id))


func is_loaded() -> bool:
	return _loaded


func is_enabled() -> bool:
	return _enabled


func last_error() -> Dictionary:
	return _last_error.duplicate(true)


func take_day_errors() -> Array:
	var out: Array = _day_errors.duplicate(true)
	_day_errors.clear()
	return out


func load_and_validate() -> Array:
	## Validate SYS17 PRMs when traders layer enabled; otherwise no-op.
	var errors: Array = []
	_clear_runtime_keep_layers()
	if not _enabled:
		_loaded = false
		return errors
	if not Params.is_loaded():
		errors.append(_err(ERR_SYS17_01, "Params", null, "Params must load before TraderRegistry"))
		_emit(errors)
		return errors
	for key in [
		PRM_COUNT, PRM_START_CASH, PRM_SHIP_MIX, PRM_TIER_MIX, PRM_EXPLORE_RATE,
		PRM_EXPLORE_QTY, PRM_PROFIT_MIN, PRM_IDLE_MAX, PRM_LOSS_TOL, PRM_PPM, PRM_TOP_N,
		PRM_SHALLOW_SHARE
	]:
		if not Params.has_prm(StringName(key)):
			errors.append(_err(ERR_SYS17_01, key, null, "missing PRM (ERR-SYS17-01)"))
	if not errors.is_empty():
		_emit(errors)
		return errors
	var n: int = Params.get_int(StringName(PRM_COUNT))
	if n < 1:
		errors.append(_err(ERR_SYS17_01, PRM_COUNT, n, "MERCHANT_COUNT_MAX must be ≥ 1"))
	var top_n: int = Params.get_int(StringName(PRM_TOP_N))
	if top_n < 1:
		errors.append(_err(ERR_SYS17_01, PRM_TOP_N, top_n, "TOP_N_PRECISE must be ≥ 1"))
	## D-150④: SHALLOW_SHARE_PPM in [600000, 1000000]; no silent default.
	var shallow_s: int = Params.get_int(StringName(PRM_SHALLOW_SHARE))
	if shallow_s < SHALLOW_SHARE_PPM_MIN or shallow_s > SHALLOW_SHARE_PPM_MAX:
		errors.append(
			_err(
				ERR_SYS17_01,
				PRM_SHALLOW_SHARE,
				shallow_s,
				"SHALLOW_SHARE_PPM out of range (ERR-SYS17-01)"
			)
		)
	var mix: Variant = Params.get_value(StringName(PRM_SHIP_MIX))
	if typeof(mix) != TYPE_ARRAY and not (mix is PackedInt32Array) and not (mix is PackedInt64Array):
		errors.append(_err(ERR_SYS17_01, PRM_SHIP_MIX, mix, "SHIP_MIX must be int array"))
	elif _array_len(mix) != n:
		errors.append(_err(ERR_SYS17_01, PRM_SHIP_MIX, _array_len(mix), "SHIP_MIX length must equal MERCHANT_COUNT_MAX"))
	var tier: Variant = Params.get_value(StringName(PRM_TIER_MIX))
	if typeof(tier) != TYPE_ARRAY and not (tier is PackedInt32Array) and not (tier is PackedInt64Array):
		errors.append(_err(ERR_SYS17_01, PRM_TIER_MIX, tier, "TIER_MIX must be int array"))
	elif _array_len(tier) != n:
		errors.append(_err(ERR_SYS17_01, PRM_TIER_MIX, _array_len(tier), "TIER_MIX length must equal MERCHANT_COUNT_MAX"))
	_load_curve()
	if not errors.is_empty():
		_emit(errors)
		return errors
	_loaded = true
	return errors


func apply_boot_steps() -> Array:
	## FRM-SYS17-06／07: ① roster+accounts → ② grant_genesis_cash → ③ ships+crew.
	## Call after SimLoop validation／player genesis; no-op if traders off.
	var errors: Array = []
	if not _enabled:
		return errors
	errors.append_array(load_and_validate())
	if not errors.is_empty() or not _loaded:
		return errors
	errors.append_array(_step_create_roster())
	if not errors.is_empty():
		return errors
	var g_rc: Error = grant_genesis_cash()
	if g_rc != OK:
		var ge: Dictionary = last_error()
		if ge.is_empty():
			ge = _err(ERR_SYS17_02, "grant_genesis_cash", g_rc, "genesis failed")
		errors.append(ge)
		return errors
	errors.append_array(_step_assign_ships())
	if not errors.is_empty():
		return errors
	_build_voyage_matrix()
	return errors


func grant_genesis_cash() -> Error:
	## FRM-SYS17-06／D-23c: SOURCE → each ACT-TR-nnn；cash = ships × START_CASH (D-104(c)).
	assert(_loaded or _enabled, "TraderRegistry.grant_genesis_cash before enable")
	_clear_last()
	if _genesis_granted:
		_record(ERR_SYS17_02, "grant_genesis_cash", true, "GENESIS_ALREADY_GRANTED")
		return FAILED
	if not CashLedger.is_loaded():
		_record(ERR_SYS17_01, "CashLedger", null, "CashLedger not loaded")
		return FAILED
	var start_per_ship: int = Params.get_int(StringName(PRM_START_CASH))
	var entries: Array = []
	var total: int = 0
	var ids: PackedStringArray = all_trader_ids()
	for tid in ids:
		var t: Dictionary = _traders[String(tid)]
		var ships_n: int = (t["ship_ids"] as Array).size()
		if ships_n < 1:
			## Ships not yet assigned — use SHIP_MIX count.
			ships_n = int(t.get("ship_count_planned", 1))
		var cash: int = start_per_ship * ships_n
		total += cash
		entries.append(CashLedger.make_entry(t["account_id"], cash))
	if total <= 0 or entries.is_empty():
		_record(ERR_SYS17_04, "grant_genesis_cash", total, "no traders to fund")
		return FAILED
	entries.insert(0, CashLedger.make_entry(CashLedger.ID_SOURCE, 0 - total))
	var rc: Error = CashLedger.post(
		entries, CashLedger.REASON_GENESIS_CASH, CashLedger.REQUESTER_TRADER_GENESIS_GRANT
	)
	if rc != OK:
		_last_error = CashLedger.last_error().duplicate(true)
		push_error("TraderRegistry: genesis post failed %s" % str(_last_error))
		return FAILED
	_genesis_granted = true
	return OK


func get_trader(id: StringName) -> Variant:
	## H: Resource-like Dictionary; missing → null + last_error (D-08c).
	_clear_last()
	var key := String(id)
	if not _traders.has(key):
		_record(ERR_SYS17_03, "trader_id", id, "UNKNOWN_TRADER")
		return null
	return (_traders[key] as Dictionary).duplicate(true)


func all_trader_ids() -> PackedStringArray:
	var keys: Array = _traders.keys()
	keys.sort()
	return PackedStringArray(keys)


func retire(trader_id: StringName) -> Error:
	## FRM-SYS17-08／D-50: SYS-22 calls after liquidation; mode → RETIRED only.
	_clear_last()
	var key := String(trader_id)
	if not _traders.has(key):
		_record(ERR_SYS17_03, "trader_id", trader_id, "UNKNOWN_TRADER")
		return FAILED
	var t: Dictionary = _traders[key]
	for sid_v in t["ship_ids"]:
		var info: Dictionary = ShipRegistry.ship_info(sid_v)
		if not info.is_empty() and StringName(info.get("state", &"")) == Ship.STATE_SAILING:
			_record(ERR_SYS17_07, "trader_id", trader_id, "RETIRE_WHILE_SAILING")
			return FAILED
	t["mode"] = MODE_RETIRED
	t["retired"] = true
	t["plans"] = {}
	_queue_signal("trader_retired", [trader_id])
	return OK


func daily_step(day: int) -> Array:
	## FRM-SYS17-01／03／05；D-104(c)⑤ perf. Insert after IntelLedger (17.1 F／25.1).
	_day_errors.clear()
	if not _enabled or not _loaded:
		return _day_errors
	## 17-99 TF T8: skip freeze while TF on (no bankruptcy).
	if not M1bTf1799.is_on():
		_refresh_freeze_from_arrears()
	_build_board_cache_day()
	M1bTf1799.on_daily_step_begin(day)
	M1bProbe1801.on_daily_step_begin(day)
	## FRM-SYS17-04（D-150）：gap(D) 於當日散商處理前快取一次。
	## TF on → T9: skip explore lottery (T5 replaces A1).
	var explore_set: Dictionary = {}
	if M1bTf1799.is_on():
		pass
	else:
		_cache_explore_gaps(day)
		explore_set = _pick_explore_traders(day)
	## Process (trader_id, ship_id) ascending (D-109 plan-per-ship).
	var pairs: Array = []
	for tid in all_trader_ids():
		var t: Dictionary = _traders[String(tid)]
		if bool(t.get("retired", false)) or t.get("mode") == MODE_RETIRED:
			continue
		if is_frozen(t["account_id"]):
			continue
		var sids: Array = t["ship_ids"]
		var sorted_ships: Array = sids.duplicate()
		sorted_ships.sort_custom(func(a, b): return String(a) < String(b))
		for sid in sorted_ships:
			pairs.append([tid, sid])
	pairs.sort_custom(func(a, b):
		var ta := String(a[0])
		var tb := String(b[0])
		if ta != tb:
			return ta < tb
		return String(a[1]) < String(b[1])
	)
	var diag_eval := 0
	var diag_excl_ports: Dictionary = {}
	var diag_sails := 0
	for pair in pairs:
		var tid: StringName = pair[0]
		var sid: StringName = pair[1]
		var st: Dictionary = _process_ship_day(tid, sid, day, explore_set.has(String(tid)))
		diag_eval += int(st.get("evaluable", 0))
		diag_sails += int(st.get("sailed", 0))
		var excl_v: Variant = st.get("excl_dests", {})
		if typeof(excl_v) == TYPE_DICTIONARY:
			for dk in (excl_v as Dictionary).keys():
				diag_excl_ports[String(dk)] = true
	if _diag_z != null and _diag_z.has_method("note_day_eval"):
		_diag_z.call(
			"note_day_eval",
			day,
			diag_eval,
			diag_excl_ports.size(),
			explore_set.size(),
			diag_sails
		)
	M1bTf1799.on_daily_step_end(day)
	M1bProbe1801.on_daily_step_end(day)
	return _day_errors


func flush_signals() -> void:
	for item_v in _pending_signals:
		var item: Dictionary = item_v
		var n: String = String(item["name"])
		var args: Array = item["args"]
		if n == "trader_plan_set":
			trader_plan_set.emit(args[0], args[1], args[2])
		elif n == "trader_retired":
			trader_retired.emit(args[0])
	_pending_signals.clear()


# --- boot helpers ---


func _step_create_roster() -> Array:
	var errors: Array = []
	var n: int = Params.get_int(StringName(PRM_COUNT))
	var mix: Array = _to_int_array(Params.get_value(StringName(PRM_SHIP_MIX)))
	var tiers: Array = _to_int_array(Params.get_value(StringName(PRM_TIER_MIX)))
	for i in range(n):
		var idx: int = i + 1
		var tid := StringName(TRADER_ID_FMT % idx)
		var acct := CashLedger.make_actor_id(ACCOUNT_TOKEN_FMT % idx)
		if CashLedger.create_account(acct, Account.Kind.ACTOR, tid) != OK:
			errors.append(CashLedger.last_error())
			continue
		_traders[String(tid)] = {
			"trader_id": tid,
			"account_id": acct,
			"ship_ids": [],
			"ship_count_planned": int(mix[i]),
			"qualifications": {"tier": int(tiers[i])},
			"mode": MODE_IDLE,
			"plans": {}, ## ship_id → plan
			"idle_days": {}, ## ship_id → int
			"retired": false,
			"home_port": &"",
		}
	return errors


func _step_assign_ships() -> Array:
	## D-109(a): ships by opening pop largest-remainder; same trader → same port; ties port_id asc.
	var errors: Array = []
	if not ShipRegistry.is_loaded():
		errors.append(_err(ERR_SYS17_04, "ShipRegistry", null, "ShipRegistry required for ships"))
		return errors
	var ports: Array = _opening_port_pops()
	if ports.is_empty():
		errors.append(_err(ERR_SYS17_04, "ports", null, "no ports for ship allocation"))
		return errors
	var total_ships: int = 0
	for tid in all_trader_ids():
		total_ships += int((_traders[String(tid)] as Dictionary).get("ship_count_planned", 0))
	if total_ships < 1:
		errors.append(_err(ERR_SYS17_04, PRM_SHIP_MIX, total_ships, "NO_SHIP"))
		return errors
	var alloc: Array = _largest_remainder_ports(ports, total_ships)
	## Assign traders in id order into port buckets (ships of one trader stay together).
	var port_slots: Dictionary = {} ## port → remaining capacity
	for row in alloc:
		port_slots[String(row["port_id"])] = int(row["ships"])
	var port_order: Array = port_slots.keys()
	port_order.sort()
	var crew_map: Dictionary = Params.get_value(StringName(PRM_CREW))
	## D-150④: global ship index k (trader id asc, ship seq asc from 0); SH-01／SH-03 by ceili share.
	var shallow_s: int = Params.get_int(StringName(PRM_SHALLOW_SHARE))
	var ppm: int = Params.get_int(StringName(PRM_PPM))
	if ppm < 1:
		errors.append(_err(ERR_SYS17_01, PRM_PPM, ppm, "PPM_SCALE must be ≥ 1"))
		return errors
	var k_global: int = 0
	for tid in all_trader_ids():
		var t: Dictionary = _traders[String(tid)]
		var need: int = int(t["ship_count_planned"])
		var chosen := &""
		for p in port_order:
			if int(port_slots.get(p, 0)) >= need:
				chosen = StringName(p)
				port_slots[p] = int(port_slots[p]) - need
				break
		if chosen == &"":
			## Fallback: any port with remaining, even if < need (should not happen with LR).
			for p in port_order:
				if int(port_slots.get(p, 0)) > 0:
					chosen = StringName(p)
					port_slots[p] = maxi(0, int(port_slots[p]) - need)
					break
		if chosen == &"":
			chosen = StringName(port_order[0])
		t["home_port"] = chosen
		var beggars_before: int = 0
		if PopulationModel.is_loaded():
			beggars_before = PopulationModel.beggars(chosen)
		for _s in range(need):
			var ship_type: StringName = _ship_type_for_index(k_global, shallow_s, ppm)
			var crew_n: int = int(crew_map.get(String(ship_type), 0))
			if crew_n < 1:
				errors.append(
					_err(ERR_SYS17_04, PRM_CREW, crew_n, "CREW[%s] required" % String(ship_type))
				)
				k_global += 1
				continue
			var sid: StringName = ShipRegistry.spawn_docked_ship(
				ship_type, t["account_id"], chosen, crew_n
			)
			if sid == &"":
				errors.append(_err(ERR_SYS17_04, "spawn", tid, "ship spawn failed"))
				k_global += 1
				continue
			(t["ship_ids"] as Array).append(sid)
			(t["plans"] as Dictionary)[String(sid)] = TradeEvaluator.empty_plan()
			(t["idle_days"] as Dictionary)[String(sid)] = 0
			k_global += 1
		if PopulationModel.is_loaded():
			var beggars_after: int = PopulationModel.beggars(chosen)
			if beggars_after < beggars_before:
				errors.append(
					_err(ERR_SYS17_04, "sailors", chosen, "opening crew must not reduce beggars (D-23e)")
				)
	## Verify at least one ship.
	var any_ship := false
	for tid2 in all_trader_ids():
		if not (_traders[String(tid2)]["ship_ids"] as Array).is_empty():
			any_ship = true
			break
	if not any_ship:
		errors.append(_err(ERR_SYS17_04, "ships", 0, "NO_SHIP"))
	return errors


func _opening_port_pops() -> Array:
	## [{port_id, pop}] sorted port_id asc.
	var out: Array = []
	if not PortRegistry.is_loaded():
		return out
	for pid_v in PortRegistry.all_ids():
		var pid: StringName = pid_v
		var pop: int = 0
		if PopulationModel.is_loaded():
			pop = PopulationModel.population(pid)
		out.append({"port_id": pid, "pop": pop})
	out.sort_custom(func(a, b): return String(a["port_id"]) < String(b["port_id"]))
	return out


func _largest_remainder_ports(ports: Array, total_ships: int) -> Array:
	## D-109(a): quota = floor(pop／Σpop × N); remainders fill; ties port_id asc (already sorted).
	var sum_pop: int = 0
	for p in ports:
		sum_pop += int(p["pop"])
	var result: Array = []
	var assigned: int = 0
	var fracs: Array = []
	for p in ports:
		var pop: int = int(p["pop"])
		var exact: float = 0.0
		if sum_pop > 0:
			exact = float(pop) * float(total_ships) / float(sum_pop)
		var base: int = floori(exact)
		result.append({"port_id": p["port_id"], "ships": base, "frac": exact - float(base)})
		assigned += base
	var remain: int = total_ships - assigned
	fracs = result.duplicate()
	fracs.sort_custom(func(a, b):
		if float(a["frac"]) != float(b["frac"]):
			return float(a["frac"]) > float(b["frac"])
		return String(a["port_id"]) < String(b["port_id"])
	)
	for i in range(remain):
		if i >= fracs.size():
			break
		var pid := String(fracs[i]["port_id"])
		for row in result:
			if String(row["port_id"]) == pid:
				row["ships"] = int(row["ships"]) + 1
				break
	return result


func _build_voyage_matrix() -> void:
	## D-104(c)⑤: once at boot — days = ceili(waypoints × TPW ／ TICKS_PER_DAY).
	_voyage_days.clear()
	if not SeaLanes.is_loaded() or not PortRegistry.is_loaded():
		return
	var tpd: int = Params.get_int(StringName(PRM_TICKS_PER_DAY))
	if tpd < 1:
		tpd = 1
	var tpw_map: Dictionary = Params.get_value(StringName(PRM_TPW))
	var tpw: int = int(tpw_map.get(String(SHIP_TYPE), 1))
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
			var days: int = ceili(float(wp * tpw) / float(tpd))
			if days < 1:
				days = 1
			_voyage_days["%s|%s" % [a, b]] = days


# --- daily ---


func _refresh_freeze_from_arrears() -> void:
	## D-109(d): when arrears_seasons ≥ limit, freeze (no SYS-22 yet).
	if not CashLedger.is_loaded() or not Params.has_prm(StringName(PRM_ARREARS_LIM)):
		return
	var lim: int = Params.get_int(StringName(PRM_ARREARS_LIM))
	for tid in all_trader_ids():
		var t: Dictionary = _traders[String(tid)]
		var acct: StringName = t["account_id"]
		if CashLedger.arrears_seasons(acct) >= lim:
			mark_frozen(acct, true)


func _build_board_cache_day() -> void:
	## D-104(c)⑤ shared mid cache reserved; per-candidate board_for is authoritative (F2).
	pass


func _pick_explore_traders(day: int) -> Dictionary:
	var out: Dictionary = {}
	var rate: float = Params.get_float(StringName(PRM_EXPLORE_RATE))
	if rate <= 0.0:
		return out
	var ids: PackedStringArray = all_trader_ids()
	## F4① GAP: EXPLORE_RATE is 定點數 0..1 (not ppm); FRM-SYS17-04 writes no integer
	## precision for n×rate — do not invent ppm conversion (dispatch: 列缺口停該項).
	var n_pick: int = int(floor(float(ids.size()) * rate + 1e-9))
	if n_pick < 1 and rate > 0.0 and not ids.is_empty():
		n_pick = 1
	## Deterministic: score each trader by SplitMix output; take lowest n_pick ids by score then id.
	var scored: Array = []
	for tid in ids:
		var seed: int = Rng.derive_seed(_rng_seed, day, String(tid), "", PURPOSE_EXPLORE)
		var step: Array = Rng.next(seed)
		scored.append({"id": String(tid), "r": int(step[1])})
	scored.sort_custom(func(a, b):
		if int(a["r"]) != int(b["r"]):
			return int(a["r"]) < int(b["r"])
		return String(a["id"]) < String(b["id"])
	)
	for i in range(mini(n_pick, scored.size())):
		out[String(scored[i]["id"])] = true
	return out


func _process_ship_day(tid: StringName, sid: StringName, day: int, explore: bool) -> Dictionary:
	var empty := {"evaluable": 0, "excl_dests": {}, "sailed": 0}
	var t: Dictionary = _traders[String(tid)]
	var info: Dictionary = ShipRegistry.ship_info(sid)
	if info.is_empty():
		return empty
	var plans: Dictionary = t["plans"]
	var plan: Dictionary = plans.get(String(sid), TradeEvaluator.empty_plan())
	var state: StringName = StringName(info.get("state", &""))
	## FRM-SYS17-05: arrival day → sell.
	if state == Ship.STATE_DOCKED and StringName(plan.get("phase", &"")) == TradeEvaluator.PHASE_OUTBOUND:
		_try_sell(tid, sid, t, plan, info)
		plan = plans.get(String(sid), TradeEvaluator.empty_plan())
		info = ShipRegistry.ship_info(sid)
		state = StringName(info.get("state", &""))
		if M1bTf1799.is_on() and state == Ship.STATE_DOCKED:
			M1bTf1799.note_arrival_port(StringName(info.get("port_id", &"")), day)
	if state != Ship.STATE_DOCKED:
		return empty
	if StringName(plan.get("phase", &"")) != TradeEvaluator.PHASE_NONE:
		## Still holding outbound goods that failed to sell — wait.
		if StringName(plan.get("phase", &"")) == TradeEvaluator.PHASE_OUTBOUND:
			return empty
	## 17-99 TF: replace INT dest/cargo path entirely when on (no fallthrough).
	if M1bTf1799.is_on():
		return _try_tf_sail(tid, sid, t, info, day)
	## Idle docked → evaluate.
	return _evaluate_and_maybe_sail(tid, sid, t, info, explore)


func _try_sell(tid: StringName, sid: StringName, t: Dictionary, plan: Dictionary, info: Dictionary) -> void:
	var good: StringName = plan.get("good_id", &"")
	var port: StringName = StringName(info.get("port_id", &""))
	var acct: StringName = t["account_id"]
	var hold_id: StringName = StringName(GoodsLedger.CONTAINER_ID_FMT_HOLD % String(sid))
	var hold_dict: Dictionary = GoodsLedger.make_hold(String(sid), String(acct))
	var qty: int = GoodsLedger.get_qty(hold_dict, good)
	if qty <= 0:
		_note_plan_inconsistent(tid, sid, "OUTBOUND but hold empty")
		_clear_plan(t, sid)
		t["mode"] = MODE_IDLE
		if M1bProbe1801.is_active():
			M1bProbe1801.on_trip_arrive_sell(
				String(sid), int(Clock.day), "", "", 0, 0, 0, "hold_empty", "", ""
			)
		return
	## 17-102 F4: publish carried outbound at arrival port (before sell).
	if M1bTf1802.f4():
		var pub_n: int = M1bTf1802.on_ship_arrive_publish(sid, port, int(Clock.day))
		if M1bProbe1801.is_active() and pub_n > 0:
			M1bProbe1801.note_f4_publish(pub_n)
	var sell_qty: int = qty
	var tf_leg: int = int(plan.get("tf_leg", 1))
	var tf_kind: String = String(plan.get("tf_kind", ""))
	## 17-102 F5/F6: sell-to-eq unless 2nd-leg dump; F6 if already ≤2.
	if M1bTf1799.is_on() and M1bTf1802.f5() and tf_leg < 2 and tf_kind != "reroute_dump":
		sell_qty = M1bTf1802.sell_qty_to_equilibrium(port, good, qty)
		if sell_qty < 1 and M1bTf1802.f6():
			## Already ≤2 → F6 reroute remaining (no sell here).
			if _tf_try_reroute(tid, sid, t, plan, info, qty):
				return
			## No reroute dest → dump all.
			sell_qty = qty
		elif sell_qty < 1:
			sell_qty = qty
		elif sell_qty < qty and not M1bTf1802.f6():
			## F5 without F6: sell-to-eq then dump rest same day.
			pass
	if sell_qty < 1:
		return
	var sell_band_pre: Variant = ""
	var sell_stock: Variant = ""
	if M1bProbe1801.is_active():
		sell_band_pre = M1bProbe1801.band_from_mid(String(port), String(good))
		sell_stock = M1bProbe1801.market_stock(String(port), String(good))
	var quote: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_SELL, sell_qty)
	var preview: int = int(quote.get(MarketPricer.KEY_TOTAL_LI, 0))
	var sell_band_post: Variant = quote.get(MarketPricer.KEY_BAND_AFTER, "")
	var sell_mid: Variant = quote.get(MarketPricer.KEY_MID_AFTER, "")
	var seq: int = TradeDesk.execute_trade(
		acct, hold_id, port, good, MarketPricer.SIDE_SELL, sell_qty, preview
	)
	if seq < 1:
		## Stay; retry next day (FRM-SYS17-05). Trip stub stays open.
		_day_errors.append(_wrap_trade_reject(tid, TradeDesk.last_error()))
		return
	if M1bTf1799.is_on():
		var origin_claim: StringName = StringName(plan.get("from_port", &""))
		M1bTf1802.release_local_claim(origin_claim, port, good)
	var remain: int = qty - sell_qty
	if (
		remain > 0
		and M1bTf1799.is_on()
		and M1bTf1802.f5()
		and M1bTf1802.f6()
		and tf_leg < 2
	):
		## Partial sell-to-eq → F6 with remaining.
		## Probe: close sold leg first (original dest), then open F6 leg.
		if M1bProbe1801.is_active():
			M1bProbe1801.on_trip_arrive_sell(
				String(sid),
				int(Clock.day),
				sell_mid,
				sell_band_post,
				sell_qty,
				preview,
				0,
				"sold",
				sell_band_pre,
				sell_stock
			)
		plan["qty"] = remain
		(t["plans"] as Dictionary)[String(sid)] = plan
		if _tf_try_reroute(tid, sid, t, plan, info, remain):
			return
		## No dest: dump remaining immediately.
		var quote2: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_SELL, remain)
		var preview2: int = int(quote2.get(MarketPricer.KEY_TOTAL_LI, 0))
		var seq2: int = TradeDesk.execute_trade(
			acct, hold_id, port, good, MarketPricer.SIDE_SELL, remain, preview2
		)
		if seq2 < 1:
			_day_errors.append(_wrap_trade_reject(tid, TradeDesk.last_error()))
			plan["qty"] = remain
			(t["plans"] as Dictionary)[String(sid)] = plan
			return
	elif remain > 0 and M1bTf1799.is_on() and M1bTf1802.f5() and not M1bTf1802.f6():
		## F5 alone: dump rest after eq sell.
		var quote3: Dictionary = MarketPricer.quote(port, good, MarketPricer.SIDE_SELL, remain)
		var preview3: int = int(quote3.get(MarketPricer.KEY_TOTAL_LI, 0))
		var seq3: int = TradeDesk.execute_trade(
			acct, hold_id, port, good, MarketPricer.SIDE_SELL, remain, preview3
		)
		if seq3 < 1:
			_day_errors.append(_wrap_trade_reject(tid, TradeDesk.last_error()))
			plan["qty"] = remain
			(t["plans"] as Dictionary)[String(sid)] = plan
			return
	_clear_plan(t, sid)
	t["mode"] = MODE_IDLE
	(t["idle_days"] as Dictionary)[String(sid)] = 0
	if M1bProbe1801.is_active():
		M1bProbe1801.on_trip_arrive_sell(
			String(sid),
			int(Clock.day),
			sell_mid,
			sell_band_post,
			sell_qty,
			preview,
			0,
			"sold",
			sell_band_pre,
			sell_stock
		)


func _tf_try_reroute(
	tid: StringName, sid: StringName, t: Dictionary, plan: Dictionary, info: Dictionary, qty: int
) -> bool:
	## F6: sail remaining to max-need band3/4 on this port board; no buy; 2nd leg dumps all.
	if not M1bTf1802.f6() or qty < 1:
		return false
	var here: StringName = StringName(info.get("port_id", &""))
	var origin: StringName = StringName(plan.get("from_port", &""))
	var good: StringName = plan.get("good_id", &"")
	var dest: StringName = M1bTf1802.pick_reroute_dest(here, origin, good, M1bTf1799.age_max())
	if dest == &"" or String(dest).is_empty():
		return false
	var acct: StringName = t["account_id"]
	if not _can_enter(acct, dest):
		return false
	if not _draft_ok(sid, dest):
		return false
	if not _can_trade_good(acct, dest, good, MarketPricer.SIDE_SELL):
		return false
	var arrival: int = ShipRegistry.sail(acct, sid, dest)
	if arrival < 1:
		_day_errors.append(_err(ERR_SYS17_06, "sail", sid, "tf F6 reroute sail failed"))
		return false
	var new_plan := {
		"phase": TradeEvaluator.PHASE_OUTBOUND,
		"from_port": here,
		"to_port": dest,
		"good_id": good,
		"qty": qty,
		"expected_profit_li": 0,
		"tf_kind": "reroute_dump",
		"tf_leg": 2,
		"tf_origin": String(origin),
	}
	(t["plans"] as Dictionary)[String(sid)] = new_plan
	t["mode"] = MODE_SAILING
	(t["idle_days"] as Dictionary)[String(sid)] = 0
	if M1bProbe1801.is_active():
		M1bProbe1801.note_reroute(String(tid), String(sid), String(acct))
		var type_rr: String = String(info.get("type", ""))
		var cap_rr: int = 0
		var cap_map_rr: Dictionary = Params.get_value(StringName(PRM_CAPACITY))
		cap_rr = int(cap_map_rr.get(type_rr, 0))
		M1bProbe1801.on_reroute_leg(
			String(sid),
			String(here),
			String(dest),
			int(Clock.day),
			qty,
			String(tid),
			String(good),
			String(acct),
			type_rr,
			cap_rr
		)
	_queue_signal("trader_plan_set", [tid, sid, new_plan])
	return true


func _try_tf_sail(
	tid: StringName, sid: StringName, t: Dictionary, info: Dictionary, day: int
) -> Dictionary:
	## 17-99 TF T4/T5: present-port listings then visit; never fall back to INT full scan.
	var stats := {"evaluable": 0, "excl_dests": {}, "sailed": 0}
	var t0: int = M1bTf1799.now_usec()
	var from_port: StringName = StringName(info.get("port_id", &""))
	var acct: StringName = t["account_id"]
	var idle_map: Dictionary = t["idle_days"]
	var cap_map: Dictionary = Params.get_value(StringName(PRM_CAPACITY))
	var type_s: String = String(info.get("type", String(SHIP_TYPE)))
	var hold_cap: int = int(cap_map.get(type_s, 0))
	var hold_id: StringName = StringName(GoodsLedger.CONTAINER_ID_FMT_HOLD % String(sid))
	var hold_dict: Dictionary = GoodsLedger.make_hold(String(sid), String(acct))
	var used: int = 0
	if GoodCatalog.is_loaded():
		for g in GoodCatalog.all_ids():
			used += GoodsLedger.get_qty(hold_dict, g)
	var free_cap: int = hold_cap - used
	## Probe idle flags (record-only; no API beyond product path).
	var saw_listing: bool = false
	var saw_claim_ok: bool = false
	var saw_full: bool = false
	var saw_draft_fail: bool = false
	var saw_trade_fail: bool = false
	var saw_qty_fail: bool = false
	var saw_buy_fail: bool = false
	if free_cap < 1:
		idle_map[String(sid)] = int(idle_map.get(String(sid), 0)) + 1
		M1bTf1799.note_wait()
		M1bTf1799.note_eval_usec(M1bTf1799.now_usec() - t0)
		M1bProbe1801.note_idle(String(tid), String(sid), M1bProbe1801.CAUSE_QTY)
		return stats
	var ranking: Array = M1bTf1799.ranking_for(from_port)
	## 17-102 F3: weighted pick among top N by need (FRM-SYS23-10 TF1802_PICK).
	if M1bTf1802.f3():
		ranking = M1bTf1802.pick_weighted_listing(_rng_seed, day, from_port, sid, ranking)
	stats["evaluable"] = ranking.size()
	for item_v in ranking:
		var item: Dictionary = item_v
		var dest: StringName = StringName(item.get("dest", ""))
		var good: StringName = StringName(item.get("good", ""))
		if String(dest).is_empty() or String(good).is_empty():
			continue
		saw_listing = true
		var band_item: int = int(item.get("band", item.get("sev", 0)))
		var claim_left: int = 0
		## L/F2: origin-local remaining (H1). Else week-global CAP.
		if M1bTf1802.uses_local_claims():
			claim_left = M1bTf1802.local_claim_remaining(
				from_port, dest, good, band_item, M1bTf1799.age_max()
			)
		else:
			claim_left = M1bTf1799.claim_remaining(dest, good)
		if claim_left < 1:
			saw_full = true
			M1bProbe1801.on_claim_full_skip(String(from_port), day)
			continue
		saw_claim_ok = true
		if not _can_enter(acct, dest):
			saw_draft_fail = true
			continue
		if not _draft_ok(sid, dest):
			saw_draft_fail = true
			continue
		if not _can_trade_good(acct, from_port, good, MarketPricer.SIDE_BUY):
			saw_trade_fail = true
			continue
		if not _can_trade_good(acct, dest, good, MarketPricer.SIDE_SELL):
			saw_trade_fail = true
			continue
		var market_qty: int = GoodsLedger.get_qty(GoodsLedger.make_market(String(from_port)), good)
		if market_qty < 1:
			saw_qty_fail = true
			continue
		var q: int = M1bTf1799.band_limited_qty(from_port, good, free_cap, market_qty)
		if q < 1:
			saw_qty_fail = true
			continue
		var band_b: Variant = ""
		if M1bProbe1801.is_active():
			band_b = M1bProbe1801.band_from_mid(String(from_port), String(good))
		var buy2: Dictionary = MarketPricer.quote(from_port, good, MarketPricer.SIDE_BUY, q)
		if buy2.has(MarketPricer.KEY_ERROR):
			saw_qty_fail = true
			continue
		var preview2: int = int(buy2.get(MarketPricer.KEY_TOTAL_LI, 0))
		var seq: int = TradeDesk.execute_trade(
			acct, hold_id, from_port, good, MarketPricer.SIDE_BUY, q, preview2
		)
		if seq < 1:
			_day_errors.append(_wrap_trade_reject(tid, TradeDesk.last_error()))
			saw_buy_fail = true
			continue
		var arrival: int = ShipRegistry.sail(acct, sid, dest)
		if arrival < 1:
			_day_errors.append(_err(ERR_SYS17_06, "sail", sid, "tf sail failed after buy"))
			_clear_plan(t, sid)
			M1bTf1799.note_eval_usec(M1bTf1799.now_usec() - t0)
			return stats
		var new_plan := {
			"phase": TradeEvaluator.PHASE_OUTBOUND,
			"from_port": from_port,
			"to_port": dest,
			"good_id": good,
			"qty": q,
			"expected_profit_li": 0,
			"tf_kind": "claim",
			"tf_leg": 1,
		}
		(t["plans"] as Dictionary)[String(sid)] = new_plan
		t["mode"] = MODE_SAILING
		idle_map[String(sid)] = 0
		## 17-102 F2: local per-origin claim (H1); else week-global.
		M1bTf1802.add_local_claim(from_port, dest, good)
		if M1bTf1802.f4():
			var vdays: int = M1bTf1799.voyage_days_for_type(from_port, dest, type_s)
			M1bTf1802.record_outbound(from_port, dest, good, q, day, vdays, sid)
			if M1bProbe1801.is_active():
				M1bProbe1801.note_f4_outbound_msg()
		if M1bProbe1801.is_active():
			M1bProbe1801.on_claim(String(from_port), String(dest), String(good), day)
			var board: Dictionary = M1bProbe1801.lookup_board(
				String(from_port), String(dest), String(good)
			)
			M1bProbe1801.on_trip_depart(
				String(tid),
				String(sid),
				type_s,
				hold_cap,
				day,
				String(from_port),
				String(dest),
				String(good),
				q,
				preview2,
				float(buy2.get(MarketPricer.KEY_AVG_LI, 0.0)),
				band_b,
				buy2.get(MarketPricer.KEY_BAND_AFTER, ""),
				"T4",
				board.get("mid", ""),
				board.get("band", ""),
				board.get("age", ""),
				String(acct),
				market_qty,
				"claim"
			)
		_queue_signal("trader_plan_set", [tid, sid, new_plan])
		_record_season_sail(from_port, good, q, 0)
		stats["sailed"] = 1
		M1bTf1799.note_eval_usec(M1bTf1799.now_usec() - t0)
		return stats
	## T5 visit
	var visit_blocked: bool = false
	var no_export: bool = false
	if M1bTf1799.visit_remaining(from_port) >= 1:
		var cargo: Dictionary = M1bTf1799.local_export_good(from_port)
		if cargo.is_empty():
			no_export = true
		else:
			var vg: StringName = StringName(cargo.get("good", &""))
			var market_v: int = GoodsLedger.get_qty(GoodsLedger.make_market(String(from_port)), vg)
			var qv: int = M1bTf1799.band_limited_qty(from_port, vg, free_cap, market_v)
			if qv >= 1 and _can_trade_good(acct, from_port, vg, MarketPricer.SIDE_BUY):
				for dest_v in M1bTf1799.stale_ports(from_port):
					var dest2: StringName = dest_v
					if not _can_enter(acct, dest2):
						saw_draft_fail = true
						continue
					if not _draft_ok(sid, dest2):
						saw_draft_fail = true
						continue
					if not _can_trade_good(acct, dest2, vg, MarketPricer.SIDE_SELL):
						saw_trade_fail = true
						continue
					var band_bv: Variant = ""
					if M1bProbe1801.is_active():
						band_bv = M1bProbe1801.band_from_mid(String(from_port), String(vg))
					var buy_v: Dictionary = MarketPricer.quote(from_port, vg, MarketPricer.SIDE_BUY, qv)
					if buy_v.has(MarketPricer.KEY_ERROR):
						saw_qty_fail = true
						continue
					var prev_v: int = int(buy_v.get(MarketPricer.KEY_TOTAL_LI, 0))
					var seq_v: int = TradeDesk.execute_trade(
						acct, hold_id, from_port, vg, MarketPricer.SIDE_BUY, qv, prev_v
					)
					if seq_v < 1:
						_day_errors.append(_wrap_trade_reject(tid, TradeDesk.last_error()))
						saw_buy_fail = true
						continue
					var arr_v: int = ShipRegistry.sail(acct, sid, dest2)
					if arr_v < 1:
						_day_errors.append(_err(ERR_SYS17_06, "sail", sid, "tf visit sail failed"))
						_clear_plan(t, sid)
						M1bTf1799.note_eval_usec(M1bTf1799.now_usec() - t0)
						return stats
					var plan_v := {
						"phase": TradeEvaluator.PHASE_OUTBOUND,
						"from_port": from_port,
						"to_port": dest2,
						"good_id": vg,
						"qty": qv,
						"expected_profit_li": 0,
						"tf_kind": "visit",
						"tf_leg": 1,
					}
					(t["plans"] as Dictionary)[String(sid)] = plan_v
					t["mode"] = MODE_SAILING
					idle_map[String(sid)] = 0
					M1bTf1799.note_visit(from_port)
					if M1bTf1802.f4():
						var vdays2: int = M1bTf1799.voyage_days_for_type(from_port, dest2, type_s)
						M1bTf1802.record_outbound(from_port, dest2, vg, qv, day, vdays2, sid)
						if M1bProbe1801.is_active():
							M1bProbe1801.note_f4_outbound_msg()
					if M1bProbe1801.is_active():
						M1bProbe1801.on_trip_depart(
							String(tid),
							String(sid),
							type_s,
							hold_cap,
							day,
							String(from_port),
							String(dest2),
							String(vg),
							qv,
							prev_v,
							float(buy_v.get(MarketPricer.KEY_AVG_LI, 0.0)),
							band_bv,
							buy_v.get(MarketPricer.KEY_BAND_AFTER, ""),
							"T5",
							"",
							"",
							"",
							String(acct),
							market_v,
							"visit"
						)
					_queue_signal("trader_plan_set", [tid, sid, plan_v])
					_record_season_sail(from_port, vg, qv, 0)
					stats["sailed"] = 1
					M1bTf1799.note_eval_usec(M1bTf1799.now_usec() - t0)
					return stats
			else:
				if qv < 1:
					saw_qty_fail = true
				else:
					saw_trade_fail = true
	else:
		visit_blocked = true
	## Wait until tomorrow — never INT full scan.
	idle_map[String(sid)] = int(idle_map.get(String(sid), 0)) + 1
	M1bTf1799.note_wait()
	M1bTf1799.note_eval_usec(M1bTf1799.now_usec() - t0)
	## Adjudicate primary idle cause (p-method order = TF eval order).
	var cause: String = M1bProbe1801.CAUSE_OTHER
	if not saw_listing:
		cause = M1bProbe1801.CAUSE_NO_LIST
	elif not saw_claim_ok and saw_full:
		cause = M1bProbe1801.CAUSE_FULL
	elif saw_draft_fail and not saw_qty_fail and not saw_trade_fail and not saw_buy_fail:
		cause = M1bProbe1801.CAUSE_DRAFT
	elif saw_trade_fail and not saw_qty_fail and not saw_buy_fail:
		cause = M1bProbe1801.CAUSE_TRADE
	elif saw_qty_fail:
		cause = M1bProbe1801.CAUSE_QTY
	elif visit_blocked:
		cause = M1bProbe1801.CAUSE_VISIT
	elif no_export:
		cause = M1bProbe1801.CAUSE_NO_EXPORT
	elif saw_buy_fail:
		cause = M1bProbe1801.CAUSE_OTHER
	M1bProbe1801.note_idle(String(tid), String(sid), cause)
	return stats


func _evaluate_and_maybe_sail(
	tid: StringName, sid: StringName, t: Dictionary, info: Dictionary, explore: bool
) -> Dictionary:
	var stats := {"evaluable": 0, "excl_dests": {}, "sailed": 0}
	var from_port: StringName = StringName(info.get("port_id", &""))
	var acct: StringName = t["account_id"]
	var idle_map: Dictionary = t["idle_days"]
	var idle: int = int(idle_map.get(String(sid), 0))
	var cap_map: Dictionary = Params.get_value(StringName(PRM_CAPACITY))
	## D-150④: capacity follows spawned type (SH-01／SH-03), not a fixed SHIP_TYPE.
	var type_s: String = String(info.get("type", String(SHIP_TYPE)))
	var hold_cap: int = int(cap_map.get(type_s, 0))
	var hold_id: StringName = StringName(GoodsLedger.CONTAINER_ID_FMT_HOLD % String(sid))
	var hold_dict: Dictionary = GoodsLedger.make_hold(String(sid), String(acct))
	## Free hold space.
	var used: int = 0
	if GoodCatalog.is_loaded():
		for g in GoodCatalog.all_ids():
			used += GoodsLedger.get_qty(hold_dict, g)
	var free_cap: int = hold_cap - used
	if free_cap < 1:
		idle_map[String(sid)] = idle + 1
		M1bProbe1801.note_idle(String(tid), String(sid), M1bProbe1801.CAUSE_QTY)
		return stats
	var goods: Array = []
	if GoodCatalog.is_loaded():
		for g in GoodCatalog.all_ids():
			goods.append(g)
	goods.sort_custom(func(a, b): return String(a) < String(b))
	var ports: Array = []
	if PortRegistry.is_loaded():
		for p in PortRegistry.all_ids():
			ports.append(p)
	ports.sort_custom(func(a, b): return String(a) < String(b))

	var candidates: Array = []
	## Dest ports excluded because board_for / dest intel empty (F2 "no market").
	var excl_dests: Dictionary = {}
	## 17-87 A1／FRM-SYS17-02／FRM-SYS05-09／D-104(c)④：
	## 每次 eval_sail、每種貨最多呼叫 max_affordable_qty 一次；結果只存本評估區域字典
	## （評估結束即丟棄；不得模組／成員層快取；不得跨船、跨日、跨評估）。
	var afford_by_good: Dictionary = {}
	## 17-88 A1／FRM-SYS17-02／D-104(c)／SYS-04 純函數：
	## 每次評估、每種貨最多呼叫 mid_price(本港, good) 一次；區域字典，評估結束即丟棄。
	var mid_by_good: Dictionary = {}
	## Coarse pass then top-3 precise (D-104(c)⑤).
	var coarse: Array = []
	for dest_v in ports:
		var dest: StringName = dest_v
		if String(dest) == String(from_port):
			continue
		if not _can_enter(acct, dest):
			continue
		if not _draft_ok(sid, dest):
			continue
		var days: int = int(_voyage_days.get("%s|%s" % [String(from_port), String(dest)], 0))
		if days < 1:
			continue
		var dest_had_intel := false
		var dest_saw_good := false
		for good_v in goods:
			var good: StringName = good_v
			if not _can_trade_good(acct, from_port, good, MarketPricer.SIDE_BUY):
				continue
			if not _can_trade_good(acct, dest, good, MarketPricer.SIDE_SELL):
				continue
			var market_qty: int = GoodsLedger.get_qty(GoodsLedger.make_market(String(from_port)), good)
			if market_qty < 1:
				continue
			var intel: Dictionary = _dest_intel(acct, from_port, dest, good)
			var mid: int = 0
			var weeks_v: Variant = 0.0
			if intel.is_empty() or intel.get("mid_li", null) == null:
				## D-109(c)／F2: empty board → not a profit candidate.
				## D-123(b)／FRM-SYS17-04: explore must still sail without board — use
				## catalog base_price_li as ranking stand-in only (profit gate skipped).
				## D-126（補正三甲／v6.99.222）：規格未定義「無 mid 時如何排序」；
				## base_price_li 為 Owner 核准試驗值（非正式 FRM 數值），邏輯不變。
				if not explore:
					## excl_dests 語意不變：舊碼在 no_intel continue 前已要求 afford≥1。
					## FRM-SYS17-02／FRM-SYS05-09／D-104(c)④：經區域快取取可負擔量。
					var afford_excl: int = _afford_qty_cached(
						afford_by_good, acct, from_port, good
					)
					if afford_excl >= 1:
						dest_saw_good = true
					continue
				if not GoodCatalog.is_loaded():
					continue
				var gd_ex: GoodDef = GoodCatalog.get_good(good)
				if gd_ex == null or gd_ex.base_price_li < 1:
					continue
				mid = gd_ex.base_price_li
				weeks_v = 0.0
			else:
				dest_had_intel = true
				mid = int(intel["mid_li"])
				weeks_v = intel.get("weeks", 0.0)
			var weekly: int = 0
			if DemandModel.is_loaded() or DemandModel.has_potential_demand_provider():
				weekly = DemandModel.weekly_potential_demand(dest, good)
			if weekly < 1:
				continue ## D-110(g)
			## FRM-SYS17-02／FRM-SYS05-09／D-104(c)④：廉價判斷之後才取可負擔量（惰性）。
			var afford: int = _afford_qty_cached(afford_by_good, acct, from_port, good)
			if afford < 1:
				continue
			dest_saw_good = true
			var q: int = mini(mini(afford, free_cap), market_qty)
			if explore:
				q = mini(q, Params.get_int(StringName(PRM_EXPLORE_QTY)))
			if q < 1:
				continue
			var rough_buy: int = mid ## coarse; precise quote later
			## Prefer 1-担 mid as rough unit cost proxy via MarketPricer.mid at origin (public).
			## FRM-SYS17-02／D-104(c)／SYS-04 純函數（17-88 A1）：本港 mid 經區域快取。
			var origin_mid: float = _mid_price_cached(mid_by_good, from_port, good)
			rough_buy = floori(origin_mid * float(q))
			var score: int = TradeEvaluator.coarse_score(mid, q, rough_buy, days)
			coarse.append({
				"port_id": dest,
				"good_id": good,
				"qty": q,
				"voyage_days": days,
				"mid_li": mid,
				"weeks": weeks_v,
				"weekly": weekly,
				"score": score,
				"rough_buy": rough_buy,
			})
		if dest_saw_good and not dest_had_intel and not explore:
			excl_dests[String(dest)] = true
	stats["excl_dests"] = excl_dests
	coarse.sort_custom(func(a, b):
		if int(a["score"]) != int(b["score"]):
			return int(a["score"]) > int(b["score"])
		var ap := String(a["port_id"])
		var bp := String(b["port_id"])
		if ap != bp:
			return ap < bp
		return String(a["good_id"]) < String(b["good_id"])
	)
	## FRM-SYS17-04（D-150）：explore 目的港＝gap(D) 最大（同值 port_id 升序）；
	## 不經 PRM_TOP_N、不呼叫 _filter_explore_candidates；無隨機。
	if explore:
		## 無資格目的港 → 待機（Owner lane-X X2）；否則依 gap 精算至多一筆。
		if coarse.is_empty():
			idle_map[String(sid)] = idle + 1
			_clear_plan(t, sid)
			return stats
		candidates = _precise_candidates_explore_by_gap(coarse, from_port, acct)
	else:
		var top_n: int = Params.get_int(StringName(PRM_TOP_N))
		var top: Array = coarse.slice(0, mini(top_n, coarse.size()))
		for c in top:
			var dest2: StringName = c["port_id"]
			var good2: StringName = c["good_id"]
			var q2: int = int(c["qty"])
			var days2: int = int(c["voyage_days"])
			var buy_q: Dictionary = MarketPricer.quote(from_port, good2, MarketPricer.SIDE_BUY, q2)
			if buy_q.has(MarketPricer.KEY_ERROR):
				continue
			var buy_cost: int = int(buy_q.get(MarketPricer.KEY_TOTAL_LI, 0))
			## Recompute affordable with precise quote.
			if buy_cost > CashLedger.balance(acct):
				continue
			var sell_rev: int = _estimate_sell_revenue(
				dest2, good2, q2, int(c["mid_li"]), c.get("weeks", 0.0), int(c["weekly"])
			)
			var profit: int = TradeEvaluator.daily_marginal_profit(sell_rev, buy_cost, TAX_LI, days2)
			candidates.append({
				"port_id": dest2,
				"good_id": good2,
				"qty": q2,
				"voyage_days": days2,
				"daily_profit_li": profit,
				"buy_cost_li": buy_cost,
				"sell_revenue_li": sell_rev,
			})
	stats["evaluable"] = candidates.size()

	var best: Dictionary = TradeEvaluator.pick_best_candidate(candidates)
	var profit_min: int = Params.get_int(StringName(PRM_PROFIT_MIN))
	var idle_max: int = Params.get_int(StringName(PRM_IDLE_MAX))
	var loss_tol: int = Params.get_int(StringName(PRM_LOSS_TOL))
	var ppm: int = Params.get_int(StringName(PRM_PPM))
	if best.is_empty():
		idle_map[String(sid)] = idle + 1
		_clear_plan(t, sid)
		M1bProbe1801.note_idle(String(tid), String(sid), M1bProbe1801.CAUSE_OTHER)
		return stats
	var decision: Dictionary
	if explore:
		decision = {"sail": true, "idle_days_after": 0}
	else:
		decision = TradeEvaluator.decide_sail_or_idle(
			int(best["daily_profit_li"]),
			int(best["buy_cost_li"]),
			int(best["sell_revenue_li"]),
			idle,
			profit_min,
			idle_max,
			loss_tol,
			ppm
		)
	if not bool(decision["sail"]):
		idle_map[String(sid)] = int(decision["idle_days_after"])
		_clear_plan(t, sid)
		M1bProbe1801.note_idle(String(tid), String(sid), M1bProbe1801.CAUSE_OTHER)
		return stats
	## Execute buy + sail (FRM-SYS17-03 via TradeDesk).
	var dest_f: StringName = best["port_id"]
	var good_f: StringName = best["good_id"]
	var qty_f: int = int(best["qty"])
	var band_bi: Variant = ""
	if M1bProbe1801.is_active():
		band_bi = M1bProbe1801.band_from_mid(String(from_port), String(good_f))
	var buy2: Dictionary = MarketPricer.quote(from_port, good_f, MarketPricer.SIDE_BUY, qty_f)
	var preview: int = int(buy2.get(MarketPricer.KEY_TOTAL_LI, 0))
	var seq: int = TradeDesk.execute_trade(
		acct, hold_id, from_port, good_f, MarketPricer.SIDE_BUY, qty_f, preview
	)
	if seq < 1:
		_day_errors.append(_wrap_trade_reject(tid, TradeDesk.last_error()))
		_clear_plan(t, sid)
		idle_map[String(sid)] = idle + 1
		M1bProbe1801.note_idle(String(tid), String(sid), M1bProbe1801.CAUSE_OTHER)
		return stats
	var arrival: int = ShipRegistry.sail(acct, sid, dest_f)
	if arrival < 1:
		## Rollback not available as single API — leave goods in hold; clear plan; record.
		_day_errors.append(_err(ERR_SYS17_06, "sail", sid, "sail failed after buy"))
		_clear_plan(t, sid)
		return stats
	var new_plan := {
		"phase": TradeEvaluator.PHASE_OUTBOUND,
		"from_port": from_port,
		"to_port": dest_f,
		"good_id": good_f,
		"qty": qty_f,
		"expected_profit_li": int(best["daily_profit_li"]),
	}
	(t["plans"] as Dictionary)[String(sid)] = new_plan
	t["mode"] = MODE_SAILING
	idle_map[String(sid)] = 0
	if M1bProbe1801.is_active():
		var src: String = "INT_EXPLORE" if explore else "INT_PROFIT"
		var buy_stock_i: Variant = M1bProbe1801.market_stock(String(from_port), String(good_f))
		## Stock after buy already moved — re-read pre-buy via qty_f + current.
		if typeof(buy_stock_i) == TYPE_INT:
			buy_stock_i = int(buy_stock_i) + qty_f
		M1bProbe1801.on_trip_depart(
			String(tid),
			String(sid),
			type_s,
			hold_cap,
			int(Clock.day),
			String(from_port),
			String(dest_f),
			String(good_f),
			qty_f,
			preview,
			float(buy2.get(MarketPricer.KEY_AVG_LI, 0.0)),
			band_bi,
			buy2.get(MarketPricer.KEY_BAND_AFTER, ""),
			src,
			"",
			"",
			"",
			String(acct),
			buy_stock_i,
			"int"
		)
	_queue_signal("trader_plan_set", [tid, sid, new_plan])
	_record_season_sail(from_port, good_f, qty_f, int(best["daily_profit_li"]))
	stats["sailed"] = 1
	return stats


func _filter_explore_candidates(candidates: Array, from_port: StringName) -> Array:
	## Prefer destinations with empty offtake history for any candidate good.
	## 非探索路徑保留；explore（D-150 A1）不再呼叫本函。
	var cold: Array = []
	for c in candidates:
		var dest: StringName = c["port_id"]
		var good: StringName = c["good_id"]
		var snap: Dictionary = GoodsLedger.offtake_snapshot(dest, good)
		var wq: int = int(snap.get("window_qty", 0)) if not snap.is_empty() else 0
		if wq == 0:
			cold.append(c)
	return cold if not cold.is_empty() else candidates


func _cache_explore_gaps(day: int) -> void:
	## FRM-SYS17-04（D-150）：gap(D)＝別港 P 中無 origin＝D 且日齡 < WINDOW 船報的 P 個數。
	## 以當日散商處理前牙行板為準；日內快取不更新。無隨機。
	if _gap_day == day and not _gap_by_dest.is_empty():
		return
	_gap_by_dest.clear()
	_gap_day = day
	if not PortRegistry.is_loaded() or not IntelLedger.is_loaded():
		return
	var window_d: int = Params.get_int(StringName(IntelLedger.PRM_WINDOW_DAYS))
	var ports: Array = []
	for p in PortRegistry.all_ids():
		ports.append(String(p))
	ports.sort()
	for d in ports:
		var gap_n := 0
		for p in ports:
			if p == d:
				continue
			var st: Dictionary = IntelLedger.origin_report_stats(StringName(p), StringName(d))
			var n: int = int(st.get("n", 0))
			var age: int = int(st.get("newest_age_days", -1))
			## Fresh iff some origin=D report with age < WINDOW (newest_age = min age).
			var fresh: bool = n >= 1 and age >= 0 and age < window_d
			if not fresh:
				gap_n += 1
		_gap_by_dest[d] = gap_n


func gap_of(dest: StringName) -> int:
	## FRM-SYS17-04（D-150）：讀日內 gap 快取（測試／唯讀）。
	if _gap_day < 0:
		return 0
	return int(_gap_by_dest.get(String(dest), 0))


func _select_dest_by_gap(eligible_dests: Array) -> String:
	## max gap(D)；同值取 port_id 字典序小。eligible 須非空且已排序。
	var best_d: String = String(eligible_dests[0])
	var best_gap: int = gap_of(StringName(best_d))
	for ds in eligible_dests:
		var d_s: String = String(ds)
		var g: int = gap_of(StringName(d_s))
		if g > best_gap or (g == best_gap and d_s < best_d):
			best_gap = g
			best_d = d_s
	return best_d


func _precise_candidates_explore_by_gap(coarse: Array, from_port: StringName, acct: StringName) -> Array:
	## FRM-SYS17-04（D-150）：候選 D＝粗篩資格全集；取 gap 最大；貨＝粗篩分最高（同分貨 id 升序）。
	## 量已於粗篩＝MIN(可負擔,空艙,庫存,EXPLORE_QTY)；精算一筆；不經 TOP_N／_filter_explore_candidates。
	var out: Array = []
	var eligible_dests: Array = []
	var eligible_seen: Dictionary = {}
	for c0 in coarse:
		var ds0: String = String(c0["port_id"])
		if eligible_seen.has(ds0):
			continue
		eligible_seen[ds0] = true
		eligible_dests.append(ds0)
	eligible_dests.sort()
	if eligible_dests.is_empty():
		return out
	var best_d: String = _select_dest_by_gap(eligible_dests)
	var picked_c: Dictionary = {}
	for c1 in coarse:
		if String(c1["port_id"]) != best_d:
			continue
		picked_c = c1
		break
	if picked_c.is_empty():
		return out
	var dest2a: StringName = picked_c["port_id"]
	var good2a: StringName = picked_c["good_id"]
	var q2a: int = int(picked_c["qty"])
	var days2a: int = int(picked_c["voyage_days"])
	var buy_qa: Dictionary = MarketPricer.quote(from_port, good2a, MarketPricer.SIDE_BUY, q2a)
	if buy_qa.has(MarketPricer.KEY_ERROR):
		return out
	var buy_costa: int = int(buy_qa.get(MarketPricer.KEY_TOTAL_LI, 0))
	if buy_costa > CashLedger.balance(acct):
		return out
	var sell_reva: int = _estimate_sell_revenue(
		dest2a, good2a, q2a, int(picked_c["mid_li"]), picked_c.get("weeks", 0.0), int(picked_c["weekly"])
	)
	var profita: int = TradeEvaluator.daily_marginal_profit(sell_reva, buy_costa, TAX_LI, days2a)
	out.append({
		"port_id": dest2a,
		"good_id": good2a,
		"qty": q2a,
		"voyage_days": days2a,
		"daily_profit_li": profita,
		"buy_cost_li": buy_costa,
		"sell_revenue_li": sell_reva,
	})
	return out


func _estimate_sell_revenue(
	dest: StringName, good: StringName, qty: int, mid_li: int, weeks_v: Variant, weekly: int
) -> int:
	## D-110(g)／F4③: MarketPricer.batch_area is the single trapezoid site (N-04).
	if weekly < 1 or not MarketPricer.is_loaded():
		return mid_li * qty
	var anchor: int = 0
	if GoodCatalog.is_loaded():
		var gd: GoodDef = GoodCatalog.get_good(good)
		if gd != null:
			anchor = gd.base_price_li
	if anchor <= 0:
		return mid_li * qty
	var w0: float = 0.0
	if weeks_v != null and typeof(weeks_v) in [TYPE_FLOAT, TYPE_INT]:
		w0 = float(weeks_v)
	return TradeEvaluator.estimate_sell_revenue_li(anchor, float(weekly), w0, qty)


func _dest_intel(
	actor: StringName, present_port: StringName, dest: StringName, good: StringName
) -> Dictionary:
	## F2／FRM-SYS15-06 (2026-11-24): board_for(actor, 本港 P, 目的港 O, g).
	var key := "%s|%s" % [String(dest), String(good)]
	if _intel_override.has(key):
		return (_intel_override[key] as Dictionary).duplicate(true)
	if IntelLedger.is_loaded():
		var board: Dictionary = IntelLedger.board_for(actor, present_port, dest, good)
		if board.is_empty():
			return {}
		if int(board.get(IntelLedger.KEY_N, 0)) == 0:
			return {}
		if board.get(IntelLedger.KEY_CONSENSUS_MID, null) == null:
			return {}
		var weeks_x = board.get(IntelLedger.KEY_CONSENSUS_WEEKS, null)
		var weeks_f: Variant = null
		if weeks_x != null and typeof(weeks_x) == TYPE_INT and Params.has_prm("PRM-SYS15-WEEKS_SCALE"):
			var scale: int = Params.get_int("PRM-SYS15-WEEKS_SCALE")
			if scale > 0:
				weeks_f = float(int(weeks_x)) / float(scale)
		return {
			"mid_li": int(board[IntelLedger.KEY_CONSENSUS_MID]),
			"weeks": weeks_f if weeks_f != null else 0.0,
		}
	return {}


func _can_enter(actor: StringName, port: StringName) -> bool:
	if _qual_open:
		return true
	if TradeDesk.has_method("has_qualification_provider") and TradeDesk.has_qualification_provider():
		## Use injected provider via a soft path: TradeDesk doesn't expose can_enter;
		## call through QualificationProvider if accessible — tests inject allow-all.
		pass
	## Without TierRegistry, QUAL_OPEN is the M1b path (D-109(e)).
	return _qual_open


func _can_trade_good(actor: StringName, port: StringName, good: StringName, side: int) -> bool:
	if _qual_open:
		return true
	return _qual_open


func _draft_ok(ship_id: StringName, dest: StringName) -> bool:
	var info: Dictionary = ShipRegistry.ship_info(ship_id)
	if info.is_empty():
		return false
	var type_s: String = String(info.get("type", ""))
	## F4②／C-06: unknown ship type → error, no silent default draft.
	if not ShipRegistry.SHIP_DRAFT.has(type_s):
		_day_errors.append(
			_err(ERR_SYS17_04, "ship_type", type_s, "SHIP_DRAFT missing type (C-06; no default)")
		)
		push_error("TraderRegistry: SHIP_DRAFT missing type %s (C-06)" % type_s)
		return false
	var ship_draft: int = int(ShipRegistry.SHIP_DRAFT[type_s])
	return ship_draft <= ShipRegistry.port_draft(dest)


func _afford_qty_cached(
	cache: Dictionary, actor: StringName, port: StringName, good: StringName
) -> int:
	## FRM-SYS17-02／FRM-SYS05-09／D-104(c)④（17-87 A1）：
	## 單次評估內每貨至多一次 max_affordable_qty；cache 必須是呼叫方區域字典。
	## 鍵用 String(good) 查詢（C-08：不依 Dictionary 插入序遍歷）。
	## 不改 CashLedger.max_affordable_qty 本體與簽名。
	var key := String(good)
	if cache.has(key):
		return int(cache[key])
	var qty: int = CashLedger.max_affordable_qty(actor, port, good)
	cache[key] = qty
	return qty


func _mid_price_cached(cache: Dictionary, port: StringName, good: StringName) -> float:
	## FRM-SYS17-02／D-104(c)／SYS-04 純函數（17-88 A1／H4）：
	## 單次評估內每貨至多一次 mid_price(本港, good)；cache 必須是呼叫方區域字典。
	## 鍵用 String(good) 查詢（C-08：不依 Dictionary 插入序遍歷）。
	## 不改 MarketPricer；除呼叫次數外語意不變。
	var key := String(good)
	if cache.has(key):
		return float(cache[key])
	var mid: float = MarketPricer.mid_price(port, good)
	cache[key] = mid
	return mid


func _clear_plan(t: Dictionary, sid: StringName) -> void:
	(t["plans"] as Dictionary)[String(sid)] = TradeEvaluator.empty_plan()


func _note_plan_inconsistent(tid: StringName, sid: StringName, msg: String) -> void:
	var e: Dictionary = _err(ERR_SYS17_05, "plan", sid, msg)
	_day_errors.append(e)
	push_error("TraderRegistry: %s" % str(e))


func _wrap_trade_reject(tid: StringName, detail: Dictionary) -> Dictionary:
	var e: Dictionary = _err(ERR_SYS17_06, "trade", tid, "TRADE_REJECTED")
	e["detail"] = detail
	return e


# --- util ---


func _load_curve() -> void:
	var res: Resource = ResourceLoader.load(CURVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	if res is PriceCurve:
		var c: PriceCurve = res as PriceCurve
		_curve_weeks = c.weeks
		_curve_mults = c.mults


func _clear_runtime() -> void:
	_loaded = false
	_enabled = false
	_qual_open = false
	_genesis_granted = false
	_last_error = {}
	_traders.clear()
	_frozen.clear()
	_voyage_days.clear()
	_curve_weeks = PackedFloat64Array()
	_curve_mults = PackedFloat64Array()
	_pending_signals.clear()
	_day_errors.clear()
	_intel_override.clear()
	_season_sails.clear()
	_season_cargo.clear()
	_season_margin_sum.clear()
	_season_margin_n.clear()
	_gap_by_dest.clear()
	_gap_day = -1
	## Keep _diag_z across clear (attached by sim_engine for the job).


func _clear_runtime_keep_layers() -> void:
	var en := _enabled
	var qo := _qual_open
	var seed := _rng_seed
	var diag: RefCounted = _diag_z
	_clear_runtime()
	_enabled = en
	_qual_open = qo
	_rng_seed = seed
	_diag_z = diag


func _clear_last() -> void:
	_last_error = {}


func _record(code: StringName, field: String, value: Variant, message: String) -> void:
	_last_error = ErrorInfoUtil.make_validation(code, SYS_ID, SCRIPT_PATH, field, value, message)
	push_error("TraderRegistry: %s" % str(_last_error))


func _err(code: StringName, field: String, value: Variant, message: String) -> Dictionary:
	return ErrorInfoUtil.make_validation(code, SYS_ID, SCRIPT_PATH, field, value, message)


func _emit(errors: Array) -> void:
	for e in errors:
		push_error("TraderRegistry: %s" % str(e))


func _queue_signal(name: String, args: Array) -> void:
	_pending_signals.append({"name": name, "args": args})


func _array_len(v: Variant) -> int:
	if v is Array:
		return (v as Array).size()
	if v is PackedInt32Array:
		return (v as PackedInt32Array).size()
	if v is PackedInt64Array:
		return (v as PackedInt64Array).size()
	return 0


func _ceili_mul_div(numer_a: int, numer_b: int, denom: int) -> int:
	## Integer ceili((a×b)÷denom) for non-negative ints (D-150④／C-09; no float).
	assert(denom > 0)
	assert(numer_a >= 0 and numer_b >= 0)
	var prod: int = numer_a * numer_b
	return (prod + denom - 1) / denom


func _ship_type_for_index(k: int, shallow_share_ppm: int, ppm_scale: int) -> StringName:
	## D-150④: SH-01 iff ceili((k+1)×S÷ppm)−ceili(k×S÷ppm)=1 else SH-03.
	var cur: int = _ceili_mul_div(k + 1, shallow_share_ppm, ppm_scale)
	var prev: int = _ceili_mul_div(k, shallow_share_ppm, ppm_scale)
	if cur - prev == 1:
		return SHIP_TYPE_SHALLOW
	return SHIP_TYPE


func _to_int_array(v: Variant) -> Array:
	var out: Array = []
	if v is Array:
		for x in v:
			out.append(int(x))
	elif v is PackedInt32Array:
		for x in v:
			out.append(int(x))
	elif v is PackedInt64Array:
		for x in v:
			out.append(int(x))
	return out
