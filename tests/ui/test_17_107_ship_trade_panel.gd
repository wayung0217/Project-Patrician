extends GutTest

const PanelScript := preload("res://ui/debug/debug_ship_trade_panel.gd")
const ACTOR := &"ACT-PLAYER"
const OTHER_ACTOR := &"ACT-TRADER"
const PARAMS_FIXTURE := "res://tests/fixtures/params_all_keys.json"

class PanelDouble:
	extends "res://ui/debug/debug_ship_trade_panel.gd"

	var current_day: Variant = 0

	func _current_clock_day() -> Variant:
		return current_day


var _panel: PanelDouble
var _previous_trip_flag: String


func before_each() -> void:
	_previous_trip_flag = OS.get_environment(PanelScript.TRIP_ACCOUNT_FLAG)
	OS.set_environment(PanelScript.TRIP_ACCOUNT_FLAG, "1")
	_panel = PanelDouble.new()
	add_child(_panel)


func after_each() -> void:
	_panel.free()
	OS.set_environment(PanelScript.TRIP_ACCOUNT_FLAG, _previous_trip_flag)


func _history_text() -> String:
	var scroll: ScrollContainer = _panel.get_child(2)
	var label: Label = scroll.get_child(0)
	return label.text


func _emit_trade(actor: StringName, seq: int) -> void:
	TradeDesk.trade_executed.emit(
		actor, &"PT-03", &"GD-001", MarketPricer.SIDE_BUY, 1, 100, seq
	)


func test_history_only_keeps_configured_actor_and_latest_ten() -> void:
	_emit_trade(ACTOR, 100)
	_emit_trade(&"", 101)
	assert_eq(_history_text(), "", "未設定玩家時不應記錄")
	_panel.call("configure", ACTOR)
	for seq in range(1, 12):
		_emit_trade(ACTOR, seq)
	for seq in range(200, 212):
		_emit_trade(OTHER_ACTOR, seq)
	var text := _history_text()
	assert_eq(text.split("\n").size(), 10)
	assert_false(text.contains("seq=1　"), "最舊玩家成交應被移除")
	assert_string_contains(text, "seq=2　")
	assert_string_contains(text, "seq=11　")
	assert_false(text.contains("ACT-TRADER"), "散商成交不應佔用玩家紀錄")
	assert_false(text.contains("seq=100　"), "設定之前的成交不應補記")


func test_changing_actor_clears_previous_history() -> void:
	_panel.call("configure", ACTOR)
	_emit_trade(ACTOR, 1)
	_panel.call("configure", OTHER_ACTOR)
	assert_eq(_history_text(), "")
	_emit_trade(ACTOR, 2)
	_emit_trade(OTHER_ACTOR, 3)
	assert_false(_history_text().contains("seq=2　"))
	assert_string_contains(_history_text(), "seq=3　")
	_panel.call("configure", &"")
	_emit_trade(OTHER_ACTOR, 4)
	assert_eq(_history_text(), "")


func test_weekly_wage_zero_crew_is_not_disabled() -> void:
	assert_eq(
		PanelScript.format_weekly_wage(0, 70),
		FormatTael.format_tael(0) + "／週"
	)
	assert_eq(PanelScript.format_weekly_wage(0, 0), "船員工資未啟用")
	assert_eq(PanelScript.format_weekly_wage(null, 70), "缺口：船員工資資料未提供")


func test_ship_text_uses_public_params_and_keeps_trip_gaps() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	var text: String = _panel.call("_ship_text", &"SHIP:0001", {
		"type": &"SH-01", "crew": 0,
	})
	assert_string_contains(text, "船員 0／20")
	assert_string_contains(text, FormatTael.format_tael(0) + "／週")
	assert_false(text.contains("船員工資未啟用"))
	assert_string_contains(text, "買入、賣出、差額、日數缺口")
	assert_string_contains(text, "期間工資缺口")


