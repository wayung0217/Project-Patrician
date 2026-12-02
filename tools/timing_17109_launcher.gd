extends SceneTree
## 17-109: measurement-only parent; the child is the sole UI simulation.

func _initialize() -> void:
	if OS.get_environment("PATRICIAN_UI_CHECK_ONLY") == "1":
		if load("res://ui/debug_main.gd") == null:
			push_error("17-109: UI script failed to load")
			quit(1)
			return
		print("17-109 UI script loaded")
		quit()
		return
	var dir := OS.get_environment("PATRICIAN_TIMING_DIR")
	var executable := OS.get_environment("PATRICIAN_UI_GODOT")
	if dir.is_empty() or executable.is_empty():
		push_error("17-109: timing directory and console Godot are required")
		quit(1)
		return
	var marker := dir.path_join("timing_ui.csv")
	if FileAccess.file_exists(marker):
		push_error("17-109: UI timing file already exists; refusing to overwrite")
		quit(1)
		return
	var started := Time.get_ticks_usec()
	var pid := OS.create_process(executable, PackedStringArray([
		"--path", ProjectSettings.globalize_path("res://"),
		"--windowed", "--log-file", dir.path_join("timing_ui_godot.log"),
	]))
	if pid <= 0:
		push_error("17-109: failed to start UI Godot")
		quit(1)
		return
	while not FileAccess.file_exists(marker):
		if not OS.is_process_running(pid):
			push_error("17-109: UI Godot exited before its first frame")
			quit(1)
			return
		OS.delay_usec(1000)
	var elapsed := Time.get_ticks_usec() - started
	var path := dir.path_join("timing_ui_startup.csv")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("17-109: cannot write startup timing: %s" % path)
		quit(1)
		return
	file.store_csv_line(PackedStringArray(["day", "step", "usec"]))
	file.store_csv_line(PackedStringArray(["0", "UI.process_start_to_first_frame_observed", str(elapsed)]))
	if file.get_error() != OK:
		push_error("17-109: startup timing write failed: %s" % path)
		file.close()
		quit(1)
		return
	file.close()
	print("17-109 UI PID=", pid, " startup_usec=", elapsed)
	quit()
