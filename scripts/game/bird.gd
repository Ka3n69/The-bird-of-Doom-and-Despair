class_name Bird
extends Node2D
## The player. Hold to thrust, let go to fall. The blaster and hammer act on their own:
## fly into enemies and charged shots and the hammer swings by itself.

const HAMMER_RANGE := 105.0
## Enemy bullets only hurt inside this small core (bullet-hell style), shown as a dot.
const HITBOX := 9.0

var main: Node
var radius := 22.0
var vel_y := 0.0
var iframes := 0.0
var fire_t := 0.4
var thrusting := false
var was_thrusting := false
var anim := 0.0
var squash := 0.0
var hammer_cd := 0.0
var swing_t := 0.0
var swing_angle := 0.0
var muzzle := 0.0
var autoplay := "--autoplay" in OS.get_cmdline_user_args()
var look_id := "grit"
## Where the body centre sits in the 32x32 bird sprites.
const BODY_ANCHOR := Vector2(17, 16)
var body_color := Color(0.54, 0.86, 0.92)
var wing_color := Color(0.42, 0.74, 0.84)
## Title screen preview: just animates, no physics.
var preview := false


func apply_look(b: Dictionary) -> void:
	look_id = b.get("sprite", b["id"])
	body_color = b["body"]
	wing_color = b["wing"]
	queue_redraw()


func _process(delta: float) -> void:
	if preview:
		anim += delta * 9.0
		queue_redraw()


## Dev test pilot: weave through the middle, steering around obstacles ahead.
func _pilot_goal() -> float:
	var goal := Arena.H * 0.5 + sin(Time.get_ticks_msec() / 900.0) * 300.0
	var best := INF
	for o in main.obstacles_node.get_children():
		var ahead: float = o.position.x - position.x
		if ahead < -o.half_width() or ahead > 380.0 or ahead > best:
			continue
		best = ahead
		if o.kind == "pillar":
			goal = (o.position.y + o.size.y / 2.0 + 90.0) if o.from_top else (o.position.y - o.size.y / 2.0 - 90.0)
		else:
			goal = o.position.y + (220.0 if position.y > o.position.y else -220.0)
	# dodge sniper lines
	for e in main.enemies_node.get_children():
		if not e.dead and e.data.behaviour == "sniper" and e.state >= 22:
			var rel: Vector2 = position - e.position
			var off: float = (rel - e.aim * rel.dot(e.aim)).length()
			if off < 90.0:
				goal = position.y + (220.0 if position.y < Arena.H * 0.5 else -220.0)
	return clampf(goal, Arena.TOP + 60.0, Arena.BOTTOM - 60.0)


func hammer_range() -> float:
	return HAMMER_RANGE * RunState.stat("hammer_reach")


func _physics_process(delta: float) -> void:
	if preview:
		return
	iframes = max(0.0, iframes - delta)
	thrusting = Input.is_action_pressed("thrust") or main.touching()
	if autoplay:
		# Test pilot: weave up and down through the middle of the screen.
		thrusting = position.y > _pilot_goal() and vel_y > -300.0
		if "--camp" in OS.get_cmdline_user_args():
			thrusting = false
	# Instant response: pressing kills any fall and kicks upward right away,
	# releasing cuts the climb so the bird starts dropping immediately.
	if thrusting and not was_thrusting:
		squash = 0.25
		vel_y = min(vel_y, -320.0)
	elif not thrusting and was_thrusting:
		vel_y = max(vel_y * 0.3, 0.0) if vel_y < 0.0 else vel_y
	was_thrusting = thrusting
	if thrusting:
		vel_y -= RunState.stat("thrust") * delta
	vel_y += RunState.stat("gravity") * delta
	vel_y = clamp(vel_y, -900.0, 1050.0)
	position.y += vel_y * delta
	if position.y < Arena.TOP + radius:
		position.y = Arena.TOP + radius
		vel_y = max(vel_y, 0.0)
	elif position.y > Arena.BOTTOM - radius:
		position.y = Arena.BOTTOM - radius
		vel_y = min(vel_y, 0.0)
	rotation = clamp(vel_y / 1800.0, -0.35, 0.45)
	squash = move_toward(squash, 0.0, delta * 1.6)
	var stretch := clampf(abs(vel_y) / 4000.0, 0.0, 0.12)
	scale = Vector2(1.0 + squash - stretch, 1.0 - squash + stretch)

	fire_t -= delta
	if fire_t <= 0.0:
		fire_t = RunState.stat("fire_interval") * (0.55 if main.frenzy else 1.0) * (0.6 if main.tailwind_t > 0.0 else 1.0)
		_shoot()
	muzzle = max(0.0, muzzle - delta)

	_hammer(delta)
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
		var col := Color("f9e2af")
		if main.frenzy:
			col = Color.from_hsv(fmod(anim * 0.05 + i * 0.15, 1.0), 0.6, 1.0)
		main.pool.fire(position + dir * radius, dir.rotated(spread) * RunState.stat("bullet_speed"),
			false, 11.0 if main.frenzy else 9.0, RunState.stat("bullet_damage"), col, int(RunState.stat("pierce")))
	muzzle = 0.06
	Sfx.play("shoot", -16.0, 0.15)


