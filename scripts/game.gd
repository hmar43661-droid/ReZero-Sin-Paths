extends Node2D

signal dialog_done
signal chosen(index: int)

const D := preload("res://scripts/data.gd")
const Touch := preload("res://scripts/touch.gd")
const Inv := preload("res://scripts/inventory.gd")
const Cinema := preload("res://scripts/cinema.gd")
const World := preload("res://scripts/world.gd")
const MapView := preload("res://scripts/mapview.gd")
const World2 := preload("res://scripts/world_arc2.gd")
const Arc2 := preload("res://scripts/arc2.gd")
const Combat := preload("res://scripts/combat.gd")
const Quests := preload("res://scripts/quests.gd")
const Shop := preload("res://scripts/shop.gd")
const MenuFx := preload("res://scripts/menu_fx.gd")
const Folk := preload("res://scripts/folk.gd")
const L := preload("res://scripts/lang_data.gd")
const LANGS := ["English", "العربية", "Русский", "日本語", "Español"]
const DIRS := ["right", "dr", "front", "dl", "left", "ul", "back", "ur"]
const STATIC := {}
const T := 48
const MAP := Vector2i(64, 48)
const WALK := 150.0
const RUN := 265.0
const SAVE := "user://save3.cfg"
const WAKE := Vector2(1810, 1110)
const ALLEY := Vector2(520, 1490)
const LOOT_DOOR := Vector2(2640, 1590)
const ROOM := Rect2(4000, 0, 1152, 672)

var lang := 0
var high := true
var folk: RefCounted
var fps := 90
var sin_index := -1
var step := 0
var loops := 0
var area := "capital"
var arc2: RefCounted
var combat: RefCounted
var choosing := false

var world: Node2D
var scenery: RefCounted
var player: CharacterBody2D
var hero: Node2D
var player_sprite: Sprite2D
var npcs := {}
var ui: CanvasLayer
var vignette: TextureRect
var walk_dust := 0.0
var root: Control
var hud: Control
var stick: Control
var action: Button
var goal: Label
var marker: Label
var screen: Control
var box: Control
var line_label: Label
var lines: Array = []
var line_index := 0
var typing := 0.0
var walk_time := 0.0
var music_on := true
var sound_on := true
var music: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var voice_next := 0
var song := ""
var facing := "idle"
var step_clock := 0.0
var last_blip := 0
var daylight: CanvasModulate
var effects: Node2D
var clouds: Array[Sprite2D] = []
var glows: Array[Sprite2D] = []
var scene_name := ""
var inv := Inv.new()
var cinema: RefCounted
var busy := false
var camera: Camera2D
var actors: Array[Node2D] = []
var energy := 100.0
var clock := 14.0 * 60.0
var coins_found: Array = []
var pickups: Array[Dictionary] = []
var hotbar: HBoxContainer
var energy_bar: ColorRect
var clock_label: Label
var message: Label
var night := false
var idle_time := 0.0
var theme_res: Theme
var quests: RefCounted
var owned: Array = []
var banner_label: Label

func _ready() -> void:
	quests = Quests.new(self)
	_load()
	_build_audio()
	cinema = Cinema.new(self)
	_apply_settings()
	_setup_input()
	theme_res = _make_theme()
	_build_world()
	_build_ui()
	combat = Combat.new(self)
	arc2 = Arc2.new(self)
	_show_title()

# ---------- persistence and settings ----------
func _load() -> void:
	inv.reset()
	var c := ConfigFile.new()
	if c.load(SAVE) != OK:
		return
	lang = c.get_value("s", "lang", 0)
	high = c.get_value("s", "high", true)
	fps = c.get_value("s", "fps", 90)
	music_on = c.get_value("s", "music", true)
	sound_on = c.get_value("s", "sound", true)
	sin_index = c.get_value("g", "sin", -1)
	step = c.get_value("g", "step", 0)
	loops = c.get_value("g", "loops", 0)
	inv.bag = c.get_value("g", "bag", inv.bag)
	inv.chest = c.get_value("g", "chest", inv.chest)
	coins_found = c.get_value("g", "coins", [])
	owned = c.get_value("g", "owned", [])
	quests.data = c.get_value("g", "quests", {})

func _store() -> void:
	var c := ConfigFile.new()
	for pair in [["s", "music", music_on], ["s", "sound", sound_on], ["s", "lang", lang], ["s", "high", high], ["s", "fps", fps], ["g", "sin", sin_index], ["g", "step", step], ["g", "loops", loops], ["g", "bag", inv.bag], ["g", "chest", inv.chest], ["g", "coins", coins_found], ["g", "owned", owned], ["g", "quests", quests.data]]:
		c.set_value(pair[0], pair[1], pair[2])
	c.save(SAVE)

func _apply_settings() -> void:
	Engine.max_fps = fps
	# Low quality renders at 720p and upscales, which is much lighter on weak phones.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if high else Window.CONTENT_SCALE_MODE_VIEWPORT
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if fps > 60 else DisplayServer.VSYNC_ENABLED)

# ---------- audio ----------
func _build_audio() -> void:
	music = AudioStreamPlayer.new()
	music.volume_db = -9.0
	add_child(music)
	for i in 6:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)

func _stream(name: String) -> AudioStream:
	var path := "res://assets/audio/%s.ogg" % name
	return load(path) if ResourceLoader.exists(path) else load("res://assets/audio/%s.wav" % name)

func _sfx(name: String) -> void:
	if not sound_on:
		return
	var v := voices[voice_next]
	voice_next = (voice_next + 1) % voices.size()
	v.stream = _stream(name)
	v.play()

func _music(name: String) -> void:
	if not music_on or name == "":
		music.stop()
		song = ""
		return
	if song == name:
		return
	song = name
	var stream := _stream(name)
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	music.stream = stream
	music.play()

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

