class_name Weapons
extends Node2D
## The extra auto weapons picked up from level-up gates:
## Rocket Pod (homing rockets), Gravity Well (vortex that drags and grinds),
## Beamer (laser straight ahead). Each one has an evolved form.

const ROCKET_COLOR := Color("fab387")
const WELL_COLOR := Color("cba6f7")
const BEAM_COLOR := Color("94e2d5")

var main: Node
var rockets: Array = []  # {pos, vel, life}
var wells: Array = []    # {pos, life, max_life, radius, tick}
var rocket_t := 1.0
var well_t := 2.0
var beam_t := 1.5
var beam_on := 0.0
var beam_len := 0.3
var beam_tick := 0.0
var shield_t := 3.0
var shield_on := 0.0
var shield_len := 2.0
const SHIELD_COLOR := Color("89dceb")
var t := 0.0


func _physics_process(delta: float) -> void:
	t += delta
	if not RunState.running:
		return
	var bird: Node2D = main.bird
	var haste := 0.6 if main.frenzy else 1.0

	# --- Rocket Pod
	var rp := RunState.stat("rockets")
	if rp > 0.0:
		rocket_t -= delta
		if rocket_t <= 0.0:
			rocket_t = max(0.7, 2.1 - 0.3 * rp) * haste
			var n := clampi(int(rp), 1, 6)
			for i in n:
				var a := -PI / 2.0 + (i - (n - 1) / 2.0) * 0.5 + randf_range(-0.2, 0.2)
				rockets.append({"pos": bird.position + Vector2(-6, -10), "vel": Vector2.from_angle(a) * 420.0, "life": 2.6})
			Sfx.play("launch", -12.0, 0.2, 1.4)
	for r in rockets:
		var target: Node2D = main.nearest_enemy(r["pos"])
		var desired: Vector2 = Vector2.RIGHT * 700.0
		if target:
			desired = (target.position - r["pos"]).normalized() * 700.0
		r["vel"] = (r["vel"] as Vector2).move_toward(desired, 1900.0 * delta)
		r["pos"] += r["vel"] * delta
		r["life"] -= delta
		var hit := false
		for e in main.enemies_node.get_children():
			if not e.dead and e.position.distance_to(r["pos"]) < e.radius + 12.0:
				hit = true
				break
		if hit or r["life"] <= 0.0:
			_rocket_boom(r["pos"], rp)
			r["life"] = -99.0
	rockets = rockets.filter(func(r): return r["life"] > -50.0 and r["pos"].x < Arena.W + 60.0)

	# --- Gravity Well
	var wp := RunState.stat("well")
	var hole := RunState.stat("evo_hole") > 0.0
	if wp > 0.0:
		well_t -= delta
		if well_t <= 0.0:
			well_t = max(2.5, 6.0 - 0.6 * wp) * haste
			var target: Node2D = main.nearest_enemy(bird.position + Vector2(300, 0))
			var at: Vector2 = target.position + Vector2(40, 0) if target else bird.position + Vector2(380, 0)
			at.x = clampf(at.x, 260.0, Arena.W - 80.0)
			var life := 4.0 if hole else 2.6
			wells.append({"pos": at, "life": life, "max_life": life, "radius": (140.0 + 22.0 * wp) * (1.6 if hole else 1.0), "tick": 0.0})
			Sfx.play("powerup", -10.0, 0.1, 0.55)
			Juice.ring(at, 120.0, WELL_COLOR)
	for w in wells:
		w["life"] -= delta
		w["tick"] -= delta
		var center: Vector2 = w["pos"]
		var rad: float = w["radius"]
		var dmg_now: bool = w["tick"] <= 0.0
		if dmg_now:
			w["tick"] = 0.3
		for e in main.enemies_node.get_children():
			if e.dead:
				continue
			var to: Vector2 = center - e.position
			if to.length() < rad + e.radius:
				e.position += to.normalized() * min(to.length(), (90.0 if e.data.heavy else 260.0) * delta)
				if dmg_now:
					e.hit(0.5 * wp * (2.0 if hole else 1.0), Vector2.ZERO, "well")
		if hole:
			for b in main.pool.bullets:
				if b.active and b.hostile and b.position.distance_to(center) < rad:
					b.deactivate()
	wells = wells.filter(func(w): return w["life"] > 0.0)

	# --- Bubble Shield
	var sp := RunState.stat("shield")
	if sp > 0.0:
		if shield_on > 0.0:
			shield_on -= delta
			var rad := shield_radius()
			for b in main.pool.bullets:
				if b.active and b.hostile and b.position.distance_to(bird.position) < rad + b.radius:
					b.deactivate()
					Juice.burst(b.position, SHIELD_COLOR, 2, 160.0)
			for e in main.enemies_node.get_children():
				if not e.dead and e.position.distance_to(bird.position) < rad + e.radius and fmod(t, 0.25) < delta:
					e.hit(0.6 * sp, (e.position - bird.position).normalized(), "ram")
		else:
			shield_t -= delta
			if shield_t <= 0.0:
				shield_len = 2.0 + 0.6 * sp
				shield_on = shield_len
				shield_t = max(5.0, 12.0 - 2.0 * sp)
				Sfx.play("block", -4.0, 0.0, 1.3)
				Juice.ring(bird.position, shield_radius(), SHIELD_COLOR)

	# --- Beamer
	var bp := RunState.stat("beam")
	var ray := RunState.stat("evo_ray") > 0.0
	if bp > 0.0:
		beam_t -= delta
		if beam_t <= 0.0 and beam_on <= 0.0:
			beam_t = max(1.1, 2.8 - 0.35 * bp) * haste
			beam_len = 1.0 if ray else 0.35
			beam_on = beam_len
			Sfx.play("launch", -6.0, 0.05, 0.6)
			Juice.add_shake(4.0)
	if beam_on > 0.0:
		beam_on -= delta
		beam_tick -= delta
		var half := beam_half_width()
		if beam_tick <= 0.0:
			beam_tick = 0.08
			for e in main.enemies_node.get_children():
				if not e.dead and e.position.x > bird.position.x and abs(e.position.y - bird.position.y) < half + e.radius:
					e.hit(0.55 * bp * (1.5 if ray else 1.0) * RunState.stat("bullet_damage"), Vector2.ZERO, "beam")
		if ray:
			for b in main.pool.bullets:
				if b.active and b.hostile and b.position.x > bird.position.x and abs(b.position.y - bird.position.y) < half + b.radius:
					b.deactivate()
	queue_redraw()


