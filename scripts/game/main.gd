extends Node2D
## Builds the run, handles collisions and style rewards, and moves between
## title, play and game over.

var world: Node2D
var obstacles_node: Node2D
var pickups_node: Node2D
## Rare pickups (nuke, chest) fly in every 35 to 55 seconds outside boss fights.
var pickup_t := 30.0
## Tailwind perk: a short fire-rate burst after each graze.
var tailwind_t := 0.0
var gems_node: Node2D
var enemies_node: Node2D
var pool: BulletPool
var bird: Bird
var director: WaveDirector
var weapons: Weapons
var title_menu: TitleMenu
var fx: Fx
var hud: Hud
var orbs_node: Node2D
var stats_panel: StatsPanel
var pulse := 0.0

const PALETTES := [
	{"bg": Color("11111b"), "line": Color("89b4fa")},
	{"bg": Color("0c1716"), "line": Color("94e2d5")},
	{"bg": Color("1a0d13"), "line": Color("f38ba8")},
]
var scroll := 0.0
var mode := "title"  # title, play, over
var over_t := 0.0
var _recent_kills: Array[float] = []
var _hurt_this_wave := false
var _clock := 0.0
## Kill combo: kills less than COMBO_WINDOW apart keep it going.
const COMBO_WINDOW := 2.0
var combo := 0
var combo_t := 0.0
var combo_pop := 0.0
## Overdrive: reaching rank B or higher makes the bird OP for a few seconds:
## immune to enemies and their bullets, fires twice as fast, kills explode.
## Obstacles still hurt: the world speeds up, so steering matters even more.
var frenzy := false
var tutorial: Tutorial
var overdrive_t := 0.0
var overdrive_len := 1.0
## Overdrive can only fire again once this runs out, so it stays a peak you chase.
var overdrive_cooldown := 0.0
const OVERDRIVE_SPEED := 1.75
var _trail: Array = []
## Obstacles smashed in the current overdrive. Each one hits harder and pays more.
var smash_streak := 0
## Anti-camping: hugging the floor or ceiling charges an edge laser along that edge.
const EDGE_ZONE := 110.0
var camp_t := 0.0
var edge_side := ""      # "top" or "bottom" while a laser is warning or firing
var edge_warn := 0.0
var edge_fire := 0.0
var edge_strikes := 0
const BLOCK_WORDS := ["BLOCKED!", "DENIED!", "NOPE!", "SHATTERED!", "BONK!"]
var _pickup_streak := 0
var _last_pickup := -10.0
var _last_offer_check := 0.0
var _autoplay := "--autoplay" in OS.get_cmdline_user_args()


func _enter_tree() -> void:
	_setup_input()


## Fingers currently on the screen. Any finger down = thrust, so phones work
## directly with touch (not only through mouse emulation), multi-touch included.
var touches := {}


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			# a tap on the pick bar picks; it doesn't count as holding to fly
			var slot := pick_slot_at(event.position) if mode == "play" and not get_tree().paused else -1
			if slot >= 0:
				pick_powerup(slot)
				get_viewport().set_input_as_handled()
				return
			touches[event.index] = true
		else:
			touches.erase(event.index)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var slot := pick_slot_at(event.position) if mode == "play" and not get_tree().paused else -1
			if slot >= 0:
				ui_mouse_hold = true
				pick_powerup(slot)
		else:
			ui_mouse_hold = false
	elif event is InputEventKey and event.pressed and not event.echo and mode == "play" and not get_tree().paused:
		# PC: 1 / 2 take a pick, 3 rolls new picks
		match event.physical_keycode:
			KEY_1, KEY_KP_1:
				pick_powerup(0)
			KEY_2, KEY_KP_2:
				pick_powerup(1)
			KEY_3, KEY_KP_3:
				pick_powerup(2)


var _auto_pick_t := 0.0
## True while a mouse button that started on the pick bar is held, so a click
## on a pick doesn't also make the bird thrust.
var ui_mouse_hold := false


## Index of the pick-bar slot at a screen point (0, 1, 2 = new picks), or -1.
func pick_slot_at(p: Vector2) -> int:
	if not gate_active() or p.y < Arena.BOTTOM:
		return -1
	if p.x < PICK_W + 12.0:
		return 0
	if p.x < 2.0 * PICK_W + 24.0:
		return 1
	return 2


const PICK_W := 300.0


func touching() -> bool:
	return not touches.is_empty()


func _setup_input() -> void:
	if not InputMap.has_action("start"):
		InputMap.add_action("start")
		for k in [KEY_SPACE, KEY_ENTER, KEY_W, KEY_UP]:
			var se := InputEventKey.new()
			se.physical_keycode = k
			InputMap.action_add_event("start", se)
	if not InputMap.has_action("pause"):
		InputMap.add_action("pause")
		for k in [KEY_ESCAPE, KEY_P]:
			var pe := InputEventKey.new()
			pe.physical_keycode = k
			InputMap.action_add_event("pause", pe)
	if InputMap.has_action("thrust"):
		return
	InputMap.add_action("thrust")
	for k in [KEY_SPACE, KEY_W, KEY_UP]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event("thrust", e)
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("thrust", m)


func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	RunState.reset()
	Style.reset()

	world = Node2D.new()
	world.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(world)
	obstacles_node = Node2D.new()
	world.add_child(obstacles_node)
	gems_node = Node2D.new()
	world.add_child(gems_node)
	enemies_node = Node2D.new()
	world.add_child(enemies_node)
	orbs_node = Node2D.new()
	world.add_child(orbs_node)
	pickups_node = Node2D.new()
	world.add_child(pickups_node)
	Events.second_wind.connect(_on_second_wind)
	Events.item_maxed.connect(_on_item_maxed)
	weapons = Weapons.new()
	weapons.main = self
	world.add_child(weapons)
	bird = Bird.new()
	bird.main = self
	bird.position = Vector2(Arena.BIRD_X, Arena.H * 0.5)
	bird.visible = false
	world.add_child(bird)
	pool = BulletPool.new()
	world.add_child(pool)
	director = WaveDirector.new()
	director.main = self
	world.add_child(director)
	fx = Fx.new()
	world.add_child(fx)
	Juice.world = world
	Juice.fx = fx

	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	hud.main = self
	ui.add_child(hud)
	stats_panel = StatsPanel.new()
	stats_panel.resumed.connect(toggle_pause)
	stats_panel.exited.connect(exit_run)
	ui.add_child(stats_panel)
	win_panel = WinPanel.new()
	win_panel.claimed.connect(_claim_win)
	win_panel.endless.connect(_continue_endless)
	ui.add_child(win_panel)
	title_menu = TitleMenu.new()
	title_menu.main = self
	ui.add_child(title_menu)

	Events.enemy_killed.connect(_on_enemy_killed)
	Events.level_up_ready.connect(_on_level_up_ready)
	Events.wave_started.connect(func(_s: int, _w: int): _hurt_this_wave = false)
	Events.wave_cleared.connect(_on_wave_cleared)
	Events.hearts_changed.connect(func(): _hurt_this_wave = true)
	Events.run_over.connect(_on_run_over)
	Style.rank_changed.connect(_on_rank_changed)
	Events.beat.connect(_on_beat)
	var args := OS.get_cmdline_user_args()
	var bi := args.find("--bird")
	if bi >= 0 and bi + 1 < args.size():
		# dev: test a bird without unlocking it in the save
		Meta.selected = args[bi + 1]
		Meta.unlocked[args[bi + 1]] = true
	if _autoplay or Meta.quick_start:
		Meta.quick_start = false
		_start_run.call_deferred()