func loc(pair: Array) -> String:
	if lang < 2:
		return pair[lang]
	return L.TR[pair[0]][lang - 2] if L.TR.has(pair[0]) else pair[0]

func tr2(key: String) -> String:
	return loc(D.UI[key])

# ---------- world ----------
func _tex(name: String) -> Texture2D:
	return load("res://assets/world/%s.png" % name)

func actor(who: String, pos: Vector2, size := 1.1, parent: Node = null) -> Node2D:
	var holder := Node2D.new()
	holder.position = pos
	var shadow := Polygon2D.new()
	var points := PackedVector2Array()
	for i in 16:
		points.append(Vector2(cos(TAU * i / 16.0) * 23, sin(TAU * i / 16.0) * 7) * size)
	shadow.polygon = points
	shadow.color = Color(0, 0, 0, 0.3)
	holder.add_child(shadow)
	var s := Sprite2D.new()
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(s)
	holder.set_meta("who", who)
	holder.set_meta("size", size)
	holder.set_meta("phase", randf() * TAU)
	if STATIC.has(who):
		s.texture = load(STATIC[who][0])
		var k: float = STATIC[who][1] / s.texture.get_height()
		s.scale = Vector2(k, k)
		s.offset = Vector2(0, -s.texture.get_height() / 2.0)
		holder.set_meta("static", true)
	else:
		# Sprite cells are 256x224 at double resolution, feet 4px above the bottom.
		s.scale = Vector2(size, size) * 0.5
		s.offset = Vector2(0, -108)
		pose(holder, "idle")
		actors.append(holder)
	(world if parent == null else parent).add_child(holder)
	return holder

func has_pose(node: Node2D, name: String) -> bool:
	return ResourceLoader.exists("res://assets/sprites/%s_%s.png" % [node.get_meta("who"), name])

func pose(node: Node2D, name: String, speed := 0.0) -> void:
	var s: Sprite2D = node.get_child(1)
	node.set_meta("speed", speed)
	if node.get_meta("static", false):
		return
	if name in DIRS or name.begins_with("walk_"):
		s.flip_h = false
	if node.get_meta("pose", "") == name:
		return
	node.set_meta("pose", name)
	var path := "res://assets/sprites/%s_%s.png" % [node.get_meta("who"), name]
	if not ResourceLoader.exists(path):
		path = "res://assets/sprites/%s_front.png" % node.get_meta("who")
	var tex: Texture2D = load(path)
	s.frame = 0
	s.hframes = tex.get_width() / 256
	s.texture = tex

func dir_name(d: Vector2) -> String:
	return DIRS[posmod(int(round(d.angle() / (PI / 4.0))), 8)]

# Sit someone down: show them from the knees up, on the chair and behind the table.
func seat(node: Node2D, at: Vector2) -> void:
	if node == hero:
		player.position = at
		player.velocity = Vector2.ZERO
		player.get_child(0).set_deferred("disabled", true)
	else:
		node.position = at
	pose(node, "front")
	node.set_meta("seated", true)
	node.get_child(0).visible = false
	var s: Sprite2D = node.get_child(1)
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, s.texture.get_width(), 166)
	s.offset = Vector2(0, -137)

func stand(node: Node2D) -> void:
	if not node.get_meta("seated", false):
		return
	node.set_meta("seated", false)
	node.get_child(0).visible = true
	var s: Sprite2D = node.get_child(1)
	s.region_enabled = false
	s.offset = Vector2(0, -108)
	if node == hero:
		player.get_child(0).set_deferred("disabled", false)

# Picks the walk animation for one of eight directions.
func face(node: Node2D, dir: Vector2, speed := 9.0, run := false) -> void:
	if node.get_meta("static", false):
		return
	stand(node)
	var s: Sprite2D = node.get_child(1)
	var name := dir_name(dir)
	node.set_meta("last_dir", name)
	var side := name in ["right", "left"] or (run and name not in ["front", "back"] and has_pose(node, "run"))
	if run and dir.x != 0.0 and absf(dir.x) > absf(dir.y) * 0.5 and has_pose(node, "run"):
		pose(node, "run", speed)
		s.flip_h = dir.x < 0
	elif has_pose(node, "walk_" + name):
		pose(node, "walk_" + name, speed * 0.8)
	elif side or (not has_pose(node, "walk_" + name) and absf(dir.x) > absf(dir.y) * 0.8):
		pose(node, "run" if run and has_pose(node, "run") else "walk", speed)
		s.flip_h = dir.x < 0
	else:
		pose(node, "walkup" if dir.y < 0 else "walkdown", speed * 0.8)
		s.flip_h = false

# Stand still, still looking the way the character was going.
func rest(node: Node2D) -> void:
	var name: String = node.get_meta("last_dir", "front")
	pose(node, name if has_pose(node, name) else "idle")

func _build_world() -> void:
	seed(5)
	world = Node2D.new()
	world.y_sort_enabled = true
	scenery = World.new(self)
	scenery.build()
	World2.new(scenery).build()
	add_child(world)
	move_child(world, get_child_count() - 1)

	player = CharacterBody2D.new()
	player.position = WAKE
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16
	shape.shape = circle
	player.add_child(shape)
	hero = actor("subaru", Vector2.ZERO, 1.1, player)
	player_sprite = hero.get_child(1)
	camera = Camera2D.new()
	camera.position = Vector2(0, -40)
	camera.zoom = Vector2(1.4, 1.4)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)
	world.add_child(player)
	_camera_limits()

	npcs["emilia"] = actor("emilia", Vector2(-500, 0), 1.1)
	npcs["puck"] = actor("puck", Vector2(-500, 0), 1.0)
	npcs["reinhard"] = actor("reinhard", Vector2(1200, 1180), 1.15)
	npcs["felt"] = actor("felt", Vector2(-500, 0), 1.0)
	npcs["rom"] = actor("rom", Vector2(-500, 0), 1.3)
	for n in npcs.values():
		n.visible = false
	folk = Folk.new(self)

	marker = Label.new()
	marker.text = "!"
	marker.add_theme_font_size_override("font_size", 54)
	marker.add_theme_font_override("font", load("res://assets/fonts/DejaVuSans-Bold.ttf"))
	marker.add_theme_color_override("font_color", Color("#ffd23f"))
	marker.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	marker.add_theme_constant_override("outline_size", 12)
	marker.z_index = 30
	add_child(marker)

