class_name WaveDirector
extends Node2D
## Runs the stage: starts waves from StageData, warns before each spawn,
## and ends a wave only when every enemy on it is dead.

const WARN_TIME := 0.8

var main: Node
var queue: Array = []      # groups of enemy ids still to spawn this wave
var warnings: Array = []   # [y, time_left, enemy_id]
var spawn_t := 0.0
var in_wave := false
var break_t := 0.6
var blink := 0.0
var next_pattern_beat := 4
var pending: Array = []  # [beat, kind, args]
## Boss fight at the end of each stage: "" (not yet), "fight", "done".
var boss_state := ""
## Late-game events, roughly once a minute from level 30.
var event_t := 45.0
var event := ""
var event_left := 0.0
var _storm_t := 0.0
var _hunt: Array = []
## Own random stream so the daily run lays out the same waves and obstacles for everyone.
var rng := RandomNumberGenerator.new()


func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp


func _ready() -> void:
	Events.beat.connect(_on_beat)


func stage_data() -> StageData:
	return Catalog.STAGES[min(RunState.stage, Catalog.STAGES.size()) - 1]


## Past the last stage file, keep scaling enemy HP so farming gets harder.
func hp_scale() -> float:
	var extra: int = max(0, RunState.stage - Catalog.STAGES.size())
	# enemies toughen up as the bird levels, so they keep up with its upgrades
	return (stage_data().hp_scale + extra * 0.5) * (1.0 + 0.07 * (RunState.level - 1)) * RunState.enemy_hp_mult * pow(1.3, RunState.heat) * pow(1.35, RunState.curse("heavy"))


## How many enemies we want alive at once; grows with the bird's level.
func min_alive() -> int:
	return mini(3 + RunState.level / 2, 18) + mini(2 * RunState.heat, 14) + 3 * RunState.curse("horde") + (3 if RunState.doomed(6) else 0)


func _physics_process(delta: float) -> void:
	blink += delta
	queue_redraw()
	if not RunState.running:
		return
	_events(delta)
	for i in range(warnings.size() - 1, -1, -1):
		warnings[i][1] -= delta
		if warnings[i][1] <= 0.0:
			main.spawn_enemy(Catalog.ENEMIES[warnings[i][2]], warnings[i][0], hp_scale())
			warnings.remove_at(i)
	if in_wave:
		if not queue.is_empty():
			spawn_t -= delta
			# never let the screen go quiet: pull the next group early if it's thin
			if main.enemy_count() + warnings.size() < min_alive():
				spawn_t = min(spawn_t, 0.0)
			if spawn_t <= 0.0:
				for id in queue.pop_front():
					warnings.append([rng.randf_range(Arena.TOP + 60.0, Arena.BOTTOM - 60.0), WARN_TIME, id])
				spawn_t = rng.randf_range(0.6, 1.1)
		elif warnings.is_empty() and main.enemy_count() == 0:
			_finish_wave()
	else:
		break_t -= delta
		if break_t <= 0.0:
			_start_wave()


func _start_wave() -> void:
	if "--boss" in OS.get_cmdline_user_args() and RunState.wave == 0 and RunState.stage == 1:
		RunState.wave = stage_data().waves.size()
		_start_boss()
		return
	RunState.wave += 1
	in_wave = true
	spawn_t = 0.3
	var counts: Dictionary = stage_data().waves[RunState.wave - 1]
	var pool: Array = []
	# bigger waves as the bird gets stronger
	var size_scale := (1.2 + 0.12 * (RunState.level - 1)) * (1.25 if RunState.doomed(6) else 1.0)
	var early := 25 if RunState.doomed(5) else 0
	var late: Array = Catalog.LATE_ENEMIES.filter(func(x): return RunState.level + early >= Catalog.ENEMIES[x].min_level)
	for id in counts:
		for i in int(round(counts[id] * size_scale)):
			# late game: swap some of the regulars for nastier late enemies
			if not late.is_empty() and rng.randf() < 0.3:
				pool.append(late[rng.randi() % late.size()])
			else:
				pool.append(id)
	_shuffle(pool)
	queue.clear()
	var i := 0
	while i < pool.size():
		var group := rng.randi_range(1, 1 + RunState.wave)
		queue.append(pool.slice(i, i + group))
		i += group
	Events.wave_started.emit(RunState.stage, RunState.wave)


