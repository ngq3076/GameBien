class_name Music
extends Node
## Câu nhạc của từng phái. Không chạy vòng: mỗi lúc chọn một câu trong sáu câu, chừa khoảng lặng,
## không bao giờ lặp lại ba câu vừa nghe. Nhờ vậy nghe lâu không thành một vòng quen tai.

const DIR := "res://art/sound/music/%s.ogg"
const NOBODY := "cell"
const REMEMBER := 3

## Những phái đang được nghe, luân phiên nhau. Tên rỗng là đàn chưa lên phái. Mảng rỗng là im.
var voices: Array[String] = []
## Bầy săn càng gần thì câu nhạc càng lùi xuống, nhường chỗ cho tiếng cọ.
var tense: float = 0.0
## Trình duyệt chỉ cho phát tiếng sau cú bấm đầu tiên.
var awake: bool = false
var rules: Dictionary = {}

var _players: Array[AudioStreamPlayer] = []
var _now: AudioStreamPlayer
var _singing: String = ""
var _wait: float = 1.5
var _far_wait: float = 20.0
var _changed: float = 0.0
var _turn: int = 0
var _sung: int = 0
var _heard: Dictionary[String, Array] = {}
var _dice := RandomNumberGenerator.new()


func _init() -> void:
	rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/music.json"))
	_dice.randomize()


func _ready() -> void:
	# Hai câu gối đuôi nhau, một tiếng gọi, một tiếng vọng xa
	for i in 4:
		var player := AudioStreamPlayer.new()
		player.bus = SoundBoard.MUSIC_BUS if i < 2 or i == 3 else SoundBoard.SOUND_BUS
		add_child(player)
		_players.append(player)
	_now = _players[0]


func _process(delta: float) -> void:
	if not awake:
		return
	# Bấm nhanh để tua thì nhạc vẫn đi đúng nhịp của nó
	step(delta / maxf(Engine.time_scale, 0.01))


func step(delta: float) -> void:
	_far_wait -= delta
	if _far_wait <= 0.0:
		_far_wait = _between(rules.far.every)
		_sing(_players[3], "far_%d" % choose("far", int(rules.far.count)), rules.far.volume)
	# Đổi nhóm liên tục thì chưa vội đổi nhạc, đợi người chơi dừng lại ở một nhóm
	_changed = 0.0 if _singing == "" or _named(voices).has(_singing) else _changed + delta
	if _changed > float(rules.settle):
		_singing = ""
		_wait = 0.4
	var loud := float(rules.volume) * (1.0 - 0.8 * tense)
	for player in [_players[0], _players[1]] as Array[AudioStreamPlayer]:
		var goal := loud if player == _now and _singing != "" else 0.0
		player.volume_linear = lerpf(player.volume_linear, goal, 1.0 - exp(-2.2 * delta))
	_wait -= delta
	if _wait <= 0.0 and not voices.is_empty():
		_next(loud)


func _next(loud: float) -> void:
	var names := _named(voices)
	_turn += 1
	_singing = names[_turn % names.size()]
	_now = _players[1] if _now == _players[0] else _players[0]
	_sing(_now, "%s_%d" % [_singing, choose(_singing, int(rules.phrases))], loud)
	_sung += 1
	var rest: bool = _sung % int(rules.breath.after) == 0
	_wait = _now.stream.get_length() + _between(rules.breath.rest if rest else rules.gap)


## Câu nào hát tiếp, tính từ 1. Bỏ qua ba câu vừa nghe của đúng phái đó.
func choose(name_: String, count: int) -> int:
	var heard: Array = _heard.get_or_add(name_, [])
	var left := range(1, count + 1).filter(func(one: int) -> bool: return not one in heard)
	var picked: int = left[_dice.randi_range(0, left.size() - 1)]
	heard.append(picked)
	if heard.size() > mini(REMEMBER, count - 1):
		heard.pop_front()
	return picked


## Tiếng gọi của một phái lúc ra chiêu. Nằm bên tiếng động, để tắt nhạc vẫn biết ai vừa ra chiêu.
func call_kin(kin: String, volume: float = 1.0) -> void:
	if awake and kin != "":
		_sing(_players[2], "%s_call_%d" % [kin, choose(kin + "_call", int(rules.calls))], volume)


func _named(all: Array[String]) -> Array:
	return all.map(func(one: String) -> String: return NOBODY if one == "" else one)


func _between(range_: Array) -> float:
	return _dice.randf_range(range_[0], range_[1])


func _sing(player: AudioStreamPlayer, name_: String, volume: float) -> void:
	player.stream = load(DIR % name_)
	player.volume_linear = volume
	SoundBoard.start(player)


func _exit_tree() -> void:
	for player in _players:
		player.stop()
		player.stream = null
