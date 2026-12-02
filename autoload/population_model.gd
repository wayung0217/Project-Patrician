extends Node
## Autoload PopulationModel — SYS-07 (TechSpec §14 WP-21 / D-17d).
## _ready() field init only; load_and_validate() from SimLoop.boot.

const SYS_ID := &"SYS-07"
const SCRIPT_PATH := "res://autoload/population_model.gd"

const CLASS_POOR := &"POOR"
const CLASS_CITIZEN := &"CITIZEN"
const CLASS_RICH := &"RICH"
const CLASS_BEGGAR := &"BEGGAR"

const ERR_SYS07_01 := &"ERR-SYS07-01"
const ERR_SYS07_02 := &"ERR-SYS07-02"
const ERR_SYS07_03 := &"ERR-SYS07-03"
const ERR_SYS07_04 := &"ERR-SYS07-04"
const ERR_SYS07_05 := &"ERR-SYS07-05"
const ERR_SYS07_06 := &"ERR-SYS07-06"
const ERR_SYS07_07 := &"ERR-SYS07-07"
const ERR_SYS07_08 := &"ERR-SYS07-08"
const ERR_SYS07_09 := &"ERR-SYS07-09"

const CODE_SAT_PROVIDER_MISSING := &"SATISFACTION_INPUT_PROVIDER_MISSING"

const PRM_SAT_SCALE := "PRM-SYS07-SAT_SCALE"
const PRM_SAT_MAX_STEP := "PRM-SYS07-SAT_MAX_STEP"
const PRM_SAT_IN_MIN := "PRM-SYS07-SAT_IN_MIN"
const PRM_SAT_UP1_MIN := "PRM-SYS07-SAT_UP1_MIN"
const PRM_SAT_UP2_MIN := "PRM-SYS07-SAT_UP2_MIN"
const PRM_SAT_DOWN_MAX := "PRM-SYS07-SAT_DOWN_MAX"
const PRM_SAT_OUT_MAX := "PRM-SYS07-SAT_OUT_MAX"
const PRM_UP1_STREAK := "PRM-SYS07-UP1_STREAK_DAYS"
const PRM_UP2_STREAK := "PRM-SYS07-UP2_STREAK_DAYS"
const PRM_RATE_SCALE := "PRM-SYS07-RATE_SCALE"
## EX-06: ‰ scale for ACADEMY_MULT (spec unit dictionary).
const ACADEMY_MULT_UNIT := 1000
## A16／C-03: floor for ring-weight and u when exp／mod underflow (was 1.0e-9).
const RING_WEIGHT_FLOOR := 1.0e-9
const U_UNIT_FLOOR := 1.0e-9
## EX-WP63: unset weighted-draw score floor (was bare −1.0e30).
const SCORE_SENTINEL_MIN := -1.0e30
## EX-WP63: workshop tier literals for citizen／rich gates (was bare 2／3).
const WORKSHOP_TIER_CITIZEN := 2
const WORKSHOP_TIER_RICH := 3
const PRM_PF1 := "PRM-SYS07-PF1_RATE_WK"
const PRM_PF2 := "PRM-SYS07-PF2_RATE_WK"
const PRM_PF3 := "PRM-SYS07-PF3_RATE_WK"
const PRM_PF4 := "PRM-SYS07-PF4_RATE_WK"
const PRM_PF5 := "PRM-SYS07-PF5_RATE_WK"
const PRM_PF6 := "PRM-SYS07-PF6_RATE_WK"
const PRM_PF6_BEGGAR := "PRM-SYS07-PF6_BEGGAR_RATE_WK"
const PRM_UNEMP_CAP := "PRM-SYS07-UNEMPLOYED_CAP_PPM"
const PRM_HH := "PRM-SYS07-HOUSEHOLD_SIZE"
const PRM_HOUSE_CAP := "PRM-SYS07-HOUSE_CAPACITY"
const PRM_TIER2 := "PRM-SYS07-TIER2_MIN_ACTIVE"
const PRM_TIER3 := "PRM-SYS07-TIER3_MIN_ACTIVE"
const PRM_LAMBDA := "PRM-SYS07-LAMBDA_RING"
const PRM_TEMPLE := "PRM-SYS07-TEMPLE_BONUS"
const PRM_ALMS := "PRM-SYS07-ALMS_FLOOR"
const PRM_ACADEMY := "PRM-SYS07-ACADEMY_MULT"
const PRM_LOOK_MANSION := "PRM-SYS07-LOOK_MANSION_RICH"
const PRM_LOOK_TILE := "PRM-SYS07-LOOK_TILE_MID"
const PRM_DAYS_PER_WEEK := "PRM-SYS04-DAYS_PER_WEEK"
const PRM_DAYS_PER_SEASON := "PRM-SYS00-DAYS_PER_SEASON"
const PRM_PPM_SCALE := "PRM-SYS06-PPM_SCALE"
## FRM-SYS07-16／17（D-104(h)(j)）
const PRM_ABUND_START := "PRM-SYS07-ABUND_START_WEEKS"
const PRM_ABUND_FULL := "PRM-SYS07-ABUND_FULL_WEEKS"
const PRM_EXCESS_RATE := "PRM-SYS07-EXCESS_RATE_PPM"
const PRM_ABUND_BONUS := "PRM-SYS07-ABUND_BONUS_MAX_PPM"
const PRM_SCARCE_START := "PRM-SYS07-SCARCE_START_WEEKS"

const FLOW_KEY_PF1 := "PF-1"
const FLOW_KEY_PF2 := "PF-2"
const FLOW_KEY_PF3 := "PF-3"
const FLOW_KEY_PF4 := "PF-4"
const FLOW_KEY_PF5 := "PF-5"
const FLOW_KEY_PF6 := "PF-6"
const REQUESTER_SYS07 := &"SYS-07"

const CB_TEMPLE := &"CB-04"
const CB_ALMS := &"CB-15"
const CB_ACADEMY := &"CB-12"
const CB_GUILD := &"CB-13"

signal population_changed(port_id: StringName)
signal satisfaction_changed(port_id: StringName)

var _sat_input: SatisfactionInputProvider = null
var _ports: Dictionary = {} ## port_id → PortPop
var _workers: Dictionary = {} ## ws_id:String → int
var _residents: Dictionary = {} ## res_id:String → {poor,citizen,rich,ring,cap,port}
var _port_res_ids: Dictionary = {} ## port_id → Array[String] sorted local res_ids
var _opening_placed: Dictionary = {} ## port_id → bool (FRM-SYS07-14 once)
var _seed: int = 0
var _loaded: bool = false
var _last_error: Dictionary = {}
var _pop_adapter: _PopAdapter = null
var _work_adapter: _WorkAdapter = null
var _sailor_adapter: _SailorAdapter = null
var _pending_pop_ports: Array = []
var _pending_sat_ports: Array = []
## WP-55 A13: per daily_port／opening — purpose → next draw_seq (FRM-SYS07-12／D-83a).
var _draw_seq_by_purpose: Dictionary = {}
## D-110(i): season → port → {PF-1..PF-6: int}; sealed seasons only via season_flow_counts.
var _season_flow_acc: Dictionary = {} ## "season|port" → Dictionary
var _season_flow_settled: Dictionary = {} ## season_index:int → true
var _last_flow_season: int = -1


func _ready() -> void:
	_clear_state()


## Test／WP-59 F11: wipe runtime so providers can be reinjected before the next load.
func reset_runtime_state() -> void:
	_clear_state()
	_sat_input = null
	_seed = 0


## Test／WP-59 F11: set PF-2／PF-3 streak day counters for a port.
func set_upgrade_streaks(port_id: String, streak_up1: int, streak_up2: int) -> void:
	assert(_loaded, "PopulationModel.set_upgrade_streaks before load")
	var p: PortPop = _ensure_port(port_id)
	p.streak_up1 = streak_up1
	p.streak_up2 = streak_up2


## Test／WP-59 F11: read streak_up1 (which=&"UP1") or streak_up2 (which=&"UP2").
func get_upgrade_streak(port_id: String, which: StringName) -> int:
	assert(_loaded, "PopulationModel.get_upgrade_streak before load")
	var p: PortPop = _ports.get(port_id, null) as PortPop
	if p == null:
		return 0
	if which == &"UP1":
		return p.streak_up1
	if which == &"UP2":
		return p.streak_up2
	return 0


## Test／WP-59 F11: whether FRM-SYS07-14 opening placement has run for this port.
func is_opening_placed(port_id: StringName) -> bool:
	return bool(_opening_placed.get(String(port_id), false))


