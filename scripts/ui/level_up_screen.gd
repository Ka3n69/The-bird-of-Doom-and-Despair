class_name LevelUpScreen
extends Control
## Level-up jackpot screen: the run stops, three picks spin in like slot reels
## and land one after another with confetti. Rare and better picks get a bigger
## show, and a legendary, evolution or cursed pick hits the JACKPOT fanfare.
## Pick with 1 / 2 / 3, a click or a tap. Extra level-ups roll straight on.

signal picked(index: int)

const CARD_W := 620.0
const CARD_H := 190.0
const CARD_X := (Arena.W - CARD_W) / 2.0
const CARD_Y := [350.0, 565.0, 780.0]
## When each reel stops, in seconds after the screen opens (first roll).
const STOPS := [0.55, 0.85, 1.15]
## Ignore input for a moment so a tap or click meant for flying doesn't pick.
const INPUT_DELAY := 0.3
const CONFETTI_COLS := [Color("f38ba8"), Color("f9e2af"), Color("a6e3a1"), Color("89b4fa"), Color("cba6f7"), Color("fab387"), Color("94e2d5")]

var choices: Array = []
var rarities: Array = []
var curses: Array = []
var more := 0
var t := 0.0
var stops: Array = []
var landed: Array = []
var jackpot := false
var _jackpot_done := false
var _hover := -1
var _confetti: Array = []
var _tick_t := 0.0
var _reel_ids: Array = []
var _auto_t := 0.0
var _taken := false
var _icon_pool: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	position = Vector2.ZERO
	size = Vector2(Arena.W, Arena.H)
	visible = false
	for u in Catalog.UPGRADES:
		if Pix.icon_tex(u.id) != null:
			_icon_pool.append(u.id)


## Show a fresh roll. quick: a shorter spin, for the second level-up in a row.
func open(c: Array, r: Array, cu: Array, queued: int, quick := false) -> void:
	choices = c
	rarities = r
	curses = cu
	more = queued
	t = 0.0
	_taken = false
	_auto_t = 0.0
	_jackpot_done = false
	jackpot = false
	for x in rarities:
		if x >= ChoiceGate.LEGENDARY:
			jackpot = true
	var k := 0.6 if quick else 1.0
	stops = []
	landed = []
	_reel_ids = []
	for i in choices.size():
		stops.append(STOPS[i] * k)
		landed.append(false)
		_reel_ids.append(_icon_pool.pick_random() if not _icon_pool.is_empty() else "")
	visible = true
	Sfx.play("levelup", -2.0, 0.0)
	_spray(Vector2(Arena.W / 2.0, -20.0), 90 if not quick else 40, true)
	queue_redraw()


func close() -> void:
	visible = false
	_confetti.clear()


func spinning() -> bool:
	return not landed.is_empty() and not landed[landed.size() - 1]


func _process(delta: float) -> void:
	if not visible:
		return
	t += delta
	# reels: spin icons until each one's stop time, then land with a ding
	_tick_t -= delta
	var tick := _tick_t <= 0.0
	if tick:
		_tick_t = 0.06
	for i in choices.size():
		if landed[i]:
			continue
		if t >= stops[i]:
			_land(i)
		elif tick and not _icon_pool.is_empty():
			_reel_ids[i] = _icon_pool.pick_random()
	if tick and spinning():
		Sfx.play("tick", -10.0, 0.1)
	if not spinning() and jackpot and not _jackpot_done:
		_jackpot_done = true
		Sfx.play("jackpot", 0.0, 0.0)
		_spray(Vector2(Arena.W / 2.0, -20.0), 160, true)
		_spray(Vector2(-10.0, 700.0), 50, false, Vector2(1, -1))
		_spray(Vector2(Arena.W + 10.0, 700.0), 50, false, Vector2(-1, -1))
	# confetti physics
	for p in _confetti:
		p["v"] += Vector2(0, 520.0) * delta
		p["v"].x *= 0.985
		p["v"].y = minf(p["v"].y, 420.0)
		p["p"] += p["v"] * delta + Vector2(sin(t * p["f"] + p["ph"]) * 50.0 * delta, 0)
		p["r"] += p["spin"] * delta
	_confetti = _confetti.filter(func(p): return p["p"].y < Arena.H + 40.0)
	# test pilot picks on its own
	if main_autoplay() and not spinning():
		_auto_t += delta
		if _auto_t > 0.4:
			_pick(randi() % choices.size())
	queue_redraw()


func main_autoplay() -> bool:
	return "--autoplay" in OS.get_cmdline_user_args()


