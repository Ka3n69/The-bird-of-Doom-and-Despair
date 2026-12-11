extends Node
## Between-run progression, saved on the device: feathers, which birds are
## unlocked, and each bird's own upgrade levels. Kept small on purpose so a
## maxed bird is stronger but never trivialises a run.

const SAVE_PATH := "user://save.cfg"

## Every bird. "mods" multiply base stats, "start" are upgrades the run begins with.
const BIRDS := [
	{
		"id": "grit", "name": "GRIT", "cost": 0, "hearts": 3,
		"tagline": "The all-rounder. Blaster and hammer, nothing fancy.",
		"body": Color(0.54, 0.86, 0.92), "wing": Color(0.42, 0.74, 0.84),
		"mods": {}, "start": [],
	},
	{
		"id": "boomer", "name": "BOOMER", "cost": 40, "hearts": 4,
		"tagline": "Heavy tank. Starts with a Rocket Pod. 4 hearts, slow blaster, falls fast.",
		"body": Color("fab387"), "wing": Color("e07a4f"),
		"mods": {"fire_interval": 1.3, "gravity": 1.12, "hammer_damage": 1.3}, "start": ["rocket_pod"],
	},
	{
		"id": "zip", "name": "ZIP", "cost": 90, "hearts": 2,
		"tagline": "Glass cannon. Starts with a Beamer. Only 2 hearts, shoots like crazy.",
		"body": Color("f5c2e7"), "wing": Color("cba6f7"),
		"mods": {"fire_interval": 0.7, "thrust": 1.1, "hammer_cooldown": 0.85}, "start": ["beamer"],
	},
]

## Per-bird upgrade tracks. Each level multiplies the listed stats.
const TRACKS := [
	{"id": "power", "name": "POWER", "info": "+6% bullet and hammer damage", "stats": {"bullet_damage": 1.06, "hammer_damage": 1.06}},
	{"id": "rate", "name": "FIRE RATE", "info": "+5% fire rate", "stats": {"fire_interval": 0.952}},
	{"id": "reach", "name": "MAGNET", "info": "+12% pickup range and hammer reach", "stats": {"magnet": 1.12, "hammer_reach": 1.04}},
]
const TRACK_COSTS := [15, 30, 50, 80, 120]

var feathers := 0
var unlocked := {"grit": true}
var levels := {}  # bird id -> {track id -> level}
var selected := "grit"
var best_score := 0
## Set by "fly again" so the reloaded scene starts straight away.
var quick_start := false
var last_earned := 0


func _ready() -> void:
	load_game()


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	feathers = cfg.get_value("meta", "feathers", 0)
	unlocked = cfg.get_value("meta", "unlocked", {"grit": true})
	levels = cfg.get_value("meta", "levels", {})
	selected = cfg.get_value("meta", "selected", "grit")
	best_score = cfg.get_value("meta", "best_score", 0)
	if bird_index(selected) < 0 or not is_unlocked(selected):
		selected = "grit"


func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "feathers", feathers)
	cfg.set_value("meta", "unlocked", unlocked)
	cfg.set_value("meta", "levels", levels)
	cfg.set_value("meta", "selected", selected)
	cfg.set_value("meta", "best_score", best_score)
	cfg.save(SAVE_PATH)


func bird_index(id: String) -> int:
	for i in BIRDS.size():
		if BIRDS[i]["id"] == id:
			return i
	return -1


func bird(id := "") -> Dictionary:
	var i := bird_index(selected if id == "" else id)
	return BIRDS[max(i, 0)]


func is_unlocked(id: String) -> bool:
	return unlocked.get(id, false)


func track_level(bird_id: String, track_id: String) -> int:
	return levels.get(bird_id, {}).get(track_id, 0)


func track_cost(bird_id: String, track_id: String) -> int:
	var lv := track_level(bird_id, track_id)
	return -1 if lv >= TRACK_COSTS.size() else TRACK_COSTS[lv]


func unlock(id: String) -> bool:
	var cost: int = bird(id)["cost"]
	if is_unlocked(id) or feathers < cost:
		return false
	feathers -= cost
	unlocked[id] = true
	selected = id
	save_game()
	return true


func buy_track(bird_id: String, track_id: String) -> bool:
	var cost := track_cost(bird_id, track_id)
	if cost < 0 or feathers < cost or not is_unlocked(bird_id):
		return false
	feathers -= cost
	if not levels.has(bird_id):
		levels[bird_id] = {}
	levels[bird_id][track_id] = track_level(bird_id, track_id) + 1
	save_game()
	return true


## Feathers for a finished run: kills, waves cleared, stages and best style rank.
func run_reward() -> int:
	var waves_done := 0
	for i in RunState.stage - 1:
		waves_done += Catalog.STAGES[mini(i, Catalog.STAGES.size() - 1)].waves.size()
	waves_done += max(0, RunState.wave - 1)
	return RunState.kills / 4 + waves_done * 2 + (RunState.stage - 1) * 15 + Style.best_rank * 3


func finish_run() -> void:
	last_earned = run_reward()
	feathers += last_earned
	best_score = max(best_score, Style.score)
	save_game()
