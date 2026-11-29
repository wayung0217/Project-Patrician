class_name M1bInfo1797
extends RefCounted
## 17-97 Lane INFO: intel visibility ablation. Env-gated. Off = no behaviour change.
## I0 coverage (M1B_INFO_I0=1), I1 shared boards, I2 omniscient dest, I3 call timing.


const ENV_I0 := "M1B_INFO_I0"
const ENV_I1 := "M1B_INFO_I1"
const ENV_I2 := "M1B_INFO_I2"
const ENV_I3 := "M1B_INFO_I3"
const ENV_OUT := "M1B_INFO_1797_OUT"
const SAMPLE_DAYS: Array[int] = [1, 2, 10, 20, 27, 28, 29, 60, 90, 180, 360]


static var _checked: bool = false
static var _i0: bool = false
static var _i1: bool = false
static var _i2: bool = false
static var _i3: bool = false
static var _out_dir: String = ""
static var _finished: bool = false

static var _n_dest_intel: int = 0
static var _n_board_for: int = 0
static var _n_empty: int = 0
static var _n_usable: int = 0
static var _usec_dest: int = 0
static var _usec_board: int = 0
static var _day_n_dest: int = 0
static var _day_n_board: int = 0
static var _day_n_empty: int = 0
static var _day_n_usable: int = 0
static var _day_usec_dest: int = 0
static var _day_usec_board: int = 0
static var _i3_day: int = -1
static var _i3_lines: Array = []
static var _cov_lines: Array = []
static var _cov_sum_lines: Array = []
static var _sampled: Dictionary = {}
static var _in_census: bool = false


static func _ensure() -> void:
	if _checked:
		return
	_checked = true
	_i0 = OS.get_environment(ENV_I0) == "1"
	_i1 = OS.get_environment(ENV_I1) == "1"
	_i2 = OS.get_environment(ENV_I2) == "1"
	_i3 = OS.get_environment(ENV_I3) == "1"
	_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
	if _i2 and _i1:
		## Documented: I2 wins if both set. Workflow never sets both.
		print("INFO_1797: both I1 and I2 set; I2 wins")
	if _i0 or _i1 or _i2 or _i3:
		print(
			"INFO_1797: enabled i0=%s i1=%s i2=%s i3=%s out=%s"
			% [str(_i0), str(_i1), str(_i2), str(_i3), _out_dir if not _out_dir.is_empty() else "(stdout)"]
		)


static func i0_on() -> bool:
	_ensure()
	return _i0


static func i1_on() -> bool:
	_ensure()
	return _i1 and not _i2


static func i2_on() -> bool:
	_ensure()
	return _i2


static func i3_on() -> bool:
	_ensure()
	return _i3


static func reset() -> void:
	_checked = false
	_i0 = false
	_i1 = false
	_i2 = false
	_i3 = false
	_out_dir = ""
	_finished = false
	_n_dest_intel = 0
	_n_board_for = 0
	_n_empty = 0
	_n_usable = 0
	_usec_dest = 0
	_usec_board = 0
	_day_n_dest = 0
	_day_n_board = 0
	_day_n_empty = 0
	_day_n_usable = 0
	_day_usec_dest = 0
	_day_usec_board = 0
	_i3_day = -1
	_i3_lines.clear()
	_cov_lines.clear()
	_cov_sum_lines.clear()
	_sampled.clear()
	_in_census = false


static func begin_from_env() -> void:
	reset()
	_ensure()


static func note_board_for(usec: int, _board: Dictionary) -> void:
	if not i3_on() or _in_census:
		return
	_n_board_for += 1
	_day_n_board += 1
	_usec_board += maxi(usec, 0)
	_day_usec_board += maxi(usec, 0)
	_roll_i3_day()