func _process(delta: float) -> void:
	match mode:
		"title":
			scroll += delta * Arena.SCROLL_SPEED * 0.5
			if Input.is_action_just_pressed("start") and Meta.is_unlocked(Meta.selected) and Meta.map <= Meta.maps_unlocked:
				_start_run()
		"play":
			if Input.is_action_just_pressed("pause"):
				toggle_pause()
			if not get_tree().paused:
				scroll += delta * Arena.SCROLL_SPEED * RunState.speed_mult
				RunState.time += delta
				_tick_pickups(delta)
				if RunState.endless:
					RunState.endless_t += delta
					if RunState.endless_t >= RunState.HEAT_EVERY * (RunState.heat + 1):
						RunState.heat += 1
						hud.show_banner("HEAT %d  ·  EVERYTHING x%.1f" % [RunState.heat, pow(1.3, RunState.heat)])
						Juice.flash(Color("fab387"), 0.3)
						Juice.add_shake(16.0)
						Sfx.play("rankup", 0.0, 0.0, 0.7)
				if int(RunState.time) != int(RunState.time - delta) and not RunState.tutorial:
					RunState.tune_difficulty()
					for m in Meta.check_missions():
						Juice.popup("MISSION DONE!", Vector2(Arena.W / 2.0, Arena.H * 0.33), Color("f9e2af"), 48)
						hud.show_banner(m["text"] + "  +%d" % m["reward"])
						Sfx.play("powerup", 0.0, 0.0, 1.3)
				if _autoplay and boss and is_instance_valid(boss) and int(RunState.time / 2.0) != int((RunState.time - delta) / 2.0): print("boss hp=%d/%d t=%.0f hearts=%.1f" % [boss.hp, boss.max_hp, RunState.time, RunState.hearts])
				if _autoplay and int(RunState.time / 10.0) != int((RunState.time - delta) / 10.0):
					print("t=%d stage=%d-%d lv=%d hearts=%.1f kills=%d enemies=%d rank=%s hpx=%.1f" % [RunState.time, RunState.stage, RunState.wave, RunState.level, RunState.hearts, RunState.kills, enemy_count(), Style.RANKS[Style.rank()]["letter"], RunState.enemy_hp_mult])
				combo_t += delta
				if combo_t > COMBO_WINDOW and combo > 0:
					combo = 0
				combo_pop = max(0.0, combo_pop - delta * 4.0)
				overdrive_t = max(0.0, overdrive_t - delta)
				if overdrive_t <= 0.0:
					overdrive_cooldown = max(0.0, overdrive_cooldown - delta)
					if overdrive_cooldown <= 0.0 and Style.rank() >= 2:
						_start_overdrive(2.0 + 0.5 * Style.rank())
				frenzy = overdrive_t > 0.0
				var base := RunState.base_speed()
				var target_speed := base + (OVERDRIVE_SPEED - 1.0 if frenzy else 0.0)
				RunState.speed_mult = move_toward(RunState.speed_mult, target_speed, delta * (3.0 if frenzy else 1.5))
				Sfx.music.pitch_scale = 0.97 + 0.06 * (base - 0.72) / 0.6 + 0.1 * clampf((RunState.speed_mult - base) / (OVERDRIVE_SPEED - 1.0), 0.0, 1.0)
				# afterimages of the bird while in overdrive
				if frenzy:
					_trail.push_front(bird.position)
					if _trail.size() > 10:
						_trail.pop_back()
				else:
					_trail.clear()
				# slight zoom punch on the beat during overdrive
				var z := 1.0 + (0.035 * pulse if frenzy else 0.0)
				world.scale = Vector2(z, z)
				world.position += (Vector2(Arena.W, Arena.H) * 0.5) * (1.0 - z)
		"over":
			if _autoplay and over_t == 0.0:
				print("RUN OVER stage=%d wave=%d kills=%d level=%d time=%.1f score=%d best_rank=%s upgrades=%s" % [RunState.stage, RunState.wave, RunState.kills, RunState.level, RunState.time, Style.score, Style.RANKS[Style.best_rank]["letter"], RunState.upgrades])
			over_t += delta / max(Engine.time_scale, 0.01)
			if over_t > 1.2 and Input.is_action_just_pressed("start"):
				restart(true)
	pulse = max(0.0, pulse - delta * 3.5)
	queue_redraw()


var _shot_t := 0.0
var _bench_acc := 0.0
var _bench_max := 0.0
var _bench_n := 0
var _shot_n := 0


## Dev only: with "-- --shots DIR", save a screenshot every 3 seconds.
func _dev_screenshots(delta: float) -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--shots")
	if i < 0 or i + 1 >= args.size():
		return
	_shot_t += delta
	if _shot_t >= 3.0:
		_shot_t = 0.0
		_shot_n += 1
		get_viewport().get_texture().get_image().save_png("%s/shot_%02d.png" % [args[i + 1], _shot_n])


func _physics_process(delta: float) -> void:
	_dev_screenshots(delta)
	if "--bench" in OS.get_cmdline_user_args():
		_bench_acc += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) + Performance.get_monitor(Performance.TIME_PROCESS)
		_bench_max = maxf(_bench_max, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) + Performance.get_monitor(Performance.TIME_PROCESS))
		_bench_n += 1
		if _bench_n >= 300:
			var nb := 0
			for b in pool.bullets:
				if b.active:
					nb += 1
			print("bench t=%d avg=%.2fms max=%.2fms nodes=%d bullets=%d gems=%d parts=%d enemies=%d lv=%d" % [RunState.time, _bench_acc / _bench_n * 1000.0, _bench_max * 1000.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), nb, gems_node.get_child_count(), fx.parts.size(), enemy_count(), RunState.level])
			_bench_acc = 0.0
			_bench_max = 0.0
			_bench_n = 0
	_clock += delta
	if mode == "play":
		_collisions()


## Back to a fresh scene: straight into a new run, or to the bird select screen.
func restart(fly_again: bool) -> void:
	Meta.quick_start = fly_again
	if not fly_again:
		Meta.daily = false
	get_tree().reload_current_scene()


## Pause menu EXIT: end the run, keep what it earned, back to the title.
func exit_run() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	if RunState.tutorial and tutorial:
		tutorial.finish()
		return
	if mode == "play" and RunState.running:
		RunState.running = false
		Meta.finish_run()
		Platform.gameplay_stop()
	restart(false)


func start_daily() -> void:
	Meta.daily = true
	_start_run()


func _start_run(tut := false) -> void:
	if mode == "play":
		return
	mode = "play"
	RunState.reset()
	# first ever run on a fresh save is the tutorial (dev: "--tutorial")
	if "--tutorial" in OS.get_cmdline_user_args() or (not Meta.tutorial_done and not Meta.daily and not _autoplay):
		tut = true
	if tut:
		Meta.daily = false
		RunState.tutorial = true
	# the daily and the tutorial are always on the first map (dev: "--map N")
	RunState.map = 0 if Meta.daily or tut else mini(Meta.map, Meta.maps_unlocked)
	var mi := OS.get_cmdline_user_args().find("--map")
	if mi >= 0 and mi + 1 < OS.get_cmdline_user_args().size():
		RunState.map = clampi(int(OS.get_cmdline_user_args()[mi + 1]), 0, Maps.count() - 1)
	Meta.begin_run()
	if "--daily" in OS.get_cmdline_user_args():
		Meta.daily = true
	# daily runs are always DOOM 0 so scores stay fair
	RunState.doom = 0 if Meta.daily else Meta.doom
	# dev: "--doom N"
	var di := OS.get_cmdline_user_args().find("--doom")
	if di >= 0 and di + 1 < OS.get_cmdline_user_args().size():
		RunState.doom = int(OS.get_cmdline_user_args()[di + 1])
	if Meta.daily:
		seed(Meta.daily_seed())
		director.rng.seed = Meta.daily_seed()
		var plain: Dictionary = Meta.bird("grit")
		RunState.apply_bird(plain)
		# daily is fair: no per-bird upgrades
		RunState.stats = RunState.BASE_STATS.duplicate()
		for k in plain["mods"]:
			RunState.stats[k] = RunState.stat(k) * float(plain["mods"][k])
		bird.apply_look(plain)
		hud.show_banner("DAILY RUN  ·  " + Meta.today())
	else:
		randomize()
		director.rng.randomize()
		RunState.apply_bird(Meta.bird())
		bird.apply_look(Meta.look())
	# dev: "--give a,b,c" starts the run with those upgrades (repeat an id to stack it)
	# dev: "--level N" starts the run at that level
	var li := OS.get_cmdline_user_args().find("--level")
	if li >= 0 and li + 1 < OS.get_cmdline_user_args().size():
		RunState.level = int(OS.get_cmdline_user_args()[li + 1])
		RunState.xp_need = 5 + RunState.level * 3
	# dev: "--stage N" starts at that milestone stage (2 = map boss next, 4 = final next)
	var si := OS.get_cmdline_user_args().find("--stage")
	if si >= 0 and si + 1 < OS.get_cmdline_user_args().size():
		RunState.stage = int(OS.get_cmdline_user_args()[si + 1])
	var gi := OS.get_cmdline_user_args().find("--give")
	if gi >= 0 and gi + 1 < OS.get_cmdline_user_args().size():
		for id in OS.get_cmdline_user_args()[gi + 1].split(","):
			var u := Catalog.upgrade(id)
			if u:
				RunState.apply_upgrade(u)
	bird.visible = true
	title_menu.visible = false
	RunState.running = true
	if tut:
		tutorial = Tutorial.new()
		tutorial.main = self
		world.add_child(tutorial)
	world.process_mode = Node.PROCESS_MODE_INHERIT
	Sfx.play("start")
	Sfx.play_music()
	Platform.gameplay_start()