func _hammer(delta: float) -> void:
	hammer_cd -= delta
	swing_t = max(0.0, swing_t - delta)
	if hammer_cd > 0.0 or not RunState.running:
		return
	var reach := hammer_range()
	var target = null
	for e in main.enemies_node.get_children():
		if not e.dead and e.position.distance_to(position) < reach + e.radius:
			target = e
			break
	if target == null:
		for b in main.pool.bullets:
			if b.active and b.hostile and b.parryable and b.position.distance_to(position) < reach + b.radius:
				target = b
				break
	if target:
		hammer_cd = RunState.stat("hammer_cooldown")
		swing_t = 0.2
		swing_angle = (target.position - position).angle()
		Juice.anim("hammer_smear", position + Vector2.from_angle(swing_angle) * reach * 0.45, maxf(2.0, round(reach / 48.0 * 1.6)), swing_angle)
		main.hammer_swing(position, reach)


## Returns true if the hit landed (false while invincible).
var _god := "--god" in OS.get_cmdline_user_args()


func hurt(amount: float) -> bool:
	if _god:
		return false
	if iframes > 0.0 or not RunState.running:
		return false
	if main.weapons.shield_on > 0.0:
		main.weapons.shield_block(position)
		iframes = 0.3
		return false
	iframes = 1.3
	RunState.damage(amount)
	Style.hurt()
	Sfx.play("hurt")
	Juice.add_shake(22.0)
	Juice.hitstop(0.12)
	Juice.flash(Color("f38ba8"), 0.45)
	Juice.burst(position, Color("f38ba8"), 18, 360.0)
	return true


## Weapon stats that have a gear overlay sprite (assets/pixel/gear), drawn
## behind the bird (GEAR_BACK) or in front of it (GEAR_FRONT), back to front.
const GEAR_BACK := ["well", "rockets", "lightning", "beam"]
const GEAR_FRONT := ["ring", "shield", "bouncer", "mines", "screech"]


func _draw() -> void:
	var a := 1.0
	if iframes > 0.0 and int(iframes * 16.0) % 2 == 0:
		a = 0.35
	# hammer: a big swing arc while swinging, drawn only while swinging
	if swing_t > 0.0:
		var p := 1.0 - swing_t / 0.2
		var sweep := lerpf(-1.6, 1.4, p)
		var dir := Vector2.from_angle(swing_angle - rotation + sweep)
		var reach := hammer_range()
		draw_arc(Vector2.ZERO, reach * 0.85, swing_angle - rotation - 1.6, swing_angle - rotation + sweep, 24, Color(1, 1, 1, 0.35 * (1.0 - p)), 18.0)
		draw_line(Vector2.ZERO, dir * reach * 0.8, Color("bac2de"), 7.0)
		var head := dir * reach * 0.85
		var side := dir.orthogonal() * 22.0
		var back := dir * 18.0
		draw_colored_polygon(PackedVector2Array([head - side - back, head + side - back, head + side + back, head - side + back]), Color("cdd6f4"))
	if not preview and main.frenzy:
		Pix.draw(self, "overdrive_aura", Vector2.ZERO, Pix.loop_frame("overdrive_aura", anim / 9.0))
	# pixel sprite: flap cycle with flame while thrusting, idle (no flame) otherwise
	var sheet := look_id + ("_fly" if thrusting or preview else "_idle")
	var fr := Pix.loop_frame(sheet, anim / 9.0 * 1.3) if thrusting or preview else 0
	_draw_gear(GEAR_BACK, a)
	Pix.draw(self, sheet, Vector2.ZERO, fr, Pix.SCALE, 0.0, Color(1, 1, 1, a), false, BODY_ANCHOR)
	_draw_gear(GEAR_FRONT, a)
	# bullet ward while a power-up gate is up (see main.gate_ward)
	if not preview and main.gate_ward():
		var pulse := 0.5 + 0.5 * sin(anim * 0.6)
		draw_arc(Vector2.ZERO, radius + 26.0, 0.0, TAU, 32, Color(0.54, 0.86, 0.92, 0.35 + 0.3 * pulse), 4.0)
	# hitbox core: only this tiny dot gets hit by bullets
	if not preview:
		draw_circle(Vector2.ZERO, HITBOX + 2.0, Color(0, 0, 0, 0.8))
		draw_circle(Vector2.ZERO, HITBOX - 1.0, Color(1, 1, 1, 0.95))
	if muzzle > 0.0:
		Pix.draw(self, "muzzle_flash", Vector2(radius + 22, 6), int((1.0 - muzzle / 0.06) * 2.99))


## Weapon gear worn on the bird (playtest: show what you've picked up).
## Each gear sheet shares the bird's 32x32 grid, so it uses the same anchor.
func _draw_gear(list: Array, a: float) -> void:
	if preview:
		return
	for st in list:
		var g: String = "gear_" + st
		if RunState.stat(st) > 0.0 and Pix.SHEETS.has(g):
			Pix.draw(self, g, Vector2.ZERO, Pix.loop_frame(g, anim / 9.0), Pix.SCALE, 0.0, Color(1, 1, 1, a), false, BODY_ANCHOR)
