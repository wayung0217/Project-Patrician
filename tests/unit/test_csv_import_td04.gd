extends GutTest
## TD-04／17-96 F：csv_import 舊路徑 int(row[…]) → _expect_int（D-43b／C-09／D-60e）。
## 依據：05_TechSpec TD-04、D-43b、D-40b；無新 ERR-；D-40a parse_scaled_decimal 不改。


const CsvImport := preload("res://tools/csv_import.gd")


func test_17_96_F_TD04_expect_int_rejects_float() -> void:
	## Basis D-60e：名稱含 17_96_F＋TD04；依據 D-40b／C-09。
	var bad: Dictionary = CsvImport._expect_int(100.5, "probe")
	assert_false(bad["ok"])
	var ok: Dictionary = CsvImport._expect_int(7, "probe")
	assert_true(ok["ok"])
	assert_eq(ok["value"] as int, 7)


func test_17_96_F_TD04_row_int_zones_fields() -> void:
	## Site: _collect_wp17_zone_errors zone／rings／slots／open_at_start.
	_assert_row_int_sites(CsvImport.FILE_ZONES, ["zone", "rings", "slots", "open_at_start"])


func test_17_96_F_TD04_row_int_buildings_fields() -> void:
	## Site: _collect_wp17_building_errors tier／max_workers.
	_assert_row_int_sites(CsvImport.FILE_BUILDINGS, ["tier", "max_workers"])


func test_17_96_F_TD04_row_int_opening_workshops_count() -> void:
	## Site: _collect_wp17_opening_errors count.
	_assert_row_int_sites(CsvImport.FILE_OPENING_WORKSHOPS, ["count"])


func test_17_96_F_TD04_row_int_build_queue_fields() -> void:
	## Site: _collect_wp17_queue_errors step／target_level.
	_assert_row_int_sites(CsvImport.FILE_BUILD_QUEUE, ["step", "target_level"])


func test_17_96_F_TD04_row_int_opening_population_fields() -> void:
	## Site: _collect_opening_population_errors poor／citizen／rich（無 get default）.
	_assert_row_int_sites(CsvImport.FILE_OPENING_POPULATION, ["poor", "citizen", "rich"])


func test_17_96_F_TD04_row_int_lanes_waypoints() -> void:
	## Site: sea lane collect waypoints.
	_assert_row_int_sites(CsvImport.FILE_LANES, ["waypoints"])


func test_17_96_F_TD04_row_int_city_center_public_slots() -> void:
	## Site: _collect_wp18_city_center_errors public_slots.
	_assert_row_int_sites(CsvImport.FILE_CITY_CENTER, ["public_slots"])


func test_17_96_F_TD04_row_int_opening_public_level() -> void:
	## Site: _collect_wp18_opening_public_errors level.
	_assert_row_int_sites(CsvImport.FILE_OPENING_PUBLIC, ["level"])


func test_17_96_F_TD04_row_int_write_zone_fields() -> void:
	## Site: _write_zone_tres zone／rings／slots／open_at_start.
	_assert_row_int_write_sites("WP-17 zone", ["zone", "rings", "slots", "open_at_start"])


func test_17_96_F_TD04_row_int_write_opening_population() -> void:
	## Site: _write_opening_population_tres poor／citizen／rich.
	_assert_row_int_write_sites("opening_population", ["poor", "citizen", "rich"])


func test_17_96_F_TD04_row_int_write_sea_node_xy() -> void:
	## Site: _write_sea_node_tres x／y.
	_assert_row_int_write_sites("WP-29 node", ["x", "y"])


func test_17_96_F_TD04_row_int_write_sea_lane_waypoints() -> void:
	## Site: _write_sea_lane_tres waypoints.
	_assert_row_int_write_sites("WP-29 lane", ["waypoints"])


func test_17_96_F_TD04_row_int_write_city_center() -> void:
	## Site: _write_city_center_tres public_slots.
	_assert_row_int_write_sites("WP-18 city_center", ["public_slots"])


func test_17_96_F_TD04_row_int_write_opening_public() -> void:
	## Site: _write_opening_public_tres level.
	_assert_row_int_write_sites("WP-18 opening_public", ["level"])


func test_17_96_F_TD04_row_int_write_building() -> void:
	## Site: _write_building_tres tier／max_workers.
	_assert_row_int_write_sites("WP-17 building", ["tier", "max_workers"])