func _land(i: int) -> void:
	landed[i] = true
	_reel_ids[i] = choices[i].id
	var r: int = rarities[i]
	Sfx.play("ding", -4.0 + 2.0 * mini(r, 2), 0.0, 1.0 + 0.12 * i + 0.1 * mini(r, 3))
	var c := _card_rect(i)
	_spray(c.get_center(), 18 + 14 * mini(r, 3), false)


func _spray(at: Vector2, n: int, from_top: bool, dir := Vector2.ZERO) -> void:
	for k in n:
		var v: Vector2
		if from_top:
			v = Vector2(randf_range(-260, 260), randf_range(60, 380))
			at = Vector2(randf_range(0.0, Arena.W), randf_range(-120.0, -10.0))
		elif dir != Vector2.ZERO:
			v = dir.normalized().rotated(randf_range(-0.5, 0.5)) * randf_range(500, 1000)
		else:
			v = Vector2.from_angle(randf() * TAU) * randf_range(200, 620) + Vector2(0, -200)
		_confetti.append({
			"p": at, "v": v, "r": randf() * TAU, "spin": randf_range(-10.0, 10.0),
			"w": randf_range(8.0, 16.0), "h": randf_range(5.0, 9.0),
			"c": CONFETTI_COLS.pick_random(), "f": randf_range(3.0, 7.0), "ph": randf() * TAU,
		})
	if _confetti.size() > 500:
		_confetti = _confetti.slice(_confetti.size() - 500)


func _card_rect(i: int) -> Rect2:
	var y: float = CARD_Y[i]
	if choices.size() < 3:
		y += 105.0 * (3 - choices.size())
	return Rect2(CARD_X, y, CARD_W, CARD_H)


func _card_at(p: Vector2) -> int:
	for i in choices.size():
		if _card_rect(i).has_point(p):
			return i
	return -1


func _input(event: InputEvent) -> void:
	if not visible or _taken:
		return
	var pressed_pos := Vector2(-1, -1)
	if event is InputEventScreenTouch and event.pressed:
		pressed_pos = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed_pos = event.position
	elif event is InputEventMouseMotion:
		var h := _card_at(event.position)
		if h != _hover:
			_hover = h
	var key := -1
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1, KEY_KP_1:
				key = 0
			KEY_2, KEY_KP_2:
				key = 1
			KEY_3, KEY_KP_3:
				key = 2
	if key < 0 and pressed_pos.x < 0.0:
		return
	get_viewport().set_input_as_handled()
	if t < INPUT_DELAY:
		return
	if spinning():
		# any press skips to the end of the spin
		for i in choices.size():
			if not landed[i]:
				_land(i)
		return
	var i := key if key >= 0 else _card_at(pressed_pos)
	if i >= 0 and i < choices.size():
		_pick(i)


func _pick(i: int) -> void:
	_taken = true
	var c := _card_rect(i)
	_spray(c.get_center(), 60, false)
	picked.emit(i)


