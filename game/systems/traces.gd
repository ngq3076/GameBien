class_name Traces
extends RefCounted
## Vết trong nước: để lại, trôi theo dòng, nhạt dần.

var rules: Dictionary


func _init() -> void:
	rules = DataFiles.read("traces")


func leave(state: RunState, area: String, amount: int) -> void:
	state.blood[area] = mini(state.blood.get(area, 0) + amount, int(rules.cap))


## Cuối mùa cả vết xuôi một ô rồi nhạt đi. Trả về danh sách chỗ nào trôi tới chỗ nào.
func drift(state: RunState, board: Board) -> Array[Dictionary]:
	var moves: Array[Dictionary] = []
	var after: Dictionary[String, int] = {}
	for from: String in state.blood:
		var level: int = state.blood[from]
		var to := from
		for i in int(rules.blood.steps):
			if to != "":
				to = board.flows_to(to)
		# Khe đang bị bịt thì nước không ra không vào được, máu dồn lại chỗ cũ
		if from in state.sealed or to in state.sealed:
			to = from
		var left := level - int(rules.blood.fade)
		moves.append({"from": from, "to": to, "level": level, "left": maxi(left, 0)})
		if to != "" and left > 0:
			after[to] = maxi(after.get(to, 0), left)
	state.blood = after
	return moves
