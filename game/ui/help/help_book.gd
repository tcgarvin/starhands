class_name HelpBook
extends Modal
## The station's one modal sequence (Tim, 14 Dec 2026): the tutorial that
## can open a shift and the help you get by tapping the station's nameplate
## are the same book in Astra's brass frame. A shift opens the book only for
## pages you haven't read: the first time at a station, a page on what the
## job is, then the basics; later, just a newly reached unlock. Otherwise
## the shift simply starts. Pages: one each with a live demo and one line;
## tap to turn (the left third goes back). The button at the foot starts the
## shift from any page; mid-shift it's BACK TO WORK. The game behind is
## paused while the book is open.

signal started

const W := 168
const H := 272          # header 30 + demo 136 + four lines + hint + pips + button

var station := ""
var grade := 1
var pages: Array = []
var index := 0
var briefing := false
var _demo: HelpDemo
var _line: Label
var _intro: VBoxContainer
var _icon: TextureRect
var _button: PixelButton

## The help book, opened from the nameplate mid-shift.
func _init(station_: String, grade_: int, start := 0, intro := {}) -> void:
	super(Vector2i(W, H), StationHelp.NAMES.get(station_, station_.to_upper()))
	station = station_
	grade = grade_
	pages = StationHelp.pages(station, grade)
	briefing = not intro.is_empty()
	if briefing:
		pages = [intro] + pages
		dismissible = false
		# dev: open the briefing at a page (snapshots): --brief-page=n
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--brief-page="):
				start = int(a.get_slice("=", 1)) - 1
	index = clampi(start, 0, maxi(0, pages.size() - 1))
	pause_tree = true
	_line = Label.new()
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.add_theme_color_override("font_color", Pal.PALE)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_line)
	_button = PixelButton.new("START SHIFT" if briefing else "BACK TO WORK", "primary" if briefing else "plain")
	_button.pressed.connect(_go)
	body.add_child(_button)

## The briefing at the start of a shift: only the pages this hand hasn't
## read (the intro the first time at a station, then any new unlock), or
## null when there's nothing new and the shift should just start.
## intro: {head, lines: [[text, colour]]}.
static func briefing_for(station_: String, grade_: int, intro: Dictionary) -> HelpBook:
	var read := Game.help_read(station_)
	var d := intro.duplicate()
	d["intro"] = true
	var b := HelpBook.new(station_, grade_, 0, d)
	b.pages = b.pages.filter(func(p): return not String(p.head if not p.get("intro", false) else "intro") in read)
	b.index = clampi(b.index, 0, maxi(0, b.pages.size() - 1))
	if b.pages.is_empty():
		b.free()
		return null
	return b

func _ready() -> void:
	super()
	_show()

func _layout() -> void:
	super()
	if _button:
		_button.size = Vector2(body.size.x - 8, 16)
		_button.position = Vector2(4, body.size.y - 16)

func _go() -> void:
	if briefing:
		Game.mark_help_read(station, pages.map(func(p): return "intro" if p.get("intro", false) else String(p.head)))
		started.emit()
	close()

func _show() -> void:
	if _demo:
		_demo.queue_free()
		_demo = null
	if _intro:
		_intro.queue_free()
		_intro = null
	if pages.is_empty():
		return
	var pg: Dictionary = pages[index]
	if pg.get("intro", false):
		_line.text = ""
		_show_intro(pg)
		queue_redraw()
		return
	_demo = StationHelp.demo(station, String(pg.demo))
	body.add_child(_demo)
	_demo.position = Vector2(floori((body.size.x - _demo.size.x) / 2.0), 30)
	_line.text = String(pg.line)
	_line.position = Vector2(0, _demo.position.y + _demo.size.y + 4)
	_line.size = Vector2(body.size.x, 44)
	queue_redraw()

## The shift's own page: the station's badge, then a few short lines.
func _show_intro(pg: Dictionary) -> void:
	_intro = VBoxContainer.new()
	_intro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_theme_constant_override("separation", 5)
	_intro.position = Vector2(2, 30)
	_intro.size = Vector2(body.size.x - 4, 0)
	var ic := TextureRect.new()
	ic.texture = StationArt.icon(station)
	ic.custom_minimum_size = Vector2(48, 48)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(ic)
	for ln in pg.get("lines", []):
		var l := Label.new()
		l.text = String(ln[0])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(body.size.x - 4, 0)
		l.add_theme_color_override("font_color", ln[1])
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_intro.add_child(l)
	var tip := Label.new()
	tip.text = "Tap the %s plate any time to open this book." % crest_text
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.custom_minimum_size = Vector2(body.size.x - 4, 0)
	tip.add_theme_color_override("font_color", Pal.BRASS)
	tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(tip)
	body.add_child(_intro)

func tapped_inside(p: Vector2) -> void:
	if pages.size() < 2:
		return
	var b := box()
	if p.x < b.position.x + b.size.x / 3.0:
		index = (index - 1 + pages.size()) % pages.size()
	else:
		index = (index + 1) % pages.size()
	_show()

func _draw() -> void:
	super()
	if pages.is_empty():
		return
	var pg: Dictionary = pages[index]
	var r := inner()
	var f := PixelFont.get_font()
	var hf := HeadingFont.get_font()
	var intro: bool = pg.get("intro", false)
	var kind := "FIRST SHIFT" if intro else ("BASICS" if int(pg.g) <= 1 else "GRADE %d" % int(pg.g))
	draw_string(f, Vector2(r.position.x + 1, r.position.y + 4 + PixelFont.ASCENT), kind, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.BRASS)
	var cnt := "%d / %d" % [index + 1, pages.size()]
	var cw := f.get_string_size(cnt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
	draw_string(f, Vector2(r.end.x - 1 - cw, r.position.y + 4 + PixelFont.ASCENT), cnt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.HAZE)
	var head := String(pg.head)
	var hw := hf.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x
	if hw <= r.size.x:
		draw_string(hf, Vector2(r.position.x + floori((r.size.x - hw) / 2.0), r.position.y + 15 + HeadingFont.ASCENT), head, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.CREAM)
	else:
		var w2 := f.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(r.position.x + floori((r.size.x - w2) / 2.0), r.position.y + 17 + PixelFont.ASCENT), head, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM)
	# page pips just above the button, and a nudge to turn on
	var n := pages.size()
	var y := r.end.y - 16 - 6
	var x0 := r.position.x + floori((r.size.x - (n * 5 - 2)) / 2.0)
	for i in n:
		draw_rect(Rect2(x0 + i * 5, y, 3, 3), Pal.GOLD if i == index else Pal.SLATE)
	var hint := ""
	if intro and n > 1:
		hint = "TAP FOR HOW TO PLAY"
	elif index == n - 1:
		var nx := StationHelp.next_page(station, grade)
		if not nx.is_empty():
			hint = "MORE AT GRADE %d" % int(nx.g)
	if hint != "":
		var tw := f.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(r.position.x + floori((r.size.x - tw) / 2.0), y - 4), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL)
