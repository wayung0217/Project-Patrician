extends GutTest

const Runner := preload("res://sim/sim_runner.gd")
const RESULT_PATH := "res://tests/unit/td_21_result.json"
const SUMMARY_PATH := "res://tests/unit/td_21_summary.csv"
func after_each() -> void:
	for path in [RESULT_PATH, SUMMARY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_TD_21_child_reason_and_complete_csv() -> void:
	var job := {"run_id": 1, "combo_index": 0, "seed": 1, "combo": {"x": 1}}
	var reason := "boot failed: original, \"reason\""
	var result := FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	result.store_string(JSON.stringify({"summary": {"aborted": 1, "abort_reason": reason}}))
	result.close()

	var summary: Dictionary = Runner._report_child_abort(job, RESULT_PATH, 1, "child.log")
	var expected: Dictionary = SimEngine.build_abort_summary(1, 0, 1, job["combo"], "", 0)
	assert_eq(summary.keys(), expected.keys())
	assert_eq(summary["abort_reason"], "exit code 1: " + reason)
	assert_true(SimCsvOut._write_summary(SUMMARY_PATH, [summary]))
	var file := FileAccess.open(SUMMARY_PATH, FileAccess.READ)
	var header := file.get_csv_line()
	var row := file.get_csv_line()
	file.close()
	assert_eq(row.size(), header.size())
	assert_eq(row[header.find("abort_reason")], summary["abort_reason"])
	assert_eq(row[header.find("MET-01_pass")], SimMetrics.PASS_NA)
	assert_eq(row[header.find("OBS-01")], "")


func test_TD_21_missing_result_keeps_only_exit_code() -> void:
	var job := {"run_id": 1, "combo_index": 0, "seed": 1, "combo": {}}
	var stale := FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	stale.store_string(JSON.stringify({"summary": {"aborted": 1, "abort_reason": "old"}}))
	stale.close()
	assert_eq(Runner._remove_previous_result(RESULT_PATH), OK)
	assert_false(FileAccess.file_exists(RESULT_PATH))
	var summary: Dictionary = Runner._report_child_abort(job, RESULT_PATH, 1, "child.log")
	assert_eq(summary["abort_reason"], "exit code 1")
	var expected: Dictionary = SimEngine.build_abort_summary(1, 0, 1, job["combo"], "", 0)
	assert_eq(summary.keys(), expected.keys())
	assert_true(SimCsvOut._write_summary(SUMMARY_PATH, [summary]))
	var csv := FileAccess.open(SUMMARY_PATH, FileAccess.READ)
	var header := csv.get_csv_line()
	var row := csv.get_csv_line()
	csv.close()
	assert_eq(row.size(), header.size())
	assert_eq(row[header.find("abort_reason")], summary["abort_reason"])


func test_TD_21_invalid_result_keeps_exit_code() -> void:
	var job := {"run_id": 1, "combo_index": 0, "seed": 1, "combo": {}}
	var file := FileAccess.open(RESULT_PATH, FileAccess.WRITE)
	file.store_string("not json")
	file.close()
	var invalid: Dictionary = Runner._child_abort_summary(job, RESULT_PATH, 1)
	assert_eq(invalid["abort_reason"], "exit code 1")
