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
# --- second batch: Gravity Bouncer, Homer Ring, Chain Lightning, Mine Trail, Screech, Afterburner
const BOUNCE_COLOR := Color("a6e3a1")
const RING_COLOR := Color("f5c2e7")
const ZAP_COLOR := Color("b4befe")
const MINE_COLOR := Color("f9e2af")
const SCREECH_COLOR := Color("eba0ac")
const FIRE_COLOR := Color("fab387")
var bouncers: Array = []  # {pos, vel, hits, ids}
var bounce_t := 1.0
var ring_t := 0.0
var ring_tick := 0.0
var zap_t := 1.0
var zaps: Array = []      # {pts: PackedVector2Array, life}
var mines: Array = []     # {pos, life}
var mine_t := 0.5
var screech_t := 2.0
var screeches: Array = [] # {pos, life, full}
var flames: Array = []    # {pos, life}
var flame_t := 0.0
var flame_tick := 0.0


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
	_second_batch(delta, bird, haste)
	queue_redraw()


func _dmg() -> float:
	return RunState.stat("bullet_damage")


func _second_batch(delta: float, bird: Node2D, haste: float) -> void:
	var enemies: Array = main.enemies_node.get_children()

	# --- Gravity Bouncer: pairs of shots at 45 degrees that bounce off floor and ceiling
	var bo := RunState.stat("bouncer")
	var pinball := RunState.stat("evo_pinball") > 0.0
	if bo > 0.0:
		bounce_t -= delta
		if bounce_t <= 0.0:
			bounce_t = max(0.8, 2.2 - 0.3 * bo) * haste
			var pairs := clampi(int(bo), 1, 4)
			for i in pairs:
				for sgn in [-1.0, 1.0]:
					var a: float = sgn * (PI / 4.0 + 0.12 * i)
					bouncers.append({"pos": bird.position + Vector2(20, 0), "vel": Vector2.from_angle(a) * 620.0, "hits": 0, "ids": {}})
			Sfx.play("shoot", -8.0, 0.1, 0.8)
	for p in bouncers:
		p["pos"] += p["vel"] * delta
		var pos: Vector2 = p["pos"]
		if pos.y < Arena.TOP + 8.0 or pos.y > Arena.BOTTOM - 8.0:
			p["vel"].y = -p["vel"].y
			p["pos"].y = clampf(pos.y, Arena.TOP + 8.0, Arena.BOTTOM - 8.0)
			Juice.burst(p["pos"], BOUNCE_COLOR, 3, 160.0)
		for e in enemies:
			if e.dead or p["ids"].has(e.get_instance_id()):
				continue
			if e.position.distance_to(p["pos"]) < e.radius + 12.0:
				p["ids"][e.get_instance_id()] = true
				e.hit((1.3 + 0.35 * bo) * _dmg() * (1.5 if pinball else 1.0), (p["vel"] as Vector2).normalized(), "bouncer")
				p["hits"] += 1
	bouncers = bouncers.filter(func(p): return p["pos"].x < Arena.W + 30.0 and (pinball or p["hits"] < 5))

	# --- Homer Ring: an aura that pulses on and off (always on as Halo)
	var rg := RunState.stat("ring")
	var halo := RunState.stat("evo_halo") > 0.0
	if rg > 0.0:
		ring_t += delta
		ring_tick -= delta
		if ring_on() and ring_tick <= 0.0:
			ring_tick = 0.25
			var rad := ring_radius()
			for e in enemies:
				if not e.dead and e.position.distance_to(bird.position) < rad + e.radius:
					e.hit(0.5 * rg * _dmg() * (1.5 if halo else 1.0), (e.position - bird.position).normalized() * 0.3, "ring")
		if halo:
			var rad2 := ring_radius()
			for b in main.pool.bullets:
				if b.active and b.hostile and not b.parryable and b.position.distance_to(bird.position) < rad2:
					b.deactivate()

	# --- Chain Lightning
	var lz := RunState.stat("lightning")
	var thunder := RunState.stat("evo_thunder") > 0.0
	if lz > 0.0:
		zap_t -= delta
		if zap_t <= 0.0:
			var first: Node2D = main.nearest_enemy(bird.position)
			if first and first.position.distance_to(bird.position) < 520.0:
				zap_t = max(0.7, 2.0 - 0.3 * lz) * haste
				var hops := (2 + int(lz)) * (2 if thunder else 1)
				var pts := PackedVector2Array([bird.position])
				var hit_ids := {}
				var cur: Node2D = first
				for i in hops + 1:
					if cur == null:
						break
					hit_ids[cur.get_instance_id()] = true
					pts.append(cur.position)
					cur.hit((1.4 + 0.5 * lz) * _dmg(), Vector2.ZERO, "lightning")
					if thunder:
						main.explode_from.call_deferred(cur.position, 60.0, 1.0 + 0.3 * lz, ZAP_COLOR, "lightning")
					var nxt: Node2D = null
					var best := 240.0
					for e in enemies:
						if e.dead or hit_ids.has(e.get_instance_id()):
							continue
						var d: float = e.position.distance_to(cur.position)
						if d < best:
							best = d
							nxt = e
					cur = nxt
				zaps.append({"pts": pts, "life": 0.18})
				Sfx.play("block", -10.0, 0.2, 2.0)
			else:
				zap_t = 0.2
	for z in zaps:
		z["life"] -= delta
	zaps = zaps.filter(func(z): return z["life"] > 0.0)

	# --- Mine Trail: dropped where you fly, scroll with the world
	var mn := RunState.stat("mines")
	var field := RunState.stat("evo_minefield") > 0.0
	if mn > 0.0:
		mine_t -= delta
		if mine_t <= 0.0:
			mine_t = max(0.45, 1.2 - 0.18 * mn) * haste
			mines.append({"pos": bird.position + Vector2(-18, 0), "life": 6.0})
	for m in mines:
		m["life"] -= delta
		m["pos"].x -= Arena.SCROLL_SPEED * RunState.speed_mult * delta
		var target: Node2D = null
		var best := 55.0 if not field else 200.0
		for e in enemies:
			if e.dead:
				continue
			var d: float = e.position.distance_to(m["pos"])
			if d < best:
				best = d
				target = e
		if target:
			if field and best > 50.0:
				m["pos"] += (target.position - m["pos"]).normalized() * 320.0 * delta
			else:
				main.explode_from(m["pos"], (80.0 + 10.0 * mn) * (1.6 if field else 1.0), (2.0 + 0.8 * mn) * _dmg(), MINE_COLOR, "mine")
				m["life"] = -1.0
	mines = mines.filter(func(m): return m["life"] > 0.0 and m["pos"].x > -40.0)

	# --- Screech: a cone in front that clears bullets and blasts enemies
	var sc := RunState.stat("screech")
	var doom := RunState.stat("evo_doomscreech") > 0.0
	if sc > 0.0:
		screech_t -= delta
		if screech_t <= 0.0:
			screech_t = max(1.8, 4.5 - 0.7 * sc) * haste
			var reach := 380.0 + 50.0 * sc
			var half := PI if doom else 0.6
			for b in main.pool.bullets:
				if b.active and b.hostile:
					var to: Vector2 = b.position - bird.position
					if to.length() < reach and abs(to.angle()) <= half:
						b.deactivate()
			for e in enemies:
				if e.dead:
					continue
				var to2: Vector2 = e.position - bird.position
				if to2.length() < reach + e.radius and abs(to2.angle()) <= half:
					e.hit((2.0 + sc) * _dmg() * (2.0 if doom else 1.0), to2.normalized() * 2.0, "screech")
			screeches.append({"pos": bird.position, "life": 0.35, "reach": reach, "half": half})
			Sfx.play("smash", -6.0, 0.1, 1.6)
			Juice.add_shake(6.0)
	for w in screeches:
		w["life"] -= delta
	screeches = screeches.filter(func(w): return w["life"] > 0.0)

	# --- Afterburner: holding thrust leaves fire below
	var ab := RunState.stat("afterburner")
	if ab > 0.0 and bird.thrusting:
		flame_t -= delta
		if flame_t <= 0.0:
			flame_t = 0.07
			flames.append({"pos": bird.position + Vector2(-8, 26), "life": 0.9})
	flame_tick -= delta
	var tick_now := flame_tick <= 0.0
	if tick_now:
		flame_tick = 0.2
	for f in flames:
		f["life"] -= delta
		f["pos"].x -= Arena.SCROLL_SPEED * RunState.speed_mult * delta
		f["pos"].y += 60.0 * delta
		if tick_now:
			for e in enemies:
				if not e.dead and e.position.distance_to(f["pos"]) < e.radius + 22.0:
					e.hit(0.35 * ab * _dmg(), Vector2.ZERO, "fire")
	flames = flames.filter(func(f): return f["life"] > 0.0)


