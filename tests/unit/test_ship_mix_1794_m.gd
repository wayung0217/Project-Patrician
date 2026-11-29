extends GutTest
## 17-94 Lane M／D-150④: SHALLOW_SHARE_PPM + ceili ship-type assignment (SHIP-MIX).

const PARAMS_FIXTURE := "res://tests/fixtures/params_all_keys.json"
const SCENARIOS_TRADERS := [
	"res://docs/spec/scenario_M1b_G0.json",
	"res://docs/spec/scenario_M1b_G1.json",
	"res://docs/spec/scenario_M1b_G2.json",
	"res://docs/spec/scenario_M1b_G0H.json",
]
const PORT_A := "PT-01"
## D-150④ Owner range bounds (named; C-03).
const S_MIN := 600000
const S_MAX := 1000000
const PPM := 1000000
## Expected Za_G0_A0 fleet after M1(c) (N=48, T=36250).
const EXPECT_N_SHIPS := 191
const EXPECT_N_SH01 := 115
const EXPECT_N_SH03 := 76


func before_each() -> void:
	TraderRegistry.set_layers(false, false)
	TraderRegistry._clear_runtime()
	## Isolate from prior shard tests that leave PopulationModel loaded.
	PopulationModel._loaded = false


func after_each() -> void:
	TraderRegistry.set_layers(false, false)
	TraderRegistry._clear_runtime()
	PopulationModel._loaded = false


func test_M2_ceili_sequence_S_600000() -> void:
	## SH-01 iff ceili((k+1)×S÷ppm)−ceili(k×S÷ppm)=1; count = ceili(N×S÷ppm).
	var s: int = S_MIN
	for n in [1, 5, 10, 48, 83, 131, EXPECT_N_SHIPS]:
		var got: int = _count_shallow(n, s, PPM)
		var expect: int = TraderRegistry._ceili_mul_div(n, s, PPM)
		assert_eq(got, expect, "S=%d N=%d" % [s, n])
	assert_eq(_count_shallow(EXPECT_N_SHIPS, s, PPM), EXPECT_N_SH01)


func test_M2_ceili_sequence_S_1000000() -> void:
	## S=ppm → every slot is SH-01.
	var s: int = S_MAX
	for n in [1, 5, 10, 48, EXPECT_N_SHIPS]:
		assert_eq(_count_shallow(n, s, PPM), n, "S=1e6 N=%d" % n)
		assert_eq(TraderRegistry._ceili_mul_div(n, s, PPM), n)


func test_M2_ship_type_for_index_integer_only_no_rng() -> void:
	## Deterministic; no rand; integer path.
	var body: String = FileAccess.get_file_as_string("res://autoload/trader_registry.gd")
	assert_false(body.contains("randi"), "no randi in trader_registry")
	assert_false(body.contains("randf"), "no randf in trader_registry")
	var a: StringName = TraderRegistry._ship_type_for_index(0, S_MIN, PPM)
	var b: StringName = TraderRegistry._ship_type_for_index(0, S_MIN, PPM)
	assert_eq(a, b)
	assert_eq(a, TraderRegistry.SHIP_TYPE_SHALLOW)


func test_M2_missing_shallow_share_refuses_trader_load() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	assert_true(Params.has_prm(StringName(TraderRegistry.PRM_SHALLOW_SHARE)))
	Params._values.erase(String(TraderRegistry.PRM_SHALLOW_SHARE))
	assert_false(Params.has_prm(StringName(TraderRegistry.PRM_SHALLOW_SHARE)))
	TraderRegistry.set_layers(true, true)
	var errs: Array = TraderRegistry.load_and_validate()
	assert_gt(errs.size(), 0)
	assert_false(TraderRegistry.is_loaded())
	assert_push_error("missing PRM")


func test_M2_oob_shallow_share_refuses_trader_load() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	Params._values[String(TraderRegistry.PRM_SHALLOW_SHARE)] = S_MIN - 1
	TraderRegistry.set_layers(true, true)
	var errs: Array = TraderRegistry.load_and_validate()
	assert_gt(errs.size(), 0)
	assert_false(TraderRegistry.is_loaded())
	assert_push_error("SHALLOW_SHARE_PPM out of range")


func test_M2_oob_above_max_refuses() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	Params._values[String(TraderRegistry.PRM_SHALLOW_SHARE)] = S_MAX + 1
	TraderRegistry.set_layers(true, true)
	var errs: Array = TraderRegistry.load_and_validate()
	assert_gt(errs.size(), 0)
	assert_false(TraderRegistry.is_loaded())
	assert_push_error("SHALLOW_SHARE_PPM out of range")


