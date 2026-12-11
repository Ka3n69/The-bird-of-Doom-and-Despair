extends Node2D
## Builds the run, handles collisions, and moves between title, play and game over.

var world: Node2D
var gems_node: Node2D
var enemies_node: Node2D
var pool: BulletPool
var bird: Bird
var director: WaveDirector
var fx: Fx
var hud: Hud
var level_up: LevelUpPanel
var scroll := 0.0
var mode := "title"  # title, play, over
var over_t := 0.0


func _enter_tree() -> void:
	_setup_input()


func _setup_input() -> void:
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

	world = Node2D.new()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(world)
	gems_node = Node2D.new()
	world.add_child(gems_node)
	enemies_node = Node2D.new()
	world.add_child(enemies_node)
	bird = Bird.new()
	bird.main = self
	bird.position = Vector2(Arena.BIRD_X, Arena.H * 0.5)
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
	level_up = LevelUpPanel.new()
	level_up.picked.connect(_on_upgrade_picked)
	ui.add_child(level_up)

	Events.enemy_killed.connect(_on_enemy_killed)
	Events.level_up_ready.connect(_on_level_up_ready)
	Events.wave_cleared.connect(_on_wave_cleared)
	Events.run_over.connect(_on_run_over)
	if "--autoplay" in OS.get_cmdline_user_args():
		_start_run()


func _process(delta: float) -> void:
	match mode:
		"title":
			scroll += delta * Arena.SCROLL_SPEED * 0.5
			if Input.is_action_just_pressed("thrust"):
				_start_run()
		"play":
			scroll += delta * Arena.SCROLL_SPEED
			RunState.time += delta
		"over":
			if "--autoplay" in OS.get_cmdline_user_args() and over_t == 0.0:
				print("RUN OVER stage=%d wave=%d kills=%d level=%d time=%.1f upgrades=%s" % [RunState.stage, RunState.wave, RunState.kills, RunState.level, RunState.time, RunState.upgrades])
			over_t += delta
			if over_t > 1.0 and Input.is_action_just_pressed("thrust"):
				get_tree().reload_current_scene()
	queue_redraw()


var _shot_t := 0.0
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
	if mode == "play":
		_collisions()


func _start_run() -> void:
	mode = "play"
	RunState.running = true
	world.process_mode = Node.PROCESS_MODE_INHERIT
	Platform.gameplay_start()


func spawn_enemy(data: EnemyData, y: float, hp_scale: float) -> void:
	var e := Enemy.new()
	e.main = self
	e.setup(data, hp_scale)
	e.position = Vector2(Arena.W + data.radius + 10.0, y)
	enemies_node.add_child(e)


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


func _collisions() -> void:
	var enemies := enemies_node.get_children()
	for b in pool.bullets:
		if not b.active:
			continue
		if b.hostile:
			if b.position.distance_to(bird.position) < bird.radius * 0.75 + b.radius:
				if bird.hurt(b.damage):
					b.deactivate()
			continue
		for e in enemies:
			if e.dead or b.hit_ids.has(e.get_instance_id()):
				continue
			if b.position.distance_to(e.position) < b.radius + e.radius:
				b.hit_ids[e.get_instance_id()] = true
				e.hit(b.damage, b.vel.normalized())
				Juice.burst(b.position, b.color, 5, 220.0)
				if b.pierce > 0:
					b.pierce -= 1
				else:
					b.deactivate()
					break
	for e in enemies:
		if e.dead:
			continue
		if e.position.distance_to(bird.position) < (bird.radius + e.radius) * 0.8:
			if bird.hurt(e.data.contact_damage):
				e.position += (e.position - bird.position).normalized() * 40.0
	var magnet := RunState.stat("magnet")
	for g in gems_node.get_children():
		if g.is_queued_for_deletion():
			continue
		var d: float = g.position.distance_to(bird.position)
		if d < magnet:
			g.attract = true
		if d < bird.radius + 14.0:
			RunState.add_xp(g.value)
			g.queue_free()


func _on_enemy_killed(e: Node2D) -> void:
	RunState.kills += 1
	Juice.burst(e.position, e.data.color, 16, 380.0)
	Juice.add_shake(5.0)
	var g := Gem.new()
	g.main = self
	g.value = e.data.xp
	g.position = e.position
	gems_node.add_child.call_deferred(g)


func _on_wave_cleared(_stage: int, _wave: int) -> void:
	for g in gems_node.get_children():
		g.attract = true


func _on_level_up_ready() -> void:
	if level_up.visible or mode != "play":
		return
	_open_level_up()


func _open_level_up() -> void:
	var choices := _roll_upgrades(3)
	if choices.is_empty():
		RunState.pending_levels = 0
		return
	get_tree().paused = true
	level_up.open(choices)
	if "--autoplay" in OS.get_cmdline_user_args():
		_on_upgrade_picked.call_deferred(choices[0])


func _roll_upgrades(count: int) -> Array:
	var options: Array = []
	for u in Catalog.UPGRADES:
		if RunState.upgrade_level(u.id) >= u.max_level:
			continue
		if u.only_when_hurt and RunState.hearts >= RunState.max_hearts:
			continue
		options.append(u)
	options.shuffle()
	return options.slice(0, count)


func _on_upgrade_picked(u: UpgradeData) -> void:
	RunState.apply_upgrade(u)
	RunState.pending_levels -= 1
	level_up.close()
	if RunState.pending_levels > 0:
		_open_level_up()
	else:
		get_tree().paused = false


func _on_run_over() -> void:
	mode = "over"
	over_t = 0.0
	Juice.burst(bird.position, Color("89dceb"), 40, 520.0)
	Juice.add_shake(24.0)
	bird.visible = false
	Platform.gameplay_stop()


func _draw() -> void:
	# Background: dark sky, two parallax layers, ceiling and floor.
	draw_rect(Rect2(0, 0, Arena.W, Arena.H), Color("11111b"))
	var far := fmod(scroll * 0.35, 240.0)
	for i in range(-1, 5):
		var x := i * 240.0 - far
		draw_rect(Rect2(x, Arena.TOP, 2, Arena.BOTTOM - Arena.TOP), Color(1, 1, 1, 0.03))
	var near := fmod(scroll, 120.0)
	for i in range(-1, 8):
		var x := i * 120.0 - near
		draw_rect(Rect2(x, Arena.BOTTOM, 60, Arena.H - Arena.BOTTOM), Color("1e1e2e"))
	draw_rect(Rect2(0, 0, Arena.W, Arena.TOP), Color("181825"))
	draw_line(Vector2(0, Arena.TOP), Vector2(Arena.W, Arena.TOP), Color("313244"), 3)
	draw_line(Vector2(0, Arena.BOTTOM), Vector2(Arena.W, Arena.BOTTOM), Color("313244"), 3)
