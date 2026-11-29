class_name M1bFlow1796
extends RefCounted
## 17-96 Lane Y FLOW-PROBE: gated by env M1B_FLOW_1796=1.
## Count + record only via public signals／queries (C-07).
## Must not change decisions, sort, RNG, or existing CSVs.
## Must not issue quote／mid_price／max_affordable_qty; no _ private reads.
## Outputs under M1B_FLOW_1796_OUT: y-cash-by-reason / y-goods-by-reason /
## y-balances / y-cities / y-signals / y-dormant / y-state / y-replay.


const ENV_FLAG := "M1B_FLOW_1796"
const ENV_OUT := "M1B_FLOW_1796_OUT"

static var _checked: bool = false
static var _active: bool = false
static var _out_dir: String = ""
static var _connected: bool = false

## season|reason → {sum_delta, count}
static var _cash_by_reason: Dictionary = {}
## season|reason|good → {sum_qty, count}
static var _goods_by_reason: Dictionary = {}
## signal name → count (run totals); also season|name → count
static var _sig_totals: Dictionary = {}
static var _sig_season: Dictionary = {}

## FRM-SYS03-01 independent replay accumulators per good
## good → {GENESIS, PRODUCE, CONSUME, CONSTRUCT_USE, SEA_LOSS, EXCESS_CONSUME}
static var _goods_net: Dictionary = {}

## FRM-SYS05-01: open posting group via last_posting_seq
static var _post_seq: int = -1
static var _post_sum: int = 0
static var _post_n: int = 0
static var _post_ok: int = 0
static var _post_fail: int = 0
static var _post_fail_rows: Array = []
static var _cash_delta_all: int = 0

## Season report rows (balances／cities／dormant／replay)
static var _balance_lines: Array = []
static var _city_lines: Array = []
static var _dormant_lines: Array = []
static var _replay_lines: Array = []
static var _gaps: Array = []

static var _seasons_seen: int = 0
static var _finished: bool = false


static func is_active() -> bool:
	if not _checked:
		_checked = true
		_active = OS.get_environment(ENV_FLAG) == "1"
		_out_dir = String(OS.get_environment(ENV_OUT)).strip_edges()
		if _active:
			var out_s: String = _out_dir if not _out_dir.is_empty() else "(stdout-only)"
			print("FLOW_1796: enabled out=%s" % out_s)
	return _active


static func reset() -> void:
	_checked = false
	_active = false
	_out_dir = ""
	_connected = false
	_cash_by_reason.clear()
	_goods_by_reason.clear()
	_sig_totals.clear()
	_sig_season.clear()
	_goods_net.clear()
	_post_seq = -1
	_post_sum = 0
	_post_n = 0
	_post_ok = 0
	_post_fail = 0
	_post_fail_rows.clear()
	_cash_delta_all = 0
	_balance_lines.clear()
	_city_lines.clear()
	_dormant_lines.clear()
	_replay_lines.clear()
	_gaps.clear()
	_seasons_seen = 0
	_finished = false


static func begin_from_env() -> void:
	reset()
	_checked = false
	if not is_active():
		return
	_connect_signals()
	## Gap note: no public CashLedger.all_account_ids — use season_ledger_closed.report.
	_gaps.append(
		"缺 API: CashLedger.all_account_ids() — needed for live balance census without season report; mitigated via season_ledger_closed.report.accounts"
	)
	_gaps.append(
		"缺 API: CashLedger.posting stream — needed for FRM-SYS05-01 entry list; mitigated via cash_changed + last_posting_seq()"
	)
	_gaps.append(
		"forbidden by lane brief: quote / mid_price / max_affordable_qty — not called"
	)


