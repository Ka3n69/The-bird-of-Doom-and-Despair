class_name Enemy
extends Node2D
## One enemy. Behaviour and stats come from its EnemyData.

## Sprite sheet override (e.g. GLOBULE's splits); "" uses the normal one.
var sprite := ""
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
	if d.behaviour == "sniper":
		state = 20
		hover_target = Vector2(Arena.W - 60.0, randf_range(Arena.TOP + 100.0, Arena.BOTTOM - 100.0))
		timer = randf_range(1.0, 2.0)
	if d.behaviour == "shooter":
		state = 10
		hover_target = Vector2(randf_range(Arena.W * 0.62, Arena.W - 70.0), randf_range(Arena.TOP + 120.0, Arena.BOTTOM - 120.0))
		timer = randf_range(1.0, 1.8)


func _physics_process(delta: float) -> void:
	born += delta
	flash = max(0.0, flash - delta)
	if data.behaviour == "shooter":
		_shooter(delta)
	elif data.behaviour == "sniper":
		_sniper(delta)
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
				vel = _aim_at(data.charge_speed) * data.charge_speed * (0.85 + 0.25 * RunState.threat())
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


## Sniper: parks on the right edge, tracks the bird with a thin laser sight,
## locks it for a moment (the dodge window), then fires an instant beam.
var aim := Vector2.LEFT
var beam_t := 0.0


func _sniper(delta: float) -> void:
	var bird: Node2D = main.bird
	beam_t = max(0.0, beam_t - delta)
	match state:
		20:
			var to := hover_target - position
			if to.length() < 8.0:
				state = 21
			else:
				position += to.normalized() * data.speed * delta
		21:
			position.y = move_toward(position.y, hover_target.y + sin(born) * 40.0, 60.0 * delta)
			timer -= delta
			if timer <= 0.0:
				state = 22
				timer = 0.9
				Sfx.play("close", -8.0, 0.0, 1.6)
		22:  # tracking
			aim = (bird.position - position).normalized()
			timer -= delta
			if timer <= 0.0:
				state = 23
				timer = 0.35
		23:  # locked: get out of the line
			timer -= delta
			if timer <= 0.0:
				_snipe()
				state = 21
				timer = data.shot_interval / RunState.threat()


func _snipe() -> void:
	beam_t = 0.15
	Sfx.play("launch", -4.0, 0.0, 1.8)
	Juice.add_shake(5.0)
	var bird: Node2D = main.bird
	var rel: Vector2 = bird.position - position
	var along := rel.dot(aim)
	var off := (rel - aim * along).length()
	if along > 0.0 and off < Bird.HITBOX + 7.0:
		if main.overdrive_t > 0.0:
			main._block(bird.position, true)
		elif not main.gate_ward():
			bird.hurt(0.5)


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


## Where to aim. On DOOM 2+ enemies lead the bird: they aim where it will be
## when the shot arrives, so flying in a straight line stops being safe.
func _aim_at(speed: float) -> Vector2:
	var target: Vector2 = main.bird.position
	if RunState.doomed(2) and speed > 0.0:
		var t := clampf(position.distance_to(target) / speed, 0.0, 1.2)
		target.y = clampf(target.y + main.bird.vel_y * t * 0.8, Arena.TOP + 20.0, Arena.BOTTOM - 20.0)
	return (target - position).normalized()


func _fire(charged: bool) -> void:
	var dir: Vector2 = _aim_at(330.0 * RunState.threat())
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
	# wardens shrug off bullets from the front: use the hammer or blasts
	if data.shielded and source in ["blaster", "launch"] and dir.x > 0.0:
		amount *= 0.15
		if randf() < 0.2:
			Juice.burst(position - Vector2(radius, 0), Color.WHITE, 3, 200.0)
	var dealt: float = amount * main.combo_mult()
	if not self is Boss:
		RunState.record_damage(minf(dealt, hp))
	hp -= dealt
	if flash <= 0.0 and source in ["blaster", "bouncer", "launch"]:
		Juice.anim("hit_spark", position - Vector2(radius * 0.6, 0) + Vector2(randf_range(-6, 6), randf_range(-10, 10)), 2.0)
	flash = 0.08
	position += dir * (4.0 if data.heavy else 10.0) * (3.0 if source != "blaster" else 1.0)
	if hp <= 0.0:
		dead = true
		if not self is Boss:
			RunState.record_kill_time(born / (3.0 if elite else 1.0))
		_revenge()
		if data.split > 0:
			_split.call_deferred()
		Events.enemy_killed.emit(self, source)
		queue_free()


