class_name Boss
extends Enemy
## Map bosses. Every boss hovers on the right and cycles its own attack list
## (see ORDERS); GRIMBEAK is the original: aimed fans (with a parryable shot),
## a spinning spiral, bullet walls, summons and a telegraphed lunge.
## Below 45% health it enrages: faster and more bullets.

const NAME := "GRIMBEAK"
const HOME_X := Arena.W - 150.0
const FINALS := ["hollow_king", "tidecaller", "pale_lord", "archangel"]
const ORDERS := {
	"grimbeak": ["fan", "spiral", "walls", "fan", "summon", "lunge"],
	"hollow_king": ["fan", "rain", "lunge", "walls", "summon", "spiral", "lunge"],
	"globule": ["bounce", "bubble_ring", "fan", "bounce", "split", "bubble_ring"],
	"tidecaller": ["leap", "walls", "bubble_ring", "leap", "summon", "spiral"],
	"countess": ["teleport", "bats", "walls", "teleport", "summon", "fan"],
	"pale_lord": ["cross", "coffins", "bats", "cross", "spiral", "summon", "lunge"],
	"seraph": ["ring", "spears", "rain", "ring", "spiral", "spears"],
	"archangel": ["shield", "spears", "ring", "rain", "cross", "spiral", "summon"],
}
## Tint for the stand-in sprite until a boss has its own art.
const TINTS := {
	"grimbeak": Color.WHITE, "hollow_king": Color(0.55, 0.55, 0.75),
	"globule": Color(0.6, 1.2, 1.5), "tidecaller": Color(0.5, 0.9, 1.6),
	"countess": Color(1.4, 0.7, 0.8), "pale_lord": Color(1.5, 1.3, 1.3),
	"seraph": Color(1.5, 1.4, 1.1), "archangel": Color(1.6, 1.5, 1.7),
}

var kind := "grimbeak"
var bullet_col := Color("cba6f7")
var vel2 := Vector2.ZERO
var leap_from := Vector2.ZERO
var leap_to := Vector2.ZERO
var aim_line := Vector2.ZERO
var shielded := false
var fade := 1.0
## Damage pacing: a boss can't lose HP faster than max_hp per MIN_FIGHT seconds.
## Damage over that pace is mostly resisted, so huge builds still need to dodge.
var alive_t := 0.0
var taken := 0.0
var _resist_pop := 0.0


func min_fight() -> float:
	return (45.0 if is_final() else 30.0) * (1.0 + 0.05 * RunState.doom)


## Boss bullet speed: follows the run's threat, but capped and a bit slower
## than normal enemies so boss patterns stay readable (playtest: too hard).
func _bt() -> float:
	return minf(RunState.threat(), 1.2) * 0.9

var attack := ""
var attack_t := 0.0
var cycle := 0
var enraged := false
var double_lunged := false
var home_y := Arena.H * 0.5
var spin := 0.0
var shots_left := 0
var lunge_dir := Vector2.ZERO
var t := 0.0
var entering := true
## Twin bosses keep apart: each one hovers above or below the bird by this much.
var lane := 0.0


static func make_data() -> EnemyData:
	var d := EnemyData.new()
	d.id = "boss"
	d.behaviour = "charger"
	d.hp = 1.0
	d.radius = 78.0
	d.contact_damage = 1.0
	d.xp = 30
	d.color = Color("cba6f7")
	d.heavy = true
	return d


func boss_name() -> String:
	return Maps.BOSS_NAMES.get(kind, NAME)


func is_final() -> bool:
	return kind in FINALS


func setup_boss(hp_total: float, k := "grimbeak") -> void:
	kind = k
	setup(make_data(), 1.0)
	bullet_col = Maps.current()["bullet"] if kind != "grimbeak" else Color("cba6f7")
	if is_final():
		radius = 100.0
	hp = hp_total
	max_hp = hp_total
	position = Vector2(Arena.W + 120.0, Arena.H * 0.5)
	attack_t = 1.2
	# DOOM 8: no warm-up half
	enraged = RunState.doomed(8)