func _finish_wave() -> void:
	in_wave = false
	if boss_state == "fight":
		boss_state = ""
		Events.stage_cleared.emit(RunState.stage)
		RunState.stage += 1
		RunState.wave = 0
		break_t = 2.0
		return
	Events.wave_cleared.emit(RunState.stage, RunState.wave)
	if RunState.wave >= stage_data().waves.size():
		_start_boss()
	else:
		break_t = 0.8


func _start_boss() -> void:
	boss_state = "fight"
	in_wave = true
	queue.clear()
	pending.clear()
	# tough enough for a ~30s fight at the expected level, grows per stage
	# the adaptive multiplier counts less for bosses: one big target vs a swarm
	var base := hp_scale() / RunState.enemy_hp_mult
	var hp := 160.0 * base * pow(RunState.enemy_hp_mult, 0.6) * (1.0 + 0.6 * (RunState.stage - 1))
	main.spawn_boss(hp)


func _events(delta: float) -> void:
	if event != "":
		event_left -= delta
		match event:
			"storm":
				# walls of slow bullets from the right, each with a gap to slip through
				_storm_t -= delta
				if _storm_t <= 0.0:
					_storm_t = 1.1
					var gap_y := rng.randf_range(Arena.TOP + 150.0, Arena.BOTTOM - 150.0)
					var y := Arena.TOP + 20.0
					while y < Arena.BOTTOM:
						if abs(y - gap_y) > 120.0:
							main.pool.fire(Vector2(Arena.W + 20.0, y), Vector2(-260.0, 0), true, 10.0, 0.5, Color("fab387"), 0, true)
						y += 46.0
			"hunt":
				_hunt = _hunt.filter(func(e): return is_instance_valid(e) and not e.dead)
				if _hunt.is_empty():
					main.event_reward("ELITE HUNT CLEARED!")
					event = ""
					return
			"rush":
				_storm_t -= delta
				if _storm_t <= 0.0:
					_storm_t = 0.35
					main.spawn_risky_gem(Vector2(Arena.W + 30.0, Arena.H * 0.5 + sin(blink * 2.2) * 420.0))
		if event_left <= 0.0:
			if event == "storm":
				main.event_reward("SURVIVED THE STORM!")
			elif event == "hunt":
				main.hud.show_banner("HUNT FAILED")
			event = ""
		return
	if RunState.level < 30 or boss_active() or main.gate_active():
		return
	event_t -= delta
	if event_t > 0.0:
		return
	event_t = rng.randf_range(55.0, 70.0)
	event = ["storm", "hunt", "rush"][rng.randi() % 3]
	_storm_t = 0.5
	match event:
		"storm":
			event_left = 8.0
			main.hud.show_banner("BULLET STORM!  FIND THE GAPS")
		"hunt":
			event_left = 15.0
			_hunt.clear()
			for i in 3:
				main.spawn_enemy(Catalog.ENEMIES[["normie", "shooter", "tank"][i]], Arena.TOP + 200.0 + i * 300.0, hp_scale())
				var kids: Array = main.enemies_node.get_children()
				var e: Node2D = kids[kids.size() - 1]
				if not e.elite:
					e.elite = true
					e.hp *= 3.5
					e.max_hp = e.hp
				_hunt.append(e)
			main.hud.show_banner("ELITE HUNT!  KILL ALL 3 IN 15s")
		"rush":
			event_left = 8.0
			main.hud.show_banner("GOLD RUSH!")
	Sfx.play("rankup", -2.0, 0.0, 0.9)
	Juice.flash(Color("fab387"), 0.2)


func boss_active() -> bool:
	return boss_state == "fight"


func _draw() -> void:
	# Spawn warnings on the right edge, so portrait players see enemies coming.
	for w in warnings:
		if int(blink * 8.0) % 2 == 0:
			continue
		var c: Color = Catalog.ENEMIES[w[2]].color
		var y: float = w[0]
		var x := Arena.W - 26.0
		draw_colored_polygon(PackedVector2Array([Vector2(x + 16, y - 20), Vector2(x + 16, y + 20), Vector2(x - 12, y)]), Color(c, 0.85))


