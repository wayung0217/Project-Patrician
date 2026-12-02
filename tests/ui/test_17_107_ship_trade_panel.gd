extends GutTest

const PanelScript := preload("res://ui/debug/debug_ship_trade_panel.gd")
const ACTOR := &"ACT-PLAYER"
const OTHER_ACTOR := &"ACT-TRADER"
const PARAMS_FIXTURE := "res://tests/fixtures/params_all_keys.json"

var _panel: VBoxContainer


func before_each() -> void:
	_panel = PanelScript.new()
	add_child(_panel)


func after_each() -> void:
	_panel.free()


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
