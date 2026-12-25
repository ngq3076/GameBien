extends TestCase
## Phao và khung chữ: chỗ người chơi cần bấm không bao giờ được khuất mà không có gì chỉ tới.

const VIEW := Vector2(1280.0, 720.0)
const CAPTION := Rect2(244.0, 607.0, 792.0, 87.0)


func test_a_buoy_when_out_of_sight() -> bool:
	var walls: Array[Rect2] = [CAPTION]
	ok(Hud.needs_buoy(Vector2(1300.0, 300.0), false, VIEW, walls), "ở ngoài màn hình thì có phao")
	ok(not Hud.needs_buoy(Vector2(600.0, 300.0), true, VIEW, walls), "nhìn thấy rồi thì khỏi phao")
	return true


## Người máy mới chơi gặp ở chuyến Vòm: mũi tên chỉ đúng Thềm Rêu mà chỗ đó nằm dưới khung chữ.
func test_a_buoy_when_the_caption_covers_it() -> bool:
	var walls: Array[Rect2] = [CAPTION]
	ok(Hud.needs_buoy(Vector2(371.0, 646.0), true, VIEW, walls), "chỗ đang mời bấm bị khung chữ che thì có phao")
	ok(not Hud.needs_buoy(Vector2(371.0, 646.0), false, VIEW, walls), "thứ không cần bấm thì để yên")
	return true


## Hàng nút tự báo rộng 0 khi chưa nằm trong cây cảnh, nên cộng từng nút đang hiện.
func _row_width(panel: BattlePanel) -> float:
	var shown := panel._row.get_children().filter(func(one: Button) -> bool: return one.visible)
	var gap := float(panel._row.get_theme_constant("separation"))
	return shown.reduce(func(sum: float, one: Button) -> float: return sum + one.get_combined_minimum_size().x + gap, -gap)


## Tên con đầu đàn dài nhất trong sổ tên vẫn phải đủ chỗ: từng có lúc nút đầu và nút Gợi ý bị cắt ở hai mép.
func test_the_battle_buttons_fit() -> bool:
	var names: Dictionary = DataFiles.read("names")
	var panel := BattlePanel.new()
	# Bài thử chạy trước khi cây cảnh sống dậy, nên phải tự gọi dựng nút
	panel._ready()
	panel.fighting = true
	panel.can_ask = true
	for list: Variant in names.values():
		for who: String in list if list is Array else [] as Array:
			for order in BattlePanel.CALLED:
				panel.callers[order] = who
			for note: String in ["leader_skill_note", "leader_skill_wait", "leader_skill_on"]:
				panel.show_orders(BattlePanel.ORDERS.duplicate(), {Battle.LEADER_SKILL: Words.of("battle", note)}, true)
				var wide := _row_width(panel)
				ok(wide > 900.0 and wide <= 1240.0, "tên %s, chữ dưới Dốc sức là %s: hàng nút rộng %d" % [who, note, wide])
	panel.free()
	return true
