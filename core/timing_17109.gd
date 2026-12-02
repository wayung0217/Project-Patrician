class_name Timing17109
extends RefCounted
## 17-109 H: diagnostic timings are inclusive; parent and child rows must not be added.

static var _enabled: bool = OS.get_environment("PATRICIAN_TIMING_17_109") == "1"
static var _boot: Dictionary = {}
static var _day: Dictionary = {}
static var _lazy: Dictionary = {}
static var _tick_day: int = -1


static func begin() -> int:
	return Time.get_ticks_usec() if _enabled else 0


static func end_boot(name: String, start: int) -> void:
	if _enabled:
		_add(_boot, name, Time.get_ticks_usec() - start)


static func end_day(day: int, name: String, start: int) -> void:
	if _enabled:
		_add(_day, "%d\t%s" % [day, name], Time.get_ticks_usec() - start)


static func end_lazy(item: String, day: int, start: int) -> void:
	if _enabled:
		_add(_lazy, "%s\t%d" % [item, day], Time.get_ticks_usec() - start)


static func begin_tick_day(day: int) -> void:
	if _enabled:
		_tick_day = day


static func end_tick_day() -> void:
	if _enabled:
		_tick_day = -1


static func tick_day(fallback_day: int) -> int:
	return _tick_day if _enabled and _tick_day >= 0 else fallback_day


static func _add(table: Dictionary, key: String, elapsed: int) -> void:
	table[key] = int(table.get(key, 0)) + elapsed


static func flush() -> bool:
	if not _enabled:
		return true
	var directory := OS.get_environment("PATRICIAN_TIMING_DIR")
	if directory.is_empty():
		push_error("17-109: PATRICIAN_TIMING_DIR is required")
		return false
	directory = ProjectSettings.globalize_path(directory)
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_error("17-109: cannot create timing directory: %s" % directory)
		return false
	var ok := _write(directory.path_join("timing_boot.csv"), ["step", "usec"], _boot)
	ok = _write(directory.path_join("timing_day.csv"), ["day", "step", "usec"], _day) and ok
	ok = _write(directory.path_join("timing_lazy.csv"), ["item", "day", "usec"], _lazy) and ok
	return ok


static func _write(path: String, header: Array, table: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("17-109: cannot write timing file: %s" % path)
		return false
	file.store_csv_line(PackedStringArray(header))
	var keys := table.keys()
	keys.sort()
	for key in keys:
		var row := String(key).split("\t")
		row.append(str(table[key]))
		file.store_csv_line(row)
	if file.get_error() != OK:
		push_error("17-109: write failed: %s" % path)
		file.close()
		return false
	file.close()
	return true