# --- spawning ---------------------------------------------------------------

func spawn_enemy(data: EnemyData, y: float, hp_scale: float) -> void:
	# at most 2 snipers at once
	if data.id == "sniper":
		var n := 0
		for o in enemies_node.get_children():
			if not o.dead and o.data.id == "sniper":
				n += 1
		if n >= 2:
			data = Catalog.ENEMIES["shooter"]
	var e := Enemy.new()
	e.main = self
	# elites appear from level 3 and get more common as the bird levels up
	var elite_chance := clampf(0.035 * (RunState.level - 2), 0.0, 0.4)
	if RunState.calm():
		elite_chance = clampf(0.01 * (RunState.level - 8), 0.0, 0.12) + 0.1 * RunState.curse("elite") + (0.15 if RunState.doomed(4) else 0.0)
	e.elite = randf() < elite_chance and data.id != "spinner"
	e.setup(data, hp_scale)
	e.position = Vector2(Arena.W + data.radius + 10.0, y)
	enemies_node.add_child(e)


var boss: Boss
var bosses: Array = []


## From level 50 the stage boss comes as a pair of GRIMBEAKs.
func spawn_boss(hp: float, kind := "grimbeak") -> void:
	# twins: in endless after the win, or on DOOM 8 for the mid-map boss
	var count := 2 if RunState.won or (RunState.doomed(8) and not kind in Boss.FINALS) else 1
	if _autoplay: print("BOSS spawn t=%.1f lv=%d hp=%d x%d" % [RunState.time, RunState.level, hp, count])
	bosses.clear()
	for i in count:
		var bb := Boss.new()
		bb.main = self
		bb.setup_boss(hp * (0.75 if count > 1 else 1.0), kind)
		if count > 1:
			bb.lane = -220.0 if i == 0 else 220.0
			bb.attack_t = 1.2 + i * 1.3
			bb.cycle = i * 2
			bb.position.y = Arena.H * 0.5 + bb.lane
		enemies_node.add_child(bb)
		bosses.append(bb)
	boss = bosses[0]
	var nm := boss.boss_name()
	hud.show_banner(("FINAL BOSS: %s" if boss.is_final() else "WARNING: %s") % nm if count == 1 else "WARNING: TWIN %s" % nm)
	Juice.flash(Color("f38ba8"), 0.3)
	Juice.add_shake(18.0)
	Sfx.play("rankup", 0.0, 0.0, 0.5)
	Sfx.play("death", -8.0, 0.0, 1.5)


func spawn_pillar(x: float, from_top: bool, height: float) -> Obstacle:
	var o := Obstacle.new()
	o.kind = "pillar"
	o.from_top = from_top
	o.size = Vector2(80, height)
	o.position = Vector2(x, Arena.TOP + height / 2.0 if from_top else Arena.BOTTOM - height / 2.0)
	o.base_y = o.position.y
	obstacles_node.add_child(o)
	return o


## Spinning saw blade; with amp > 0 it rides a vertical rail.
func spawn_saw(x: float, y: float, radius: float, amp := 0.0, speed := 0.0, phase := 0.0) -> Obstacle:
	var o := Obstacle.new()
	o.kind = "saw"
	o.radius = radius
	o.spin = 7.0
	o.position = Vector2(x, y)
	o.base_y = y
	o.bob_amp = amp
	o.bob_speed = speed
	o.bob_phase = phase
	obstacles_node.add_child(o)
	return o


## A pair of pillars that slam together on the beat around center.
func spawn_crusher(x: float, center: float, gap: float, min_gap: float, offset := 0.0) -> void:
	for top in [true, false]:
		var o := spawn_pillar(x, top, 100.0)
		o.size.x = 70.0
		o.crush = true
		o.crush_center = center
		o.crush_gap = gap
		o.crush_min = min_gap
		o.t = offset


## Saws on arms around a hub: count blades orbiting, or one pendulum when swing > 0.
func spawn_arm_saws(x: float, y: float, count: int, arm: float, speed: float, swing := 0.0, radius := 38.0) -> void:
	for i in count:
		var o := spawn_saw(x, y, radius)
		o.orbit_r = arm
		o.orbit_speed = speed
		o.orbit_phase = TAU * i / count
		o.swing_amp = swing


## A single pillar that sits short, then slams almost all the way across on the beat.
func spawn_stomper(x: float, from_top: bool, clearance: float, offset := 0.0) -> void:
	var field := Arena.BOTTOM - Arena.TOP
	var o := spawn_pillar(x, from_top, 100.0)
	o.size.x = 90.0
	o.crush = true
	o.crush_center = Arena.BOTTOM if from_top else Arena.TOP
	o.crush_gap = 2.0 * (field - 190.0)
	o.crush_min = 2.0 * clearance
	o.t = offset


## Long horizontal beam that switches on and off with the beat.
func spawn_lane(x: float, y: float, length: float, odd: bool) -> void:
	var o := Obstacle.new()
	o.kind = "zapper"
	o.length = length
	o.pulse = true
	o.pulse_odd = odd
	o.position = Vector2(x + length / 2.0 - 60.0, y)
	obstacles_node.add_child(o)


func spawn_risky_gem(pos: Vector2) -> void:
	var g := Gem.new()
	g.main = self
	g.risky = true
	g.value = 3
	g.position = pos
	gems_node.add_child(g)


## Skillful flying (grazes, close calls, risky gems) charges Overdrive faster.
func charge_overdrive(seconds: float) -> void:
	if overdrive_t > 0.0 or overdrive_cooldown <= 0.0:
		return
	seconds *= 1.0 + 0.4 * RunState.stat("overclock")
	overdrive_cooldown = maxf(0.0, overdrive_cooldown - seconds)
	if overdrive_cooldown <= 0.0:
		Juice.popup("OVERDRIVE READY", bird.position + Vector2(60, -90), Color("a6e3a1"), 34)
		Sfx.play("rankup", -6.0, 0.0, 1.6)


func spawn_zapper(x: float, y: float, angle: float, spin: float) -> void:
	var o := Obstacle.new()
	o.kind = "zapper"
	o.length = 260.0
	o.angle = angle
	o.spin = spin
	o.position = Vector2(x, y)
	obstacles_node.add_child(o)


func enemy_count() -> int:
	var n := 0
	for e in enemies_node.get_children():
		if not e.dead:
			n += 1
	return n


func nearest_enemy(from: Vector2) -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for e in enemies_node.get_children():
		if e.dead or e.position.x > Arena.W - 10.0:
			continue
		var d: float = from.distance_squared_to(e.position)
		if d < best_d:
			best_d = d
			best = e
	return best


# --- hammer -----------------------------------------------------------------

