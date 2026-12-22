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
## Milestone special event running right now ("" when none), see Maps.EVENT_NAMES.
var milestone := ""
var milestone_left := 0.0
var _ms_t := 0.0
var _ms_phase := 0.0
var _lanes: Array = []  # judgement: [y, time_left_to_fire]
const MILESTONE_TIME := 22.0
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
	return (stage_data().hp_scale + extra * 0.5) * (1.0 + 0.35 * RunState.map) * (1.0 + 0.07 * (RunState.level - 1)) * RunState.enemy_hp_mult * pow(1.3, RunState.heat) * pow(1.35, RunState.curse("heavy"))


## How many enemies we want alive at once; grows with the bird's level.
func min_alive() -> int:
	# stage 1 (before the first GRIMBEAK) stays light so obstacles are the main threat
	if RunState.calm():
		return mini(2 + RunState.level / 6, 6) + 3 * RunState.curse("horde") + (3 if RunState.doomed(6) else 0)
	return mini(3 + RunState.level / 2, 18) + 2 * RunState.map + mini(2 * RunState.heat, 14) + 3 * RunState.curse("horde") + (3 if RunState.doomed(6) else 0)


func _physics_process(delta: float) -> void:
	blink += delta
	queue_redraw()
	if not RunState.running or RunState.tutorial:
		return
	if milestone != "":
		_tick_milestone(delta)
	else:
		_events(delta)
	for i in range(warnings.size() - 1, -1, -1):
		warnings[i][1] -= delta
		if warnings[i][1] <= 0.0:
			main.spawn_enemy(Catalog.ENEMIES[warnings[i][2]], warnings[i][0], hp_scale())
			warnings.remove_at(i)
	if milestone != "":
		return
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
	if "--boss" in OS.get_cmdline_user_args() and RunState.wave == 0 and boss_state == "" and RunState.time < 5.0:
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
	if RunState.calm():
		size_scale = (0.6 + 0.03 * (RunState.level - 1)) * (1.25 if RunState.doomed(6) else 1.0)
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
		var group := rng.randi_range(1, mini(1 + RunState.wave, 2) if RunState.calm() else 1 + RunState.wave)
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
	# milestones every 25 levels: event, map boss, event, final boss (the win);
	# after the win (endless), every 25 levels brings the map boss or the final again
	if RunState.level >= boss_level():
		var mp := Maps.current()
		match RunState.stage:
			1:
				_start_milestone(mp["events"][0])
			3:
				_start_milestone(mp["events"][1])
			_:
				_start_boss()
	else:
		if RunState.wave >= stage_data().waves.size():
			# keep cycling the stage's last two waves until the boss level
			RunState.wave = maxi(0, stage_data().waves.size() - 2)
		break_t = 0.8


func boss_level() -> int:
	if RunState.stage >= 5:
		return 25 * RunState.stage if RunState.won else 999999
	return 25 * RunState.stage


## Which boss guards the current milestone: the map's boss at 50, its final at 100.
func boss_kind() -> String:
	var mp := Maps.current()
	if RunState.stage == 4 or (RunState.stage >= 5 and RunState.stage % 2 == 0):
		return mp["final"]
	return mp["boss"]


func _start_boss() -> void:
	boss_state = "fight"
	in_wave = true
	queue.clear()
	pending.clear()
	# tough enough for a ~30s fight at the expected level, grows per stage
	# the adaptive multiplier counts less for bosses: one big target vs a swarm
	var base := hp_scale() / RunState.enemy_hp_mult
	var hp := 300.0 * base * pow(RunState.enemy_hp_mult, 0.6) * (1.0 + 0.6 * (RunState.stage - 1)) / (1.0 + 0.35 * RunState.map) * (1.0 + 0.3 * RunState.map)
	# adapt to the build: at least ~45s (map boss) / ~75s (final) of the
	# bird's recent damage output (eased after playtest: bosses were too hard), so a strong build can't one-shot it
	var kind := boss_kind()
	var target_s := 60.0 if kind in Boss.FINALS else 38.0
	target_s *= 1.0 + 0.05 * RunState.doom + 0.08 * RunState.map
	var dps_hp := RunState.dps() * target_s
	if main._autoplay: print("BOSS hp formula=%d dps=%.0f dps_hp=%d" % [hp, RunState.dps(), dps_hp])
	hp = maxf(hp, dps_hp)
	main.spawn_boss(hp, kind)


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


