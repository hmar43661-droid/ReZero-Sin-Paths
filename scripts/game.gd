extends Node2D

const D := preload("res://scripts/data.gd")
const Touch := preload("res://scripts/touch.gd")
const T := 48
const MAP := Vector2i(40, 26)
const SPEED := 230.0
const SAVE := "user://save.cfg"

var lang := 0
var high := true
var fps := 90
var sin_index := -1
var step := 0
var loops := 0

var world: Node2D
var player: CharacterBody2D
var player_sprite: Sprite2D
var npcs := {}
var spots: Array[Dictionary] = []
var ui: CanvasLayer
var root: Control
var hud: Control
var stick: Control
var action: Button
var goal: Label
var screen: Control        # title / settings / gallery overlay
var box: Control           # dialogue overlay
var line_label: Label
var lines: Array = []
var line_index := 0
var after: Callable
var typing := 0.0
var walk_time := 0.0
var idle_time := 0.0
var theme_res: Theme

func _ready() -> void:
	_load()
	_apply_settings()
	_setup_input()
	theme_res = _make_theme()
	_build_world()
	_build_ui()
	_show_title()

# ---------- persistence and settings ----------
func _load() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE) != OK:
		return
	lang = c.get_value("s", "lang", 0)
	high = c.get_value("s", "high", true)
	fps = c.get_value("s", "fps", 90)
	sin_index = c.get_value("g", "sin", -1)
	step = c.get_value("g", "step", 0)
	loops = c.get_value("g", "loops", 0)

func _store() -> void:
	var c := ConfigFile.new()
	for pair in [["s", "lang", lang], ["s", "high", high], ["s", "fps", fps], ["g", "sin", sin_index], ["g", "step", step], ["g", "loops", loops]]:
		c.set_value(pair[0], pair[1], pair[2])
	c.save(SAVE)

func _apply_settings() -> void:
	Engine.max_fps = fps
	# Low quality renders at 720p and upscales, which is much lighter on weak phones.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if high else Window.CONTENT_SCALE_MODE_VIEWPORT
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if fps > 60 else DisplayServer.VSYNC_ENABLED)

func _setup_input() -> void:
	var map := {"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN], "act": [KEY_E, KEY_SPACE]}
	for name in map:
		if InputMap.has_action(name):
			continue
		InputMap.add_action(name)
		for k in map[name]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(name, e)

func tr2(key: String) -> String:
	return D.UI[key][lang]

# ---------- world ----------
func _tex(name: String) -> Texture2D:
	return load("res://assets/world/%s.png" % name)

func _ground(tex: String, x: int, y: int, w: int, h: int) -> void:
	var t := TextureRect.new()
	t.texture = _tex(tex)
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.position = Vector2(x, y) * T
	t.size = Vector2(w, h) * T
	t.z_index = -10
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)