## Test／WP-59 F11: whether a port row exists in the runtime table.
func has_port(port_id: StringName) -> bool:
	return _ports.has(String(port_id))


## Test／WP-59 F11: drop tracked residence occupants／opening flag for one port.
func clear_port_residence_tracking(port_id: StringName) -> void:
	var pid: String = String(port_id)
	var ids: Array = _port_res_ids.get(pid, [])
	for rid_v in ids:
		_residents.erase(String(rid_v))
	_port_res_ids[pid] = []
	_opening_placed.erase(pid)


func set_satisfaction_input_provider(provider: SatisfactionInputProvider) -> void:
	if _loaded:
		push_error("PopulationModel.set_satisfaction_input_provider after load (D-17c); ignored")
		return
	_sat_input = provider


func has_satisfaction_input_provider() -> bool:
	## D-17c／WP-22: public readonly — SimLoop must not read `_sat_input` (C-07).
	return _sat_input != null


func set_master_seed(seed: int) -> void:
	_seed = seed


func is_loaded() -> bool:
	return _loaded


func last_error() -> Dictionary:
	return _last_error.duplicate(true)


func season_flow_counts(port_id: StringName, season_index: int) -> Dictionary:
	## D-110(i): PF-1…PF-6 headcounts for a settled season; unsettled → {} + last_error.
	assert(_loaded, "PopulationModel.season_flow_counts before load")
	_clear_last()
	var pid: String = String(port_id)
	if not _ports.has(pid):
		_record(ERR_SYS07_08, "port_id", port_id, "unknown port for season_flow_counts")
		return {}
	if not bool(_season_flow_settled.get(season_index, false)):
		_record(ERR_SYS07_08, "season_index", season_index, "season not settled (season_flow_counts)")
		return {}
	var key: String = _season_flow_key(season_index, pid)
	if not _season_flow_acc.has(key):
		return {
			FLOW_KEY_PF1: 0,
			FLOW_KEY_PF2: 0,
			FLOW_KEY_PF3: 0,
			FLOW_KEY_PF4: 0,
			FLOW_KEY_PF5: 0,
			FLOW_KEY_PF6: 0,
		}
	return (_season_flow_acc[key] as Dictionary).duplicate()


func get_population_provider() -> PopulationProvider:
	if _pop_adapter == null:
		_pop_adapter = _PopAdapter.new(self)
	return _pop_adapter


func get_workforce_provider() -> WorkforceProvider:
	if _work_adapter == null:
		_work_adapter = _WorkAdapter.new(self)
	return _work_adapter


func get_sailor_pool_provider() -> SailorPoolProvider:
	## D-19f (c)／D-14b: WP-30 adapter only — does not change hire／release logic.
	if _sailor_adapter == null:
		_sailor_adapter = _SailorAdapter.new(self)
	return _sailor_adapter


func load_and_validate() -> Array:
	var errors: Array = []
	_clear_state()
	if not Params.is_loaded():
		errors.append(_err(ERR_SYS07_06, "Params", null, "Params must load first"))
		_emit(errors)
		return errors
	if _sat_input == null:
		errors.append(
			_err(
				CODE_SAT_PROVIDER_MISSING,
				"SatisfactionInputProvider",
				null,
				"SatisfactionInputProvider must be injected before load (D-17c)"
			)
		)
		_emit(errors)
		return errors
	errors.append_array(_validate_params())
	if not errors.is_empty():
		_emit(errors)
		return errors
	if PortRegistry.is_loaded():
		for pid_v in PortRegistry.all_ids():
			_ensure_port(String(pid_v))
	_loaded = true
	return errors


## Test／WP-24 helper: set class counts and sats for a port (FRM-14 style init).
func set_port_state(
	port_id: String,
	poor: int,
	citizen: int,
	rich: int,
	beggar: int,
	sat_poor: int = -1,
	sat_citizen: int = -1,
	sat_rich: int = -1
) -> void:
	assert(_loaded, "PopulationModel.set_port_state before load")
	var p: PortPop = _ensure_port(port_id)
	p.poor = poor
	p.citizen = citizen
	p.rich = rich
	p.beggar = beggar
	if sat_poor >= 0:
		p.sat_poor = sat_poor
	if sat_citizen >= 0:
		p.sat_citizen = sat_citizen
	if sat_rich >= 0:
		p.sat_rich = sat_rich


func set_workers(ws_id: StringName, n: int) -> void:
	assert(_loaded, "PopulationModel.set_workers before load")
	if n < 0:
		_record(ERR_SYS07_01, "workers", n, "negative workers")
		return
	_workers[String(ws_id)] = n


func population(port_id: StringName, clazz: StringName = &"") -> int:
	assert(_loaded, "PopulationModel.population before load")
	var p: PortPop = _ports.get(String(port_id), null) as PortPop
	if p == null:
		_record(ERR_SYS07_08, "port_id", port_id, "unknown port")
		return 0
	if clazz == CLASS_POOR or clazz == &"poor":
		return p.poor
	if clazz == CLASS_CITIZEN or clazz == &"citizen":
		return p.citizen
	if clazz == CLASS_RICH or clazz == &"rich":
		return p.rich
	if clazz == CLASS_BEGGAR or clazz == &"beggar":
		return p.beggar
	if clazz == &"":
		return p.poor + p.citizen + p.rich + p.beggar
	_record(ERR_SYS07_08, "class", clazz, "unknown class")
	return 0


func beggars(port_id: StringName) -> int:
	return population(port_id, CLASS_BEGGAR)


func workers(ws_id: StringName) -> int:
	assert(_loaded, "PopulationModel.workers before load")
	return int(_workers.get(String(ws_id), 0))


func satisfaction(port_id: StringName, clazz: StringName) -> int:
	assert(_loaded, "PopulationModel.satisfaction before load")
	var p: PortPop = _ports.get(String(port_id), null) as PortPop
	if p == null:
		_record(ERR_SYS07_08, "port_id", port_id, "unknown port")
		return 0
	if clazz == CLASS_POOR or clazz == &"poor":
		return p.sat_poor
	if clazz == CLASS_CITIZEN or clazz == &"citizen":
		return p.sat_citizen
	if clazz == CLASS_RICH or clazz == &"rich":
		return p.sat_rich
	_record(ERR_SYS07_08, "class", clazz, "unknown class")
	return 0


const OPENING_POP_DIR := "res://data/opening_population/"


func apply_opening_init(opening_pop_dir: String = OPENING_POP_DIR) -> Array:
	## FRM-SYS07-14／D-19e／D-87: validate all opening rows first; any error → no writes.
	## A17: sorted load; unknown port／bad resource collected (C-06), not silent.
	assert(_loaded, "PopulationModel.apply_opening_init before load")
	var errors: Array = []
	var timing_step := Timing17109.begin()
	var rows: Array = _load_opening_population(opening_pop_dir, errors)
	Timing17109.end_boot("PopulationModel.apply_opening_init/_load_opening_population", timing_step)
	var seen: Dictionary = {} ## port_id → true
	var pending: Array = [] ## OpeningPopulation rows ready to apply
	if rows.is_empty() and errors.is_empty():
		errors.append(
			_err(ERR_SYS07_09, "opening_population", opening_pop_dir, "opening population dir empty or missing")
		)
	for row_v in rows:
		var row: OpeningPopulation = row_v
		var pid: String = String(row.port_id)
		if seen.has(pid):
			errors.append(_err(ERR_SYS07_09, "port_id", pid, "duplicate opening population port"))
			continue
		seen[pid] = true
		if row.poor < 0 or row.citizen < 0 or row.rich < 0:
			errors.append(_err(ERR_SYS07_01, "opening_pop", pid, "negative opening population"))
			continue
		if PortRegistry.is_loaded() and not _port_registry_has(pid):
			errors.append(_err(ERR_SYS07_09, "port_id", pid, "unknown opening population port"))
			continue
		pending.append(row)
	if PortRegistry.is_loaded():
		for pid_v in PortRegistry.all_ids():
			var want: String = String(pid_v)
			if not seen.has(want):
				errors.append(_err(ERR_SYS07_09, "port_id", want, "missing opening population for port"))
	if not errors.is_empty():
		_emit(errors)
		return errors
	## D-87: writes only after full validation passed.
	for row2_v in pending:
		var row2: OpeningPopulation = row2_v
		var pid2: String = String(row2.port_id)
		set_port_state(pid2, row2.poor, row2.citizen, row2.rich, 0)
		var p: PortPop = _ensure_port(pid2)
		p.streak_up1 = 0
		p.streak_up2 = 0
		p.acc = {}
		p.pending_release_workers = 0
	return errors


