extends Node
## Between-run progression, saved on the device: feathers, which birds are
## unlocked, and each bird's own upgrade levels. Kept small on purpose so a
## maxed bird is stronger but never trivialises a run.

const SAVE_PATH := "user://save.cfg"

## Every bird. "mods" multiply base stats, "start" are upgrades the run begins with.
const BIRDS := [
	{
		"id": "grit", "name": "GRIT", "cost": 0, "hearts": 3,
		"tagline": "Brawler. Starts with Heavy Hammer and Hot Hammer: get close and smash.",
		"body": Color(0.54, 0.86, 0.92), "wing": Color(0.42, 0.74, 0.84),
		"mods": {}, "start": ["heavy_hammer", "hot_hammer"],
	},
	{
		"id": "boomer", "name": "BOOMER", "cost": 40, "hearts": 4,
		"tagline": "Heavy tank. Starts with Rocket Pod and Heavy Rounds. 4 hearts, slow blaster.",
		"body": Color("fab387"), "wing": Color("e07a4f"),
		"mods": {"fire_interval": 1.3, "gravity": 1.12, "hammer_damage": 1.3}, "start": ["rocket_pod", "heavy_rounds"],
	},
	{
		"id": "zip", "name": "ZIP", "cost": 90, "hearts": 3,
		"tagline": "Glass cannon. Starts with Beamer and Rapid Fire. Shoots like crazy.",
		"body": Color("f5c2e7"), "wing": Color("cba6f7"),
		"mods": {"fire_interval": 0.7, "thrust": 1.1, "hammer_cooldown": 0.85}, "start": ["beamer", "rapid_fire"],
	},
]

## Per-bird upgrade tracks. Each level multiplies the listed stats.
## Skins per bird: index 0 is the default. Unlocked by clearing that many stages with the bird.
const SKINS := {
	"grit": [
		{"name": "Classic", "body": Color(0.54, 0.86, 0.92), "wing": Color(0.42, 0.74, 0.84), "stages": 0},
		{"name": "Ember", "body": Color("f38ba8"), "wing": Color("eba0ac"), "stages": 1},
		{"name": "Void", "body": Color("313244"), "wing": Color("cba6f7"), "stages": 3},
	],
	"boomer": [
		{"name": "Classic", "body": Color("fab387"), "wing": Color("e07a4f"), "stages": 0},
		{"name": "Army", "body": Color("8a9a5b"), "wing": Color("5c6b3a"), "stages": 1},
		{"name": "Gold", "body": Color("f9e2af"), "wing": Color("e5c07b"), "stages": 3},
	],
	"zip": [
		{"name": "Classic", "body": Color("f5c2e7"), "wing": Color("cba6f7"), "stages": 0},
		{"name": "Neon", "body": Color("a6e3a1"), "wing": Color("94e2d5"), "stages": 1},
		{"name": "Ghost", "body": Color("eff1f5"), "wing": Color("9399b2"), "stages": 3},
	],
}

const TRACKS := [
	{"id": "power", "name": "POWER", "info": "+6% bullet and hammer damage", "stats": {"bullet_damage": 1.06, "hammer_damage": 1.06}},
	{"id": "rate", "name": "FIRE RATE", "info": "+5% fire rate", "stats": {"fire_interval": 0.952}},
	{"id": "reach", "name": "MAGNET", "info": "+12% pickup range and hammer reach", "stats": {"magnet": 1.12, "hammer_reach": 1.04}},
]
const TRACK_COSTS := [15, 30, 50, 80, 120]

## Mission kinds: text, counter, base target, base reward. All are "in one run".
## Targets and rewards grow with how many missions you have finished.
const MISSION_KINDS := {
	"kills": ["Kill %d enemies", "kills", 40, 10],
	"parry": ["Parry %d shots", "parry", 3, 12],
	"risky": ["Grab %d risky gold gems", "risky", 6, 10],
	"graze": ["Graze %d bullets", "graze", 15, 10],
	"elite": ["Kill %d elites", "elite", 2, 12],
	"combo": ["Hit a x%d combo", "max_combo", 20, 10],
	"smash": ["Smash %d obstacles in Overdrive", "smash", 2, 12],
	"stage": ["Reach stage %d", "stage", 2, 15],
	"boss": ["Beat %s %%d time(s)" % "GRIMBEAK", "boss", 1, 20],
}

