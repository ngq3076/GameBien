class_name RunState
extends RefCounted
## Trạng thái một ván. Đây cũng là thứ sẽ được lưu, nên chỉ chứa số, chữ, mảng và từ điển.

var season: int = 0
## Nhóm của người chơi: đang ở đâu, còn mấy con, đã ăn bao nhiêu mà chưa tách.
var group_at: String = ""
var group_size: int = 1
var food: int = 0
var safe_at: String = ""
## Mồi còn trong từng ô, và mùa mà ô đó bị ăn lần cuối.
var prey: Dictionary[String, int] = {}
var eaten_season: Dictionary[String, int] = {}
## Vết Máu theo ô. Ô không có trong từ điển là ô sạch.
var blood: Dictionary[String, int] = {}
## Mỗi bầy: id, kind, home, at, size, mood (guard, follow, search, return, fed), patience, rest.
var hunters: Array[Dictionary] = []
## Con cá bị thương đang trôi qua: id, step. Rỗng là không có.
var fish: Dictionary = {}
var seen: Dictionary[String, int] = {}
var reached_nest: bool = false


func copy() -> RunState:
	var other := RunState.new()
	other.season = season
	other.group_at = group_at
	other.group_size = group_size
	other.food = food
	other.safe_at = safe_at
	other.prey = prey.duplicate()
	other.eaten_season = eaten_season.duplicate()
	other.blood = blood.duplicate()
	other.hunters = hunters.duplicate(true)
	other.fish = fish.duplicate(true)
	other.seen = seen.duplicate()
	other.reached_nest = reached_nest
	return other


func hunter_in(area: String) -> Dictionary:
	for hunter in hunters:
		if hunter.at == area:
			return hunter
	return {}
