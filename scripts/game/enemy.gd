class_name Enemy
extends Node2D
## One enemy. Behaviour and stats come from its EnemyData.

var main: Node
var data: EnemyData
var hp := 1.0
var max_hp := 1.0
var vel := Vector2.ZERO
var state := 0  # chargers: 0 enter, 1 wind-up, 2 charge. shooters: 10 move in, 11 hover
var timer := 0.0
var flash := 0.0
var dead := false
var hover_target := Vector2.ZERO
var bob := 0.0
var shot_count := 0
var charging := 0.0
var ring_offset := 0.0
## Elites: bigger, gold-rimmed, much tougher, drop 4x the XP.
var elite := false
var born := 0.0
var radius: float:
	get:
		return data.radius * (1.35 if elite else 1.0)


func setup(d: EnemyData, hp_scale: float) -> void:
	data = d
	hp = d.hp * hp_scale * (3.5 if elite else 1.0)
	max_hp = hp
	vel = Vector2(-d.speed, 0)
	if d.behaviour == "shooter":
		state = 10
		hover_target = Vector2(randf_range(Arena.W * 0.62, Arena.W - 70.0), randf_range(Arena.TOP + 120.0, Arena.BOTTOM - 120.0))
		timer = randf_range(1.0, 1.8)


func _physics_process(delta: float) -> void:
	born += delta
	flash = max(0.0, flash - delta)
	if data.behaviour == "shooter":
		_shooter(delta)
	else:
		_charger(delta)
	# once on screen, never get pushed back out where the bird can't aim
	if born > 1.5:
		position.x = minf(position.x, Arena.W - radius * 0.6)
		position.y = clampf(position.y, Arena.TOP + radius * 0.5, Arena.BOTTOM - radius * 0.5)
	queue_redraw()


func _charger(delta: float) -> void:
	var bird: Node2D = main.bird
	match state:
		0:
			position += vel * delta
			if position.x < bird.position.x - 90.0 or position.x < 50.0:
				_windup()
		1:
			timer -= delta
			vel = vel.move_toward(Vector2.ZERO, 1200.0 * delta)
			position += vel * delta
			if timer <= 0.0:
				vel = (bird.position - position).normalized() * data.charge_speed * (0.85 + 0.25 * RunState.threat())
				state = 2
		2:
			position += vel * delta
			if position.y < Arena.TOP + radius:
				position.y = Arena.TOP + radius
				vel.y = abs(vel.y)
			elif position.y > Arena.BOTTOM - radius:
				position.y = Arena.BOTTOM - radius
				vel.y = -abs(vel.y)
			if position.x < 40.0 or position.x > Arena.W - 40.0:
				position.x = clamp(position.x, 40.0, Arena.W - 40.0)
				_windup()


func _windup() -> void:
	state = 1
	timer = data.windup


func _shooter(delta: float) -> void:
	if state == 10:
		var to := hover_target - position
		if to.length() < 10.0:
			state = 11
			bob = 0.0
		else:
			position += to.normalized() * data.speed * delta
		return
	bob += delta * 2.0
	position.y = hover_target.y + sin(bob) * 26.0
	# drift back if knocked away from its spot (e.g. off the right edge)
	position.x = move_toward(position.x, hover_target.x, data.speed * delta)
	if charging > 0.0:
		charging -= delta
		if charging <= 0.0:
			_fire(true)
		return
	timer -= delta
	if timer <= 0.0:
		timer = data.shot_interval / RunState.threat()
		shot_count += 1
		if data.charged_every > 0 and shot_count % data.charged_every == 0:
			charging = 0.9
		else:
			_fire(false)


func _fire(charged: bool) -> void:
	var dir: Vector2 = (main.bird.position - position).normalized()
	if charged:
		main.pool.fire(position + dir * radius, dir * 290.0, true, 16.0, 1.0, Color("f38ba8"), 0, true)
		return
	var pattern := data.pattern
	if pattern == "aimed" and RunState.stage >= 2:
		pattern = "spread"
	match pattern:
		"spread":
			for a in [-0.28, 0.0, 0.28]:
				main.pool.fire(position + dir * radius, dir.rotated(a) * 330.0 * RunState.threat(), true, 9.0, 0.5, data.color)
		"ring":
			var n: int = 10 + 2 * mini(RunState.stage, 3)
			ring_offset += 0.25
			for i in n:
				var d := Vector2.from_angle(ring_offset + TAU * i / n)
				main.pool.fire(position + d * radius, d * 210.0 * RunState.threat(), true, 9.0, 0.5, data.color)
		_:
			main.pool.fire(position + dir * radius, dir * 350.0 * RunState.threat(), true, 9.0, 0.5, data.color)


func hit(amount: float, dir := Vector2.ZERO, source := "blaster") -> void:
	if dead:
		return
	hp -= amount
	flash = 0.08
	position += dir * (4.0 if data.heavy else 10.0) * (3.0 if source != "blaster" else 1.0)
	if hp <= 0.0:
		dead = true
		if not self is Boss:
			RunState.record_kill_time(born / (3.0 if elite else 1.0))
		_revenge()
		Events.enemy_killed.emit(self, source)
		queue_free()


## Late game: some enemies burst into a ring of slow bullets when they die,
## so mowing everything down still means dodging the fallout.
func _revenge() -> void:
	if RunState.level < 10 or self is Boss:
		return
	var chance := 1.0 if elite else clampf(0.015 * (RunState.level - 9), 0.0, 0.25) + 0.15 * RunState.curse("revenge")
	if randf() >= chance:
		return
	var n := 8 if elite else 5
	var off := randf() * TAU
	for i in n:
		var d := Vector2.from_angle(off + TAU * i / n)
		main.pool.fire(position + d * 10.0, d * 170.0, true, 8.0, 0.5, Color("f38ba8"))


func _facing() -> Vector2:
	var bird: Node2D = main.bird
	if data.behaviour == "shooter" or state == 1:
		return (bird.position - position).normalized()
	if vel.length() > 1.0:
		return vel.normalized()
	return Vector2.LEFT


func _draw() -> void:
	var f := _facing()
	var r := radius
	var c := Color.WHITE if flash > 0.0 else data.color
	var pts := PackedVector2Array([f * r * 1.25, f.rotated(2.4) * r, f.rotated(-2.4) * r])
	if elite:
		var glow := 0.25 + 0.15 * sin(Time.get_ticks_msec() / 120.0)
		draw_circle(Vector2.ZERO, r * 1.35, Color(0.98, 0.89, 0.69, glow))
	draw_colored_polygon(pts, c)
	if elite:
		var rim := pts.duplicate()
		rim.append(pts[0])
		draw_polyline(rim, Color("f9e2af"), 5.0)
	if data.heavy:
		pts.append(pts[0])
		draw_polyline(pts, Color(0.07, 0.07, 0.1), 5.0)
	if data.behaviour == "shooter":
		draw_circle(Vector2.ZERO, r * 0.3, Color(0.07, 0.07, 0.1))
		if charging > 0.0:
			draw_circle(f * r * 1.4, (1.0 - charging / 0.9) * 16.0, Color("f38ba8"))
	if state == 1:
		draw_arc(Vector2.ZERO, r + 8.0 + timer * 40.0, 0.0, TAU, 32, Color(c, 0.7), 3.0)
	if max_hp > 1.0 and hp < max_hp:
		draw_rect(Rect2(-r, -r - 16, r * 2.0, 6), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-r, -r - 16, r * 2.0 * hp / max_hp, 6), c)
