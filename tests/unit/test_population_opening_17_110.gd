extends GutTest

const CounterModel := preload("res://tests/fixtures/population_opening_rng_counter_17_110.gd")
const TABLE := "res://docs/spec/opening_population.csv"
const PRM_LAMBDA := "PRM-SYS07-LAMBDA_RING"
const PRM_SCALE := "PRM-SYS07-RATE_SCALE"
const PRM_HOUSE_CAP := "PRM-SYS07-HOUSE_CAPACITY"
const PORT_A := "PT-01"
const PORT_B := "PT-02"
const HOUSE_CAP := 10
const TEST_SCALE := 100
const DAY := 1

var _old_registry_loaded := false
var _model: Node


func before_each() -> void:
	_old_registry_loaded = PortRegistry._loaded
	PortRegistry._loaded = false
	assert_eq(Params.load_and_validate(ParamsFixtures.path_demo()).size(), 0)
	# PRM-SYS07-LAMBDA_RING／PRM-SYS07-RATE_SCALE: rings 1-3 yield rich weights 100:50:25 and other-class weights 100:200:400.
	Params._values[PRM_LAMBDA] = log(2.0)
	Params._values[PRM_SCALE] = TEST_SCALE
	_model = CounterModel.new()
	_model._loaded = true


func after_each() -> void:
	_model.free()
	PortRegistry._loaded = _old_registry_loaded
	Params.load_and_validate(ParamsFixtures.path_demo())


func test_TST_SYS07_21_two_ports_exact_class_placement() -> void:
	# FRM-SYS07-14／D-162: rich uses floor(w*100) while citizen and poor use floor((1/w)*100), each times free beds.
	# Ring 1/2/3 rich factors are 100/50/25; citizen and poor factors are 100/200/400.
	# Repeated largest-remainder splits with cap 10 produce these hand-calculated rows.
	# Largest-remainder ties use ascending residence IDs, rich then citizen then poor.
	_add_port(PORT_A, [1, 2, 3, 1, 2], 12, 16, 17)
	_add_port(PORT_B, [3, 1, 2, 3, 1], 16, 15, 13)
	var errors: Array = []
	_place(PORT_A, errors)
	_place(PORT_B, errors)
	assert_eq(errors, [])
	_assert_rows(PORT_A, [
		[3, 1, 5], [3, 3, 3], [1, 8, 1], [2, 1, 5], [3, 3, 3],
	])
	_assert_rows(PORT_B, [
		[3, 6, 1], [2, 1, 5], [5, 2, 2], [4, 5, 1], [2, 1, 4],
	])


func test_TST_SYS07_22_capacity_capped_and_redistributed() -> void:
	# FRM-SYS07-14／D-162: rich weight by ring is 25:25:25:25:100 before free-bed scaling.
	# The fifth house fills first; capped surplus redistributes to houses 0-3 by res_id.
	_add_port(PORT_A, [3, 3, 3, 3, 1], 5, 5, 40)
	var errors: Array = []
	_place(PORT_A, errors)
	assert_eq(errors, [])
	_assert_rows(PORT_A, [
		[1, 1, 8], [1, 1, 8], [1, 2, 7], [2, 1, 7], [0, 0, 10],
	])
	for rid in _ids(PORT_A):
		var occ: Dictionary = _model.residence_occupants(StringName(rid))
		assert_eq(int(occ.poor) + int(occ.citizen) + int(occ.rich), HOUSE_CAP, rid)


func test_TST_SYS07_25_rich_population_favors_inner_rings() -> void:
	# FRM-SYS07-14／D-162: equal beds and ring weights 100:50:25 yield 14 rich as 8:4:2.
	var pid := PORT_A
	_model.set_port_state(pid, 0, 0, 14, 0)
	_model._port_res_ids[pid] = ["%s-R2" % pid, "%s-R1" % pid, "%s-R0" % pid]
	for ring in range(1, 4):
		var rid := "%s-R%d" % [pid, ring - 1]
		_model._residents[rid] = {
			"poor": 0, "citizen": 0, "rich": 0,
			"ring": ring, "cap": HOUSE_CAP, "port": pid,
		}
	var errors: Array = []
	_place(pid, errors)
	assert_eq(errors, [])
	var inner_rich: int = _model.residence_occupants(StringName("%s-R0" % pid)).rich
	var middle_rich: int = _model.residence_occupants(StringName("%s-R1" % pid)).rich
	var outer_rich: int = _model.residence_occupants(StringName("%s-R2" % pid)).rich
	assert_gte(inner_rich, middle_rich)
	assert_gte(middle_rich, outer_rich)
	assert_eq(inner_rich + middle_rich + outer_rich, 14)
	assert_eq([inner_rich, middle_rich, outer_rich], [8, 4, 2])


