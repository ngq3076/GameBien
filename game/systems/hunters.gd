class_name Hunters
extends RefCounted
## Kẻ săn đói đi theo vết. Nó không thấy người chơi, nó chỉ ngửi thấy máu. Tổ thì kín: nó không vào, và máu đổ
## trong đó nó cũng không ngửi thấy.

## Ngủ tới hết đoạn này, hoặc tới khi bị đánh thức.
const FOREVER := 99

var kinds: Dictionary


func _init() -> void:
	kinds = DataFiles.read("creatures")


## rest là đầu chuyến bầy còn ngủ mấy mùa. FOREVER thì có phái mới ra đời mới tỉnh (xem rouse).
## Bầy có awake và nap thì từ đó ngủ thức theo nhịp: thức awake mùa mà không ngửi thấy gì thì ngủ lại nap mùa. up là đã thức mấy mùa.
func create(entry: Dictionary, rest: int = 0) -> Dictionary:
	return {"id": entry.id, "kind": entry.kind, "home": entry.home, "at": entry.home,
		"size": int(entry.size), "mood": "fed" if rest > 0 else "guard", "patience": 0, "rest": rest,
		"awake": int(entry.get("awake", 0)), "nap": int(entry.get("nap", 0)), "up": 0}


## Đánh thức mọi bầy còn ngủ. Trả về tên những bầy vừa tỉnh.
func rouse(state: RunState) -> Array[String]:
	var up: Array[String] = []
	for hunter in state.hunters:
		if hunter.mood == "fed":
			hunter.mood = "guard"
			hunter.rest = 0
			hunter.up = 0
			up.append(hunter.id)
	return up


## Bầy này lúc này có làm hại ai không. Đã no hay đang mắc bẫy thì đi ngang qua cũng không sao.
static func hungry(hunter: Dictionary) -> bool:
	return not hunter.is_empty() and not hunter.mood in ["fed", "held"]


## Bầy bơi trúng bẫy: không cắn được ai, nằm lại đó rest mùa.
func hold(hunter: Dictionary, rest: int) -> void:
	hunter.mood = "held"
	hunter.rest = rest


## Chỗ có máu đậm nhất trong tầm. Bằng nhau thì chọn chỗ gần hơn.
func scent(state: RunState, board: Board, hunter: Dictionary) -> String:
	var best := ""
	for area: String in state.blood:
		if board.is_locked(area) or area == board.data.nest:
			continue
		var far := board.distance(hunter.at, area)
		if far > int(kinds[hunter.kind].range):
			continue
		if best == "" or state.blood[area] > state.blood[best] \
				or (state.blood[area] == state.blood[best] and far < board.distance(hunter.at, best)):
			best = area
	return best


## Một mùa của một bầy. Trả về đường nó đã đi, rỗng là nằm yên.
func act(state: RunState, board: Board, hunter: Dictionary) -> Array[String]:
	if not hungry(hunter):
		hunter.rest -= 1
		if hunter.rest <= 0:
			hunter.mood = "return"
			hunter.up = 0
		return []
	hunter.up = int(hunter.get("up", 0)) + 1
	var target := scent(state, board, hunter)
	if target != "":
		hunter.mood = "follow"
		hunter.patience = int(kinds[hunter.kind].search)
		return _walk(state, board, hunter, target)
	if hunter.at == hunter.home:
		hunter.mood = "guard"
		if int(hunter.get("nap", 0)) > 0 and hunter.up >= int(hunter.awake):
			hunter.mood = "fed"
			hunter.rest = int(hunter.nap)
		return []
	if hunter.patience > 0:
		hunter.patience -= 1
		hunter.mood = "search"
		return []
	hunter.mood = "return"
	return _walk(state, board, hunter, hunter.home)


## Nọc đang ở đúng ô của bầy này, mà nó còn cựa quậy được. Choáng hay mắc bẫy thì đành nằm lại.
static func poisoned(state: RunState, hunter: Dictionary) -> bool:
	return hunter.mood != "held" and state.venom.get(hunter.at, 0) > 0


## Nọc từ ô source chạm tới bầy: run lên rồi chạy ngay hai ô, tránh phía nọc tới (D-097). Ngủ cũng bật dậy, đang lần theo
## máu cũng bỏ. Hết đường thì co rúm tại chỗ, lượt ngay sau đó không cắn được ai. source rỗng là nọc thả ngay trên đầu nó.
func scare(state: RunState, board: Board, hunter: Dictionary, source: String) -> Array[String]:
	var way := _escape(state, board, hunter, source)
	if way.is_empty():
		# Nọc trôi tới ở cuối mùa, nên phải co thêm một mùa thì người chơi mới kịp lợi dụng
		hold(hunter, 1 if source == "" else 2)
		return way
	hunter.at = way[way.size() - 1]
	hunter.mood = "search"
	hunter.rest = 0
	hunter.up = 0
	hunter.patience = int(kinds[hunter.kind].search)
	return way


## Đường chạy dài nhất, tối đa hai ô. Bằng nhau thì chọn chỗ nọc sắp tới không trôi vào, rồi chỗ xa nguồn nọc hơn.
func _escape(state: RunState, board: Board, hunter: Dictionary, source: String) -> Array[String]:
	var best: Array[String] = []
	var worth := -1
	for first: String in board.links(hunter.at):
		if first == source or not _open(state, board, hunter, first):
			continue
		var ways: Array = [[first]]
		for second: String in board.links(first):
			if second != hunter.at and second != source and _open(state, board, hunter, second):
				ways.append([first, second])
		for way: Array in ways:
			var last: String = way[way.size() - 1]
			var score := way.size() * 100 + (0 if last == board.flows_to(hunter.at) else 10) + (board.distance(source, last) if source != "" else 0)
			if score > worth:
				worth = score
				best.assign(way)
	return best


func _open(state: RunState, board: Board, hunter: Dictionary, step: String) -> bool:
	return not (board.is_locked(step) or step == board.data.nest or step in state.sealed or state.venom.get(step, 0) > 0 \
			or _taken(state, hunter, step) or state.group_in(step) >= 0)


func _walk(state: RunState, board: Board, hunter: Dictionary, target: String) -> Array[String]:
	var walked: Array[String] = []
	for step in board.path(hunter.at, target):
		if walked.size() >= int(kinds[hunter.kind].speed) or step == board.data.nest or _taken(state, hunter, step) or state.venom.get(step, 0) > 0:
			break
		if step in state.sealed:
			# Đâm đầu vào mai đá thì cả bầy choáng, nằm lại tại chỗ
			hold(hunter, int(kinds[hunter.kind].daze))
			break
		walked.append(step)
		hunter.at = step
		if state.group_in(step) >= 0:
			break
	return walked


func _taken(state: RunState, hunter: Dictionary, area: String) -> bool:
	var other := state.hunter_in(area)
	return not other.is_empty() and other.id != hunter.id