func hit(amount: float, _dir := Vector2.ZERO, source := "blaster") -> void:
	if shielded or fade < 0.5:
		return
	# pacing: past the allowed pace, only 20% of the damage gets through
	var allowed := max_hp * (alive_t + 3.0) / min_fight()
	if taken > allowed:
		amount *= 0.2
		_resist_pop -= 1.0
		if _resist_pop <= 0.0:
			_resist_pop = 25.0
			Juice.popup("RESIST", position + Vector2(randf_range(-60, 60), -radius - 20), Color("f9e2af"), 26)
	var before := hp
	# bosses don't get knocked around
	super.hit(amount, Vector2.ZERO, source)
	taken += maxf(0.0, before - hp)
	if not enraged and hp < max_hp * 0.45 and not dead:
		enraged = true
		Juice.popup("ENRAGED!", position + Vector2(-60, -120), Color("f38ba8"), 54)
		Juice.flash(Color("f38ba8"), 0.25)
		Juice.add_shake(20.0)
		Sfx.play("rankup", 0.0, 0.0, 0.6)


func _physics_process(delta: float) -> void:
	flash = max(0.0, flash - delta)
	t += delta
	if not entering:
		alive_t += delta
	var bird: Node2D = main.bird
	# overall attack tempo (playtest: all bosses too hard, so ~20% calmer)
	var speed := (1.2 if enraged else 1.0) * 0.8
	if entering:
		position.x = move_toward(position.x, HOME_X, 260.0 * delta)
		if position.x <= HOME_X + 1.0:
			entering = false
		queue_redraw()
		return
	if not attack in ["lunge", "bounce", "leap", "teleport"]:
		# drift toward the bird's height, slowly, with a bob
		home_y = move_toward(home_y, clampf(bird.position.y + lane, Arena.TOP + 120.0, Arena.BOTTOM - 120.0), 120.0 * delta)
		position.y = home_y + sin(t * 1.7) * 40.0
		position.x = move_toward(position.x, HOME_X, 500.0 * delta)
	attack_t -= delta * speed
	match attack:
		"":
			if attack_t <= 0.0:
				_next_attack()
		"fan":
			if attack_t <= 0.0 and shots_left > 0:
				shots_left -= 1
				attack_t = 0.45
				_fan(shots_left == 1)
			elif shots_left <= 0:
				_rest(0.6)
		"spiral":
			spin += delta * (3.2 if enraged else 2.4)
			if fmod(t, 0.09) < delta:
				var arms := 4 if enraged else 3
				for i in arms:
					var d := Vector2.from_angle(spin + TAU * i / arms)
					main.pool.fire(position + d * radius, d * 230.0 * _bt(), true, 10.0, 0.5, Color("cba6f7"))
			if attack_t <= 0.0:
				_rest(0.7)
		"walls":
			# walls of bullets sweeping left, each with one gap to thread
			if attack_t <= 0.0 and shots_left > 0:
				shots_left -= 1
				attack_t = 0.7
				var gap_y := clampf(main.bird.position.y + randf_range(-260.0, 260.0), Arena.TOP + 110.0, Arena.BOTTOM - 110.0)
				var y := Arena.TOP + 20.0
				while y < Arena.BOTTOM:
					if abs(y - gap_y) > 95.0:
						main.pool.fire(Vector2(position.x - radius, y), Vector2(-300.0 * _bt(), 0), true, 10.0, 0.5, Color("f38ba8"))
					y += 44.0
				Sfx.play("shoot", -4.0, 0.0, 0.5)
			elif shots_left <= 0:
				_rest(0.6)
		"summon":
			if attack_t <= 0.0:
				var n := 4 if enraged else 3
				for i in n:
					main.spawn_enemy(Catalog.ENEMIES["shooter" if i % 2 == 1 else "normie"], clampf(position.y + (i - (n - 1) / 2.0) * 120.0, Arena.TOP + 60.0, Arena.BOTTOM - 60.0), 1.0)
				Juice.ring(position, 160.0, Color("f38ba8"))
				Sfx.play("levelup", -6.0, 0.0, 0.5)
				_rest(1.2)
		"rain":
			# feathers/shards slanting in from the upper right
			if fmod(t, 0.1 if enraged else 0.14) < delta:
				var x := randf_range(Arena.W * 0.3, Arena.W + 220.0)
				main.pool.fire(Vector2(x, Arena.TOP + 5.0), Vector2(-240.0, 230.0) * _bt(), true, 9.0, 0.5, bullet_col)
			if attack_t <= 0.0:
				_rest(0.6)
		"ring", "bubble_ring":
			if attack_t <= 0.0 and shots_left > 0:
				shots_left -= 1
				attack_t = 0.75
				var n := 22 if enraged else 18
				var gap_a: float = (main.bird.position - position).angle() + randf_range(-0.5, 0.5)
				for i in n:
					var a := TAU * i / n
					if absf(wrapf(a - gap_a, -PI, PI)) < 0.38:
						continue
					var big := attack == "bubble_ring"
					main.pool.fire(position + Vector2.from_angle(a) * radius * 0.6, Vector2.from_angle(a) * (170.0 if big else 250.0) * _bt(), true, 15.0 if big else 10.0, 0.5, bullet_col, 0, big and i % 4 == 0)
				Sfx.play("shoot", -5.0, 0.1, 0.7)
				if attack == "ring":
					Juice.anim("halo_ring", position, 4.0)
			elif shots_left <= 0:
				_rest(0.6)
		"spears":
			# big fast aimed spears, one after another
			if attack_t <= 0.0 and shots_left > 0:
				shots_left -= 1
				attack_t = 0.32 if enraged else 0.42
				var d: Vector2 = (main.bird.position - position).normalized()
				main.pool.fire(position + d * radius, d * 620.0 * _bt(), true, 14.0, 0.5, Color("f9e2af"), 0, shots_left == 0)
				Sfx.play("launch", -6.0, 0.1, 1.3)
			elif shots_left <= 0:
				_rest(0.5)
		"bats":
			# a weaving swarm of small shots
			if fmod(t, 0.08) < delta:
				var d: Vector2 = (main.bird.position - position).normalized().rotated(sin(t * 7.0) * 0.6)
				main.pool.fire(position + d * radius, d * 300.0 * _bt(), true, 9.0, 0.5, bullet_col)
			if attack_t <= 0.0:
				_rest(0.6)
		"cross":
			# a telegraphed line through the bird, then a beam of fire along it
			if attack_t > 0.0:
				aim_line = (main.bird.position - position).normalized() if attack_t > 0.35 else aim_line
			elif shots_left > 0:
				shots_left -= 1
				for i in 14:
					main.pool.fire(position + aim_line * (radius + i * 26.0), aim_line * 950.0, true, 11.0, 0.5, Color("e64553"))
				Sfx.play("launch", -3.0, 0.0, 0.8)
				Juice.add_shake(8.0)
				if shots_left > 0:
					attack_t = 0.9
				else:
					_rest(0.6)
		"coffins":
			if attack_t <= 0.0:
				# coffins slam in from the ceiling and floor with a gap near the bird
				var gy := clampf(main.bird.position.y + randf_range(-150.0, 150.0), Arena.TOP + 200.0, Arena.BOTTOM - 200.0)
				for k in 2:
					var x := Arena.W + 80.0 + k * 260.0
					var g := gy + (k * 2 - 1) * 90.0
					main.spawn_pillar(x, true, maxf(60.0, g - 150.0 - Arena.TOP)).skin = "coffin"
					main.spawn_pillar(x, false, maxf(60.0, Arena.BOTTOM - (g + 150.0))).skin = "coffin"
				Sfx.play("smash", -6.0, 0.0, 0.6)
				_rest(1.0)
		"bounce":
			position += vel2 * delta
			if position.y < Arena.TOP + radius or position.y > Arena.BOTTOM - radius:
				vel2.y = -vel2.y
				position.y = clampf(position.y, Arena.TOP + radius, Arena.BOTTOM - radius)
			if position.x < Arena.W * 0.5 or position.x > Arena.W - radius * 0.6:
				vel2.x = -vel2.x
				position.x = clampf(position.x, Arena.W * 0.5, Arena.W - radius * 0.6)
			if fmod(t, 0.5) < delta:
				for i in 6:
					var d := Vector2.from_angle(TAU * i / 6.0 + t)
					main.pool.fire(position + d * radius, d * 200.0 * _bt(), true, 12.0, 0.5, bullet_col)
			if attack_t <= 0.0:
				_rest(0.6)
		"split":
			if attack_t <= 0.0:
				for i in 2:
					main.spawn_enemy(Catalog.ENEMIES["spinner"], clampf(position.y + (i * 2 - 1) * 140.0, Arena.TOP + 60.0, Arena.BOTTOM - 60.0), 2.0)
					var kids: Array = main.enemies_node.get_children()
					var e: Node2D = kids[kids.size() - 1]
					e.position = position + Vector2(0, (i * 2 - 1) * 90.0)
					e.sprite = "globule_split_enraged" if enraged else "globule_split"
				Juice.ring(position, 140.0, bullet_col)
				_rest(1.0)
		"leap":
			# arcs over to the left side of the screen and back down, along the shown path
			var p := 1.0 - attack_t / 1.6
			if p >= 0.0:
				position = leap_from.lerp(leap_to, p) + Vector2(0, -sin(p * PI) * 360.0)
				if fmod(t, 0.12) < delta:
					main.pool.fire(position, Vector2(-120.0, 260.0), true, 12.0, 0.5, bullet_col)
			if attack_t <= -0.0 and p >= 1.0:
				position.x = HOME_X + 300.0
				_rest(0.8)
		"teleport":
			# fade out, reappear somewhere else, fire right away
			if attack_t > 0.5:
				fade = maxf(0.0, fade - delta * 4.0)
			elif fade < 0.5 and attack_t > 0.0:
				if fade <= 0.0:
					position.y = clampf(main.bird.position.y + randf_range(-320.0, 320.0), Arena.TOP + radius, Arena.BOTTOM - radius)
					home_y = position.y
					Juice.anim("teleport_mist", position, 4.0)
				fade = minf(1.0, fade + delta * 4.0)
			elif attack_t <= 0.0:
				fade = 1.0
				_fan(true)
				_rest(0.5)
		"shield":
			# untouchable while the wings are closed: thread the walls
			if attack_t <= 0.0 and shots_left > 0:
				shots_left -= 1
				attack_t = 0.75
				var gap_y := clampf(main.bird.position.y + randf_range(-240.0, 240.0), Arena.TOP + 110.0, Arena.BOTTOM - 110.0)
				var y := Arena.TOP + 20.0
				while y < Arena.BOTTOM:
					if absf(y - gap_y) > 100.0:
						main.pool.fire(Vector2(position.x - radius, y), Vector2(-320.0 * _bt(), 0), true, 10.0, 0.5, bullet_col)
					y += 44.0
			elif shots_left <= 0:
				shielded = false
				_rest(0.5)
		"lunge_windup":
			if attack_t <= 0.0:
				attack = "lunge"
				lunge_dir = (bird.position - position).normalized()
				attack_t = 0.9
				Sfx.play("launch", 0.0, 0.0, 0.5)
				Juice.add_shake(12.0)
		"lunge":
			position += lunge_dir * 1100.0 * delta
			if position.x < 120.0 or attack_t <= 0.0:
				if enraged and not double_lunged:
					# enraged: wind up and lunge again straight away
					double_lunged = true
					attack = "lunge_windup"
					attack_t = 0.5
					Juice.popup("!", position + Vector2(0, -110), Color("f38ba8"), 80)
				else:
					double_lunged = false
					_rest(0.6)
			position.y = clampf(position.y, Arena.TOP + radius, Arena.BOTTOM - radius)
	queue_redraw()