static func finish() -> void:
	if not is_active():
		return
	if _finished:
		return
	_finished = true
	_finalize_open_post("finish")
	_maybe_replay_goods("finish")
	_disconnect_signals()
	print(
		(
			"FLOW_1796: writing probe files seasons=%d cash_reasons=%d goods_reasons=%d post_ok=%d post_fail=%d"
			% [
				_seasons_seen,
				_cash_by_reason.size(),
				_goods_by_reason.size(),
				_post_ok,
				_post_fail,
			]
		)
	)
	var abs_dir: String = _out_dir
	if abs_dir.is_empty():
		print("FLOW_1796: no M1B_FLOW_1796_OUT; stdout summaries only")
		_print_summaries()
		return
	if not abs_dir.is_absolute_path():
		abs_dir = ProjectSettings.globalize_path("res://").trim_suffix("/").path_join(abs_dir)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	_write_text(abs_dir.path_join("y-cash-by-reason.csv"), _fmt_cash_by_reason())
	_write_text(abs_dir.path_join("y-goods-by-reason.csv"), _fmt_goods_by_reason())
	_write_text(abs_dir.path_join("y-balances.csv"), _fmt_balances())
	_write_text(abs_dir.path_join("y-cities.csv"), _fmt_cities())
	_write_text(abs_dir.path_join("y-signals.csv"), _fmt_signals())
	_write_text(abs_dir.path_join("y-dormant.txt"), _fmt_dormant())
	_write_text(abs_dir.path_join("y-state.txt"), _fmt_state())
	_write_text(abs_dir.path_join("y-replay.csv"), _fmt_replay())
	_write_text(abs_dir.path_join("y-gaps.txt"), _fmt_gaps())
	print("FLOW_1796: wrote under %s" % abs_dir)


static func _connect_signals() -> void:
	if _connected:
		return
	if CashLedger != null:
		if not CashLedger.cash_changed.is_connected(_on_cash_changed):
			CashLedger.cash_changed.connect(_on_cash_changed)
		if not CashLedger.arrears_changed.is_connected(_on_arrears_changed):
			CashLedger.arrears_changed.connect(_on_arrears_changed)
		if not CashLedger.bankruptcy_referred.is_connected(_on_bankruptcy_referred):
			CashLedger.bankruptcy_referred.connect(_on_bankruptcy_referred)
		if not CashLedger.season_ledger_closed.is_connected(_on_season_ledger_closed):
			CashLedger.season_ledger_closed.connect(_on_season_ledger_closed)
	if GoodsLedger != null:
		if not GoodsLedger.goods_transferred.is_connected(_on_goods_transferred):
			GoodsLedger.goods_transferred.connect(_on_goods_transferred)
		if not GoodsLedger.conservation_violated.is_connected(_on_conservation_violated):
			GoodsLedger.conservation_violated.connect(_on_conservation_violated)
	_connected = true


static func _disconnect_signals() -> void:
	if not _connected:
		return
	if CashLedger != null:
		if CashLedger.cash_changed.is_connected(_on_cash_changed):
			CashLedger.cash_changed.disconnect(_on_cash_changed)
		if CashLedger.arrears_changed.is_connected(_on_arrears_changed):
			CashLedger.arrears_changed.disconnect(_on_arrears_changed)
		if CashLedger.bankruptcy_referred.is_connected(_on_bankruptcy_referred):
			CashLedger.bankruptcy_referred.disconnect(_on_bankruptcy_referred)
		if CashLedger.season_ledger_closed.is_connected(_on_season_ledger_closed):
			CashLedger.season_ledger_closed.disconnect(_on_season_ledger_closed)
	if GoodsLedger != null:
		if GoodsLedger.goods_transferred.is_connected(_on_goods_transferred):
			GoodsLedger.goods_transferred.disconnect(_on_goods_transferred)
		if GoodsLedger.conservation_violated.is_connected(_on_conservation_violated):
			GoodsLedger.conservation_violated.disconnect(_on_conservation_violated)
	_connected = false


static func _season_now() -> int:
	if Clock != null:
		return int(Clock.season_index)
	return 0


static func _bump_sig(name: String) -> void:
	_inc_plain(_sig_totals, name, 1)
	var sk := "%d|%s" % [_season_now(), name]
	_inc_plain(_sig_season, sk, 1)


static func _on_cash_changed(
	id: StringName, _new_balance: int, delta: int, reason: StringName
) -> void:
	if not is_active():
		return
	_bump_sig("cash_changed")
	var season: int = _season_now()
	var key := "%d|%s" % [season, String(reason)]
	_inc_pair(_cash_by_reason, key, "sum_delta", delta, "count", 1)
	_cash_delta_all += delta
	## FRM-SYS05-01 independent: group by last_posting_seq().
	var seq: int = 0
	if CashLedger != null and CashLedger.is_loaded():
		seq = int(CashLedger.last_posting_seq())
	if _post_seq < 0:
		_post_seq = seq
		_post_sum = delta
		_post_n = 1
	elif seq == _post_seq:
		_post_sum += delta
		_post_n += 1
	else:
		_close_post_group(_post_seq, _post_sum, _post_n, "seq_change")
		_post_seq = seq
		_post_sum = delta
		_post_n = 1
	## Touch id so dormant tracking has seen the account via signal (no private map).
	_inc_plain(_sig_totals, "cash_changed_account:%s" % String(id), 1)


