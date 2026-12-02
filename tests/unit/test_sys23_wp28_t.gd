extends GutTest
## D-155 ③／TST-SYS23-12..20: independent SYS-23 warning and abort tests.


const DEMAND_CSV_OK := "res://tests/fixtures/demand/ok/"
const DEMAND_ROOT := "user://pat_17_108_tst18/demand/"
const CsvImport := preload("res://tools/csv_import.gd")
const WARNING_BUILDING_ID := &"TST-WARNING-BARRACKS"
const MISSING_BUILDING_ID := "CB-MISSING-TST-SYS23-15"
## D-155 ③ fixture values: one invalid day count, a level-two barracks, and day two cleanup.
const NON_INTEGRAL_DAY_COUNT := 3.7
const TEST_BARRACKS_LEVEL := 2
const SECOND_SIM_DAY := 2
const WARNING_CSV_LINE_COUNT := 2
const FORMAL_MAX_ZONE_ID := 5
## A7: formal zone parameter arrays contain max zone id minus one entries.
const FORMAL_ZONE_PARAM_LENGTH := FORMAL_MAX_ZONE_ID - 1

var _previous_pat_flag: String
var _had_previous_pat_flag := false
var _warning_port := ""
var _warning_stock_at_trigger := 0
var _warning_stock_recorded := false
var _tst17_cash_listener: Callable


func before_each() -> void:
	_had_previous_pat_flag = OS.has_environment("PAT_17_108")
	_previous_pat_flag = OS.get_environment("PAT_17_108")
	OS.set_environment("PAT_17_108", "1")
	_reset_sim_state()


func after_each() -> void:
	if _tst17_cash_listener.is_valid() and CashLedger.cash_changed.is_connected(_tst17_cash_listener):
		CashLedger.cash_changed.disconnect(_tst17_cash_listener)
	_tst17_cash_listener = Callable()
	_reset_sim_state()
	if _had_previous_pat_flag:
		OS.set_environment("PAT_17_108", _previous_pat_flag)
	else:
		OS.unset_environment("PAT_17_108")
	for scenario_id in [
		"sys23_tst12_warn",
		"sys23_tst13_missing_code",
		"sys23_tst13_control",
		"sys23_tst14_garrison",
		"sys23_tst15_city_build",
		"sys23_tst16_fleet_debit",
		"sys23_tst17_garrison_rollback",
		"sys23_tst19_zone_pop_min",
		"sys23_tst19_zone_open_cost",
	]:
		_wipe_dir(SimCsvOut.out_dir(scenario_id))
	_wipe_dir(DEMAND_ROOT)


func test_TST_SYS23_12_one_warning_is_nonfatal_and_counted() -> void:
	var run: Dictionary = _run_garrison_warning("sys23_tst12_warn")
	assert_true(bool(run["result"]["ok"]))
	var summaries: Array = run["result"]["summaries"]
	assert_eq(summaries.size(), 1)
	assert_eq(int((summaries[0] as Dictionary)["aborted"]), 0)
	var warning_csv: String = String(run["warning_csv"])
	var lines: PackedStringArray = warning_csv.strip_edges().split("\n")
	assert_eq(lines.size(), WARNING_CSV_LINE_COUNT)
	assert_eq(lines[0], "run_id,code,count")
	assert_eq(lines[1], "0,WRN-SYS08-02,1")


