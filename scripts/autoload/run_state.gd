extends Node
## Everything about the current run: hearts, XP, level, stage, upgrades and stats.

const BASE_STATS := {
	"fire_interval": 0.36,
	"bullet_speed": 460.0,
	"bullet_damage": 1.0,
	"projectiles": 1.0,
	"pierce": 0.0,
	"magnet": 130.0,
	"thrust": 4400.0,
	"gravity": 2500.0,
	"hammer_cooldown": 1.1,
	"hammer_reach": 1.0,
	"hammer_damage": 3.0,
	"volatile": 0.0,
}

var stats: Dictionary = {}
var upgrades: Dictionary = {}
var max_hearts := 3.0
var hearts := 3.0
var xp := 0
var level := 1
var xp_need := 7
var stage := 1
var wave := 0
var kills := 0
var time := 0.0
var pending_levels := 0
var running := false
## Hammer hits in a row without getting hurt. Every 6 heals half a heart.
var hammer_chain := 0
## World speed multiplier; overdrive pushes it up.
var speed_mult := 1.0


func reset() -> void:
	stats = BASE_STATS.duplicate()
	upgrades = {}
	hearts = max_hearts
	xp = 0
	level = 1
	xp_need = _xp_for(level)
	stage = 1
	wave = 0
	kills = 0
	time = 0.0
	pending_levels = 0
	running = false
	hammer_chain = 0
	speed_mult = 1.0


func _xp_for(lv: int) -> int:
	return 3 + lv * 2


func stat(key: String) -> float:
	return stats.get(key, 0.0)


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_need:
		xp -= xp_need
		level += 1
		xp_need = _xp_for(level)
		pending_levels += 1
	Events.xp_changed.emit()
	if pending_levels > 0:
		Events.level_up_ready.emit()


func damage(amount: float) -> void:
	if not running:
		return
	hearts = max(0.0, hearts - amount)
	hammer_chain = 0
	Events.hearts_changed.emit()
	if hearts <= 0.0:
		running = false
		Events.run_over.emit()


func heal(amount: float) -> void:
	hearts = min(max_hearts, hearts + amount)
	Events.hearts_changed.emit()


func upgrade_level(id: String) -> int:
	return upgrades.get(id, 0)


func apply_upgrade(u: UpgradeData) -> void:
	upgrades[u.id] = upgrade_level(u.id) + 1
	match u.mode:
		"add":
			stats[u.stat] = stat(u.stat) + u.amount
		"mul":
			stats[u.stat] = stat(u.stat) * u.amount
		"heal":
			heal(u.amount)