func _camera_limits() -> void:
	var r: Rect2 = World2.AREAS[area]
	camera.limit_left = int(r.position.x)
	camera.limit_top = int(r.position.y)
	camera.limit_right = int(r.end.x)
	camera.limit_bottom = int(r.end.y) + (190 if area in World2.ROOMS else 0)   # room for the dialogue box

# Move Subaru to another area.
func go(to: String, at: Vector2) -> void:
	stand(hero)
	area = to
	player.position = at
	_camera_limits()
	camera.position = Vector2(0, -40)
	camera.zoom = Vector2(1.4, 1.4)
	camera.reset_smoothing()
	if not night:
		daylight.color = Color.WHITE
	for l in get_tree().get_nodes_in_group("room_lamps"):
		l.visible = true
	if step >= 9:
		arc2.populate()

func _night(on: bool) -> void:
	night = on
	var tw := create_tween()
	tw.tween_property(daylight, "color", Color(0.62, 0.62, 0.9) if on else Color.WHITE, 1.0)
	for g in glows:
		g.visible = on or g.is_in_group("room_lamps")

# ---------- UI ----------
func _pickup(id: String, pos: Vector2, key: int) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/items/%s.png" % id)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2(0.5, 0.5)
	s.position = pos
	world.add_child(s)
	pickups.append({"id": id, "node": s, "key": key, "pos": pos})

func _pickup_all(coins: Array, appas: Array) -> void:
	for i in coins.size():
		_pickup("coin", coins[i], i)
	for i in appas.size():
		_pickup("appa", appas[i], 20 + i)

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
	var font: FontFile = load("res://assets/fonts/DejaVuSans-Bold.ttf")
	font.fallbacks = [load("res://assets/fonts/NotoSansJP-subset.otf")]
	t.default_font = font
	t.default_font_size = 24
	t.set_stylebox("normal", "Button", _plate(Color("#f8dca2"), Color("#8a4f22"), 7))
	t.set_stylebox("hover", "Button", _plate(Color("#ffeabf"), Color("#a5622b"), 7))
	t.set_stylebox("pressed", "Button", _plate(Color("#e3b86c"), Color("#5e3416"), 3))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", _style(Color("#f9e4b7"), Color("#8a4f22"), 8, 18))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", Color("#4a2410"))
	t.set_color("font_color", "Label", Color("#4a2410"))
	return t

# A wooden plate with a thick lower edge and a soft shadow.
func _plate(bg: Color, border: Color, lip: int) -> StyleBoxFlat:
	var s := _style(bg, border, 4, 12)
	s.border_width_bottom = lip
	s.shadow_color = Color(0.05, 0.0, 0.1, 0.35)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 4)
	s.anti_aliasing = false
	return s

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

func _button(text: String, call: Callable, width := 340, sound := "ui_item") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(width, 62)
	b.pressed.connect(func():
		if sound != "":
			_sfx(sound))
	b.button_down.connect(func(): _press(b, 0.94))
	b.button_up.connect(func(): _press(b, 1.0))
	b.pressed.connect(call)
	return b

func _press(b: Control, k: float) -> void:
	if b.is_inside_tree():
		b.pivot_offset = b.size / 2.0
		create_tween().tween_property(b, "scale", Vector2(k, k), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# A big message across the top of the screen.
func banner(text: String) -> void:
	banner_label.text = text
	var panel: Control = banner_label.get_parent()
	panel.reset_size()
	panel.position = Vector2((root.size.x - panel.size.x) / 2.0, 140)
	panel.visible = true
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.4)
	tw.tween_property(panel, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func(): panel.visible = false)

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	# soft darkening toward the screen edges
	var fade := Gradient.new()
	fade.set_color(0, Color(0.05, 0.0, 0.1, 0.0))
	fade.set_color(1, Color(0.05, 0.0, 0.1, 0.42))
	fade.add_point(0.55, Color(0.05, 0.0, 0.1, 0.0))
	var disc := GradientTexture2D.new()
	disc.gradient = fade
	disc.width = 256
	disc.height = 144
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5, 0.5)
	disc.fill_to = Vector2(1.05, 1.05)
	vignette = TextureRect.new()
	vignette.texture = disc
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(vignette, ui)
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
	var menu := _button("≡", func(): _show_title(), 66, "ui_menu")
	var map_button := _button("", func(): _show_map(), 110, "ui_map")
	map_button.name = "MapButton"
	hud.add_child(map_button)
	map_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	map_button.offset_left = -214
	map_button.offset_right = -76
	map_button.offset_top = 96
	map_button.offset_bottom = 158
	var quest_button := _button("", func(): _show_quests(), 110, "ui_quest")
	quest_button.name = "QuestButton"
	hud.add_child(quest_button)
	quest_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	quest_button.offset_left = -214
	quest_button.offset_right = -76
	quest_button.offset_top = 170
	quest_button.offset_bottom = 232
	hud.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 18)
	var info := PanelContainer.new()
	clock_label = _label("", 20)
	clock_label.custom_minimum_size = Vector2(170, 0)
	info.add_child(clock_label)
	hud.add_child(info)
	info.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	info.offset_left = -310
	info.offset_right = -106
	info.offset_top = 18
	var track := ColorRect.new()
	track.color = Color("#5e3416")
	hud.add_child(track)
	track.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	track.offset_left = -58
	track.offset_right = -30
	track.offset_top = 110
	track.offset_bottom = 320
	energy_bar = ColorRect.new()
	energy_bar.position = Vector2(4, 4)
	track.add_child(energy_bar)
	hotbar = HBoxContainer.new()
	hotbar.add_theme_constant_override("separation", 4)
	hud.add_child(hotbar)
	hotbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.offset_left = -332
	hotbar.offset_right = 332
	hotbar.offset_top = -86
	hotbar.offset_bottom = -14
	message = _label("", 24, Color.WHITE)
	message.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	message.add_theme_constant_override("outline_size", 10)
	hud.add_child(message)
	message.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	message.offset_left = -400
	message.offset_right = 400
	message.offset_top = -140
	message.offset_bottom = -100
	action = _button("", func(): _interact(), 170, "")
	action.custom_minimum_size.y = 120
	hud.add_child(action)
	action.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action.offset_left = -220
	action.offset_top = -190
	action.offset_right = -50
	action.offset_bottom = -70
	var note := PanelContainer.new()
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.z_index = 5
	banner_label = _label("", 26)
	note.add_child(banner_label)
	note.visible = false
	root.add_child(note)

