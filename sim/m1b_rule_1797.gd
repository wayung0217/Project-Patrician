class_name M1bRule1797
extends RefCounted
## 17-97 Lane RULE: env-gated arms R1/R2 + R3 eval timing.
## M1B_RULE_1797 empty/unset → off (C6 byte-equal INT).
## Must not change decisions/RNG/standard CSVs when arm empty.
## R3 extras under M1B_RULE_1797_OUT (default: same dir as M1B_FLOW_1796_OUT).


const ENV_ARM := "M1B_RULE_1797"
const ENV_OUT := "M1B_RULE_1797_OUT"
const ENV_FLOW_OUT := "M1B_FLOW_1796_OUT"

const ARM_R1 := "R1"
const ARM_R2 := "R2"

static var _checked: bool = false
static var _arm: String = ""
static var _out_dir: String = ""
static var _finished: bool = false

## R3 accumulators
static var _eval_calls: int = 0
static var _eval_usec: int = 0
static var _eval_candidates_sum: int = 0
static var _relief_picks: int = 0
static var _r2_gap_ships: int = 0
## day → {calls, usec, candidates, relief_picks, r2_gap}
static var _by_day: Dictionary = {}


static func arm() -> String:
	_ensure_checked()
	return _arm


static func is_on() -> bool:
	_ensure_checked()
	return not _arm.is_empty()


static func is_relief_sort() -> bool:
	_ensure_checked()
	return _arm == ARM_R1 or _arm == ARM_R2


static func is_r2() -> bool:
	_ensure_checked()
	return _arm == ARM_R2


static func _ensure_checked() -> void:
	if _checked:
		return
	_checked = true
	_arm = String(OS.get_environment(ENV_ARM)).strip_edges().to_upper()
	if _arm != ARM_R1 and _arm != ARM_R2:
		_arm = ""
	_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
	if _out_dir.is_empty():
		_out_dir = String(OS.get_environment(ENV_FLOW_OUT)).strip_edges()
	if is_on():
		print(
			"RULE_1797: arm=%s out=%s"
			% [_arm, _out_dir if not _out_dir.is_empty() else "(stdout)"]
		)


static func reset() -> void:
	_checked = false
	_arm = ""
	_out_dir = ""
	_finished = false
	_eval_calls = 0
	_eval_usec = 0
	_eval_candidates_sum = 0
	_relief_picks = 0
	_r2_gap_ships = 0
	_by_day.clear()


static func begin_from_env() -> void:
	reset()
	_checked = false
	_ensure_checked()


static func note_eval(day: int, usec: int, candidates: int) -> void:
	if not is_on():
		return
	_eval_calls += 1
	_eval_usec += usec
	_eval_candidates_sum += candidates
	var row: Dictionary = _day_row(day)
	row["calls"] = int(row["calls"]) + 1
	row["usec"] = int(row["usec"]) + usec
	row["candidates"] = int(row["candidates"]) + candidates


static func note_relief_pick() -> void:
	if not is_on():
		return
	_relief_picks += 1
	var day: int = int(Clock.day) if Clock != null else 0
	var row: Dictionary = _day_row(day)
	row["relief_picks"] = int(row["relief_picks"]) + 1


static func note_r2_gap() -> void:
	if not is_r2():
		return
	_r2_gap_ships += 1
	var day: int = int(Clock.day) if Clock != null else 0
	var row: Dictionary = _day_row(day)
	row["r2_gap"] = int(row["r2_gap"]) + 1


static func _day_row(day: int) -> Dictionary:
	if not _by_day.has(day):
		_by_day[day] = {
			"calls": 0,
			"usec": 0,
			"candidates": 0,
			"relief_picks": 0,
			"r2_gap": 0,
		}
	return _by_day[day]


static func finish() -> void:
	if not is_on():
		return
	if _finished:
		return
	_finished = true
	print(
		(
			"RULE_1797: writing r3 arm=%s eval_calls=%d eval_usec=%d relief_picks=%d r2_gap=%d"
			% [_arm, _eval_calls, _eval_usec, _relief_picks, _r2_gap_ships]
		)
	)
	var abs_dir: String = _out_dir
	if abs_dir.is_empty():
		print("RULE_1797: no out dir; stdout only")
		return
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	_write_text(abs_dir.path_join("rule-eval.csv"), _fmt_eval_csv())
	_write_text(abs_dir.path_join("rule-eval-summary.txt"), _fmt_summary())
	print("RULE_1797: wrote under %s" % abs_dir)


static func _fmt_eval_csv() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("day,eval_calls,eval_usec,eval_candidates_sum,relief_picks,r2_gap_ships")
	var days: Array = _by_day.keys()
	days.sort()
	for d in days:
		var row: Dictionary = _by_day[d]
		lines.append(
			"%d,%d,%d,%d,%d,%d"
			% [
				int(d),
				int(row["calls"]),
				int(row["usec"]),
				int(row["candidates"]),
				int(row["relief_picks"]),
				int(row["r2_gap"]),
			]
		)
	return "\n".join(lines) + "\n"


static func _fmt_summary() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("arm=%s" % _arm)
	lines.append("eval_calls=%d" % _eval_calls)
	lines.append("eval_usec=%d" % _eval_usec)
	lines.append("eval_candidates_sum=%d" % _eval_candidates_sum)
	lines.append("relief_picks=%d" % _relief_picks)
	lines.append("r2_gap_ships=%d" % _r2_gap_ships)
	if _eval_calls > 0:
		lines.append("usec_per_eval=%d" % int(_eval_usec / _eval_calls))
	else:
		lines.append("usec_per_eval=缺")
	return "\n".join(lines) + "\n"


static func _write_text(path: String, body: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("m1b_rule_1797: cannot write %s" % path)
		return
	f.store_string(body)
	f.close()
