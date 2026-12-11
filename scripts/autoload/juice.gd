extends Node
## Hit feedback: screen shake, hitstop, particle bursts and floating text.

var shake := 0.0
var world: Node2D
var fx: Fx
var _stopping := false


func _process(delta: float) -> void:
	if world == null or not is_instance_valid(world):
		return
	if shake > 0.0:
		world.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
		shake = move_toward(shake, 0.0, 70.0 * delta)
	else:
		world.position = Vector2.ZERO


func add_shake(amount: float) -> void:
	shake = max(shake, amount)


## Freeze the game for a moment so big hits land.
func hitstop(seconds: float) -> void:
	if _stopping:
		return
	_stopping = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = 1.0
	_stopping = false


func burst(pos: Vector2, color: Color, count: int, speed := 300.0) -> void:
	if fx and is_instance_valid(fx):
		fx.burst(pos, color, count, speed)


func ring(pos: Vector2, radius: float, color: Color) -> void:
	if fx and is_instance_valid(fx):
		fx.ring(pos, radius, color)


func popup(text: String, pos: Vector2, color := Color.WHITE, size := 34) -> void:
	if world == null or not is_instance_valid(world):
		return
	var t := FloatText.new()
	t.text = text
	t.color = color
	t.size = size
	t.position = pos
	world.add_child(t)
