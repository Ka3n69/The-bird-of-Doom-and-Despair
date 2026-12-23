class_name Tutorial
extends Node2D
## A short guided run in the white factory. It replaces the wave director:
## each step spawns its own little set piece and waits until the player has
## done the thing once. Hits cost nothing here; it just says what they would cost.

const STEPS := [
	["HOLD TO FLY", "Hold anywhere to fly up. Let go to fall. Fly through the 3 rings."],
	["DODGE THE WALLS", "Walls and zappers can't be killed. Touch one and you lose a heart."],
	["YOU SHOOT BY YOURSELF", "Just steer. Line up with the birds to shoot them, then grab the gems they drop."],
	["HAMMER TIME", "Fly close to an enemy and your hammer swings by itself. Smash the big one!"],
	["PARRY!", "Pink shots can be hit back. Let your hammer swing at the pink shot."],
	["LEVEL UP", "When you level up, two picks show at the lower left. Press 1 or 2 (or tap one) to take it. Extra level-ups wait their turn."],
	["OVERDRIVE", "Kill, dodge and combo to raise your style rank. At rank B you get a short OVERDRIVE: nothing can hurt you and you SMASH through walls. Use it well!"],
	["YOU'RE READY", "Every 25 levels: a boss or a special event. Beat the final boss at level 100 to win and unlock the next map!"],
]
const GATE_STEP := 5
const RING_R := 70.0
const BG := Color("e4e8ef")

var main: Node2D
var step := -1
var step_t := 0.0
var rings: Array = []      # [position, passed]
var ring_hits := 0
var tracked: Array = []    # enemies or obstacles this step waits on
var _kills_at := 0
var _parries_at := 0
var _hint_t := 0.0
var _done := false
var _skip: Button
var _ready_to_setup := false
const READ_TIME := 1.6
const MIN_STEP := 4.5


func _ready() -> void:
	z_index = 50
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_skip = Button.new()
	_skip.position = Vector2(Arena.W - 230, Arena.BOTTOM - 190)
	_skip.size = Vector2(180, 50)
	_skip.add_theme_font_size_override("font_size", 30)
	_skip.text = "SKIP"
	_skip.pressed.connect(finish)
	layer.add_child(_skip)
	Events.hearts_changed.connect(_on_hit)
	_next()


func _on_hit() -> void:
	if _hint_t <= 0.0:
		Juice.popup("OUCH! That costs a heart in a real run", main.bird.position + Vector2(150, -70), Color("f38ba8"), 26)
		_hint_t = 1.5


func _next() -> void:
	step += 1
	step_t = 0.0
	tracked.clear()
	rings.clear()
	if step >= STEPS.size():
		finish()
		return
	if main._autoplay:
		print("tutorial step %d t=%.1f" % [step, RunState.time])
	Sfx.play("powerup", -4.0, 0.0, 1.2)
	_ready_to_setup = true


## Each lesson's set piece arrives a moment after its text, so there's time to read.
func _setup() -> void:
	_ready_to_setup = false
	match step:
		0:
			ring_hits = 0
			_spawn_rings()
		1:
			var gap := 380.0
			var x := Arena.W + 120.0
			for c in [Arena.H * 0.45, Arena.H * 0.62, Arena.H * 0.4]:
				_pipe_pair(x, c, gap)
				x += 460.0
			main.spawn_zapper(x + 80.0, Arena.H * 0.3, 0.0, 0.0)
			tracked.append(main.obstacles_node.get_child(main.obstacles_node.get_child_count() - 1))
		2:
			_kills_at = RunState.kills
			for y in [Arena.H * 0.35, Arena.H * 0.5, Arena.H * 0.65]:
				_enemy("normie", y)
		3:
			_kills_at = RunState.kills
			_enemy("tank", Arena.H * 0.5)
		4:
			_parries_at = int(RunState.counters.get("parry", 0))
			_enemy("shooter", Arena.H * 0.45, 8.0)
		5:
			RunState.pending_levels = 1
			main._offer_powerups()
		6:
			main._start_overdrive(6.0)
			_pipe_pair(Arena.W + 300.0, Arena.H * 0.5, 400.0)
			for y in [Arena.H * 0.3, Arena.H * 0.7]:
				_enemy("shooter", y)