static func note_dest_intel(usec: int, intel: Dictionary) -> void:
	if not i3_on() and not i0_on():
		return
	var empty: bool = intel.is_empty() or intel.get("mid_li", null) == null
	if i3_on():
		_n_dest_intel += 1
		_day_n_dest += 1
		_usec_dest += maxi(usec, 0)
		_day_usec_dest += maxi(usec, 0)
		_roll_i3_day()
	if empty:
		_n_empty += 1
		_day_n_empty += 1
	else:
		_n_usable += 1
		_day_n_usable += 1


static func omniscient_dest(dest: StringName, good: StringName) -> Dictionary:
	if not MarketPricer.is_loaded():
		return {}
	var mid_f: float = MarketPricer.mid_price(dest, good)
	var weeks_v: Variant = MarketPricer.stock_weeks(dest, good)
	var weeks_f: float = 0.0
	if weeks_v != null and typeof(weeks_v) in [TYPE_FLOAT, TYPE_INT]:
		weeks_f = float(weeks_v)
	return {"mid_li": roundi(mid_f), "weeks": weeks_f}


static func on_trader_day_start(day: int) -> void:
	_ensure()
	if i3_on():
		_flush_i3_day(day)
	if not i0_on():
		return
	if not (day in SAMPLE_DAYS):
		return
	_sample_coverage(day)


static func finish() -> void:
	if _finished:
		return
	_finished = true
	_ensure()
	if not (_i0 or _i1 or _i2 or _i3):
		return
	if i3_on():
		_flush_i3_day(-1)
		_i3_lines.append(
			"all,%d,%d,%d,%d,%d,%d"
			% [_n_dest_intel, _n_board_for, _n_empty, _n_usable, _usec_dest, _usec_board]
		)
		print(
			"INFO_1797_I3 dest=%d board=%d empty=%d usable=%d usec_dest=%d usec_board=%d"
			% [_n_dest_intel, _n_board_for, _n_empty, _n_usable, _usec_dest, _usec_board]
		)
	var abs_dir: String = _out_dir
	if abs_dir.is_empty():
		return
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	if i0_on() or not _cov_lines.is_empty():
		_write_text(abs_dir.path_join("info-coverage.csv"), _fmt_coverage())
	if i3_on():
		_write_text(abs_dir.path_join("info-i3.csv"), _fmt_i3())
	print("INFO_1797: wrote under %s" % abs_dir)


static func _is_empty_board(board: Dictionary) -> bool:
	if board.is_empty():
		return true
	if int(board.get(IntelLedger.KEY_N, 0)) == 0:
		return true
	if board.get(IntelLedger.KEY_CONSENSUS_MID, null) == null:
		return true
	return false


static func _roll_i3_day() -> void:
	if Clock == null:
		return
	var d: int = int(Clock.day)
	if _i3_day < 0:
		_i3_day = d
		return
	if d != _i3_day:
		_flush_i3_day(d)


static func _flush_i3_day(new_day: int) -> void:
	if _i3_day >= 0 and (
		_day_n_dest > 0 or _day_n_board > 0 or _day_n_empty > 0 or _day_n_usable > 0
	):
		_i3_lines.append(
			"%d,%d,%d,%d,%d,%d,%d"
			% [
				_i3_day,
				_day_n_dest,
				_day_n_board,
				_day_n_empty,
				_day_n_usable,
				_day_usec_dest,
				_day_usec_board,
			]
		)
	_day_n_dest = 0
	_day_n_board = 0
	_day_n_empty = 0
	_day_n_usable = 0
	_day_usec_dest = 0
	_day_usec_board = 0
	_i3_day = new_day