func _draw() -> void:
	if not visible:
		return
	var font := ThemeDB.fallback_font
	var title_font: Font = Pix.title_font if Pix.title_font else font
	# backdrop + slowly turning sunburst rays
	draw_rect(Rect2(-400, -400, Arena.W + 800, Arena.H + 800), Color(0.03, 0.02, 0.08, 0.86))
	var center := Vector2(Arena.W / 2.0, 560.0)
	var rays := 16
	var gold := Color("f9e2af")
	for k in rays:
		var a0 := t * 0.35 + k * TAU / rays
		var pts := PackedVector2Array([center, center + Vector2.from_angle(a0) * 1100.0, center + Vector2.from_angle(a0 + TAU / rays * 0.5) * 1100.0])
		draw_colored_polygon(pts, Color(gold, 0.05 if not jackpot or spinning() else 0.1))
	# title, bouncing in
	var pop := minf(1.0, t / 0.25)
	var bounce := 1.0 + 0.15 * sin(pop * PI) + 0.03 * sin(t * 6.0)
	var head := "JACKPOT!" if jackpot and not spinning() else "LEVEL UP!"
	var hcol := Color("f9e2af") if head == "JACKPOT!" else Color("89dceb")
	var hs := int(96 * bounce)
	var hw := title_font.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x
	var hp := Vector2(Arena.W / 2.0 - hw / 2.0, 250.0)
	draw_string_outline(title_font, hp, head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, 14, Color(0, 0, 0, 0.9))
	draw_string(title_font, hp, head, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, hcol)
	var sub := "PICK ONE" + ("   ·   %d MORE TO GO" % more if more > 0 else "")
	_centered(font, sub, 300.0, 30, Color(1, 1, 1, 0.8))
	# cards
	for i in choices.size():
		_draw_card(font, i)
	var hint := "SPINNING..." if spinning() else "PRESS 1, 2 OR 3  ·  OR TAP A CARD"
	_centered(font, hint, 1030.0, 30, Color(1, 1, 1, 0.55 + 0.25 * sin(t * 5.0)))
	# confetti on top of everything
	for p in _confetti:
		draw_set_transform(p["p"], p["r"], Vector2(1, absf(sin(t * p["f"] + p["ph"])) * 0.8 + 0.2))
		draw_rect(Rect2(-p["w"] / 2.0, -p["h"] / 2.0, p["w"], p["h"]), p["c"])
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_card(font: Font, i: int) -> void:
	var r := _card_rect(i)
	var u: UpgradeData = choices[i]
	var rar: int = rarities[i]
	var done: bool = landed[i]
	var col: Color = ChoiceGate.color_for(u) if rar == ChoiceGate.COMMON else ChoiceGate.RARITY_COLORS[rar]
	if not done:
		col = Color("6c7086")
	# pop when a reel lands
	var since: float = t - stops[i]
	var s := 1.0
	if done and since < 0.2:
		s = 1.0 + 0.08 * sin(clampf(since / 0.2, 0.0, 1.0) * PI)
	if done and i == _hover:
		s = maxf(s, 1.04)
	var rr := Rect2(r.get_center() - r.size * s / 2.0, r.size * s)
	if done and rar >= ChoiceGate.RARE:
		# glow behind better picks
		var g := 6.0 + 4.0 * sin(t * 6.0)
		var glow := StyleBoxFlat.new()
		glow.bg_color = Color(col, 0.25)
		glow.set_corner_radius_all(24)
		draw_style_box(glow, rr.grow(g))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("1e1e2e")
	sb.border_color = col
	sb.set_border_width_all(5 if done and i == _hover else 4)
	sb.set_corner_radius_all(18)
	draw_style_box(sb, rr)
	# key chip
	var chip := Rect2(rr.position + Vector2(14, 14), Vector2(40, 40))
	draw_rect(chip, col)
	draw_string(font, chip.position + Vector2(11, 33), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("11111b"))
	# reel window with the icon
	var win := Rect2(rr.position + Vector2(66, 30), Vector2(130, 130))
	draw_rect(win, Color(0, 0, 0, 0.45))
	draw_rect(win, Color(col, 0.6), false, 3.0)
	var id: String = _reel_ids[i]
	if id != "":
		var off := 0.0
		if not done:
			off = fmod(t * 900.0, 40.0) - 20.0   # blur-ish jitter while spinning
		Pix.icon(self, id, win.get_center() + Vector2(0, off), 6.0, Color(1, 1, 1, 0.6 if not done else 1.0))
	var tx := win.end.x + 22.0
	var tw := rr.end.x - tx - 18.0
	if not done:
		draw_string(font, Vector2(tx, rr.position.y + 105), "? ? ?", HORIZONTAL_ALIGNMENT_LEFT, -1, 60, Color(1, 1, 1, 0.5))
		return
	var line_y := rr.position.y + 62
	if rar != ChoiceGate.COMMON:
		_fit(font, ChoiceGate.RARITY_NAMES[rar] + "!", Vector2(tx, rr.position.y + 44), 26, tw, col)
		line_y += 14
	_fit(font, u.title.to_upper(), Vector2(tx, line_y + 30), 48, tw, Color.WHITE)
	var desc := StatsText.preview(u, ChoiceGate.RARITY_MULT[rar])
	_fit(font, desc, Vector2(tx, line_y + 74), 28, tw, Color(1, 1, 1, 0.8))
	var cu: String = curses[i]
	if cu != "":
		_fit(font, "CURSE: " + RunState.CURSES[cu], Vector2(tx, line_y + 106), 24, tw, Color("f38ba8"))


func _centered(font: Font, s: String, y: float, size: int, color: Color) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(Arena.W / 2.0 - w / 2.0, y)
	draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0, 0, 0, 0.8))
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## One line of text, shrunk (then cut) to fit a width.
func _fit(font: Font, s: String, pos: Vector2, size: int, width: float, color: Color) -> void:
	var sz := size
	while sz > 20 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
		sz -= 4
	while s.length() > 3 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
		s = s.substr(0, s.length() - 2) + "."
	draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 6, Color(0, 0, 0, 0.75))
	draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, color)
