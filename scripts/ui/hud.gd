class_name Hud
extends Control
## Hearts, XP bar, stage and wave, banners, and the title and game-over screens.

var main: Node
var banner := ""
var banner_t := 0.0
var _meter_box := Look.box(Color.TRANSPARENT, Color(Look.STRIP, 0.6), 18, 0)
var t := 0.0
var _pause_button: Button
var _again: Button
var _birds: Button
var _mission_box := Look.box(Color.TRANSPARENT, Look.CARD, 20, 0)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	Events.wave_started.connect(func(s: int, w: int): _show_banner("STAGE %d  ·  WAVE %d" % [s, w]))
	Events.wave_cleared.connect(func(_s: int, _w: int): _show_banner("WAVE CLEAR"))
	Events.stage_cleared.connect(func(s: int): _show_banner("STAGE %d CLEAR" % s))
	var pause := Button.new()
	pause.text = "II"
	pause.position = Vector2(396, 34)
	pause.size = Vector2(84, 64)
	pause.add_theme_font_size_override("font_size", Pix.fs(34))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1, 1, 1, 0.08)
	st.set_corner_radius_all(14)
	for k in ["normal", "hover", "pressed"]:
		pause.add_theme_stylebox_override(k, st)
	pause.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pause.pressed.connect(func(): main.toggle_pause())
	add_child(pause)
	_pause_button = pause
	_again = _over_button("FLY AGAIN", Vector2(140, 980), Color("a6e3a1"))
	_again.pressed.connect(func():
		if RunState.won and RunState.running == false and main.bird.visible:
			main.resume_endless()
		else:
			main.restart(true))
	_birds = _over_button("CHANGE BIRD", Vector2(140, 1110), Color("f9e2af"))
	_birds.pressed.connect(func(): main.restart(false))


