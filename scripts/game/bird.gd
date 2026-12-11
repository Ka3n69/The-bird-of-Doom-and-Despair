class_name Bird
extends Node2D
## The player. Hold to thrust, let go to fall. Weapons fire on their own.

var main: Node
var radius := 22.0
var vel_y := 0.0
var iframes := 0.0
var fire_t := 0.4
var thrusting := false
var anim := 0.0
var autoplay := "--autoplay" in OS.get_cmdline_user_args()


func _physics_process(delta: float) -> void:
	iframes = max(0.0, iframes - delta)
	thrusting = Input.is_action_pressed("thrust")
	if autoplay:
		# Test pilot: weave up and down through the middle of the screen.
		var goal := Arena.H * 0.5 + sin(Time.get_ticks_msec() / 900.0) * 380.0
		thrusting = position.y > goal and vel_y > -300.0
	if thrusting:
		vel_y -= RunState.stat("thrust") * delta
	vel_y += RunState.stat("gravity") * delta
	vel_y = clamp(vel_y, -650.0, 800.0)
	position.y += vel_y * delta
	if position.y < Arena.TOP + radius:
		position.y = Arena.TOP + radius
		vel_y = max(vel_y, 0.0)
	elif position.y > Arena.BOTTOM - radius:
		position.y = Arena.BOTTOM - radius
		vel_y = min(vel_y, 0.0)
	rotation = clamp(vel_y / 1800.0, -0.35, 0.45)

	fire_t -= delta
	if fire_t <= 0.0:
		fire_t = RunState.stat("fire_interval")
		_shoot()

	anim += delta * (20.0 if thrusting else 7.0)
	queue_redraw()


func _shoot() -> void:
	var dir := Vector2.RIGHT
	var target: Node2D = main.nearest_enemy(position)
	if target:
		dir = (target.position - position).normalized()
	var n := int(RunState.stat("projectiles"))
	for i in n:
		var spread := (i - (n - 1) / 2.0) * 0.16
		main.pool.fire(position + dir * radius, dir.rotated(spread) * RunState.stat("bullet_speed"),
			false, 9.0, RunState.stat("bullet_damage"), Color("f9e2af"), int(RunState.stat("pierce")))


## Returns true if the hit landed (false while invincible).
func hurt(amount: float) -> bool:
	if iframes > 0.0 or not RunState.running:
		return false
	iframes = 1.3
	RunState.damage(amount)
	Juice.add_shake(18.0)
	Juice.hitstop(0.09)
	Juice.burst(position, Color("f38ba8"), 14, 320.0)
	return true


func _draw() -> void:
	var a := 1.0
	if iframes > 0.0 and int(iframes * 16.0) % 2 == 0:
		a = 0.35
	# jetpack and flame
	draw_rect(Rect2(-radius - 12, -10, 15, 26), Color(0.55, 0.57, 0.68, a))
	if thrusting:
		var flame := 18.0 + sin(anim) * 7.0
		draw_colored_polygon(PackedVector2Array([Vector2(-radius - 12, 16), Vector2(-radius + 3, 16), Vector2(-radius - 4.5, 16 + flame)]), Color(0.98, 0.7, 0.35, a))
	# body
	draw_circle(Vector2.ZERO, radius, Color(0.54, 0.86, 0.92, a))
	# wing
	var wy := sin(anim) * 9.0
	draw_colored_polygon(PackedVector2Array([Vector2(-6, 3), Vector2(-26, -6 + wy), Vector2(-4, 13)]), Color(0.42, 0.74, 0.84, a))
	# eye and angry brow
	draw_circle(Vector2(9, -7), 6.5, Color(1, 1, 1, a))
	draw_circle(Vector2(11, -7), 3.2, Color(0, 0, 0, a))
	draw_line(Vector2(1, -17), Vector2(17, -12), Color(0.07, 0.07, 0.1, a), 3.5)
	# beak
	draw_colored_polygon(PackedVector2Array([Vector2(radius - 5, -2), Vector2(radius + 13, 4), Vector2(radius - 5, 10)]), Color(0.98, 0.7, 0.53, a))
