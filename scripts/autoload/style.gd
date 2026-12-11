extends Node
## Style meter: stylish play (smashes, parries, close calls) fills it, time drains it,
## getting hit knocks it down. Higher ranks multiply score and XP.

signal rank_changed(rank: int, went_up: bool)

const RANKS := [
	{"letter": "D", "name": "DULL", "color": Color("7f849c"), "at": 0.0},
	{"letter": "C", "name": "CRUEL", "color": Color("89b4fa"), "at": 120.0},
	{"letter": "B", "name": "BRUTAL", "color": Color("a6e3a1"), "at": 300.0},
	{"letter": "A", "name": "APOCALYPTIC", "color": Color("f9e2af"), "at": 550.0},
	{"letter": "S", "name": "SAVAGE", "color": Color("fab387"), "at": 850.0},
	{"letter": "SS", "name": "SINISTER", "color": Color("f38ba8"), "at": 1250.0},
	{"letter": "SSS", "name": "DOOM AND DESPAIR", "color": Color("cba6f7"), "at": 1700.0},
]
const MAX_POINTS := 2200.0

var points := 0.0
var score := 0
var best_rank := 0
var feed: Array = []  # [label, age]
var _rank := 0


func reset() -> void:
	points = 0.0
	score = 0
	best_rank = 0
	feed.clear()
	_rank = 0


func rank() -> int:
	for i in range(RANKS.size() - 1, -1, -1):
		if points >= RANKS[i]["at"]:
			return i
	return 0


func rank_info() -> Dictionary:
	return RANKS[rank()]


func progress() -> float:
	var r := rank()
	var lo: float = RANKS[r]["at"]
	var hi: float = RANKS[r + 1]["at"] if r + 1 < RANKS.size() else MAX_POINTS
	return clampf((points - lo) / (hi - lo), 0.0, 1.0)


func xp_mult() -> float:
	return 1.0 + 0.25 * rank()


func add(amount: float, label: String) -> void:
	if not RunState.running:
		return
	score += int(amount * (1 + rank()))
	points = min(MAX_POINTS, points + amount)
	feed.push_front([label, 0.0])
	if feed.size() > 6:
		feed.pop_back()
	_check()


func hurt() -> void:
	points *= 0.45
	feed.push_front(["- HIT TAKEN", 0.0])
	_check()


func _check() -> void:
	var r := rank()
	if r != _rank:
		rank_changed.emit(r, r > _rank)
		_rank = r
		best_rank = max(best_rank, r)


func _process(delta: float) -> void:
	if not RunState.running:
		return
	points = max(0.0, points - (8.0 + 9.0 * rank()) * delta)
	for f in feed:
		f[1] += delta
	while not feed.is_empty() and feed.back()[1] > 2.5:
		feed.pop_back()
	_check()