func _over_button(text: String, pos: Vector2, border: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(Arena.W - 280, 105)
	b.add_theme_font_size_override("font_size", Pix.fs(40))
	var st := Look.box(border)
	for k in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(k, st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.visible = false
	add_child(b)
	return b


func show_banner(text: String) -> void:
	_show_banner(text)


func _show_banner(text: String) -> void:
	banner = text
	banner_t = 1.8


func _process(delta: float) -> void:
	t += delta
	for k in _slot_flash.keys():
		_slot_flash[k] = maxf(0.0, _slot_flash[k] - delta * 1.5)
	banner_t -= delta
	if _pause_button:
		_pause_button.visible = main.mode == "play"
	_again.visible = main.mode == "over" and main.over_t > 1.0
	# a run you just won (and didn't die in) can carry on into endless
	_again.text = "CONTINUE ENDLESS" if RunState.won and main.bird.visible else "FLY AGAIN"
	_birds.visible = _again.visible
	queue_redraw()


const TITLE_COLORS := [Color("ff5d8f"), Color("ffb52e"), Color("ffe14d"), Color("4fe0b0"), Color("58c9ff")]


## The game's name: big bouncing letters, each its own colour.
func _title(s: String, pos: Vector2, size: int) -> void:
	var font: Font = Pix.title_font
	var x := pos.x - font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	var spots: Array = []
	for i in s.length():
		var p := Vector2(x, pos.y + sin(t * 3.0 + i * 0.7) * 5.0)
		spots.append(p)
		x += font.get_string_size(s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string_outline(font, p + Vector2(0, 7), s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size, 26, Look.INK)
	for i in s.length():
		draw_string_outline(font, spots[i], s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size, 12, Color.WHITE)
	for i in s.length():
		draw_string(font, spots[i], s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size, TITLE_COLORS[i % TITLE_COLORS.size()])


func _text(s: String, pos: Vector2, size: int, color := Color.WHITE, center := false) -> void:
	size = Pix.fs(size)
	var font := ThemeDB.fallback_font
	var p := pos
	if center:
		p.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(Look.INK, color.a))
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
		_title("BONK BIRD", Vector2(c, 200), 104)
		draw_style_box(_mission_box, Rect2(22, 230, 350, 112))
		_text("MISSIONS", Vector2(40, 258), 20, Color("f9e2af"))
		var my := 284.0
		for m in Meta.missions:
			_text("· %s   +%d" % [m["text"], m["reward"]], Vector2(40, my), 20)
			my += 26.0
		return

	# Hearts
	for i in int(RunState.max_hearts):
		var pos := Vector2(52 + i * 72, 70)
		var fill := clampf(RunState.hearts - i, 0.0, 1.0)
		var hs := "heart_full" if fill >= 1.0 else ("heart_half" if fill > 0.0 else "heart_empty")
		Pix.draw(self, hs, pos, 0, 5.0)

	# Stage, wave, kills
	if RunState.endless:
		_text("HEAT %d" % RunState.heat, Vector2(Arena.W - 230, 66), 32, Color("fab387"))
	else:
		_text("STAGE %d-%d" % [RunState.stage, max(1, RunState.wave)], Vector2(Arena.W - 230, 66), 32)
	_text("SCORE %d" % Style.score, Vector2(Arena.W - 230, 104), 26, Color(1, 1, 1, 0.7))

	# XP bar
	var bar := Rect2(24, 124, Arena.W - 48, 14)
	draw_rect(bar, Color(1, 1, 1, 0.1))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * RunState.xp / float(RunState.xp_need), bar.size.y)), Color("a6e3a1"))
	_text("LV %d" % RunState.level, Vector2(30 + RunState.max_hearts * 72.0, 70), 26, Color("a6e3a1"))

	# Overdrive charge: fills over 15s, faster with grazes, close calls and risky gems
	if main.mode == "play" and main.overdrive_t <= 0.0:
		var ch: float = 1.0 - main.overdrive_cooldown / 15.0
		var g2 := Color("a6e3a1")
		draw_rect(Rect2(24, 146, Arena.W - 48, 6), Color(1, 1, 1, 0.08))
		draw_rect(Rect2(24, 146, (Arena.W - 48) * ch, 6), Color(g2, 0.35 if ch < 1.0 else 0.6 + 0.4 * sin(t * 8.0)))
		if ch >= 1.0 and Style.rank() < 2:
			_text("OVERDRIVE READY: REACH B RANK", Vector2(24, 178), 18, Color(g2, 0.7))
	if main.mode == "play":
		if main.gate_active():
			_draw_pick_bar()
		else:
			_draw_inventory()
	var live: Array = main.bosses.filter(func(x): return is_instance_valid(x) and not x.dead)
	if not live.is_empty() and main.mode == "play":
		var hp := 0.0
		var mx := 0.0
		var rage := false
		for bb in live:
			hp += bb.hp
			mx += bb.max_hp
			rage = rage or bb.enraged
		var r := Rect2(40, 1206, Arena.W - 80, 18)
		draw_rect(r.grow(4), Look.INK)
		draw_rect(Rect2(r.position, Vector2(r.size.x * hp / mx, r.size.y)), Color("f38ba8") if rage else Color("cba6f7"))
		var bn: String = live[0].boss_name() if not live.is_empty() else ""
		var nm: String = bn if main.bosses.size() <= 1 else "TWIN %s  ·  %d LEFT" % [bn, live.size()]
		_text(nm + ("  ·  ENRAGED" if rage else ""), Vector2(c, 1196), 26, Color.WHITE, true)
	if main.edge_side != "" and main.mode == "play":
		var top: bool = main.edge_side == "top"
		var y0: float = Arena.TOP if top else Arena.BOTTOM - main.EDGE_ZONE
		var r := Rect2(0, y0, Arena.W, main.EDGE_ZONE)
		if main.edge_warn > 0.0:
			var blink := 0.12 + 0.12 * sin(t * 30.0)
			draw_rect(r, Color(1, 0.2, 0.3, blink))
			_text("MOVE!", Vector2(c, y0 + main.EDGE_ZONE / 2.0 + 14), 40, Color(1, 0.4, 0.5, 0.9), true)
		else:
			draw_rect(r, Color(1, 0.25, 0.35, 0.55))
			var core := Rect2(0, y0 + main.EDGE_ZONE * 0.3, Arena.W, main.EDGE_ZONE * 0.4)
			draw_rect(core, Color(1, 0.9, 0.9, 0.85))
	if RunState.doom > 0 and main.mode == "play":
		_text("DOOM %d" % RunState.doom, Vector2(24, 26), 20, Color(1, 0.35, 0.45, 0.85))
	if not RunState.curses.is_empty() and main.mode == "play":
		var cy := 200.0 if main.combo < 3 else 300.0
		_text("CURSES", Vector2(24, cy), 18, Color("f38ba8"))
		for id in RunState.curses:
			cy += 22.0
			_text("%s x%d" % [id.to_upper(), RunState.curses[id]], Vector2(24, cy), 18, Color(1, 0.55, 0.6, 0.85))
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
		# one fixed font size, scaled for the pop (new sizes cost a glyph re-render)
		var k: float = 1.0 + 0.4 * main.combo_pop
		var fade := clampf(1.0 - main.combo_t / main.COMBO_WINDOW, 0.25, 1.0)
		draw_set_transform(Vector2(28, 240), 0.0, Vector2(k, k))
		_text("x%d" % main.combo, Vector2.ZERO, 64, Color(Color("fab387"), fade))
		draw_set_transform(Vector2.ZERO)
		_text("COMBO", Vector2(32, 272), 22, Color(1, 1, 1, 0.7 * fade))

	if banner_t > 0.0 and main.mode == "play":
		var a := clampf(banner_t * 2.0, 0.0, 1.0)
		# lifted above the pick cards while they are up
		var bs := 44
		while bs > 20 and ThemeDB.fallback_font.get_string_size(banner, HORIZONTAL_ALIGNMENT_LEFT, -1, Pix.fs(bs)).x > Arena.W - 30.0:
			bs -= 4
		_text(banner, Vector2(c, 850.0 if main.gate_active() else 1130.0), bs, Color(1, 1, 1, a), true)

	if main.mode == "over":
		draw_rect(Rect2(0, 0, Arena.W, Arena.H), Color(Look.INK, 0.72))
		if RunState.won:
			_text("VICTORY", Vector2(c, 470), 96, Color("f9e2af"), true)
			if RunState.endless:
				_text("Endless HEAT %d" % RunState.heat, Vector2(c, 395), 32, Color("fab387"), true)
		else:
			_text("BONKED!", Vector2(c, 470), 96, Color("f38ba8"), true)
		_text("Stage %d  ·  Wave %d" % [RunState.stage, RunState.wave], Vector2(c, 580), 36, Color.WHITE, true)
		_text("%d bops  ·  level %d  ·  %ds" % [RunState.kills, RunState.level, int(RunState.time)], Vector2(c, 640), 32, Color(1, 1, 1, 0.75), true)
		if Meta.daily:
			var dl := "NEW DAILY BEST!" if Meta.daily_new_best else "Daily best %d" % Meta.daily_best
			_text(dl, Vector2(c, 420), 30, Color("89b4fa"), true)
		var best: Dictionary = Style.RANKS[Style.best_rank]
		_text("SCORE %d" % Style.score, Vector2(c, 730), 48, Color("f9e2af"), true)
		_text("Best style: %s  %s" % [best["letter"], best["name"]], Vector2(c, 790), 32, best["color"], true)
		var pop := clampf(main.over_t * 2.0, 0.0, 1.0)
		_text("+%d FEATHERS" % Meta.last_earned, Vector2(c, 870), int(30 + 16 * pop), Color("f9e2af"), true)
		var extra := ""
		if not Meta.last_completed.is_empty():
			extra = "  ·  %d mission%s done" % [Meta.last_completed.size(), "" if Meta.last_completed.size() == 1 else "s"]
		_text("%d total%s" % [Meta.feathers, extra], Vector2(c, 910), 24, Color(1, 1, 1, 0.55), true)
		if not Meta.last_unlocks.is_empty():
			var names: Array = Meta.last_unlocks.slice(0, 2).map(func(id): return Catalog.upgrade(id).title.to_upper())
			var more := Meta.last_unlocks.size() - names.size()
			var line := "NEW: " + ", ".join(names) + ("  +%d more" % more if more > 0 else "")
			_text(line, Vector2(c, 958), int(26 + 6 * pop), Color("a6e3a1"), true)