## Items locked behind goals. Everything not listed here is in the pool from the start.
## [hint shown in the collection, stat it checks, value needed]
const UNLOCKS := {
	"gravity_well": ["Beat GRIMBEAK once", "bosses_beaten", 1],
	"beamer": ["Reach level 25 in a run", "best_level", 25],
	"bubble_shield": ["Survive 5 minutes in one run", "best_time", 300],
	"piercing": ["Kill 500 enemies in total", "total_kills", 500],
	"volatile": ["Kill 1,500 enemies in total", "total_kills", 1500],
	"blood_feathers": ["Parry 25 shots in total", "total_parry", 25],
	"infinite_damage": ["Win a run (beat a final boss)", "wins", 1],
	"infinite_hammer": ["Win a run (beat a final boss)", "wins", 1],
	"gravity_bouncer": ["Graze 100 bullets in total", "total_graze", 100],
	"homer_ring": ["Grab 100 risky gold gems in total", "total_risky", 100],
	"chain_lightning": ["Hit a x30 combo", "best_combo", 30],
	"mine_trail": ["Survive 3 minutes in one run", "best_time", 180],
	"screech": ["Beat GRIMBEAK 3 times", "bosses_beaten", 3],
	"tailwind": ["Graze 300 bullets in total", "total_graze", 300],
	"afterburner": ["Fly 30 runs", "runs", 30],
	"lucky_feather": ["Pick 10 legendaries in total", "total_legendary", 10],
	"combo_fuel": ["Hit a x50 combo", "best_combo", 50],
	"overclock": ["Trigger Overdrive 25 times", "total_overdrive", 25],
	"second_wind": ["Win a run on DOOM 3 or higher", "doom_win", 4],
}
## Lifetime totals added up from per-run counters: lifetime key -> RunState counter.
const TOTALS := {
	"total_parry": "parry",
	"total_graze": "graze",
	"total_risky": "risky",
	"total_elite": "elite",
	"total_legendary": "legendary",
	"total_overdrive": "overdrive",
}
var items := {}          # unlocked item id -> true
var lifetime := {}       # total_kills, total_parry, best_level, best_time, runs
var last_unlocks: Array = []
var _counted_kills := 0
var _counted := {}

var stage_clears := {}  # bird id -> most stages cleared in one run
var skin := {}          # bird id -> chosen skin index
var discovered := {}    # evolution id -> true
var bosses_beaten := 0
var wins := 0
var fx_mode := "low"
var best_heat := 0
## DOOM: highest level unlocked (0 = none yet) and the one picked for the next run.
var doom_unlocked := 0
var doom := 0
var last_doom_unlock := 0
const WIN_BONUS := 100
var missions: Array = []  # [{kind, target, reward, text}]
var missions_done := 0
var run_completed: Array = []

var feathers := 0
var unlocked := {"grit": true}
var levels := {}  # bird id -> {track id -> level}
var selected := "grit"
var best_score := 0
## Set by "fly again" so the reloaded scene starts straight away.
var quick_start := false
var tutorial_done := false
var map := 0            # selected map
var maps_unlocked := 0  # highest map index unlocked
var last_map_unlock := -1
var last_earned := 0
var last_mission_feathers := 0
var last_completed: Array = []
## Daily run: same seed for everyone each day, played as a plain GRIT so scores are fair.
var daily := false
var daily_day := ""
var daily_best := 0
var daily_new_best := false
var last_daily_bonus := 0
const DAILY_BONUS := 15


func _ready() -> void:
	load_game()
	_fill_missions()
	# older saves: hand out whatever their past progress already earned
	check_unlocks()
	last_unlocks.clear()


func is_item_unlocked(id: String) -> bool:
	return not UNLOCKS.has(id) or items.has(id)


func progress_value(key: String) -> int:
	match key:
		"bosses_beaten":
			return bosses_beaten
		"wins":
			return wins
	return int(lifetime.get(key, 0))


## Unlocks every item whose goal is met. Returns the new ids (also in last_unlocks).
func check_unlocks() -> Array:
	var out: Array = []
	for id in UNLOCKS:
		if items.has(id):
			continue
		if progress_value(UNLOCKS[id][1]) >= int(UNLOCKS[id][2]):
			items[id] = true
			out.append(id)
	last_unlocks = out
	if not out.is_empty():
		save_game()
	return out


func _fill_missions() -> void:
	var tier := missions_done / 3
	while missions.size() < 3:
		var used: Array = missions.map(func(m): return m["kind"])
		var kinds: Array = MISSION_KINDS.keys().filter(func(k): return not k in used)
		var kind: String = kinds.pick_random()
		var info: Array = MISSION_KINDS[kind]
		var target: int = int(info[2])
		if kind == "stage":
			target = mini(2 + tier, 4)
		elif kind == "boss":
			target = mini(1 + tier / 2, 3)
		else:
			target = int(round(target * (1.0 + 0.5 * tier)))
		var reward: int = int(info[3]) + 5 * tier
		missions.append({"kind": kind, "target": target, "reward": reward, "text": info[0] % target})