# TST-SYS07-26 is the next unused identifier after the opening-allocation cases 21-25.
func test_TST_SYS07_26_one_person_without_bed_reports_one_error() -> void:
	# ERR-SYS07-09: 50 beds, 50 rich residents and one additional poor resident.
	_add_port(PORT_A, [1, 1, 1, 1, 1], 1, 0, 50)
	var errors: Array = []
	_place(PORT_A, errors)
	assert_eq(errors.size(), 1)
	if errors.size() == 1:
		assert_eq(String(errors[0].get("code", "")), "ERR-SYS07-09")


func test_TST_SYS07_23_opening_table_all_ports_and_classes() -> void:
	# Compare the loaded resources against the checked-in opening table, not themselves.
	var file := FileAccess.open(TABLE, FileAccess.READ)
	assert_not_null(file)
	if file == null:
		return
	assert_eq(Array(file.get_csv_line()), ["port_id", "poor", "citizen", "rich"])
	var expected: Dictionary = {}
	while file.get_position() < file.get_length():
		var row := file.get_csv_line()
		if row.size() != 4 or row[0].is_empty():
			continue
		assert_false(expected.has(row[0]), "duplicate port in opening table")
		expected[row[0]] = [row[1].to_int(), row[2].to_int(), row[3].to_int()]
	assert_eq(expected.size(), 16)
	var errors: Array = _model.apply_opening_init()
	assert_eq(errors, [])
	var ids: Array = expected.keys()
	ids.sort()
	for pid in ids:
		var counts: Array = expected[pid]
		_make_opening_houses(String(pid), counts)
		var placement_errors: Array = []
		_place(String(pid), placement_errors)
		assert_eq(placement_errors, [], pid)
		var housed := [0, 0, 0]
		for rid in _model._port_res_ids[pid]:
			var occ: Dictionary = _model.residence_occupants(StringName(rid))
			housed[0] += int(occ.poor)
			housed[1] += int(occ.citizen)
			housed[2] += int(occ.rich)
		assert_eq(housed, counts, "%s housed by class" % pid)
		assert_eq(housed[0] + housed[1] + housed[2], counts[0] + counts[1] + counts[2], pid)
		assert_eq(_model.population(StringName(pid), &"POOR"), counts[0], pid)
		assert_eq(_model.population(StringName(pid), &"CITIZEN"), counts[1], pid)
		assert_eq(_model.population(StringName(pid), &"RICH"), counts[2], pid)
		assert_eq(_model.beggars(StringName(pid)), 0, pid)


func test_TST_SYS07_24_replay_without_opening_draws() -> void:
	_add_port(PORT_A, [1, 2, 3, 1, 2], 12, 16, 17)
	var errors: Array = []
	_place(PORT_A, errors)
	var first := _snapshot(PORT_A)
	_place(PORT_A, errors)
	assert_eq(errors, [])
	assert_eq(_snapshot(PORT_A), first)
	assert_eq(_model.draw_calls, 0, "opening must not use the baseline random-draw hook")
	assert_eq(_model.sequence_calls, 0, "opening must not request a draw sequence")


func _make_opening_houses(pid: String, counts: Array) -> void:
	# PRM-SYS07-HOUSE_CAPACITY: enough local beds for the table's opening population.
	var cap: int = Params.get_int(PRM_HOUSE_CAP)
	var remaining: int = counts[0] + counts[1] + counts[2]
	var ids: Array = []
	while remaining > 0:
		var rid := "%s-R%04d" % [pid, ids.size()]
		ids.append(rid)
		_model._residents[rid] = {
			"poor": 0, "citizen": 0, "rich": 0,
			"ring": 1, "cap": cap, "port": pid,
		}
		remaining -= cap
	_model._port_res_ids[pid] = ids


func _add_port(pid: String, rings: Array, poor: int, citizen: int, rich: int) -> void:
	_model.set_port_state(pid, poor, citizen, rich, 0)
	var ids := _ids(pid)
	# Deliberately register in reverse order to exercise ascending residence ties.
	ids.reverse()
	_model._port_res_ids[pid] = ids
	for i in range(rings.size()):
		var rid := "%s-R%d" % [pid, i]
		_model._residents[rid] = {
			"poor": 0, "citizen": 0, "rich": 0,
			"ring": rings[i], "cap": HOUSE_CAP, "port": pid,
		}


func _ids(pid: String) -> Array:
	return [
		"%s-R0" % pid, "%s-R1" % pid, "%s-R2" % pid,
		"%s-R3" % pid, "%s-R4" % pid,
	]


func _place(pid: String, errors: Array) -> void:
	_model._opening_place_full(pid, _model._ports[pid], DAY, errors)


func _snapshot(pid: String) -> Array:
	var result: Array = []
	for rid in _ids(pid):
		var occ: Dictionary = _model.residence_occupants(StringName(rid))
		result.append([occ.poor, occ.citizen, occ.rich])
	return result


func _assert_rows(pid: String, expected: Array) -> void:
	assert_eq(_snapshot(pid), expected, pid)
