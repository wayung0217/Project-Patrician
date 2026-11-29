class_name M1bSolv1797
extends RefCounted
## 17-97 Lane SOLV: env-gated arms S0–S4 + probe v2.
## M1B_SOLV_ARM empty/unset → off (C6 byte-equal INT).
## Must not change decisions/RNG/standard CSVs when arm empty.
## Probe extras under M1B_SOLV_OUT (default: same dir as M1B_FLOW_1796_OUT).


const ENV_ARM := "M1B_SOLV_ARM"
const ENV_OUT := "M1B_SOLV_OUT"
const ENV_FLOW_OUT := "M1B_FLOW_1796_OUT"

const ARM_S0 := "S0"
const ARM_S1 := "S1"
const ARM_S2 := "S2"
const ARM_S3 := "S3"
const ARM_S4 := "S4"

const PRM_CREW_WAGE := "PRM-SYS13-CREW_WAGE_WK"
const PRM_START_CASH := "PRM-SYS17-START_CASH"
const PRM_ARREARS := "PRM-SYS05-ARREARS_SEASONS_TO_BANKRUPT"

const S1_CREW_WAGE := 0
const S2_START_CASH := 3000000
const S3_ARREARS := 99999

const BASE_CREW_WAGE := 2500
const BASE_START_CASH := 1000000
const BASE_ARREARS := 4

static var _checked: bool = false
static var _arm: String = ""
static var _out_dir: String = ""
static var _connected: bool = false
static var _finished: bool = false
static var _hook_installed: bool = false

## Probe accumulators
## key season|account|reason|direction → {count, sum_delta}
static var _cashflow: Dictionary = {}
## season rows for traders
static var _trader_season_lines: Array = []
static var _alive_curve_lines: Array = []
## day tracking: ship_id → last state string
static var _ship_state_prev: Dictionary = {}
## account → sail_count this season
static var _sails_season: Dictionary = {}
## account → idle_ship_days this season
static var _idle_season: Dictionary = {}
## accounts already respawned (S4)
static var _respawned: Dictionary = {}
static var _gaps: Array = []


static func arm() -> String:
	_ensure_checked()
	return _arm


static func is_on() -> bool:
	_ensure_checked()
	return not _arm.is_empty()


static func is_probe_active() -> bool:
	return is_on()


static func _ensure_checked() -> void:
	if _checked:
		return
	_checked = true
	_arm = String(OS.get_environment(ENV_ARM)).strip_edges().to_upper()
	if _arm != ARM_S0 and _arm != ARM_S1 and _arm != ARM_S2 and _arm != ARM_S3 and _arm != ARM_S4:
		_arm = ""
	_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
	if _out_dir.is_empty():
		_out_dir = String(OS.get_environment(ENV_FLOW_OUT)).strip_edges()
	if is_on():
		print("SOLV_1797: arm=%s out=%s" % [_arm, _out_dir if not _out_dir.is_empty() else "(stdout)"])


static func reset() -> void:
	_checked = false
	_arm = ""
	_out_dir = ""
	_connected = false
	_finished = false
	_hook_installed = false
	_cashflow.clear()
	_trader_season_lines.clear()
	_alive_curve_lines.clear()
	_ship_state_prev.clear()
	_sails_season.clear()
	_idle_season.clear()
	_respawned.clear()
	_gaps.clear()


static func apply_arm_overrides(overrides: Dictionary) -> Dictionary:
	## Pure override inject; no-op when arm off / S0 / S4.
	_ensure_checked()
	if _arm.is_empty() or _arm == ARM_S0 or _arm == ARM_S4:
		return overrides
	var out: Dictionary = overrides.duplicate(true)
	if _arm == ARM_S1:
		out[PRM_CREW_WAGE] = S1_CREW_WAGE
		print("SOLV_1797: override %s %s → %s" % [PRM_CREW_WAGE, BASE_CREW_WAGE, S1_CREW_WAGE])
	elif _arm == ARM_S2:
		out[PRM_START_CASH] = S2_START_CASH
		print("SOLV_1797: override %s %s → %s" % [PRM_START_CASH, BASE_START_CASH, S2_START_CASH])
	elif _arm == ARM_S3:
		out[PRM_ARREARS] = S3_ARREARS
		print("SOLV_1797: override %s %s → %s" % [PRM_ARREARS, BASE_ARREARS, S3_ARREARS])
	return out


static func begin_from_env() -> void:
	reset()
	_checked = false
	_ensure_checked()
	if not is_on():
		return
	_connect_signals()
	if _arm == ARM_S4:
		_gaps.append("S4: mid-run spawn uses ShipRegistry.spawn_docked_ship; beggar non-deduction not re-asserted")


