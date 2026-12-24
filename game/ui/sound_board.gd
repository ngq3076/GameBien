class_name SoundBoard
extends Node
## Phát tiếng. Ba lớp vòng (nước, nắng, nguy) chạy suốt ván, chỉ lên xuống âm lượng.

const LOOPS: Array[String] = ["deep", "sky", "danger"]
const SHORT: Array[String] = ["eat_1", "eat_2", "eat_3", "split", "move", "wait", "current", "blood", "scent",
	"bite", "refuse", "hover", "nest", "giant", "reborn", "page"]

var muted: bool = false:
	set(value):
		muted = value
		AudioServer.set_bus_mute(0, value)

var _loops: Dictionary[String, AudioStreamPlayer] = {}
var _goal: Dictionary[String, float] = {}
var _sounds: Dictionary[String, AudioStream] = {}
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	for name_ in LOOPS:
		var stream: AudioStreamOggVorbis = load("res://art/sound/%s.ogg" % name_)
		stream.loop = true
		var player := AudioStreamPlayer.new()
		player.stream = stream
		player.volume_linear = 0.0
		add_child(player)
		_loops[name_] = player
		_goal[name_] = 0.0
	for name_ in SHORT:
		_sounds[name_] = load("res://art/sound/%s.ogg" % name_)
	for i in 10:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_voices.append(player)


## Bật ba lớp vòng. Gọi sau cú bấm đầu tiên, vì trình duyệt không cho phát tiếng trước lúc đó.
func wake() -> void:
	for player: AudioStreamPlayer in _loops.values():
		player.play()


func play(name_: String, volume: float = 1.0, pitch: float = 1.0) -> void:
	var player := _voices[_next]
	_next = (_next + 1) % _voices.size()
	player.stream = _sounds[name_]
	player.volume_linear = volume
	player.pitch_scale = pitch
	player.play()


func layer(name_: String, volume: float) -> void:
	_goal[name_] = volume


func _process(delta: float) -> void:
	for name_ in _loops:
		var player := _loops[name_]
		player.volume_linear = lerpf(player.volume_linear, _goal[name_], 1.0 - exp(-1.1 * delta))


## Dừng hết trước khi thoát, nếu không Godot báo tài nguyên còn bị giữ.
func _exit_tree() -> void:
	for player: AudioStreamPlayer in _loops.values() + _voices:
		player.stop()
		player.stream = null