# --- milestone events (levels 25 and 75) --------------------------------------

func _start_milestone(kind: String) -> void:
	milestone = kind
	milestone_left = MILESTONE_TIME
	boss_state = "event"
	in_wave = true
	queue.clear()
	_ms_t = 1.0
	_ms_phase = 0.0
	_lanes.clear()
	main.hud.show_banner(Maps.EVENT_NAMES.get(kind, kind.to_upper()))
	Juice.flash(Maps.current()["accent"], 0.3)
	Juice.add_shake(14.0)
	Sfx.play("rankup", 0.0, 0.0, 0.7)
	if main._autoplay: print("EVENT %s t=%.1f lv=%d" % [kind, RunState.time, RunState.level])


func _end_milestone() -> void:
	if main._autoplay: print("EVENT done t=%.1f" % RunState.time)
	main.event_reward("SURVIVED!")
	RunState.heal(1.0)
	milestone = ""
	_lanes.clear()
	boss_state = ""
	in_wave = false
	Events.stage_cleared.emit(RunState.stage)
	RunState.stage += 1
	RunState.wave = 0
	break_t = 2.0


func _tick_milestone(delta: float) -> void:
	milestone_left -= delta
	_ms_t -= delta
	_ms_phase += delta
	var mp := Maps.current()
	var col: Color = mp["bullet"]
	var th := RunState.threat()
	match milestone:
		"gauntlet", "tide":
			# obstacles do the work here (see _on_beat); a few enemies keep the guns busy
			if main.enemy_count() < 3 and _ms_t <= 0.0:
				_ms_t = 1.5
				main.spawn_enemy(Catalog.ENEMIES["normie"], rng.randf_range(Arena.TOP + 80.0, Arena.BOTTOM - 80.0), hp_scale())
		"swarm", "bloodmoon":
			if _ms_t <= 0.0:
				_ms_t = 1.1 if milestone == "swarm" else 0.7
				var ids := ["normie", "shooter", "tank", "spinner"] if milestone == "swarm" else ["normie", "normie", "shooter", "splitter"]
				if main.enemy_count() < (9 if milestone == "swarm" else 14):
					main.spawn_enemy(Catalog.ENEMIES[ids[rng.randi() % ids.size()]], rng.randf_range(Arena.TOP + 80.0, Arena.BOTTOM - 80.0), hp_scale() * (0.8 if milestone == "bloodmoon" else 1.0))
					var kids: Array = main.enemies_node.get_children()
					var e: Node2D = kids[kids.size() - 1]
					if milestone == "swarm" and not e.elite:
						e.elite = true
						e.hp *= 2.5
						e.max_hp = e.hp
			if milestone == "bloodmoon" and fmod(_ms_phase, 3.0) < delta:
				_bullet_wall(Color("e64553"), 230.0 * th, 110.0)
		"bubbles":
			if _ms_t <= 0.0:
				_ms_t = 1.25
				# a wall of big slow bubbles with a gap; every third bubble can be parried
				var gap_y := clampf(main.bird.position.y + rng.randf_range(-300.0, 300.0), Arena.TOP + 130.0, Arena.BOTTOM - 130.0)
				var y := Arena.TOP + 30.0
				var k := 0
				while y < Arena.BOTTOM:
					if absf(y - gap_y) > 125.0:
						main.pool.fire(Vector2(Arena.W + 30.0, y + sin(y) * 10.0), Vector2(-200.0 * th, sin(y * 0.1) * 30.0), true, 16.0, 0.5, col, 0, k % 3 == 0)
						k += 1
					y += 62.0
		"bats":
			if _ms_t <= 0.0:
				_ms_t = 2.2
				var cy := rng.randf_range(Arena.TOP + 220.0, Arena.BOTTOM - 220.0)
				for i in 6:
					main.spawn_enemy(Catalog.ENEMIES["normie"], cy + (i - 2.5) * 70.0, hp_scale() * 0.5)
		"feathers":
			if _ms_t <= 0.0:
				_ms_t = 0.16
				# feathers drift in from the upper right
				var x := rng.randf_range(Arena.W * 0.35, Arena.W + 200.0)
				main.pool.fire(Vector2(x, Arena.TOP + 5.0), Vector2(-230.0, 210.0) * th, true, 9.0, 0.5, col)
		"judgement":
			# lanes light up, then holy fire sweeps through them
			if _ms_t <= 0.0:
				_ms_t = 2.0
				var safe := rng.randi_range(0, 4)
				for i in 5:
					if i != safe:
						_lanes.append([Arena.TOP + (i + 0.5) * (Arena.BOTTOM - Arena.TOP) / 5.0, 1.1])
			for l in _lanes:
				l[1] -= delta
				if l[1] <= 0.0 and l[1] > -delta * 1.5:
					var h := (Arena.BOTTOM - Arena.TOP) / 5.0
					var y: float = l[0] - h / 2.0 + 18.0
					while y < l[0] + h / 2.0 - 10.0:
						main.pool.fire(Vector2(Arena.W + 20.0, y), Vector2(-900.0, 0), true, 10.0, 0.5, Color("f9e2af"))
						y += 34.0
					Sfx.play("launch", -6.0, 0.1, 1.4)
			_lanes = _lanes.filter(func(l): return l[1] > -0.6)
	if milestone_left <= 0.0:
		_end_milestone()


