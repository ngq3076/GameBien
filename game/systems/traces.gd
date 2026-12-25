class_name Traces
extends RefCounted
## Vết trong nước: để lại, trôi theo dòng, nhạt dần.

var rules: Dictionary


func _init() -> void:
	rules = DataFiles.read("traces")


func leave(state: RunState, area: String, amount: int) -> void:
	state.blood[area] = mini(state.blood.get(area, 0) + amount, int(rules.cap))


func poison(state: RunState, area: String, amount: int) -> void:
	state.venom[area] = mini(state.venom.get(area, 0) + amount, int(rules.cap))


## Cuối mùa cả vết xuôi một ô rồi nhạt đi. Trả về danh sách chỗ nào trôi tới chỗ nào.
func drift(state: RunState, board: Board) -> Array[Dictionary]:
	return _flow(state, board, state.blood, rules.blood)


## Nọc trôi y như máu.
func drift_venom(state: RunState, board: Board) -> Array[Dictionary]:
	return _flow(state, board, state.venom, rules.venom)


## Dời cả một loại vết, sửa ngay trên trace.
func _flow(state: RunState, board: Board, trace: Dictionary[String, int], pace: Dictionary) -> Array[Dictionary]:
	var moves: Array[Dictionary] = []
	var after: Dictionary[String, int] = {}
	for from: String in trace:
		var level: int = trace[from]
		var to := from
		for i in int(pace.steps):
			if to != "":
				to = board.flows_to(to)
		# Khe đang bị bịt thì nước không ra không vào được, máu dồn lại chỗ cũ
		if from in state.sealed or to in state.sealed:
			to = from
		var left := level - int(pace.fade)
		moves.append({"from": from, "to": to, "level": level, "left": maxi(left, 0)})
		if to != "" and left > 0:
			after[to] = maxi(after.get(to, 0), left)
	trace.clear()
	trace.merge(after)
	return moves
