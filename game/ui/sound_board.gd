class_name SoundBoard
extends Node
## Phát tiếng động và các lớp vòng. Lớp vòng chạy suốt ván, chỉ lên xuống âm lượng.
## Câu nhạc của từng phái do Music lo.

const LOOPS: Array[String] = ["deep", "sky", "danger", "music/hunt", "music/war_low", "music/war_high"]
const MUSIC_BUS := &"Nhac"
const SOUND_BUS := &"TiengDong"
## Mức tắt, nhỏ, vừa, to.
const VOLUMES: Array[float] = [0.0, 0.3, 0.6, 1.0]
const SHORT: Array[String] = ["eat_1", "eat_2", "eat_3", "split", "move", "wait", "current", "blood", "scent",
	"bite", "refuse", "hover", "nest", "giant", "reborn", "page"]

var music := Music.new()
var _loops: Dictionary[String, AudioStreamPlayer] = {}
var _goal: Dictionary[String, float] = {}
var _sounds: Dictionary[String, AudioStream] = {}
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	for bus: String in [MUSIC_BUS, SOUND_BUS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Chừa chỗ cho lúc nhiều tiếng dồn vào nhau, khỏi vỡ tiếng
	AudioServer.set_bus_volume_linear(0, 0.6)
	add_child(music)
	for name_ in LOOPS:
		var stream: AudioStreamOggVorbis = load("res://art/sound/%s.ogg" % name_)
		stream.loop = true
		var player := AudioStreamPlayer.new()
		player.stream = stream
		player.volume_linear = 0.0
		# Nhịp tim báo nguy nằm bên tiếng động, để tắt nhạc vẫn nghe được
		player.bus = SOUND_BUS if name_ == "danger" else MUSIC_BUS
		add_child(player)
		_loops[name_] = player
		_goal[name_] = 0.0
	for name_ in SHORT:
		_sounds[name_] = load("res://art/sound/%s.ogg" % name_)
	for i in 10:
		var player := AudioStreamPlayer.new()
		player.bus = SOUND_BUS
		add_child(player)
		_voices.append(player)


func set_levels(music_level: int, sound_level: int) -> void:
	for one: Array in [[MUSIC_BUS, music_level], [SOUND_BUS, sound_level]]:
		var bus := AudioServer.get_bus_index(one[0])
		AudioServer.set_bus_mute(bus, one[1] == 0)
		if one[1] > 0:
			AudioServer.set_bus_volume_linear(bus, VOLUMES[one[1]])


## Bật các lớp vòng. Gọi sau cú bấm đầu tiên, vì trình duyệt không cho phát tiếng trước lúc đó.
func wake() -> void:
	for player: AudioStreamPlayer in _loops.values():
		start(player)
	music.awake = true


func play(name_: String, volume: float = 1.0, pitch: float = 1.0) -> void:
	var player := _voices[_next]
	_next = (_next + 1) % _voices.size()
	player.stream = _sounds[name_]
	player.volume_linear = volume
	player.pitch_scale = pitch
	start(player)


## Máy không có loa, như lúc máy tự kiểm, thì khỏi phát. Luồng tiếng riêng của Godot 4.8 thỉnh thoảng sập
## khi tiếng đổi dồn dập (L-010). Bản web trộn tiếng ngay trong luồng chính nên không dính.
static func start(player: AudioStreamPlayer) -> void:
	if DisplayServer.get_name() != "headless":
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
