extends GutTest
## 17-87 A3／PERF-AFFORD（17-88 B2 D-128 重寫）：只用公開介面與正式注入。
## Basis D-60e：測試名含 17_87；依據 FRM-SYS17-02、FRM-SYS05-09、D-124、D-128 甲。
## 期望值只取 frm_examples EX-05-09-01..03 與 EX-17-02-01（S9f；非產品公式鏡像）。
## ★ 缺口（無法在不碰 TraderRegistry _ 成員下保留；本 PR 新測不在 gut 基準，移除不觸發 REMOVED_NAMES）：
##   - test_17_87_EX_05_09_01_cash_surplus_candidates_match_frozen：凍結舊／新 coarse 比對需 _voyage_days／_dest_intel／_afford_qty_cached
##   - test_17_87_EX_05_09_02_cash_bottleneck_candidates_match_frozen：同上
##   - test_17_87_EX_05_09_03_zero_stock_no_candidates_match_frozen：_evaluate_and_maybe_sail 與 coarse 私有路徑
##   - test_17_87_EX_17_02_01_pick_B_matches_frozen 的 coarse 指紋段：同上（精確選 B 段改由下方公開測保留）
## 等價性改由 golden-30d 與長跑（lane V／L）涵蓋；本檔只保留可公開斷言的 frm_examples 期望。

const CURVE_FIXTURE := "res://tests/fixtures/price_curve.tres"
const GOODS_ROOT := "user://perf_afford_1787_goods/"
const PORTS_ROOT := "user://perf_afford_1787_ports/"

const REQUESTER_SYS04 := &"SYS-04"
const REASON_OPEN := &"OPEN"

const PORT := "PT-01"
const GOOD := "GD-001"
const ACTOR := &"ACT-1787"

## frm_examples EX-05-09-01：現金足以買 500；s＝300 → q_afford＝300。
const EX_05_09_01_CASH_Q := 500
const EX_05_09_01_STOCK_S := 300
const EX_05_09_01_EXPECT_Q := 300

## frm_examples EX-05-09-02：現金僅足以買 120；s＝300 → q_afford＝120。
const EX_05_09_02_CASH_Q := 120
const EX_05_09_02_STOCK_S := 300
const EX_05_09_02_EXPECT_Q := 120

## frm_examples EX-05-09-03：s＝0 → q_afford＝0。
const EX_05_09_03_EXPECT_Q := 0
const EX_05_09_03_SEED_CASH := 500000

## frm_examples EX-17-02-01：B mid 1300／8 日；C mid 1600／20 日；q＝200；買入 200000；選 B。
const EX_17_02_01_MID_B := 1300
const EX_17_02_01_MID_C := 1600
const EX_17_02_01_DAYS_B := 8
const EX_17_02_01_DAYS_C := 20
const EX_17_02_01_Q := 200
const EX_17_02_01_BUY_TOTAL := 200000
const EX_17_02_01_PICK_PORT := "PT-02"

const PRM_PORT_COUNT_MIN := "PRM-SYS02-PORT_COUNT_MIN"
const PRM_GOOD_COUNT_MIN := "PRM-SYS01-GOOD_COUNT_MIN"
const PRM_FREE_PORT_RATIO_MIN := "PRM-SYS02-FREE_PORT_RATIO_MIN"
const PRM_FREE_PORT_RATIO_MAX := "PRM-SYS02-FREE_PORT_RATIO_MAX"
const PRM_FREE_PORT_TIER_MAX := "PRM-SYS01-FREE_PORT_TIER_MAX"
const PRM_TIER_MAX := "PRM-SYS01-TIER_MAX"
const PRM_SEASONS_PER_YEAR := "PRM-SYS00-SEASONS_PER_YEAR"


## D-128 甲：正式注入 weekly_potential_demand；禁止他模組 _ 成員。
class _ZeroPotentialDemand extends RefCounted:
	func weekly_potential_demand(_port_id: StringName, _good_id: StringName) -> int:
		return 0


func before_each() -> void:
	_wipe_dir(GOODS_ROOT)
	_wipe_dir(PORTS_ROOT)
	## 公開清理：關閉層後 load_and_validate → _clear_runtime_keep_layers（測試不直呼 _）。
	TraderRegistry.set_layers(false, false)
	TraderRegistry.clear_intel_overrides()
	assert_eq(TraderRegistry.load_and_validate().size(), 0)