func _load_opening_population(dir: String, errors: Array) -> Array:
	## A17: enumerate .tres in filename asc; unexpected resource → ERR (no silent skip).
	var out: Array = []
	var abs_dir: String = ProjectSettings.globalize_path(dir)
	if not DirAccess.dir_exists_absolute(abs_dir):
		return out
	var d := DirAccess.open(dir)
	if d == null:
		return out
	var names: Array = []
	d.list_dir_begin()
	while true:
		var fname: String = d.get_next()
		if fname == "":
			break
		if d.current_is_dir() or not fname.ends_with(".tres"):
			continue
		names.append(fname)
	d.list_dir_end()
	names.sort()
	for fname2_v in names:
		var fname2: String = String(fname2_v)
		var res: Resource = load(dir.path_join(fname2))
		if res is OpeningPopulation:
			out.append(res)
		else:
			errors.append(
				_err(ERR_SYS07_09, "opening_population", fname2, "unexpected resource type")
			)
	return out


func residence_occupants(res_id: StringName) -> Dictionary:
	## {poor, citizen, rich} for FRM-13 rent; empty dict if unknown.
	assert(_loaded, "PopulationModel.residence_occupants before load")
	var raw: Variant = _residents.get(String(res_id), null)
	if raw == null:
		return {"poor": 0, "citizen": 0, "rich": 0}
	var r: Dictionary = raw
	return {
		"poor": int(r.get("poor", 0)),
		"citizen": int(r.get("citizen", 0)),
		"rich": int(r.get("rich", 0)),
	}


## Test helper: set residence occupants for rent accrual tests.
func set_residence_occupants(
	res_id: StringName, poor: int, citizen: int, rich: int, ring: int = 1
) -> void:
	assert(_loaded, "PopulationModel.set_residence_occupants before load")
	var rid: String = String(res_id)
	_residents[rid] = {
		"poor": poor,
		"citizen": citizen,
		"rich": rich,
		"ring": ring,
		"cap": Params.get_int(PRM_HOUSE_CAP),
		"port": "",
	}


func housing_capacity(port_id: StringName) -> int:
	assert(_loaded, "PopulationModel.housing_capacity before load")
	if not BuildingEconomy.is_loaded():
		return 0
	var n: int = BuildingEconomy.residences(port_id).size()
	return n * Params.get_int(PRM_HOUSE_CAP)


func job_capacity(port_id: StringName) -> int:
	assert(_loaded, "PopulationModel.job_capacity before load")
	if not BuildingEconomy.is_loaded():
		return 0
	var hh: int = Params.get_int(PRM_HH)
	var sum := 0
	for bld_v in BuildingEconomy.workplaces(port_id):
		var bld: Building = bld_v
		var def: BuildingDef = BuildingEconomy.get_building_def(StringName(bld.type))
		if def == null:
			continue
		sum = sum + def.max_workers * hh
	return sum


func hire_sailors(port_id: StringName, n: int) -> int:
	assert(_loaded, "PopulationModel.hire_sailors before load")
	_clear_last()
	var p: PortPop = _ports.get(String(port_id), null) as PortPop
	if p == null:
		_record(ERR_SYS07_08, "port_id", port_id, "unknown port")
		return 0
	if n <= 0:
		return 0
	if p.beggar < n:
		_record(ERR_SYS07_07, "beggar", p.beggar, "insufficient beggars for hire_sailors")
		return 0
	p.beggar = p.beggar - n
	return n


func release_sailors(port_id: StringName, n: int) -> int:
	assert(_loaded, "PopulationModel.release_sailors before load")
	_clear_last()
	var p: PortPop = _ports.get(String(port_id), null) as PortPop
	if p == null:
		_record(ERR_SYS07_08, "port_id", port_id, "unknown port")
		return 0
	if n <= 0:
		return 0
	p.beggar = p.beggar + n
	return n


func weighted_avg_sat(port_id: String) -> int:
	var p: PortPop = _ensure_port(port_id)
	var res: int = p.poor + p.citizen + p.rich
	if res <= 0:
		return 0
	## A16: integer ÷ via floori(float) for C-09 clarity (non-negative).
	return floori(
		float(p.poor * p.sat_poor + p.citizen * p.sat_citizen + p.rich * p.sat_rich) / float(res)
	)


func _port_registry_has(port_id: String) -> bool:
	## A17: membership via sorted ids (avoid get_port side-effect on last_error).
	for pid_v in PortRegistry.all_ids():
		if String(pid_v) == port_id:
			return true
	return false


func daily_step(day: int) -> Array:
	## 14-03: after workshop produce; ports ascending; S0 → flows → apply once.
	## FRM-SYS07-16／17: excess＋A/S before sat (lane B; SimLoop still runs CONSUME later).
	assert(_loaded, "PopulationModel.daily_step before load")
	var errors: Array = []
	var season: int = _season_of_day(day)
	if _last_flow_season >= 0 and season > _last_flow_season:
		_season_flow_settled[_last_flow_season] = true
	_last_flow_season = season
	var ports: Array = _ports.keys()
	ports.sort()
	var timing_ports := Timing17109.begin()
	for pid_v in ports:
		_daily_port(String(pid_v), day, season, errors)
	Timing17109.end_day(day, "PopulationModel.daily_step/_daily_port", timing_ports)
	if _is_season_last_day(day):
		_season_flow_settled[season] = true
	return errors


func flush_signals() -> void:
	for pid in _pending_pop_ports:
		population_changed.emit(StringName(String(pid)))
	for pid2 in _pending_sat_ports:
		satisfaction_changed.emit(StringName(String(pid2)))
	_pending_pop_ports = []
	_pending_sat_ports = []


func _daily_port(port_id: String, day: int, season: int, errors: Array) -> void:
	var timing_step := Timing17109.begin()
	var p: PortPop = _ensure_port(port_id)
	_draw_seq_by_purpose = {}
	# ① S0
	var s0_poor: int = p.poor
	var s0_cit: int = p.citizen
	var s0_rich: int = p.rich
	var s0_beg: int = p.beggar
	var s0_sat_p: int = p.sat_poor
	var s0_sat_c: int = p.sat_citizen
	var s0_sat_r: int = p.sat_rich
	# FRM-SYS07-14／D-63e: one full local placement before first movers (S0 counts).
	Timing17109.end_day(day, "PopulationModel._daily_port/prepare", timing_step)
	timing_step = Timing17109.begin()
	_sync_port_residences(port_id, day, errors)
	Timing17109.end_day(day, "PopulationModel._daily_port/_sync_port_residences", timing_step)
	if not bool(_opening_placed.get(port_id, false)):
		timing_step = Timing17109.begin()
		_opening_place_full(port_id, p, day, errors)
		Timing17109.end_day(day, "PopulationModel._daily_port/_opening_place_full", timing_step)
		_opening_placed[port_id] = true
	# FRM-SYS07-16／17: abundance／scarcity／excess before satisfaction.
	timing_step = Timing17109.begin()
	var as_state: Dictionary = _apply_abund_scarce_excess(port_id, errors)
	Timing17109.end_day(day, "PopulationModel._daily_port/_apply_abund_scarce_excess", timing_step)
	# ② sat targets + inertia
	timing_step = Timing17109.begin()
	_update_satisfaction(p, port_id, errors)
	Timing17109.end_day(day, "PopulationModel._daily_port/_update_satisfaction", timing_step)
	_pending_sat_ports.append(port_id)
	# ③ streaks (use updated sat)
	timing_step = Timing17109.begin()
	_update_streaks(p)
	Timing17109.end_day(day, "PopulationModel._daily_port/_update_streaks", timing_step)
	# ④ flows from S0
	timing_step = Timing17109.begin()
	var flows: Dictionary = _compute_flows(
		port_id, p, s0_poor, s0_cit, s0_rich, s0_beg, s0_sat_p, s0_sat_c, s0_sat_r, as_state
	)
	Timing17109.end_day(day, "PopulationModel._daily_port/_compute_flows", timing_step)
	timing_step = Timing17109.begin()
	_accumulate_season_flows(season, port_id, flows)
	Timing17109.end_day(day, "PopulationModel._daily_port/_accumulate_season_flows", timing_step)
	# ⑤ apply once
	timing_step = Timing17109.begin()
	p.beggar = p.beggar + int(flows["in"]) - int(flows["out_beg"])
	p.poor = (
		p.poor
		- int(flows["up1"])
		+ int(flows["dn1"])
		- int(flows["out_poor"])
	)
	p.citizen = (
		p.citizen
		+ int(flows["up1"])
		- int(flows["up2"])
		+ int(flows["dn2"])
		- int(flows["dn1"])
	)
	p.rich = p.rich + int(flows["up2"]) - int(flows["dn2"])
	_clamp_nonneg(p, port_id, errors)
	Timing17109.end_day(day, "PopulationModel._daily_port/apply_and_clamp", timing_step)
	# FRM-03／OQ-13w: release workers whose workshops vanished (e.g. demolish).
	timing_step = Timing17109.begin()
	var lost_poor: int = _apply_lost_workshop_workers(port_id, p)
	Timing17109.end_day(day, "PopulationModel._daily_port/_apply_lost_workshop_workers", timing_step)
	# FRM-03／Q-07a: residents over job_cap → citizen via PF-5 → beggar (gradual).
	## A15（D-89c）: citizen→poor→beggar rewrite deferred — keep current path; see gaps.md.
	timing_step = Timing17109.begin()
	var overflow_cit: int = _apply_job_cap_overflow(port_id, p, s0_cit)
	Timing17109.end_day(day, "PopulationModel._daily_port/_apply_job_cap_overflow", timing_step)
	# ⑥ hire
	timing_step = Timing17109.begin()
	var hired_poor: int = _hire_workers(port_id, p)
	Timing17109.end_day(day, "PopulationModel._daily_port/_hire_workers", timing_step)
	# ⑦ incremental placement — movers only (FRM-SYS07-12／OQ-13j／D-63e)
	## A14（D-89c）: employed-poor leave worker deduction deferred — see gaps.md.
	timing_step = Timing17109.begin()
	_place_movers(
		port_id,
		day,
		int(flows["out_poor"]) + lost_poor,
		overflow_cit,
		int(flows["dn2"]),
		int(flows["dn1"]),
		int(flows["up1"]),
		int(flows["up2"]),
		hired_poor
	)
	Timing17109.end_day(day, "PopulationModel._daily_port/_place_movers", timing_step)
	_pending_pop_ports.append(port_id)


