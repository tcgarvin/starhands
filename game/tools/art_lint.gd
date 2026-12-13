extends SceneTree
## Palette lint for PNGs (see tools/art_lint.sh). Exit 1 if any file has
## an off-palette colour or partial alpha.

func _init() -> void:
	var keys := Pal.rgb_keys()
	var bad_files := 0
	for path in OS.get_cmdline_user_args():
		var img := Image.load_from_file(path)
		if img == null:
			print("SKIP %s (unreadable)" % path)
			continue
		img.convert(Image.FORMAT_RGBA8)
		var off := {}
		var partial := 0
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				var a := roundi(c.a * 255)
				if a == 0:
					continue
				if a != 255:
					partial += 1
				var k := c.to_html(false)
				if not keys.has(k):
					off[k] = int(off.get(k, 0)) + 1
		if off.is_empty() and partial == 0:
			print("OK   %s" % path.get_file())
		else:
			bad_files += 1
			var worst := off.keys()
			worst.sort_custom(func(a, b): return off[a] > off[b])
			print("FAIL %s: %d off-palette colours %s, %d partial-alpha px" % [path, off.size(), str(worst.slice(0, 6)), partial])
	print("art_lint: %d file(s) failed" % bad_files)
	quit(1 if bad_files > 0 else 0)
