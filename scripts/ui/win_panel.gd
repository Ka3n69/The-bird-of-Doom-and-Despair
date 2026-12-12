class_name WinPanel
extends Control
## Shown once the map's final boss falls: take the win, or continue into endless.

signal claimed
signal endless

var _info: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.03, 0.06, 0.9)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var title := _label("YOU WIN!", Vector2(0, 190), 96, Color("f9e2af"))
	title.size = Vector2(Arena.W, 120)
	_info = _label("", Vector2(60, 330), 28, Color.WHITE)
	_info.size = Vector2(Arena.W - 120, 440)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var claim := _button("TAKE THE WIN", Vector2(110, 800), Color("f9e2af"))
	claim.pressed.connect(func(): visible = false; claimed.emit())
	var go := _button("CONTINUE ENDLESS", Vector2(110, 950), Color("f38ba8"))
	go.pressed.connect(func(): visible = false; endless.emit())


func open() -> void:
	_info.text = "Level %d reached in %d:%02d\n%d kills  ·  score %d\n\nEndless: HEAT rises every 30 seconds and enemies get 30%% tougher each time. How long can you last?" % [RunState.level, int(RunState.time) / 60, int(RunState.time) % 60, RunState.kills, Style.score]
	if Meta.last_doom_unlock > 0:
		var d: Array = RunState.DOOMS[Meta.last_doom_unlock - 1]
		_info.text = "DOOM %d UNLOCKED: %s\n%s\n\n" % [Meta.last_doom_unlock, d[0], d[1]] + _info.text
	if Meta.last_map_unlock > 0:
		_info.text = "NEW MAP UNLOCKED: %s!\n\n" % Maps.LIST[Meta.last_map_unlock]["name"] + _info.text
	visible = true
	var args := OS.get_cmdline_user_args()
	var i := args.find("--shots")
	if i >= 0 and i + 1 < args.size():
		await get_tree().create_timer(0.5, true, false, true).timeout
		get_viewport().get_texture().get_image().save_png("%s/win.png" % args[i + 1])


func _label(text: String, pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", Pix.fs(size))
	l.add_theme_color_override("font_color", color)
	add_child(l)
	return l


func _button(text: String, pos: Vector2, border: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(Arena.W - 220, 120)
	b.add_theme_font_size_override("font_size", Pix.fs(40))
	var st := StyleBoxFlat.new()
	st.bg_color = Color("1e1e2e")
	st.border_color = border
	st.set_border_width_all(4)
	st.set_corner_radius_all(20)
	for k in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(k, st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_child(b)
	return b