func test_17_96_F_TD04_row_int_write_opening_workshop() -> void:
	## Site: _write_opening_workshop_tres count.
	_assert_row_int_write_sites("WP-17 opening", ["count"])


func test_17_96_F_TD04_row_int_write_build_step() -> void:
	## Site: _write_build_step_tres step／target_level.
	_assert_row_int_write_sites("WP-17 build_queue", ["step", "target_level"])


func test_17_96_F_TD04_row_int_write_good() -> void:
	## Site: _write_good_tres tier／base_price_li／season_mask.
	_assert_row_int_write_sites("D-08i good", ["tier", "base_price_li", "season_mask"])


func test_17_96_F_TD04_row_int_write_role_cell_and_port() -> void:
	## Site: _write_port_tres base_output_per_season／draft_limit_class.
	_assert_row_int_write_sites("D-08i role_cell", ["base_output_per_season"])
	_assert_row_int_write_sites("D-08i port", ["draft_limit_class"])


func test_17_96_F_TD04_collect_zones_rejects_float_row() -> void:
	## End-to-end collect path: float zone rejected (no int coerce).
	var errors: PackedStringArray = PackedStringArray()
	var ports: Dictionary = {"PT-01": true}
	var rows: Array = [{
		"port_id": "PT-01",
		"zone": 100.5,
		"rings": 1,
		"slots": 1,
		"open_at_start": 1,
	}]
	CsvImport._collect_wp17_zone_errors(rows, ports, errors)
	assert_gt(errors.size(), 0)
	assert_string_contains(errors[0], "zone")


func test_17_96_F_TD04_collect_opening_population_no_get_default() -> void:
	## Missing poor → error（不再 get(..., -1) 靜默）.
	var errors: PackedStringArray = PackedStringArray()
	var rows: Array = [{"port_id": "PT-01", "citizen": 1, "rich": 1}]
	CsvImport._collect_opening_population_errors(rows, {}, errors)
	assert_gt(errors.size(), 0)
	var joined: String = " | ".join(errors)
	assert_string_contains(joined, "poor")


func test_17_96_F_TD04_no_bare_int_row_remain() -> void:
	## Guard: bare int(row[／int(row.get( 不得殘留（_expect_int(row 允許）.
	var src: String = FileAccess.get_file_as_string("res://tools/csv_import.gd")
	var remain: int = 0
	for line in src.split("\n"):
		var s: String = String(line)
		if s.contains("_expect_int(row"):
			continue
		if s.contains("int(row[") or s.contains("int(row.get("):
			remain += 1
	assert_eq(remain, 0, "bare int(row sites remain=%s" % str(remain))


# --- helpers ---


func _assert_row_int_sites(file_label: String, fields: Array) -> void:
	for field_v in fields:
		var field: String = String(field_v)
		var errors: PackedStringArray = PackedStringArray()
		var bad_row: Dictionary = {field: 100.5}
		var bad: Dictionary = CsvImport._row_int(bad_row, field, file_label, 1, errors)
		assert_false(bad["ok"], "%s %s float" % [file_label, field])
		assert_gt(errors.size(), 0, "%s %s error" % [file_label, field])
		var ok_errors: PackedStringArray = PackedStringArray()
		var ok_row: Dictionary = {field: 3}
		var ok: Dictionary = CsvImport._row_int(ok_row, field, file_label, 1, ok_errors)
		assert_true(ok["ok"], "%s %s int" % [file_label, field])
		assert_eq(ok["value"] as int, 3)
		assert_eq(ok_errors.size(), 0)
		var miss_errors: PackedStringArray = PackedStringArray()
		var miss: Dictionary = CsvImport._row_int({}, field, file_label, 1, miss_errors)
		assert_false(miss["ok"], "%s %s missing" % [file_label, field])
		assert_gt(miss_errors.size(), 0)


func _assert_row_int_write_sites(context: String, fields: Array) -> void:
	for field_v in fields:
		var field: String = String(field_v)
		var errors: PackedStringArray = PackedStringArray()
		var bad: Dictionary = CsvImport._row_int_write({field: 100.5}, field, errors, context)
		assert_false(bad["ok"], "%s %s float" % [context, field])
		assert_gt(errors.size(), 0)
		var ok_errors: PackedStringArray = PackedStringArray()
		var ok: Dictionary = CsvImport._row_int_write({field: 9}, field, ok_errors, context)
		assert_true(ok["ok"], "%s %s int" % [context, field])
		assert_eq(ok["value"] as int, 9)
		assert_eq(ok_errors.size(), 0)