func after_each() -> void:
	DemandModel.clear_potential_demand_provider()
	DemandModel.clear_queue_material_shortfall_provider()
	TraderRegistry.set_layers(false, false)
	TraderRegistry.clear_intel_overrides()
	assert_eq(TraderRegistry.load_and_validate().size(), 0)
	_wipe_dir(GOODS_ROOT)
	_wipe_dir(PORTS_ROOT)


func test_17_87_EX_05_09_01_cash_surplus_q_afford_300() -> void:
	## EX-05-09-01／D-124：庫存瓶頸。期望 q＝300（frm_examples）。公開 CashLedger 路徑。
	_boot_pricing_stack()
	assert_true(PortRegistry.is_loaded())
	assert_true(GoodsLedger.is_loaded())
	_seed_market(EX_05_09_01_CASH_Q)
	CashLedger.set_quote_provider(MarketPricer)
	var q_setup: Dictionary = MarketPricer.quote(
		StringName(PORT), StringName(GOOD), MarketPricer.SIDE_BUY, EX_05_09_01_CASH_Q
	)
	assert_false(q_setup.has(MarketPricer.KEY_ERROR), "setup quote q=500 must succeed at s>=500")
	var cash_for_500: int = int(q_setup[MarketPricer.KEY_TOTAL_LI])
	assert_gt(cash_for_500, 0)
	_mark_errors_handled()
	_fund_actor(cash_for_500)
	var drain: int = EX_05_09_01_CASH_Q - EX_05_09_01_STOCK_S
	assert_gt(
		GoodsLedger.transfer(
			_market_dict(),
			GoodsLedger.make_external(),
			StringName(GOOD),
			drain,
			GoodsLedger.REASON_CONSUME,
			&"TEST"
		),
		0
	)
	assert_eq(_market_stock(), EX_05_09_01_STOCK_S)
	var q: int = CashLedger.max_affordable_qty(ACTOR, StringName(PORT), StringName(GOOD))
	assert_eq(q, EX_05_09_01_EXPECT_Q)
	_mark_errors_handled()


func test_17_87_EX_05_09_02_cash_bottleneck_q_afford_120() -> void:
	## EX-05-09-02／D-124：現金瓶頸。期望 q＝120（frm_examples）。
	_boot_pricing_stack()
	assert_true(PortRegistry.is_loaded())
	assert_true(GoodsLedger.is_loaded())
	_seed_market(EX_05_09_02_STOCK_S)
	CashLedger.set_quote_provider(MarketPricer)
	var q120: Dictionary = MarketPricer.quote(
		StringName(PORT), StringName(GOOD), MarketPricer.SIDE_BUY, EX_05_09_02_CASH_Q
	)
	assert_false(q120.has(MarketPricer.KEY_ERROR), "setup quote q=120 must succeed")
	var cash_for_120: int = int(q120[MarketPricer.KEY_TOTAL_LI])
	assert_gt(cash_for_120, 0)
	_mark_errors_handled()
	_fund_actor(cash_for_120)
	var q: int = CashLedger.max_affordable_qty(ACTOR, StringName(PORT), StringName(GOOD))
	assert_eq(q, EX_05_09_02_EXPECT_Q)
	_mark_errors_handled()


func test_17_87_EX_05_09_03_zero_stock_q_afford_0() -> void:
	## EX-05-09-03／D-124：s＝0 → q＝0；ERR-SYS04-06 增量＝0 ⇒ 未呼叫 quote。
	_boot_pricing_stack()
	assert_true(PortRegistry.is_loaded())
	assert_true(GoodsLedger.is_loaded())
	assert_eq(_market_stock(), 0)
	_fund_actor(EX_05_09_03_SEED_CASH)
	CashLedger.set_quote_provider(MarketPricer)
	var before: int = _count_err_sys04_06()
	var q: int = CashLedger.max_affordable_qty(ACTOR, StringName(PORT), StringName(GOOD))
	var after: int = _count_err_sys04_06()
	assert_eq(q, EX_05_09_03_EXPECT_Q)
	assert_eq(after - before, 0, "ERR-SYS04-06 delta 0 ⇒ quote() never called (EX-05-09-03)")
	_mark_errors_handled()


