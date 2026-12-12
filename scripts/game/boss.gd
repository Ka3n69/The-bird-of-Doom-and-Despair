class_name Boss
extends Enemy
## Stage boss "GRIMBEAK": hovers on the right and cycles attacks:
## aimed fans (with a parryable shot in the middle), a spinning spiral,
## summoning small chargers, and a telegraphed melee lunge across the screen.
## Below half health it enrages: faster and more bullets.

const NAME := "GRIMBEAK"
const HOME_X := Arena.W - 150.0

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


func setup_boss(hp_total: float) -> void:
	setup(make_data(), 1.0)
	hp = hp_total
	max_hp = hp_total
	position = Vector2(Arena.W + 120.0, Arena.H * 0.5)
	attack_t = 1.2
	# DOOM 8: no warm-up half
	enraged = RunState.doomed(8)


func hit(amount: float, _dir := Vector2.ZERO, source := "blaster") -> void:
	# bosses don't get knocked around
	super.hit(amount, Vector2.ZERO, source)
	if not enraged and hp < max_hp * 0.6 and not dead:
		enraged = true
		Juice.popup("ENRAGED!", position + Vector2(-60, -120), Color("f38ba8"), 54)
		Juice.flash(Color("f38ba8"), 0.25)
		Juice.add_shake(20.0)
		Sfx.play("rankup", 0.0, 0.0, 0.6)


func _physics_process(delta: float) -> void:
	flash = max(0.0, flash - delta)
	t += delta
	var bird: Node2D = main.bird
	var speed := 1.35 if enraged else 1.0
	if entering:
		position.x = move_toward(position.x, HOME_X, 260.0 * delta)
		if position.x <= HOME_X + 1.0:
			entering = false
		queue_redraw()
		return
	if attack != "lunge":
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
					main.pool.fire(position + d * radius, d * 230.0 * RunState.threat(), true, 10.0, 0.5, Color("cba6f7"))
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
						main.pool.fire(Vector2(position.x - radius, y), Vector2(-300.0 * RunState.threat(), 0), true, 10.0, 0.5, Color("f38ba8"))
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
	var order := ["fan", "spiral", "walls", "fan", "summon", "lunge"]
	attack = order[cycle % order.size()]
	match attack:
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
	# body: spiky hexagon
	var pts := PackedVector2Array()
	for i in 12:
		var rr := r * (1.15 if i % 2 == 0 else 0.85)
		pts.append(Vector2.from_angle(i * TAU / 12.0 + t * 0.4) * rr)
	draw_colored_polygon(pts, Color(0.08, 0.06, 0.12))
	pts.append(pts[0])
	draw_polyline(pts, c, 6.0)
	draw_circle(Vector2.ZERO, r * 0.62, c)
	# beak toward the bird
	draw_colored_polygon(PackedVector2Array([face * r * 1.25, face.rotated(0.5) * r * 0.55, face.rotated(-0.5) * r * 0.55]), Color("f9e2af"))
	# angry eyes
	var side := face.orthogonal()
	for s in [-1.0, 1.0]:
		var e: Vector2 = face * r * 0.15 + side * s * r * 0.28 - Vector2(0, r * 0.12)
		draw_circle(e, r * 0.13, Color.WHITE)
		draw_circle(e + face * 4.0, r * 0.06, Color.BLACK)