## Full-height wall of bullets from the right with one gap.
func _bullet_wall(col: Color, speed: float, gap: float) -> void:
	var gap_y := clampf(main.bird.position.y + rng.randf_range(-260.0, 260.0), Arena.TOP + gap + 10.0, Arena.BOTTOM - gap - 10.0)
	var y := Arena.TOP + 20.0
	while y < Arena.BOTTOM:
		if absf(y - gap_y) > gap:
			main.pool.fire(Vector2(Arena.W + 20.0, y), Vector2(-speed, 0), true, 10.0, 0.5, col)
		y += 46.0


func boss_active() -> bool:
	return boss_state == "fight"


func _draw() -> void:
	for l in _lanes:
		if l[1] > 0.0:
			var h := (Arena.BOTTOM - Arena.TOP) / 5.0
			var a := 0.12 + 0.18 * (0.5 + 0.5 * sin(blink * 30.0))
			draw_rect(Rect2(0, l[0] - h / 2.0, Arena.W, h), Color(1, 0.92, 0.6, a))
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
	if not RunState.running or get_tree().paused or RunState.tutorial:
		return
	if boss_active():
		pending.clear()
		next_pattern_beat = max(next_pattern_beat, b + 3)
		return
	for i in range(pending.size() - 1, -1, -1):
		if pending[i][0] <= b:
			_place(pending[i][1], pending[i][2])
			pending.remove_at(i)
	# Patterns are spaced by distance, not beats: the next one only starts once
	# the previous one is fully placed and its reach (swinging arms, spinning
	# beams) is a clear flying gap away from where the new one's reach begins.
	if b >= next_pattern_beat and pending.is_empty():
		if next_kind == "":
			next_kind = _pick_kind()
		var right := -INF
		for o in main.obstacles_node.get_children():
			right = maxf(right, o.position.x + o.reach())
		if right < SPAWN_X - CLEAR_GAP - LEFT_REACH.get(next_kind, 60.0):
			_queue_pattern(b, next_kind)
			next_kind = ""
			next_pattern_beat = b + 1