func test_TST_SYS23_13_dictionary_without_code_aborts() -> void:
	var control_scenario: Dictionary = _scenario("sys23_tst13_control")
	control_scenario["days_override"] = 1
	var control: Dictionary = _new_engine().run_scenario_dict(control_scenario)
	assert_true(bool(control["ok"]))
	var control_summaries: Array = control["summaries"]
	assert_eq(control_summaries.size(), 1)
	assert_eq(int((control_summaries[0] as Dictionary)["aborted"]), 0)

	var engine := _new_engine()
	var injected := [false]
	engine.set_day_errors_hook(func(combo_index: int, day: int) -> Array:
		if combo_index == 0 and day == 1:
			injected[0] = true
			return [{"message": "missing code"}]
		return []
	)
	var scenario: Dictionary = _scenario("sys23_tst13_missing_code")
	scenario["days_override"] = 1
	var result: Dictionary = engine.run_scenario_dict(scenario)
	engine.clear_day_errors_hook()
	assert_true(bool(injected[0]))
	assert_true(bool(result["ok"]))
	var summaries: Array = result["summaries"]
	assert_eq(summaries.size(), 1)
	var summary: Dictionary = summaries[0]
	assert_eq(int(summary["aborted"]), 1)
	assert_true(String(summary["abort_reason"]).contains("ERR-SYS23-07"))
	_handle_gut_errors()


func test_TST_SYS23_14_empty_garrison_market_warns_without_abort() -> void:
	var run: Dictionary = _run_garrison_warning("sys23_tst14_garrison")
	assert_true(bool(run["result"]["ok"]))
	var summaries: Array = run["result"]["summaries"]
	assert_eq(summaries.size(), 1)
	assert_eq(int((summaries[0] as Dictionary)["aborted"]), 0)
	assert_true(bool(run["stock_recorded"]))
	assert_eq(int(run["stock_at_trigger"]), 0)
	assert_true(String(run["warning_csv"]).contains("WRN-SYS08-02"))


func test_TST_SYS23_15_missing_city_building_definition_aborts() -> void:
	var engine := _new_engine()
	engine.set_before_day_hook(func(combo_index: int, day: int) -> void:
		if combo_index != 0 or day != 1:
			return
		var port_id: String = _first_building_port()
		var step := BuildStep.new()
		step.port_id = port_id
		step.step = 0
		step.cb_id = MISSING_BUILDING_ID
		step.target_level = 1
		BuildingEconomy.set_build_queue(port_id, [step])
		_fund_city_queue(port_id)
	)
	var result: Dictionary = engine.run_scenario_dict(_scenario("sys23_tst15_city_build"))
	assert_true(bool(result["ok"]))
	var summaries: Array = result["summaries"]
	assert_eq(summaries.size(), 1)
	var summary: Dictionary = summaries[0]
	assert_eq(int(summary["aborted"]), 1)
	assert_true(String(summary["abort_reason"]).contains("ERR-SYS08-11"))
	_handle_gut_errors()


func test_TST_SYS23_16_fleet_season_debit_failure_aborts() -> void:
	var engine := _new_engine()
	engine.set_before_day_hook(func(combo_index: int, day: int) -> void:
		if combo_index != 0 or day != 1:
			return
		var ports: Array = PortRegistry.all_ids()
		ports.sort()
		var ship_id: StringName = ShipRegistry.spawn_docked_ship(
			ShipRegistry.OPENING_TYPE, &"TST-NO-CASH-ACCOUNT", StringName(ports[0]), 1
		)
		assert_ne(ship_id, &"")
		var ship: Ship = ShipRegistry._ships[String(ship_id)]
		## FRM-SYS13-07: this produces a positive season-end wage due from PRM-SYS04-DAYS_PER_WEEK.
		ship.acc_wage = Params.get_int("PRM-SYS04-DAYS_PER_WEEK")
		ship.held_from_day = Clock.day + 1
	)
	var result: Dictionary = engine.run_scenario_dict(_scenario("sys23_tst16_fleet_debit"))
	assert_true(bool(result["ok"]))
	var summaries: Array = result["summaries"]
	assert_eq(summaries.size(), 1)
	var summary: Dictionary = summaries[0]
	assert_eq(int(summary["aborted"]), 1)
	assert_true(String(summary["abort_reason"]).contains("ERR-SYS23-07"))
	_handle_gut_errors()