## Called by the bird when its hammer swings: smash enemies, parry charged shots,
## and launch the bird's own slow bullets at high speed.
func hammer_swing(pos: Vector2, reach: float) -> void:
	var smashed := 0
	var parried := 0
	var launched := 0
	var cleared := 0
	for e in enemies_node.get_children():
		if e.dead or e.position.distance_to(pos) > reach + e.radius:
			continue
		var dir: Vector2 = (e.position - pos).normalized()
		Juice.burst(e.position, Color.WHITE, 12, 480.0)
		e.hit(RunState.stat("hammer_damage"), dir, "hammer")
		smashed += 1
	for b in pool.bullets:
		if not b.active or b.position.distance_to(pos) > reach + b.radius:
			continue
		if b.hostile and b.parryable:
			_redirect(b, 1300.0, 6.0, 3, "parry", Color("f9e2af"), 15.0)
			parried += 1
		elif b.hostile:
			# the hammer swats normal enemy bullets out of the air and turns them into XP
			_spawn_gem(b.position, 1)
			Juice.burst(b.position, b.color, 3, 160.0)
			b.deactivate()
			cleared += 1
		elif not b.hostile and not b.launched:
			_redirect(b, 1400.0, b.damage * 3.0, b.pierce + 3, "launch", Color("fab387"), b.radius * 1.3)
			launched += 1
	Juice.ring(pos, reach, Color.WHITE)
	if RunState.stat("evo_hammer") > 0.0:
		# Doom Hammer: shockwave plus a ring of shrapnel on every swing
		explode_from.call_deferred(pos, reach * 1.7, RunState.stat("hammer_damage") * 0.6, Color("cba6f7"), "hammer")
		for i in 12:
			var d := Vector2.from_angle(i * TAU / 12.0)
			var b := pool.fire(pos + d * 30.0, d * 900.0, false, 10.0, RunState.stat("hammer_damage") * 0.5, Color("cba6f7"), 2)
			if b:
				b.source = "launch"
				b.launched = true
	if parried > 0:
		Juice.impact_frame(0.07)
		Juice.hitstop(0.14)
		Juice.add_shake(18.0)
		Sfx.play("parry")
		Juice.anim("parry_flash", pos, 4.0)
		Juice.popup("PARRY!", pos + Vector2(0, -60), Color("f9e2af"), 54)
		Style.add(80.0 * parried, "+ PARRY")
		RunState.count("parry", parried)
	if smashed > 0:
		if parried == 0:
			Juice.impact_frame(0.045)
			Juice.hitstop(0.07)
		Juice.add_shake(14.0)
		Sfx.play("smash")
		Juice.popup("SMASH", pos + Vector2(40, -40), Color.WHITE, 46)
		Style.add(35.0 * smashed, "+ SMASH" if smashed == 1 else "+ SMASH x%d" % smashed)
	if launched > 0:
		Sfx.play("launch", -4.0)
		Style.add(8.0 * launched, "+ LAUNCH" if launched == 1 else "+ LAUNCH x%d" % launched)
	if cleared > 0:
		Style.add(4.0 * cleared, "+ BULLET CLEAR x%d" % cleared)
		if cleared >= 4:
			Juice.popup("CLEAR x%d" % cleared, pos + Vector2(-20, 60), Color("89b4fa"), 36)
	var hits := smashed + parried
	if hits > 0:
		var before := RunState.hammer_chain
		RunState.hammer_chain += hits
		if RunState.hammer_chain / 6 > before / 6 and RunState.hearts < RunState.max_hearts:
			RunState.heal(0.5)
			Juice.popup("+ HEART", pos + Vector2(0, -110), Color("f38ba8"), 40)


func _redirect(b: Bullet, speed: float, damage: float, pierce: int, source: String, color: Color, radius: float) -> void:
	var dir := Vector2.RIGHT
	var target := nearest_enemy(b.position)
	if target:
		dir = (target.position - b.position).normalized()
	b.hostile = false
	b.parryable = false
	b.launched = true
	b.source = source
	b.vel = dir * speed
	b.damage = damage
	b.pierce = pierce
	b.color = color
	b.radius = radius
	b.life = 3.0
	b.hit_ids.clear()
	b.queue_redraw()


# --- collisions -------------------------------------------------------------

func _edge_laser(delta: float) -> void:
	var y := bird.position.y
	var side := "bottom" if y > Arena.BOTTOM - EDGE_ZONE else ("top" if y < Arena.TOP + EDGE_ZONE else "")
	if edge_side == "":
		if side != "":
			camp_t += delta
		else:
			camp_t = maxf(0.0, camp_t - delta * 2.0)
			if camp_t <= 0.0:
				edge_strikes = 0
		if camp_t > 1.6:
			edge_side = side
			edge_warn = maxf(0.5, 0.9 - 0.1 * edge_strikes)
			camp_t = 0.0
			Sfx.play("close", 0.0, 0.0, 0.5)
	elif edge_warn > 0.0:
		edge_warn -= delta
		if edge_warn <= 0.0:
			edge_fire = 0.45
			edge_strikes += 1
			Sfx.play("launch", 0.0, 0.0, 0.5)
			Juice.add_shake(10.0)
	elif edge_fire > 0.0:
		edge_fire -= delta
		var hit := (edge_side == "bottom" and y > Arena.BOTTOM - EDGE_ZONE) or (edge_side == "top" and y < Arena.TOP + EDGE_ZONE)
		# the laser ignores the shield: the only answer is to leave the edge
		if hit and overdrive_t <= 0.0 and bird.iframes <= 0.0 and RunState.running:
			bird.iframes = 0.0
			weapons.shield_on = 0.0
			bird.hurt(minf(0.5 * edge_strikes, 1.5))
			bird.vel_y = -700.0 if edge_side == "bottom" else 700.0
		if edge_fire <= 0.0:
			edge_side = ""


func _collisions() -> void:
	var enemies := enemies_node.get_children()
	var graze := Bird.HITBOX + 38.0
	for b in pool.bullets:
		if not b.active:
			continue
		if b.hostile:
			var d: float = b.position.distance_to(bird.position)
			if d < Bird.HITBOX + b.radius * 0.8:
				if overdrive_t > 0.0:
					_block(b.position, false)
					Style.add(6.0, "+ BLOCK")
					b.deactivate()
				elif bird.hurt(b.damage):
					b.deactivate()
			elif d < graze + b.radius and not b.grazed and bird.iframes <= 0.0:
				b.grazed = true
				Style.add(12.0, "+ GRAZE")
				RunState.count("graze")
				charge_overdrive(0.6)
				if RunState.stat("tailwind") > 0.0:
					tailwind_t = 0.6 + 0.4 * RunState.stat("tailwind")
				_spawn_gem(b.position, 1, true)
			continue
		for e in enemies:
			if e.dead or b.hit_ids.has(e.get_instance_id()):
				continue
			if b.position.distance_to(e.position) < b.radius + e.radius:
				b.hit_ids[e.get_instance_id()] = true
				e.hit(b.damage, b.vel.normalized(), b.source)
				Juice.burst(b.position, b.color, 6 if b.source == "blaster" else 14, 260.0)
				Sfx.play("hit", -10.0, 0.2)
				if b.launched:
					Juice.add_shake(5.0)
				if b.pierce > 0:
					b.pierce -= 1
				else:
					b.deactivate()
					break
	for e in enemies:
		if e.dead:
			continue
		if e.position.distance_to(bird.position) < (bird.radius + e.radius) * 0.8:
			if overdrive_t > 0.0:
				_block(e.position, true)
				e.hit(4.0, (e.position - bird.position).normalized(), "ram")
				continue
			if bird.hurt(e.data.contact_damage):
				e.position += (e.position - bird.position).normalized() * 40.0
	for o in obstacles_node.get_children():
		var d: float = o.surface_distance(bird.position) - bird.radius * 0.8
		if d < 0.0 and overdrive_t > 0.0:
			# Overdrive shatters obstacles on contact
			_smash_obstacle(o)
			continue
		if d < 0.0:
			o.touched = true
			bird.hurt(0.5)
		else:
			o.min_dist = min(o.min_dist, d)
		if not o.scored and o.position.x + o.half_width() < bird.position.x - bird.radius:
			o.scored = true
			if not o.touched and o.min_dist < 36.0:
				Style.add(30.0, "+ CLOSE CALL")
				charge_overdrive(1.5)
				Sfx.play("close", -6.0)
				Juice.popup("CLOSE!", bird.position + Vector2(0, -50), Color("89dceb"), 30)
	# test pilot: take a random pick after a moment
	if _autoplay and gate_active():
		_auto_pick_t += get_physics_process_delta_time()
		if _auto_pick_t > 1.0:
			_auto_pick_t = 0.0
			pick_powerup(randi() % 2)
	if RunState.pending_levels > 0 and orbs_node.get_child_count() == 0 and _clock - _last_offer_check > 0.25 and gates_allowed():
		_last_offer_check = _clock
		_offer_powerups()
	var magnet := RunState.stat("magnet")
	for g in gems_node.get_children():
		if g.is_queued_for_deletion():
			continue
		var d: float = g.position.distance_to(bird.position)
		if g.risky and not g.attract:
			if d < bird.radius + 26.0:
				g.attract = true
				Style.add(20.0, "+ RISKY GRAB")
				RunState.count("risky")
				charge_overdrive(0.8)
				Juice.burst(g.position, Color("f9e2af"), 10, 300.0)
			continue
		if d < magnet:
			g.attract = true
		if d < bird.radius + 14.0:
			if _clock - _last_pickup > 0.6:
				_pickup_streak = 0
			_pickup_streak += 1
			_last_pickup = _clock
			Sfx.play("pickup", -12.0, 0.0, min(0.9 + _pickup_streak * 0.06, 2.4))
			RunState.add_xp(int(round(g.value * Style.xp_mult())))
			g.queue_free()


