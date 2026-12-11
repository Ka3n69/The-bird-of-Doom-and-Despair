class_name WaveDirector
extends Node2D
## Runs the stage: starts waves from StageData, warns before each spawn,
## and ends a wave only when every enemy on it is dead.

const WARN_TIME := 1.0

var main: Node
var queue: Array = []      # groups of enemy ids still to spawn this wave
var warnings: Array = []   # [y, time_left, enemy_id]
var spawn_t := 0.0
var in_wave := false
var break_t := 1.0
var blink := 0.0


func stage_data() -> StageData:
	return Catalog.STAGES[min(RunState.stage, Catalog.STAGES.size()) - 1]


## Past the last stage file, keep scaling enemy HP so farming gets harder.
func hp_scale() -> float:
	var extra: int = max(0, RunState.stage - Catalog.STAGES.size())
	return stage_data().hp_scale + extra * 0.5


func _physics_process(delta: float) -> void:
	blink += delta
	queue_redraw()
	if not RunState.running:
		return
	for i in range(warnings.size() - 1, -1, -1):
		warnings[i][1] -= delta
		if warnings[i][1] <= 0.0:
			main.spawn_enemy(Catalog.ENEMIES[warnings[i][2]], warnings[i][0], hp_scale())
			warnings.remove_at(i)
	if in_wave:
		if not queue.is_empty():
			spawn_t -= delta
			if spawn_t <= 0.0:
				for id in queue.pop_front():
					warnings.append([randf_range(Arena.TOP + 60.0, Arena.BOTTOM - 60.0), WARN_TIME, id])
				spawn_t = randf_range(1.3, 2.1)
		elif warnings.is_empty() and main.enemy_count() == 0:
			_finish_wave()
	else:
		break_t -= delta
		if break_t <= 0.0:
			_start_wave()


func _start_wave() -> void:
	RunState.wave += 1
	in_wave = true
	spawn_t = 0.3
	var counts: Dictionary = stage_data().waves[RunState.wave - 1]
	var pool: Array = []
	for id in counts:
		for i in int(counts[id]):
			pool.append(id)
	pool.shuffle()
	queue.clear()
	var i := 0
	while i < pool.size():
		var group := randi_range(1, 1 + RunState.wave)
		queue.append(pool.slice(i, i + group))
		i += group
	Events.wave_started.emit(RunState.stage, RunState.wave)


func _finish_wave() -> void:
	in_wave = false
	Events.wave_cleared.emit(RunState.stage, RunState.wave)
	if RunState.wave >= stage_data().waves.size():
		Events.stage_cleared.emit(RunState.stage)
		RunState.stage += 1
		RunState.wave = 0
		break_t = 3.5
	else:
		break_t = 2.5


func _draw() -> void:
	# Spawn warnings on the right edge, so portrait players see enemies coming.
	for w in warnings:
		if int(blink * 8.0) % 2 == 0:
			continue
		var c: Color = Catalog.ENEMIES[w[2]].color
		var y: float = w[0]
		var x := Arena.W - 26.0
		draw_colored_polygon(PackedVector2Array([Vector2(x + 16, y - 20), Vector2(x + 16, y + 20), Vector2(x - 12, y)]), Color(c, 0.85))