## Obstacles arrive on the beat of the music, in short patterns.
func _on_beat(b: int) -> void:
	if not RunState.running or get_tree().paused:
		return
	# keep the level-up gate's path clear: no new patterns while it is on screen
	if main.gate_active() or boss_active():
		pending.clear()
		next_pattern_beat = max(next_pattern_beat, b + 3)
		return
	for i in range(pending.size() - 1, -1, -1):
		if pending[i][0] <= b:
			_place(pending[i][1], pending[i][2])
			pending.remove_at(i)
	if b >= next_pattern_beat and b % 2 == 0:
		var length := _queue_pattern(b)
		# shorter gaps between patterns while no enemies are around, so there is no dead air
		var gap: int = [6, 4, 4][min(RunState.stage, 3) - 1]
		if main.enemy_count() == 0:
			gap = 2
		gap = maxi(1, gap - RunState.curse("spikes") - (1 if RunState.doomed(3) else 0))
		next_pattern_beat = b + length + gap


## Queues a random pattern starting at beat b. Returns how many beats it lasts.
func _queue_pattern(b: int) -> int:
	var field := Arena.BOTTOM - Arena.TOP
	var options := ["single", "gate", "zapper"]
	if RunState.stage >= 1 and RunState.wave >= 2:
		options.append("stairs")
	if RunState.stage >= 2 or RunState.doomed(3):
		options.append_array(["zap_pair", "stairs"])
	match options[rng.randi() % options.size()]:
		"single":
			pending.append([b, "pillar", [rng.randf() < 0.5, field * rng.randf_range(0.28, 0.45)]])
			return 2
		"gate":
			var gap := rng.randf_range(320.0, 380.0) - 20.0 * (RunState.stage - 1)
			var center := rng.randf_range(Arena.TOP + gap / 2.0 + 80.0, Arena.BOTTOM - gap / 2.0 - 80.0)
			pending.append([b, "gate", [center, gap]])
			return 2
		"zapper":
			var angle: float = [0.0, PI / 4.0, PI / 2.0, -PI / 4.0][rng.randi() % 4]
			var spin: float = (-1.4 if rng.randf() < 0.5 else 1.4) if (RunState.stage >= 2 or RunState.doomed(3)) and rng.randf() < 0.5 else 0.0
			pending.append([b, "zapper", [rng.randf_range(Arena.TOP + 170.0, Arena.BOTTOM - 170.0), angle, spin]])
			return 2
		"zap_pair":
			var y := rng.randf_range(Arena.TOP + 250.0, Arena.BOTTOM - 250.0)
			pending.append([b, "zapper", [y - 160.0, 0.0, 0.0]])
			pending.append([b + 2, "zapper", [y + 160.0, 0.0, 0.0]])
			return 4
		"stairs":
			# alternating pillars that make you weave, one every 2 beats
			var top := rng.randf() < 0.5
			for k in 3:
				pending.append([b + k * 2, "pillar", [top, field * (0.32 + 0.05 * k)]])
				top = not top
			return 6
	return 2


func _place(kind: String, args: Array) -> void:
	var x := Arena.W + 120.0
	match kind:
		"pillar":
			main.spawn_pillar(x, args[0], args[1])
			# risky gems hugging the spike tip
			var tip: float = Arena.TOP + args[1] if args[0] else Arena.BOTTOM - args[1]
			var off := 48.0 if args[0] else -48.0
			if rng.randf() < 0.6:
				for k in 2:
					main.spawn_risky_gem(Vector2(x - 20.0 + k * 40.0, tip + off))
		"gate":
			var center: float = args[0]
			var gap: float = args[1]
			main.spawn_pillar(x, true, center - gap / 2.0 - Arena.TOP)
			main.spawn_pillar(x, false, Arena.BOTTOM - (center + gap / 2.0))
			# a tight line of gems threading the gap
			for k in 3:
				main.spawn_risky_gem(Vector2(x - 50.0 + k * 50.0, center + (k - 1) * gap * 0.22))
		"zapper":
			main.spawn_zapper(x, args[0], args[1], args[2])
			if args[2] == 0.0 and rng.randf() < 0.7:
				# right beside the beam
				var n := Vector2.from_angle(args[1]).orthogonal() * 50.0
				main.spawn_risky_gem(Vector2(x, args[0]) + n)
				main.spawn_risky_gem(Vector2(x, args[0]) - n)
