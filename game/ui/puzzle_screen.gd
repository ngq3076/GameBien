class_name PuzzleScreen
extends Node
## Ba thế cờ. Chọn một dạng đã nuôi được, xem lại chiêu của nó, rồi chọn màn.

const LEVELS: Array[String] = ["puzzle_1", "puzzle_2", "puzzle_3"]
const TILE := Vector2(226.0, 158.0)

static var chosen: String = ""

var _layer := CanvasLayer.new()
var _tiles: Dictionary[String, PanelContainer] = {}
var _below := HBoxContainer.new()
var _open: Array = []
var _names: Dictionary[String, String] = {}


## Mọi dạng trong game, theo thứ tự ba thân.
static func forms() -> Array[String]:
	var found: Array[String] = []
	for body: String in Trips.ORDER:
		found.append_array(DataFiles.read("kins").bodies[body].kins)
	return found


func _ready() -> void:
	_open = Progress.kins_met().duplicate()
	var saved: Dictionary = SaveGame.read().data
	if saved.has("roster"):
		for body: String in saved.roster.slots:
			var slot: Dictionary = saved.roster.slots[body]
			if slot.kin != "":
				_names[slot.kin] = slot.leader
				if not slot.kin in _open:
					_open.append(slot.kin)
	add_child(_layer)
	var back := ColorRect.new()
	back.color = Color(0.0, 0.02, 0.035)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(back)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	_layer.add_child(box)
	box.add_child(Buttons.words(Words.of("forms", "title"), 32, TripPanel.BRIGHT, true))
	box.add_child(Buttons.words(Words.of("forms", "pick"), 17, Color(0.80, 0.90, 0.92), true))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for kin in forms():
		row.add_child(_tile(kin))
	_below.add_theme_constant_override("separation", 16)
	_below.custom_minimum_size.y = 316.0
	box.add_child(_below)
	var home := Buttons.make(Words.of("screen", "home"), Vector2(260.0, 42.0))
	home.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	home.pressed.connect(func() -> void: Passage.go(get_tree(), "res://main.tscn"))
	box.add_child(home)
	Buttons.shield(_layer)
	if not chosen in _open:
		chosen = "" if _open.is_empty() else forms().filter(func(kin: String) -> bool: return kin in _open)[0]
	_pick(chosen)


func _tile(kin: String) -> PanelContainer:
	var known := kin in _open
	var body := _body_of(kin)
	var tile := PanelContainer.new()
	tile.custom_minimum_size = TILE
	_tiles[kin] = tile
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 1)
	tile.add_child(box)
	var picture := Portrait.of_flock(Vector2(196.0, 86.0), Trips.number(body), body, kin, 1, 0.50)
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(picture)
	if known:
		tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tile.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed:
				_pick(kin))
	else:
		picture.modulate = Color(0.16, 0.24, 0.28)
	var rules := DataFiles.read("kins")
	box.add_child(Buttons.words(rules[kin].name, 20, Water.GOLD if known else TripPanel.DIM.darkened(0.35), true))
	var note := Words.of("skill", kin)
	if not known:
		note = Words.of("forms", "locked")
	elif _names.has(kin):
		note = Words.of("forms", "led").format({"name": _names[kin]})
	box.add_child(Buttons.words(note, 15, Water.PALE if known else TripPanel.DIM.darkened(0.35), true))
	return tile


static func _body_of(kin: String) -> String:
	for body: String in Trips.ORDER:
		if kin in DataFiles.read("kins").bodies[body].kins:
			return body
	return ""


func _pick(kin: String) -> void:
	chosen = kin
	for one: String in _tiles:
		var skin := Buttons.sheet(Color(Water.GOLD, 0.95 if one == kin else (0.25 if one in _open else 0.0)), 2)
		skin.bg_color = Color(0.03, 0.09, 0.11, 0.95) if one == kin else Color(0.01, 0.045, 0.065, 0.95)
		skin.set_content_margin_all(8)
		_tiles[one].add_theme_stylebox_override("panel", skin)
	for old in _below.get_children():
		old.queue_free()
	if kin == "":
		return
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", Buttons.sheet())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	left.add_child(box)
	box.add_child(Buttons.words(Words.of("skill", kin), 21, Water.GOLD))
	var card := SkillCard.new()
	card.setup(kin, 460.0, 122.0)
	box.add_child(card)
	_below.add_child(left)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_below.add_child(right)
	for level in LEVELS:
		right.add_child(_level(level, kin))


func _level(level: String, kin: String) -> Button:
	var rules := DataFiles.read(level)
	var button := Buttons.make("", Vector2(0.0, 0.0))
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_start.bind(level, kin))
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 20.0
	line.offset_right = -20.0
	button.add_child(line)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(words)
	words.add_child(Buttons.words(Words.of("puzzle", level + "_name"), 21, TripPanel.BRIGHT))
	words.add_child(Buttons.words(Words.of("forms", "rule").format({"need": int(rules.need), "n": int(rules.limit)}), 16, Color(0.72, 0.86, 0.88)))
	var many := forms().filter(func(one: String) -> bool: return "%s:%s" % [level, one] in Progress.solved()).size()
	if many > 0:
		var note := Buttons.words(Words.of("forms", "solved").format({"n": many, "all": _open.size()}), 15, Water.GOLD)
		note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(note)
	if "%s:%s" % [level, kin] in Progress.solved():
		line.add_child(Buttons.tick(Water.MINT))
	return button


func _start(level: String, kin: String) -> void:
	TripScreen.level = level
	TripScreen.kin = kin
	Passage.go(get_tree(), "res://trip.tscn")
