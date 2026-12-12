class_name StatsPanel
extends Control
## Pause screen that shows the bird's current stats and upgrades.

signal resumed
signal exited

var _grid: GridContainer
var _upgrades: RichTextLabel
var _fx: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.03, 0.06, 0.88)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title := Label.new()
	title.text = "PAUSED"
	title.add_theme_font_size_override("font_size", Pix.fs(64))
	title.add_theme_color_override("font_color", Color("89dceb"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 170)
	title.size = Vector2(Arena.W, 80)
	add_child(title)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.position = Vector2(80, 290)
	_grid.size = Vector2(Arena.W - 160, 520)
	_grid.add_theme_constant_override("h_separation", 40)
	_grid.add_theme_constant_override("v_separation", 10)
	add_child(_grid)

	_upgrades = RichTextLabel.new()
	_upgrades.bbcode_enabled = true
	_upgrades.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_upgrades.position = Vector2(80, 800)
	_upgrades.size = Vector2(Arena.W - 160, 200)
	_upgrades.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_upgrades.add_theme_font_size_override("normal_font_size", Pix.fs(22))
	_upgrades.add_theme_color_override("default_color", Color(1, 1, 1, 0.8))
	add_child(_upgrades)

	var resume := Button.new()
	resume.text = "RESUME"
	resume.position = Vector2(60, 1020)
	resume.custom_minimum_size = Vector2(340, 110)
	resume.add_theme_font_size_override("font_size", Pix.fs(44))
	var s := StyleBoxFlat.new()
	s.bg_color = Color("1e1e2e")
	s.border_color = Color("a6e3a1")
	s.set_border_width_all(4)
	s.set_corner_radius_all(20)
	resume.add_theme_stylebox_override("normal", s)
	resume.add_theme_stylebox_override("hover", s)
	resume.add_theme_stylebox_override("pressed", s)
	resume.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	resume.pressed.connect(func(): resumed.emit())
	add_child(resume)

	# leave the run and go back to the title (feathers earned so far are kept)
	var quit := Button.new()
	quit.text = "EXIT"
	quit.position = Vector2(420, 1020)
	quit.custom_minimum_size = Vector2(240, 110)
	quit.add_theme_font_size_override("font_size", Pix.fs(44))
	var sq := s.duplicate() as StyleBoxFlat
	sq.border_color = Color("f38ba8")
	for k in ["normal", "hover", "pressed"]:
		quit.add_theme_stylebox_override(k, sq)
	quit.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	quit.pressed.connect(func(): exited.emit())
	add_child(quit)

	_fx = Button.new()
	_fx.position = Vector2(200, 1150)
	_fx.custom_minimum_size = Vector2(Arena.W - 400, 70)
	_fx.add_theme_font_size_override("font_size", Pix.fs(26))
	var s2 := s.duplicate() as StyleBoxFlat
	s2.border_color = Color("6c7086")
	for k in ["normal", "hover", "pressed"]:
		_fx.add_theme_stylebox_override(k, s2)
	_fx.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_fx.pressed.connect(_cycle_fx)
	add_child(_fx)
	_fx_text()


## Effects setting: AUTO drops to low when the frame rate dips; LOW is for weak phones.
func _cycle_fx() -> void:
	var order := ["auto", "high", "low"]
	var m: String = order[(order.find(Juice.fx_mode) + 1) % order.size()]
	Juice.set_fx_mode(m)
	Meta.fx_mode = m
	Meta.save_game()
	_fx_text()


func _fx_text() -> void:
	var shown: String = Juice.fx_mode.to_upper()
	if Juice.fx_mode == "auto":
		shown += " (LOW NOW)" if Juice.low_fx else ""
	_fx.text = "EFFECTS: " + shown


func open() -> void:
	for c in _grid.get_children():
		c.queue_free()
	for row in StatsText.rows():
		_grid.add_child(_label(row[0], Color(1, 1, 1, 0.75)))
		_grid.add_child(_label(row[1], Color("f9e2af")))
	var names: Array[String] = []
	for u in Catalog.UPGRADES:
		var lv := RunState.upgrade_level(u.id)
		if lv > 0:
			names.append("%s%d" % [Pix.icon_bb(u.id, 48), lv])
	_upgrades.text = "UPGRADES  " + ("   ".join(names) if not names.is_empty() else "none yet")
	_fx_text()
	visible = true


func close() -> void:
	visible = false


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", Pix.fs(34))
	l.add_theme_color_override("font_color", color)
	return l