static func _sample_coverage(day: int) -> void:
	var key := str(day)
	if _sampled.has(key):
		return
	_sampled[key] = true
	if not PortRegistry.is_loaded() or not GoodCatalog.is_loaded() or not IntelLedger.is_loaded():
		return
	var season: int = int(Clock.season_index) if Clock != null else 0
	var ports: Array = []
	for p in PortRegistry.all_ids():
		ports.append(String(p))
	ports.sort()
	var goods: Array = []
	for g in GoodCatalog.all_ids():
		goods.append(String(g))
	goods.sort()
	var actor_at: Dictionary = _docked_actor_by_port()
	_in_census = true
	var n_empty := 0
	var n_usable := 0
	var n_no_actor := 0
	var n_pairs := 0
	for p in ports:
		var actor_s: String = String(actor_at.get(p, ""))
		for d in ports:
			if p == d:
				continue
			for g in goods:
				n_pairs += 1
				if actor_s.is_empty():
					n_no_actor += 1
					_cov_lines.append(
						"%d,%d,census,%s,%s,%s,-1,0,0,1,-1," % [day, season, p, d, g]
					)
					continue
				var board: Dictionary = IntelLedger.board_for(
					StringName(actor_s), StringName(p), StringName(d), StringName(g)
				)
				var empty: bool = _is_empty_board(board)
				var n: int = int(board.get(IntelLedger.KEY_N, 0)) if not board.is_empty() else 0
				var age: int = int(board.get(IntelLedger.KEY_NEWEST_AGE, -1)) if not board.is_empty() else -1
				var usable_i := 0 if empty else 1
				var empty_i := 1 if empty else 0
				if empty:
					n_empty += 1
				else:
					n_usable += 1
				_cov_lines.append(
					"%d,%d,census,%s,%s,%s,%d,%d,%d,0,%d,%s"
					% [day, season, p, d, g, n, usable_i, empty_i, age, actor_s]
				)
	var den: int = n_empty + n_usable
	var empty_r := ""
	var usable_r := ""
	if den > 0:
		empty_r = str(float(n_empty) / float(den))
		usable_r = str(float(n_usable) / float(den))
	_cov_sum_lines.append(
		"%d,%d,summary,%d,%d,%d,%d,%s,%s"
		% [day, season, n_pairs, n_empty, n_usable, n_no_actor, empty_r, usable_r]
	)
	_in_census = false
	print(
		"INFO_1797_I0 day=%d season=%d pairs=%d empty=%d usable=%d no_actor=%d empty_ratio=%s usable_ratio=%s"
		% [day, season, n_pairs, n_empty, n_usable, n_no_actor, empty_r, usable_r]
	)


static func _docked_actor_by_port() -> Dictionary:
	var out: Dictionary = {}
	if not TraderRegistry.is_loaded() or not ShipRegistry.is_loaded():
		return out
	for tid_v in TraderRegistry.all_trader_ids():
		var t_v: Variant = TraderRegistry.get_trader(StringName(tid_v))
		if typeof(t_v) != TYPE_DICTIONARY:
			continue
		var t: Dictionary = t_v
		var acct: String = String(t.get("account_id", ""))
		if acct.is_empty():
			continue
		var sids: Array = t.get("ship_ids", [])
		for sid_v in sids:
			var info: Dictionary = ShipRegistry.ship_info(sid_v)
			if info.is_empty():
				continue
			if StringName(info.get("state", &"")) != Ship.STATE_DOCKED:
				continue
			var port_s: String = String(info.get("port_id", ""))
			if port_s.is_empty():
				continue
			if not out.has(port_s):
				out[port_s] = acct
			elif String(out[port_s]) > acct:
				out[port_s] = acct
	return out


static func _fmt_coverage() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append(
		"day,season,kind,port_p,origin_d,good_id,n,usable,empty,no_actor,newest_age,actor"
	)
	for s in _cov_lines:
		lines.append(String(s))
	lines.append("day,season,kind,n_pairs,n_empty,n_usable,n_no_actor,empty_ratio,usable_ratio")
	for s in _cov_sum_lines:
		lines.append(String(s))
	return "\n".join(lines) + "\n"


static func _fmt_i3() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("day,n_dest_intel,n_board_for,n_empty,n_usable,usec_dest_intel,usec_board_for")
	for s in _i3_lines:
		lines.append(String(s))
	return "\n".join(lines) + "\n"


static func _write_text(path: String, body: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("INFO_1797: write fail %s" % path)
		return
	f.store_string(body)
	f.close()