## How nasty obstacle patterns get: 0 at the start, up to 4. Rises with the
## bird's level and stage; DOOM 3 adds one.
func obstacle_tier() -> int:
	if milestone == "gauntlet":
		return 4
	var tier := 0
	for need in [6, 16, 30, 50]:
		if RunState.level >= need:
			tier += 1
	tier += mini(RunState.stage - 1, 2) + RunState.map
	if RunState.doomed(3):
		tier += 1
	tier += RunState.curse("spikes")
	return mini(tier, 4)


const SPAWN_X := Arena.W + 120.0
## Clear flying room between one pattern's reach and the next one's.
const CLEAR_GAP := 230.0
## How far left of its spawn point each pattern can reach.
const LEFT_REACH := {"pendulum": 520.0, "orbit": 200.0, "windmill": 210.0, "saw_rail": 60.0, "saw_pair": 60.0, "zapper": 140.0, "zap_pair": 140.0, "crusher": 45.0, "crusher_run": 45.0, "stomper": 50.0, "stomper_run": 50.0}
var next_kind := ""


func _pick_kind() -> String:
	if milestone == "tide":
		return "tunnel"
	var tier := obstacle_tier()
	var options := ["single", "gate", "zapper"]
	if tier >= 1:
		options.append_array(["stairs", "slider", "saw", "windmill"])
	if tier >= 2:
		options.append_array(["pipes", "crusher", "saw_rail", "zap_pair", "slider", "orbit", "pendulum", "stomper"])
	if tier >= 3:
		options.append_array(["lanes", "saw_pair", "crusher_run", "pipes", "tunnel", "stomper_run", "windmill"])
	if tier >= 4:
		options.append_array(["pipes_saws", "crusher_run", "gauntlet", "tunnel", "orbit"])
	# the easy ones fade out as the run heats up
	if tier >= 3:
		options.erase("single")
		options.erase("zapper")
	var kind: String = options[rng.randi() % options.size()]
	# dev: "--pattern NAME" forces one obstacle pattern
	var pi := OS.get_cmdline_user_args().find("--pattern")
	if pi >= 0 and pi + 1 < OS.get_cmdline_user_args().size():
		kind = OS.get_cmdline_user_args()[pi + 1]
	return kind