func mission_progress(m: Dictionary) -> int:
	var key: String = MISSION_KINDS[m["kind"]][1]
	match key:
		"kills":
			return RunState.kills
		"stage":
			return RunState.stage
	return RunState.counters.get(key, 0)


## Marks missions finished during the current run. Returns the newly finished ones.
func check_missions() -> Array:
	var out: Array = []
	for m in missions:
		if not m.get("done", false) and mission_progress(m) >= int(m["target"]):
			m["done"] = true
			out.append(m)
			run_completed.append(m)
	return out


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	feathers = cfg.get_value("meta", "feathers", 0)
	unlocked = cfg.get_value("meta", "unlocked", {"grit": true})
	levels = cfg.get_value("meta", "levels", {})
	selected = cfg.get_value("meta", "selected", "grit")
	best_score = cfg.get_value("meta", "best_score", 0)
	missions = cfg.get_value("meta", "missions", [])
	# Overdrive no longer smashes obstacles: drop old smash missions
	missions = missions.filter(func(m): return MISSION_KINDS.has(m["kind"]))
	missions_done = cfg.get_value("meta", "missions_done", 0)
	stage_clears = cfg.get_value("meta", "stage_clears", {})
	skin = cfg.get_value("meta", "skin", {})
	discovered = cfg.get_value("meta", "discovered", {})
	bosses_beaten = cfg.get_value("meta", "bosses_beaten", 0)
	wins = cfg.get_value("meta", "wins", 0)
	# low effects is the default (phones); older saves move to it once
	fx_mode = cfg.get_value("meta", "fx_mode", "low") if cfg.get_value("meta", "fx_v2", false) else "low"
	Juice.set_fx_mode(fx_mode)
	best_heat = cfg.get_value("meta", "best_heat", 0)
	items = cfg.get_value("meta", "items", {})
	lifetime = cfg.get_value("meta", "lifetime", {})
	doom_unlocked = cfg.get_value("meta", "doom_unlocked", 0)
	doom = mini(cfg.get_value("meta", "doom", 0), doom_unlocked)
	daily_day = cfg.get_value("meta", "daily_day", "")
	daily_best = cfg.get_value("meta", "daily_best", 0)
	# players who already have runs on their save skip the automatic tutorial
	tutorial_done = cfg.get_value("meta", "tutorial_done", int(lifetime.get("runs", 0)) > 0)
	maps_unlocked = cfg.get_value("meta", "maps_unlocked", 0)
	map = mini(cfg.get_value("meta", "map", 0), maps_unlocked)
	if daily_day != today():
		daily_best = 0
	if bird_index(selected) < 0 or not is_unlocked(selected):
		selected = "grit"


func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "feathers", feathers)
	cfg.set_value("meta", "unlocked", unlocked)
	cfg.set_value("meta", "levels", levels)
	cfg.set_value("meta", "selected", selected)
	cfg.set_value("meta", "best_score", best_score)
	cfg.set_value("meta", "missions", missions)
	cfg.set_value("meta", "missions_done", missions_done)
	cfg.set_value("meta", "stage_clears", stage_clears)
	cfg.set_value("meta", "skin", skin)
	cfg.set_value("meta", "discovered", discovered)
	cfg.set_value("meta", "bosses_beaten", bosses_beaten)
	cfg.set_value("meta", "wins", wins)
	cfg.set_value("meta", "fx_mode", fx_mode)
	cfg.set_value("meta", "fx_v2", true)
	cfg.set_value("meta", "best_heat", best_heat)
	cfg.set_value("meta", "items", items)
	cfg.set_value("meta", "lifetime", lifetime)
	cfg.set_value("meta", "doom_unlocked", doom_unlocked)
	cfg.set_value("meta", "doom", doom)
	cfg.set_value("meta", "daily_day", daily_day)
	cfg.set_value("meta", "daily_best", daily_best)
	cfg.set_value("meta", "tutorial_done", tutorial_done)
	cfg.set_value("meta", "map", map)
	cfg.set_value("meta", "maps_unlocked", maps_unlocked)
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
	var base := RunState.kills / 4 + waves_done * 2 + (RunState.stage - 1) * 15 + Style.best_rank * 3
	return int(base * doom_reward(RunState.doom) * map_reward(RunState.map))


## Harder maps pay more: +50% feathers per map after the first.
func map_reward(m: int) -> float:
	return 1.0 + 0.5 * m


## Feather multiplier for a DOOM level: +25% per level.
func doom_reward(d: int) -> float:
	return 1.0 + 0.25 * d