## Ultrakill-style meter: big rank letter, its name, a draining bar, and a feed of bonuses.
var _slot_flash := {}


func flash_slot(id: String) -> void:
	_slot_flash[id] = 1.0


## Level-up picks: two see-through cards, lower left of the arena. 1 / 2 (or tap) to take one.
func _draw_pick_bar() -> void:
	var g: ChoiceGate = null
	for c in main.orbs_node.get_children():
		if not c.resolved:
			g = c
	if g == null:
		_draw_inventory()
		return
	# the inventory stays in the bottom strip; the picks float over the arena
	_draw_inventory()
	var more := RunState.pending_levels - 1
	var head := "LEVEL UP!  1 OR 2" + ("  (+%d)" % more if more > 0 else "")
	var pulse := 0.75 + 0.25 * sin(t * 8.0)
	var r0: Rect2 = main.PICK_RECTS[0]
	_text(head, Vector2(r0.position.x + 4, r0.position.y - 10), 18, Color(0.98, 0.89, 0.69, pulse))
	var font := ThemeDB.fallback_font
	for i in 2:
		var u: UpgradeData = g.top_upgrade if i == 0 else g.bottom_upgrade
		var rarity: int = g.top_rarity if i == 0 else g.bottom_rarity
		var curse: String = g.top_curse if i == 0 else g.bottom_curse
		var r: Rect2 = main.PICK_RECTS[i]
		var x := r.position.x
		var y0 := r.position.y
		var h := r.size.y
		var col: Color = ChoiceGate.color_for(u) if rarity == ChoiceGate.COMMON else ChoiceGate.RARITY_COLORS[rarity]
		# see-through: the game stays visible behind the card
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(Look.STRIP, 0.55)
		sb.border_color = Color(col, 0.8)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(20)
		draw_style_box(sb, r)
		# key chip
		draw_rect(Rect2(x + 6, y0 + 6, 26, 26), Color(col, 0.7))
		draw_string(font, Vector2(x + 12, y0 + 27), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Look.INK)
		Pix.icon(self, u.id, Vector2(x + 60, y0 + h / 2.0 + 6), 2.5, Color(1, 1, 1, 0.8))
		var tx: float = x + 96.0
		var tw: float = r.size.x - 104.0
		_fit(font, u.title.to_upper(), Vector2(tx, y0 + 42), 30, tw, col if rarity != ChoiceGate.COMMON else Color.WHITE)
		var sub := StatsText.preview(u, ChoiceGate.RARITY_MULT[rarity])
		var sub_col := Color(1, 1, 1, 0.85)
		if curse != "":
			sub = "CURSED: " + RunState.CURSES[curse]
			sub_col = Color("f38ba8")
		elif rarity != ChoiceGate.COMMON:
			sub = ChoiceGate.RARITY_NAMES[rarity] + "  " + sub
		_fit(font, sub, Vector2(tx, y0 + 80), 20, tw, sub_col)