static func install_before_day_hook(engine: Object) -> void:
	## Call from SimEngine after begin_from_env when probe on.
	if not is_probe_active():
		return
	if engine == null or not engine.has_method("set_before_day_hook"):
		_gaps.append("缺: SimEngine.set_before_day_hook")
		return
	engine.call("set_before_day_hook", Callable(M1bSolv1797, "on_before_day"))
	_hook_installed = true


static func clear_before_day_hook(engine: Object) -> void:
	if not _hook_installed:
		return
	if engine != null and engine.has_method("clear_before_day_hook"):
		engine.call("clear_before_day_hook")
	_hook_installed = false


static func finish() -> void:
	if not is_on():
		return
	if _finished:
		return
	_finished = true
	_disconnect_signals()
	var abs_dir: String = _out_dir
	if abs_dir.is_empty():
		print("SOLV_1797: no out dir; skip probe file write")
		return
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	_write_text(abs_dir.path_join("solv-cashflow.csv"), _fmt_cashflow())
	_write_text(abs_dir.path_join("solv-trader-season.csv"), _fmt_trader_season())
	_write_text(abs_dir.path_join("solv-alive-curve.csv"), _fmt_alive_curve())
	_write_text(abs_dir.path_join("solv-gaps.txt"), _fmt_gaps())
	print(
		"SOLV_1797: wrote probe under %s cashflow=%d trader_season=%d alive=%d"
		% [abs_dir, _cashflow.size(), _trader_season_lines.size(), _alive_curve_lines.size()]
	)


static func on_before_day(_combo_index: int, _day_num: int) -> void:
	if not is_probe_active():
		return
	if ShipRegistry == null or not ShipRegistry.is_loaded():
		return
	if TraderRegistry == null or not TraderRegistry.is_enabled():
		return
	## Sample all trader ships for sail transitions + idle docked days.
	for tid in TraderRegistry.all_trader_ids():
		var t: Variant = TraderRegistry.get_trader(tid)
		if t == null or typeof(t) != TYPE_DICTIONARY:
			continue
		var td: Dictionary = t
		var acct: String = String(td.get("account_id", ""))
		if not acct.begins_with("ACT-TR-"):
			continue
		if bool(td.get("retired", false)):
			continue
		var sids: Array = ShipRegistry.ship_ids(StringName(acct))
		for sid_v in sids:
			var sid_s := String(sid_v)
			var info: Dictionary = ShipRegistry.ship_info(StringName(sid_s))
			if info.is_empty():
				continue
			var st := String(info.get("state", ""))
			var prev := String(_ship_state_prev.get(sid_s, ""))
			if prev == String(Ship.STATE_DOCKED) and st == String(Ship.STATE_SAILING):
				_sails_season[acct] = int(_sails_season.get(acct, 0)) + 1
			if st == String(Ship.STATE_DOCKED):
				_idle_season[acct] = int(_idle_season.get(acct, 0)) + 1
			_ship_state_prev[sid_s] = st


static func _connect_signals() -> void:
	if _connected:
		return
	if CashLedger != null:
		if not CashLedger.cash_changed.is_connected(_on_cash_changed):
			CashLedger.cash_changed.connect(_on_cash_changed)
		if not CashLedger.season_ledger_closed.is_connected(_on_season_ledger_closed):
			CashLedger.season_ledger_closed.connect(_on_season_ledger_closed)
		if _arm == ARM_S4:
			if not CashLedger.bankruptcy_referred.is_connected(_on_bankruptcy_referred):
				CashLedger.bankruptcy_referred.connect(_on_bankruptcy_referred)
	_connected = true


static func _disconnect_signals() -> void:
	if not _connected:
		return
	if CashLedger != null:
		if CashLedger.cash_changed.is_connected(_on_cash_changed):
			CashLedger.cash_changed.disconnect(_on_cash_changed)
		if CashLedger.season_ledger_closed.is_connected(_on_season_ledger_closed):
			CashLedger.season_ledger_closed.disconnect(_on_season_ledger_closed)
		if CashLedger.bankruptcy_referred.is_connected(_on_bankruptcy_referred):
			CashLedger.bankruptcy_referred.disconnect(_on_bankruptcy_referred)
	_connected = false


static func _on_cash_changed(
	id: StringName, _new_balance: int, delta: int, reason: StringName
) -> void:
	if not is_probe_active():
		return
	var acct := String(id)
	if not acct.begins_with("ACT-TR-"):
		return
	var season: int = int(Clock.season_index) if Clock != null else 0
	var direction := "zero"
	if delta > 0:
		direction = "in"
	elif delta < 0:
		direction = "out"
	var key := "%d|%s|%s|%s" % [season, acct, String(reason), direction]
	if not _cashflow.has(key):
		_cashflow[key] = {"count": 0, "sum_delta": 0}
	var row: Dictionary = _cashflow[key]
	row["count"] = int(row["count"]) + 1
	row["sum_delta"] = int(row["sum_delta"]) + delta