func test_TST_SYS23_17_garrison_rollback_failure_aborts() -> void:
	var observed := {
		"called": false,
		"goods_seq": 0,
		"market_after": 0,
		"sink_before_drain": 0,
		"sink_after_drain": 0,
		"drain_result": FAILED,
		"purchase_debit": 0,
	}
	var engine := _new_engine()
	engine.set_before_day_hook(func(combo_index: int, day: int) -> void:
		if combo_index != 0 or day != 1:
			return
		_install_empty_garrison_market()
		BuildingEconomy.set_build_queue(_warning_port, [])
		var city: StringName = CashLedger.make_city_id(_warning_port)
		var market: Dictionary = GoodsLedger.make_market(_warning_port)
		assert_gt(GoodsLedger.transfer(
			GoodsLedger.make_external(), market, BuildingEconomy.GOOD_ARMS, 1,
			GoodsLedger.REASON_GENESIS, BuildingEconomy.REQUESTER_SYS08
		), 0)
		var quote: Dictionary = MarketPricer.quote(
			StringName(_warning_port), BuildingEconomy.GOOD_ARMS, MarketPricer.SIDE_BUY, 1
		)
		assert_false(quote.has(MarketPricer.KEY_ERROR), str(quote))
		var price: int = quote[MarketPricer.KEY_TOTAL_LI]
		assert_gt(price, 0)
		var shortfall: int = price - CashLedger.balance(city)
		if shortfall > 0:
			assert_eq(CashLedger.post(
				[CashLedger.make_entry(CashLedger.ID_SOURCE, 0 - shortfall),
				CashLedger.make_entry(city, shortfall)],
				&"TST_SYS23_17_FUND", BuildingEconomy.REQUESTER_SYS08
			), OK)
		_tst17_cash_listener = func(
			account_id: StringName, _balance: int, delta: int, reason: StringName
		) -> void:
			if observed["called"] or account_id != city or delta >= 0:
				return
			if reason != BuildingEconomy.REASON_TRADE:
				return
			observed["called"] = true
			observed["purchase_debit"] = 0 - delta
			var stock: int = GoodsLedger.get_qty(market, BuildingEconomy.GOOD_ARMS)
			if stock > 0:
				observed["goods_seq"] = GoodsLedger.transfer(
					market, GoodsLedger.make_external(), BuildingEconomy.GOOD_ARMS, stock,
					GoodsLedger.REASON_CONSUME, BuildingEconomy.REQUESTER_SYS08
				)
			observed["market_after"] = GoodsLedger.get_qty(market, BuildingEconomy.GOOD_ARMS)
			var sink: int = CashLedger.balance(CashLedger.ID_SINK)
			observed["sink_before_drain"] = sink
			if sink > 0:
				observed["drain_result"] = CashLedger.post(
					[CashLedger.make_entry(CashLedger.ID_SINK, 0 - sink),
					CashLedger.make_entry(CashLedger.ID_SOURCE, sink)],
					&"TST_SYS23_17_DRAIN", BuildingEconomy.REQUESTER_SYS08
				)
			observed["sink_after_drain"] = CashLedger.balance(CashLedger.ID_SINK)
		CashLedger.cash_changed.connect(_tst17_cash_listener)
	)
	var scenario: Dictionary = _scenario("sys23_tst17_garrison_rollback")
	scenario["days_override"] = 1
	var result: Dictionary = engine.run_scenario_dict(scenario)
	if _tst17_cash_listener.is_valid() and CashLedger.cash_changed.is_connected(_tst17_cash_listener):
		CashLedger.cash_changed.disconnect(_tst17_cash_listener)
	assert_true(bool(observed["called"]))
	assert_gt(int(observed["purchase_debit"]), 0)
	assert_gt(int(observed["goods_seq"]), 0)
	assert_eq(int(observed["market_after"]), 0)
	assert_gt(int(observed["sink_before_drain"]), 0)
	assert_eq(int(observed["drain_result"]), OK)
	assert_eq(int(observed["sink_after_drain"]), 0)
	assert_true(bool(result["ok"]))
	var summaries: Array = result["summaries"]
	assert_eq(summaries.size(), 1)
	var summary: Dictionary = summaries[0]
	assert_eq(int(summary["aborted"]), 1)
	assert_true(String(summary["abort_reason"]).contains("ERR-SYS23-07"))
	_handle_gut_errors()