func _solid(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.position = pos
	body.add_child(shape)
	world.add_child(body)

func _prop(tex: String, base: Vector2, solid: Vector2) -> void:
	var holder := Node2D.new()
	holder.position = base
	var s := Sprite2D.new()
	s.texture = _tex(tex)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	holder.add_child(s)
	world.add_child(holder)
	_solid(base + Vector2(0, -solid.y / 2.0), solid)

func _character(id: String, pos: Vector2, height: float) -> Node2D:
	var holder := Node2D.new()
	holder.position = pos
	var shadow := Polygon2D.new()
	var points := PackedVector2Array()
	for i in 16:
		points.append(Vector2(cos(TAU * i / 16.0) * 24, sin(TAU * i / 16.0) * 8))
	shadow.polygon = points
	shadow.color = Color(0, 0, 0, 0.3)
	holder.add_child(shadow)
	var s := Sprite2D.new()
	var sheet := "res://assets/sheets/%s.png" % id
	if ResourceLoader.exists(sheet):
		s.texture = load(sheet)
		s.hframes = 4
		s.vframes = 4
	else:
		s.texture = load("res://assets/chars/%s.png" % id)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frame_h := s.texture.get_height() / float(s.vframes)
	var k := height / frame_h
	s.scale = Vector2(k, k)
	s.offset = Vector2(0, -frame_h / 2.0)
	holder.add_child(s)
	return holder

func _build_world() -> void:
	seed(5)
	for y in MAP.y:
		for x in MAP.x:
			var g := Sprite2D.new()
			g.texture = _tex("grass%d" % (3 if randf() < 0.05 else randi() % 3))
			g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			g.centered = false
			g.position = Vector2(x, y) * T
			g.z_index = -20
			add_child(g)
	_ground("slum", 27, 16, 13, 10)
	_ground("path", 0, 11, 40, 4)
	_ground("path", 17, 0, 5, 26)
	_ground("path", 13, 8, 13, 10)
	_ground("path", 22, 20, 10, 3)
	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	var size := Vector2(MAP) * T
	_solid(Vector2(size.x / 2, -20), Vector2(size.x, 40))
	_solid(Vector2(size.x / 2, size.y + 20), Vector2(size.x, 40))
	_solid(Vector2(-20, size.y / 2), Vector2(40, size.y))
	_solid(Vector2(size.x + 20, size.y / 2), Vector2(40, size.y))
	_prop("house_inn", Vector2(320, 480), Vector2(232, 120))
	_prop("house_shop", Vector2(1530, 480), Vector2(232, 120))
	_prop("house_guard", Vector2(380, 960), Vector2(232, 120))
	_prop("house_loot", Vector2(1610, 1010), Vector2(232, 120))
	_prop("house_inn", Vector2(640, 240), Vector2(232, 120))
	_prop("house_shop", Vector2(1210, 240), Vector2(232, 120))
	_prop("fountain", Vector2(936, 570), Vector2(130, 70))
	_prop("stall", Vector2(1210, 520), Vector2(136, 50))
	for p in [[80, 120], [180, 210], [420, 170], [1500, 160], [1700, 230], [1850, 140], [90, 800], [130, 1150], [330, 1180], [560, 1100], [700, 960], [1120, 1200], [1840, 440], [1860, 830], [620, 430], [1350, 840]]:
		_prop("tree", Vector2(p[0], p[1]), Vector2(30, 20))
	for p in [[1420, 940], [1460, 960], [1820, 1040], [1780, 1150], [1350, 1180]]:
		_prop("crate", Vector2(p[0], p[1]), Vector2(44, 30))

	player = CharacterBody2D.new()
	player.position = Vector2(936, 900)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16
	shape.shape = circle
	player.add_child(shape)
	var visual := _character("subaru", Vector2.ZERO, 118)
	player_sprite = visual.get_child(1)
	player.add_child(visual)
	var cam := Camera2D.new()
	cam.position = Vector2(0, -40)
	cam.zoom = Vector2(1.4, 1.4)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(size.x)
	cam.limit_bottom = int(size.y)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	player.add_child(cam)
	world.add_child(player)

	for n in [["emilia", Vector2(936, 650), 112], ["reinhard", Vector2(620, 700), 122], ["felt", Vector2(1500, 1090), 102], ["rom", Vector2(1720, 1060), 140], ["puck", Vector2(886, 600), 54]]:
		var holder := _character(n[0], n[1], n[2])
		world.add_child(holder)
		npcs[n[0]] = holder
		if n[0] in ["emilia", "reinhard"]:
			_solid(n[1], Vector2(34, 20))
	spots = [
		{"id": "emilia", "pos": Vector2(936, 650)}, {"id": "reinhard", "pos": Vector2(620, 700)},
		{"id": "vendor", "pos": Vector2(1210, 540)}, {"id": "loot", "pos": Vector2(1610, 1030)},
		{"id": "inn", "pos": Vector2(320, 500)}, {"id": "shop", "pos": Vector2(1530, 500)}, {"id": "guard", "pos": Vector2(380, 980)},
	]

# ---------- UI ----------
func _style(bg: Color, border: Color, width := 5, radius := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(12)
	return s

func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = load("res://assets/fonts/DejaVuSans-Bold.ttf")
	t.default_font_size = 24
	t.set_stylebox("normal", "Button", _style(Color("#f6d79a"), Color("#8a4f22")))
	t.set_stylebox("hover", "Button", _style(Color("#ffe6b3"), Color("#8a4f22")))
	t.set_stylebox("pressed", "Button", _style(Color("#e0b56b"), Color("#5e3416")))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", _style(Color("#f9e4b7"), Color("#8a4f22"), 8, 18))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", Color("#4a2410"))
	t.set_color("font_color", "Label", Color("#4a2410"))
	return t

func _full(node: Control, parent: Node) -> Control:
	parent.add_child(node)
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return node

func _label(text: String, size := 24, color := Color("#4a2410")) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _button(text: String, call: Callable, width := 340) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 62)
	b.pressed.connect(call)
	return b

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	root = _full(Control.new(), ui)
	root.theme = theme_res
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud = _full(Control.new(), root)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick = _full(Touch.new(), hud)
	var goal_panel := PanelContainer.new()
	goal_panel.position = Vector2(20, 16)
	goal = _label("", 20)
	goal.custom_minimum_size = Vector2(640, 0)
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_panel.add_child(goal)
	hud.add_child(goal_panel)
	var menu := _button("≡", func(): _show_title(), 66)
	hud.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 18)
	action = _button("", func(): _interact(), 170)
	action.custom_minimum_size.y = 120
	hud.add_child(action)
	action.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action.offset_left = -220
	action.offset_top = -190
	action.offset_right = -50
	action.offset_bottom = -70