static func _on_season_ledger_closed(season_index: int, report: SeasonLedgerReport) -> void:
	if not is_probe_active():
		return
	var si: int = int(season_index)
	if report == null:
		_gaps.append("缺: season_ledger_closed report null season=%d" % si)
		return
	var alive := 0
	var ids: Array = report.accounts.keys()
	ids.sort()
	for id_v in ids:
		var acct := String(id_v)
		if not acct.begins_with("ACT-TR-"):
			continue
		var st: Dictionary = report.accounts[acct]
		var opening: int = int(st.get(SeasonLedgerReport.KEY_OPENING, 0))
		var closing: int = int(st.get(SeasonLedgerReport.KEY_CLOSING, 0))
		if closing > 0:
			alive += 1
		var arr := 0
		var arr_s := 0
		if CashLedger != null and CashLedger.is_loaded():
			arr = int(CashLedger.arrears(StringName(acct)))
			arr_s = int(CashLedger.arrears_seasons(StringName(acct)))
		var ships_n := 0
		if ShipRegistry != null and ShipRegistry.is_loaded():
			ships_n = ShipRegistry.ship_ids(StringName(acct)).size()
		var frozen_i := 0
		if TraderRegistry != null and TraderRegistry.is_frozen(StringName(acct)):
			frozen_i = 1
		var sails: int = int(_sails_season.get(acct, 0))
		var idle_d: int = int(_idle_season.get(acct, 0))
		_trader_season_lines.append(
			"%d,%s,%d,%d,%d,%d,%d,%d,%d,%d"
			% [si, acct, opening, closing, arr, arr_s, sails, ships_n, idle_d, frozen_i]
		)
	## frozen_sum: sum trader_summary frozen_traders over ports (public query).
	var frozen_sum := 0
	if TraderRegistry != null and TraderRegistry.is_enabled() and PortRegistry != null:
		var ports: Array = PortRegistry.all_ids() if PortRegistry.has_method("all_ids") else []
		if ports.is_empty() and PortRegistry.has_method("port_ids"):
			ports = PortRegistry.port_ids()
		for pid_v in ports:
			if TraderRegistry.has_method("frozen_trader_count"):
				frozen_sum += int(TraderRegistry.frozen_trader_count(StringName(String(pid_v))))
	_alive_curve_lines.append("%d,%d,%d" % [si, alive, frozen_sum])
	## Reset per-season day counters after season close sample.
	_sails_season.clear()
	_idle_season.clear()


static func _on_bankruptcy_referred(id: StringName) -> void:
	if _arm != ARM_S4:
		return
	var acct := String(id)
	if not acct.begins_with("ACT-TR-"):
		return
	if _respawned.has(acct):
		return
	if TraderRegistry == null or not TraderRegistry.has_method("solv_respawn_after_exit"):
		_gaps.append("缺: TraderRegistry.solv_respawn_after_exit")
		return
	var rc: int = int(TraderRegistry.call("solv_respawn_after_exit", StringName(acct)))
	if rc == OK:
		_respawned[acct] = true
		print("SOLV_1797: S4 respawn after %s rc=OK" % acct)
	else:
		print("SOLV_1797: S4 respawn after %s rc=%d" % [acct, rc])


static func _fmt_cashflow() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,account,reason,direction,count,sum_delta")
	var keys: Array = _cashflow.keys()
	keys.sort()
	for k in keys:
		var parts: PackedStringArray = String(k).split("|")
		if parts.size() < 4:
			continue
		var row: Dictionary = _cashflow[k]
		lines.append(
			"%s,%s,%s,%s,%d,%d"
			% [
				parts[0],
				parts[1],
				parts[2],
				parts[3],
				int(row.get("count", 0)),
				int(row.get("sum_delta", 0)),
			]
		)
	return "\n".join(lines) + "\n"


static func _fmt_trader_season() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append(
		"season,account,opening_cash,closing_cash,arrears,arrears_seasons,sail_count,ship_count,idle_ship_days,frozen"
	)
	for row in _trader_season_lines:
		lines.append(String(row))
	return "\n".join(lines) + "\n"


static func _fmt_alive_curve() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,trader_alive,frozen_sum")
	for row in _alive_curve_lines:
		lines.append(String(row))
	return "\n".join(lines) + "\n"


static func _fmt_gaps() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("solv-gaps.txt")
	for g in _gaps:
		lines.append(String(g))
	if lines.size() == 1:
		lines.append("(none)")
	return "\n".join(lines) + "\n"


static func _write_text(path: String, body: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("SOLV_1797: cannot write %s" % path)
		return
	f.store_string(body)
	f.close()