func beam_half_width() -> float:
	var bp := RunState.stat("beam")
	return (10.0 + 4.0 * bp) * (2.2 if RunState.stat("evo_ray") > 0.0 else 1.0)


func _rocket_boom(pos: Vector2, power: float) -> void:
	var napalm := RunState.stat("evo_napalm") > 0.0
	var radius := (75.0 + 8.0 * power) * (1.7 if napalm else 1.0)
	var dmg := 1.6 + 0.5 * power
	main.explode_from(pos, radius, dmg, ROCKET_COLOR, "rocket")
	if napalm:
		get_tree().create_timer(0.25).timeout.connect(func(): main.explode_from(pos, radius * 1.2, dmg, Color("f38ba8"), "rocket"))


func shield_radius() -> float:
	return 62.0 + 8.0 * RunState.stat("shield")


func shield_block(pos: Vector2) -> void:
	Sfx.play("block", -2.0, 0.1)
	Juice.popup(["BLOCKED!", "NOPE!", "BONK!"].pick_random(), pos + Vector2(0, -60), SHIELD_COLOR, 34)
	Juice.burst(pos, SHIELD_COLOR, 12, 360.0)


func clear() -> void:
	rockets.clear()
	wells.clear()
	beam_on = 0.0


func _draw() -> void:
	for w in wells:
		var k: float = w["life"] / w["max_life"]
		var rad: float = w["radius"]
		var fade := clampf(min(k * 4.0, (1.0 - k) * 8.0), 0.0, 1.0)
		var c := Color.BLACK if RunState.stat("evo_hole") > 0.0 else WELL_COLOR
		draw_circle(w["pos"], rad * 0.35, Color(0.05, 0.0, 0.1, 0.75 * fade))
		draw_circle(w["pos"], rad, Color(WELL_COLOR, 0.08 * fade))
		for i in 4:
			var ang := t * 5.0 + i * TAU / 4.0
			draw_arc(w["pos"], rad * (0.4 + 0.15 * i), ang, ang + 2.2, 20, Color(WELL_COLOR, 0.55 * fade), 4.0)
		draw_arc(w["pos"], rad * 0.35, 0.0, TAU, 28, Color(c if c != Color.BLACK else Color.WHITE, 0.8 * fade), 3.0)
	for r in rockets:
		var p: Vector2 = r["pos"]
		var d: Vector2 = (r["vel"] as Vector2).normalized()
		draw_line(p - d * 30.0, p, Color(1, 0.8, 0.5, 0.5), 6.0)
		draw_colored_polygon(PackedVector2Array([p + d * 12.0, p + d.orthogonal() * 6.0 - d * 6.0, p - d.orthogonal() * 6.0 - d * 6.0]), ROCKET_COLOR)
	if shield_on > 0.0:
		var bp2: Vector2 = main.bird.position
		var k2 := clampf(shield_on / 0.4, 0.0, 1.0)
		var wob := 1.0 + 0.04 * sin(t * 14.0)
		draw_circle(bp2, shield_radius() * wob, Color(SHIELD_COLOR, 0.12 * k2))
		draw_arc(bp2, shield_radius() * wob, 0.0, TAU, 32, Color(SHIELD_COLOR, 0.8 * k2), 4.0)
	if beam_on > 0.0:
		var bird: Node2D = main.bird
		var half := beam_half_width()
		var k := beam_on / beam_len
		var flick := 0.85 + 0.15 * sin(t * 60.0)
		var start: Vector2 = bird.position + Vector2(bird.radius, 0)
		var w := Arena.W - start.x + 40.0
		draw_rect(Rect2(start.x, start.y - half * 1.8, w, half * 3.6), Color(BEAM_COLOR, 0.18 * k))
		draw_rect(Rect2(start.x, start.y - half, w, half * 2.0), Color(BEAM_COLOR, 0.8 * flick * min(1.0, k * 3.0)))
		draw_rect(Rect2(start.x, start.y - half * 0.4, w, half * 0.8), Color(1, 1, 1, 0.95 * min(1.0, k * 3.0)))
		draw_circle(start, half * 1.6, Color(1, 1, 1, 0.8))
