extends SceneTree
## Tile PNGs side by side for review. Usage:
##   Godot --headless --path game --script res://tools/montage.gd -- <out.png> <cols> <in.png>...

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var cols := int(a[1])
	var imgs := []
	for i in range(2, a.size()):
		imgs.append(Image.load_from_file(a[i]))
	var w: int = imgs[0].get_width()
	var h: int = imgs[0].get_height()
	var rows := ceili(imgs.size() / float(cols))
	var out := Image.create(w * cols + 4 * (cols - 1), h * rows + 4 * (rows - 1), false, Image.FORMAT_RGBA8)
	out.fill(Color.BLACK)
	for i in imgs.size():
		var im: Image = imgs[i]
		im.convert(Image.FORMAT_RGBA8)
		out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i((i % cols) * (w + 4), (i / cols) * (h + 4)))
	out.save_png(a[0])
	quit()
