class_name StatsPanel
extends Control
## Pause screen that shows the bird's current stats and upgrades.

signal resumed

var _grid: GridContainer
var _upgrades: Label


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
	title.add_theme_font_size_override("font_size", 64)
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

	_upgrades = Label.new()
	_upgrades.position = Vector2(80, 820)
	_upgrades.size = Vector2(Arena.W - 160, 160)
	_upgrades.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_upgrades.add_theme_font_size_override("font_size", 26)
	_upgrades.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	add_child(_upgrades)

	var resume := Button.new()
	resume.text = "RESUME"
	resume.position = Vector2(160, 1020)
	resume.custom_minimum_size = Vector2(Arena.W - 320, 110)
	resume.add_theme_font_size_override("font_size", 44)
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
			names.append("%s %d" % [u.title, lv] if u.max_level < 50 else "%s x%d" % [u.title, lv])
	_upgrades.text = "Upgrades: " + (", ".join(names) if not names.is_empty() else "none yet")
	visible = true


func close() -> void:
	visible = false


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", color)
	return l
