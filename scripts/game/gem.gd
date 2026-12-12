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
		draw_circle(Vector2.ZERO, 24.0 + sin(t * 10.0) * 3.0, Color(0.98, 0.89, 0.69, 0.15))
		Pix.draw(self, "gem_gold", Vector2.ZERO, Pix.loop_frame("gem_gold", t), 3.0)
		return
	Pix.draw(self, "gem_xp", Vector2.ZERO, Pix.loop_frame("gem_xp", t), 2.0 if value < 3 else 3.0)
