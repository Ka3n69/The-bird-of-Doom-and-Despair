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
	"rockets": 0.0,
	"well": 0.0,
	"beam": 0.0,
	"shield": 0.0,
	"lifesteal": 0.0,
	"bouncer": 0.0,
	"ring": 0.0,
	"lightning": 0.0,
	"mines": 0.0,
	"screech": 0.0,
	"tailwind": 0.0,
	"afterburner": 0.0,
	"lucky": 0.0,
	"combo_fuel": 0.0,
	"overclock": 0.0,
	"second_wind": 0.0,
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
## The guided tutorial run: hits cost nothing and nothing is saved.
var tutorial := false
## Which map this run is on (index into Maps.LIST).
var map := 0
## Hammer hits in a row without getting hurt. Every 6 heals half a heart.
var hammer_chain := 0
## World speed multiplier; overdrive pushes it up.
var speed_mult := 1.0
## Per-run counters for missions: parry, smash, risky, graze, elite, boss, max_combo.
var counters: Dictionary = {}
## Adaptive enemy toughness: rises when the bird kills too fast, eases off when kills are slow.
## Keeps late-game enemies from melting instantly however strong the build gets.
var enemy_hp_mult := 1.0
## Reaching WIN_LEVEL wins the run. Players can then keep going in endless,
## where HEAT rises every 30 seconds and everything scales exponentially.
const WIN_LEVEL := 100
const HEAT_EVERY := 30.0
var won := false
## Curses stack for the rest of the run. Bosses leave one when they die, and
## cursed gate sides trade a curse for a huge pick.
const CURSES := {
	"swift": "Enemy bullets and charges 15% faster",
	"horde": "3 more enemies on screen",
	"elite": "+10% elite enemies",
	"heavy": "Enemies have 35% more HP",
	"rust": "Hammer cooldown 20% longer",
	"spikes": "Nastier obstacle patterns",
	"revenge": "More enemies burst into bullets on death",
}
var curses: Dictionary = {}
## DOOM levels (like Balatro stakes): picked on the title screen, unlocked one
## at a time by winning on the highest one. Each adds a rule on top of all the
## ones below it. They only ever make enemies and obstacles nastier: healing
## and flow stay untouched.
const DOOMS := [
	["SHARP", "Enemy bullets and charges 15% faster"],
	["HUNTERS", "Enemies aim where you're going"],
	["SPIKED SKY", "Nastier obstacles from the start"],
	["GILDED", "15% more elite enemies"],
	["EARLY DREAD", "Late enemies arrive 25 levels sooner"],
	["SWARM", "+3 enemies on screen, bigger waves"],
	["SPITE", "Enemies burst into bullets from level 1"],
	["DOOM AND DESPAIR", "GRIMBEAK enraged, twins from level 25"],
]
const MAX_DOOM := 8
var doom := 0


func doomed(n: int) -> bool:
	return doom >= n


func curse(id: String) -> int:
	return curses.get(id, 0)


func add_curse(id: String) -> void:
	curses[id] = curse(id) + 1
	if id == "rust":
		stats["hammer_cooldown"] = stat("hammer_cooldown") * 1.2


func random_curse() -> String:
	return CURSES.keys().pick_random()
var endless := false
var heat := 0
var endless_t := 0.0
var _ttk: Array[float] = []
var second_wind_used := false


## How hard everything hits and fires, from the bird's level (1.0 at level 1).
## World speed ramps up over the run like an endless runner: starts calm,
## reaches full speed after about 7 minutes. Overdrive adds on top.
func base_speed() -> float:
	return 0.72 + 0.6 * clampf(time / 420.0, 0.0, 1.0)


## The gentle opening (before the first milestone) only exists on the first map:
## later maps hit hard from the start.
func calm() -> bool:
	return stage == 1 and map == 0


func threat() -> float:
	# enemies fire slower before the first boss; the full ramp starts after it.
	# Each later map adds 12% on top.
	var lv_part := minf(0.006 * (level - 1), 0.12) if calm() else minf(0.015 * (level - 1), 0.4)
	return 1.0 + lv_part + 0.12 * map + aggro + 0.08 * heat + 0.15 * curse("swift") + (0.15 if doomed(1) else 0.0)


## Called on every kill with how long the enemy lived on screen.
## Extra enemy threat earned by not getting hit (see tune_difficulty).
var aggro := 0.0
var _last_hit := 0.0


func record_kill_time(seconds: float) -> void:
	_ttk.append(seconds)
	if _ttk.size() > 24:
		_ttk.pop_front()