# --- events -----------------------------------------------------------------

func _on_enemy_killed(e: Node2D, source: String) -> void:
	RunState.kills += 1
	Juice.anim("explosion", e.position, 2.0 if e.radius < 30.0 else 3.0)
	if e is Boss:
		_boss_down(e)
	if e.elite:
		RunState.count("elite")
		Juice.popup("ELITE DOWN!", e.position + Vector2(0, -70), Color("f9e2af"), 48)
		Juice.ring(e.position, 160.0, Color("f9e2af"))
		Juice.burst(e.position, Color("f9e2af"), 40, 650.0)
		Juice.hitstop(0.06)
		Juice.add_shake(14.0)
		Sfx.play("parry", -4.0, 0.0, 0.7)
		Style.add(60.0, "+ ELITE KILL")
	Juice.burst(e.position, e.data.color, 22, 460.0)
	Juice.burst(e.position, Color.WHITE, 6, 200.0)
	Juice.add_shake(7.0)
	Sfx.play("kill", -4.0)
	match source:
		"launch":
			Style.add(40.0, "+ LAUNCH KILL")
		"parry":
			Style.add(60.0, "+ PARRY KILL")
		"hammer":
			Style.add(25.0, "+ HAMMER KILL")
		"blast":
			Style.add(30.0, "+ CHAIN BLAST")
		"ram":
			Style.add(35.0, "+ RAM KILL")
		"rocket":
			Style.add(22.0, "+ ROCKET KILL")
		"beam":
			Style.add(18.0, "+ LASERED")
		"well":
			Style.add(26.0, "+ CRUSHED")
		_:
			Style.add(12.0, "+ KILL")
	_recent_kills.append(_clock)
	while not _recent_kills.is_empty() and _clock - _recent_kills[0] > 0.7:
		_recent_kills.pop_front()
	if _recent_kills.size() >= 3:
		Style.add(15.0 * _recent_kills.size(), "+ MULTIKILL x%d" % _recent_kills.size())
		Juice.popup("MULTIKILL", e.position + Vector2(0, -50), Color("cba6f7"), 40)
	for i in e.data.xp * (4 if e.elite else 1):
		_spawn_gem(e.position + Vector2(randf_range(-20, 20), randf_range(-20, 20)), 1)
	combo += 1
	var ls := int(RunState.stat("lifesteal"))
	if ls > 0:
		RunState.count("ls_kills")
		var need: int = [0, 36, 26, 18][mini(ls, 3)]
		if RunState.counters["ls_kills"] >= need:
			RunState.counters["ls_kills"] = 0
			if RunState.hearts < RunState.max_hearts:
				RunState.heal(0.5)
				Juice.popup("+ HEART", bird.position + Vector2(0, -80), Color("f38ba8"), 36)
				Sfx.play("powerup", -6.0, 0.0, 1.4)
	RunState.counters["max_combo"] = maxi(RunState.counters.get("max_combo", 0), combo)
	combo_t = 0.0
	combo_pop = 1.0
	if combo % 10 == 0:
		Style.add(40.0 + combo, "+ COMBO x%d" % combo)
		Sfx.play("rankup", -4.0, 0.0, 1.0 + min(combo / 50.0, 1.0))
		Juice.popup("x%d COMBO!" % combo, Vector2(Arena.W * 0.35, Arena.H * 0.3), Color("fab387"), 50)
	if overdrive_t > 0.0:
		_explode.call_deferred(e.position, 95.0, 1.5, Color("a6e3a1"))
	var vol := RunState.stat("volatile")
	if vol > 0.0:
		_explode.call_deferred(e.position, 70.0 + 25.0 * vol, 0.8 + 0.6 * vol, e.data.color)


func event_reward(text: String) -> void:
	hud.show_banner(text)
	RunState.heal(1.0)
	Juice.popup("+ HEART", bird.position + Vector2(0, -80), Color("f38ba8"), 40)
	for i in 12:
		_spawn_gem(bird.position + Vector2(randf_range(-80, 80), randf_range(-80, 80)), 2, true)
	Style.add(150.0, "+ EVENT CLEARED")
	Sfx.play("powerup", 0.0, 0.0, 1.2)


func _take_curse(id: String) -> void:
	RunState.add_curse(id)
	hud.show_banner("CURSED: " + RunState.CURSES[id].to_upper())
	Juice.flash(Color("d20f39"), 0.3)
	Juice.add_shake(14.0)
	Sfx.play("death", -6.0, 0.0, 0.6)
	Style.add(80.0, "+ CURSED")


func _boss_down(e: Node2D) -> void:
	RunState.count("boss")
	# every boss leaves a curse behind: the run keeps getting meaner
	_take_curse.call_deferred(RunState.random_curse())
	if _autoplay: print("BOSS down t=%.1f" % RunState.time)
	Juice.popup("%s DOWN!" % e.boss_name(), Vector2(Arena.W / 2.0, Arena.H * 0.4), Color("f9e2af"), 64)
	for i in 4:
		Juice.ring(e.position, 120.0 + i * 90.0, [Color("cba6f7"), Color("f9e2af"), Color.WHITE, Color("f38ba8")][i])
	Juice.burst(e.position, Color("cba6f7"), 80, 900.0)
	Juice.burst(e.position, Color("f9e2af"), 60, 700.0)
	Juice.impact_frame(0.12)
	Juice.flash(Color.WHITE, 0.5)
	Juice.add_shake(34.0)
	Sfx.play("death", 0.0, 0.0, 0.7)
	Sfx.play("parry", 0.0, 0.0, 0.6)
	Style.add(400.0, "+ BOSS KILL")
	# clear the screen of enemy bullets and turn them into XP
	for b in pool.bullets:
		if b.active and b.hostile:
			_spawn_gem(b.position, 1)
			b.deactivate()
	for g in gems_node.get_children():
		g.attract = true
	RunState.heal(1.0)
	bosses.erase(e)
	boss = bosses[0] if not bosses.is_empty() else null
	# the map's final boss down for the first time: the run is won
	if e.is_final() and bosses.is_empty() and not RunState.won:
		_win_after_boss.call_deferred()
	# slow-mo moment
	Engine.time_scale = 0.3
	await get_tree().create_timer(0.7, true, false, true).timeout
	if mode == "play":
		Engine.time_scale = 1.0


func _start_overdrive(seconds: float) -> void:
	seconds += 1.0 * RunState.stat("overclock")
	RunState.count("overdrive")
	overdrive_t = max(overdrive_t, seconds)
	overdrive_len = overdrive_t
	overdrive_cooldown = 15.0
	smash_streak = 0
	frenzy = true
	Juice.popup("OVERDRIVE!", bird.position + Vector2(130, -90), Color("a6e3a1"), 60)
	Juice.flash(Color("a6e3a1"), 0.3)
	Juice.impact_frame(0.06)
	Juice.ring(bird.position, 260.0, Color("a6e3a1"))
	Sfx.play("rankup", 0.0, 0.0, 1.5)
	Sfx.play("powerup", -2.0, 0.0, 0.8)