func _update_satisfaction(p: PortPop, port_id: String, errors: Array) -> void:
	var scale: int = Params.get_int(PRM_SAT_SCALE)
	var step: int = Params.get_int(PRM_SAT_MAX_STEP)
	p.sat_poor = _step_sat(
		p.sat_poor, _target_sat(port_id, CLASS_POOR, true, errors), step, scale
	)
	p.sat_citizen = _step_sat(
		p.sat_citizen, _target_sat(port_id, CLASS_CITIZEN, false, errors), step, scale
	)
	p.sat_rich = _step_sat(
		p.sat_rich, _target_sat(port_id, CLASS_RICH, false, errors), step, scale
	)


func _target_sat(port_id: String, clazz: StringName, is_poor: bool, errors: Array) -> int:
	var scale: int = Params.get_int(PRM_SAT_SCALE)
	var inp: float = _sat_input.satisfaction_input(StringName(port_id), clazz)
	## A16／C-06: out-of-range sat_input → collect error, then use bounded value for the day.
	if inp < 0.0 or inp > 1.0:
		errors.append(
			_err(ERR_SYS07_08, "sat_input", inp, "satisfaction_input out of [0,1]")
		)
		if inp < 0.0:
			inp = 0.0
		if inp > 1.0:
			inp = 1.0
	var temple_lv: int = 0
	var alms_lv: int = 0
	if BuildingEconomy.is_loaded():
		temple_lv = BuildingEconomy.public_level(StringName(port_id), CB_TEMPLE)
		alms_lv = BuildingEconomy.public_level(StringName(port_id), CB_ALMS)
	var bonus := 0
	var temple: Array = Params.get_value(PRM_TEMPLE)
	if temple_lv >= 1:
		if temple_lv <= temple.size():
			bonus = int(temple[temple_lv - 1])
		else:
			errors.append(
				_err(ERR_SYS07_08, PRM_TEMPLE, temple_lv, "temple level above TEMPLE_BONUS length")
			)
	var t: int = mini(
		scale, floori(AmountQuantize.quantize_amount(inp * float(scale))) + bonus
	)
	if is_poor:
		var alms: Array = Params.get_value(PRM_ALMS)
		var floor_v := 0
		if alms_lv >= 1:
			if alms_lv <= alms.size():
				floor_v = int(alms[alms_lv - 1])
			else:
				errors.append(
					_err(ERR_SYS07_08, PRM_ALMS, alms_lv, "alms level above ALMS_FLOOR length")
				)
		if t < floor_v:
			t = floor_v
	return t


func _step_sat(sat: int, target: int, step: int, scale: int) -> int:
	## FRM-SYS07-02: inertia toward target; result bounded to [0, SAT_SCALE] by formula.
	if sat < 0:
		sat = target # OQ-13l first day
	var delta: int = target - sat
	if delta == 0:
		return sat
	var move: int = mini(absi(delta), step)
	if delta < 0:
		move = 0 - move
	var out: int = sat + move
	if out < 0:
		out = 0
	if out > scale:
		out = scale
	return out


func _update_streaks(p: PortPop) -> void:
	if p.sat_poor >= Params.get_int(PRM_SAT_UP1_MIN):
		p.streak_up1 = p.streak_up1 + 1
	else:
		p.streak_up1 = 0
	if p.sat_citizen >= Params.get_int(PRM_SAT_UP2_MIN):
		p.streak_up2 = p.streak_up2 + 1
	else:
		p.streak_up2 = 0