func ring_on() -> bool:
	if RunState.stat("ring") <= 0.0:
		return false
	return RunState.stat("evo_halo") > 0.0 or fmod(ring_t, 3.0) < 1.5


func ring_radius() -> float:
	return 105.0 + 15.0 * RunState.stat("ring") + (30.0 if RunState.stat("evo_halo") > 0.0 else 0.0)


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
	bouncers.clear()
	zaps.clear()
	mines.clear()
	screeches.clear()
	flames.clear()
	ring_t = 0.0


func _draw() -> void:
	for f in flames:
		var k: float = f["life"] / 0.9
		Pix.draw(self, "afterburn_fire", f["pos"], int((1.0 - k) * 3.99), 3.0, 0.0, Color(1, 1, 1, clampf(k * 2.0, 0.0, 1.0)))
	for m in mines:
		Pix.draw(self, "mine", m["pos"], Pix.loop_frame("mine", t), 3.0)
	if ring_on():
		var bp: Vector2 = main.bird.position
		var rr := ring_radius()
		draw_circle(bp, rr, Color(RING_COLOR, 0.07))
		Pix.draw(self, "homer_ring", bp, Pix.loop_frame("homer_ring", t), rr / 23.0, 0.0, Color(1, 1, 1, 0.85))
	for p in bouncers:
		var d: Vector2 = (p["vel"] as Vector2).normalized()
		draw_line(p["pos"] - d * 22.0, p["pos"], Color(BOUNCE_COLOR, 0.45), 6.0)
		Pix.draw(self, "bouncer_shot", p["pos"], Pix.loop_frame("bouncer_shot", t), 2.0)
	for z in zaps:
		var pts: PackedVector2Array = z["pts"]
		var a := clampf(z["life"] / 0.18, 0.0, 1.0)
		for i in pts.size() - 1:
			var p0 := pts[i]
			var p1 := pts[i + 1]
			var mid := (p0 + p1) / 2.0 + (p1 - p0).orthogonal().normalized() * randf_range(-18.0, 18.0)
			draw_polyline(PackedVector2Array([p0, mid, p1]), Color(ZAP_COLOR, a), 4.0)
			draw_polyline(PackedVector2Array([p0, mid, p1]), Color(1, 1, 1, a), 1.5)
	for w in screeches:
		var k2: float = w["life"] / 0.35
		var rr2: float = w["reach"] * (1.0 - 0.6 * k2)
		var hf: float = w["half"]
		var fr2 := int((1.0 - k2) * 2.99)
		if hf >= PI:
			Pix.draw(self, "shockwave", w["pos"], int((1.0 - k2) * 4.99), maxf(3.0, round(rr2 * 2.0 / 48.0)))
		else:
			Pix.draw(self, "screech", w["pos"] + Vector2(rr2 * 0.5, 0), fr2, maxf(3.0, round(rr2 / 32.0 * 1.2)))
	for w in wells:
		var k: float = w["life"] / w["max_life"]
		var rad: float = w["radius"]
		var fade := clampf(min(k * 4.0, (1.0 - k) * 8.0), 0.0, 1.0)
		var c := Color.BLACK if RunState.stat("evo_hole") > 0.0 else WELL_COLOR
		draw_circle(w["pos"], rad, Color(WELL_COLOR, 0.06 * fade))
		Pix.draw(self, "gravity_well", w["pos"], Pix.loop_frame("gravity_well", t), maxf(2.0, round(rad * 2.0 / 48.0)), 0.0, Color(1, 1, 1, fade) if c != Color.BLACK else Color(0.4, 0.3, 0.5, fade))
	for r in rockets:
		var p: Vector2 = r["pos"]
		var d: Vector2 = (r["vel"] as Vector2).normalized()
		draw_line(p - d * 30.0, p, Color(1, 0.8, 0.5, 0.4), 6.0)
		Pix.draw(self, "rocket", p, Pix.loop_frame("rocket", t), 3.0, d.angle())
	if shield_on > 0.0:
		var bp2: Vector2 = main.bird.position
		var k2 := clampf(shield_on / 0.4, 0.0, 1.0)
		var wob := 1.0 + 0.04 * sin(t * 14.0)
		Pix.draw(self, "shield_bubble", bp2, Pix.loop_frame("shield_bubble", t), maxf(2.0, round(shield_radius() * 2.0 * wob / 48.0 + 0.4)), 0.0, Color(1, 1, 1, k2))
	if beam_on > 0.0:
		var bird: Node2D = main.bird
		var half := beam_half_width()
		var k := beam_on / beam_len
		var flick := 0.85 + 0.15 * sin(t * 60.0)
		var start: Vector2 = bird.position + Vector2(bird.radius, 0)
		var w := Arena.W - start.x + 40.0
		draw_rect(Rect2(start.x, start.y - half * 1.8, w, half * 3.6), Color(BEAM_COLOR, 0.15 * k))
		# tiled pixel beam, its height matched to the beam's damage width
		var sc := maxf(2.0, round(half * 2.0 / 12.0))
		var bf := Pix.loop_frame("beam_segment", t)
		var seg := 8.0 * sc
		var x := start.x + 6.0 * sc
		var mod := Color(1, 1, 1, flick * min(1.0, k * 3.0))
		while x < Arena.W + seg:
			Pix.draw(self, "beam_segment", Vector2(x + seg / 2.0, start.y), bf, sc, 0.0, mod)
			x += seg
		Pix.draw(self, "beam_cap", start + Vector2(6.0 * sc, 0), Pix.loop_frame("beam_cap", t), sc, 0.0, mod)
