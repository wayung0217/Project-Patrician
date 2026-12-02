extends GutTest

const CsvImport := preload("res://tools/csv_import.gd")
const NO_OUTPUT_DIR := "res://tools/csv_import.gd"


func test_TD_04_collectors_report_each_fractional_field() -> void:
	var ports := {"PT-01": true}
	var goods := {"GD-01": true}
	var regex := RegEx.new()
	assert_eq(regex.compile(CsvImport.CB_ID_FORMAT_PATTERN), OK)
	var cases: Array = [
		[CsvImport._collect_wp17_zone_errors, {"port_id": "PT-01", "zone": 1, "rings": 1, "slots": 1, "open_at_start": 1}, ["zone", "rings", "slots", "open_at_start"], ports, CsvImport.FILE_ZONES],
		[CsvImport._collect_wp17_building_errors, {"type": "x", "tier": 1, "max_workers": 1, "input1_qty": 0.0, "input2_qty": 0.0, "build_class": "RESIDENCE", "output_good_id": "", "input1_good_id": "", "input2_good_id": ""}, ["tier", "max_workers"], goods, CsvImport.FILE_BUILDINGS],
		[CsvImport._collect_wp17_opening_errors, {"port_id": "PT-01", "good_id": "GD-01", "count": 1}, ["count"], [ports, goods], CsvImport.FILE_OPENING_WORKSHOPS],
		[CsvImport._collect_wp17_queue_errors, {"port_id": "PT-01", "cb_id": "CB-01", "step": 1, "target_level": 1}, ["step", "target_level"], ports, CsvImport.FILE_BUILD_QUEUE],
		[CsvImport._collect_opening_population_errors, {"port_id": "PT-01", "poor": 1, "citizen": 1, "rich": 1}, ["poor", "citizen", "rich"], ports, CsvImport.FILE_OPENING_POPULATION],
		[CsvImport._collect_wp18_city_center_errors, {"port_id": "PT-01", "public_slots": 1}, ["public_slots"], ports, CsvImport.FILE_CITY_CENTER],
		[CsvImport._collect_wp18_opening_public_errors, {"port_id": "PT-01", "cb_id": "CB-01", "level": 1}, ["level"], [ports, regex], CsvImport.FILE_OPENING_PUBLIC],
	]
	for test_case in cases:
		for field in test_case[2]:
			var row: Dictionary = test_case[1].duplicate()
			row[field] = 1.5
			var errors := PackedStringArray()
			var args: Array = [[row]]
			if test_case[3] is Array:
				args.append_array(test_case[3])
			else:
				args.append(test_case[3])
			args.append(errors)
			test_case[0].callv(args)
			assert_eq(errors.size(), 1, "%s %s" % [test_case[4], field])
			assert_string_contains(" | ".join(errors), "%s: row 1 field %s: %s: expected int" % [test_case[4], field, field])


func test_TD_04_lane_collector_reports_fractional_waypoints() -> void:
	var nodes := [
		{"node_id": "A", "kind": "PORT", "name_zh": "A"},
		{"node_id": "B", "kind": "PORT", "name_zh": "B"},
	]
	var regions := [{"region_id": "R", "name_zh": "R"}]
	var lanes := [{"lane_id": "L", "node_a": "A", "node_b": "B", "region_id": "R", "waypoints": 1.5, "lane_type": "SPUR"}]
	var errors := PackedStringArray()
	CsvImport._collect_wp29_rule_errors(nodes, regions, lanes, errors)
	assert_eq(errors.size(), 1)
	assert_string_contains(" | ".join(errors), "lanes.csv: row 1 field waypoints: waypoints: expected int")


func test_TD_04_writers_reject_fractional_fields_without_writing() -> void:
	var cases: Array = [
		[CsvImport._write_zone_tres, {"port_id": "PT-01", "zone": 1, "rings": 1, "slots": 1, "open_at_start": 1}, ["zone", "rings", "slots", "open_at_start"], "WP-17 zone"],
		[CsvImport._write_opening_population_tres, {"port_id": "PT-01", "poor": 1, "citizen": 1, "rich": 1}, ["poor", "citizen", "rich"], "opening_population"],
		[CsvImport._write_sea_node_tres, {"node_id": "N", "kind": "PORT", "name_zh": "N", "x": 1, "y": 1}, ["x", "y"], "WP-29 node"],
		[CsvImport._write_sea_lane_tres, {"lane_id": "L", "node_a": "A", "node_b": "B", "region_id": "R", "length": 1.0, "waypoints": 1}, ["waypoints"], "WP-29 lane"],
		[CsvImport._write_city_center_tres, {"port_id": "PT-01", "public_slots": 1}, ["public_slots"], "WP-18 city_center"],
		[CsvImport._write_opening_public_tres, {"port_id": "PT-01", "cb_id": "CB-01", "level": 1}, ["level"], "WP-18 opening_public"],
		[CsvImport._write_building_tres, {"type": "x", "tier": 1, "max_workers": 1}, ["tier", "max_workers"], "WP-17 building"],
		[CsvImport._write_opening_workshop_tres, {"port_id": "PT-01", "good_id": "GD-01", "count": 1}, ["count"], "WP-17 opening"],
		[CsvImport._write_build_step_tres, {"port_id": "PT-01", "step": 1, "target_level": 1}, ["step", "target_level"], "WP-17 build_queue"],
		[CsvImport._write_good_tres, {"good_id": "GD-01", "name_zh": "G", "tier": 1, "base_price_li": 1, "season_mask": 1}, ["tier", "base_price_li", "season_mask"], "D-08i good"],
	]
	for test_case in cases:
		for field in test_case[2]:
			var row: Dictionary = test_case[1].duplicate()
			row[field] = 1.5
			var written := PackedStringArray()
			var errors := PackedStringArray()
			test_case[0].call([row], NO_OUTPUT_DIR, written, errors)
			assert_eq(written.size(), 0, "%s %s" % [test_case[3], field])
			assert_eq(errors.size(), 1, "%s %s" % [test_case[3], field])
			assert_string_contains(" | ".join(errors), "%s: %s: expected int" % [test_case[3], field])


func test_TD_04_port_writer_rejects_fractional_fields() -> void:
	var port := {"port_id": "PT-01", "name_zh": "P", "is_free_port": false, "draft_limit_class": 1.5}
	var role := {"port_id": "PT-01", "good_id": "GD-01", "role": "", "downstream_terminals": PackedStringArray(), "base_output_per_season": 1.5}
	var written := PackedStringArray()
	var errors := PackedStringArray()
	CsvImport._write_port_tres([port], [role], NO_OUTPUT_DIR, written, errors)
	assert_eq(written.size(), 0)
	assert_eq(errors.size(), 2)
	assert_string_contains(" | ".join(errors), "D-08i role_cell: base_output_per_season: expected int")
	assert_string_contains(" | ".join(errors), "D-08i port: draft_limit_class: expected int")