## Called once a second during play.
func tune_difficulty() -> void:
	if _ttk.size() < 8:
		return
	var avg := 0.0
	for x in _ttk:
		avg += x
	avg /= _ttk.size()
	# target: a normal enemy takes about 1.8s of focused fire to drop
	if avg < 1.0:
		enemy_hp_mult *= 1.12
	elif avg < 1.8:
		enemy_hp_mult *= 1.04
	elif avg > 3.0:
		enemy_hp_mult *= 0.94
	enemy_hp_mult = clampf(enemy_hp_mult, 1.0, 200.0)
	# aggression: a bird that isn't getting hit makes enemies shoot faster and harder
	if time - _last_hit > 20.0:
		aggro = minf(aggro + 0.01, 0.35)
	else:
		aggro = maxf(aggro - 0.02, 0.0)


func count(key: String, amount := 1) -> void:
	counters[key] = counters.get(key, 0) + amount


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
	aggro = 0.0
	_last_hit = 0.0
	_dps_bins.clear()
	_dps_sec = -1
	tutorial = false
	hammer_chain = 0
	speed_mult = 0.72
	counters = {}
	enemy_hp_mult = 1.0
	won = false
	curses = {}
	endless = false
	heat = 0
	endless_t = 0.0
	_ttk.clear()
	second_wind_used = false


func _xp_for(lv: int) -> int:
	return 5 + lv * 3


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
	if tutorial:
		Events.hearts_changed.emit()
		return
	hearts = max(0.0, hearts - amount)
	hammer_chain = 0
	_last_hit = time
	if hearts <= 0.0 and stat("second_wind") > 0.0 and not second_wind_used:
		second_wind_used = true
		hearts = 0.5
		Events.second_wind.emit()
	Events.hearts_changed.emit()
	if hearts <= 0.0:
		running = false
		Events.run_over.emit()


func heal(amount: float) -> void:
	hearts = min(max_hearts, hearts + amount)
	Events.hearts_changed.emit()


func upgrade_level(id: String) -> int:
	return upgrades.get(id, 0)


## mult comes from rarity: rare and legendary picks give more of the same stat.
## Inventory limits: a few items maxed beats many items half-done.
const WEAPON_SLOTS := 4
const PASSIVE_SLOTS := 4
## Every item taken to max level grants this much extra damage (all sources).
const MASTERY_BONUS := 1.1


func slot_items(weapons: bool) -> Array:
	var out: Array = []
	for u in Catalog.UPGRADES:
		if upgrade_level(u.id) > 0 and u.takes_slot() and u.is_weapon() == weapons:
			out.append(u)
	return out


## Damage dealt per second over the last DPS_WINDOW seconds, so bosses can be
## sized to the build that's actually fighting them.
const DPS_WINDOW := 20
var _dps_bins: Array = []
var _dps_sec := -1


func record_damage(amount: float) -> void:
	var sec := int(time)
	if sec != _dps_sec:
		_dps_sec = sec
		_dps_bins.push_back(0.0)
		if _dps_bins.size() > DPS_WINDOW:
			_dps_bins.pop_front()
	_dps_bins[-1] += amount


func dps() -> float:
	if _dps_bins.size() < 3:
		return 0.0
	var total := 0.0
	# skip the current (unfinished) second
	for i in _dps_bins.size() - 1:
		total += _dps_bins[i]
	return total / float(_dps_bins.size() - 1)


func apply_upgrade(u: UpgradeData, mult := 1.0) -> void:
	upgrades[u.id] = upgrade_level(u.id) + 1
	# mastery: maxing an item out makes everything hit harder
	if u.takes_slot() and upgrade_level(u.id) >= u.max_level and u.max_level < 50:
		stats["bullet_damage"] = stat("bullet_damage") * MASTERY_BONUS
		stats["hammer_damage"] = stat("hammer_damage") * MASTERY_BONUS
		count("mastered")
		Events.item_maxed.emit(u)
	match u.mode:
		"add":
			stats[u.stat] = stat(u.stat) + u.amount * mult
		"mul":
			stats[u.stat] = stat(u.stat) * pow(u.amount, mult)
		"heal":
			heal(u.amount * mult)
	for k in u.extra:
		stats[k] = stat(k) + float(u.extra[k])
	stats["fire_interval"] = max(stat("fire_interval"), 0.05)


## Applies the chosen bird: hearts, stat tweaks, its own upgrade levels and starting weapon.
func apply_bird(b: Dictionary) -> void:
	max_hearts = float(b["hearts"])
	hearts = max_hearts
	var mods: Dictionary = b["mods"]
	for k in mods:
		stats[k] = stat(k) * float(mods[k])
	for t in Meta.TRACKS:
		var lv := Meta.track_level(b["id"], t["id"])
		var tstats: Dictionary = t["stats"]
		for k in tstats:
			stats[k] = stat(k) * pow(float(tstats[k]), lv)
	for id in b["start"]:
		var u := Catalog.upgrade(id)
		if u:
			apply_upgrade(u)
	Events.hearts_changed.emit()
