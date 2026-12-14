class_name HelpBook
extends Modal
## The puzzle's help, opened by tapping the station's nameplate (Tim, 14 Dec
## 2026): the basics first, then every unlock you've reached, one page each
## with a live demo and one line. Tap the card to turn the page (the left
## third goes back), tap outside to close. The game behind is paused.

var station := ""
var grade := 1
var pages: Array = []
var index := 0
var _demo: HelpDemo
var _line: Label

func _init(station_: String, grade_: int, start := 0) -> void:
	super(Vector2i(168, 240), StationHelp.NAMES.get(station_, station_.to_upper()))
	station = station_
	grade = grade_
	pages = StationHelp.pages(station, grade)
	index = clampi(start, 0, maxi(0, pages.size() - 1))
	pause_tree = true
	_line = Label.new()
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.add_theme_color_override("font_color", Pal.PALE)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_line)

func _ready() -> void:
	super()
	_show()

func _show() -> void:
	if _demo:
		_demo.queue_free()
		_demo = null
	if pages.is_empty():
		return
	var pg: Dictionary = pages[index]
	_demo = StationHelp.demo(station, String(pg.demo))
	body.add_child(_demo)
	_demo.position = Vector2(floori((body.size.x - _demo.size.x) / 2.0), 30)
	_line.text = String(pg.line)
	_line.position = Vector2(0, _demo.position.y + _demo.size.y + 5)
	_line.size = Vector2(body.size.x, 40)
	queue_redraw()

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
	var kind := "BASICS" if int(pg.g) <= 1 else "GRADE %d" % int(pg.g)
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
	# page pips along the foot, and what's next on the last page
	var n := pages.size()
	var y := r.end.y - 4
	var x0 := r.position.x + floori((r.size.x - (n * 5 - 2)) / 2.0)
	for i in n:
		draw_rect(Rect2(x0 + i * 5, y, 3, 3), Pal.GOLD if i == index else Pal.SLATE)
	var nx := StationHelp.next_page(station, grade)
	if index == n - 1 and not nx.is_empty():
		var t := "MORE AT GRADE %d" % int(nx.g)
		var tw := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(r.position.x + floori((r.size.x - tw) / 2.0), y - 4), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL)