func _physics_process(delta: float) -> void:
	if _done or not RunState.running:
		return
	step_t += delta
	_hint_t -= delta
	if _ready_to_setup:
		if step_t >= READ_TIME:
			_setup()
		queue_redraw()
		return
	if step_t < MIN_STEP and step != 0:
		queue_redraw()
		return
	match step:
		0:
			var move := Arena.SCROLL_SPEED * RunState.speed_mult * delta
			for r in rings:
				var was: float = r[0].x
				r[0].x -= move
				if not r[1] and was >= main.bird.position.x and r[0].x < main.bird.position.x:
					r[1] = true
					if absf(r[0].y - main.bird.position.y) < RING_R:
						ring_hits += 1
						r[2] = true
						Sfx.play("pickup", 0.0, 0.0, 1.0 + 0.15 * ring_hits)
						Juice.ring(r[0], 90.0, Color("40c070"))
						Juice.popup("%d / 3" % ring_hits, r[0] + Vector2(0, -90), Color("a6e3a1"), 34)
					else:
						Juice.popup("MISSED", r[0] + Vector2(0, -90), Color("f38ba8"), 30)
			if ring_hits >= 3:
				_next()
			elif not rings.is_empty() and rings[-1][0].x < -RING_R:
				_spawn_rings()
		1:
			var last: Node2D = tracked[0] if not tracked.is_empty() and is_instance_valid(tracked[0]) else null
			if last == null or last.position.x < main.bird.position.x - 120.0:
				_next()
		2:
			var left := 3 - (RunState.kills - _kills_at)
			if left <= 0:
				_next()
			elif _alive() == 0:
				for i in left:
					_enemy("normie", Arena.H * (0.35 + 0.15 * i))
		3:
			if RunState.kills > _kills_at:
				_next()
			elif _alive() == 0:
				_enemy("tank", Arena.H * 0.5)
		4:
			if int(RunState.counters.get("parry", 0)) > _parries_at:
				Juice.popup("NICE PARRY!", main.bird.position + Vector2(120, -80), Color("f5c2e7"), 40)
				_next()
			elif step_t > 20.0:
				# don't trap anyone here: move on after a while
				_next()
			elif _alive() == 0:
				_enemy("shooter", Arena.H * 0.45, 8.0)
		5:
			if step_t > 1.0 and RunState.pending_levels <= 0 and main.orbs_node.get_child_count() == 0:
				_next()
		6:
			if step_t > 8.0:
				_next()
		7:
			if step_t > 5.0:
				_next()
	queue_redraw()


func _alive() -> int:
	var n := 0
	for e in tracked:
		if is_instance_valid(e) and not e.dead:
			n += 1
	return n


func _enemy(id: String, y: float, hp := 1.0) -> void:
	main.spawn_enemy(Catalog.ENEMIES[id], y, hp)
	var e: Node2D = main.enemies_node.get_child(main.enemies_node.get_child_count() - 1)
	tracked.append(e)


func _pipe_pair(x: float, center: float, gap: float) -> void:
	main.spawn_pillar(x, true, center - gap / 2.0 - Arena.TOP)
	main.spawn_pillar(x, false, Arena.BOTTOM - (center + gap / 2.0))


func _spawn_rings() -> void:
	rings.clear()
	var x := Arena.W + 120.0
	for y in [Arena.H * 0.3, Arena.H * 0.7, Arena.H * 0.4]:
		rings.append([Vector2(x, y), false, false])
		x += 420.0


func finish() -> void:
	if _done:
		return
	_done = true
	Meta.tutorial_done = true
	Meta.save_game()
	RunState.running = false
	main.restart(false)


func _draw() -> void:
	if _done:
		return
	for r in rings:
		var hoop := "hoop_passed" if r[2] else "hoop_unpassed"
		Pix.draw(self, hoop, r[0], Pix.loop_frame(hoop, step_t), Pix.SCALE, 0.0, Color(1, 1, 1, 0.45) if r[1] and not r[2] else Color.WHITE)
	if step < 0 or step >= STEPS.size():
		return
	# instruction card near the bottom of the arena; in the level-up lesson it
	# moves to the top so it doesn't cover the pick cards (lower left)
	var font := ThemeDB.fallback_font
	var py := Arena.TOP + 150.0 if step == GATE_STEP else Arena.BOTTOM - 200.0
	var rect := Rect2(30, py, Arena.W - 60, 180)
	_skip.position = Vector2(Arena.W - 230, py + 10.0)
	Pix.nine(self, "panel_9slice", rect)
	draw_string(font, rect.position + Vector2(24, 50), "%d/%d  %s" % [step + 1, STEPS.size(), STEPS[step][0]], HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("f9e2af"))
	draw_multiline_string(font, rect.position + Vector2(24, 92), STEPS[step][1], HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 48, 30, 4, Color.WHITE)