# ---------- bag ----------
func _refresh_hotbar() -> void:
	for c in hotbar.get_children():
		c.queue_free()
	for i in Inv.HOT:
		var stack: Array = inv.bag[i] if i < inv.bag.size() else []
		var call := Callable()
		if not stack.is_empty():
			var id: String = stack[0]
			call = func(): _use(id)
		hotbar.add_child(Inv.slot(stack, 70, call))
	hotbar.add_child(Inv.slot(["bag", 1], 70, func():
		_sfx("ui_bag")
		_show_bag("")))

func _toast(text: String) -> void:
	message.text = text
	message.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(message, "modulate:a", 0.0, 0.5)

func _use(id: String) -> void:
	var item: Dictionary = Inv.ITEMS[id]
	var heal: bool = id == "bandage" and combat.active and combat.hp < combat.max_hp()
	if item.has("energy") and (energy < 99.0 or heal) and Inv.take(inv.bag, id):
		energy = minf(100.0, energy + item.energy)
		if heal:
			combat.heal()
		_sfx("eat")
		_store()
		_refresh_hotbar()
	else:
		_sfx("ui_item")
	_toast("%s — %s" % [loc(item.name), loc(item.info)])

func _grid(list: Array, columns: int, call: Callable) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	for i in Inv.SLOTS:
		var stack: Array = list[i] if i < list.size() else []
		var pick := Callable()
		if not stack.is_empty():
			var id: String = stack[0]
			pick = func():
				_sfx("ui_item")
				call.call(id)
		grid.add_child(Inv.slot(stack, 76 if columns > 4 else 68, pick))
	return grid

# A wooden window with a gold title plate, shared by the bag and the chest.
func _window(v: VBoxContainer, title: String) -> VBoxContainer:
	var frame := PanelContainer.new()
	var wood := _plate(Color("#8a5232"), Color("#3b1d12"), 12)
	wood.set_content_margin_all(18)
	frame.add_theme_stylebox_override("panel", wood)
	v.add_child(frame)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	frame.add_child(inner)
	var head := PanelContainer.new()
	var gold := _plate(Color("#f2c14e"), Color("#6b3b14"), 7)
	gold.set_content_margin_all(4)
	head.add_theme_stylebox_override("panel", gold)
	head.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var text := _label(title, 30)
	text.custom_minimum_size = Vector2(300, 0)
	head.add_child(text)
	inner.add_child(head)
	return inner

func _show_bag(selected: String) -> void:
	var v := _overlay(Color(0.1, 0.06, 0.15, 0.82))
	var w := _window(v, "%s   ● %d" % [tr2("bag"), Inv.count(inv.bag, "coin")])
	w.add_child(_grid(inv.bag, 8, _show_bag))
	var has := selected != "" and Inv.count(inv.bag, selected) > 0
	var panel := PanelContainer.new()
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 14)
	panel.add_child(info)
	var l := _label(tr2("pick"), 22)
	if has:
		info.add_child(Inv.slot([selected, 1], 84))
		l.text = "%s\n%s" % [loc(Inv.ITEMS[selected].name), loc(Inv.ITEMS[selected].info)]
	l.custom_minimum_size = Vector2(520, 70)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.add_child(l)
	w.add_child(panel)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	if has and Inv.ITEMS[selected].has("energy"):
		row.add_child(_button(tr2("use"), func():
			_use(selected)
			_show_bag(selected), 200, "eat"))
	row.add_child(_button(tr2("back"), func(): _close_bag(), 200, "ui_close"))
	w.add_child(row)

func _move(from: Array, to: Array, id: String) -> void:
	var n := Inv.count(from, id)
	if Inv.add(to, id, n):
		Inv.take(from, id, n)
	_store()
	_show_chest()

func _show_chest() -> void:
	var v := _overlay(Color(0.1, 0.06, 0.15, 0.82))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 50)
	for side in [["bag", inv.bag, inv.chest], ["chest", inv.chest, inv.bag]]:
		var col := VBoxContainer.new()
		var inside := _window(col, tr2(side[0]))
		var from: Array = side[1]
		var to: Array = side[2]
		inside.add_child(_grid(from, 4, func(id: String): _move(from, to, id)))
		row.add_child(col)
	v.add_child(row)
	v.add_child(_button(tr2("back"), func(): _close_bag(), 340, "ui_close"))

