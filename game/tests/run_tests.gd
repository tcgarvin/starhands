extends SceneTree
# Minimal headless test runner: loads every tests/test_*.gd, calls each test_* method.
# A test fails if it calls fail() or an assert_* helper records a failure.

var failures := 0
var passed := 0

# Runs in _initialize (not _init) so autoloads like Game and Router exist.
# `-- test_mining` (after the script) runs only files whose names contain that.
func _initialize() -> void:
	var only := OS.get_cmdline_user_args()
	var dir := DirAccess.open("res://tests")
	for f in dir.get_files():
		if f.begins_with("test_") and f.ends_with(".gd") and (only.is_empty() or Array(only).any(func(o): return f.contains(o))):
			_run_file("res://tests/" + f)
	print("\n%d passed, %d failed" % [passed, failures])
	quit(1 if failures > 0 else 0)

func _run_file(path: String) -> void:
	var script: GDScript = load(path)
	for m in script.get_script_method_list():
		var name: String = m["name"]
		if not name.begins_with("test_"):
			continue
		var t = script.new()
		t.set("_errors", [])
		t.call(name)
		var errs: Array = t.get("_errors")
		if errs.is_empty():
			passed += 1
			print("PASS %s::%s" % [path.get_file(), name])
		else:
			failures += 1
			print("FAIL %s::%s\n  %s" % [path.get_file(), name, "\n  ".join(errs)])
		if t is Node:
			t.free()