## Winning on your highest DOOM unlocks the next one. Returns the new level, or 0.
func on_win() -> int:
	last_doom_unlock = 0
	last_map_unlock = -1
	# beating a map's final boss opens the next map
	if not daily and RunState.map == maps_unlocked and maps_unlocked < Maps.count() - 1:
		maps_unlocked += 1
		last_map_unlock = maps_unlocked
		save_game()
	if daily or RunState.doom < doom_unlocked or doom_unlocked >= RunState.MAX_DOOM:
		return 0
	doom_unlocked += 1
	last_doom_unlock = doom_unlocked
	save_game()
	return doom_unlocked


## Today's date in UTC, so everyone in the world gets the same daily seed.
func today() -> String:
	var d := Time.get_date_dict_from_system(true)
	return "%04d-%02d-%02d" % [d["year"], d["month"], d["day"]]


func daily_seed() -> int:
	return hash("bird-of-doom-" + today())


func skin_unlocked(bird_id: String, i: int) -> bool:
	return stage_clears.get(bird_id, 0) >= int(SKINS[bird_id][i]["stages"])


## The bird's look with its chosen skin applied.
func look(bird_id := "") -> Dictionary:
	var b := bird(bird_id).duplicate()
	var i: int = skin.get(b["id"], 0)
	if SKINS.has(b["id"]) and i < SKINS[b["id"]].size() and skin_unlocked(b["id"], i):
		b["body"] = SKINS[b["id"]][i]["body"]
		b["wing"] = SKINS[b["id"]][i]["wing"]
		if i > 0:
			b["sprite"] = b["id"] + "_" + String(SKINS[b["id"]][i]["name"]).to_lower()
	return b


## A won run can be resumed into endless after its rewards were paid, so
## finish_run only pays what's new since the last payout of this run.
var _paid_run := 0
var _paid_bosses := 0
var _paid_win := false


func begin_run() -> void:
	_counted_kills = 0
	_counted = {}
	_paid_run = 0
	_paid_bosses = 0
	_paid_win = false


func finish_run() -> void:
	var played: String = "grit" if daily else selected
	stage_clears[played] = maxi(stage_clears.get(played, 0), RunState.stage - 1)
	var b := int(RunState.counters.get("boss", 0))
	bosses_beaten += b - _paid_bosses
	_paid_bosses = b
	for id in RunState.upgrades:
		var u := Catalog.upgrade(id)
		if u and u.is_evolution():
			discovered[id] = true
	# lifetime progress for item unlocks (a resumed endless run only adds what's new)
	lifetime["total_kills"] = int(lifetime.get("total_kills", 0)) + RunState.kills - _counted_kills
	_counted_kills = RunState.kills
	for key in TOTALS:
		var now := int(RunState.counters.get(TOTALS[key], 0))
		lifetime[key] = int(lifetime.get(key, 0)) + now - int(_counted.get(key, 0))
		_counted[key] = now
	lifetime["best_combo"] = maxi(int(lifetime.get("best_combo", 0)), int(RunState.counters.get("max_combo", 0)))
	if RunState.won and not daily:
		lifetime["doom_win"] = maxi(int(lifetime.get("doom_win", 0)), RunState.doom + 1)
	lifetime["best_level"] = maxi(int(lifetime.get("best_level", 0)), RunState.level)
	lifetime["best_time"] = maxi(int(lifetime.get("best_time", 0)), int(RunState.time))
	if _paid_run == 0:
		lifetime["runs"] = int(lifetime.get("runs", 0)) + 1
	check_missions()
	last_mission_feathers = 0
	for m in run_completed:
		last_mission_feathers += int(m["reward"])
		missions_done += 1
	missions = missions.filter(func(m): return not m.get("done", false))
	last_completed = run_completed.duplicate()
	run_completed.clear()
	_fill_missions()
	last_daily_bonus = 0
	daily_new_best = false
	if daily and _paid_run == 0:
		if daily_day != today():
			daily_day = today()
			daily_best = 0
			last_daily_bonus = DAILY_BONUS
		if Style.score > daily_best:
			daily_best = Style.score
			daily_new_best = true
		Platform.submit_daily_score(Style.score)
	var win_bonus := 0
	if RunState.won:
		if not _paid_win:
			wins += 1
			win_bonus = int(WIN_BONUS * doom_reward(RunState.doom) * map_reward(RunState.map))
			_paid_win = true
		win_bonus += 15 * RunState.heat
		best_heat = maxi(best_heat, RunState.heat)
	var run_total := run_reward()
	last_earned = (run_total - _paid_run) + last_mission_feathers + last_daily_bonus + win_bonus
	_paid_run = run_total
	feathers += last_earned
	best_score = max(best_score, Style.score)
	save_game()
	check_unlocks()
