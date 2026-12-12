class_name Pickup
extends Node2D
## Rare pickups that fly in and must be steered to:
## nuke clears the screen, chest hands out a free upgrade.

var kind := "chest"
var t := 0.0
var base_y := 0.0


func _physics_process(delta: float) -> void:
	t += delta
	position.x -= Arena.SCROLL_SPEED * RunState.speed_mult * 0.8 * delta
	position.y = base_y + sin(t * 3.0) * 40.0
	if position.x < -60.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var glow := 0.5 + 0.5 * sin(t * 8.0)
	if kind == "nuke":
		draw_circle(Vector2.ZERO, 40.0 + 6.0 * glow, Color(1, 0.3, 0.3, 0.15))
		draw_circle(Vector2.ZERO, 24.0, Color("f38ba8"))
		draw_circle(Vector2.ZERO, 16.0, Color("1e1e2e"))
		for i in 3:
			var a := t * 2.0 + TAU * i / 3.0
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a - 0.45) * 15.0, Vector2.from_angle(a + 0.45) * 15.0]), Color("f9e2af"))
		draw_circle(Vector2.ZERO, 4.0, Color("1e1e2e"))
	else:
		draw_circle(Vector2.ZERO, 40.0 + 6.0 * glow, Color(0.98, 0.89, 0.69, 0.15))
		draw_rect(Rect2(-24, -14, 48, 32), Color("b4637a"))
		draw_rect(Rect2(-26, -22, 52, 12), Color("e07a4f"))
		draw_rect(Rect2(-5, -12, 10, 12), Color("f9e2af"))
		draw_rect(Rect2(-24, -14, 48, 32), Color("f9e2af"), false, 3.0)
