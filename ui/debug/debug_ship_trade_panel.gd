extends VBoxContainer
## 17-107：唯讀船員資訊及成交紀錄。

const HISTORY_LIMIT := 10
const TRIP_ACCOUNT_FLAG := "EX_17_107_UI_TRIP_ACCOUNT"
# 17-107／最新 Owner 定義：工資估算除以七；僅供介面顯示的命名參數表。
const TRIP_DISPLAY_PARAMS := {"days_per_week": 7}

var _actor: StringName = &""
var _ship_label: Label
var _history_label: Label
var _history: Array[Dictionary] = []
var _pending_trade: Dictionary = {}
var _trips: Dictionary = {}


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
		_pending_trade.clear()
		_trips.clear()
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

	var account_text := trip_text(StringName(id))
	if not _trips.has(StringName(id)) and wage_text == "船員工資未啟用":
		account_text += "（目前船員工資未啟用）"
	return (
		"船 %s 船員 %s／%s　%s\n"
		+ "%s"
	) % [str(id), crew_text, cap_text, wage_text, account_text]


func trip_text(ship_id: StringName) -> String:
	# 17-107／最新 Owner 定義：未完整觀測、未歸屬成交皆明示缺口，不推定選中船。
	if not _trips.has(ship_id):
		return "本趟帳：買入、賣出、差額、日數缺口；期間工資缺口"
	var trip: Dictionary = _trips[ship_id]
	if not trip["complete"] and not _pending_trade.is_empty():
		return "本趟帳缺口：尚有成交未由介面確認船隻；期間工資缺口"
	if not String(trip["gap"]).is_empty():
		return "本趟帳缺口：%s；期間工資缺口" % trip["gap"]
	# Owner 17-107 明確公式：差額＝賣出總額－買入總額。
	var difference: int = trip["sell"] - trip["buy"]
	var end_day: Variant = trip["day"]
	var day_gap := ""
	if not trip["complete"]:
		end_day = _current_clock_day()
		# 17-107／最新 Owner 定義：不採用未載入 Clock 的零值，也不掩蓋時間倒退。
		if typeof(end_day) != TYPE_INT:
			day_gap = "目前公開日數無法可靠取得"
		elif end_day < trip["display_day"]:
			trip["day_gap"] = "目前公開日數倒退"
		else:
			trip["display_day"] = end_day
		if not String(trip["day_gap"]).is_empty():
			day_gap = trip["day_gap"]
	var days: Variant = null
	var day_text := "經過日數缺口：%s" % day_gap
	if day_gap.is_empty():
		# Owner 17-107 明確公式：日數＝目前公開日／完成日－第一筆買入日。
		days = end_day - trip["start_day"]
		day_text = "經過 %s 日" % str(days)
	var wage_text := "期間工資缺口：整船週薪未提供或期間變動"
	if trip["wage_disabled"]:
		wage_text = "期間工資：船員工資未啟用"
	elif days == null:
		wage_text = "期間工資缺口：日數無法可靠取得"
	elif not trip["wage_gap"]:
		wage_text = format_trip_wage(trip["weekly_wage"], days)
	var state := "進行中"
	if trip["complete"]:
		state = "已在別港賣完"
	return "本趟帳（%s）：買入 %s；賣出 %s；差額 %s；%s；%s" % [
		state, FormatTael.format_tael(trip["buy"]), FormatTael.format_tael(trip["sell"]),
		FormatTael.format_tael(difference), day_text, wage_text,
	]


func _current_clock_day() -> Variant:
	# 17-107／最新 Owner 定義：只讀公開 Clock.day；未載入不能把其零值當作觀測日。
	if not Clock.is_loaded():
		return null
	return Clock.day


static func format_trip_wage(weekly_wage_li: int, days: int) -> String:
	# Owner 17-107 明確公式：整船週薪 × 日數 ÷ 7；分數保持精確，未指定捨入。
	var numerator: int = weekly_wage_li * days
	# PRM：17-107 介面命名參數表，不更改模擬週期。
	var denominator: int = TRIP_DISPLAY_PARAMS["days_per_week"]
	if numerator == 0:
		return "期間工資（估算）0 li"
	return "期間工資（估算）%s/%s li" % [str(numerator), str(denominator)]


func capture_ui_cargo(container_id: StringName) -> Variant:
	## 17-107／最新 Owner 定義：主介面在同一筆 execute 前後各呼叫一次，缺資料回傳 null。
	# 17-107／最新 Owner 定義：完整快照須有貨品目錄及已登錄容器，不能用空字典代替失敗。
	if (not GoodCatalog.is_loaded() or not GoodsLedger.is_loaded()
			or not GoodsLedger.is_container_registered(container_id)):
		return null
	var container: Dictionary = GoodsLedger.container_dict(container_id)
	if container.is_empty():
		return null
	var cargo: Dictionary = {}
	var used: int = 0
	var ids: Array = GoodCatalog.all_ids()
	ids.sort()
	for id in ids:
		var quantity: int = GoodsLedger.get_qty(container, StringName(id))
		# 17-107／最新 Owner 定義：負量資料拒絕，不修正。
		if quantity < 0:
			return null
		if quantity > 0:
			cargo[String(id)] = quantity
		# 17-107／最新 Owner 定義：以各貨量總和核對公開容器佔用量，確認完整快照。
		used += quantity
	# 17-107／最新 Owner 定義：目錄外貨物或不完整貨艙快照不能記帳。
	if used != GoodsLedger.container_used(container):
		return null
	return cargo


