class_name StatsPanel
extends Control
## Pause screen that shows the bird's current stats and upgrades.

signal resumed
signal exited

var _table: Control
var _rows: Array = []
const TABLE := Rect2(40, 255, Arena.W - 80, 610)
var _upgrades: RichTextLabel
var _fx: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	# the dim backdrop is drawn in _draw (oversized, so it covers any screen shape)

	var title := Label.new()
	title.text = "PAUSED"
	title.add_theme_font_size_override("font_size", Pix.fs(64))
	title.add_theme_color_override("font_color", Color("89dceb"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 160)
	title.size = Vector2(Arena.W, 80)
	add_child(title)

	_table = Control.new()
	_table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_table.draw.connect(_draw_table)
	add_child(_table)

	_upgrades = RichTextLabel.new()
	_upgrades.bbcode_enabled = true
	_upgrades.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_upgrades.position = Vector2(56, 880)
	_upgrades.size = Vector2(Arena.W - 112, 130)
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
	_rows = StatsText.rows()
	_table.queue_redraw()
	queue_redraw()
	var names: Array[String] = []
	for u in Catalog.UPGRADES:
		var lv := RunState.upgrade_level(u.id)
		if lv > 0:
			names.append("%s%d" % [Pix.icon_bb(u.id, 48), lv])
	_upgrades.text = "UPGRADES  " + ("   ".join(names) if not names.is_empty() else "none yet")
	_fx_text()
	visible = true


func _draw() -> void:
	draw_rect(Rect2(-400, -400, Arena.W + 800, Arena.H + 800), Color(0.02, 0.02, 0.05, 0.94))


## Stats as a table on a solid dark panel, so the game behind never hides them.
func _draw_table() -> void:
	var r := TABLE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("11111b")
	bg.border_color = Color("45475a")
	bg.set_border_width_all(3)
	bg.set_corner_radius_all(14)
	_table.draw_style_box(bg, r)
	if _rows.is_empty():
		return
	var font := ThemeDB.fallback_font
	var pad := 22.0
	var row_h := minf(44.0, (r.size.y - 16.0) / _rows.size())
	var fsz := 30 if row_h >= 34.0 else 20
	var y := r.position.y + 8.0
	for i in _rows.size():
		var rr := Rect2(r.position.x + 6, y, r.size.x - 12, row_h)
		if i % 2 == 0:
			_table.draw_rect(rr, Color(1, 1, 1, 0.05))
		var base := y + row_h * 0.5 + fsz * 0.32
		_table.draw_string(font, Vector2(r.position.x + pad, base), str(_rows[i][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color("cdd6f4"))
		_table.draw_string(font, Vector2(r.position.x, base), str(_rows[i][1]), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - pad, fsz, Color("f9e2af"))
		y += row_h


func close() -> void:
	visible = false


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", Pix.fs(34))
	l.add_theme_color_override("font_color", color)
	return l