func _compute_flows(
	port_id: String,
	p: PortPop,
	s0_poor: int,
	s0_cit: int,
	s0_rich: int,
	s0_beg: int,
	s0_sat_p: int,
	s0_sat_c: int,
	s0_sat_r: int,
	as_state: Dictionary = {}
) -> Dictionary:
	var days_pw: int = Params.get_int(PRM_DAYS_PER_WEEK)
	var rate_scale: int = Params.get_int(PRM_RATE_SCALE)
	var denom: int = rate_scale * days_pw
	var beds: int = housing_capacity(StringName(port_id))
	var residents0: int = s0_poor + s0_cit + s0_rich
	var free_beds: int = beds - residents0
	if free_beds < 0:
		free_beds = 0
	var cap: int = (
		(residents0 * Params.get_int(PRM_UNEMP_CAP)) / rate_scale if rate_scale > 0 else 0
	)
	# weighted avg from S0 sats
	var wavg := 0
	if residents0 > 0:
		wavg = floori(
			float(s0_poor * s0_sat_p + s0_cit * s0_sat_c + s0_rich * s0_sat_r) / float(residents0)
		)
	var a_poor: int = int(as_state.get("A_POOR", 0))
	var a_cit: int = int(as_state.get("A_CITIZEN", 0))
	var a_rich: int = int(as_state.get("A_RICH", 0))
	var s_poor: int = int(as_state.get("S_POOR", 0))
	var s_cit: int = int(as_state.get("S_CITIZEN", 0))
	var s_rich: int = int(as_state.get("S_RICH", 0))
	# PF-1
	var flow_in := 0
	if wavg >= Params.get_int(PRM_SAT_IN_MIN) and free_beds > 0 and s0_beg < cap:
		var base_in: int = mini(free_beds, cap - s0_beg)
		var rate1: int = _rate_with_bonus(Params.get_int(PRM_PF1), a_poor)
		flow_in = _moved(p, "acc_in", base_in, rate1, denom)
	# PF-2
	var flow_up1 := 0
	if (
		p.streak_up1 >= Params.get_int(PRM_UP1_STREAK)
		and _active_tier_workshops(port_id, WORKSHOP_TIER_CITIZEN) >= Params.get_int(PRM_TIER2)
	):
		var rate2: int = _rate_with_bonus(Params.get_int(PRM_PF2), a_cit)
		flow_up1 = _moved(p, "acc_up1", s0_poor, rate2, denom)
	# PF-3
	var flow_up2 := 0
	var academy_ok: bool = (
		BuildingEconomy.is_loaded()
		and BuildingEconomy.public_level(StringName(port_id), CB_ACADEMY) > 0
		and BuildingEconomy.public_level(StringName(port_id), CB_GUILD) > 0
	)
	if p.streak_up2 >= Params.get_int(PRM_UP2_STREAK) and (
		_active_tier_workshops(port_id, WORKSHOP_TIER_RICH) >= Params.get_int(PRM_TIER3) or academy_ok
	):
		## A16／D-84c／FRM-SYS07-07: academy level 0 → mult = 1000／1000（no boost）.
		var amult: Array = Params.get_value(PRM_ACADEMY)
		var academy_lv: int = 0
		if BuildingEconomy.is_loaded():
			academy_lv = BuildingEconomy.public_level(StringName(port_id), CB_ACADEMY)
		var mult: int = ACADEMY_MULT_UNIT
		if academy_lv >= 1 and amult.size() > 0:
			mult = int(amult[mini(academy_lv, amult.size()) - 1])
		var rate3: int = (Params.get_int(PRM_PF3) * mult) / ACADEMY_MULT_UNIT
		rate3 = _rate_with_bonus(rate3, a_rich)
		flow_up2 = _moved(p, "acc_up2", s0_cit, rate3, denom)
	# PF-4 / PF-5 — scarcity multiplies only when already triggered (FRM-SYS07-17).
	var flow_dn2 := 0
	if s0_sat_r < Params.get_int(PRM_SAT_DOWN_MAX):
		var rate4: int = _rate_with_bonus(Params.get_int(PRM_PF4), s_rich)
		flow_dn2 = _moved(p, "acc_dn2", s0_rich, rate4, denom)
	var flow_dn1 := 0
	if s0_sat_c < Params.get_int(PRM_SAT_DOWN_MAX):
		var rate5: int = _rate_with_bonus(Params.get_int(PRM_PF5), s_cit)
		flow_dn1 = _moved(p, "acc_dn1", s0_cit, rate5, denom)
	# PF-6
	var flow_out_beg := 0
	var flow_out_poor := 0
	var out_max: int = Params.get_int(PRM_SAT_OUT_MAX)
	if s0_sat_p < out_max or s0_beg > cap:
		var base_beg: int = 0
		if s0_sat_p < out_max:
			base_beg = s0_beg
		base_beg = maxi(base_beg, s0_beg - cap)
		var rate6b: int = _rate_with_bonus(Params.get_int(PRM_PF6_BEGGAR), s_poor)
		flow_out_beg = _moved(p, "acc_out_beg", base_beg, rate6b, denom)
	if s0_beg == 0:
		var base_poor := 0
		if s0_sat_p < out_max:
			base_poor = s0_poor
		var overflow: int = maxi(0, residents0 - beds)
		base_poor = maxi(base_poor, overflow)
		var rate6: int = _rate_with_bonus(Params.get_int(PRM_PF6), s_poor)
		flow_out_poor = _moved(p, "acc_out_poor", base_poor, rate6, denom)
	return {
		"in": flow_in,
		"up1": flow_up1,
		"up2": flow_up2,
		"dn1": flow_dn1,
		"dn2": flow_dn2,
		"out_beg": flow_out_beg,
		"out_poor": flow_out_poor,
	}


func _moved(p: PortPop, acc_key: String, base: int, rate_wk: int, denom: int) -> int:
	## FRM-SYS07-11／A16: integer floor division (non-negative).
	if base <= 0 or rate_wk <= 0 or denom <= 0:
		return 0
	## FRM-SYS07-05..10: product checked before ÷ (int64 path in GDScript).
	var product: int = base * rate_wk
	var acc: int = int(p.acc.get(acc_key, 0)) + product
	var moved: int = acc / denom
	if moved > base:
		moved = base
	acc = acc - moved * denom
	p.acc[acc_key] = acc
	return moved


func _rate_with_bonus(rate_wk: int, class_as_ppm: int) -> int:
	## FRM-SYS07-16／17: rate × (PPM ＋ BONUS × A÷PPM) ÷ PPM. BONUS＝0 → identity.
	if rate_wk <= 0:
		return 0
	if not Params.has_prm(StringName(PRM_ABUND_BONUS)) or not Params.has_prm(StringName(PRM_PPM_SCALE)):
		return rate_wk
	var bonus_max: int = Params.get_int(PRM_ABUND_BONUS)
	var ppm: int = Params.get_int(PRM_PPM_SCALE)
	if ppm <= 0 or bonus_max <= 0 or class_as_ppm <= 0:
		return rate_wk
	var factor_num: int = ppm + (bonus_max * class_as_ppm) / ppm
	return (rate_wk * factor_num) / ppm


func _apply_abund_scarce_excess(port_id: String, errors: Array) -> Dictionary:
	## FRM-SYS07-16／17: per-good a/s, class baskets, EXCESS_CONSUME transfers.
	var out := {
		"A_POOR": 0,
		"A_CITIZEN": 0,
		"A_RICH": 0,
		"S_POOR": 0,
		"S_CITIZEN": 0,
		"S_RICH": 0,
	}
	if not Params.has_prm(StringName(PRM_ABUND_START)):
		return out
	if not GoodsLedger.is_loaded() or not GoodCatalog.is_loaded():
		return out
	if not DemandModel.is_loaded() and not DemandModel.has_potential_demand_provider():
		return out
	var start_w: int = Params.get_int(PRM_ABUND_START)
	var full_w: int = Params.get_int(PRM_ABUND_FULL)
	var scarce_w: int = Params.get_int(PRM_SCARCE_START)
	var excess_ppm: int = Params.get_int(PRM_EXCESS_RATE)
	var ppm: int = Params.get_int(PRM_PPM_SCALE)
	if ppm <= 0 or full_w <= start_w:
		errors.append(
			_err(ERR_SYS07_08, PRM_ABUND_FULL, full_w, "ABUND_FULL_WEEKS must be > ABUND_START_WEEKS")
		)
		return out
	var a_by_good: Dictionary = {}
	var s_by_good: Dictionary = {}
	var good_ids: Array = []
	for gid_v in GoodCatalog.all_ids():
		good_ids.append(String(gid_v))
	good_ids.sort()
	for good_s in good_ids:
		var good_sn: StringName = StringName(good_s)
		var demand: int = DemandModel.weekly_potential_demand(StringName(port_id), good_sn)
		var stock: int = GoodsLedger.get_qty(GoodsLedger.make_market(port_id), good_sn)
		var a_g: int = 0
		var s_g: int = 0
		if demand > 0:
			var start_stock: int = start_w * demand
			var full_stock: int = full_w * demand
			var scarce_stock: int = scarce_w * demand
			if stock <= start_stock:
				a_g = 0
			elif stock >= full_stock:
				a_g = ppm
			else:
				a_g = floori(float((stock - start_stock) * ppm) / float(full_stock - start_stock))
			if stock >= scarce_stock:
				s_g = 0
			elif stock <= 0:
				s_g = ppm
			else:
				s_g = floori(float((scarce_stock - stock) * ppm) / float(scarce_stock))
			## Excess consume: over START weeks of demand (FRM-SYS07-16).
			var over: int = stock - start_stock
			if over > 0 and excess_ppm > 0:
				var x: int = mini(over, floori(float(over * excess_ppm) / float(ppm)))
				if x > 0:
					var rc: int = GoodsLedger.transfer(
						GoodsLedger.make_market(port_id),
						GoodsLedger.make_external(),
						good_sn,
						x,
						GoodsLedger.REASON_EXCESS_CONSUME,
						REQUESTER_SYS07
					)
					if rc == 0:
						errors.append(
							_err(
								ERR_SYS07_08,
								"EXCESS_CONSUME",
								GoodsLedger.last_error(),
								"excess consume transfer failed"
							)
						)
		a_by_good[good_s] = a_g
		s_by_good[good_s] = s_g
	out["A_POOR"] = _class_basket_ppm(CLASS_POOR, a_by_good)
	out["A_CITIZEN"] = _class_basket_ppm(CLASS_CITIZEN, a_by_good)
	out["A_RICH"] = _class_basket_ppm(CLASS_RICH, a_by_good)
	out["S_POOR"] = _class_basket_ppm(CLASS_POOR, s_by_good)
	out["S_CITIZEN"] = _class_basket_ppm(CLASS_CITIZEN, s_by_good)
	out["S_RICH"] = _class_basket_ppm(CLASS_RICH, s_by_good)
	return out


