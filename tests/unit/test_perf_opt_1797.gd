extends GutTest
## 17-97 OPT：位元組等同優化的公開介面回歸。
## 測名含 WP／紅隊編號＋依據（D-60e）。D-128：不碰他模組 _ 成員。
## O1 呼叫次數無法在不碰 TraderRegistry _ 下計數；等價性見 golden／lane VER。
## O4 只回報、O5 不做，無對應新測。

const GOODS_ROOT := "user://perf_opt_1797_goods/"
const PORTS_ROOT := "user://perf_opt_1797_ports/"
const PARAMS_FIXTURE := "res://tests/fixtures/params_all_keys.json"

const PORT := "PT-01"
const GOOD_A := "GD-001"
const GOOD_B := "GD-002"
const UNKNOWN_GOOD := "GD-NOPE"
const ACTOR := &"ACT-1797"

## D-95(d)／WP-62：兩貨入市後 container_used 應等於逐貨 get_qty 之和。
const O6_QTY_A := 3
const O6_QTY_B := 2

const PRM_PORT_COUNT_MIN := "PRM-SYS02-PORT_COUNT_MIN"
const PRM_GOOD_COUNT_MIN := "PRM-SYS01-GOOD_COUNT_MIN"
const PRM_FREE_PORT_RATIO_MIN := "PRM-SYS02-FREE_PORT_RATIO_MIN"
const PRM_FREE_PORT_RATIO_MAX := "PRM-SYS02-FREE_PORT_RATIO_MAX"
const PRM_FREE_PORT_TIER_MAX := "PRM-SYS01-FREE_PORT_TIER_MAX"
const PRM_TIER_MAX := "PRM-SYS01-TIER_MAX"
const PRM_SEASONS_PER_YEAR := "PRM-SYS00-SEASONS_PER_YEAR"


func before_each() -> void:
	_wipe_dir(GOODS_ROOT)
	_wipe_dir(PORTS_ROOT)


func after_each() -> void:
	_wipe_dir(GOODS_ROOT)
	_wipe_dir(PORTS_ROOT)


func test_wp62_d95d_17_97_opt_O6_container_used_equals_catalog_get_qty_sum() -> void:
	## WP-62／D-95(d)／17-97 O6：container_used 公開查詢＝Σ get_qty(all_ids)。
	_boot_catalogs()
	assert_true(GoodsLedger.has_method("container_used"))
	var market: Dictionary = _market_dict()
	assert_gt(
		GoodsLedger.transfer(
			GoodsLedger.make_external(),
			market,
			StringName(GOOD_A),
			O6_QTY_A,
			GoodsLedger.REASON_GENESIS,
			&"TEST"
		),
		0
	)
	assert_gt(
		GoodsLedger.transfer(
			GoodsLedger.make_external(),
			market,
			StringName(GOOD_B),
			O6_QTY_B,
			GoodsLedger.REASON_GENESIS,
			&"TEST"
		),
		0
	)
	var used: int = GoodsLedger.container_used(market)
	var summed: int = 0
	for g in GoodCatalog.all_ids():
		summed = summed + GoodsLedger.get_qty(market, g)
	assert_eq(used, summed)
	assert_eq(used, O6_QTY_A + O6_QTY_B)
	_mark_errors_handled()


func test_wp40_frm_sys15_06_17_97_opt_O3_unknown_good_board_empty() -> void:
	## WP-40／FRM-SYS15-06／ERR-SYS15-04／17-97 O3：未知貨 id → 空板＋ERR-SYS15-04。
	_boot_intel_ids()
	var ports: PackedStringArray = PortRegistry.all_ids()
	assert_gt(ports.size(), 1)
	var board: Dictionary = IntelLedger.board_for(
		ACTOR, StringName(ports[0]), StringName(ports[1]), StringName(UNKNOWN_GOOD)
	)
	assert_true(board.is_empty())
	assert_eq(
		StringName(IntelLedger.last_error().get(ErrorInfoUtil.KEY_CODE, &"")),
		IntelLedger.ERR_SYS15_04
	)
	assert_push_error_count(1)


func test_wp40_frm_sys15_06_17_97_opt_O2_board_for_repeated_equal() -> void:
	## WP-40／FRM-SYS15-06／17-97 O2：同一公開查詢連續兩次回傳逐欄相同（空板路徑）。
	_boot_intel_ids()
	var ports: PackedStringArray = PortRegistry.all_ids()
	assert_gt(ports.size(), 1)
	var a: Dictionary = IntelLedger.board_for(
		ACTOR, StringName(ports[0]), StringName(ports[1]), StringName(UNKNOWN_GOOD)
	)
	var err_a: StringName = StringName(IntelLedger.last_error().get(ErrorInfoUtil.KEY_CODE, &""))
	var b: Dictionary = IntelLedger.board_for(
		ACTOR, StringName(ports[0]), StringName(ports[1]), StringName(UNKNOWN_GOOD)
	)
	var err_b: StringName = StringName(IntelLedger.last_error().get(ErrorInfoUtil.KEY_CODE, &""))
	assert_true(a.is_empty())
	assert_true(b.is_empty())
	assert_eq(err_a, IntelLedger.ERR_SYS15_04)
	assert_eq(err_b, err_a)
	assert_eq(a.hash(), b.hash())
	assert_push_error_count(2)


