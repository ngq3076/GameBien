class_name RunState
extends RefCounted
## Trạng thái một ván. Đây cũng là thứ sẽ được lưu, nên chỉ chứa số, chữ, mảng và từ điển.

var season: int = 0
## Các nhóm của người chơi. Mỗi nhóm: at (đang ở đâu), size (còn mấy con, 0 là mất cả nhóm),
## food (đã ăn bao nhiêu mà chưa tách), safe_at (chỗ yên gần nhất), home (đã vào tổ),
## kin (phái, rỗng là chưa có), tired (còn mấy mùa nữa mới dùng lại được chiêu), used (đã dùng chiêu mấy lần),
## body (thân, rỗng là còn là vi khuẩn), lived (đã sống mấy mùa ở nhà của từng thân),
## swims (đã bơi liền mấy mùa), in_blood (đã mấy mùa đứng giữa máu), still (đã nằm yên liền mấy mùa),
## lurk (đã nằm rình liền mấy mùa ở cát hoặc hang), near (đã mấy mùa ở sát bầy săn), done (những phái đã làm xong việc),
## aim (phái người chơi chọn nhắm tới, rỗng là chưa chọn),
## leader (tên đầu đàn, rỗng là không có), heir (còn mấy mùa nữa thì con kế thừa lên, 0 là không đợi).
var groups: Array[Dictionary] = [new_group("", 1)]
## Lượt đầu chỉ có một nhóm. Bốn tên dưới là lối gọi tắt tới nhóm đó.
var group_at: String:
	get: return groups[0].at
	set(value): groups[0].at = value
var group_size: int:
	get: return groups[0].size
	set(value): groups[0].size = value
var food: int:
	get: return groups[0].food
	set(value): groups[0].food = value
var safe_at: String:
	get: return groups[0].safe_at
	set(value): groups[0].safe_at = value
## Điểm Giáp còn lại: mỗi điểm đỡ trọn một lần bị cắn.
var armor: int = 0
## Điểm Lý trí còn lại: mỗi điểm lùi lại được một mùa.
var recall: int = 0
## Tên đã đặt trong vòng này, theo thứ tự, để không lặp. Hạt giống quyết định tên nào ra trước.
var named: Array[String] = []
var name_seed: int = 0
## Đầu đàn đã chết: name, group, at, season. Để sau này biển nhớ.
var fallen: Array[Dictionary] = []
## Mồi còn trong từng ô, và mùa mà ô đó bị ăn lần cuối.
var prey: Dictionary[String, int] = {}
var eaten_season: Dictionary[String, int] = {}
## Vết Máu theo ô. Ô không có trong từ điển là ô sạch.
var blood: Dictionary[String, int] = {}
## Vết Độc theo ô, do Hoa Nọc gieo.
var venom: Dictionary[String, int] = {}
## Những ô đang bị Mai Đá bịt trong mùa vừa rồi.
var sealed: Array[String] = []
## Những ô Hàm Cát giăng bẫy trong mùa vừa rồi.
var traps: Array[String] = []
## Mỗi bầy: id, kind, home, at, size, mood (guard, follow, search, return, fed, held), patience, rest.
var hunters: Array[Dictionary] = []
## Con cá bị thương đang trôi qua: id, step. Rỗng là không có.
var fish: Dictionary = {}
var seen: Dictionary[String, int] = {}
var reached_nest: bool = false
## Không còn nhóm nào sống để đi tiếp.
var lost: bool = false



static func new_group(at: String, size: int) -> Dictionary:
	return {"at": at, "size": size, "food": 0, "safe_at": at, "home": false, "leader": "", "heir": 0,
		"body": "", "lived": {}, "kin": "", "tired": 0, "used": 0, "swims": 0, "in_blood": 0, "still": 0,
		"lurk": 0, "near": 0, "done": [], "aim": ""}


func copy() -> RunState:
	var other := RunState.new()
	other.season = season
	other.groups = groups.duplicate(true)
	other.armor = armor
	other.recall = recall
	other.named = named.duplicate()
	other.name_seed = name_seed
	other.fallen = fallen.duplicate(true)
	other.prey = prey.duplicate()
	other.eaten_season = eaten_season.duplicate()
	other.blood = blood.duplicate()
	other.venom = venom.duplicate()
	other.sealed = sealed.duplicate()
	other.traps = traps.duplicate()
	other.hunters = hunters.duplicate(true)
	other.fish = fish.duplicate(true)
	other.seen = seen.duplicate()
	other.reached_nest = reached_nest
	other.lost = lost
	return other


func hunter_in(area: String) -> Dictionary:
	for hunter in hunters:
		if hunter.at == area:
			return hunter
	return {}


## Nhóm còn sống và chưa vào tổ, tức là còn phải lo.
func active(index: int) -> bool:
	return groups[index].size > 0 and not groups[index].home


## Nhóm đang đứng ở ô này, -1 là không có.
func group_in(area: String) -> int:
	for i in groups.size():
		if active(i) and groups[i].at == area:
			return i
	return -1


func total() -> int:
	return groups.reduce(func(sum: int, group: Dictionary) -> int: return sum + int(group.size), 0)
