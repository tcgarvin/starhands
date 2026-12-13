extends Screen
## The ship screen (placeholder for milestone 1). Milestone 3 replaces the
## middle with the cutaway, orders and captain's log.

var credits_label: Label
var clock_label: Label

func build() -> void:
	var st := Game.get_state()
	var v := column(6, 4)
	var head := HBoxContainer.new()
	var ship_name := label("THE %s" % st.ship.name, Pal.AMBER)
	ship_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ship_name)
	credits_label = label("", Pal.GOLD)
	credits_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(credits_label)
	v.add_child(head)
	clock_label = label("", Pal.HAZE)
	v.add_child(clock_label)

	var bay := PixelPanel.new("CUTAWAY")
	bay.custom_minimum_size = Vector2(0, 90)
	bay.add_child(label("THE TUG'S CUTAWAY GOES HERE: CREW AT WORK, THE CRANE, THE HOLD.", Pal.STEEL))
	v.add_child(bay)

	var stations := PixelPanel.new("STATIONS")
	for s in [["ELECTRICAL", "M2"], ["ORDERS", "M3"], ["HELP WANTED", "M4"], ["LEDGER", "M4"]]:
		var b := PixelButton.new("%s  (%s)" % s)
		b.disabled = true
		stations.add_child(b)
	v.add_child(stations)
	v.add_child(spacer())
	var hand := label("HAND: %s" % st.profile.name, Pal.MIST)
	v.add_child(hand)
	Game.state_changed.connect(_refresh)
	_refresh()

func _process(_d: float) -> void:
	clock_label.text = Time.get_datetime_string_from_unix_time(Game.now(), true).to_upper()

func _refresh() -> void:
	credits_label.text = "%d CR" % Game.credits()
