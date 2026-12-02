extends GutTest

const ACTOR := &"ACT-PLAYER"
const PORT_ID := "PT-01"
const GOOD_ID := &"GD-001"
const CURVE_FIXTURE := "res://tests/fixtures/price_curve.tres"

var _cash_listener: Callable


func before_each() -> void:
	_cash_listener = Callable()


func after_each() -> void:
	if _cash_listener.is_valid() and CashLedger.cash_changed.is_connected(_cash_listener):
		CashLedger.cash_changed.disconnect(_cash_listener)
	_cash_listener = Callable()


func test_TD_02_failed_market_transfer_preserves_cash_and_goods() -> void:
	_boot_ledgers()
	var market: Dictionary = GoodsLedger.make_market(PORT_ID)
	assert_gt(
		GoodsLedger.transfer(
			GoodsLedger.make_external(),
			market,
			GOOD_ID,
			1,
			GoodsLedger.REASON_GENESIS,
			&"TEST"
		),
		0
	)
	var quote: Dictionary = MarketPricer.quote(
		StringName(PORT_ID), GOOD_ID, MarketPricer.SIDE_BUY, 1
	)
	assert_false(quote.has(MarketPricer.KEY_ERROR), str(quote))
	var price: int = quote[MarketPricer.KEY_TOTAL_LI]
	var balance_before: int = CashLedger.balance(ACTOR)
	if balance_before < price:
		var delta: int = price - balance_before
		assert_eq(
			CashLedger.post(
				[
					CashLedger.make_entry(CashLedger.ID_SOURCE, 0 - delta),
					CashLedger.make_entry(ACTOR, delta),
				],
				&"TEST_TOP_UP",
				BuildingEconomy.REQUESTER_SYS08
			),
			OK
		)
	balance_before = CashLedger.balance(ACTOR)
	var sink_before: int = CashLedger.balance(CashLedger.ID_SINK)
	var market_qty_before: int = GoodsLedger.get_qty(market, GOOD_ID)
	var goods_total_before: int = GoodsLedger.total(GOOD_ID)

	var interference_seq: Array = []
	_cash_listener = func(
		account_id: StringName, _new_balance: int, delta_li: int, _reason: StringName
	) -> void:
		if account_id != ACTOR or delta_li >= 0:
			return
		interference_seq.append(
			GoodsLedger.transfer(
				market,
				GoodsLedger.make_external(),
				GOOD_ID,
				1,
				GoodsLedger.REASON_CONSTRUCT_USE,
				BuildingEconomy.REQUESTER_SYS08
			)
		)
	CashLedger.cash_changed.connect(_cash_listener)
	var locked: Dictionary = {}
	var missing: Dictionary = BuildingEconomy._acquire_materials_into(
		ACTOR, PORT_ID, {String(GOOD_ID): 1}, locked
	)
	CashLedger.cash_changed.disconnect(_cash_listener)
	assert_false(CashLedger.cash_changed.is_connected(_cash_listener))

	assert_eq(interference_seq.size(), 1, "inject stock change after can_transfer preflight")
	assert_gt(interference_seq[0], 0)
	assert_eq(missing, {String(GOOD_ID): 1})
	assert_true(locked.is_empty())
	assert_eq(
		StringName(GoodsLedger.last_error().get("code", &"")),
		GoodsLedger.ERR_SYS03_02,
		"the post-cash transfer must fail on the intervening market stock change"
	)
	assert_eq(CashLedger.balance(ACTOR), balance_before)
	assert_eq(CashLedger.balance(CashLedger.ID_SINK), sink_before)
	assert_eq(GoodsLedger.get_qty(market, GOOD_ID), 0)
	assert_eq(GoodsLedger.total(GOOD_ID), goods_total_before - 1)

	# Restore only the test's intervening market movement before checking final ledger state.
	assert_gt(
		GoodsLedger.transfer(
			GoodsLedger.make_external(),
			market,
			GOOD_ID,
			1,
			GoodsLedger.REASON_GENESIS,
			&"TEST"
		),
		0
	)
	assert_eq(GoodsLedger.get_qty(market, GOOD_ID), market_qty_before)
	assert_eq(GoodsLedger.total(GOOD_ID), goods_total_before)
	for error in get_errors():
		error.handled = true


func _boot_ledgers() -> void:
	assert_eq(Params.load_and_validate(ParamsFixtures.path_demo()).size(), 0)
	assert_eq(GoodCatalog.load_and_validate().size(), 0)
	assert_eq(PortRegistry.load_and_validate().size(), 0)
	assert_eq(GoodsLedger.load_and_validate().size(), 0)
	assert_eq(MarketPricer.load_and_validate(CURVE_FIXTURE).size(), 0)
	assert_eq(CashLedger.load_and_validate().size(), 0)
	assert_eq(CashLedger.genesis_grant(), OK)
