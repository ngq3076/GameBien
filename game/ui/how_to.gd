class_name HowTo
extends CanvasLayer
## Mục Hướng dẫn chơi: mỗi trang một hình và vài dòng. Mở được bất cứ lúc nào, mở thì game dừng lại.

signal closed

const PAGES := 11
const PICTURE := "res://art/how_to/page_%d.webp"

var page: int = 0
var _title: Label
var _lines: Label
var _count: Label
var _picture := TextureRect.new()
var _back: Button
var _next: Button


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.025, 0.04, 0.97)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 22)
	add_child(box)
	_title = _text(32, Color(0.95, 0.98, 1.0))
	box.add_child(_title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 34)
	row.custom_minimum_size.y = 440.0
	box.add_child(row)
	_picture.custom_minimum_size = Vector2(560.0, 420.0)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(_picture)
	_lines = _text(20, Color(0.86, 0.94, 0.96))
	_lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lines.custom_minimum_size.x = 540.0
	_lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lines.add_theme_constant_override("line_spacing", 5)
	row.add_child(_lines)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 18)
	box.add_child(foot)
	_back = Buttons.make(Words.of("how_to", "back"), Vector2(170.0, 48.0))
	_back.pressed.connect(turn_page.bind(-1))
	foot.add_child(_back)
	_count = _text(18, Color(0.72, 0.86, 0.88))
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count.custom_minimum_size.x = 80.0
	foot.add_child(_count)
	_next = Buttons.make("", Vector2(170.0, 48.0))
	_next.pressed.connect(turn_page.bind(1))
	foot.add_child(_next)
	var leave := Buttons.make(Words.of("how_to", "close"), Vector2(170.0, 48.0))
	leave.pressed.connect(close)
	foot.add_child(leave)


## Hình chụp trong game nên có chữ. Tiếng khác có hình riêng thì lấy hình đó, hình không chữ thì dùng chung.
static func picture_of(number: int) -> String:
	var own := (PICTURE % number).replace(".webp", "_%s.webp" % Tongue.now())
	return own if ResourceLoader.exists(own) else PICTURE % number


func open() -> void:
	page = 0
	visible = true
	_show()
	_next.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func turn_page(by: int) -> void:
	page = clampi(page + by, 0, PAGES - 1)
	_show()


func _show() -> void:
	var name_ := "page_%d" % (page + 1)
	_title.text = Words.of("how_to", name_ + "_title")
	_lines.text = Words.of("how_to", name_)
	_picture.texture = load(picture_of(page + 1))
	_count.text = "%d / %d" % [page + 1, PAGES]
	_back.disabled = page == 0
	_next.disabled = page == PAGES - 1
	_next.text = Words.of("how_to", "next")


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed:
		if event.keycode == KEY_LEFT:
			turn_page(-1)
		elif event.keycode == KEY_RIGHT:
			turn_page(1)
		if event.keycode != KEY_ESCAPE:
			get_viewport().set_input_as_handled()


func _text(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", Buttons.PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