## Overdrive turns obstacles into rewards: a huge hit, a shockwave that kills
## nearby enemies, a shower of XP, and extra overdrive time. Chaining smashes
## escalates everything.
func _smash_obstacle(o: Node2D) -> void:
	RunState.count("smash")
	# no streak scaling: every smash is the same size
	smash_streak += 1
	var k := 1
	var green := Color("a6e3a1")
	var hit_pos := bird.position + Vector2(40, 0)
	# debris along the whole obstacle, not just one point
	var span: float = o.size.y if o.kind == "pillar" else o.length
	for i in 5:
		var p: Vector2 = o.position + Vector2(0, (i - 2) * span / 5.0)
		if o.kind == "zapper":
			p = o.position + Vector2.from_angle(o.angle) * (i - 2) * span / 5.0
		Juice.burst(p, Color("f38ba8") if i % 2 == 0 else Color.WHITE, 12, 700.0)
	Juice.burst(hit_pos, green, 30 + 6 * k, 800.0)
	Juice.ring(hit_pos, 180.0 + 30.0 * k, green)
	Juice.ring(hit_pos, 90.0, Color.WHITE)
	Juice.impact_frame(0.05 + 0.01 * k)
	Juice.hitstop(0.08 + 0.015 * k)
	Juice.add_shake(22.0 + 3.0 * k)
	Juice.flash(green, 0.12 + 0.02 * k)
	pulse = 1.0
	Sfx.play("smash", 0.0, 0.0, 0.8)
	Sfx.play("block", 0.0, 0.05)
	Sfx.play("rankup", -6.0, 0.0, 1.0 + 0.1 * k)
	var word: String = BLOCK_WORDS.pick_random() if smash_streak == 1 else "SHATTER!"
	Juice.popup(word, hit_pos + Vector2(0, -70), green, 46 + 5 * k)
	Style.add(40.0 + 20.0 * k, "+ SHATTER" if smash_streak == 1 else "+ SHATTER")
	# shockwave flattens enemies around the impact
	explode_from.call_deferred(hit_pos, 200.0 + 25.0 * k, 3.0 + k, green, "ram")
	# XP shower, pulled straight to the bird
	for i in 3 + k:
		_spawn_gem(o.position + Vector2(randf_range(-30, 30), randf_range(-span / 3.0, span / 3.0)), 1, true)
	o.queue_free()


## Overdrive shrugs off a hit: shield-block sound and a green word.
func _block(pos: Vector2, big: bool) -> void:
	Sfx.play("block", 0.0 if big else -6.0, 0.12)
	Juice.popup(BLOCK_WORDS.pick_random(), pos + Vector2(randf_range(-30, 30), -40), Color("a6e3a1"), 46 if big else 32)
	Juice.burst(pos, Color("a6e3a1"), 18 if big else 6, 420.0)
	if big:
		Juice.add_shake(10.0)
		Juice.hitstop(0.04)


func _spawn_gem(pos: Vector2, value: int, attract := false) -> void:
	# lots of gems on screen: fold the value into an existing one instead
	if gems_node.get_child_count() > 90:
		var others := gems_node.get_children()
		var g0: Gem = others[randi() % others.size()]
		if not g0.risky:
			g0.value += value
			return
	var g := Gem.new()
	g.main = self
	g.value = value
	g.attract = attract
	g.position = pos
	gems_node.add_child.call_deferred(g)


## Volatile death blast: damages enemies nearby, which can chain into more blasts.
func _explode(pos: Vector2, radius: float, damage: float, color: Color) -> void:
	explode_from(pos, radius, damage, color, "blast")


func explode_from(pos: Vector2, radius: float, damage: float, color: Color, source: String) -> void:
	# pixel explosion sized to the blast: 32px art up to ~100px radius, the big one past that
	if radius > 110.0:
		Juice.anim("explosion_big", pos, maxf(2.0, round(radius * 2.0 / 64.0)))
	else:
		Juice.anim("explosion", pos, maxf(2.0, round(radius * 2.0 / 32.0)))
	Juice.ring(pos, radius, color)
	Juice.burst(pos, color, 14, 400.0)
	Juice.add_shake(6.0)
	Sfx.play("smash", -10.0, 0.2, 1.4)
	for other in enemies_node.get_children():
		if not other.dead and other.position.distance_to(pos) < radius + other.radius:
			other.hit(damage, (other.position - pos).normalized(), source)


func _on_wave_cleared(_stage: int, _wave: int) -> void:
	for g in gems_node.get_children():
		g.attract = true
	if not _hurt_this_wave:
		Style.add(60.0, "+ UNTOUCHED")


func _on_rank_changed(r: int, went_up: bool) -> void:
	if not went_up or mode != "play":
		return
	if r >= 2 and overdrive_t <= 0.0 and overdrive_cooldown <= 0.0:
		_start_overdrive(2.0 + 0.5 * r)
	var info: Dictionary = Style.RANKS[r]
	Sfx.play("rankup", -2.0, 0.0)
	Juice.flash(info["color"], 0.18)
	Juice.popup(info["name"] + "!", Vector2(Arena.W / 2.0, Arena.H * 0.42), info["color"], 50)


## The tutorial holds level-up gates back until its gate lesson.
func gates_allowed() -> bool:
	return not RunState.tutorial or (tutorial != null and tutorial.step == Tutorial.GATE_STEP)


func _on_level_up_ready() -> void:
	if mode != "play" or not gates_allowed():
		return
	_offer_powerups()


## Level-ups never pause the game: two picks show in the bar at the bottom.
## Press 1 / 2 or tap one to take it, 3 (or the arrows) for new picks.
## More level-ups queue up and show one after another.
func _offer_powerups() -> void:
	if RunState.pending_levels <= 0 or orbs_node.get_child_count() > 0:
		return
	# obstacles and level-ups are independent: the gate just sweeps over whatever is there
	var choices := _roll_upgrades(2)
	if choices.is_empty():
		RunState.pending_levels = 0
		return
	if choices.size() == 1:
		choices.append(choices[0])
	var g := ChoiceGate.new()
	g.top_upgrade = choices[0]
	g.bottom_upgrade = choices[1]
	g.top_rarity = ChoiceGate.EVOLUTION if choices[0].is_evolution() else _roll_rarity()
	g.bottom_rarity = ChoiceGate.EVOLUTION if choices[1].is_evolution() else _roll_rarity()
	# from level 40, some gates turn one side cursed: a huge pick plus a curse
	if RunState.level >= 40 and randf() < 0.3:
		if randf() < 0.5 and g.top_rarity != ChoiceGate.EVOLUTION:
			g.top_rarity = ChoiceGate.CURSED
			g.top_curse = RunState.random_curse()
		elif g.bottom_rarity != ChoiceGate.EVOLUTION:
			g.bottom_rarity = ChoiceGate.CURSED
			g.bottom_curse = RunState.random_curse()
	var best := maxi(mini(g.top_rarity, 3), mini(g.bottom_rarity, 3))
	Sfx.play("levelup", -2.0, 0.0, 1.0 + 0.12 * best)
	if best == ChoiceGate.EVOLUTION:
		hud.show_banner("EVOLUTION READY!")
		Juice.flash(ChoiceGate.RARITY_COLORS[best], 0.15)
	elif best == ChoiceGate.LEGENDARY:
		hud.show_banner("LEGENDARY PICK!")
	else:
		hud.show_banner("LEVEL UP!  TAP A PICK" if DisplayServer.is_touchscreen_available() else "LEVEL UP!  PRESS 1 OR 2")
	# the gate is only the offer's data now: hidden, it doesn't move
	g.visible = false
	g.set_physics_process(false)
	orbs_node.add_child(g)


func gate_active() -> bool:
	return orbs_node.get_child_count() > 0



func _roll_rarity() -> int:
	var r := randf()
	var legendary := 0.03 + 0.005 * RunState.level + 0.04 * RunState.stat("lucky")
	var rare := 0.2 + 0.01 * RunState.level + 0.1 * RunState.stat("lucky")
	if r < legendary:
		return ChoiceGate.LEGENDARY
	if r < legendary + rare:
		return ChoiceGate.RARE
	return ChoiceGate.COMMON