## Queues pattern `kind` starting at beat b. Returns how many beats it lasts.
func _queue_pattern(b: int, kind: String) -> int:
	var field := Arena.BOTTOM - Arena.TOP
	var tier := obstacle_tier()
	match kind:
		"single":
			pending.append([b, "pillar", [rng.randf() < 0.5, field * rng.randf_range(0.28, 0.45)]])
			return 2
		"gate":
			var gap := rng.randf_range(320.0, 380.0) - 20.0 * (RunState.stage - 1) - 15.0 * tier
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
				pending.append([b + k * 2, "pillar", [top, field * (0.32 + 0.05 * k + 0.03 * tier)]])
				top = not top
			return 6
		"slider":
			# a gate whose gap slides up and down: read it, then commit
			var gap := 330.0 - 15.0 * tier
			var amp := 150.0 + 25.0 * tier
			pending.append([b, "slider", [Arena.H * 0.5 + rng.randf_range(-60.0, 60.0), gap, amp, 2.2 + 0.3 * tier, rng.randf() * TAU]])
			return 3
		"saw":
			pending.append([b, "saw", [rng.randf_range(Arena.TOP + 200.0, Arena.BOTTOM - 200.0), 52.0 + 8.0 * tier, 0.0, 0.0, 0.0]])
			return 2
		"saw_rail":
			pending.append([b, "saw", [Arena.H * 0.5, 48.0, 300.0 + 30.0 * tier, 1.8 + 0.25 * tier, rng.randf() * TAU]])
			return 2
		"saw_pair":
			# two blades on one rail line, swinging opposite ways: the middle snaps shut
			var sp := 1.9 + 0.2 * tier
			var ph := rng.randf() * TAU
			pending.append([b, "saw", [Arena.H * 0.5 - 200.0, 46.0, 200.0, sp, ph]])
			pending.append([b, "saw", [Arena.H * 0.5 + 200.0, 46.0, 200.0, sp, ph + PI]])
			return 3
		"pipes", "pipes_saws":
			# a flappy run of gates, one per beat, gap drifting along a wave
			var n := 4 + mini(tier, 3)
			var gap := 300.0 - 15.0 * tier
			var c0 := Arena.H * 0.5 + rng.randf_range(-150.0, 150.0)
			var amp := rng.randf_range(160.0, 260.0)
			var ph := rng.randf() * TAU
			for k in n:
				var c := clampf(c0 + sin(ph + k * 0.9) * amp, Arena.TOP + gap / 2.0 + 60.0, Arena.BOTTOM - gap / 2.0 - 60.0)
				pending.append([b + k, "gate", [c, gap, kind == "pipes_saws" and k % 2 == 1]])
			return n + 1
		"crusher":
			pending.append([b, "crusher", [rng.randf_range(Arena.TOP + 260.0, Arena.BOTTOM - 260.0), 2, 0.0]])
			return 3
		"crusher_run":
			# three crushers in a row, each slamming a beat after the last
			var c := rng.randf_range(Arena.TOP + 300.0, Arena.BOTTOM - 300.0)
			for k in 3:
				c = clampf(c + rng.randf_range(-140.0, 140.0), Arena.TOP + 260.0, Arena.BOTTOM - 260.0)
				pending.append([b + k * 2, "crusher", [c, 2, k * Obstacle.BEAT]])
			return 7
		"windmill":
			# two crossed beams spinning around one hub
			pending.append([b, "windmill", [rng.randf_range(Arena.TOP + 260.0, Arena.BOTTOM - 260.0), (1.1 + 0.15 * tier) * (1.0 if rng.randf() < 0.5 else -1.0)]])
			return 3
		"orbit":
			# blades circling a hub: pass between them
			pending.append([b, "orbit", [rng.randf_range(Arena.TOP + 300.0, Arena.BOTTOM - 300.0), 2 + mini(tier / 2, 2), 2.0 + 0.2 * tier]])
			return 3
		"pendulum":
			# a blade swinging from the ceiling (or two, out of step)
			pending.append([b, "pendulum", [tier >= 3 and rng.randf() < 0.5, 2.4 + 0.2 * tier, 0.0]])
			return 3
		"stomper":
			pending.append([b, "stomper", [rng.randf() < 0.5, 0.0]])
			return 3
		"stomper_run":
			# stompers from alternating sides, each slamming a beat after the last
			var top := rng.randf() < 0.5
			for k in 3:
				pending.append([b + k * 2, "stomper", [top, k * Obstacle.BEAT]])
				top = not top
			return 7
		"tunnel":
			# a long winding corridor of thin walls: hold the line, no room to drift
			pending.append([b, "tunnel", [Arena.H * 0.5 + rng.randf_range(-120.0, 120.0), 260.0 - 12.0 * tier, rng.randf() * TAU]])
			return 8
		"lanes":
			# long beams across the field that switch on and off with the beat
			var odd := rng.randf() < 0.5
			var y := Arena.TOP + 130.0
			while y < Arena.BOTTOM - 80.0:
				pending.append([b, "lane", [y, 900.0, odd]])
				odd = not odd
				y += 175.0
			return 6
		"gauntlet":
			# pipes with a sliding gate in the middle
			var c := Arena.H * 0.5
			pending.append([b, "gate", [c - 140.0, 280.0, false]])
			pending.append([b + 1, "gate", [c, 270.0, true]])
			pending.append([b + 3, "slider", [c, 300.0, 220.0, 2.8, 0.0]])
			pending.append([b + 5, "gate", [c + 140.0, 270.0, false]])
			return 7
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
			if args.size() > 2 and args[2]:
				# saw parked on the gap's edge: thread it, don't graze it
				var up := rng.randf() < 0.5
				main.spawn_saw(x + 110.0, center + (-1.0 if up else 1.0) * (gap / 2.0 - 10.0), 34.0)
				return
			# a tight line of gems threading the gap
			for k in 3:
				main.spawn_risky_gem(Vector2(x - 50.0 + k * 50.0, center + (k - 1) * gap * 0.22))
		"slider":
			var center: float = args[0]
			var gap: float = args[1]
			var amp: float = args[2]
			# pillars are long enough to always reach the edges while sliding
			var top: Obstacle = main.spawn_pillar(x, true, center - gap / 2.0 - Arena.TOP + amp)
			top.position.y = center - gap / 2.0 - top.size.y / 2.0
			var bot: Obstacle = main.spawn_pillar(x, false, Arena.BOTTOM - (center + gap / 2.0) + amp)
			bot.position.y = center + gap / 2.0 + bot.size.y / 2.0
			for o in [top, bot]:
				o.base_y = o.position.y
				o.bob_amp = amp
				o.bob_speed = args[3]
				o.bob_phase = args[4]
			main.spawn_risky_gem(Vector2(x, center))
		"saw":
			main.spawn_saw(x, args[0], args[1], args[2], args[3], args[4])
		"crusher":
			main.spawn_crusher(x, args[0], 340.0, 92.0, args[2])
			# gems right in the jaws
			for k in 2:
				main.spawn_risky_gem(Vector2(x - 30.0 + k * 60.0, args[0]))
		"lane":
			main.spawn_lane(x, args[0], args[1], args[2])
		"windmill":
			main.spawn_zapper(x, args[0], 0.0, args[1])
			main.spawn_zapper(x, args[0], PI / 2.0, args[1])
			for o in main.obstacles_node.get_children().slice(-2):
				o.length = 400.0
		"orbit":
			main.spawn_arm_saws(x, args[0], args[1], 150.0, args[2])
		"pendulum":
			# hangs from the ceiling, or stands up from the floor when flipped
			var flip: bool = args[0]
			var pivot := Arena.BOTTOM - 10.0 if flip else Arena.TOP + 10.0
			main.spawn_arm_saws(x, pivot, 1, 560.0, args[1], 1.1, 44.0)
			var o: Obstacle = main.obstacles_node.get_children()[-1]
			o.orbit_phase = args[2]
			o.swing_up = flip
		"stomper":
			main.spawn_stomper(x, args[0], 200.0, args[1])
		"tunnel":
			var c0: float = args[0]
			var gap: float = args[1]
			for i in 14:
				var c := clampf(c0 + sin(args[2] + i * 0.3) * 190.0, Arena.TOP + gap / 2.0 + 40.0, Arena.BOTTOM - gap / 2.0 - 40.0)
				var top: Obstacle = main.spawn_pillar(x + i * 46.0, true, c - gap / 2.0 - Arena.TOP)
				var bot: Obstacle = main.spawn_pillar(x + i * 46.0, false, Arena.BOTTOM - (c + gap / 2.0))
				top.size.x = 46.0
				bot.size.x = 46.0
				if i % 3 == 1:
					main.spawn_risky_gem(Vector2(x + i * 46.0, c))
		"zapper":
			main.spawn_zapper(x, args[0], args[1], args[2])
			if args[2] == 0.0 and rng.randf() < 0.7:
				# right beside the beam
				var n := Vector2.from_angle(args[1]).orthogonal() * 50.0
				main.spawn_risky_gem(Vector2(x, args[0]) + n)
				main.spawn_risky_gem(Vector2(x, args[0]) - n)