func test_TST_SYS23_18_missing_demand_good_refuses_boot() -> void:
	assert_eq(Params.load_and_validate(ParamsFixtures.path_demo()).size(), 0)
	assert_eq(GoodCatalog.load_and_validate(GoodCatalog.GOODS_DIR).size(), 0)
	_install_demand(DEMAND_ROOT)
	var missing_rate: String = DEMAND_ROOT.path_join("rates/GD-001.tres")
	assert_true(FileAccess.file_exists(missing_rate))
	assert_eq(
		DirAccess.remove_absolute(ProjectSettings.globalize_path(missing_rate)),
		OK
	)
	var errors: Array = DemandModel.load_and_validate(DEMAND_ROOT)
	assert_true(_errors_have_code(errors, DemandModel.ERR_SYS06_01), str(errors))
	assert_false(DemandModel.is_loaded())
	_handle_gut_errors()


func test_TST_SYS23_19_zone_parameter_length_mismatch_refuses_boot() -> void:
	_assert_zone_parameter_length_mismatch("PRM-SYS08-ZONE_POP_MIN", "sys23_tst19_zone_pop_min")
	_assert_zone_parameter_length_mismatch(
		"PRM-SYS08-ZONE_OPEN_COST_LI", "sys23_tst19_zone_open_cost"
	)
	_handle_gut_errors()


func test_TST_SYS23_20_non_integral_json_int_aborts() -> void:
	var scenario: Dictionary = _scenario("sys23_tst20_non_integral")
	scenario["days_override"] = 1
	var engine := _new_engine()
	var invoked := [false]
	engine.set_before_day_hook(func(combo_index: int, day: int) -> void:
		if combo_index != 0 or day != 1:
			return
		invoked[0] = true
		SimJsonInt.as_int(NON_INTEGRAL_DAY_COUNT, "test.value")
	)
	var result: Dictionary = engine.run_one_job(
		scenario,
		{"run_id": 0, "combo_index": 0, "seed": 1, "combo": {}},
		scenario["overrides"],
		[]
	)
	engine.clear_before_day_hook()
	assert_true(bool(invoked[0]))
	var summary: Dictionary = result.get("summary", {})
	assert_eq(int(summary.get("aborted", 0)), 1)
	assert_true(String(summary.get("abort_reason", "")).contains("ERR-SYS23-07"))
	assert_true(String(summary.get("abort_reason", "")).contains("test.value"))
	assert_true(String(summary.get("abort_reason", "")).contains(str(NON_INTEGRAL_DAY_COUNT)))
	for error in get_errors():
		if error.is_push_error() and error.contains_text("test.value"):
			error.handled = true


func _assert_zone_parameter_length_mismatch(parameter_id: String, scenario_id: String) -> void:
	var scenario: Dictionary = _scenario(scenario_id)
	var values: Array = (scenario["overrides"][parameter_id] as Array).duplicate(true)
	assert_eq(values.size(), FORMAL_ZONE_PARAM_LENGTH, parameter_id)
	values.append(values[values.size() - 1])
	scenario["overrides"][parameter_id] = values
	var result: Dictionary = _new_engine().run_scenario_dict(scenario)
	assert_true(bool(result["ok"]))
	var summaries: Array = result["summaries"]
	assert_eq(summaries.size(), 1)
	var summary: Dictionary = summaries[0]
	assert_eq(int(summary["aborted"]), 1)
	assert_true(String(summary["abort_reason"]).contains("ERR-SYS08-09"))


func _run_garrison_warning(scenario_id: String) -> Dictionary:
	_warning_port = ""
	_warning_stock_at_trigger = 0
	_warning_stock_recorded = false
	var engine := _new_engine()
	engine.set_before_day_hook(func(combo_index: int, day: int) -> void:
		if combo_index != 0:
			return
		if day == 1:
			_install_empty_garrison_market()
		elif day == SECOND_SIM_DAY:
			_remove_test_garrison()
	)
	var result: Dictionary = engine.run_scenario_dict(_scenario(scenario_id))
	var warning_path: String = SimCsvOut.out_dir(scenario_id) + "day_warnings.csv"
	assert_true(FileAccess.file_exists(warning_path), "missing day_warnings.csv")
	return {
		"result": result,
		"stock_at_trigger": _warning_stock_at_trigger,
		"stock_recorded": _warning_stock_recorded,
		"warning_csv": FileAccess.get_file_as_string(warning_path),
	}