## Two picks. A ready evolution always takes one side. New weapons are capped
## at 3 per run so builds stay focused.
func _roll_upgrades(count: int) -> Array:
	var options: Array = []
	var evolutions: Array = []
	var weapons_owned := RunState.slot_items(true).size()
	var passives_owned := RunState.slot_items(false).size()
	var owned: Array = []
	for u in Catalog.UPGRADES:
		if RunState.upgrade_level(u.id) >= u.max_level:
			continue
		if u.only_when_hurt and RunState.hearts >= RunState.max_hearts:
			continue
		# locked items stay out of the pool (the daily run uses the full pool so it's fair)
		if not Meta.daily and not Meta.is_item_unlocked(u.id):
			continue
		if u.is_evolution():
			var ready := true
			for req in u.requires:
				var need := Catalog.upgrade(req)
				if need == null or RunState.upgrade_level(req) < need.max_level:
					ready = false
			if ready:
				evolutions.append(u)
			continue
		# full slots: only items you already have can still level up
		if u.takes_slot() and RunState.upgrade_level(u.id) == 0:
			if u.is_weapon() and weapons_owned >= RunState.WEAPON_SLOTS:
				continue
			if not u.is_weapon() and passives_owned >= RunState.PASSIVE_SLOTS:
				continue
		# stack-forever picks only show up once the build is mostly done
		if u.id.begins_with("infinite_") and RunState.level < 30:
			continue
		if RunState.upgrade_level(u.id) > 0 and u.takes_slot():
			owned.append(u)
		else:
			options.append(u)
	options.shuffle()
	owned.shuffle()
	evolutions.shuffle()
	var out: Array = evolutions.slice(0, 1)
	# items you already own come up more often, so builds can actually be maxed
	while out.size() < count and not (owned.is_empty() and options.is_empty()):
		var from_owned := not owned.is_empty() and (options.is_empty() or randf() < 0.6)
		out.append(owned.pop_back() if from_owned else options.pop_back())
	out.shuffle()
	return out


## Take pick 0 or 1 of the current offer, or 2 for new picks.
func pick_powerup(i: int) -> void:
	for g in orbs_node.get_children():
		if not g.resolved:
			_take_powerup(g, i)
			return


func _take_powerup(g: ChoiceGate, i: int) -> void:
	g.resolved = true
	var y := Arena.TOP + 10.0 if i == 0 else (Arena.BOTTOM - 10.0 if i == 1 else g.mid_y())
	if i == 2:
		# skipped: keep the level-up and roll a fresh gate
		Sfx.play("block", -4.0, 0.05, 1.3)
		Juice.popup("NEW PICKS", bird.position + Vector2(90, -60), Color("cdd6f4"), 34)
		g.queue_free()
		get_tree().create_timer(0.15).timeout.connect(_offer_powerups)
		return
	var u := g.pick_for(y)
	var rarity := g.rarity_for(y)
	var c: Color = ChoiceGate.color_for(u) if rarity == ChoiceGate.COMMON else ChoiceGate.RARITY_COLORS[rarity]
	RunState.apply_upgrade(u, ChoiceGate.RARITY_MULT[rarity])
	var cid := g.curse_for(y)
	if cid != "":
		_take_curse(cid)
	RunState.pending_levels -= 1
	Sfx.play("powerup", 0.0, 0.0)
	if rarity == ChoiceGate.LEGENDARY:
		RunState.count("legendary")
	if rarity >= ChoiceGate.LEGENDARY:
		Sfx.play("rankup", -2.0, 0.0, 1.3)
		Juice.impact_frame(0.06)
		Juice.hitstop(0.08)
		Juice.add_shake(16.0)
		Juice.popup(ChoiceGate.RARITY_NAMES[rarity] + "!", bird.position + Vector2(90, -110), c, 34)
		Style.add(60.0, "+ " + ChoiceGate.RARITY_NAMES[rarity])
	Juice.burst(bird.position, c, 34, 560.0)
	Juice.ring(bird.position, 140.0, c)
	Juice.flash(c, 0.18)
	Juice.popup(u.title.to_upper() + "!", bird.position + Vector2(90, -60), c, 40)
	Style.add(20.0, "+ POWER UP")
	g.queue_free()
	if RunState.pending_levels > 0:
		get_tree().create_timer(0.25).timeout.connect(_offer_powerups)


## Pause button and Esc/P: freezes the run and shows the stats screen.
func toggle_pause() -> void:
	if mode != "play":
		return
	if stats_panel.visible:
		stats_panel.close()
		Sfx.duck(false)
		get_tree().paused = false
	else:
		get_tree().paused = true
		Sfx.duck(true)
		stats_panel.open()


func _on_beat(b: int) -> void:
	if mode != "play" or get_tree().paused:
		return
	pulse = 1.0 if b % 4 == 0 else 0.55


var win_panel: WinPanel


## Level 100: the run is won. The game pauses once (the only pause besides the
## pause button) to offer: take the win, or keep going in endless.
func _show_win() -> void:
	RunState.won = true
	Meta.on_win()
	Sfx.play("rankup", 0.0, 0.0, 1.0)
	Juice.flash(Color("f9e2af"), 0.5)
	if _autoplay and "--claimtest" in OS.get_cmdline_user_args():
		_claim_win()
		print("CLAIMED feathers+%d" % Meta.last_earned)
		await get_tree().create_timer(1.0).timeout
		resume_endless()
		print("RESUMED mode=%s endless=%s" % [mode, RunState.endless])
		return
	if _autoplay and not "--wintest" in OS.get_cmdline_user_args():
		print("WIN t=%.1f" % RunState.time)
		_continue_endless()
		return
	get_tree().paused = true
	Sfx.duck(true)
	win_panel.open()


func _win_after_boss() -> void:
	await get_tree().create_timer(1.6, true, false, true).timeout
	if mode == "play" and not RunState.won:
		_show_win()


func _continue_endless() -> void:
	RunState.endless = true
	RunState.endless_t = 0.0
	get_tree().paused = false
	Sfx.duck(false)
	hud.show_banner("ENDLESS  ·  HEAT RISES EVERY 30s")


func _claim_win() -> void:
	get_tree().paused = false
	Sfx.duck(false)
	RunState.running = false
	mode = "over"
	over_t = 0.0
	Sfx.stop_music()
	Platform.gameplay_stop()
	weapons.clear()
	Meta.finish_run()


## From the VICTORY screen: pick the same run back up, in endless.
func resume_endless() -> void:
	if mode != "over" or not RunState.won:
		return
	mode = "play"
	RunState.running = true
	Sfx.play_music()
	Platform.gameplay_start()
	_continue_endless()


func _on_run_over() -> void:
	mode = "over"
	over_t = 0.0
	Juice.burst(bird.position, Color("89dceb"), 50, 600.0)
	Juice.add_shake(28.0)
	Juice.impact_frame(0.1)
	Juice.flash(Color.WHITE, 0.6)
	Sfx.play("death", 0.0, 0.0)
	Sfx.stop_music()
	bird.visible = false
	weapons.clear()
	Meta.finish_run()
	Platform.gameplay_stop()
	# slow-motion death
	Engine.time_scale = 0.25
	await get_tree().create_timer(0.9, true, false, true).timeout
	Engine.time_scale = 1.0


# --- background -------------------------------------------------------------

