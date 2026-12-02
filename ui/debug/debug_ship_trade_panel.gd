extends VBoxContainer
## 17-107：唯讀船員資訊及成交紀錄。

const HISTORY_LIMIT := 10

var _actor: StringName = &""
var _ship_label: Label
var _history_label: Label
var _history: Array[Dictionary] = []


func _ready() -> void:
	_ship_label = Label.new()
	_ship_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_ship_label)

	var title := Label.new()
	title.text = "最近成交紀錄（玩家）"
	add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroll)
	_history_label = Label.new()
	scroll.add_child(_history_label)
	TradeDesk.trade_executed.connect(_on_trade_executed)
	_render_history()


func configure(actor: StringName) -> void:
	if _actor != actor:
		_history.clear()
		_render_history()
	_actor = actor
	refresh()


func refresh() -> void:
	if _ship_label == null:
		return
	var lines := PackedStringArray()
	if not ShipRegistry.is_loaded():
		_ship_label.text = "船隻資料缺口：尚未載入"
		return
	var ids: Array = ShipRegistry.ship_ids(_actor)
	ids.sort()
	for id in ids:
		var info: Dictionary = ShipRegistry.ship_info(StringName(id))
		lines.append(_ship_text(id, info))
	_ship_label.text = "\n".join(lines)


func _ship_text(id: Variant, info: Dictionary) -> String:
	var crew_text := "缺口"
	var cap_text := "缺口"
	var wage_text := "缺口：船員工資資料未提供"
	var crew: Variant = info.get("crew")
	if typeof(crew) == TYPE_INT:
		crew_text = str(crew)

	# PRM-SYS13-CREW：公開參數表提供各船型滿編。
	if Params.is_loaded() and Params.has_prm(StringName(ShipRegistry.PRM_CREW)):
		var caps: Variant = Params.get_value(StringName(ShipRegistry.PRM_CREW))
		if typeof(caps) == TYPE_DICTIONARY and info.has("type"):
			var ship_type := String(info["type"])
			if caps.has(ship_type) and typeof(caps[ship_type]) == TYPE_INT:
				cap_text = str(caps[ship_type])

	# PRM-SYS13-CREW_WAGE_WK：每位船員每週工資。
	if Params.is_loaded() and Params.has_prm(StringName(ShipRegistry.PRM_CREW_WAGE_WK)):
		var wage: Variant = Params.get_value(StringName(ShipRegistry.PRM_CREW_WAGE_WK))
		wage_text = format_weekly_wage(crew, wage)

	var trip_wage_text := "期間工資缺口"
	if wage_text == "船員工資未啟用":
		trip_wage_text += "（目前船員工資未啟用）"
	return (
		"船 %s 船員 %s／%s　%s\n"
		+ "本趟帳：買入、賣出、差額、日數缺口；%s"
	) % [str(id), crew_text, cap_text, wage_text, trip_wage_text]


static func format_weekly_wage(crew: Variant, wage: Variant) -> String:
	if typeof(wage) != TYPE_INT:
		return "缺口：船員工資資料未提供"
	if wage == 0:
		return "船員工資未啟用"
	if typeof(crew) != TYPE_INT:
		return "缺口：船員工資資料未提供"
	# FRM-SYS13-07：每日累計 crew × 每人週薪；整船週薪同為兩者乘積。
	return FormatTael.format_tael(crew * wage) + "／週"


func _on_trade_executed(
		actor_id: StringName, port_id: StringName, good_id: StringName,
		side: int, qty: int, total_li: int, seq: int
) -> void:
	if _actor == &"" or actor_id != _actor:
		return
	var side_text := "缺口：交易方向未知"
	if side == MarketPricer.SIDE_BUY:
		side_text = "買入"
	elif side == MarketPricer.SIDE_SELL:
		side_text = "賣出"
	_history.append({
		"actor": actor_id, "port": port_id, "good": good_id,
		"side": side_text, "qty": qty, "total": total_li, "seq": seq,
	})
	_history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["seq"] > b["seq"])
	if _history.size() > HISTORY_LIMIT:
		_history.pop_back()
	_render_history()


func _render_history() -> void:
	if _history_label == null:
		return
	var lines := PackedStringArray()
	for trade in _history:
		lines.append("seq=%s　%s　%s　%s　%s × %s　%s　船隻歸屬缺口" % [
			str(trade["seq"]), str(trade["actor"]), str(trade["port"]),
			trade["side"], str(trade["good"]), str(trade["qty"]),
			FormatTael.format_tael(trade["total"]),
		])
	_history_label.text = "\n".join(lines)
