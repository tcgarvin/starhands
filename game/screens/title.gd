extends Screen
## First screen: the name, then sign on (new player) or come aboard.

var name_edit: LineEdit
var go_button: PixelButton

func build() -> void:
	var v := column(10, 6)
	v.add_child(spacer())
	var logo := label("SPACEHANDS", Pal.AMBER)
	logo.add_theme_font_size_override("font_size", PixelFont.SIZE * 3)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(logo)
	var tag := label("A SALVAGE TUG. A CREW. YOUR SHIFT.", Pal.HAZE)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tag)
	v.add_child(spacer())
	if Game.has_profile():
		var st := Game.get_state()
		var who := label("WELCOME BACK, %s." % st.profile.name, Pal.PALE)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(who)
		go_button = PixelButton.new("COME ABOARD", "primary")
		go_button.pressed.connect(func(): Router.go("ship"))
	else:
		var p := PixelPanel.new("SIGN ON")
		p.add_child(label("WHAT DOES THE CREW CALL YOU?", Pal.MIST))
		name_edit = LineEdit.new()
		name_edit.max_length = 12
		name_edit.placeholder_text = "NAME"
		name_edit.custom_minimum_size = Vector2(0, 13)
		p.add_child(name_edit)
		v.add_child(p)
		go_button = PixelButton.new("SIGN ON", "primary")
		go_button.pressed.connect(_sign_on)
	go_button.custom_minimum_size = Vector2(0, 17)
	v.add_child(go_button)
	v.add_child(spacer())

func _sign_on() -> void:
	Game.sign_on(name_edit.text)
	Router.go("ship")
