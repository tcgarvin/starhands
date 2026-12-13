extends Screen
## First screen: the name and look of your star hand, then sign on.

var name_edit: LineEdit
var go_button: PixelButton
var look := Microsprite.default_look()
var sprite: SpriteView
var _rng := RandomNumberGenerator.new()

func build() -> void:
	var v := column(10, 6)
	var top := Control.new()
	top.custom_minimum_size = Vector2(0, 104)   # the porthole sits up here
	v.add_child(top)
	var logo := label("SPACEHANDS", Pal.GOLD)
	logo.add_theme_font_size_override("font_size", PixelFont.SIZE * 2)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(logo)
	var tag := label("Work the ships. Earn your own.", Pal.HAZE)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tag)
	v.add_child(spacer())
	if Game.has_profile():
		var pr := Game.profile()
		sprite = SpriteView.new(pr.look, 4)
		v.add_child(sprite)
		var who := label("Welcome back, %s." % pr.name, Pal.PALE)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(who)
		go_button = PixelButton.new("CARRY ON", "primary")
		go_button.pressed.connect(func(): Router.go_home())
	else:
		_rng.randomize()
		look = Microsprite.random_look(_rng)
		var p := PixelPanel.new("SIGN ON AS A STAR HAND", true)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		sprite = SpriteView.new(look, 3)
		row.add_child(sprite)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 3)
		col.add_child(label("What does the crew call you?", Pal.MIST))
		name_edit = LineEdit.new()
		name_edit.max_length = 12
		name_edit.placeholder_text = "Name"
		name_edit.custom_minimum_size = Vector2(0, 13)
		col.add_child(name_edit)
		var again := PixelButton.new("NEW LOOK")
		again.pressed.connect(_reroll)
		col.add_child(again)
		row.add_child(col)
		p.add_child(row)
		v.add_child(p)
		go_button = PixelButton.new("SIGN ON", "primary")
		go_button.pressed.connect(_sign_on)
	go_button.custom_minimum_size = Vector2(0, 17)
	v.add_child(go_button)
	v.add_child(spacer())

func _reroll() -> void:
	look = Microsprite.random_look(_rng)
	sprite.look = look
	sprite.queue_redraw()

func _sign_on() -> void:
	Game.sign_on(name_edit.text, look)
	Router.go_home()
