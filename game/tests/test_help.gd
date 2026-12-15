extends TestCase
## The help book: pages by grade, and every page's demo plays a full loop
## on the real engines without error.

func test_pages_by_grade() -> void:
	assert_eq(StationHelp.pages("helm", 1).size(), 4)
	assert_eq(StationHelp.pages("engine", 1).size(), 4)   # BOOST from grade 1 (Tim)
	assert_eq(StationHelp.pages("electrical", 1).size(), 4)   # THE ARC from grade 1
	assert_true(StationHelp.pages("electrical", 40).size() > StationHelp.pages("electrical", 9).size())
	assert_eq(int(StationHelp.next_page("electrical", 1).g), 2)
	assert_true(StationHelp.next_page("helm", 99).is_empty())

func test_every_demo_runs_a_loop() -> void:
	for st in StationHelp.PAGES:
		for pg in StationHelp.PAGES[st]:
			var d := StationHelp.demo(st, String(pg.demo))
			assert_true(d != null, "%s %s" % [st, pg.demo])
			Engine.get_main_loop().root.add_child(d)
			if d.stage == null:
				d._restart()
			for i in int(d.loop * 30) + 10:
				d._process(1.0 / 30.0)
			assert_true(d.stage != null and d.stage.get_child_count() > 0, "%s %s has a board" % [st, pg.demo])
			d.queue_free()

func test_modal_sizes_snap_to_the_frame() -> void:
	assert_eq(Modal.snap(168), 168)
	assert_eq(Modal.snap(230), 232)
	assert_eq(Modal.snap(10), 32)

func test_briefing_shows_only_unread_pages() -> void:
	var was: bool = Game.persist
	Game.persist = false
	var saved = Game._state.get("help_read")
	Game._state.erase("help_read")
	var intro := {"head": "DRIFT AHEAD", "lines": []}
	var b := HelpBook.briefing_for("helm", 1, intro)
	assert_true(b != null, "first time: a briefing")
	assert_eq(b.pages.size(), 1 + StationHelp.pages("helm", 1).size())
	Game.mark_help_read("helm", b.pages.map(func(p): return "intro" if p.get("intro", false) else String(p.head)))
	b.free()
	assert_true(HelpBook.briefing_for("helm", 1, intro) == null, "read it all: no modal")
	var up := HelpBook.briefing_for("helm", 2, intro)
	assert_true(up != null and up.pages.size() == 1 and String(up.pages[0].head) == "ONE OR MORE", "a new unlock only")
	up.free()
	if saved == null:
		Game._state.erase("help_read")
	else:
		Game._state["help_read"] = saved
	Game.persist = was