# 17-107／最新 Owner 定義：以面板替身注入觀測日，不存取或推進真實時鐘。
func _clock_to_day(day: int) -> void:
	if not Params.is_loaded():
		assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	_panel.current_day = day


func _record(
		ship_id: StringName, port: StringName, good: StringName, side: int,
		qty: int, total: int, day: Variant, before: Variant, after: Variant,
		wage: Variant = 70
) -> bool:
	if typeof(day) == TYPE_INT and day >= 0:
		_clock_to_day(day)
	return _panel.call("_record_trip", ship_id, {
		"port": port, "good": good, "side_id": side, "qty": qty, "total": total,
	}, day, before, after, wage)


func _trip_text(ship_id: StringName = &"SHIP-A") -> String:
	return _panel.call("trip_text", ship_id)


func test_partial_multi_good_trip_totals_close_only_when_empty_in_other_port() -> void:
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		2, 100, 5, {}, {&"GD-001": 2}))
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 60, 6, {"GD-001": 2}, {"GD-001": 3}))
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-002", MarketPricer.SIDE_BUY,
		1, 40, 6, {"GD-001": 3}, {"GD-001": 3, "GD-002": 1}))
	assert_true(_record(&"SHIP-A", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		2, 160, 8, {"GD-001": 3, "GD-002": 1}, {"GD-001": 1, "GD-002": 1}))
	assert_string_contains(_trip_text(), "進行中")
	assert_true(_record(&"SHIP-A", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		1, 90, 8, {"GD-001": 1, "GD-002": 1}, {"GD-002": 1}))
	assert_string_contains(_trip_text(), "進行中")
	assert_true(_record(&"SHIP-A", &"PT-01", &"GD-002", MarketPricer.SIDE_SELL,
		1, 70, 8, {"GD-002": 1}, {"GD-002": 0}))
	var text := _trip_text()
	assert_string_contains(text, "已在別港賣完")
	assert_string_contains(text, "買入 " + FormatTael.format_tael(200))
	assert_string_contains(text, "賣出 " + FormatTael.format_tael(320))
	assert_string_contains(text, "差額 " + FormatTael.format_tael(120))
	assert_string_contains(text, "經過 3 日")
	assert_string_contains(text, "期間工資（估算）210/7 li")
	assert_true(_record(&"SHIP-A", &"PT-01", &"GD-001", MarketPricer.SIDE_BUY,
		1, 50, 9, {}, {"GD-001": 1}))
	assert_string_contains(_trip_text(), "買入 " + FormatTael.format_tael(50))
	assert_string_contains(_trip_text(), "賣出 " + FormatTael.format_tael(0))


func test_same_port_empty_cargo_does_not_close_trip_and_ships_are_separate() -> void:
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}))
	assert_true(_record(&"SHIP-B", &"PT-03", &"GD-002", MarketPricer.SIDE_BUY,
		1, 20, 1, {}, {"GD-002": 1}))
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_SELL,
		1, 120, 2, {"GD-001": 1}, {}))
	assert_string_contains(_trip_text(), "進行中")
	assert_string_contains(_trip_text(&"SHIP-B"), "買入 " + FormatTael.format_tael(20))
	assert_string_contains(_trip_text(&"SHIP-B"), "賣出 " + FormatTael.format_tael(0))


func test_existing_cargo_or_unobserved_transfer_keeps_gap_without_recovery() -> void:
	assert_false(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {"GD-002": 1}, {"GD-001": 1, "GD-002": 1}))
	assert_string_contains(_trip_text(), "缺少空貨艙起始")
	assert_false(_record(&"SHIP-A", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		1, 120, 2, {"GD-001": 1, "GD-002": 1}, {"GD-002": 1}))
	assert_string_contains(_trip_text(), "缺口")
	assert_true(_record(&"SHIP-B", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}))
	assert_false(_record(&"SHIP-B", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		1, 120, 2, {"GD-001": 1, "GD-002": 1}, {"GD-002": 1}))
	assert_string_contains(_trip_text(&"SHIP-B"), "未觀測變動")


