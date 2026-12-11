class_name Gem
extends Node2D
## XP pickup. Drifts left; gets pulled in once inside the bird's magnet range.

var main: Node
var value := 1
var vel := Vector2.ZERO
var attract := false


func _ready() -> void:
	vel = Vector2(randf_range(-80, 80), randf_range(-140, 60))


func _physics_process(delta: float) -> void:
	if attract:
		var to: Vector2 = main.bird.position - position
		vel = vel.move_toward(to.normalized() * 1100.0, 4000.0 * delta)
	else:
		vel = vel.move_toward(Vector2(-70, 0), 260.0 * delta)
	position += vel * delta
	if position.x < -30.0:
		queue_free()


func _draw() -> void:
	var s := 9.0 + value * 2.0
	draw_colored_polygon(PackedVector2Array([Vector2(0, -s), Vector2(s * 0.7, 0), Vector2(0, s), Vector2(-s * 0.7, 0)]), Color("a6e3a1"))
