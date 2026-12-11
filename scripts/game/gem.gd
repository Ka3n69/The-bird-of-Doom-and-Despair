class_name Gem
extends Node2D
## XP pickup. Drifts left; gets pulled in once inside the bird's magnet range.
## Risky gems sit in tight spots (pillar gaps, beside zappers), scroll with the
## world, ignore the magnet and are worth more: you have to fly through them.

var main: Node
var value := 1
var vel := Vector2.ZERO
var attract := false
var risky := false
var t := 0.0


func _ready() -> void:
	if not risky:
		vel = Vector2(randf_range(-80, 80), randf_range(-140, 60))


func _physics_process(delta: float) -> void:
	t += delta
	if attract:
		var to: Vector2 = main.bird.position - position
		vel = vel.move_toward(to.normalized() * 1100.0, 4000.0 * delta)
	elif risky:
		vel = Vector2(-Arena.SCROLL_SPEED * RunState.speed_mult, 0)
	else:
		vel = vel.move_toward(Vector2(-70, 0), 260.0 * delta)
	position += vel * delta
	if position.x < -30.0:
		queue_free()
	if risky:
		queue_redraw()


func _draw() -> void:
	if risky:
		var s := 15.0 + sin(t * 10.0) * 2.0
		draw_circle(Vector2.ZERO, s * 1.6, Color(0.98, 0.89, 0.69, 0.18))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -s), Vector2(s * 0.7, 0), Vector2(0, s), Vector2(-s * 0.7, 0)]), Color("f9e2af"))
		draw_colored_polygon(PackedVector2Array([Vector2(0, -s * 0.5), Vector2(s * 0.35, 0), Vector2(0, s * 0.5), Vector2(-s * 0.35, 0)]), Color.WHITE)
		return
	var s := minf(9.0 + value * 2.0, 20.0)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -s), Vector2(s * 0.7, 0), Vector2(0, s), Vector2(-s * 0.7, 0)]), Color("a6e3a1"))