func test_17_87_EX_17_02_01_precise_pick_B() -> void:
	## EX-17-02-01 精確買入總額路徑（frm_examples 原文）：公開 TradeEvaluator，選 B。
	## coarse mid 代理選港等價性見缺口（需 TraderRegistry 私有成員）；本測只保留精確例。
	var b := TradeEvaluator.daily_marginal_profit(
		EX_17_02_01_MID_B * EX_17_02_01_Q, EX_17_02_01_BUY_TOTAL, 0, EX_17_02_01_DAYS_B
	)
	var c := TradeEvaluator.daily_marginal_profit(
		EX_17_02_01_MID_C * EX_17_02_01_Q, EX_17_02_01_BUY_TOTAL, 0, EX_17_02_01_DAYS_C
	)
	assert_gt(b, c)
	assert_eq(
		String(TradeEvaluator.pick_best_candidate([
			{"port_id": &"PT-02", "good_id": StringName(GOOD), "daily_profit_li": b},
			{"port_id": &"PT-03", "good_id": StringName(GOOD), "daily_profit_li": c},
		])["port_id"]),
		EX_17_02_01_PICK_PORT
	)


func _count_err_sys04_06() -> int:
	var n: int = 0
	for e in get_errors():
		if e.contains_text("ERR-SYS04-06"):
			n += 1
	return n


func _mark_errors_handled() -> void:
	for e in get_errors():
		e.handled = true


func _market_dict() -> Dictionary:
	return {
		GoodsLedger.KEY_KIND: GoodsLedger.KIND_MARKET,
		GoodsLedger.KEY_PORT: PORT,
	}


func _market_stock() -> int:
	return GoodsLedger.get_qty(_market_dict(), StringName(GOOD))


func _fund_actor(cash: int) -> void:
	assert_eq(CashLedger.create_account(ACTOR, Account.Kind.ACTOR), OK)
	assert_eq(
		CashLedger.post([
			CashLedger.make_entry(CashLedger.ID_SOURCE, 0 - cash),
			CashLedger.make_entry(ACTOR, cash),
		], REASON_OPEN, REQUESTER_SYS04),
		OK
	)


func _boot_pricing_stack() -> void:
	assert_eq(Params.load_and_validate(ParamsFixtures.path_demo()).size(), 0)
	## D-128 甲：正式 set_potential_demand_provider；不呼叫 DemandModel._clear_state。
	DemandModel.clear_queue_material_shortfall_provider()
	DemandModel.set_potential_demand_provider(_ZeroPotentialDemand.new())
	var goods_dir := _build_goods(GOODS_ROOT)
	assert_eq(GoodCatalog.load_and_validate(goods_dir).size(), 0)
	var ports_dir := _build_ports(Params.get_int(PRM_PORT_COUNT_MIN), PORTS_ROOT)
	assert_eq(PortRegistry.load_and_validate(ports_dir).size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)
	assert_eq(MarketPricer.load_and_validate(CURVE_FIXTURE).size(), 0)
	assert_eq(CashLedger.load_and_validate().size(), 0)
	var days_pw: int = Params.get_int("PRM-SYS04-DAYS_PER_WEEK")
	GoodsLedger.seed_offtake_snapshot(
		StringName(PORT), StringName(GOOD), 105, 105, days_pw, 0
	)


func _seed_market(stock: int) -> void:
	assert_gt(
		GoodsLedger.transfer(
			GoodsLedger.make_external(),
			_market_dict(),
			StringName(GOOD),
			stock,
			GoodsLedger.REASON_GENESIS,
			&"TEST"
		),
		0
	)


func _build_goods(dir: String) -> String:
	_wipe_dir(dir)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var count: int = Params.get_int(PRM_GOOD_COUNT_MIN)
	var staples: Array = [
		{"id": GOOD, "name": "米", "build": false},
		{"id": "GD-002", "name": "鹽", "build": false},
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
		def.draft_limit_class = 3  ## D-149 unrelated→DEEP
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
