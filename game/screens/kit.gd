extends Screen
## Dev gallery of the pixel kit: palette, font, widgets. Open with
## `--screen=kit` (see tools/snapshot.sh).

const ALPHABET := "ABCDEFGHIJKLM NOPQRSTUVWXYZ 0123456789 .,:;!?-+/'\"()%=<>*_#$"

func build() -> void:
	var v := column(4, 3)
	var swatches := Control.new()
	swatches.custom_minimum_size = Vector2(0, 18)
	swatches.draw.connect(func():
		for i in Pal.ALL.size():
			swatches.draw_rect(Rect2((i % 16) * 10, (i / 16) * 9, 9, 8), Pal.ALL[i]))
	v.add_child(swatches)
	v.add_child(label(ALPHABET, Pal.BONE))
	v.add_child(label("The quick brown fox: 1,234 CR earned.", Pal.MINT))
	var big := label("SPACEHANDS x2", Pal.AMBER)
	big.add_theme_font_size_override("font_size", PixelFont.SIZE * 2)
	v.add_child(big)
	var p := PixelPanel.new("PANEL")
	p.add_child(label("PANELS STACK THEIR CHILDREN.", Pal.MIST))
	var bar := PixelBar.new()
	bar.value = 0.62
	bar.notch_every = 8
	p.add_child(bar)
	var bar2 := PixelBar.new(Pal.ORANGE, Pal.GOLD)
	bar2.value = 0.3
	p.add_child(bar2)
	v.add_child(p)
	v.add_child(PixelButton.new("PRIMARY", "primary"))
	v.add_child(PixelButton.new("PLAIN"))
	v.add_child(PixelButton.new("GHOST", "ghost"))
	var off := PixelButton.new("DISABLED")
	off.disabled = true
	v.add_child(off)
	var e := LineEdit.new()
	e.text = "LINE EDIT"
	e.custom_minimum_size = Vector2(0, 13)
	v.add_child(e)