func _class_basket_ppm(clazz: StringName, by_good: Dictionary) -> int:
	## A_k／S_k = Σ w×v ÷ Σ w (satisfaction_weights; good_id asc).
	if not DemandModel.is_loaded():
		return 0
	var w_sum: int = DemandModel.sat_weight_sum(clazz)
	if w_sum <= 0:
		return 0
	var keys: Array = by_good.keys()
	keys.sort()
	var acc: int = 0
	for g_v in keys:
		var g: String = String(g_v)
		var w: int = DemandModel.sat_weight_pct(clazz, StringName(g))
		if w <= 0:
			continue
		acc = acc + w * int(by_good[g])
	return floori(float(acc) / float(w_sum))


func _accumulate_season_flows(season: int, port_id: String, flows: Dictionary) -> void:
	var key: String = _season_flow_key(season, port_id)
	if not _season_flow_acc.has(key):
		_season_flow_acc[key] = {
			FLOW_KEY_PF1: 0,
			FLOW_KEY_PF2: 0,
			FLOW_KEY_PF3: 0,
			FLOW_KEY_PF4: 0,
			FLOW_KEY_PF5: 0,
			FLOW_KEY_PF6: 0,
		}
	var bucket: Dictionary = _season_flow_acc[key]
	bucket[FLOW_KEY_PF1] = int(bucket[FLOW_KEY_PF1]) + int(flows.get("in", 0))
	bucket[FLOW_KEY_PF2] = int(bucket[FLOW_KEY_PF2]) + int(flows.get("up1", 0))
	bucket[FLOW_KEY_PF3] = int(bucket[FLOW_KEY_PF3]) + int(flows.get("up2", 0))
	bucket[FLOW_KEY_PF4] = int(bucket[FLOW_KEY_PF4]) + int(flows.get("dn2", 0))
	bucket[FLOW_KEY_PF5] = int(bucket[FLOW_KEY_PF5]) + int(flows.get("dn1", 0))
	bucket[FLOW_KEY_PF6] = (
		int(bucket[FLOW_KEY_PF6]) + int(flows.get("out_beg", 0)) + int(flows.get("out_poor", 0))
	)
	_season_flow_acc[key] = bucket


func _season_flow_key(season: int, port_id: String) -> String:
	return "%d|%s" % [season, port_id]


func _season_of_day(day: int) -> int:
	if day < 1:
		return 0
	var dps: int = 1
	if Params.has_prm(StringName(PRM_DAYS_PER_SEASON)):
		dps = maxi(1, Params.get_int(PRM_DAYS_PER_SEASON))
	return floori(float(day - 1) / float(dps))


func _is_season_last_day(day: int) -> bool:
	if day < 1:
		return false
	var dps: int = 1
	if Params.has_prm(StringName(PRM_DAYS_PER_SEASON)):
		dps = maxi(1, Params.get_int(PRM_DAYS_PER_SEASON))
	return ((day - 1) % dps) + 1 == dps


func _active_tier_workshops(port_id: String, tier: int) -> int:
	if not BuildingEconomy.is_loaded():
		return 0
	var n := 0
	for bld_v in BuildingEconomy.workplaces(StringName(port_id)):
		var bld: Building = bld_v
		var def: BuildingDef = BuildingEconomy.get_building_def(StringName(bld.type))
		if def == null:
			continue
		if def.tier != tier:
			continue
		if workers(bld.building_id) >= 1:
			n = n + 1
	return n


func release_workshop_workers(port_id: StringName, ws_id: StringName) -> void:
	## Called from BuildingEconomy.demolish (OQ-13w); applied on next daily_step via queue.
	assert(_loaded, "PopulationModel.release_workshop_workers before load")
	var n: int = workers(ws_id)
	if n <= 0:
		_workers.erase(String(ws_id))
		return
	_workers[String(ws_id)] = 0
	var p: PortPop = _ensure_port(String(port_id))
	p.pending_release_workers = p.pending_release_workers + n


func _apply_lost_workshop_workers(port_id: String, p: PortPop) -> int:
	## OQ-13w／TST-SYS07-08: queued demolish releases → poor become beggars.
	## Citizen shortfall is gradual via PF-5 (FRM-03／Q-07a), not instant.
	var hh: int = Params.get_int(PRM_HH)
	if hh <= 0 or p.pending_release_workers <= 0:
		return 0
	var people: int = p.pending_release_workers * hh
	p.pending_release_workers = 0
	var take: int = mini(people, p.poor)
	p.poor = p.poor - take
	p.beggar = p.beggar + take
	return take


func _apply_job_cap_overflow(port_id: String, p: PortPop, s0_cit: int) -> int:
	## FRM-03／Q-07a／TST-SYS07-18: residents > job_cap → citizen @ PF-5 → beggar.
	var job_cap: int = job_capacity(StringName(port_id))
	var residents: int = p.poor + p.citizen + p.rich
	var excess: int = residents - job_cap
	if excess <= 0 or p.citizen <= 0:
		return 0
	var days_pw: int = Params.get_int(PRM_DAYS_PER_WEEK)
	var rate_scale: int = Params.get_int(PRM_RATE_SCALE)
	var denom: int = rate_scale * days_pw
	var base_cit: int = mini(s0_cit, p.citizen)
	var flow: int = _moved(p, "acc_job_overflow", base_cit, Params.get_int(PRM_PF5), denom)
	flow = mini(flow, excess)
	flow = mini(flow, p.citizen)
	if flow <= 0:
		return 0
	p.citizen = p.citizen - flow
	p.beggar = p.beggar + flow
	return flow


func _hire_workers(port_id: String, p: PortPop) -> int:
	if not BuildingEconomy.is_loaded():
		return 0
	var hh: int = Params.get_int(PRM_HH)
	if hh <= 0:
		return 0
	var beds: int = housing_capacity(StringName(port_id))
	var residents: int = p.poor + p.citizen + p.rich
	var free_beds: int = beds - residents
	if free_beds < 0:
		free_beds = 0
	var slots: Array = [] ## {id, need}
	var total_need := 0
	for bld_v in BuildingEconomy.workplaces(StringName(port_id)):
		var bld: Building = bld_v
		var def: BuildingDef = BuildingEconomy.get_building_def(StringName(bld.type))
		if def == null:
			continue
		var have: int = workers(bld.building_id)
		var need: int = def.max_workers - have
		if need > 0:
			slots.append({"id": bld.building_id, "need": need})
			total_need = total_need + need
	var h: int = mini(p.beggar / hh, free_beds / hh)
	h = mini(h, total_need)
	if h <= 0:
		return 0
	# A16／FRM-SYS05-12: largest remainder in integers; tie → ws_id asc (C-08).
	var assigned: Dictionary = {}
	var sum_need: int = maxi(1, total_need)
	var allocated := 0
	var rems: Array = []
	for s in slots:
		var need_i: int = int(s["need"])
		var base_a: int = (h * need_i) / sum_need
		var rem_i: int = (h * need_i) % sum_need
		assigned[s["id"]] = base_a
		allocated = allocated + base_a
		rems.append({"id": s["id"], "rem": rem_i})
	var rem: int = h - allocated
	rems.sort_custom(func(a, b):
		var ra: int = int(a["rem"])
		var rb: int = int(b["rem"])
		if ra != rb:
			return ra > rb
		return String(a["id"]) < String(b["id"])
	)
	for i in range(rem):
		if i >= rems.size():
			break
		var idv: StringName = rems[i]["id"]
		assigned[idv] = int(assigned.get(idv, 0)) + 1
	var hired_people := 0
	var id_keys: Array = assigned.keys()
	id_keys.sort()
	for id_k in id_keys:
		var add: int = int(assigned[id_k])
		if add <= 0:
			continue
		_workers[String(id_k)] = workers(StringName(String(id_k))) + add
		p.beggar = p.beggar - add * hh
		p.poor = p.poor + add * hh
		hired_people = hired_people + add * hh
	return hired_people


## FRM-SYS07-12 purposes (D-63e／WP-51): place_in / place_up / place_dn
## (replaced legacy place_poor／place_citizen／place_rich full re-place).
const PURPOSE_IN := "place_in"
const PURPOSE_UP := "place_up"
const PURPOSE_DN := "place_dn"