static func _on_arrears_changed(_id: StringName, _arrears: int, _seasons: int) -> void:
	if not is_active():
		return
	_bump_sig("arrears_changed")


static func _on_bankruptcy_referred(_id: StringName) -> void:
	if not is_active():
		return
	_bump_sig("bankruptcy_referred")


static func _on_goods_transferred(event: TransferEvent) -> void:
	if not is_active():
		return
	_bump_sig("goods_transferred")
	var season: int = _season_now()
	var reason_s: String = String(event.reason)
	var good_s: String = String(event.good_id)
	var qty: int = int(event.qty)
	var key := "%d|%s|%s" % [season, reason_s, good_s]
	_inc_pair(_goods_by_reason, key, "sum_qty", qty, "count", 1)
	## FRM-SYS03-01 text (03_Systems FRM entry + D-104(h) EXCESS_CONSUME).
	if not _goods_net.has(good_s):
		_goods_net[good_s] = {
			"GENESIS": 0,
			"PRODUCE": 0,
			"CONSUME": 0,
			"CONSTRUCT_USE": 0,
			"SEA_LOSS": 0,
			"EXCESS_CONSUME": 0,
		}
	var row: Dictionary = _goods_net[good_s]
	if reason_s == "GENESIS":
		row["GENESIS"] = int(row["GENESIS"]) + qty
	elif reason_s == "PRODUCE":
		row["PRODUCE"] = int(row["PRODUCE"]) + qty
	elif reason_s == "CONSUME":
		row["CONSUME"] = int(row["CONSUME"]) + qty
	elif reason_s == "CONSTRUCT_USE":
		row["CONSTRUCT_USE"] = int(row["CONSTRUCT_USE"]) + qty
	elif reason_s == "SEA_LOSS":
		row["SEA_LOSS"] = int(row["SEA_LOSS"]) + qty
	elif reason_s == "EXCESS_CONSUME":
		row["EXCESS_CONSUME"] = int(row["EXCESS_CONSUME"]) + qty
	## TRADE／LOAD／UNLOAD／CONFISCATE／SIM_RELOCATE: container moves; not in Σ equation.


static func _on_conservation_violated(
	good_id: StringName, expected: int, actual: int
) -> void:
	if not is_active():
		return
	_bump_sig("conservation_violated")
	_replay_lines.append(
		(
			"conservation_violated,signal,%s,%d,%d"
			% [String(good_id), expected, actual]
		)
	)


static func _on_season_ledger_closed(season_index: int, report: SeasonLedgerReport) -> void:
	if not is_active():
		return
	_bump_sig("season_ledger_closed")
	_finalize_open_post("season_ledger_closed")
	_seasons_seen += 1
	var si: int = int(season_index)
	if report == null:
		_gaps.append("缺: season_ledger_closed report null at season=%d" % si)
		return
	var ids: Array = report.accounts.keys()
	ids.sort()
	for id_v in ids:
		var aid: String = String(id_v)
		var st: Dictionary = report.accounts[aid]
		var opening: int = int(st.get(SeasonLedgerReport.KEY_OPENING, 0))
		var credit: int = int(st.get(SeasonLedgerReport.KEY_SUM_CREDIT, 0))
		var debit: int = int(st.get(SeasonLedgerReport.KEY_SUM_DEBIT, 0))
		var charges: int = int(st.get(SeasonLedgerReport.KEY_CHARGES, 0))
		var arrears_new: int = int(st.get(SeasonLedgerReport.KEY_ARREARS_NEW, 0))
		var closing: int = int(st.get(SeasonLedgerReport.KEY_CLOSING, 0))
		_balance_lines.append(
			"%d,%s,%d,%d,%d,%d,%d,%d"
			% [si, aid, opening, credit, debit, charges, arrears_new, closing]
		)
		if aid.begins_with(CashLedger.PREFIX_CITY):
			_city_lines.append(
				"%d,%s,%d,%d,%d,%d,%d,%d"
				% [si, aid, opening, credit, debit, charges, arrears_new, closing]
			)
		## Dormant: no credit／debit／charges／arrears_new and opening==closing.
		if (
			credit == 0
			and debit == 0
			and charges == 0
			and arrears_new == 0
			and opening == closing
		):
			_dormant_lines.append("%d,%s,opening=%d,closing=%d" % [si, aid, opening, closing])
	_maybe_replay_goods("season_%d" % si)


