class_name PowerupOrb
extends Node2D
## A level-up choice floating through the level. Fly into it to take it;
## its partner bubble disappears. Missed bubbles come back a moment later.

const RADIUS := 48.0
const SPEED := 0.6  # fraction of the scroll speed, so there's time to read it

var upgrade: UpgradeData
var partner: PowerupOrb
var t := 0.0
var taken := false


func ring_color() -> Color:
	if upgrade.mode == "heal":
		return Color("f38ba8")
	if upgrade.stat.begins_with("hammer"):
		return Color("cdd6f4")
	if upgrade.stat == "magnet":
		return Color("a6e3a1")
	return Color("f9e2af")


func _physics_process(delta: float) -> void:
	t += delta
	position.x -= Arena.SCROLL_SPEED * SPEED * delta
	if position.x < -RADIUS * 2.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var c := ring_color()
	var font := ThemeDB.fallback_font
	var bob := sin(t * 5.0) * 4.0
	var o := Vector2(0, bob)
	draw_circle(o, RADIUS + 10.0 + sin(t * 8.0) * 3.0, Color(c, 0.15))
	draw_circle(o, RADIUS, Color(0.07, 0.07, 0.11, 0.92))
	draw_arc(o, RADIUS, 0.0, TAU, 40, c, 5.0)
	# initials as an icon
	var words := upgrade.title.split(" ")
	var icon := ""
	for w in words:
		icon += w.substr(0, 1)
	var isz := 40
	var iw := font.get_string_size(icon, HORIZONTAL_ALIGNMENT_LEFT, -1, isz).x
	draw_string(font, o + Vector2(-iw / 2.0, 14), icon, HORIZONTAL_ALIGNMENT_LEFT, -1, isz, c)
	# name above, stat change below
	_label(upgrade.title.to_upper(), o + Vector2(0, -RADIUS - 16), 26, Color.WHITE)
	_label(StatsText.preview(upgrade), o + Vector2(0, RADIUS + 34), 21, Color(1, 1, 1, 0.8))


func _label(text: String, pos: Vector2, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := pos - Vector2(w / 2.0, 0)
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 7, Color(0, 0, 0, 0.85))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