func _sync_port_residences(port_id: String, day: int, errors: Array) -> void:
	## Keep persistent local occupants; add new residences; demolish → rehouse (OQ-13p／res_id asc).
	if not BuildingEconomy.is_loaded():
		return
	var house_cap: int = Params.get_int(PRM_HOUSE_CAP)
	var res_list: Array = BuildingEconomy.residences(StringName(port_id))
	var live: Dictionary = {} ## res_id → true
	var ids: Array = []
	for bld_v in res_list:
		var bld: Building = bld_v
		var rid: String = String(bld.building_id)
		live[rid] = true
		ids.append(rid)
		if not _residents.has(rid):
			var ring := 1
			var slot: Slot = BuildingEconomy.get_slot(bld.slot_id)
			if slot != null:
				ring = maxi(1, slot.ring)
			_residents[rid] = {
				"poor": 0,
				"citizen": 0,
				"rich": 0,
				"ring": ring,
				"cap": house_cap,
				"port": port_id,
			}
		else:
			var r0: Dictionary = _residents[rid]
			r0["port"] = port_id
			r0["cap"] = house_cap
	ids.sort()
	# Demolished / gone residences previously tracked for this port (res_id asc).
	var old_ids: Array = _port_res_ids.get(port_id, [])
	var displaced_poor := 0
	var displaced_cit := 0
	var displaced_rich := 0
	for oid_v in old_ids:
		var oid: String = String(oid_v)
		if live.has(oid):
			continue
		if not _residents.has(oid):
			continue
		var gone: Dictionary = _residents[oid]
		displaced_poor = displaced_poor + int(gone.get("poor", 0))
		displaced_cit = displaced_cit + int(gone.get("citizen", 0))
		displaced_rich = displaced_rich + int(gone.get("rich", 0))
		_residents.erase(oid)
	_port_res_ids[port_id] = ids
	# Rehouse displaced via 移入 lottery; A17: unplaced → ERR (C-06).
	for _i in range(displaced_rich):
		if not _place_one_in(port_id, day, "rich"):
			errors.append(
				_err(ERR_SYS07_09, "residence", port_id, "no bed for displaced rich")
			)
	for _j in range(displaced_cit):
		if not _place_one_in(port_id, day, "citizen"):
			errors.append(
				_err(ERR_SYS07_09, "residence", port_id, "no bed for displaced citizen")
			)
	for _k in range(displaced_poor):
		if not _place_one_in(port_id, day, "poor"):
			errors.append(
				_err(ERR_SYS07_09, "residence", port_id, "no bed for displaced poor")
			)


func _opening_place_full(port_id: String, p: PortPop, day: int, errors: Array) -> void:
	## FRM-SYS07-14 once: place all housed classes with FRM-SYS07-12 移入 keys (local only).
	## A13: draw_seq 0..n-1 across poor→citizen→rich; A17: bed shortfall → ERR.
	_clear_port_occupants(port_id)
	_draw_seq_by_purpose = {}
	var timing_step := Timing17109.begin()
	for _i in range(p.poor):
		if not _place_one_in(port_id, day, "poor"):
			errors.append(
				_err(ERR_SYS07_09, "residence", port_id, "opening place: no bed for poor")
			)
	Timing17109.end_day(day, "PopulationModel._opening_place_full/poor_placement_loop", timing_step)
	timing_step = Timing17109.begin()
	for _j in range(p.citizen):
		if not _place_one_in(port_id, day, "citizen"):
			errors.append(
				_err(ERR_SYS07_09, "residence", port_id, "opening place: no bed for citizen")
			)
	Timing17109.end_day(day, "PopulationModel._opening_place_full/citizen_placement_loop", timing_step)
	timing_step = Timing17109.begin()
	for _k in range(p.rich):
		if not _place_one_in(port_id, day, "rich"):
			errors.append(
				_err(ERR_SYS07_09, "residence", port_id, "opening place: no bed for rich")
			)
	Timing17109.end_day(day, "PopulationModel._opening_place_full/rich_placement_loop", timing_step)


func _clear_port_occupants(port_id: String) -> void:
	var ids: Array = _port_res_ids.get(port_id, [])
	for rid_v in ids:
		var rid: String = String(rid_v)
		if not _residents.has(rid):
			continue
		var r: Dictionary = _residents[rid]
		r["poor"] = 0
		r["citizen"] = 0
		r["rich"] = 0


func _place_movers(
	port_id: String,
	day: int,
	out_poor: int,
	out_citizen: int,
	dn2: int,
	dn1: int,
	up1: int,
	up2: int,
	in_poor: int
) -> void:
	## FRM-SYS07-12／OQ-13j／A13: one lottery per mover with per-purpose draw_seq.
	for _a in range(maxi(0, out_poor)):
		_remove_one(port_id, day, "poor", PURPOSE_DN)
	for _b in range(maxi(0, out_citizen)):
		_remove_one(port_id, day, "citizen", PURPOSE_DN)
	for _c in range(maxi(0, dn2)):
		_class_shift(port_id, day, "rich", "citizen", PURPOSE_DN)
	for _d in range(maxi(0, dn1)):
		_class_shift(port_id, day, "citizen", "poor", PURPOSE_DN)
	for _e in range(maxi(0, up1)):
		_class_shift(port_id, day, "poor", "citizen", PURPOSE_UP)
	for _f in range(maxi(0, up2)):
		_class_shift(port_id, day, "citizen", "rich", PURPOSE_UP)
	for _g in range(maxi(0, in_poor)):
		_place_one_in(port_id, day, "poor")


func _local_res_ids(port_id: String) -> Array:
	var ids: Array = _port_res_ids.get(port_id, [])
	# Defensive copy＋sort (ids already sorted at sync; keep deterministic).
	var out: Array = ids.duplicate()
	out.sort()
	return out


func _ring_weight(ring: int, lambda: float) -> float:
	var w: float = exp(0.0 - lambda * float(ring - 1))
	if w <= 0.0:
		w = RING_WEIGHT_FLOOR
	return w


func _next_draw_seq(purpose: String) -> int:
	## A13／D-83a: nth draw today for this purpose (from 0).
	var n: int = int(_draw_seq_by_purpose.get(purpose, 0))
	_draw_seq_by_purpose[purpose] = n + 1
	return n


func _draw_u(port_id: String, day: int, res_id: String, purpose: String, draw_seq: int) -> float:
	var timing_step := Timing17109.begin()
	var u_seed: int = Rng.derive_seed(_seed, day, port_id, res_id, purpose, draw_seq)
	var u_pair: Array = Rng.next(u_seed)
	var rate_scale: int = Params.get_int(PRM_RATE_SCALE)
	var u: float = float(absi(int(u_pair[1]) % rate_scale)) / float(rate_scale)
	if u <= 0.0:
		u = U_UNIT_FLOOR
	Timing17109.end_day(day, "PopulationModel._draw_u", timing_step)
	return u


func _place_one_in(port_id: String, day: int, clazz: String) -> bool:
	## 移入：weight 1/w → score = u^(1/(1/w)) = u^w among residences with free beds.
	var timing_total := Timing17109.begin()
	var lambda: float = Params.get_float(PRM_LAMBDA)
	var draw_seq: int = _next_draw_seq(PURPOSE_IN)
	var best_id := ""
	var best_score: float = SCORE_SENTINEL_MIN
	var timing_step := Timing17109.begin()
	var local_ids: Array = _local_res_ids(port_id)
	Timing17109.end_day(day, "PopulationModel._place_one_in/_local_res_ids", timing_step)
	timing_step = Timing17109.begin()
	for rid_v in local_ids:
		var rid: String = String(rid_v)
		var r: Dictionary = _residents[rid]
		var used: int = int(r["poor"]) + int(r["citizen"]) + int(r["rich"])
		if used >= int(r["cap"]):
			continue
		var w: float = _ring_weight(int(r["ring"]), lambda)
		var u: float = _draw_u(port_id, day, rid, PURPOSE_IN, draw_seq)
		var score: float = pow(u, w)
		if score > best_score:
			best_score = score
			best_id = rid
	Timing17109.end_day(day, "PopulationModel._place_one_in/candidate_scan", timing_step)
	if best_id == "":
		Timing17109.end_day(day, "PopulationModel._place_one_in", timing_total)
		return false
	var bucket: Dictionary = _residents[best_id]
	bucket[clazz] = int(bucket[clazz]) + 1
	Timing17109.end_day(day, "PopulationModel._place_one_in", timing_total)
	return true


func _pick_residence_with_class(
	port_id: String, day: int, clazz: String, purpose: String
) -> String:
	## Upgrade: u^(1/w); downgrade／leave: u^w (FRM-SYS07-12). A13: one draw_seq per mover.
	var lambda: float = Params.get_float(PRM_LAMBDA)
	var draw_seq: int = _next_draw_seq(purpose)
	var best_id := ""
	var best_score: float = SCORE_SENTINEL_MIN
	var is_up: bool = purpose == PURPOSE_UP
	for rid_v in _local_res_ids(port_id):
		var rid: String = String(rid_v)
		var r: Dictionary = _residents[rid]
		if int(r.get(clazz, 0)) <= 0:
			continue
		var w: float = _ring_weight(int(r["ring"]), lambda)
		var u: float = _draw_u(port_id, day, rid, purpose, draw_seq)
		var score: float
		if is_up:
			score = pow(u, 1.0 / w)
		else:
			score = pow(u, w)
		if score > best_score:
			best_score = score
			best_id = rid
	return best_id