func _split() -> void:
	for i in data.split:
		var y := clampf(position.y + (i - (data.split - 1) / 2.0) * 50.0, Arena.TOP + 40.0, Arena.BOTTOM - 40.0)
		main.spawn_enemy(Catalog.ENEMIES["normie"], y, max_hp / data.hp * 0.4)
		var kids: Array = main.enemies_node.get_children()
		var kid: Node2D = kids[kids.size() - 1]
		kid.position = Vector2(position.x, y)
		kid.elite = false
		kid.hp = minf(kid.hp, max_hp * 0.25)
		kid.max_hp = kid.hp
		kid.state = 1
		kid.timer = 0.4


## Late game: some enemies burst into a ring of slow bullets when they die,
## so mowing everything down still means dodging the fallout.
func _revenge() -> void:
	if ((RunState.level < 10 or RunState.calm()) and not RunState.doomed(7) and not elite) or self is Boss:
		return
	var chance := 1.0 if elite else clampf(0.015 * (RunState.level - 9), 0.0, 0.25) + 0.15 * RunState.curse("revenge") + (0.2 if RunState.doomed(7) else 0.0)
	if randf() >= chance:
		return
	var n := 8 if elite else 5
	var off := randf() * TAU
	for i in n:
		var d := Vector2.from_angle(off + TAU * i / n)
		main.pool.fire(position + d * 10.0, d * 170.0, true, 8.0, 0.5, Color("f38ba8"))


func _facing() -> Vector2:
	var bird: Node2D = main.bird
	if data.behaviour == "sniper":
		return aim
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
	if data.behaviour == "sniper" and (state == 22 or state == 23):
		var col := Color(1, 0.3, 0.4, 0.35) if state == 22 else Color(1, 0.15, 0.25, 0.6 + 0.4 * sin(born * 60.0))
		draw_line(Vector2.ZERO, aim * 1400.0, col, 2.0 if state == 22 else 5.0)
	if beam_t > 0.0:
		draw_line(Vector2.ZERO, aim * 1400.0, Color(1, 0.9, 0.95, 0.95), 14.0)
		draw_line(Vector2.ZERO, aim * 1400.0, Color(1, 0.3, 0.45, 0.6), 26.0)
	if data.shielded:
		draw_arc(Vector2.ZERO, r + 12.0, PI - 1.1, PI + 1.1, 16, Color(0.85, 0.9, 1.0, 0.9), 7.0)
	if elite:
		var glow := 0.18 + 0.1 * sin(Time.get_ticks_msec() / 120.0)
		draw_circle(Vector2.ZERO, r * 1.35, Color(0.98, 0.89, 0.69, glow))
	if not self is Boss:
		# pixel sprite, faces left; flipped while heading right. White flash on hit.
		var sheet: String = data.id + ("_elite_fly" if elite else "_fly")
		if sprite != "":
			sheet = sprite
		# map-themed version if the map has one, else the base sprite tinted
		var mp := Maps.current()
		var themed: String = mp["id"] + "_" + sheet
		var tint: Color = Color.WHITE
		if Pix.SHEETS.has(themed):
			sheet = themed
		else:
			tint = mp["enemy_tint"]
		if Pix.SHEETS.has(sheet):
			var mod := Color(4, 4, 4) if flash > 0.0 else tint
			Pix.draw(self, sheet, Vector2.ZERO, Pix.loop_frame(sheet, born), Pix.SCALE, 0.0, mod, f.x > 0.3)
		else:
			draw_colored_polygon(pts, c)
	if data.behaviour == "shooter":
		if charging > 0.0:
			draw_circle(f * r * 1.4, (1.0 - charging / 0.9) * 16.0, Color("f38ba8"))
	if state == 1:
		draw_arc(Vector2.ZERO, r + 8.0 + timer * 40.0, 0.0, TAU, 32, Color(c, 0.7), 3.0)
	if max_hp > 1.0 and hp < max_hp:
		draw_rect(Rect2(-r, -r - 16, r * 2.0, 6), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-r, -r - 16, r * 2.0 * hp / max_hp, 6), c)
