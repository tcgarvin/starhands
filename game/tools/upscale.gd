extends SceneTree
## Nearest-neighbour upscale for reviewing pixel art. Usage:
##   Godot --headless --path game --script res://tools/upscale.gd -- <scale> <out.png> <in.png> [crop x,y,w,h]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var k := int(a[0])
	var img := Image.load_from_file(a[2])
	if a.size() > 3:
		var r := a[3].split(",")
		img = img.get_region(Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])))
	img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	img.save_png(a[1])
	quit()