func _install_empty_garrison_market() -> void:
	## FRM-SYS08-14: trigger one arms demand while the MARKET has no stock.
	var ports: Array = BuildingEconomy._slots_by_port.keys()
	ports.sort()
	assert_gt(ports.size(), 0)
	_warning_port = String(ports[0])
	_remove_existing_garrisons()
	BuildingEconomy._acc_arms.clear()
	BuildingEconomy._acc_powder.clear()
	## PRM-SYS08-POWDER_PER_SOLDIER_WK: suppress a second good in this isolated fixture.
	Params._values["PRM-SYS08-POWDER_PER_SOLDIER_WK"] = 0.0
	## PRM-SYS04-DAYS_PER_WEEK and PRM-SYS08-ACC_SCALE define the accumulation threshold.
	var days_per_week: int = Params.get_int("PRM-SYS04-DAYS_PER_WEEK")
	var acc_scale: int = Params.get_int("PRM-SYS08-ACC_SCALE")
	## FRM-SYS08-14: the weekly accumulator threshold is days per week times accumulation scale.
	var threshold: int = days_per_week * acc_scale
	var barracks := Building.new()
	barracks.building_id = WARNING_BUILDING_ID
	barracks.type = &"CB-09"
	barracks.cb_id = &"CB-09"
	barracks.build_class = &"PUBLIC"
	barracks.owner = CashLedger.make_city_id(_warning_port)
	barracks.port_id = _warning_port
	barracks.level = TEST_BARRACKS_LEVEL
	barracks.state = Building.State.ACTIVE
	BuildingEconomy._register_building(barracks)
	BuildingEconomy._acc_arms[_warning_port] = threshold
	var market: Dictionary = GoodsLedger.make_market(_warning_port)
	var stock: int = GoodsLedger.get_qty(market, BuildingEconomy.GOOD_ARMS)
	if stock > 0:
		var moved: int = GoodsLedger.transfer(
			market,
			GoodsLedger.make_external(),
			BuildingEconomy.GOOD_ARMS,
			stock,
			GoodsLedger.REASON_CONSUME,
			BuildingEconomy.REQUESTER_SYS08
		)
		assert_gt(moved, 0)
	_warning_stock_at_trigger = GoodsLedger.get_qty(market, BuildingEconomy.GOOD_ARMS)
	_warning_stock_recorded = true


func _remove_existing_garrisons() -> void:
	var ids: Array = BuildingEconomy._buildings.keys()
	ids.sort()
	for id_v in ids:
		var bld: Building = BuildingEconomy._buildings[String(id_v)]
		if bld.cb_id == &"CB-09" or bld.type == &"CB-09":
			BuildingEconomy._buildings.erase(String(id_v))
	var ports: Array = BuildingEconomy._buildings_by_port.keys()
	ports.sort()
	for port_v in ports:
		var kept: Array = []
		for bld_v in BuildingEconomy._buildings_by_port[String(port_v)]:
			var bld: Building = bld_v
			if bld.cb_id != &"CB-09" and bld.type != &"CB-09":
				kept.append(bld)
		BuildingEconomy._buildings_by_port[String(port_v)] = kept


func _remove_test_garrison() -> void:
	if _warning_port.is_empty():
		return
	BuildingEconomy._buildings.erase(String(WARNING_BUILDING_ID))
	var kept: Array = []
	for bld_v in BuildingEconomy._buildings_by_port.get(_warning_port, []):
		var bld: Building = bld_v
		if bld.building_id != WARNING_BUILDING_ID:
			kept.append(bld)
	BuildingEconomy._buildings_by_port[_warning_port] = kept
	BuildingEconomy._acc_arms.erase(_warning_port)
	BuildingEconomy._acc_powder.erase(_warning_port)