func test_invalid_snapshots_and_days_collect_gaps() -> void:
	assert_false(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, null, {}, {"GD-001": 1.5}))
	assert_string_contains(_trip_text(), "日數資料缺口")
	assert_string_contains(_trip_text(), "完整整數貨艙快照缺口")
	assert_true(_record(&"SHIP-B", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 5, {}, {"GD-001": 1}))
	assert_false(_record(&"SHIP-B", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		1, 120, 4, {"GD-001": 1}, {}))
	assert_string_contains(_trip_text(&"SHIP-B"), "日數倒退")


func test_fractional_wages_are_exact_and_missing_or_changed_wage_stays_gap() -> void:
	assert_eq(PanelScript.format_trip_wage(1, 1), "期間工資（估算）1/7 li")
	assert_eq(PanelScript.format_trip_wage(0, 1), "期間工資（估算）0 li")
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}, null))
	assert_string_contains(_trip_text(), "期間工資缺口")
	assert_true(_record(&"SHIP-B", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}, 70))
	assert_true(_record(&"SHIP-B", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		1, 120, 2, {"GD-001": 1}, {}, 80))
	assert_string_contains(_trip_text(&"SHIP-B"), "期間工資缺口")


func test_ui_callback_uses_public_container_ship_not_selection_and_rejects_duplicates() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)
	var hold: Dictionary = GoodsLedger.make_hold("SHIP-A", String(ACTOR))
	assert_eq(GoodsLedger.ensure_hold_registered(hold, &"PT-03"), 0)
	var container: StringName = GoodsLedger.container_id(
		StringName(GoodsLedger.KIND_HOLD), "SHIP-A")
	_panel.call("configure", ACTOR)
	_clock_to_day(1)
	_emit_trade(ACTOR, 1)
	OS.set_environment(PanelScript.TRIP_ACCOUNT_FLAG, "0")
	assert_false(_panel.call("record_ui_trade", 1, &"SHIP-A", container,
		1, {}, {"GD-001": 1}, 70))
	assert_string_contains(_trip_text(), "日數缺口")
	OS.set_environment(PanelScript.TRIP_ACCOUNT_FLAG, "1")
	assert_false(_panel.call("record_ui_trade", 1, &"SHIP-B", container,
		1, {}, {"GD-001": 1}, 70))
	assert_string_contains(_history_text(), "船隻歸屬缺口")
	_emit_trade(ACTOR, 2)
	assert_true(_panel.call("record_ui_trade", 2, &"SHIP-A", container,
		1, {}, {"GD-001": 1}, 70))
	assert_string_contains(_history_text(), "船 SHIP-A")
	assert_false(_panel.call("record_ui_trade", 2, &"SHIP-A", container,
		1, {}, {"GD-001": 1}, 70))
	assert_string_contains(_trip_text(), "買入 " + FormatTael.format_tael(100))
	_panel.call("configure", OTHER_ACTOR)
	assert_string_contains(_trip_text(), "日數缺口")


func test_ui_does_not_attribute_a_different_ship_or_unknown_container() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)
	var hold: Dictionary = GoodsLedger.make_hold("SHIP-A", String(ACTOR))
	assert_eq(GoodsLedger.ensure_hold_registered(hold, &"PT-03"), 0)
	var container: StringName = GoodsLedger.container_id(
		StringName(GoodsLedger.KIND_HOLD), "SHIP-A")
	var ui: Control = load("res://ui/debug_main.gd").new()
	ui.set("_selected_ship", &"SHIP-A")
	assert_eq(ui.call("_trip_ship_for_container", container), &"SHIP-A")
	ui.set("_selected_ship", &"SHIP-B")
	assert_eq(ui.call("_trip_ship_for_container", container), &"")
	assert_eq(ui.call("_trip_ship_for_container", &"missing"), &"")
	ui.free()


