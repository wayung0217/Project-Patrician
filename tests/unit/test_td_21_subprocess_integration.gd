extends GutTest

## Run separately in an isolated Godot user-data profile: the runner reuses
## user://sim_jobs/job_0.json, result_0.json and job_0.log, and clears this
## scenario's user://sim_out directory. This test launches a real child boot.
const SCENARIO_PATH := "user://td_21_subprocess_scenario.json"
const SCENARIO_ID := "td_21_subprocess_boot_failure"
const PORTS_DIR := "res://tests/manual/td_21_nonexistent_ports"
const RESULT_PATH := "user://sim_jobs/result_0.json"

var _created_scenario := false


func after_each() -> void:
	if _created_scenario and FileAccess.file_exists(SCENARIO_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCENARIO_PATH))
	_created_scenario = false


func test_TD_21_subprocess_boot_abort_summary_and_stdout() -> void:
	var scenario := {
		"scenario_id": SCENARIO_ID,
		"years": 1,
		"warmup_years": 0,
		"seeds": [1],
		"layers": {"RELOCATE": false},
		"daily_detail_ports": [],
	}
	assert_false(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(PORTS_DIR)))
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(PORTS_DIR)):
		return
	var validation: Dictionary = SimScenarioValidator.validate_dict(scenario, PORTS_DIR)
	assert_true(validation["ok"], str(validation["errors"]))
	if not bool(validation["ok"]):
		return
	assert_false(FileAccess.file_exists(SCENARIO_PATH), "scenario path already exists")
	if FileAccess.file_exists(SCENARIO_PATH):
		return
	var scenario_file := FileAccess.open(SCENARIO_PATH, FileAccess.WRITE)
	assert_not_null(scenario_file)
	if scenario_file == null:
		return
	_created_scenario = true
	scenario_file.store_string(JSON.stringify(scenario))
	scenario_file.close()

	var args := PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://sim/sim_runner.gd", "--",
		"--scenario", ProjectSettings.globalize_path(SCENARIO_PATH),
		"--ports-dir", PORTS_DIR,
	])
	var output: Array = []
	var exit_code: int = OS.execute(OS.get_executable_path(), args, output, true, false)
	var stdout: String = "\n".join(PackedStringArray(output))
	assert_ne(exit_code, 0, stdout)
	assert_true(stdout.contains("sim_runner_job_argv_elem:"), stdout)
	assert_true(stdout.contains("sim_runner: abort_reason=exit code %s:" % str(exit_code)), stdout)

	assert_true(FileAccess.file_exists(RESULT_PATH), "child result missing")
	if not FileAccess.file_exists(RESULT_PATH):
		return
	var result: Variant = JSON.parse_string(FileAccess.get_file_as_string(RESULT_PATH))
	assert_true(typeof(result) == TYPE_DICTIONARY, "child result is not a dictionary")
	if typeof(result) != TYPE_DICTIONARY:
		return
	assert_true(result.has("summary"), "child summary missing")
	if not result.has("summary") or typeof(result["summary"]) != TYPE_DICTIONARY:
		assert_true(false, "child summary is not a dictionary")
		return
	var child_summary: Dictionary = result["summary"]
	assert_eq(int(child_summary["aborted"]), 1)
	var child_reason: String = String(child_summary["abort_reason"])
	assert_true(child_reason.contains("boot failed"), child_reason)
	assert_true(
		stdout.contains("sim_runner: abort_reason=exit code %s: %s" % [
			str(exit_code), child_reason
		]), stdout
	)

	var csv_path: String = SimCsvOut.out_dir(SCENARIO_ID) + "summary.csv"
	assert_true(FileAccess.file_exists(csv_path), "summary.csv missing")
	if not FileAccess.file_exists(csv_path):
		return
	var csv := FileAccess.open(csv_path, FileAccess.READ)
	assert_not_null(csv)
	if csv == null:
		return
	var header := csv.get_csv_line()
	var row := csv.get_csv_line()
	csv.close()
	var reason_index: int = header.find("abort_reason")
	assert_true(reason_index >= 0)
	assert_eq(row.size(), header.size())
	if reason_index >= 0 and row.size() == header.size():
		assert_eq(row[reason_index], "exit code %s: %s" % [str(exit_code), child_reason])
