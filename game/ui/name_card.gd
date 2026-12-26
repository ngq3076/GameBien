class_name NameCard
extends CanvasLayer
## Đặt tên cho đầu đàn, đúng một lần, lúc nó vừa mọc thân. Gõ tên hoặc bấm một tên có sẵn.

signal named(name_: String)

const PICTURE := Vector2(400.0, 190.0)
const WARN := Color(1.0, 0.62, 0.52)

var field := LineEdit.new()
## Máy tự chơi thì sau chừng này giây tự lấy tên đầu tiên. 0 là đợi người chơi.
var stay: float = 0.0
var picture: Portrait
var _ideas: Array[String] = []
var _taken: Array[String] = []
var _go: Button
var _note := Buttons.words("", 15, TripPanel.DIM, true)
var _done: bool = false
var _age: float = 0.0


## taken là tên đầu đàn của các nhóm khác. Hai nhóm trùng tên thì lúc gọi chẳng biết là gọi ai.
func setup(of: Portrait, title: String, ideas: Array[String], taken: Array[String]) -> void:
	layer = 66
	picture = of
	picture.alive = true
	_ideas = ideas
	_taken = taken
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.60)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var card := PanelContainer.new()
	var skin := Buttons.sheet(Color(Water.GOLD, 0.70), 2)
	skin.bg_color.a = 0.94
	skin.set_content_margin_all(24)
	card.add_theme_stylebox_override("panel", skin)
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 13)
	card.add_child(box)
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(picture)
	box.add_child(Buttons.words(title, 29, Water.GOLD.lightened(0.2), true))
	box.add_child(Buttons.words(Words.of("naming", "line"), 18, TripPanel.BRIGHT, true))
	box.add_child(_entry())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.add_child(Buttons.words(Words.of("naming", "ideas"), 15, TripPanel.DIM))
	for idea in ideas:
		var chip := Buttons.make(idea, Vector2(0.0, 36.0), 17)
		chip.pressed.connect(take.bind(idea))
		row.add_child(chip)
	box.add_child(row)
	box.add_child(_note)
	_check()
	Buttons.shield(self)


func _entry() -> HBoxContainer:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 12)
	field.placeholder_text = Words.of("naming", "hint")
	field.max_length = Leaders.LONGEST
	field.custom_minimum_size = Vector2(320.0, 54.0)
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.caret_blink = true
	field.context_menu_enabled = false
	field.keep_editing_on_text_submit = true
	field.add_theme_font_override("font", Buttons.PLAIN)
	field.add_theme_font_size_override("font_size", 25)
	field.add_theme_color_override("font_color", TripPanel.BRIGHT)
	field.add_theme_color_override("caret_color", Water.GOLD)
	for state: String in ["normal", "focus"]:
		var skin := Buttons.sheet(Color(Water.GOLD, 0.9 if state == "focus" else 0.4), 2)
		skin.bg_color = Color(0.0, 0.025, 0.04, 0.95)
		field.add_theme_stylebox_override(state, skin)
	field.text_changed.connect(func(_text: String) -> void: _check())
	field.text_submitted.connect(func(_text: String) -> void: finish())
	line.add_child(field)
	_go = Buttons.make_main(Words.of("naming", "go"), Vector2(150.0, 54.0))
	_go.pressed.connect(finish)
	line.add_child(_go)
	return line


func _ready() -> void:
	# Trên máy cảm ứng, đợi người chơi chạm vào ô thì bàn phím mới bật lên được
	if not DisplayServer.is_touchscreen_available():
		field.grab_focus()


## Tên sẽ dùng nếu bấm ngay lúc này, rỗng là chưa dùng được. Chữ mà phông của game không có thì bỏ.
func chosen() -> String:
	var known := ""
	for letter in field.text:
		if letter == " " or Buttons.PLAIN.has_char(letter.unicode_at(0)):
			known += letter
	return Leaders.tidy(known)


func take(idea: String) -> void:
	field.text = idea
	_check()


## Không sửa chữ trong ô lúc đang gõ, vì bộ gõ tiếng Việt còn đang ghép dấu.
func _check() -> void:
	var twin := _taken.any(func(one: String) -> bool: return one.to_lower() == chosen().to_lower())
	_go.disabled = chosen() == "" or twin
	_note.text = Words.of("naming", "twin" if twin else "once")
	_note.add_theme_color_override("font_color", WARN if twin else TripPanel.DIM)


func finish() -> void:
	if _done or _go.disabled or _age < Buttons.SHIELD_TIME:
		return
	_done = true
	Buttons.lock(self)
	named.emit(chosen())


func _process(delta: float) -> void:
	_age += delta
	if stay > 0.0 and _age >= stay:
		take(_ideas[0])
		finish()


func _exit_tree() -> void:
	Tidy.sweep(self)