func _clear_screen() -> void:
	if is_instance_valid(screen):
		screen.queue_free()
		screen = null

func _overlay(background: Color) -> VBoxContainer:
	_clear_screen()
	hud.visible = false
	stick.enabled = false
	screen = _full(Control.new(), root)
	var bg := ColorRect.new()
	bg.color = background
	_full(bg, screen)
	var center := _full(CenterContainer.new(), screen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	center.add_child(v)
	return v

func _show_title() -> void:
	if is_instance_valid(box):
		return
	_clear_screen()
	hud.visible = false
	stick.enabled = false
	screen = _full(Control.new(), root)
	var art := TextureRect.new()
	art.texture = load("res://assets/icon/cover.jpg")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_full(art, screen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	screen.add_child(v)
	v.position = Vector2(60, 90)
	var title := _label("Re:Zero", 76, Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	title.add_theme_constant_override("outline_size", 18)
	v.add_child(title)
	var sub := _label(tr2("subtitle"), 24, Color.WHITE)
	sub.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	sub.add_theme_constant_override("outline_size", 10)
	v.add_child(sub)
	if sin_index >= 0:
		v.add_child(_button(tr2("continue"), func(): _play(false)))
	v.add_child(_button(tr2("new"), func(): _show_sins()))
	v.add_child(_button(tr2("chars"), func(): _show_gallery(0)))
	v.add_child(_button(tr2("settings"), func(): _show_settings()))

func _show_settings() -> void:
	var v := _overlay(Color("#2b1d3d"))
	v.add_child(_label(tr2("settings"), 40, Color.WHITE))
	v.add_child(_button("%s: %s" % [tr2("language"), tr2("lang_name")], func(): lang = 1 - lang; _changed(), 460))
	v.add_child(_button("%s: %s" % [tr2("quality"), tr2("high" if high else "low")], func(): high = not high; _changed(), 460))
	v.add_child(_button("%s: %d" % [tr2("fps"), fps], func(): fps = {30: 60, 60: 90, 90: 120, 120: 30}.get(fps, 90); _changed(), 460))
	v.add_child(_button(tr2("back"), func(): _show_title(), 460))

func _changed() -> void:
	_apply_settings()
	_store()
	_show_settings()

func _show_gallery(arc: int) -> void:
	var v := _overlay(Color("#2b1d3d"))
	v.add_child(_label(D.ARCS[arc][lang], 34, Color.WHITE))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for id in D.ARCS[arc][2]:
		var card := VBoxContainer.new()
		var pic := TextureRect.new()
		pic.texture = load("res://assets/portraits/%s.png" % id)
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(158, 390)
		if arc > 0:
			pic.modulate = Color(0.35, 0.3, 0.45)
		card.add_child(pic)
		card.add_child(_label(D.NAMES[id][lang] if arc == 0 else "???", 20, Color.WHITE))
		row.add_child(card)
	if arc > 0:
		v.add_child(_label(tr2("locked"), 22, Color("#f6d79a")))
	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_child(_button("◀", func(): _show_gallery(posmod(arc - 1, D.ARCS.size())), 110))
	nav.add_child(_button(tr2("back"), func(): _show_title(), 220))
	nav.add_child(_button("▶", func(): _show_gallery(posmod(arc + 1, D.ARCS.size())), 110))
	v.add_child(nav)

func _show_sins() -> void:
	var v := _overlay(Color("#2b1d3d"))
	v.add_child(_label(tr2("sin_title"), 40, Color.WHITE))
	var grid := GridContainer.new()
	grid.columns = 2
	for i in D.SINS.size():
		grid.add_child(_button(D.SINS[i][lang], func(): sin_index = i; _play(true), 300))
	v.add_child(grid)
	v.add_child(_button(tr2("back"), func(): _show_title()))

func _play(fresh: bool) -> void:
	_clear_screen()
	hud.visible = true
	stick.enabled = true
	if fresh:
		step = 0
		loops = 0
		player.position = Vector2(936, 900)
		_store()
		_say("intro")
	_refresh()

func _refresh() -> void:
	goal.text = D.GOALS[step][lang]
	if loops > 0:
		goal.text += "   (%s %d)" % [tr2("loop"), loops + 1]
	npcs["felt"].visible = step == 2
	npcs["rom"].visible = step == 2

# ---------- dialogue ----------
func _say(scene: String, then := Callable()) -> void:
	lines = D.SCENES[scene]
	line_index = 0
	after = then
	stick.enabled = false
	hud.visible = false
	_show_line()

func _portrait(speaker: String) -> Texture2D:
	var id := "emilia" if speaker in ["girl", "satella"] else speaker
	if id == "stranger":
		id = "elsa"
	var path := "res://assets/portraits/%s.png" % id
	if id == "" or not ResourceLoader.exists(path):
		return null
	var full: Texture2D = load(path)
	var part := AtlasTexture.new()
	part.atlas = full
	var w := full.get_width()
	var cut := 1.0 if id == "puck" else (0.27 if id == "elsa" else 0.42)
	part.region = Rect2(w * 0.12, 0, w * 0.76, full.get_height() * cut)
	return part

func _dialog_base() -> Array:
	if is_instance_valid(box):
		box.queue_free()
	box = _full(Control.new(), root)
	var panel := PanelContainer.new()
	box.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 30
	panel.offset_right = -30
	panel.offset_top = -260
	panel.offset_bottom = -20
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	panel.add_child(row)
	return [panel, row]

func _show_line() -> void:
	var line: Array = lines[line_index]
	var parts := _dialog_base()
	var panel: PanelContainer = parts[0]
	var row: HBoxContainer = parts[1]
	line_label = _label(line[1 + lang], 27)
	line_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if lang == 1 else HORIZONTAL_ALIGNMENT_LEFT
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Reveal after shaping so joined Arabic letters never break while typing.
	line_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	line_label.visible_characters = 0
	typing = 0.0
	row.add_child(line_label)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(250, 0)
	var tex := _portrait(line[0])
	var pic := TextureRect.new()
	pic.texture = tex
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(pic)
	if line[0] != "":
		side.add_child(_label(D.NAMES[line[0]][lang], 22))
		row.add_child(side)
	panel.gui_input.connect(_tap)
	for c in panel.find_children("*", "Control", true, false):
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.gui_input.connect(_tap)

func _tap(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()

func _advance() -> void:
	if lines.is_empty():
		return
	if line_label.visible_characters >= 0:
		line_label.visible_characters = -1
		return
	line_index += 1
	if line_index < lines.size():
		_show_line()
		return
	lines = []
	box.queue_free()
	box = null
	hud.visible = true
	stick.enabled = true
	var next := after
	after = Callable()
	if next.is_valid():
		next.call()

func _ask(key: String, calls: Array, extra := "") -> void:
	stick.enabled = false
	hud.visible = false
	var parts := _dialog_base()
	var row: HBoxContainer = parts[1]
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(v)
	if extra != "":
		v.add_child(_label(extra, 22))
	for i in D.CHOICES[key].size():
		var b := _button(D.CHOICES[key][i][lang], func():
			box.queue_free()
			box = null
			calls[i].call(), 620)
		b.custom_minimum_size.y = 50
		v.add_child(b)

# ---------- story ----------
func _advance_story(to: int) -> void:
	step = to
	_store()
	_refresh()

func _interact() -> void:
	var spot := _near()
	if spot.is_empty() or not lines.is_empty() or is_instance_valid(screen) or is_instance_valid(box):
		return
	match spot.id:
		"emilia":
			if step == 0:
				_say("meet", func(): _advance_story(1))
			elif step == 3:
				_say("end", func(): _advance_story(4))
			else:
				_say("after" if step == 4 else "wait")
		"reinhard":
			_say("reinhard")
		"vendor":
			if step == 1:
				_say("vendor", func(): _advance_story(2))
			else:
				_say("vendor_idle")
		"loot":
			if step == 2:
				_say("loot", _trade)
			else:
				_say("locked_door")
		_:
			_say("locked_door")

func _trade() -> void:
	_ask("trade", [func(): _say("deal", _fight), func(): _say("grab")], "“%s”" % D.SIN_LINES[sin_index][lang])

func _fight() -> void:
	_ask("fight", [_die, _die, func(): _say("save", func(): _advance_story(3))])

func _die() -> void:
	_say("death", func():
		loops += 1
		player.position = Vector2(936, 900)
		_advance_story(1)
		var flash := ColorRect.new()
		flash.color = Color(0.25, 0.02, 0.35, 1)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_full(flash, root)
		var tw := create_tween()
		tw.tween_property(flash, "color:a", 0.0, 1.6 if high else 0.4)
		tw.tween_callback(flash.queue_free)
		_say("again"))

func _near() -> Dictionary:
	var best := {}
	var dist := 96.0
	for s in spots:
		var d: float = player.position.distance_to(s.pos)
		if d < dist:
			dist = d
			best = s
	return best

# ---------- loop ----------
func _input(event: InputEvent) -> void:
	# A second finger can press the button while the first one holds the joystick.
	if event is InputEventScreenTouch and event.pressed and event.index > 0 and action.is_visible_in_tree() and action.get_global_rect().has_point(event.position):
		_interact()

func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if hud.visible:
		dir = Input.get_vector("left", "right", "up", "down")
		if stick.vector != Vector2.ZERO:
			dir = stick.vector
	player.velocity = dir * SPEED
	player.move_and_slide()
	if dir != Vector2.ZERO:
		walk_time += delta
		if absf(dir.x) > 0.2:
			player_sprite.flip_h = dir.x < 0
	if player_sprite.hframes > 1:
		# Real walk sheet: rows are down, left, right, up.
		var row := player_sprite.frame_coords.y
		if dir != Vector2.ZERO:
			row = (1 if dir.x < 0 else 2) if absf(dir.x) > absf(dir.y) else (0 if dir.y > 0 else 3)
		player_sprite.flip_h = false
		player_sprite.frame_coords = Vector2i(int(walk_time * 8.0) % 4 if dir != Vector2.ZERO else 0, row)
	elif dir != Vector2.ZERO:
		player_sprite.position.y = -absf(sin(walk_time * 11.0)) * 7.0
		player_sprite.rotation = sin(walk_time * 11.0) * 0.05
	else:
		player_sprite.position.y = 0
		player_sprite.rotation = 0
	_animate_npcs(delta)

func _animate_npcs(delta: float) -> void:
	idle_time += delta
	for id in npcs:
		var sprite: Sprite2D = npcs[id].get_child(1)
		if id == "puck":
			sprite.position.y = -30.0 + sin(idle_time * 3.0) * 6.0
		elif sprite.hframes == 1:
			# Gentle breathing.
			sprite.scale.y = sprite.scale.x * (1.0 + sin(idle_time * 2.5 + id.length()) * 0.018)

func _process(delta: float) -> void:
	if not lines.is_empty() and is_instance_valid(line_label) and line_label.visible_characters >= 0:
		typing += delta * 45.0
		line_label.visible_characters = int(typing)
		if typing >= line_label.get_total_character_count():
			line_label.visible_characters = -1
	var spot := _near()
	action.visible = hud.visible and not spot.is_empty()
	if action.visible:
		action.text = tr2("enter" if spot.id in ["loot", "inn", "shop", "guard"] else "talk")
	if Input.is_action_just_pressed("act"):
		if not lines.is_empty():
			_advance()
		elif hud.visible:
			_interact()