func _close_bag() -> void:
	_clear_screen()
	hud.visible = true
	stick.enabled = true
	_music("town" if step < 9 else "emotional")
	_refresh_hotbar()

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
	v.add_theme_constant_override("separation", 10)
	center.add_child(v)
	screen.modulate.a = 0.0
	create_tween().tween_property(screen, "modulate:a", 1.0, 0.18)
	return v

const TITLE_SHADER := """
shader_type canvas_item;
varying vec2 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float inside = step(0.9, COLOR.r) * step(0.9, COLOR.g);
	vec3 gold = mix(vec3(1.0, 0.98, 0.9), vec3(1.0, 0.74, 0.42), clamp(at.y / 90.0, 0.0, 1.0));
	float shine = smoothstep(0.06, 0.0, abs(fract((at.x + at.y * 0.6) / 900.0 - TIME * 0.22) - 0.5));
	COLOR = vec4(mix(COLOR.rgb, gold + shine * 0.5, inside), COLOR.a * base.a);
}
"""

func _show_title() -> void:
	if is_instance_valid(box):
		return
	_clear_screen()
	hud.visible = false
	stick.enabled = false
	_music("opening")
	screen = _full(Control.new(), root)
	screen.clip_contents = true
	var art := TextureRect.new()
	art.texture = load("res://assets/icon/cover.jpg")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_full(art, screen)
	_full(MenuFx.new(high), screen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	screen.add_child(v)
	v.position = Vector2(60, 90)
	var title := _label("Re:Zero", 84, Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	title.add_theme_constant_override("outline_size", 20)
	title.add_theme_color_override("font_shadow_color", Color(0.05, 0.0, 0.12, 0.6))
	title.add_theme_constant_override("shadow_offset_y", 7)
	title.add_theme_constant_override("shadow_outline_size", 20)
	var shader := Shader.new()
	shader.code = TITLE_SHADER
	var material := ShaderMaterial.new()
	material.shader = shader
	title.material = material
	v.add_child(title)
	var sub := _label(tr2("subtitle"), 24, Color("#fbe9ff"))
	sub.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	sub.add_theme_constant_override("outline_size", 10)
	v.add_child(sub)
	if sin_index >= 0:
		v.add_child(_button(tr2("continue"), func(): _play(false), 340, "ui_start"))
	v.add_child(_button(tr2("new"), func(): _show_sins(), 340, "ui_new"))
	v.add_child(_button(tr2("chars"), func(): _show_gallery(0), 340, "ui_chars"))
	v.add_child(_button(tr2("settings"), func(): _show_settings(), 340, "ui_settings"))
	# everything settles in one after another
	var delay := 0.0
	for c in v.get_children():
		c.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(delay)
		tw.tween_property(c, "modulate:a", 1.0, 0.3)
		delay += 0.07

func _show_settings() -> void:
	var v := _overlay(Color("#2b1d3d"))
	v.add_child(_label(tr2("settings"), 40, Color.WHITE))
	v.add_child(_button("%s: %s" % [tr2("language"), LANGS[lang]], func(): lang = (lang + 1) % LANGS.size(); _changed(), 460, "ui_lang"))
	v.add_child(_button("%s: %s" % [tr2("quality"), tr2("high" if high else "low")], func(): high = not high; _changed(), 460, "ui_quality"))
	v.add_child(_button("%s: %d" % [tr2("fps"), fps], func(): fps = {30: 60, 60: 90, 90: 120, 120: 30}.get(fps, 90); _changed(), 460, "ui_fps"))
	v.add_child(_button("%s: %s" % [tr2("music"), tr2("on" if music_on else "off")], func(): music_on = not music_on; _changed(); _music("opening"), 460, "ui_off" if music_on else "ui_on"))
	v.add_child(_button("%s: %s" % [tr2("sound"), tr2("on" if sound_on else "off")], func(): sound_on = not sound_on; _changed(); _sfx("ui_on"), 460, "ui_off"))
	v.add_child(_button(tr2("back"), func(): _show_title(), 460, "ui_back"))

func _changed() -> void:
	_apply_settings()
	_store()
	_show_settings()

func _show_quests() -> void:
	var v := _overlay(Color(0.1, 0.06, 0.15, 0.93))
	v.add_child(_label("%s   ● %d" % [tr2("quests"), Inv.count(inv.bag, "coin")], 34, Color.WHITE))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	for q in Quests.LIST:
		var e: Dictionary = quests.entry(q[0])
		var panel := PanelContainer.new()
		var state := tr2("done") if e.done else "%d/%d   +%d ●" % [e.n, q[2], q[3]]
		var l := _label("%s   %s\n%s" % [loc(q[5]), state, loc(q[6])], 18)
		l.custom_minimum_size = Vector2(560, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(l)
		if e.done:
			panel.modulate = Color(0.7, 1.0, 0.7)
		grid.add_child(panel)
	v.add_child(grid)
	v.add_child(_button(tr2("back"), func(): _close_bag(), 240, "ui_close"))

func _buy(id: String, price: int, upgrade: bool) -> void:
	if (upgrade and id in owned) or not Inv.take(inv.bag, "coin", price):
		_sfx("deny")
		_show_shop(tr2("owned") if upgrade and id in owned else tr2("no_coins"))
		return
	if upgrade:
		owned.append(id)
	else:
		Inv.add(inv.bag, id)
	_sfx("buy")
	quests.event("buy")
	_store()
	_show_shop(tr2("bought"))

func _show_shop(note := "") -> void:
	var v := _overlay(Color(0.1, 0.06, 0.15, 0.93))
	v.add_child(_label("%s   ● %d" % [tr2("shop"), Inv.count(inv.bag, "coin")], 34, Color.WHITE))
	for item in Shop.GOODS:
		var id: String = item[0]
		var price: int = item[1]
		var b := _button("%s  —  %d ●   (%d)\n%s" % [loc(Inv.ITEMS[id].name), price, Inv.count(inv.bag, id), loc(Inv.ITEMS[id].info)], func(): _buy(id, price, false), 760, "")
		b.add_theme_font_size_override("font_size", 19)
		b.icon = load("res://assets/items/%s.png" % id)
		b.expand_icon = true
		v.add_child(b)
	for item in Shop.UPGRADES:
		var id: String = item[0]
		var price: int = item[1]
		var b := _button("%s  —  %s\n%s" % [loc(item[2]), tr2("owned") if id in owned else "%d ●" % price, loc(item[3])], func(): _buy(id, price, true), 760, "")
		b.add_theme_font_size_override("font_size", 19)
		b.icon = load("res://assets/items/%s.png" % id)
		b.expand_icon = true
		v.add_child(b)
	v.add_child(_label(note, 20, Color("#ffe27a")))
	v.add_child(_button(tr2("back"), func(): _close_bag(), 240, "ui_close"))

func _show_gallery(arc: int) -> void:
	var v := _overlay(Color("#2b1d3d"))
	v.add_child(_label(loc(D.ARCS[arc]), 34, Color.WHITE))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 24)
	v.add_child(grid)
	for id in D.ARCS[arc][2]:
		var card := VBoxContainer.new()
		var pic := TextureRect.new()
		var sprite := "res://assets/sprites/%s_front.png" % id
		if ResourceLoader.exists(sprite):
			var part := AtlasTexture.new()
			part.atlas = load(sprite)
			part.region = Rect2(48, 20, 160, 204)
			pic.texture = part
		else:
			pic.texture = load("res://assets/portraits/%s.png" % id)
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(160, 205)
		if arc > 1:
			pic.modulate = Color(0.35, 0.3, 0.45)
		card.add_child(pic)
		card.add_child(_label(loc(D.NAMES[id]) if arc < 2 else "???", 20, Color.WHITE))
		grid.add_child(card)
	if arc > 1:
		v.add_child(_label(tr2("locked"), 22, Color("#f6d79a")))
	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_child(_button("◀", func(): _show_gallery(posmod(arc - 1, D.ARCS.size())), 110, "ui_page"))
	nav.add_child(_button(tr2("back"), func(): _show_title(), 220, "ui_back"))
	nav.add_child(_button("▶", func(): _show_gallery(posmod(arc + 1, D.ARCS.size())), 110, "ui_page"))
	v.add_child(nav)

func _show_sins() -> void:
	var v := _overlay(Color("#2b1d3d"))
	v.add_child(_label(tr2("sin_title"), 40, Color.WHITE))
	var grid := GridContainer.new()
	grid.columns = 2
	for i in D.SINS.size():
		grid.add_child(_button(loc(D.SINS[i]), func(): sin_index = i; _play(true), 300, "ui_sin"))
	v.add_child(grid)
	v.add_child(_button(tr2("back"), func(): _show_title(), 340, "ui_back"))

func _play(fresh: bool) -> void:
	_clear_screen()
	combat.stop()
	arc2.clear_cast()
	daylight.color = Color.WHITE
	_night(false)
	pose(hero, "idle")
	if fresh:
		step = 0
		loops = 0
		energy = 100.0
		clock = 14.0 * 60.0
		coins_found = []
		owned = []
		quests.data = {}
		inv.reset()
		_outside(WAKE)
		_store()
		_refresh()
		busy = true
		hud.visible = false
		stick.enabled = false
		_music("opening")
		await cinema.opening()
		busy = false
		_say("intro")
	elif step == 8:
		_outside(WAKE)
		arc2.start()
	elif step >= 9:
		go("bedroom", World2.AREAS["bedroom"].position + Vector2(330, 480))
		hud.visible = true
		stick.enabled = true
		_refresh()
		if step == 9:
			arc2.start()
	else:
		_outside(WAKE)
		hud.visible = true
		stick.enabled = true
		_refresh()
	if step < 8:
		_music("town")

func following() -> bool:
	return step in [2, 3]

func _outside(at: Vector2) -> void:
	go("capital", at)

func _inside() -> void:
	go("loot", Vector2(4576, 610))

func _refresh() -> void:
	goal.text = loc(D.GOALS[step])
	if loops > 0:
		goal.text += "   (%s %d)" % [tr2("loop"), loops + 1]
	var mb: Button = hud.get_node("MapButton")
	mb.text = tr2("map")
	var qb: Button = hud.get_node("QuestButton")
	qb.text = tr2("quests")
	npcs["emilia"].visible = following() or step == 8
	if step >= 9:
		arc2.populate()
	npcs["puck"].visible = npcs["emilia"].visible
	if following():
		npcs["emilia"].position = player.position + Vector2(-60, 10)
	elif step == 8:
		npcs["emilia"].position = Vector2(1500, 1180)
		pose(npcs["emilia"], "idle")
	npcs["reinhard"].visible = step == 8
	npcs["reinhard"].position = Vector2(1200, 1180)
	npcs["felt"].visible = false
	npcs["rom"].visible = false
	for p in pickups:
		p.node.visible = not p.key in coins_found
	_refresh_hotbar()

func _show_map() -> void:
	var v := _overlay(Color(0.1, 0.06, 0.15, 0.92))
	v.add_child(_label(tr2("map"), 34, Color.WHITE))
	v.add_child(MapView.new(self))
	v.add_child(_button(tr2("back"), func(): _close_bag(), 240, "ui_close"))

func goal_pos() -> Vector2:
	if step >= 9:
		return arc2.goal()
	if area != "capital":
		return Vector2(-1000, -1000)
	match step:
		0, 2, 4:
			return Vector2(1800, 1040)
		1, 6:
			return ALLEY
		3, 5, 7:
			return LOOT_DOOR
		_:
			return Vector2(-1000, -1000)

# ---------- dialogue ----------
func _say(scene: String) -> void:
	lines = D.SCENES[scene]
	scene_name = scene
	line_index = 0
	stick.enabled = false
	hud.visible = false
	_show_line()

# await talk("scene") plays a whole conversation.
func talk(scene: String) -> void:
	_say(scene)
	await dialog_done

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
	line_label = _label(loc([line[1], line[2]]), 27)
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
	var who: String = "emilia" if line[0] in ["girl", "satella"] else ("elsa" if line[0] == "stranger" else line[0])
	var mood: String = D.MOODS.get(scene_name, {}).get(line_index, "neutral")
	var tex: Texture2D = null
	for path in ["res://assets/sprites/%s_face_%s.png" % [who, mood], "res://assets/chars/%s.png" % who]:
		if who != "" and ResourceLoader.exists(path):
			tex = load(path)
			break
	if who != "" and tex == null:
		side.custom_minimum_size.x = 210
	var pic := TextureRect.new()
	pic.texture = tex
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(pic)
	if line[0] != "":
		side.add_child(_label(loc(D.NAMES[line[0]]), 22))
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
	if not busy:
		hud.visible = true
		stick.enabled = true
	dialog_done.emit()

# await ask("key") returns the picked option.
func ask(key: String, extra := "") -> int:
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
		var b := _button(loc(D.CHOICES[key][i]), func(): choose(i), 620, "choice")
		b.custom_minimum_size.y = 50
		v.add_child(b)
	choosing = true
	var picked: int = await chosen
	return picked

func choose(i: int) -> void:
	if not choosing:
		return
	choosing = false
	box.queue_free()
	box = null
	chosen.emit(i)

# ---------- story ----------
func _cutscene(on: bool) -> void:
	busy = on
	hud.visible = not on
	stick.enabled = not on
	cinema.bars(on)

func _advance_story(to: int) -> void:
	step = to
	_sfx("success")
	_music("town" if to < 9 else "emotional")
	_night(false)
	_store()
	_refresh()

func wake_up() -> void:
	# Return by Death: time and belongings rewind to the save point.
	loops += 1
	Inv.take(inv.bag, "insignia")
	Inv.take(inv.chest, "insignia")
	if Inv.count(inv.bag, "phone") + Inv.count(inv.chest, "phone") == 0 and step < 9:
		Inv.add(inv.bag, "phone")
	_night(false)
	if step >= 9 and area == "forest":
		go("forest", World2.AREAS["forest"].position + Vector2(620, 700))
	elif step >= 9:
		go("bedroom", World2.AREAS["bedroom"].position + Vector2(330, 480))
	else:
		_outside(WAKE)
	energy = 100.0
	clock = 14.0 * 60.0
	pose(hero, "idle")

func _spots() -> Array:
	if combat.active:
		return []
	if step >= 9:
		return arc2.spots()
	if area != "capital":
		return []
	var list := [{"id": "chest", "pos": Vector2(1130, 830)}, {"id": "vendor", "pos": Vector2(1800, 1060)},
		{"id": "veg", "pos": Vector2(1290, 1030)}, {"id": "cloth", "pos": Vector2(1320, 1330)}, {"id": "well", "pos": Vector2(770, 900)},
		{"id": "loot", "pos": LOOT_DOOR}, {"id": "sign", "pos": Vector2(1400, 900)}]
	if step == 8:
		list += [{"id": "emilia", "pos": Vector2(1500, 1180)}, {"id": "reinhard", "pos": Vector2(1200, 1180)}]
	return list

func _near() -> Dictionary:
	var best := {}
	var dist := 96.0
	for s in _spots():
		var d: float = player.position.distance_to(s.pos)
		if d < dist:
			dist = d
			best = s
	return best

func _interact() -> void:
	if combat.active:
		combat.attack()
		return
	var spot := _near()
	if busy or spot.is_empty() or not lines.is_empty() or is_instance_valid(screen) or is_instance_valid(box):
		return
	_sfx({"loot": "door", "door": "door", "chest": "chest", "shop": "ui_shop", "cloth": "ui_shop", "clean": "sweep", "bed": "sleep"}.get(spot.id, "talk"))
	pose(hero, "idle")
	if step >= 9:
		arc2.interact(spot)
		return
	match spot.id:
		"chest":
			quests.event("chest")
			_show_chest()
		"cloth":
			_show_shop()
		"vendor":
			quests.event("vendor")
			if step == 0:
				await talk("money")
				_advance_story(1)
			elif step == 2:
				await talk("vendor")
				_advance_story(3)
			elif step == 4:
				await talk("vendor_again")
				_advance_story(5)
			elif Inv.take(inv.bag, "coin", 2):
				Inv.add(inv.bag, "appa")
				quests.event("buy")
				_store()
				await talk("buy")
				_refresh_hotbar()
			else:
				_say("vendor_idle")
		"loot":
			match step:
				3:
					cinema.first_visit()
				5:
					cinema.second_visit()
				7:
					cinema.final_visit()
				_:
					_say("locked_door")
		"emilia":
			_say("after")
		"reinhard":
			_say("reinhard")
		_:
			_say(spot.id)

# ---------- loop ----------
func _input(event: InputEvent) -> void:
	# A second finger can press the button while the first one holds the joystick.
	if event is InputEventScreenTouch and event.pressed and event.index > 0 and action.is_visible_in_tree() and action.get_global_rect().has_point(event.position):
		_interact()

func _physics_process(delta: float) -> void:
	_animate(delta)
	if busy:
		return
	combat.tick(delta)
	var dir := Vector2.ZERO
	if hud.visible:
		dir = Input.get_vector("left", "right", "up", "down")
		if stick.vector != Vector2.ZERO:
			dir = stick.vector
	# A light push walks, a full push runs.
	var running := dir.length() > 0.75 and energy > 1.0
	if running:
		energy = maxf(0.0, energy - delta * (2.0 if "shoes" in owned else 4.0))
	else:
		energy = minf(100.0, energy + delta * (5.0 if dir == Vector2.ZERO else 2.0))
	player.velocity = dir.normalized() * (RUN if running else WALK) if dir != Vector2.ZERO else Vector2.ZERO
	player.move_and_slide()
	if dir != Vector2.ZERO:
		step_clock += delta
		if step_clock > (0.26 if running else 0.4):
			step_clock = 0.0
			_sfx("step")
			walk_dust += 1.0
			if running or (high and int(walk_dust) % 2 == 0):
				cinema.dust(player.position)
		face(hero, dir, 14.0 if running else 8.0, running)
	elif hero.get_meta("pose").begins_with("walk") or hero.get_meta("pose") == "run":
		rest(hero)
	if following() and area == "capital":
		_follow(delta)
	if hud.visible and lines.is_empty() and step in [1, 6] and player.position.distance_to(ALLEY) < 110.0:
		cinema.alley()

func _follow(delta: float) -> void:
	var e: Node2D = npcs["emilia"]
	var to := player.position - e.position
	if to.length() > 600.0:
		e.position = player.position + Vector2(-50, 0)
	elif to.length() > 78.0:
		var fast := to.length() > 170.0
		e.position += to.normalized() * (RUN if fast else WALK) * delta
		face(e, to, 12.0 if fast else 8.0)
	else:
		rest(e)

func _animate(delta: float) -> void:
	idle_time += delta
	actors = actors.filter(func(a): return is_instance_valid(a))
	for a in actors:
		var s: Sprite2D = a.get_child(1)
		var speed: float = a.get_meta("speed", 0.0)
		var base: float = a.get_meta("size") * 0.5
		if speed > 0.0:
			var t: float = a.get_meta("clock", 0.0) + delta * speed * maxf(1.0, s.hframes / 4.5)
			a.set_meta("clock", t)
			s.frame = int(t) % s.hframes
			s.position.y = -absf(sin(t * PI / 2.0)) * 3.0
			s.scale.y = base
		else:
			# Standing characters breathe gently instead of flipping between angles.
			s.position.y = 0.0
			var breathe := 0.0 if a.get_meta("pose") == "fall" else sin(idle_time * 2.6 + a.get_meta("phase")) * 0.012
			s.scale.y = base * (1.0 + breathe)
	var puck: Node2D = npcs["puck"]
	if following() and area == "capital" and not busy:
		puck.position = puck.position.lerp(npcs["emilia"].position + Vector2(-46, -6), minf(1.0, delta * 5.0))
	puck.get_child(1).position.y = -34.0 + sin(idle_time * 3.0) * 7.0

func _process(delta: float) -> void:
	if not lines.is_empty() and is_instance_valid(line_label) and line_label.visible_characters >= 0:
		typing += delta * 45.0
		line_label.visible_characters = int(typing)
		if int(typing) / 3 != last_blip:
			last_blip = int(typing) / 3
			_sfx("blip")
		if typing >= line_label.get_total_character_count():
			line_label.visible_characters = -1
	effects.visible = high
	vignette.visible = high and hud.visible
	if folk != null:
		folk.step(delta)
	if arc2 != null and step >= 9:
		arc2.tick(delta)
	for c in clouds:
		c.visible = high and area == "capital"
		c.position.x = wrapf(c.position.x + delta * 14.0, -200.0, MAP.x * T + 200.0)
	var aim := goal_pos()
	marker.visible = hud.visible and aim.x > 0
	marker.position = aim + Vector2(-9, -190 + sin(idle_time * 5.0) * 8.0)
	if hud.visible:
		clock = minf(clock + delta, 23.0 * 60.0)
		for p in pickups:
			p.node.position.y = p.pos.y + sin(idle_time * 4.0 + p.key) * 4.0
			if p.node.visible and player.position.distance_to(p.pos) < 40.0 and Inv.add(inv.bag, p.id):
				coins_found.append(p.key)
				p.node.visible = false
				_sfx("coin")
				quests.event("pickup")
				_toast("+1 " + loc(Inv.ITEMS[p.id].name))
				_store()
				_refresh_hotbar()
		clock_label.text = "%s 1  %02d:%02d\n● %d" % [tr2("day"), int(clock) / 60, int(clock) % 60 / 10 * 10, Inv.count(inv.bag, "coin")]
		energy_bar.size = Vector2(20, 202.0 * energy / 100.0)
		energy_bar.position.y = 206.0 - energy_bar.size.y
		energy_bar.color = Color("#d9534f").lerp(Color("#3ddc55"), energy / 100.0)
		if not night:
			var dusk := clampf((clock - 17.0 * 60.0) / 180.0, 0.0, 1.0)
			daylight.color = Color.WHITE.lerp(Color(0.72, 0.62, 0.85), dusk)
	var spot := _near()
	action.visible = hud.visible and (combat.active or not spot.is_empty())
	if action.visible:
		var key: String = spot.get("label", "open" if spot.get("id") == "chest" else ("enter" if spot.get("id") == "loot" else ("shop" if spot.get("id") == "cloth" else "talk")))
		action.text = tr2("hit" if combat.active else key)
	if Input.is_action_just_pressed("act"):
		if not lines.is_empty():
			_advance()
		elif hud.visible:
			if combat.active:
				combat.attack()
			else:
				_interact()