func test_M2_traders_scenarios_have_prm_and_fleet_191() -> void:
	for path in SCENARIOS_TRADERS:
		var raw: String = FileAccess.get_file_as_string(path)
		var parsed: Variant = JSON.parse_string(raw)
		assert_true(typeof(parsed) == TYPE_DICTIONARY, path)
		var ov: Dictionary = (parsed as Dictionary).get("overrides", {})
		assert_eq(int(ov.get("PRM-SYS17-SHALLOW_SHARE_PPM", -1)), S_MIN, path)
		var mix: Array = ov.get("PRM-SYS17-SHIP_MIX", [])
		var total: int = 0
		for v in mix:
			total += int(v)
		assert_eq(total, EXPECT_N_SHIPS, path)
		assert_eq(_count_shallow(total, S_MIN, PPM), EXPECT_N_SH01, path)
		assert_eq(total - EXPECT_N_SH01, EXPECT_N_SH03, path)


func test_M2_sixteen_ports_have_enterable_trader_type() -> void:
	## SH-01 (shallow) or SH-03 (medium) — at least one type enters each of 16 ports.
	## GoodCatalog must precede PortRegistry (role_cells). Draft from PortDef base class.
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	assert_eq(GoodCatalog.load_and_validate(GoodCatalog.GOODS_DIR).size(), 0)
	assert_eq(PortRegistry.load_and_validate(PortRegistry.PORTS_DIR).size(), 0)
	var ids: Array = []
	for p in PortRegistry.all_ids():
		ids.append(String(p))
	ids.sort()
	assert_eq(ids.size(), 16)
	var sh01_draft: int = int(ShipRegistry.SHIP_DRAFT["SH-01"])
	var sh03_draft: int = int(ShipRegistry.SHIP_DRAFT["SH-03"])
	for pid in ids:
		var port: PortDef = PortRegistry.get_port(pid)
		assert_true(port != null, pid)
		var draft: int = int(port.draft_limit_class)
		## sail: ship_draft ≤ port_draft；SH-01=淺 always ≤ any port class.
		var sh01_ok: bool = sh01_draft <= draft
		var sh03_ok: bool = sh03_draft <= draft
		assert_true(
			sh01_ok or sh03_ok,
			"%s draft=%d enterable by SH-01 or SH-03" % [pid, draft]
		)


func test_M2_assign_ships_uses_ceili_types() -> void:
	## Tiny 2-trader×1-ship boot: global k=0,1 with S=600000 → both SH-01 (first slots).
	_boot_two_traders_via_assign()
	var types: Array = []
	for tid in TraderRegistry.all_trader_ids():
		var t: Dictionary = TraderRegistry.get_trader(tid)
		for sid_v in t["ship_ids"]:
			var info: Dictionary = ShipRegistry.ship_info(sid_v)
			types.append(String(info.get("type", "")))
	assert_eq(types.size(), 2)
	assert_eq(String(types[0]), "SH-01")
	assert_eq(String(types[1]), "SH-01")


# --- helpers ---


func _count_shallow(n: int, s: int, ppm: int) -> int:
	var c: int = 0
	for k in range(n):
		if TraderRegistry._ship_type_for_index(k, s, ppm) == TraderRegistry.SHIP_TYPE_SHALLOW:
			c += 1
	return c


func _boot_two_traders_via_assign() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	assert_eq(GoodCatalog.load_and_validate(GoodCatalog.GOODS_DIR).size(), 0)
	assert_eq(PortRegistry.load_and_validate(PortRegistry.PORTS_DIR).size(), 0)
	assert_eq(SeaLanes.load_and_validate().size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)
	assert_eq(CashLedger.load_and_validate().size(), 0)
	PopulationModel._loaded = false
	if not ShipRegistry.has_sailor_pool_provider():
		ShipRegistry.set_sailor_pool_provider(_DummySailors.new())
	assert_eq(ShipRegistry.load_and_validate().size(), 0)
	## Patch SHIP_MIX to 2 traders × 1 ship for a short assign path.
	Params._values["PRM-SYS17-MERCHANT_COUNT_MAX"] = 2
	Params._values["PRM-SYS17-SHIP_MIX"] = [1, 1]
	Params._values["PRM-SYS17-TIER_MIX"] = [1, 1]
	Params._values[String(TraderRegistry.PRM_SHALLOW_SHARE)] = S_MIN
	TraderRegistry.set_layers(true, true)
	TraderRegistry.set_rng_seed(1)
	var errs: Array = TraderRegistry.apply_boot_steps()
	assert_eq(errs.size(), 0, str(errs))
	assert_eq(TraderRegistry.all_trader_ids().size(), 2)


class _DummySailors extends SailorPoolProvider:
	func hire_sailors(_port_id: StringName, n: int) -> int:
		return n

	func release_sailors(_port_id: StringName, n: int) -> int:
		return n