func record_ui_trade(
		seq: int, actual_ship_id: StringName, container_id: StringName,
		day: Variant, cargo_before: Variant, cargo_after: Variant,
		weekly_wage_li: Variant
) -> bool:
	## 17-107／最新 Owner 定義：execute 成功且 flush_signals 後由 UI 呼叫。
	## 船 id 必須由本次實際容器公開查詢取得，不能傳 _selected_ship。
	## 前後快照由 capture_ui_cargo 取得（含所有貨品，不只是所選貨品）。
	## day 須為同一時間軸的整數日；週薪須為整船 li。缺資料可傳 null，不可補值。
	# 17-107／最新 Owner 定義：新記帳只在旗標開啟時進入；旗標關閉不改原成交或顯示。
	if OS.get_environment(TRIP_ACCOUNT_FLAG) != "1":
		return false
	# 17-107／最新 Owner 定義：不接受未觀測成交或重複 callback。
	if _pending_trade.is_empty() or _pending_trade["seq"] != seq:
		return false
	var trade := _pending_trade
	_pending_trade = {}
	# 17-107／最新 Owner 定義：用公開容器資料驗證船、擁有人、港口，不解析容器 id。
	if (actual_ship_id == &"" or not GoodsLedger.is_loaded()
			or not GoodsLedger.is_container_registered(container_id)):
		_invalidate_trips("成交容器或船隻無法確認")
		refresh()
		return false
	if (GoodsLedger.get_container_kind(container_id) != StringName(GoodsLedger.KIND_HOLD)
			or GoodsLedger.get_container_ship_id(container_id) != actual_ship_id
			or GoodsLedger.get_container_owner_id(container_id) != _actor
			or GoodsLedger.get_container_port_id(container_id) != trade["port"]):
		_invalidate_trips("成交不是可確認的本船貨艙（可能為倉庫）")
		refresh()
		return false
	trade["ship"] = actual_ship_id
	var accepted := _record_trip(actual_ship_id, trade, day, cargo_before, cargo_after, weekly_wage_li)
	_render_history()
	refresh()
	return accepted


func _cargo_snapshot(value: Variant) -> Variant:
	# 17-107／最新 Owner 定義：拒絕非整數、負量、空 id 或混用同一 id；零量可省略。
	if typeof(value) != TYPE_DICTIONARY:
		return null
	var normalized: Dictionary = {}
	var seen: Dictionary = {}
	var ids: Array = value.keys()
	for id in ids:
		if typeof(id) != TYPE_STRING and typeof(id) != TYPE_STRING_NAME:
			return null
	ids.sort()
	for id in ids:
		var key := String(id)
		var quantity: Variant = value[id]
		if key.is_empty() or seen.has(key) or typeof(quantity) != TYPE_INT:
			return null
		if quantity < 0:
			return null
		seen[key] = true
		if quantity > 0:
			normalized[key] = quantity
	return normalized


