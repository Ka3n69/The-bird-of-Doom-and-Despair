class_name ChoiceGate
extends Node2D
## Level-up choice as a full-height gate split into a top and bottom zone.
## Whichever half the bird is in when the gate reaches it is the upgrade it gets.
## The director keeps obstacles out of the gate's path.

const WIDTH := 150.0

var top_upgrade: UpgradeData
var bottom_upgrade: UpgradeData
var t := 0.0
var resolved := false


static func color_for(u: UpgradeData) -> Color:
	if u.mode == "heal":
		return Color("f38ba8")
	if u.stat.begins_with("hammer"):
		return Color("cdd6f4")
	if u.stat == "magnet":
		return Color("a6e3a1")
	return Color("f9e2af")


func mid_y() -> float:
	return (Arena.TOP + Arena.BOTTOM) / 2.0


func pick_for(y: float) -> UpgradeData:
	return top_upgrade if y < mid_y() else bottom_upgrade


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
	draw_rect(Rect2(left, top, -left - WIDTH / 2.0, mid - top), Color(c_top, 0.06))
	draw_rect(Rect2(left, mid, -left - WIDTH / 2.0, bottom - mid), Color(c_bottom, 0.06))
	_zone(top_upgrade, top, mid)
	_zone(bottom_upgrade, mid, bottom)
	var x := left
	while x < WIDTH / 2.0:
		draw_line(Vector2(x, mid), Vector2(min(x + 28.0, WIDTH / 2.0), mid), Color("f38ba8"), 5.0)
		x += 44.0
	draw_line(Vector2(-WIDTH / 2.0, mid), Vector2(WIDTH / 2.0, mid), Color("f38ba8"), 6.0)


func _zone(u: UpgradeData, y0: float, y1: float) -> void:
	var c := color_for(u)
	var glow := 0.16 + 0.06 * sin(t * 6.0)
	draw_rect(Rect2(-WIDTH / 2.0, y0, WIDTH, y1 - y0), Color(c, glow))
	draw_rect(Rect2(-WIDTH / 2.0, y0, 6, y1 - y0), Color(c, 0.9))
	draw_rect(Rect2(WIDTH / 2.0 - 6, y0, 6, y1 - y0), Color(c, 0.9))
	var cy := (y0 + y1) / 2.0
	var icon := ""
	for w in u.title.split(" "):
		icon += w.substr(0, 1)
	_label(icon, Vector2(0, cy + 10), 64, c)
	_label(u.title.to_upper(), Vector2(0, cy - 70), 26, Color.WHITE)
	_label(StatsText.preview(u), Vector2(0, cy + 70), 20, Color(1, 1, 1, 0.85))


func _label(text: String, pos: Vector2, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := pos - Vector2(w / 2.0, 0)
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0, 0, 0, 0.9))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
