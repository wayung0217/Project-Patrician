class_name M1bLiner1797
extends RefCounted
## 17-97 Lane LINER: env-gated arm L1 (fixed circular routes).
## M1B_LINER_ARM empty/unset → off (C6 byte-equal INT).
## Must not change decisions/RNG/standard CSVs when arm empty.
## LN4 metrics under M1B_LINER_OUT (default: M1B_FLOW_1796_OUT).


const ENV_ARM := "M1B_LINER_ARM"
const ENV_OUT := "M1B_LINER_OUT"
const ENV_FLOW_OUT := "M1B_FLOW_1796_OUT"
const ARM_L1 := "L1"

## Locked in liner-design.txt (C5); do not revise after scores.
const ROUTES: Array = [
	["PT-01", "PT-02", "PT-06", "PT-10", "PT-07", "PT-03"],
	["PT-02", "PT-03", "PT-08", "PT-09", "PT-01", "PT-06"],
	["PT-08", "PT-09", "PT-04", "PT-05", "PT-03", "PT-02"],
	["PT-04", "PT-05", "PT-11", "PT-12", "PT-15"],
	["PT-11", "PT-12", "PT-13", "PT-14", "PT-16", "PT-15"],
	["PT-10", "PT-06", "PT-11", "PT-13", "PT-12", "PT-15"],
	["PT-01", "PT-02", "PT-07", "PT-10", "PT-11", "PT-04"],
	["PT-05", "PT-04", "PT-16", "PT-14", "PT-13", "PT-12"],
]

const ORIGIN_WEEKS_MIN := 6.0
const DEST_TARGET_WEEKS := 3

static var _checked: bool = false
static var _arm: String = ""
static var _out_dir: String = ""
static var _finished: bool = false

## ship_id → {route:int, start:int, last_idx:int}
static var _assign: Dictionary = {}
static var _assign_ready: bool = false

## LN4 accumulators
static var _day_decisions: int = 0
static var _day_usec: int = 0
static var _day_lines: Array = []
static var _total_decisions: int = 0
static var _total_usec: int = 0


static func arm() -> String:
	_ensure_checked()
	return _arm


static func is_on() -> bool:
	_ensure_checked()
	return _arm == ARM_L1


static func _ensure_checked() -> void:
	if _checked:
		return
	_checked = true
	_arm = String(OS.get_environment(ENV_ARM)).strip_edges().to_upper()
	if _arm != ARM_L1:
		_arm = ""
	_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
	if _out_dir.is_empty():
		_out_dir = String(OS.get_environment(ENV_FLOW_OUT)).strip_edges()
	if is_on():
		print("LINER_1797: arm=%s out=%s routes=%d" % [_arm, _out_dir if not _out_dir.is_empty() else "(stdout)", ROUTES.size()])


static func reset() -> void:
	_checked = false
	_arm = ""
	_out_dir = ""
	_finished = false
	_assign.clear()
	_assign_ready = false
	_day_decisions = 0
	_day_usec = 0
	_day_lines.clear()
	_total_decisions = 0
	_total_usec = 0


static func begin_from_env() -> void:
	reset()
	_checked = false
	_ensure_checked()


static func finish() -> void:
	if _finished:
		return
	_finished = true
	if not is_on():
		return
	_flush_day_line_if_any()
	_write_decisions_csv()
	print(
		"LINER_1797_SUMMARY decisions=%d usec=%d" % [_total_decisions, _total_usec]
	)


static func note_day_boundary(day: int) -> void:
	## Optional: called when day advances; flush previous day's LN4 line.
	if not is_on():
		return
	_flush_day_line_if_any()
	_day_decisions = 0
	_day_usec = 0
	## day arg reserved for future per-day reset hooks
	var _d: int = day
	_d = _d


static func _flush_day_line_if_any() -> void:
	if _day_decisions <= 0 and _day_usec <= 0:
		return
	var day_i: int = int(Clock.day) if Clock != null else 0
	var line := "day=%d,decisions=%d,usec=%d" % [day_i, _day_decisions, _day_usec]
	_day_lines.append(line)
	print("LINER_1797_DAY %s" % line)
	_total_decisions += _day_decisions
	_total_usec += _day_usec


static func _write_decisions_csv() -> void:
	if _out_dir.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var path := "%s/liner-decisions.csv" % _out_dir
	var body := "day,decisions,usec\n"
	for line in _day_lines:
		## line format day=N,decisions=N,usec=N
		var parts: PackedStringArray = String(line).split(",")
		var d := ""
		var dec := ""
		var u := ""
		for p in parts:
			var kv: PackedStringArray = String(p).split("=")
			if kv.size() != 2:
				continue
			if kv[0] == "day":
				d = kv[1]
			elif kv[0] == "decisions":
				dec = kv[1]
			elif kv[0] == "usec":
				u = kv[1]
		body += "%s,%s,%s\n" % [d, dec, u]
	body += "total,%d,%d\n" % [_total_decisions, _total_usec]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("m1b_liner_1797: cannot write %s" % path)
		return
	f.store_string(body)
	f.close()


static func ensure_assignments(trader_registry: Object) -> void:
	if _assign_ready or not is_on():
		return
	_assign.clear()
	var pairs: Array = []
	if trader_registry == null or not trader_registry.has_method("all_trader_ids"):
		_assign_ready = true
		return
	for tid_v in trader_registry.all_trader_ids():
		var tid: StringName = tid_v
		var t: Variant = trader_registry.get_trader(tid)
		if typeof(t) != TYPE_DICTIONARY:
			continue
		var td: Dictionary = t
		if bool(td.get("retired", false)):
			continue
		var sids: Array = td.get("ship_ids", [])
		var sorted_ships: Array = sids.duplicate()
		sorted_ships.sort_custom(func(a, b): return String(a) < String(b))
		for sid in sorted_ships:
			pairs.append([String(tid), String(sid)])
	pairs.sort_custom(func(a, b):
		if String(a[0]) != String(b[0]):
			return String(a[0]) < String(b[0])
		return String(a[1]) < String(b[1])
	)
	## Per-route buckets for stagger index.
	var bucket_counts: Array = []
	for _i in range(ROUTES.size()):
		bucket_counts.append(0)
	for k in range(pairs.size()):
		var sid_s: String = String(pairs[k][1])
		var route_i: int = k % ROUTES.size()
		var route: Array = ROUTES[route_i]
		var within: int = int(bucket_counts[route_i])
		bucket_counts[route_i] = within + 1
		var start_i: int = within % route.size()
		_assign[sid_s] = {"route": route_i, "start": start_i, "last_idx": start_i}
	_assign_ready = true
	print("LINER_1797: assigned ships=%d routes=%d" % [_assign.size(), ROUTES.size()])


static func assignment_for(ship_id: StringName) -> Dictionary:
	return _assign.get(String(ship_id), {})


static func mark_last_idx(ship_id: StringName, idx: int) -> void:
	var key := String(ship_id)
	if not _assign.has(key):
		return
	var row: Dictionary = _assign[key]
	row["last_idx"] = idx
	_assign[key] = row


static func record_decision_usec(usec: int) -> void:
	_day_decisions += 1
	_day_usec += maxi(0, usec)


static func route_ports(route_i: int) -> Array:
	if route_i < 0 or route_i >= ROUTES.size():
		return []
	return ROUTES[route_i]