## One line of text, shrunk (then cut) to fit a width.
func _fit(font: Font, s: String, pos: Vector2, size: int, width: float, color: Color) -> void:
	var sz := size
	while sz > 15 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
		sz -= 1
	while s.length() > 3 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
		s = s.substr(0, s.length() - 2) + "."
	draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 6, Look.INK)
	draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, color)


## Bottom strip: weapon and passive slots with level pips, like a survivors game,
## so it's clear what's being built and how close each item is to MAX.
func _draw_inventory() -> void:
	var y0 := Arena.BOTTOM + 26.0
	draw_rect(Rect2(0, Arena.BOTTOM + 24.0, Arena.W, Arena.H - Arena.BOTTOM - 24.0), Look.STRIP)
	var groups := [[RunState.slot_items(true), RunState.WEAPON_SLOTS, 14.0], [RunState.slot_items(false), RunState.PASSIVE_SLOTS, Arena.W / 2.0 + 8.0]]
	for g in groups:
		var items: Array = g[0]
		for i in int(g[1]):
			var x: float = g[2] + i * 86.0
			var cell := Rect2(x, y0, 80, 30)
			if i >= items.size():
				draw_rect(Rect2(x + 2, y0 + 2, 26, 26), Color(1, 1, 1, 0.08))
				continue
			var u: UpgradeData = items[i]
			var lv := RunState.upgrade_level(u.id)
			var maxed := lv >= u.max_level
			var fl: float = _slot_flash.get(u.id, 0.0)
			if fl > 0.0:
				draw_rect(cell.grow(3), Color(0.98, 0.89, 0.69, fl * 0.6))
			Pix.icon(self, u.id, Vector2(x + 16, y0 + 16), 2.0)
			if maxed:
				_text("MAX", Vector2(x + 36, y0 + 25), 18, Color("f9e2af"))
			else:
				for k in u.max_level:
					var px := x + 36.0 + k * 9.0
					draw_rect(Rect2(px, y0 + 8, 7, 16), Color("f9e2af") if k < lv else Color(1, 1, 1, 0.18))


func _draw_style_meter() -> void:
	if main.mode != "play":
		return
	var info := Style.rank_info()
	var col: Color = info["color"]
	var x := Arena.W - 250.0
	var y := Arena.TOP + 16.0
	draw_style_box(_meter_box, Rect2(x - 12, y, 250, 112))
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