func _fund_city_queue(port_id: String) -> void:
	var city: StringName = CashLedger.make_city_id(port_id)
	CashLedger.create_account(city, Account.Kind.CITY)
	## PRM-SYS08-BUILD_CASH_LI sets the test queue funding requirement.
	var public_costs: Dictionary = Params.get_value("PRM-SYS08-BUILD_CASH_LI")
	var public_cost: int = public_costs.get("PUBLIC", 0)
	var fund: int = public_cost + 1
	var rc: Error = CashLedger.post(
		[
			CashLedger.make_entry(CashLedger.ID_SOURCE, 0 - fund),
			CashLedger.make_entry(city, fund),
		],
		&"TST_SYS23_15_FUND",
		BuildingEconomy.REQUESTER_SYS08
	)
	assert_eq(rc, OK)


func _first_building_port() -> String:
	var ports: Array = BuildingEconomy._slots_by_port.keys()
	ports.sort()
	assert_gt(ports.size(), 0)
	return String(ports[0])


func _new_engine() -> SimEngine:
	var engine := SimEngine.new()
	engine.params_formal_path = ParamsFixtures.path_demo()
	engine.session_reset = Callable(self, "_reset_sim_state")
	return engine


func _scenario(scenario_id: String) -> Dictionary:
	var params: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string(ParamsFixtures.path_demo())
	)
	return {
		"scenario_id": scenario_id,
		"years": 1,
		"warmup_years": 0,
		"seeds": [1],
		"layers": {"RELOCATE": false},
		"overrides": params,
		"grid": {},
		"daily_detail_ports": [],
		"thresholds": {},
	}


func _install_demand(root: String) -> void:
	var rates: String = root.path_join("rates/")
	var weights: String = root.path_join("weights/")
	var substitutions: String = root.path_join("substitutions/")
	## PRM-SYS06-RATE_SCALE, PRM-SYS06-PPM_SCALE, and PRM-SYS06-WEIGHT_SUM scale fixture import.
	var result: Dictionary = CsvImport.run_batch_demand(
		DEMAND_CSV_OK,
		rates,
		weights,
		substitutions,
		Params.get_int("PRM-SYS06-RATE_SCALE"),
		Params.get_int("PRM-SYS06-PPM_SCALE"),
		Params.get_int("PRM-SYS06-WEIGHT_SUM")
	)
	assert_true(bool(result.get("ok", false)), str(result.get("errors", [])))


func _errors_have_code(errors: Array, wanted: StringName) -> bool:
	for err_v in errors:
		if StringName((err_v as Dictionary).get(ErrorInfoUtil.KEY_CODE, &"")) == wanted:
			return true
	return false


func _reset_sim_state() -> void:
	SimLoop._booted = false
	SimLoop._capacity_by_kind.clear()
	SimLoop._capacity_reg_errors.clear()
	SimLoop.set_consumption_provider(null)
	BuildingEconomy._clear_state()
	PopulationModel._loaded = false
	PopulationModel._sat_input = null
	DemandModel._clear_state()
	ShipRegistry._loaded = false
	ShipRegistry._ships.clear()
	Params._loaded = false
	GoodCatalog._loaded = false
	PortRegistry._loaded = false
	GoodsLedger._loaded = false
	CashLedger._loaded = false
	MarketPricer._loaded = false


func _handle_gut_errors() -> void:
	for error in get_errors():
		error.handled = true


func _wipe_dir(path: String) -> void:
	var absolute: String = ProjectSettings.globalize_path(path)
	if not DirAccess.dir_exists_absolute(absolute):
		return
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file_name in dir.get_files():
		DirAccess.remove_absolute(absolute.path_join(file_name))
	for dir_name in dir.get_directories():
		_wipe_dir(path.path_join(dir_name) + "/")
	DirAccess.remove_absolute(absolute)