func _next_attack() -> void:
	cycle += 1
	var order: Array = ORDERS.get(kind, ORDERS["grimbeak"])
	attack = order[cycle % order.size()]
	match attack:
		"rain":
			attack_t = 2.6
		"ring", "bubble_ring":
			shots_left = 4 if enraged else 3
			attack_t = 0.3
		"spears":
			shots_left = 7 if enraged else 5
			attack_t = 0.4
		"bats":
			attack_t = 2.2
		"cross":
			shots_left = 3 if enraged else 2
			attack_t = 0.9
			Sfx.play("close", 0.0, 0.0, 0.8)
		"coffins":
			attack_t = 0.4
		"bounce":
			vel2 = Vector2(-260.0, 320.0 * (1.0 if randf() < 0.5 else -1.0)) * (1.3 if enraged else 1.0)
			attack_t = 4.0
		"split":
			attack_t = 0.4
		"leap":
			leap_from = position
			leap_to = Vector2(-radius * 2.0, clampf(main.bird.position.y + 120.0, Arena.TOP + radius, Arena.BOTTOM - radius))
			attack_t = 1.6 + 0.7
			# show the path first: 0.7s of telegraph, then 1.6s of flight
			Juice.popup("!", position + Vector2(0, -110), Color("f38ba8"), 80)
		"teleport":
			attack_t = 1.0
			Juice.anim("teleport_mist", position, 4.0)
		"shield":
			shielded = true
			shots_left = 4 if enraged else 3
			attack_t = 0.6
			Juice.popup("SHIELDED", position + Vector2(-40, -130), Color("f9e2af"), 34)
		"fan":
			shots_left = 4 if enraged else 3
			attack_t = 0.2
		"spiral":
			attack_t = 2.6
		"walls":
			shots_left = 4 if enraged else 3
			attack_t = 0.3
		"summon":
			attack_t = 0.5
		"lunge":
			attack = "lunge_windup"
			attack_t = 0.8
			Juice.popup("!", position + Vector2(0, -110), Color("f38ba8"), 80)
			Sfx.play("close", 0.0, 0.0, 0.6)