static func _finalize_open_post(where: String) -> void:
	if _post_seq < 0:
		return
	_close_post_group(_post_seq, _post_sum, _post_n, where)
	_post_seq = -1
	_post_sum = 0
	_post_n = 0


static func _close_post_group(seq: int, sum_amt: int, n: int, where: String) -> void:
	## FRM-SYS05-01 text: Σ entries.amount = 0.
	if sum_amt == 0:
		_post_ok += 1
	else:
		_post_fail += 1
		_post_fail_rows.append(
			"frm_sys05_01_fail,seq=%d,sum=%d,n=%d,where=%s" % [seq, sum_amt, n, where]
		)


static func _maybe_replay_goods(tag: String) -> void:
	## Independent FRM-SYS03-01: expected = GENESIS+PRODUCE − CONSUME − CONSTRUCT_USE − SEA_LOSS − EXCESS_CONSUME.
	if GoodsLedger == null or not GoodsLedger.is_loaded():
		_gaps.append("缺: GoodsLedger not loaded at replay tag=%s" % tag)
		return
	if GoodCatalog == null or not GoodCatalog.is_loaded():
		_gaps.append("缺: GoodCatalog not loaded at replay tag=%s" % tag)
		return
	var goods: Array = []
	for g_v in GoodCatalog.all_ids():
		goods.append(String(g_v))
	goods.sort()
	var ledger_rc: int = GoodsLedger.check_conservation()
	_replay_lines.append("check_conservation,%s,rc=%d" % [tag, ledger_rc])
	for g in goods:
		var net: Dictionary = _goods_net.get(
			g,
			{
				"GENESIS": 0,
				"PRODUCE": 0,
				"CONSUME": 0,
				"CONSTRUCT_USE": 0,
				"SEA_LOSS": 0,
				"EXCESS_CONSUME": 0,
			}
		)
		var expected: int = (
			int(net["GENESIS"])
			+ int(net["PRODUCE"])
			- int(net["CONSUME"])
			- int(net["CONSTRUCT_USE"])
			- int(net["SEA_LOSS"])
			- int(net["EXCESS_CONSUME"])
		)
		var actual: int = int(GoodsLedger.total(StringName(g)))
		var ok_s: String = "yes" if expected == actual else "no"
		_replay_lines.append(
			(
				"frm_sys03_01,%s,%s,expected=%d,actual=%d,equal=%s,GENESIS=%d,PRODUCE=%d,CONSUME=%d,CONSTRUCT_USE=%d,SEA_LOSS=%d,EXCESS_CONSUME=%d"
				% [
					tag,
					g,
					expected,
					actual,
					ok_s,
					int(net["GENESIS"]),
					int(net["PRODUCE"]),
					int(net["CONSUME"]),
					int(net["CONSTRUCT_USE"]),
					int(net["SEA_LOSS"]),
					int(net["EXCESS_CONSUME"]),
				]
			)
		)


static func _inc_plain(map: Dictionary, key: String, delta: int) -> void:
	map[key] = int(map.get(key, 0)) + delta


static func _inc_pair(
	map: Dictionary, key: String, f1: String, d1: int, f2: String, d2: int
) -> void:
	if not map.has(key):
		map[key] = {f1: 0, f2: 0}
	var row: Dictionary = map[key]
	row[f1] = int(row.get(f1, 0)) + d1
	row[f2] = int(row.get(f2, 0)) + d2


static func _fmt_cash_by_reason() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,reason,sum_delta,count")
	var keys: Array = _cash_by_reason.keys()
	keys.sort()
	for k in keys:
		var parts: PackedStringArray = String(k).split("|")
		var season_s: String = parts[0] if parts.size() > 0 else ""
		var reason_s: String = parts[1] if parts.size() > 1 else ""
		var row: Dictionary = _cash_by_reason[k]
		lines.append(
			"%s,%s,%d,%d"
			% [season_s, reason_s, int(row.get("sum_delta", 0)), int(row.get("count", 0))]
		)
	return "\n".join(lines) + "\n"