func _draw() -> void:
	var pal: Dictionary = PALETTES[(RunState.stage - 1) % PALETTES.size()]
	var line_col: Color = pal["line"]
	var bg: Color = pal["bg"]
	var od := clampf((RunState.speed_mult - RunState.base_speed()) / (OVERDRIVE_SPEED - 1.0), 0.0, 1.0)
	if od > 0.0:
		# overdrive: colours cycle and the sky flashes with the beat
		var hue := fmod(_clock * 0.6, 1.0)
		line_col = line_col.lerp(Color.from_hsv(hue, 0.6, 1.0), od)
		bg = bg.lerp(Color.from_hsv(hue, 0.5, 0.12 + 0.08 * pulse), od * 0.8)
	draw_rect(Rect2(0, 0, Arena.W, Arena.H), bg)
	if RunState.tutorial:
		_draw_factory()
		return
	if true:
		# the map's pixel parallax sky (far, mid, near); maps without art yet use
		# the first map's sky tinted. Blood Moon turns everything red.
		var mp := Maps.current()
		var base: String = mp["bg"]
		var tint: Color = Color.WHITE
		if not Pix.SHEETS.has(base + "_far"):
			base = "bg_stage1"
			tint = mp["tint"]
		if director and director.milestone == "bloodmoon":
			tint = tint * Color(1.5, 0.45, 0.45)
		tint = tint.lerp(Color.from_hsv(fmod(_clock * 0.6, 1.0), 0.4, 1.0), od * 0.6)
		var lw := 240.0 * Pix.SCALE
		for layer in [["far", 0.1], ["mid", 0.3], ["near", 0.6]]:
			var off := fmod(scroll * float(layer[1]), lw)
			for k in 2:
				Pix.draw(self, base + "_" + layer[0], Vector2(k * lw - off, 0), 0, Pix.SCALE, 0.0, tint, false, Vector2.ZERO)
	# grid that pulses on the beat
	var far := fmod(scroll * 0.35, 120.0)
	for i in range(-1, -1):
		var x := i * 120.0 - far
		draw_rect(Rect2(x, Arena.TOP, 2, Arena.BOTTOM - Arena.TOP), Color(line_col, 0.04 + 0.08 * pulse))
	for j in range(1, 1):
		var y := Arena.TOP + j * (Arena.BOTTOM - Arena.TOP) / 9.0
		draw_rect(Rect2(0, y, Arena.W, 2), Color(line_col, 0.03 + 0.05 * pulse))
	# speed lines (many more and brighter in overdrive)
	var n_lines: int = 3 if Juice.low_fx else 9 + int(od * 21.0)
	for i in n_lines:
		var y := Arena.TOP + 60.0 + fmod(i * 397.0, Arena.BOTTOM - Arena.TOP - 120.0)
		var len := 90.0 + fmod(i * 53.0, 140.0)
		var x := Arena.W - fmod(scroll * (2.2 + fmod(i * 0.37, 1.3)) + i * 211.0, Arena.W + len)
		draw_line(Vector2(x, y), Vector2(x + len * (1.0 + od * 2.0), y), Color(1, 1, 1, 0.05 + 0.25 * od), 2.0 + 2.0 * od)
	# bird afterimages
	for k in _trail.size():
		var p: Vector2 = _trail[k] + world.position - Vector2(k * 18.0, 0)
		draw_circle(p, 20.0 - k, Color.from_hsv(fmod(_clock + k * 0.08, 1.0), 0.6, 1.0, 0.35 - k * 0.03))
	var near := fmod(scroll, 120.0)
	for i in range(-1, 8):
		var x := i * 120.0 - near
		draw_rect(Rect2(x, Arena.BOTTOM, 60, Arena.H - Arena.BOTTOM), Color(line_col, 0.12 + 0.2 * pulse))
	draw_rect(Rect2(0, 0, Arena.W, Arena.TOP), Color("181825"))
	draw_line(Vector2(0, Arena.TOP), Vector2(Arena.W, Arena.TOP), Color(line_col, 0.35 + 0.5 * pulse), 3)
	draw_line(Vector2(0, Arena.BOTTOM), Vector2(Arena.W, Arena.BOTTOM), Color(line_col, 0.35 + 0.5 * pulse), 3)


func _tick_pickups(delta: float) -> void:
	tailwind_t = maxf(0.0, tailwind_t - delta)
	if not RunState.running:
		return
	for p in pickups_node.get_children():
		if p.position.distance_to(bird.position) < bird.radius + 34.0:
			_collect_pickup(p)
	if director.boss_active():
		return
	pickup_t -= delta
	if pickup_t <= 0.0:
		pickup_t = randf_range(35.0, 55.0)
		var p := Pickup.new()
		p.kind = "nuke" if randf() < 0.4 else "chest"
		p.base_y = randf_range(Arena.TOP + 150.0, Arena.BOTTOM - 150.0)
		p.position = Vector2(Arena.W + 50.0, p.base_y)
		pickups_node.add_child(p)


func _collect_pickup(p: Pickup) -> void:
	p.queue_free()
	if p.kind == "nuke":
		for e in enemies_node.get_children():
			if e.dead:
				continue
			if e is Boss:
				e.hit(e.max_hp * 0.08, Vector2.ZERO, "nuke")
			else:
				e.hit(e.hp + 1.0, Vector2.ZERO, "nuke")
		for b in pool.bullets:
			if b.active and b.hostile:
				b.deactivate()
		Juice.flash(Color.WHITE, 0.45)
		Juice.add_shake(30.0)
		Juice.ring(bird.position, 900.0, Color("f38ba8"))
		Sfx.play("death", 0.0, 0.0, 0.6)
		Juice.popup("NUKE!", bird.position + Vector2(120, -80), Color("f38ba8"), 64)
		Style.add(80.0, "+ NUKE")
	else:
		var picks := _roll_upgrades(1)
		if picks.is_empty():
			RunState.add_xp(RunState.xp_need)
			Juice.popup("CHEST: LEVEL UP!", bird.position + Vector2(100, -80), Color("f9e2af"), 40)
		else:
			var u: UpgradeData = picks[0]
			RunState.apply_upgrade(u)
			Juice.popup("CHEST: %s!" % u.title.to_upper(), bird.position + Vector2(100, -80), Color("f9e2af"), 40)
		Juice.burst(bird.position, Color("f9e2af"), 30, 500.0)
		Sfx.play("powerup", 0.0)
		Style.add(40.0, "+ CHEST")


func _on_item_maxed(u: UpgradeData) -> void:
	var gold := Color("f9e2af")
	Juice.popup("%s MAXED!" % u.title.to_upper(), bird.position + Vector2(110, -120), gold, 44)
	Juice.popup("+10% ALL DAMAGE", bird.position + Vector2(110, -70), Color("a6e3a1"), 32)
	Juice.ring(bird.position, 220.0, gold)
	Juice.burst(bird.position, gold, 40, 700.0)
	Juice.flash(gold, 0.2)
	Juice.hitstop(0.06)
	Sfx.play("rankup", 0.0, 0.0, 1.4)
	Style.add(80.0, "+ MAXED")
	hud.flash_slot(u.id)


func _on_second_wind() -> void:
	bird.iframes = 2.5
	Juice.flash(Color("a6e3a1"), 0.4)
	Juice.popup("SECOND WIND!", bird.position + Vector2(110, -90), Color("a6e3a1"), 56)
	Juice.ring(bird.position, 300.0, Color("a6e3a1"))
	Sfx.play("rankup", 0.0, 0.0, 0.8)
	for b in pool.bullets:
		if b.active and b.hostile and b.position.distance_to(bird.position) < 300.0:
			b.deactivate()


## Combo Fuel perk: damage multiplier from the current combo.
func combo_mult() -> float:
	var cf := RunState.stat("combo_fuel")
	if cf <= 0.0:
		return 1.0
	return 1.0 + 0.006 * cf * mini(combo, 50)


## Tutorial backdrop: the white factory, pixel parallax plus an animated conveyor.
func _draw_factory() -> void:
	var lw := 240.0 * Pix.SCALE
	for layer in [["far", 0.1], ["mid", 0.3], ["near", 0.6]]:
		var off := fmod(scroll * float(layer[1]), lw)
		for k in 2:
			Pix.draw(self, "bg_factory_" + layer[0], Vector2(k * lw - off, 0), 0, Pix.SCALE, 0.0, Color.WHITE, false, Vector2.ZERO)
	var tw := 16.0 * Pix.SCALE
	var off := fmod(scroll, tw)
	var fr := Pix.loop_frame("conveyor_tile", _clock)
	var x := -off
	while x < Arena.W:
		Pix.draw(self, "conveyor_tile", Vector2(x, Arena.BOTTOM), fr, Pix.SCALE, 0.0, Color.WHITE, false, Vector2.ZERO)
		x += tw