func _rest(seconds: float) -> void:
	attack = ""
	attack_t = seconds


## Aimed fan. The last volley has a big parryable shot in the middle.
func _fan(with_parry: bool) -> void:
	var dir: Vector2 = (main.bird.position - position).normalized()
	var n := 9 if enraged else 7
	for i in n:
		var a := (i - (n - 1) / 2.0) * 0.17
		if with_parry and i == n / 2:
			main.pool.fire(position + dir * radius, dir * 300.0, true, 18.0, 1.0, Color("f38ba8"), 0, true)
			continue
		main.pool.fire(position + dir.rotated(a) * radius, dir.rotated(a) * 340.0, true, 10.0, 0.5, Color("cba6f7"))
	Sfx.play("shoot", -6.0, 0.1, 0.6)


func _draw() -> void:
	var r := radius
	var c := Color.WHITE if flash > 0.0 else (Color("f38ba8") if enraged else data.color)
	var face: Vector2 = (main.bird.position - position).normalized()
	if attack == "lunge_windup":
		# telegraph: a warning line where it will lunge
		draw_line(Vector2.ZERO, face * 900.0, Color(1, 0.3, 0.4, 0.35 + 0.3 * sin(t * 30.0)), 10.0)
		draw_arc(Vector2.ZERO, r + 10.0 + attack_t * 60.0, 0.0, TAU, 40, Color("f38ba8"), 5.0)
	if attack == "cross" and attack_t > 0.0:
		draw_line(Vector2.ZERO, aim_line * 1400.0, Color(1, 0.2, 0.3, 0.3 + 0.4 * sin(t * 40.0)), 6.0)
	if attack == "leap" and attack_t > 1.6:
		# dotted flight path
		for i in 16:
			var p := i / 15.0
			var q := leap_from.lerp(leap_to, p) + Vector2(0, -sin(p * PI) * 360.0) - position
			draw_circle(q, 7.0, Color(1, 0.3, 0.4, 0.6))
	if shielded:
		draw_arc(Vector2.ZERO, r + 20.0, 0.0, TAU, 48, Color(1, 0.93, 0.6, 0.8), 8.0)
	# pixel sprite: idle, attack or lunge, red when enraged. Bosses without their
	# own art yet use GRIMBEAK's sprite, tinted.
	var pose := "idle"
	if attack in ["lunge", "lunge_windup", "leap"]:
		pose = "lunge"
	elif attack != "":
		pose = "attack"
	var prefix := kind
	var tint := Color.WHITE
	if not Pix.SHEETS.has(kind + "_idle"):
		prefix = "grimbeak"
		tint = TINTS.get(kind, Color.WHITE)
	if attack == "leap" and Pix.SHEETS.has(prefix + "_leap"):
		pose = "leap"
	var sheet := prefix + "_" + ("enraged_" if enraged else "") + pose
	if not Pix.SHEETS.has(sheet):
		sheet = prefix + "_" + ("enraged_" if enraged and Pix.SHEETS.has(prefix + "_enraged_idle") else "") + "idle"
	var mod := Color(4, 4, 4) if flash > 0.0 else tint
	mod.a = fade
	var sc := Pix.SCALE * (radius / 78.0 if prefix == "grimbeak" else 1.0)
	Pix.draw(self, sheet, Vector2.ZERO, Pix.loop_frame(sheet, t), sc, 0.0, mod, face.x > 0.3)
