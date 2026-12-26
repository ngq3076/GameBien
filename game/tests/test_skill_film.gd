extends TestCase
## Cảnh mẫu của chiêu: ba khung là ba bước, khung nào cũng có mình, có Bầy Mút và có câu, từ lúc mở tới lúc đóng.

## Chỗ hẹp nhất trong game có tờ mô tả, và chỗ rộng nhất.
const NARROW := Vector2(420.0, 126.0)
const WIDE := Vector2(520.0, 142.0)


func _film(kin: String, wide: Vector2) -> SkillFilm:
	var film := SkillFilm.new()
	film.setup(kin, wide)
	return film


func _all(under: Node, kind: Variant) -> Array[Node]:
	var found: Array[Node] = []
	for one in under.find_children("*", "", true, false):
		if is_instance_of(one, kind) and not one.is_queued_for_deletion():
			found.append(one)
	return found


func _lines(film: SkillFilm) -> Array[String]:
	var lines: Array[String] = []
	for one: Label in _all(film, Label):
		if one.text.left(2) in ["1.", "2.", "3."]:
			lines.append(one.text)
	return lines


## Sinh vật có nằm trong khung của nó không: tâm phải ở trong, cách mép một chút.
func _inside(one: Node2D, center: Vector2) -> bool:
	var pane := one.get_parent().get_parent() as Control
	return pane != null and Rect2(Vector2.ZERO, pane.size).grow(-8.0).has_point((one.get_parent() as Node2D).transform * (one.transform * center))


func test_every_step_shows_who_is_there() -> bool:
	for kin: String in Forms.all():
		var film := _film(kin, WIDE)
		var flocks := _all(film, CellGroupView)
		var packs := _all(film, LeechPackView)
		equal(flocks.size(), 3, "%s: số khung có đàn mình" % kin)
		equal(packs.size(), 3, "%s: số khung có Bầy Mút" % kin)
		equal(_lines(film).size(), 3, "%s: số câu cùng hiện" % kin)
		for i in flocks.size():
			ok(_inside(flocks[i], (flocks[i] as CellGroupView).center), "%s: đàn mình ở khung %d nằm trong khung" % [kin, i + 1])
		for i in packs.size():
			ok(_inside(packs[i], (packs[i] as LeechPackView).center), "%s: Bầy Mút ở khung %d nằm trong khung" % [kin, i + 1])
		film.free()
	return true


## Mười giây sau vẫn là chừng ấy con, đúng chỗ cũ, đúng câu cũ: không có gì hiện ra rồi biến mất.
func test_nothing_comes_and_goes() -> bool:
	for kin: String in Forms.all():
		var film := _film(kin, WIDE)
		var before := _lines(film)
		var there: Array[Node] = _all(film, CellGroupView) + _all(film, LeechPackView)
		var places: Array = there.map(func(one: Node) -> Vector2: return one.get("center"))
		for i in 200:
			film.propagate_call("_process", [0.05])
		equal(_lines(film), before, "%s: ba câu sau mười giây" % kin)
		equal(_all(film, CellGroupView) + _all(film, LeechPackView), there, "%s: sinh vật sau mười giây" % kin)
		equal(there.map(func(one: Node) -> Vector2: return one.get("center")), places, "%s: chỗ nằm sau mười giây" % kin)
		film.free()
	return true


## Câu dưới khung chỉ được hai dòng, dài hơn là đẩy nút ra khỏi màn hình.
func test_the_lines_are_short() -> bool:
	for kin: String in Forms.all():
		var film := _film(kin, NARROW)
		for one: Label in _all(film, Label):
			if one.autowrap_mode != TextServer.AUTOWRAP_OFF:
				var font := one.get_theme_font("font")
				var big := one.get_theme_font_size("font_size")
				var tall := font.get_multiline_string_size(one.text, HORIZONTAL_ALIGNMENT_CENTER, one.custom_minimum_size.x, big).y
				near(tall / font.get_height(big), 1.5, 0.6, "%s: số dòng của câu \"%s\"" % [kin, one.text])
		film.free()
	return true
