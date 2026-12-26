class_name Looks
## Các mức đồ họa, từ nhẹ nhất tới đẹp nhất. Mức nào cũng phải giữ đủ thứ cần để tính đường:
## loại đất, hướng nước, viền ô, máu, mồi. Mức thấp chỉ được bớt phần đẹp (docs/features/do-hoa/design.md).

## Thứ tự số là thứ tự đã lưu trong máy người chơi từ bản cũ, đừng xếp lại.
enum {AUTO, HIGH, MIDDLE, LIGHT, TINY, ULTRA, CUSTOM}
## Thứ tự hiện ra khi bấm.
const ORDER: Array[int] = [AUTO, ULTRA, HIGH, MIDDLE, LIGHT, TINY, CUSTOM]
const NAMES: Dictionary[int, String] = {AUTO: "auto", ULTRA: "ultra", HIGH: "high", MIDDLE: "middle", LIGHT: "light", TINY: "tiny", CUSTOM: "custom"}

## sharp: độ nét của biển so với màn hình. floor: nền 0 vẽ sẵn một lần, 1 vẽ sống, 2 có khối và bóng.
## water: nước 0 trong, 1 có bụi và nắng, 2 thêm sương sâu và bụi gần. glow: quầng sáng 0 không, 1 có, 2 lan rộng và rìa khung nhòe theo độ sâu.
const TABLE: Dictionary[int, Dictionary] = {
	TINY: {"sharp": 0.45, "floor": 0, "water": 0, "glow": 0},
	LIGHT: {"sharp": 0.6, "floor": 0, "water": 1, "glow": 0},
	MIDDLE: {"sharp": 0.75, "floor": 1, "water": 1, "glow": 1},
	HIGH: {"sharp": 1.0, "floor": 1, "water": 1, "glow": 1},
	ULTRA: {"sharp": 1.25, "floor": 2, "water": 2, "glow": 2},
}
## Những thứ chỉnh riêng được và số nấc của từng thứ.
const PARTS: Dictionary[String, int] = {"sharp": 5, "floor": 3, "water": 3, "glow": 3, "rate": 2}
const SHARPS: Array[float] = [0.45, 0.6, 0.75, 1.0, 1.25]
## Màn hình nét hơn mức này thì mắt khó thấy khác, mà máy phải vẽ gấp bội. Mức cao nhất thì cho nét hơn.
const TALLEST: Array[float] = [1080.0, 1080.0, 1440.0]


## Biển được vẽ cao bao nhiêu điểm trên một màn hình cao chừng này.
static func rows(look: Dictionary, sharp: float, screen: float) -> float:
	var most := TALLEST[look.floor]
	return minf(screen * sharp, most) if sharp > 1.0 else minf(screen, most) * sharp


## Các nấc gần nhất với một mức có sẵn, để bắt đầu chỉnh tay từ đúng hình đang thấy.
static func parts_of(look: Dictionary) -> Dictionary:
	var parts := look.duplicate()
	parts.sharp = 0
	for i in SHARPS.size():
		if SHARPS[i] <= float(look.sharp) + 0.01:
			parts.sharp = i
	parts.rate = 0
	return parts


static func custom(parts: Dictionary) -> Dictionary:
	var look := parts.duplicate()
	look.sharp = SHARPS[parts.sharp]
	return look


## Đoán nấc bắt đầu của Pace.LADDER từ tên card, để máy yếu khỏi giật mấy giây đầu. Đoán sai thì Pace đo rồi sửa.
static func guess(card: String) -> int:
	var name_ := card.to_lower()
	for software: String in ["swiftshader", "llvmpipe", "basic render", "software"]:
		if software in name_:
			return 4
	var old := RegEx.create_from_string("gma |hd graphics( family)?( [2-4]000)?($|[^ 0-9a-z]| \\(| direct)|hd graphics [2-5][0-9]{3}|mali-[4t]|adreno[^0-9]*[2-4][0-9]{2}\\b|powervr sgx|geforce [2-9][0-9]{2}(m|mx)?\\b|geforce gt[ s]|radeon hd|radeon\\(tm\\) r[2-5]")
	if old.search(name_) != null:
		return 3
	for thin: String in ["intel", "mali", "adreno", "powervr"]:
		if thin in name_:
			return 1
	return 0
