class_name Hud
extends Control
## Hearts, XP bar, stage and wave, banners, and the title and game-over screens.

var main: Node
var banner := ""
var banner_t := 0.0
var t := 0.0
var _pause_button: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.wave_started.connect(func(s: int, w: int): _show_banner("STAGE %d  ·  WAVE %d" % [s, w]))
	Events.wave_cleared.connect(func(_s: int, _w: int): _show_banner("WAVE CLEAR"))
	Events.stage_cleared.connect(func(s: int): _show_banner("STAGE %d CLEAR" % s))
	var pause := Button.new()
	pause.text = "II"
	pause.position = Vector2(318, 34)
	pause.size = Vector2(84, 64)
	pause.add_theme_font_size_override("font_size", 34)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 1, 1, 0.08)
	st.set_corner_radius_all(14)
	for k in ["normal", "hover", "pressed"]:
		pause.add_theme_stylebox_override(k, st)
	pause.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pause.pressed.connect(func(): main.toggle_pause())
	add_child(pause)
	_pause_button = pause


func show_banner(text: String) -> void:
	_show_banner(text)


func _show_banner(text: String) -> void:
	banner = text
	banner_t = 1.8


func _process(delta: float) -> void:
	t += delta
	banner_t -= delta
	if _pause_button:
		_pause_button.visible = main.mode == "play"
	queue_redraw()


func _text(s: String, pos: Vector2, size: int, color := Color.WHITE, center := false) -> void:
	var font := ThemeDB.fallback_font
	var p := pos
	if center:
		p.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0, 0, 0, 0.8 * color.a))
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _heart_points(center: Vector2, scale: float, left_half_only: bool) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var start := PI if left_half_only else 0.0
	var steps := 24
	for i in steps + 1:
		var a := start + (TAU - start) * i / steps
		var x := 16.0 * pow(sin(a), 3)
		var y := -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))
		pts.append(center + Vector2(x, y) * scale)
	if left_half_only:
		pts.append(center + Vector2(0, -5) * scale)
	return pts


func _draw() -> void:
	var c := Arena.W / 2.0
	if main.mode == "title":
		_text("THE BIRD OF", Vector2(c, 380), 64, Color("89dceb"), true)
		_text("DOOM AND DESPAIR", Vector2(c, 460), 64, Color("f38ba8"), true)
		var pulse := 0.6 + 0.4 * sin(t * 4.0)
		_text("HOLD TO FLY", Vector2(c, 900), 44, Color(1, 1, 1, pulse), true)
		return

	# Hearts
	for i in int(RunState.max_hearts):
		var pos := Vector2(52 + i * 72, 70)
		draw_colored_polygon(_heart_points(pos, 1.6, false), Color(1, 1, 1, 0.12))
		var fill := clampf(RunState.hearts - i, 0.0, 1.0)
		if fill >= 1.0:
			draw_colored_polygon(_heart_points(pos, 1.6, false), Color("f38ba8"))
		elif fill > 0.0:
			draw_colored_polygon(_heart_points(pos, 1.6, true), Color("f38ba8"))

	# Stage, wave, kills
	_text("STAGE %d-%d" % [RunState.stage, max(1, RunState.wave)], Vector2(Arena.W - 230, 66), 32)
	_text("SCORE %d" % Style.score, Vector2(Arena.W - 230, 104), 26, Color(1, 1, 1, 0.7))

	# XP bar
	var bar := Rect2(24, 124, Arena.W - 48, 14)
	draw_rect(bar, Color(1, 1, 1, 0.1))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * RunState.xp / float(RunState.xp_need), bar.size.y)), Color("a6e3a1"))
	_text("LV %d" % RunState.level, Vector2(230, 70), 26, Color("a6e3a1"))

	_draw_style_meter()
	if main.overdrive_t > 0.0 and main.mode == "play":
		var k: float = main.overdrive_t / main.overdrive_len
		var g := Color("a6e3a1")
		var edge := 10.0 + 6.0 * sin(t * 12.0)
		draw_rect(Rect2(0, Arena.TOP, edge, Arena.BOTTOM - Arena.TOP), Color(g, 0.35))
		draw_rect(Rect2(Arena.W - edge, Arena.TOP, edge, Arena.BOTTOM - Arena.TOP), Color(g, 0.35))
		draw_rect(Rect2(24, 146, (Arena.W - 48) * k, 8), g)
		_text("OVERDRIVE", Vector2(c, 1180), 34, Color(g, 0.6 + 0.4 * sin(t * 10.0)), true)
	if main.combo >= 3 and main.mode == "play":
		var s := int(56 + 24 * main.combo_pop)
		var fade := clampf(1.0 - main.combo_t / main.COMBO_WINDOW, 0.25, 1.0)
		_text("x%d" % main.combo, Vector2(28, 240), s, Color(Color("fab387"), fade))
		_text("COMBO", Vector2(32, 272), 22, Color(1, 1, 1, 0.7 * fade))

	if banner_t > 0.0 and main.mode == "play":
		var a := clampf(banner_t * 2.0, 0.0, 1.0)
		_text(banner, Vector2(c, 1130), 44, Color(1, 1, 1, a), true)

	if main.mode == "over":
		draw_rect(Rect2(0, 0, Arena.W, Arena.H), Color(0, 0, 0, 0.6))
		_text("DOOMED", Vector2(c, 470), 96, Color("f38ba8"), true)
		_text("Stage %d  ·  Wave %d" % [RunState.stage, RunState.wave], Vector2(c, 580), 36, Color.WHITE, true)
		_text("%d kills  ·  level %d  ·  %ds" % [RunState.kills, RunState.level, int(RunState.time)], Vector2(c, 640), 32, Color(1, 1, 1, 0.75), true)
		var best: Dictionary = Style.RANKS[Style.best_rank]
		_text("SCORE %d" % Style.score, Vector2(c, 730), 48, Color("f9e2af"), true)
		_text("Best style: %s  %s" % [best["letter"], best["name"]], Vector2(c, 790), 32, best["color"], true)
		if main.over_t > 1.0:
			_text("TAP TO TRY AGAIN", Vector2(c, 860), 40, Color(1, 1, 1, 0.6 + 0.4 * sin(t * 4.0)), true)


## Ultrakill-style meter: big rank letter, its name, a draining bar, and a feed of bonuses.
func _draw_style_meter() -> void:
	if main.mode != "play":
		return
	var info := Style.rank_info()
	var col: Color = info["color"]
	var x := Arena.W - 250.0
	var y := Arena.TOP + 16.0
	draw_rect(Rect2(x - 12, y, 250, 112), Color(0, 0, 0, 0.35))
	var wobble := sin(t * 10.0) * (1.5 + Style.rank())
	_text(info["letter"], Vector2(x + wobble * 0.3, y + 62), 60, col)
	_text(info["name"], Vector2(x + 4, y + 92), 20 if info["name"].length() > 12 else 24, col)
	var bar := Rect2(x, y + 100, 226, 7)
	draw_rect(bar, Color(1, 1, 1, 0.12))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * Style.progress(), bar.size.y)), col)
	var fy := y + 140.0
	for f in Style.feed:
		var a := clampf(2.5 - f[1], 0.0, 1.0)
		var label: String = f[0]
		var fc := Color("f38ba8") if label.begins_with("-") else Color(1, 1, 1)
		_text(label, Vector2(x, fy), 22, Color(fc, a * 0.9))
		fy += 28.0
