extends Node
## Plays short sound effects from a small pool of players.

const SOUNDS := {
	"shoot": preload("res://assets/sfx/shoot.wav"),
	"hit": preload("res://assets/sfx/hit.wav"),
	"kill": preload("res://assets/sfx/kill.wav"),
	"smash": preload("res://assets/sfx/smash.wav"),
	"parry": preload("res://assets/sfx/parry.wav"),
	"launch": preload("res://assets/sfx/launch.wav"),
	"hurt": preload("res://assets/sfx/hurt.wav"),
	"pickup": preload("res://assets/sfx/pickup.wav"),
	"levelup": preload("res://assets/sfx/levelup.wav"),
	"rankup": preload("res://assets/sfx/rankup.wav"),
	"close": preload("res://assets/sfx/close.wav"),
	"death": preload("res://assets/sfx/death.wav"),
	"start": preload("res://assets/sfx/start.wav"),
}

var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 20:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(sound: String, volume_db := 0.0, pitch_spread := 0.08) -> void:
	var stream: AudioStream = SOUNDS.get(sound)
	if stream == null:
		return
	for p in _players:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume_db
			p.pitch_scale = randf_range(1.0 - pitch_spread, 1.0 + pitch_spread)
			p.play()
			return
