extends TestCase

func test_main_scene_loads() -> void:
	var script: GDScript = load("res://main.gd")
	assert_true(script != null and script.can_instantiate(), "main.gd compiles")
	var scene: PackedScene = load("res://main.tscn")
	assert_true(scene != null, "main.tscn should load")
	var node := scene.instantiate()
	assert_true(node.has_node("UI/ScreenRoot"), "main scene has a screen root")
	node.free()

func test_pixel_viewport_settings() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 180)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 320)
	assert_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer")