func _boot_catalogs() -> void:
	assert_eq(Params.load_and_validate(ParamsFixtures.path_demo()).size(), 0)
	var goods_dir := _build_goods(GOODS_ROOT)
	assert_eq(GoodCatalog.load_and_validate(goods_dir).size(), 0)
	var ports_dir := _build_ports(Params.get_int(PRM_PORT_COUNT_MIN), PORTS_ROOT)
	assert_eq(PortRegistry.load_and_validate(ports_dir).size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)


func _boot_intel_ids() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	var goods_dir := _build_goods(GOODS_ROOT)
	assert_eq(GoodCatalog.load_and_validate(goods_dir).size(), 0)
	var ports_dir := _build_ports(Params.get_int(PRM_PORT_COUNT_MIN), PORTS_ROOT)
	assert_eq(PortRegistry.load_and_validate(ports_dir).size(), 0)
	assert_eq(IntelLedger.load_and_validate().size(), 0)


func _market_dict() -> Dictionary:
	return {
		GoodsLedger.KEY_KIND: GoodsLedger.KIND_MARKET,
		GoodsLedger.KEY_PORT: PORT,
	}


func _mark_errors_handled() -> void:
	for e in get_errors():
		e.handled = true


func _build_goods(dir: String) -> String:
	_wipe_dir(dir)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var count: int = Params.get_int(PRM_GOOD_COUNT_MIN)
	var staples: Array = [
		{"id": GOOD_A, "name": "米", "build": false},
		{"id": GOOD_B, "name": "鹽", "build": false},
		{"id": "GD-003", "name": "木材", "build": true},
		{"id": "GD-004", "name": "魚乾", "build": false},
	]
	var free_max: int = Params.get_int(PRM_FREE_PORT_TIER_MAX)
	var written: int = 0
	for s in staples:
		if written >= count:
			break
		var def := GoodDef.new()
		def.good_id = String(s["id"])
		def.name_zh = String(s["name"])
		def.tier = 1
		def.is_staple = true
		def.is_build_material = bool(s["build"])
		def.is_strategic = false
		def.base_price_li = 1000
		def.season_mask = (1 << Params.get_int(PRM_SEASONS_PER_YEAR)) - 1
		ResourceSaver.save(def, dir + "%s.tres" % def.good_id)
		written += 1
	var next_n: int = 5
	while written < count:
		var gid := "GD-%03d" % next_n
		var def2 := GoodDef.new()
		def2.good_id = gid
		def2.name_zh = "填料%d" % next_n
		def2.tier = mini((next_n % (free_max + 1)) + 1, Params.get_int(PRM_TIER_MAX))
		def2.is_staple = false
		def2.is_build_material = false
		def2.is_strategic = false
		def2.base_price_li = 1000
		def2.season_mask = (1 << Params.get_int(PRM_SEASONS_PER_YEAR)) - 1
		ResourceSaver.save(def2, dir + "%s.tres" % gid)
		written += 1
		next_n += 1
	return dir


func _build_ports(port_count: int, dir: String) -> String:
	_wipe_dir(dir)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var free_count: int = _valid_free_count(port_count)
	var good_ids: PackedStringArray = GoodCatalog.all_ids()
	for i in range(port_count):
		var n: int = i + 1
		var port_id := "PT-%02d" % n
		var def := PortDef.new()
		def.port_id = port_id
		def.name_zh = "港%d" % n
		def.is_free_port = i < free_count
		def.draft_limit_class = 3 ## D-149 unrelated→DEEP
		def.regime_id = "RG-TEST"
		def.role_cells = {}
		for good_variant in good_ids:
			var good_id: String = String(good_variant)
			var cell := RoleCell.new()
			if i == 0:
				cell.role = PortRegistry.ROLE_PRODUCER
				cell.base_output_per_season = 1
				cell.downstream_terminals = PackedStringArray()
			else:
				cell.role = PortRegistry.ROLE_TERMINAL
				cell.base_output_per_season = 0
				cell.downstream_terminals = PackedStringArray()
			def.role_cells[good_id] = cell
		ResourceSaver.save(def, dir + "%s.tres" % port_id)
	return dir


func _valid_free_count(port_count: int) -> int:
	var ratio_min: float = Params.get_float(PRM_FREE_PORT_RATIO_MIN)
	var ratio_max: float = Params.get_float(PRM_FREE_PORT_RATIO_MAX)
	var free_count: int = 0
	while free_count <= port_count:
		var ratio: float = float(free_count) / float(port_count)
		if ratio >= ratio_min and ratio <= ratio_max:
			return free_count
		free_count += 1
	return 0


func _wipe_dir(dir: String) -> void:
	var abs_path := ProjectSettings.globalize_path(dir)
	if DirAccess.dir_exists_absolute(abs_path):
		var d := DirAccess.open(dir)
		if d:
			d.list_dir_begin()
			var fn := d.get_next()
			while fn != "":
				if fn != "." and fn != "..":
					d.remove(fn)
				fn = d.get_next()
