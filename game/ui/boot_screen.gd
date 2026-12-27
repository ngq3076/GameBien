class_name BootScreen
extends CanvasLayer
## Màn vừa tải xong: nền trống, tên game, vài câu cho biết đây là game gì, và nút Khởi động.
##
## Chưa dạy gì ở đây. Đây cũng là chỗ duy nhất đổi được ngôn ngữ, vì chưa có ván nào đang chạy.

const TITLE := preload("res://art/fonts/Literata-Italic.ttf")
## Tên tiếng nào viết bằng chính tiếng đó, để ai lỡ chọn nhầm vẫn tìm được đường về.
const TONGUES: Dictionary[String, String] = {"vi": "Tiếng Việt", "en": "English"}
const WIDE := 790.0

var _menu := PauseMenu.new()
var _start: Button
var _lines: Array[Label] = []


func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color("02070b")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var title := Buttons.words(Words.of("boot", "title"), 84, Color(0.93, 0.97, 0.98), true)
	title.add_theme_font_override("font", TITLE)
	box.add_child(title)
	box.add_child(Buttons.words(Words.of("boot", "tagline"), 17, Color(Water.PALE, 0.75), true))
	box.add_child(_gap(16.0))
	for i in 3:
		var line := Buttons.words(Words.of("boot", "about_%d" % (i + 1)), 18, Color(0.76, 0.87, 0.89), true)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size.x = WIDE
		_lines.append(line)
		box.add_child(line)
	box.add_child(_gap(18.0))
	_start = Buttons.make_main(Words.of("boot", "start"))
	_start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start.pressed.connect(_leave)
	box.add_child(_start)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 10)
	box.add_child(foot)
	var settings := Buttons.make(Words.of("boot", "settings"), Vector2(150.0, 44.0), 16)
	settings.pressed.connect(_menu.toggle)
	foot.add_child(settings)
	foot.add_child(_gap(18.0))
	for tongue in TONGUES:
		foot.add_child(_tongue_button(tongue))
	_menu.only_settings = true
	_menu.changed.connect(_fit)
	_menu.closed.connect(_start.grab_focus)
	add_child(_menu)
	Buttons.shield(self)
	_start.grab_focus()


func _tongue_button(tongue: String) -> Button:
	var button := Buttons.make(TONGUES[tongue], Vector2(130.0, 44.0), 16)
	var here := tongue == Tongue.now()
	button.add_theme_color_override("font_color", Water.GOLD if here else Color(0.86, 0.95, 0.96, 0.72))
	if here:
		var skin: StyleBoxFlat = button.get_theme_stylebox("normal").duplicate()
		skin.border_color = Color(Water.GOLD, 0.65)
		skin.set_border_width_all(1)
		button.add_theme_stylebox_override("normal", skin)
	button.pressed.connect(func() -> void:
		if tongue == Tongue.now():
			return
		Tongue.choose(tongue)
		# Để trang web lần sau hiện lời chờ đúng tiếng
		if OS.has_feature("web"):
			JavaScriptBridge.eval("try { localStorage.setItem('the-abyss-lang', '%s') } catch (_) {}" % tongue)
		Passage.again(get_tree()))
	return button


func _gap(size: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(size, size)
	return gap


func _fit() -> void:
	for line in _lines:
		line.add_theme_font_size_override("font_size", 22 if _menu.big_text else 18)


## Màn sau dựng cả vùng biển nên mất một nhịp. Báo trước một câu, đợi nó hiện ra rồi mới đi.
func _leave() -> void:
	Buttons.lock(self)
	_start.text = Words.of("boot", "opening")
	await get_tree().process_frame
	await get_tree().process_frame
	Passage.go(get_tree(), "res://main.tscn")
