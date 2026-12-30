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
	"powerup": preload("res://assets/sfx/powerup.wav"),
	"block": preload("res://assets/sfx/block.wav"),
	"tick": preload("res://assets/sfx/tick.wav"),
	"ding": preload("res://assets/sfx/ding.wav"),
	"jackpot": preload("res://assets/sfx/jackpot.wav"),
}

const MUSIC := preload("res://assets/music/placeholder_loop_128bpm.wav")
const BPM := 128.0

var _players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var _last_beat := -1
var _loops := 0
var _last_pos := 0.0
var _start_usec := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 20:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	var stream: AudioStreamWAV = MUSIC
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	music = AudioStreamPlayer.new()
	music.stream = stream
	music.volume_db = -6.0
	add_child(music)


func play_music() -> void:
	_last_beat = -1
	_loops = 0
	_last_pos = 0.0
	_start_usec = Time.get_ticks_usec()
	music.volume_db = -6.0
	music.play()


func stop_music() -> void:
	music.stop()


## Quieter music while a menu is open.
func duck(on: bool) -> void:
	music.volume_db = -16.0 if on else -6.0


## Song position in seconds, counting loops, corrected for audio latency.
func song_time() -> float:
	if not music.playing:
		return -1.0
	if music.get_playback_position() <= 0.0:
		# no audio device (e.g. headless tests): fall back to the wall clock
		return (Time.get_ticks_usec() - _start_usec) / 1000000.0
	var pos := music.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	if pos + 1.0 < _last_pos:
		_loops += 1
	_last_pos = pos
	return pos + _loops * music.stream.get_length()


func _process(_delta: float) -> void:
	var t := song_time()
	if t < 0.0:
		return
	var b := int(floor(t * BPM / 60.0))
	if b != _last_beat:
		_last_beat = b
		Events.beat.emit(b)


func play(sound: String, volume_db := 0.0, pitch_spread := 0.08, pitch := 1.0) -> void:
	var stream: AudioStream = SOUNDS.get(sound)
	if stream == null:
		return
	for p in _players:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume_db
			p.pitch_scale = pitch * randf_range(1.0 - pitch_spread, 1.0 + pitch_spread)
			p.play()
			return
