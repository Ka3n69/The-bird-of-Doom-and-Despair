class_name LevelUpPanel
extends Control
## Pauses the game and shows 3 upgrade cards stacked for portrait screens.

signal picked(upgrade: UpgradeData)

var _box: VBoxContainer
var _buttons: Array[Button] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title := Label.new()
	title.text = "LEVEL UP"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color("a6e3a1"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 230)
	title.size = Vector2(Arena.W, 80)
	add_child(title)

	_box = VBoxContainer.new()
	_box.position = Vector2(70, 340)
	_box.size = Vector2(Arena.W - 140, 700)
	_box.add_theme_constant_override("separation", 28)
	add_child(_box)


func open(choices: Array) -> void:
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	for u in choices:
		var b := Button.new()
		var next_level := RunState.upgrade_level(u.id) + 1
		var level_text := "" if u.max_level > 50 else "   Lv %d" % next_level
		b.text = "%s%s\n%s\n%s" % [u.title, level_text, u.description, StatsText.preview(u)]
		b.custom_minimum_size = Vector2(Arena.W - 140, 220)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 30)
		b.add_theme_stylebox_override("normal", _style(Color("1e1e2e"), Color("89dceb")))
		b.add_theme_stylebox_override("hover", _style(Color("313244"), Color("f9e2af")))
		b.add_theme_stylebox_override("pressed", _style(Color("45475a"), Color("f9e2af")))
		b.add_theme_stylebox_override("disabled", _style(Color("1e1e2e"), Color("45475a")))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.disabled = true
		b.pressed.connect(func(): picked.emit(u))
		_box.add_child(b)
		_buttons.append(b)
	visible = true
	# Short delay so a finger still holding to fly doesn't pick a card by accident.
	await get_tree().create_timer(0.4, true, false, true).timeout
	for b in _buttons:
		if is_instance_valid(b):
			b.disabled = false


func close() -> void:
	visible = false


func _style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(4)
	s.set_corner_radius_all(20)
	s.content_margin_left = 24
	s.content_margin_right = 24
	return s