func _record_trip(
		ship_id: StringName, trade: Dictionary, day: Variant,
		cargo_before: Variant, cargo_after: Variant, weekly_wage_li: Variant
) -> bool:
	# 17-107／最新 Owner 定義：純介面記憶體觀測；不讀其他港、交易帳本或寫入模擬。
	var before: Variant = _cargo_snapshot(cargo_before)
	var after: Variant = _cargo_snapshot(cargo_after)
	var errors := PackedStringArray()
	# 17-107／最新 Owner 定義：收集本次所有可驗證缺口。
	if typeof(day) != TYPE_INT:
		errors.append("日數資料缺口")
	elif day < 0:
		errors.append("日數為負")
	if before == null or after == null:
		errors.append("完整整數貨艙快照缺口")
	if (String(trade["good"]).is_empty() or trade["qty"] <= 0 or trade["total"] < 0
			or (trade["side_id"] != MarketPricer.SIDE_BUY
			and trade["side_id"] != MarketPricer.SIDE_SELL)):
		errors.append("成交數量、金額或方向無效")
	if errors.is_empty():
		var expected: Dictionary = before.duplicate(true)
		var good := String(trade["good"])
		var quantity: int = expected.get(good, 0)
		# 17-107／最新 Owner 定義：以買入加量、賣出減量核對本筆成交的貨艙變化。
		if trade["side_id"] == MarketPricer.SIDE_BUY:
			quantity += trade["qty"]
		else:
			quantity -= trade["qty"]
		# 17-107／最新 Owner 定義：完整快照須與成交逐貨一致，不能混入其他轉移。
		if quantity < 0:
			errors.append("賣出量超過已觀測貨艙")
		elif quantity == 0:
			expected.erase(good)
		else:
			expected[good] = quantity
		if expected != after:
			errors.append("貨艙變化與本筆成交不符")
	var has_active: bool = _trips.has(ship_id) and not _trips[ship_id]["complete"]
	if errors.is_empty() and has_active:
		var existing: Dictionary = _trips[ship_id]
		# 17-107／最新 Owner 定義：保留已有缺口，禁止靠後續買賣補造前段成本。
		if not String(existing["gap"]).is_empty():
			errors.append(existing["gap"])
		else:
			if before != existing["cargo"]:
				errors.append("貨艙存在未觀測變動")
			if day < existing["display_day"] or not String(existing["day_gap"]).is_empty():
				errors.append("日數倒退")
	if errors.is_empty() and not has_active:
		# 17-107／最新 Owner 定義：既有貨物成本不明；不能從賣出或非空貨艙補開趟。
		if trade["side_id"] != MarketPricer.SIDE_BUY or not before.is_empty():
			errors.append("缺少空貨艙起始的第一筆買入")
	if not errors.is_empty():
		_trips[ship_id] = {"complete": false, "gap": "；".join(errors)}
		return false
	var wage_parameter: Variant = null
	# PRM-SYS13-CREW_WAGE_WK：零參數表示未啟用，不能由零船員的整船週薪推定。
	if Params.is_loaded() and Params.has_prm(StringName(ShipRegistry.PRM_CREW_WAGE_WK)):
		wage_parameter = Params.get_value(StringName(ShipRegistry.PRM_CREW_WAGE_WK))
	var wage_disabled: bool = typeof(wage_parameter) == TYPE_INT and wage_parameter == 0
	if not has_active:
		_trips[ship_id] = {
			"start_day": day, "start_port": trade["port"], "day": day,
			"display_day": day, "day_gap": "", "wage_disabled": wage_disabled,
			"buy": 0, "sell": 0, "cargo": {}, "complete": false, "gap": "",
			"weekly_wage": weekly_wage_li, "wage_gap": false,
		}
	var trip: Dictionary = _trips[ship_id]
	if typeof(wage_parameter) != TYPE_INT or wage_disabled != trip["wage_disabled"]:
		trip["wage_gap"] = true
	if wage_disabled != trip["wage_disabled"]:
		trip["wage_disabled"] = false
	if typeof(weekly_wage_li) != TYPE_INT:
		trip["wage_gap"] = true
	elif weekly_wage_li < 0 or weekly_wage_li != trip["weekly_wage"]:
		trip["wage_gap"] = true
	# Owner 17-107 明確定義：分批、多貨成交金額各自累加買入／賣出總額。
	if trade["side_id"] == MarketPricer.SIDE_BUY:
		trip["buy"] += trade["total"]
	else:
		trip["sell"] += trade["total"]
	trip["day"] = day
	trip["display_day"] = day
	trip["cargo"] = after.duplicate(true)
	trip["complete"] = (trade["side_id"] == MarketPricer.SIDE_SELL
		and trade["port"] != trip["start_port"] and after.is_empty())
	return true


func _invalidate_trips(reason: String) -> void:
	# 17-107／最新 Owner 定義：未知歸屬可能影響任何未結束帳，採保守缺口，不污染已結束帳。
	var ids: Array = _trips.keys()
	ids.sort()
	for id in ids:
		if not _trips[id]["complete"]:
			_trips[id]["gap"] = reason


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
	# 17-107／最新 Owner 定義：前筆沒有 UI callback，不能保證未結束帳的完整性。
	if not _pending_trade.is_empty():
		_invalidate_trips("有成交未由介面確認船隻")
	var side_text := "缺口：交易方向未知"
	if side == MarketPricer.SIDE_BUY:
		side_text = "買入"
	elif side == MarketPricer.SIDE_SELL:
		side_text = "賣出"
	var trade := {
		"actor": actor_id, "port": port_id, "good": good_id,
		"side": side_text, "side_id": side, "qty": qty, "total": total_li, "seq": seq,
	}
	_history.append(trade)
	_pending_trade = trade
	_history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["seq"] > b["seq"])
	if _history.size() > HISTORY_LIMIT:
		_history.pop_back()
	_render_history()


func _render_history() -> void:
	if _history_label == null:
		return
	var lines := PackedStringArray()
	for trade in _history:
		var ship_text := "船隻歸屬缺口"
		if trade.has("ship"):
			ship_text = "船 %s" % trade["ship"]
		lines.append("seq=%s　%s　%s　%s　%s × %s　%s　%s" % [
			str(trade["seq"]), str(trade["actor"]), str(trade["port"]),
			trade["side"], str(trade["good"]), str(trade["qty"]),
			FormatTael.format_tael(trade["total"]),
			ship_text,
		])
	_history_label.text = "\n".join(lines)
