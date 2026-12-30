class_name FloatText
extends Node2D
## Popup text like BONK or PARRY that floats up and fades.

var text := ""
var color := Color.WHITE
var size := 34
var age := 0.0


func _process(delta: float) -> void:
	age += delta
	position.y -= 50.0 * delta
	modulate.a = clamp(1.6 - age * 1.6, 0.0, 1.0)
	var pop: float = lerp(1.7, 1.0, clampf(age / 0.12, 0.0, 1.0))
	scale = Vector2(pop, pop)
	if age > 1.0:
		queue_free()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var fsz := Pix.fs(size)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	draw_string_outline(font, Vector2(-w / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 8, Look.INK)
	draw_string(font, Vector2(-w / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, color)