static func _fmt_goods_by_reason() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,reason,good,sum_qty,count")
	var keys: Array = _goods_by_reason.keys()
	keys.sort()
	for k in keys:
		var parts: PackedStringArray = String(k).split("|")
		var season_s: String = parts[0] if parts.size() > 0 else ""
		var reason_s: String = parts[1] if parts.size() > 1 else ""
		var good_s: String = parts[2] if parts.size() > 2 else ""
		var row: Dictionary = _goods_by_reason[k]
		lines.append(
			"%s,%s,%s,%d,%d"
			% [
				season_s,
				reason_s,
				good_s,
				int(row.get("sum_qty", 0)),
				int(row.get("count", 0)),
			]
		)
	return "\n".join(lines) + "\n"


static func _fmt_balances() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,account,opening,sum_credit,sum_debit,charges,arrears_new,closing")
	for row in _balance_lines:
		lines.append(String(row))
	return "\n".join(lines) + "\n"


static func _fmt_cities() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,account,opening,sum_credit,sum_debit,charges,arrears_new,closing")
	for row in _city_lines:
		lines.append(String(row))
	return "\n".join(lines) + "\n"


static func _fmt_signals() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("scope,name,count")
	var tot_keys: Array = []
	for k in _sig_totals.keys():
		var ks: String = String(k)
		if ks.begins_with("cash_changed_account:"):
			continue
		tot_keys.append(ks)
	tot_keys.sort()
	for k2 in tot_keys:
		lines.append("run,%s,%d" % [k2, int(_sig_totals[k2])])
	var sk: Array = _sig_season.keys()
	sk.sort()
	for k3 in sk:
		var parts: PackedStringArray = String(k3).split("|")
		var season_s: String = parts[0] if parts.size() > 0 else ""
		var name_s: String = parts[1] if parts.size() > 1 else ""
		lines.append("season_%s,%s,%d" % [season_s, name_s, int(_sig_season[k3])])
	return "\n".join(lines) + "\n"


static func _fmt_dormant() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("season,account,note")
	for row in _dormant_lines:
		lines.append(String(row))
	return "\n".join(lines) + "\n"


static func _fmt_state() -> String:
	var lines: PackedStringArray = PackedStringArray()
	var day_i: int = int(Clock.day) if Clock != null else 0
	var season_i: int = _season_now()
	var sum_bal: String = "缺"
	if CashLedger != null and CashLedger.is_loaded():
		sum_bal = str(int(CashLedger.sum_all_balances()))
	var cons_rc: String = "缺"
	if GoodsLedger != null and GoodsLedger.is_loaded():
		cons_rc = str(int(GoodsLedger.check_conservation()))
	lines.append("day=%d" % day_i)
	lines.append("season_index=%d" % season_i)
	lines.append("seasons_closed=%d" % _seasons_seen)
	lines.append("sum_all_balances=%s" % sum_bal)
	lines.append("check_conservation_rc=%s" % cons_rc)
	lines.append("cash_delta_all=%d" % _cash_delta_all)
	lines.append("frm_sys05_01_post_ok=%d" % _post_ok)
	lines.append("frm_sys05_01_post_fail=%d" % _post_fail)
	lines.append("cash_by_reason_keys=%d" % _cash_by_reason.size())
	lines.append("goods_by_reason_keys=%d" % _goods_by_reason.size())
	lines.append("balance_rows=%d" % _balance_lines.size())
	lines.append("city_rows=%d" % _city_lines.size())
	lines.append("dormant_rows=%d" % _dormant_lines.size())
	return "\n".join(lines) + "\n"


static func _fmt_replay() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("kind,detail")
	lines.append(
		(
			"frm_sys05_01_summary,post_ok=%d,post_fail=%d,cash_delta_all=%d"
			% [_post_ok, _post_fail, _cash_delta_all]
		)
	)
	for fr in _post_fail_rows:
		lines.append(String(fr))
	for row in _replay_lines:
		lines.append(String(row))
	return "\n".join(lines) + "\n"


static func _fmt_gaps() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("gap")
	if _gaps.is_empty():
		lines.append("(none)")
	else:
		for g in _gaps:
			lines.append(String(g))
	return "\n".join(lines) + "\n"


static func _print_summaries() -> void:
	print("FLOW_1796_SUMMARY seasons=%d post_ok=%d post_fail=%d" % [_seasons_seen, _post_ok, _post_fail])


static func _write_text(path: String, body: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("m1b_flow_1796: cannot write %s" % path)
		return
	f.store_string(body)
	f.close()
