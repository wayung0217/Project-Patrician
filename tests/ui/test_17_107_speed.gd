extends GutTest
## 17-107 / D-155 ⑧: speed controls without running a simulation day.


class FakeSpeedUI extends "res://ui/debug_main.gd":
	var day_calls: int = 0
	var messages: Array[String] = []
	var now_msec: int = 0
	var day_duration_msec: int = 0

	func _tick_day() -> Array:
		day_calls += 1
		now_msec += day_duration_msec
		return []

	func _debug_time_msec() -> int:
		return now_msec

	func _refresh_market() -> void:
		pass

	func _refresh_player() -> void:
		pass

	func _append_msg(text: String) -> void:
		messages.append(text)


var _ui: FakeSpeedUI
var _was_paused: bool


func before_all() -> void:
	assert_eq(Params.load_and_validate("res://tests/fixtures/params_all_keys.json").size(), 0)
	assert_eq(CashLedger.load_and_validate().size(), 0)


func before_each() -> void:
	_was_paused = Clock.is_paused
	Clock.set_paused(false)
	_ui = FakeSpeedUI.new()
	_ui._day_label = Label.new()
	_ui._cash_label = Label.new()
	_ui._port_label = Label.new()
	_ui._ship_trade_panel = preload("res://ui/debug/debug_ship_trade_panel.gd").new()
	_ui.add_child(_ui._day_label)
	_ui.add_child(_ui._cash_label)
	_ui.add_child(_ui._port_label)
	_ui.add_child(_ui._ship_trade_panel)
	_ui._booted = true


func after_each() -> void:
	_ui.free()
	Clock.set_paused(_was_paused)


func test_speed_selection_updates_interval_and_display() -> void:
	var cases := [
		["_on_normal_speed", 12000, "正常"],
		["_on_fast_speed", 4000, "快"],
		["_on_fastest_speed", 2000, "最快"],
	]
	for test_case in cases:
		_ui.call(test_case[0])
		assert_eq(_ui._speed_day_msec, test_case[1])
		assert_true(_ui._continuous)
		assert_false(Clock.is_paused)
		assert_true(_ui._day_label.text.contains("速度＝" + test_case[2]))


func test_pause_stops_day_scheduling_until_speed_selected() -> void:
	_ui._on_fast_speed()
	_ui._on_pause()
	_ui.now_msec += _ui._speed_day_msec
	_ui._process(0.0)
	assert_true(Clock.is_paused)
	assert_false(_ui._continuous)
	assert_eq(_ui.day_calls, 0)
	assert_true(_ui._day_label.text.contains("速度＝暫停"))

	_ui._on_fastest_speed()
	assert_false(Clock.is_paused)
	assert_true(_ui._continuous)
	assert_true(_ui._day_label.text.contains("速度＝最快"))


func test_overrun_does_not_run_multiple_days_in_one_process() -> void:
	_ui._on_fastest_speed()
	_ui.now_msec += _ui._speed_day_msec
	_ui.day_duration_msec = _ui._speed_day_msec + 1
	_ui._process(0.0)
	assert_eq(_ui.day_calls, 1)
	assert_true("本日運算 2.00 秒，超過檔位" in _ui.messages)
	_ui._process(0.0)
	assert_eq(_ui.day_calls, 2)


func test_default_ui_has_speed_controls_and_ship_panel() -> void:
	var ui := FakeSpeedUI.new()
	ui._build_ui()
	var labels: Array[String] = []
	for button in ui.find_children("*", "Button", true, false):
		labels.append(button.text)
	for expected in ["暫停", "前進一日", "正常", "快", "最快"]:
		assert_true(expected in labels)
	assert_false("連續" in labels)
	assert_false("停止連續" in labels)
	assert_not_null(ui._ship_trade_panel)
	ui.free()
