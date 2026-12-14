extends TestCase
## The help book: pages by grade, and every page's demo plays a full loop
## on the real engines without error.

func test_pages_by_grade() -> void:
	assert_eq(StationHelp.pages("helm", 1).size(), 4)
	assert_eq(StationHelp.pages("engine", 1).size(), 4)   # BOOST from grade 1 (Tim)
	assert_eq(StationHelp.pages("electrical", 1).size(), 3)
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