func test_cargo_snapshot_reads_registered_container_contents() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	assert_eq(GoodCatalog.load_and_validate().size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)
	var market: Dictionary = GoodsLedger.make_market("PT-03")
	var seq: int = GoodsLedger.transfer(
		GoodsLedger.make_external(), market, &"GD-001", 1,
		GoodsLedger.REASON_GENESIS, &"TEST"
	)
	assert_gt(seq, 0)
	var container: StringName = GoodsLedger.container_id(
		StringName(GoodsLedger.KIND_MARKET), "PT-03")
	assert_eq(_panel.call("capture_ui_cargo", container), {"GD-001": 1})


func test_unattributed_event_keeps_gap_and_later_event_invalidates_active_trip() -> void:
	_panel.call("configure", ACTOR)
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}))
	_emit_trade(ACTOR, 1)
	assert_string_contains(_trip_text(), "尚有成交未由介面確認")
	_emit_trade(ACTOR, 2)
	_panel.call("record_ui_trade", 2, &"", &"", 2, null, null, null)
	assert_string_contains(_trip_text(), "缺口")


func test_active_trip_days_and_estimate_follow_public_clock_without_new_trades() -> void:
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 5, {}, {"GD-001": 1}))
	assert_string_contains(_trip_text(), "經過 0 日")
	_clock_to_day(8)
	assert_string_contains(_trip_text(), "經過 3 日")
	assert_string_contains(_trip_text(), "期間工資（估算）210/7 li")
	_clock_to_day(10)
	assert_string_contains(_trip_text(), "經過 5 日")
	_clock_to_day(9)
	assert_string_contains(_trip_text(), "目前公開日數倒退")
	assert_string_contains(_trip_text(), "期間工資缺口")
	_clock_to_day(12)
	assert_string_contains(_trip_text(), "目前公開日數倒退")


func test_active_trip_unloaded_clock_is_gap_not_zero_day() -> void:
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 0, {}, {"GD-001": 1}))
	# 17-107／最新 Owner 定義：null 代表無法取得可靠日期，不以零值代替。
	_panel.current_day = null
	assert_string_contains(_trip_text(), "目前公開日數無法可靠取得")
	assert_false(_trip_text().contains("經過 0 日"))
	assert_string_contains(_trip_text(), "期間工資缺口")


func test_completed_trip_days_and_estimate_stay_frozen_when_clock_changes() -> void:
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 5, {}, {"GD-001": 1}))
	assert_true(_record(&"SHIP-A", &"PT-01", &"GD-001", MarketPricer.SIDE_SELL,
		1, 120, 8, {"GD-001": 1}, {}))
	var finished := _trip_text()
	assert_string_contains(finished, "經過 3 日")
	_clock_to_day(20)
	assert_eq(_trip_text(), finished)
	_clock_to_day(0)
	assert_eq(_trip_text(), finished)
	_panel.current_day = null
	assert_eq(_trip_text(), finished)


func test_zero_wage_parameter_is_disabled_but_zero_crew_weekly_total_is_not() -> void:
	assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	var prm := String(ShipRegistry.PRM_CREW_WAGE_WK)
	var previous: Variant = Params._values[prm]
	Params._values[prm] = 0
	assert_true(_record(&"SHIP-A", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}, 0))
	assert_string_contains(_trip_text(), "期間工資：船員工資未啟用")
	Params._values[prm] = 70
	assert_true(_record(&"SHIP-B", &"PT-03", &"GD-001", MarketPricer.SIDE_BUY,
		1, 100, 1, {}, {"GD-001": 1}, 0))
	assert_string_contains(_trip_text(&"SHIP-B"), "期間工資（估算）0 li")
	assert_false(_trip_text(&"SHIP-B").contains("船員工資未啟用"))
	Params._values[prm] = previous