func _remove_one(port_id: String, day: int, clazz: String, purpose: String) -> bool:
	var rid: String = _pick_residence_with_class(port_id, day, clazz, purpose)
	if rid == "":
		return false
	var r: Dictionary = _residents[rid]
	r[clazz] = int(r[clazz]) - 1
	return true


func _class_shift(
	port_id: String, day: int, from_c: String, to_c: String, purpose: String
) -> bool:
	var rid: String = _pick_residence_with_class(port_id, day, from_c, purpose)
	if rid == "":
		return false
	var r: Dictionary = _residents[rid]
	r[from_c] = int(r[from_c]) - 1
	r[to_c] = int(r[to_c]) + 1
	return true


func _clamp_nonneg(p: PortPop, port_id: String, errors: Array) -> void:
	## A16／C-06: negative after apply → collect error then zero (must not stay negative).
	if p.poor < 0:
		errors.append(_err(ERR_SYS07_01, "poor", p.poor, "negative after flow apply"))
		p.poor = 0
	if p.citizen < 0:
		errors.append(_err(ERR_SYS07_01, "citizen", p.citizen, "negative after flow apply"))
		p.citizen = 0
	if p.rich < 0:
		errors.append(_err(ERR_SYS07_01, "rich", p.rich, "negative after flow apply"))
		p.rich = 0
	if p.beggar < 0:
		errors.append(_err(ERR_SYS07_01, "beggar", p.beggar, "negative after flow apply"))
		p.beggar = 0
	var _pid: String = port_id # keep signature used for diagnostics


func _validate_params() -> Array:
	var errors: Array = []
	var required: Array = [
		PRM_SAT_SCALE,
		PRM_SAT_MAX_STEP,
		PRM_SAT_IN_MIN,
		PRM_SAT_UP1_MIN,
		PRM_SAT_UP2_MIN,
		PRM_SAT_DOWN_MAX,
		PRM_SAT_OUT_MAX,
		PRM_UP1_STREAK,
		PRM_UP2_STREAK,
		PRM_RATE_SCALE,
		PRM_PF1,
		PRM_PF2,
		PRM_PF3,
		PRM_PF4,
		PRM_PF5,
		PRM_PF6,
		PRM_PF6_BEGGAR,
		PRM_UNEMP_CAP,
		PRM_HH,
		PRM_HOUSE_CAP,
		PRM_TIER2,
		PRM_TIER3,
		PRM_LAMBDA,
		PRM_TEMPLE,
		PRM_ALMS,
		PRM_ACADEMY,
		PRM_LOOK_MANSION,
		PRM_LOOK_TILE,
		PRM_ABUND_START,
		PRM_ABUND_FULL,
		PRM_EXCESS_RATE,
		PRM_ABUND_BONUS,
		PRM_SCARCE_START,
		PRM_PPM_SCALE,
	]
	for key in required:
		if not Params.has_prm(StringName(key)):
			errors.append(_err(ERR_SYS07_06, key, null, "required PRM missing"))
	# C-06／TST-SYS07-13: keep collecting threshold／λ errors even when keys are missing.
	var can_check_thresholds: bool = (
		Params.has_prm(StringName(PRM_SAT_OUT_MAX))
		and Params.has_prm(StringName(PRM_SAT_DOWN_MAX))
		and Params.has_prm(StringName(PRM_SAT_IN_MIN))
		and Params.has_prm(StringName(PRM_SAT_UP1_MIN))
		and Params.has_prm(StringName(PRM_SAT_UP2_MIN))
	)
	if can_check_thresholds:
		var out_v: int = Params.get_int(PRM_SAT_OUT_MAX)
		var down_v: int = Params.get_int(PRM_SAT_DOWN_MAX)
		var in_v: int = Params.get_int(PRM_SAT_IN_MIN)
		var up1: int = Params.get_int(PRM_SAT_UP1_MIN)
		var up2: int = Params.get_int(PRM_SAT_UP2_MIN)
		# OUT < DOWN ≤ IN ≤ UP1 ≤ UP2
		if not (out_v < down_v and down_v <= in_v and in_v <= up1 and up1 <= up2):
			errors.append(
				_err(ERR_SYS07_02, "thresholds", [out_v, down_v, in_v, up1, up2], "threshold order")
			)
	if (
		Params.has_prm(StringName(PRM_PF6_BEGGAR))
		and Params.has_prm(StringName(PRM_PF6))
		and Params.get_int(PRM_PF6_BEGGAR) <= Params.get_int(PRM_PF6)
	):
		errors.append(
			_err(
				ERR_SYS07_02,
				PRM_PF6_BEGGAR,
				Params.get_int(PRM_PF6_BEGGAR),
				"PF6_BEGGAR must be > PF6_RATE"
			)
		)
	if Params.has_prm(StringName(PRM_LAMBDA)) and Params.get_float(PRM_LAMBDA) <= 0.0:
		errors.append(_err(ERR_SYS07_05, PRM_LAMBDA, Params.get_float(PRM_LAMBDA), "lambda <= 0"))
	return errors


func _ensure_port(port_id: String) -> PortPop:
	if not _ports.has(port_id):
		_ports[port_id] = PortPop.new()
	return _ports[port_id] as PortPop


func _clear_state() -> void:
	_ports = {}
	_workers = {}
	_residents = {}
	_port_res_ids = {}
	_opening_placed = {}
	_draw_seq_by_purpose = {}
	_season_flow_acc = {}
	_season_flow_settled = {}
	_last_flow_season = -1
	_loaded = false
	_pending_pop_ports = []
	_pending_sat_ports = []
	_clear_last()


func _clear_last() -> void:
	_last_error = {}


func _record(code: StringName, field: String, value: Variant, message: String) -> void:
	_last_error = _err(code, field, value, message)
	push_error("PopulationModel: %s" % str(_last_error))


func _err(code: StringName, field: String, value: Variant, message: String) -> Dictionary:
	return ErrorInfoUtil.make_validation(code, SYS_ID, SCRIPT_PATH, field, value, message)


func _emit(errors: Array) -> void:
	for e in errors:
		push_error("PopulationModel: %s" % str(e))


class PortPop:
	var poor: int = 0
	var citizen: int = 0
	var rich: int = 0
	var beggar: int = 0
	var sat_poor: int = -1
	var sat_citizen: int = -1
	var sat_rich: int = -1
	var streak_up1: int = 0
	var streak_up2: int = 0
	var acc: Dictionary = {}
	var pending_release_workers: int = 0


class _PopAdapter extends PopulationProvider:
	var _model: Node

	func _init(model: Node) -> void:
		_model = model

	func population(port_id: StringName) -> int:
		## SYS-08 land_price uses total residents (poor+citizen+rich); beggars excluded from housing.
		if _model == null or not _model.is_loaded():
			return POPULATION_FAILURE
		var poor: int = _model.population(port_id, &"POOR")
		var cit: int = _model.population(port_id, &"CITIZEN")
		var rich: int = _model.population(port_id, &"RICH")
		return poor + cit + rich


class _WorkAdapter extends WorkforceProvider:
	var _model: Node

	func _init(model: Node) -> void:
		_model = model

	func workers(ws_id: StringName) -> int:
		if _model == null or not _model.is_loaded():
			return WORKERS_FAILURE
		return _model.workers(ws_id)


class _SailorAdapter extends SailorPoolProvider:
	## D-19f (c): thin wrap; hire_sailors／release_sailors logic unchanged.
	var _model: Node

	func _init(model: Node) -> void:
		_model = model

	func beggars(port_id: StringName) -> int:
		if _model == null or not _model.is_loaded():
			return BEGGARS_FAILURE
		return _model.beggars(port_id)

	func hire_sailors(port_id: StringName, n: int) -> int:
		if _model == null or not _model.is_loaded():
			return 0
		return _model.hire_sailors(port_id, n)

	func release_sailors(port_id: StringName, n: int) -> int:
		if _model == null or not _model.is_loaded():
			return 0
		return _model.release_sailors(port_id, n)
