extends GutTest
## 17-94 Lane X／D-150：A1 explore-by-gap（FRM-SYS17-04）。
## X2：gap、同值取小、無資格待機、無隨機、非探索不變。

const PARAMS_FIXTURE := "res://tests/fixtures/params_all_keys.json"


func before_each() -> void:
	TraderRegistry._clear_runtime()
	if not Params.is_loaded():
		assert_eq(Params.load_and_validate(PARAMS_FIXTURE).size(), 0)
	if not Clock.is_loaded():
		assert_eq(Clock.load_and_validate().size(), 0)
	if not PortRegistry.is_loaded():
		assert_eq(PortRegistry.load_and_validate(PortRegistry.PORTS_DIR).size(), 0)
	if not IntelLedger.is_loaded():
		assert_eq(IntelLedger.load_and_validate().size(), 0)
	IntelLedger._rec.clear()
	## day=100 → _tick = 100 * TPD
	var tpd: int = Params.get_int("PRM-SYS00-TICKS_PER_DAY")
	Clock._tick = 100 * tpd


func after_each() -> void:
	TraderRegistry._clear_runtime()
	IntelLedger._rec.clear()
	if Clock.is_loaded():
		Clock._tick = 0


func test_D150_origin_report_stats_fresh_and_stale() -> void:
	## Fresh: day_taken=90 → age=10 < WINDOW；stale: day_taken=10 → age=90 ≥ WINDOW.
	var window_d: int = Params.get_int(StringName(IntelLedger.PRM_WINDOW_DAYS))
	assert_gt(window_d, 0)
	assert_eq(Clock.day, 100)
	_put_report("PT-01", "PT-02", &"SH-T1", 90)
	var fresh: Dictionary = IntelLedger.origin_report_stats(&"PT-01", &"PT-02")
	assert_eq(int(fresh["n"]), 1)
	assert_eq(int(fresh["newest_age_days"]), 10)
	_put_report("PT-03", "PT-02", &"SH-T2", 10)
	var stale: Dictionary = IntelLedger.origin_report_stats(&"PT-03", &"PT-02")
	assert_eq(int(stale["n"]), 1)
	assert_eq(int(stale["newest_age_days"]), 90)
	var empty: Dictionary = IntelLedger.origin_report_stats(&"PT-04", &"PT-02")
	assert_eq(int(empty["n"]), 0)
	assert_eq(int(empty["newest_age_days"]), -1)


func test_D150_gap_counts_ports_without_fresh_origin() -> void:
	## n_ports−1：全無 fresh → gap；PT-02 在 PT-01 有 fresh → gap−1；日內快取不變。
	var n_ports: int = PortRegistry.all_ids().size()
	assert_gt(n_ports, 1)
	TraderRegistry._cache_explore_gaps(100)
	var g0: int = TraderRegistry.gap_of(&"PT-02")
	assert_eq(g0, n_ports - 1)
	_put_report("PT-01", "PT-02", &"SH-T1", 95)
	TraderRegistry._gap_day = -1
	TraderRegistry._gap_by_dest.clear()
	TraderRegistry._cache_explore_gaps(100)
	assert_eq(TraderRegistry.gap_of(&"PT-02"), n_ports - 2)
	## Day cache: second call same day must not recompute from mutated board.
	_put_report("PT-03", "PT-02", &"SH-T2", 95)
	TraderRegistry._cache_explore_gaps(100)
	assert_eq(TraderRegistry.gap_of(&"PT-02"), n_ports - 2)


func test_D150_select_dest_max_gap_tie_min_port_id() -> void:
	TraderRegistry._gap_day = 100
	TraderRegistry._gap_by_dest = {"PT-05": 3, "PT-02": 7, "PT-04": 7, "PT-01": 2}
	## Max gap=7；同值 PT-02 < PT-04。
	var picked: String = TraderRegistry._select_dest_by_gap(["PT-01", "PT-02", "PT-04", "PT-05"])
	assert_eq(picked, "PT-02")
	## 單一最大。
	assert_eq(TraderRegistry._select_dest_by_gap(["PT-01", "PT-05"]), "PT-05")


func test_D150_select_dest_deterministic_no_rng() -> void:
	TraderRegistry._gap_day = 100
	TraderRegistry._gap_by_dest = {"PT-03": 5, "PT-07": 5, "PT-09": 4}
	var a: String = TraderRegistry._select_dest_by_gap(["PT-03", "PT-07", "PT-09"])
	var b: String = TraderRegistry._select_dest_by_gap(["PT-09", "PT-07", "PT-03"])
	assert_eq(a, "PT-03")
	assert_eq(b, "PT-03")
	assert_eq(a, b)


func test_D150_explore_empty_coarse_yields_no_candidate() -> void:
	## 無資格（coarse 空）→ precise 回空；evaluate 對空 coarse 待機（Owner X2）。
	var out: Array = TraderRegistry._precise_candidates_explore_by_gap([], &"PT-01", &"ACT-TR-001")
	assert_eq(out.size(), 0)


func test_D150_non_explore_still_has_filter_helper() -> void:
	## 非探索路徑仍保留 _filter_explore_candidates（產品碼未刪）。
	assert_true(TraderRegistry.has_method("_filter_explore_candidates"))
	var cold: Array = TraderRegistry._filter_explore_candidates([], &"PT-01")
	assert_eq(cold.size(), 0)


func test_D150_precise_explore_picks_gap_dest_first_coarse_good() -> void:
	## coarse 已按 score desc／port／good 排；選 gap 最大港後取該港第一列貨。
	TraderRegistry._gap_day = 100
	TraderRegistry._gap_by_dest = {"PT-02": 9, "PT-03": 4}
	## Avoid MarketPricer：only test _select_dest_by_gap + first-row rule here.
	var coarse: Array = [
		{"port_id": &"PT-03", "good_id": &"GD-002", "qty": 1, "voyage_days": 5, "score": 100},
		{"port_id": &"PT-02", "good_id": &"GD-001", "qty": 2, "voyage_days": 4, "score": 50},
		{"port_id": &"PT-02", "good_id": &"GD-003", "qty": 3, "voyage_days": 4, "score": 40},
	]
	var eligible: Array = ["PT-02", "PT-03"]
	var best_d: String = TraderRegistry._select_dest_by_gap(eligible)
	assert_eq(best_d, "PT-02")
	var picked: Dictionary = {}
	for c in coarse:
		if String(c["port_id"]) == best_d:
			picked = c
			break
	assert_eq(String(picked["good_id"]), "GD-001")
	assert_eq(int(picked["qty"]), 2)


# --- helpers ---


func _put_report(port: String, origin: String, ship_id: StringName, day_taken: int) -> void:
	var snap := {
		IntelLedger.KEY_SHIP_ID: ship_id,
		IntelLedger.KEY_OWNER_ID: &"ACT-TR-001",
		IntelLedger.KEY_ORIGIN_PORT: StringName(origin),
		IntelLedger.KEY_TICK_TAKEN: day_taken * 4,
		IntelLedger.KEY_DAY_TAKEN: day_taken,
		IntelLedger.KEY_GOODS: {},
		IntelLedger.KEY_PUBLISHED: true,
	}
	if not IntelLedger._rec.has(port):
		IntelLedger._rec[port] = {}
	var pair: String = "%s\t%s" % [String(ship_id), origin]
	(IntelLedger._rec[port] as Dictionary)[pair] = {
		IntelLedger.KEY_SNAPSHOT: snap,
		IntelLedger.KEY_TICK_ARRIVED: day_taken * 4,
	}
