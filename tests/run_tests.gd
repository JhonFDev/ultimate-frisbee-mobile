extends SceneTree
## Headless entry point for the rules-core test skeleton
## (docs/roadmap.md Phase 0 gate).
##
## Run locally (portable Godot, no GUI):
##   "E:/mis programas/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
##
## Exits 0 when every suite passes, 1 otherwise — CI relies on the exit code.

const SUITES: Array[Script] = [
	preload("res://tests/test_field.gd"),
	preload("res://tests/test_match_rules.gd"),
	preload("res://tests/test_disc_flight.gd"),
	preload("res://tests/test_player_movement.gd"),
	preload("res://tests/test_throw_input.gd"),
	preload("res://tests/test_catch_logic.gd"),
]

func _initialize() -> void:
	print("Ultimate Frisbee Mobile — rules-core test skeleton")
	var all_ok := true
	for suite_script in SUITES:
		# A compile/load failure must not abort _initialize before quit():
		# report it as a failing suite so CI gets a non-zero exit, not a hang.
		if not suite_script.can_instantiate():
			print("FAIL %s: script failed to compile or load" % suite_script.resource_path)
			all_ok = false
			continue
		var suite: RefCounted = suite_script.new()
		var ok: bool = suite.run()
		all_ok = ok and all_ok
	if all_ok:
		print("All suites passed.")
	else:
		print("Failures present — see above.")
	quit(0 if all_ok else 1)