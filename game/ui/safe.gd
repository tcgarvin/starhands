class_name Safe
extends RefCounted
## The phone's safe area in game pixels: how far in from each edge the notch,
## status bar, rounded corners and home indicator reach. Art bleeds to the
## very edge; text and controls stay inside these insets.
## Dev: --safe=T,B (game px) fakes an iPhone's insets on the desktop.

static func insets(n: Node) -> Dictionary:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--safe="):
			var p := a.trim_prefix("--safe=").split(",")
			return {"top": int(p[0]), "bottom": int(p[1]), "left": 0, "right": 0}
	var vp := n.get_viewport().get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	if vp.x <= 0 or win.x <= 0:
		return {"top": 0, "bottom": 0, "left": 0, "right": 0}
	var k := win.x / vp.x
	var r := DisplayServer.get_display_safe_area()
	var screen := Vector2(DisplayServer.screen_get_size())
	if r.size.x <= 0 or OS.get_name() not in ["iOS", "Android"]:
		return {"top": 0, "bottom": 0, "left": 0, "right": 0}
	return {"top": ceili(r.position.y / k), "bottom": ceili((screen.y - r.end.y) / k),
		"left": ceili(r.position.x / k), "right": ceili((screen.x - r.end.x) / k)}
