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
	var name := "nuke" if kind == "nuke" else "chest"
	var tint := Color(1, 0.3, 0.3, 0.15) if kind == "nuke" else Color(0.98, 0.89, 0.69, 0.15)
	draw_circle(Vector2.ZERO, 40.0 + 6.0 * glow, tint)
	Pix.draw(self, name, Vector2.ZERO, Pix.loop_frame(name, t), Pix.SCALE)
