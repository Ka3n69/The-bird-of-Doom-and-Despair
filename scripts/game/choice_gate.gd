class_name ChoiceGate
extends Node2D
## Level-up choice as a full-height gate split into a top and bottom zone.
## Whichever half the bird is in when the gate reaches it is the upgrade it gets.
## The director keeps obstacles out of the gate's path.

const WIDTH := 150.0
## Half the height of the middle SKIP band: flying through it passes on both
## picks and a fresh gate rolls in right after.
const SKIP_HALF := 100.0

## Rarity of each side. Rare and legendary give a bigger dose of the same upgrade.
const COMMON := 0
const RARE := 1
const LEGENDARY := 2
const EVOLUTION := 3
## Cursed: a huge pick (x2.5) that also adds a curse for the rest of the run.
const CURSED := 4
const RARITY_NAMES := ["COMMON", "RARE", "LEGENDARY", "EVOLUTION", "CURSED"]
const RARITY_COLORS := [Color.WHITE, Color("89b4fa"), Color("f9e2af"), Color("f38ba8"), Color("d20f39")]
const RARITY_MULT := [1.0, 1.5, 2.0, 1.0, 2.5]

var top_upgrade: UpgradeData
var bottom_upgrade: UpgradeData
var top_rarity := COMMON
var bottom_rarity := COMMON
var top_curse := ""
var bottom_curse := ""


func curse_for(y: float) -> String:
	return top_curse if y < mid_y() else bottom_curse
var t := 0.0
var resolved := false


static func color_for(u: UpgradeData) -> Color:
	if u.mode == "heal":
		return Color("f38ba8")
	if u.is_evolution():
		return RARITY_COLORS[EVOLUTION]
	match u.stat:
		"rockets":
			return Weapons.ROCKET_COLOR
		"well":
			return Weapons.WELL_COLOR
		"beam":
			return Weapons.BEAM_COLOR
	if u.stat.begins_with("hammer"):
		return Color("cdd6f4")
	if u.stat == "magnet":
		return Color("a6e3a1")
	return Color("f9e2af")


func mid_y() -> float:
	return (Arena.TOP + Arena.BOTTOM) / 2.0


func is_skip(y: float) -> bool:
	return absf(y - mid_y()) < SKIP_HALF


func pick_for(y: float) -> UpgradeData:
	return top_upgrade if y < mid_y() else bottom_upgrade


func rarity_for(y: float) -> int:
	return top_rarity if y < mid_y() else bottom_rarity


func _physics_process(delta: float) -> void:
	t += delta
	position.x -= Arena.SCROLL_SPEED * RunState.speed_mult * delta
	if position.x < -WIDTH:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var mid := mid_y() - position.y
	var top := Arena.TOP - position.y
	var bottom := Arena.BOTTOM - position.y
	# The whole screen splits into two zones along a red line, so it is always
	# clear which upgrade you will get: stay above or below the line.
	var left := -position.x
	var c_top := color_for(top_upgrade)
	var c_bottom := color_for(bottom_upgrade)
	var s0 := mid - SKIP_HALF
	var s1 := mid + SKIP_HALF
	draw_rect(Rect2(left, top, -left - WIDTH / 2.0, s0 - top), Color(c_top, 0.06))
	draw_rect(Rect2(left, s1, -left - WIDTH / 2.0, bottom - s1), Color(c_bottom, 0.06))
	_zone(top_upgrade, top_rarity, top, s0, top_curse)
	_zone(bottom_upgrade, bottom_rarity, s1, bottom, bottom_curse)
	# middle SKIP band: grey, with dashed red edges reaching back across the screen
	draw_rect(Rect2(-WIDTH / 2.0, s0, WIDTH, s1 - s0), Color(0.42, 0.44, 0.53, 0.35 + 0.08 * sin(t * 5.0)))
	_label("SKIP", Vector2(0, mid - 6), 34, Color("cdd6f4"))
	_label("new picks", Vector2(0, mid + 30), 18, Color(1, 1, 1, 0.7))
	for y in [s0, s1]:
		var x := left
		while x < WIDTH / 2.0:
			draw_line(Vector2(x, y), Vector2(min(x + 28.0, WIDTH / 2.0), y), Color("f38ba8"), 4.0)
			x += 44.0
		draw_line(Vector2(-WIDTH / 2.0, y), Vector2(WIDTH / 2.0, y), Color("f38ba8"), 6.0)


func _zone(u: UpgradeData, rarity: int, y0: float, y1: float, curse_id := "") -> void:
	var c := color_for(u)
	var edge: Color = c if rarity == COMMON else RARITY_COLORS[rarity]
	var glow := 0.16 + (0.06 + 0.06 * rarity) * sin(t * (6.0 + 4.0 * rarity))
	draw_rect(Rect2(-WIDTH / 2.0, y0, WIDTH, y1 - y0), Color(c, glow))
	var bw := 6.0 + 4.0 * mini(rarity, 3)
	if rarity == CURSED:
		draw_rect(Rect2(-WIDTH / 2.0, y0, WIDTH, y1 - y0), Color(0.3, 0.0, 0.05, 0.35 + 0.15 * sin(t * 9.0)))
	# pixel strip edges, tinted to the zone (thicker for rarer picks)
	bw = 8.0 * (2.0 + mini(rarity, 3) * 0.5)
	Pix.tile_v(self, "gate_strip_white", Rect2(-WIDTH / 2.0, y0, bw, y1 - y0), 0, Color(edge, 0.95), bw / 8.0)
	Pix.tile_v(self, "gate_strip_white", Rect2(WIDTH / 2.0 - bw, y0, bw, y1 - y0), 0, Color(edge, 0.95), bw / 8.0)
	if rarity >= LEGENDARY:
		# sparkles climbing the edges
		for i in 6:
			var sy := y0 + fmod(t * 160.0 + i * (y1 - y0) / 6.0, y1 - y0)
			draw_circle(Vector2(-WIDTH / 2.0 + bw / 2.0, sy), 5.0, Color.WHITE)
			draw_circle(Vector2(WIDTH / 2.0 - bw / 2.0, y1 - (sy - y0)), 5.0, Color.WHITE)
	var cy := (y0 + y1) / 2.0
	Pix.icon(self, u.id, Vector2(0, cy - 8), 5.0)
	_label(u.title.to_upper(), Vector2(0, cy - 70), 26, Color.WHITE)
	if rarity != COMMON:
		_label(RARITY_NAMES[rarity], Vector2(0, cy - 110), 24 + 4 * mini(rarity, 3), edge)
	if curse_id != "":
		_label("+ CURSE:", Vector2(0, cy + 110), 18, Color("f38ba8"))
		_label(RunState.CURSES[curse_id], Vector2(0, cy + 134), 15, Color("f38ba8"))
	_label(StatsText.preview(u, RARITY_MULT[rarity]), Vector2(0, cy + 70), 20, Color(1, 1, 1, 0.85))


func _label(text: String, pos: Vector2, size: int, color: Color) -> void:
	size = Pix.fs(size)
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := pos - Vector2(w / 2.0, 0)
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0, 0, 0, 0.9))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
