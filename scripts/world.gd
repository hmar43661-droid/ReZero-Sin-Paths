extends RefCounted
# Builds the capital and the inside of the Loot House.

var g: Node2D
var grounds: Array = []      # [Rect2, Color] in pixels, for the map screen
var buildings: Array = []    # [Rect2, Color]
var winds := {}

const SWAY := {"tree": [4.0, 0.34], "pine2": [3.0, 0.2], "fern": [1.5, 0.1], "pine": [3.0, 0.2], "bush": [1.5, 0.3], "hedge": [1.0, 0.3], "flowerbed": [1.6, 0.35],
	"flower0": [2.0, 0.1], "flower1": [2.0, 0.1], "flower2": [2.0, 0.1], "planter": [1.2, 0.4], "planter2": [1.2, 0.4], "banner": [2.0, 0.0]}
const COLORS := {"plaza": Color("#c4c2cc"), "path": Color("#d9bd8a"), "slum": Color("#8b6f55"), "water": Color("#3f8fc4")}
const HOUSE_COLORS := {"house_inn": Color("#b5473a"), "house_shop": Color("#48679a"), "house_bakery": Color("#c9783a"),
	"house_guard": Color("#4b6b58"), "house_blue": Color("#355a7a"), "house_rose": Color("#8a3f5a"), "house_green": Color("#5f7a3a"),
	"house_slum": Color("#5e5048"), "house_slum2": Color("#4e4a50"), "house_loot": Color("#f2b134")}

func _init(game: Node2D) -> void:
	g = game

func _rect(tex: String, r: Rect2, z := -10) -> TextureRect:
	var t := TextureRect.new()
	t.texture = g._tex(tex)
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.position = r.position
	t.size = r.size
	t.z_index = z
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(t)
	return t

func ground(tex: String, x: int, y: int, w: int, h: int, z := -10) -> void:
	var r := Rect2(x * 48, y * 48, w * 48, h * 48)
	_rect(tex, r, z)
	grounds.append([r, COLORS[tex]])

func solid(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.position = pos
	body.add_child(shape)
	g.world.add_child(body)

# Things fixed to a wall or lying flat cast no ground shadow.
const FLAT := ["wall", "painting", "painting2", "mwindow", "window_in", "door", "mdoor", "chandelier", "sconce", "shelf",
	"flower0", "flower1", "flower2", "banner", "castle", "facade", "field_cab", "field_wheat", "pans", "mansion_flat", "rug", "rug_round", "dirt", "hole", "circle", "carpet", "bridge"]

func _shadow(holder: Node2D, width: float) -> void:
	var shade := Sprite2D.new()
	shade.texture = g._tex("shadow")
	shade.scale = Vector2(width * 1.25 / 96.0, clampf(width * 0.34, 12.0, 70.0) / 32.0)
	shade.position = Vector2(width * 0.05, -3)
	holder.add_child(shade)

func prop(tex: String, x: float, y: float, block := Vector2.ZERO) -> Node2D:
	var holder := Node2D.new()
	holder.position = Vector2(x, y)
	var s := Sprite2D.new()
	s.texture = g._tex(tex)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	if tex not in FLAT:
		_shadow(holder, s.texture.get_width())
	if SWAY.has(tex):
		s.material = wind(tex)
	holder.add_child(s)
	g.world.add_child(holder)
	if block != Vector2.ZERO:
		solid(Vector2(x, y - block.y / 2.0), block)
	return holder

func wind(tex: String) -> ShaderMaterial:
	if not winds.has(tex):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/sway.gdshader")
		m.set_shader_parameter("amp", SWAY[tex][0])
		m.set_shader_parameter("hold", SWAY[tex][1])
		winds[tex] = m
	return winds[tex]

func water(r: Rect2, z := -9) -> void:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.z_index = z
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/water.gdshader")
	m.set_shader_parameter("top", r.position.y)
	m.set_shader_parameter("bottom", r.end.y)
	c.material = m
	g.add_child(c)
	for y in [r.position.y - 6, r.end.y - 2]:
		var bank := ColorRect.new()
		bank.color = Color("#6d5a48")
		bank.position = Vector2(r.position.x, y)
		bank.size = Vector2(r.size.x, 8)
		bank.z_index = z
		bank.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.add_child(bank)

func house(tex: String, x: float, y: float) -> void:
	var t: Texture2D = g._tex(tex)
	var w := t.get_width()
	prop(tex, x, y, Vector2(w - 24, 120))
	buildings.append([Rect2(x - w / 2.0, y - 150, w, 150), HOUSE_COLORS[tex]])
	for dx in [-w / 2.0 + 62, w / 2.0 - 62]:
		glow(Vector2(x + dx, y - 70), 70)
	if not tex.begins_with("house_slum") and tex != "house_loot":
		for dx in [-w / 2.0 + 16, w / 2.0 - 16]:
			prop("plant", x + dx, y + 8)

func glow(pos: Vector2, radius: int) -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.8, 0.4, 0.5))
	gradient.set_color(1, Color(1.0, 0.8, 0.4, 0.0))
	var t := GradientTexture2D.new()
	t.gradient = gradient
	t.width = radius * 2
	t.height = radius * 2
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	var s := Sprite2D.new()
	s.texture = t
	s.position = pos
	s.z_index = 5
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = m
	s.visible = false
	g.add_child(s)
	g.glows.append(s)

# A dark strip that fades away from the edge of a wall.
func shade_edge(r: Rect2, side := "top") -> void:
	var p := Polygon2D.new()
	p.texture = g._tex("ao")
	var a := r.position
	var b := Vector2(r.end.x, r.position.y)
	var c := r.end
	var d := Vector2(r.position.x, r.end.y)
	p.polygon = PackedVector2Array([a, b, c, d])
	var full := PackedVector2Array([Vector2(0, 0), Vector2(8, 0), Vector2(8, 64), Vector2(0, 64)])
	if side == "left":
		full = PackedVector2Array([Vector2(0, 0), Vector2(0, 64), Vector2(8, 64), Vector2(8, 0)])
	elif side == "right":
		full = PackedVector2Array([Vector2(0, 64), Vector2(0, 0), Vector2(8, 0), Vector2(8, 64)])
	p.uv = full
	p.z_index = -15
	g.add_child(p)

func shaft(top: Vector2, width: float, length: float, slant := 60.0, warm := Color(1.0, 0.93, 0.72)) -> void:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([top + Vector2(-width / 2, 0), top + Vector2(width / 2, 0),
		top + Vector2(width * 0.8 + slant, length), top + Vector2(-width * 0.8 + slant, length)])
	var clear := Color(warm, 0.0)
	p.vertex_colors = PackedColorArray([Color(warm, 0.2), Color(warm, 0.2), clear, clear])
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = m
	p.z_index = -13
	g.add_child(p)

func particles(pos: Vector2, color: Color, amount: int, life: float, gravity: Vector2, spread: Vector2, speed: float, dot: float) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = spread
	p.direction = Vector2(0, -1)
	p.spread = 40.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = gravity
	p.scale_amount_min = dot * 0.6
	p.scale_amount_max = dot
	p.color = color
	p.z_index = 6
	g.effects.add_child(p)

func _grass(size: Vector2) -> void:
	# One 8x8 patch of mixed grass, repeated across the map.
	var patch := Image.create(384, 384, false, Image.FORMAT_RGBA8)
	for y in 8:
		for x in 8:
			var img: Image = g._tex("grass%d" % (3 if randf() < 0.07 else randi() % 3)).get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			patch.blit_rect(img, Rect2i(0, 0, 48, 48), Vector2i(x * 48, y * 48))
	var t := _rect("grass0", Rect2(Vector2.ZERO, size), -20)
	t.texture = ImageTexture.create_from_image(patch)

func build() -> void:
	var size := Vector2(g.MAP) * 48.0
	g.effects = Node2D.new()
	g.effects.z_index = 6
	g.add_child(g.effects)
	_grass(size)
	# roads, square, alley and slums
	ground("path", 0, 20, 64, 4)
	ground("path", 30, 8, 4, 40)
	ground("path", 23, 17, 18, 12)
	ground("slum", 2, 29, 20, 4)
	ground("path", 9, 24, 3, 5)
	ground("slum", 45, 26, 19, 13)
	ground("path", 34, 30, 11, 3)
	ground("path", 8, 12, 22, 3)
	ground("path", 34, 12, 22, 3)
	water(Rect2(0, 39 * 48, size.x, 144))
	grounds.append([Rect2(0, 39 * 48, size.x, 144), Color("#3f8fc4")])
	ground("plaza", 23, 17, 18, 12, -9)
	_rect("bridge", Rect2(1440, 1872, 192, 144), -8)
	for side in [[0, 1440], [1632, size.x]]:
		solid(Vector2((side[0] + side[1]) / 2.0, 1944), Vector2(side[1] - side[0], 120))
	solid(Vector2(size.x / 2, -20), Vector2(size.x, 40))
	solid(Vector2(size.x / 2, size.y + 20), Vector2(size.x, 40))
	solid(Vector2(-20, size.y / 2), Vector2(40, size.y))
	solid(Vector2(size.x + 20, size.y / 2), Vector2(40, size.y))

	# the royal castle on the north side
	prop("castle", 1536, 470, Vector2(900, 150))
	buildings.append([Rect2(1056, 30, 960, 440), Color("#c2c8d8")])
	for i in 20:
		if i < 6 or i > 13:
			prop("wall", 24 + i * 48 + (i / 14) * 1440, 470, Vector2(48, 30))
	# upper town
	for h in [["house_inn", 500], ["house_blue", 920], ["house_rose", 2150], ["house_shop", 2560], ["house_green", 2900]]:
		house(h[0], h[1], 560)
	for h in [["house_bakery", 260], ["house_green", 760], ["house_shop", 1110], ["house_inn", 1980], ["house_guard", 2440], ["house_rose", 2880]]:
		house(h[0], h[1], 930)
	# west side and the alley between old houses
	house("house_guard", 1010, 1340)
	house("house_bakery", 170, 1310)
	house("house_slum", 420, 1340)
	house("house_slum2", 750, 1340)
	for x in [170, 520, 860]:
		house("house_slum2" if x == 520 else "house_slum", x, 1750)
	# south-east of the square
	house("house_blue", 2030, 1360)
	house("house_rose", 1900, 1760)
	house("house_inn", 1140, 1780)
	# slums
	house("house_slum", 2250, 1330)
	house("house_slum2", 2900, 1330)
	house("house_loot", 2640, 1560)
	house("house_slum", 2300, 1790)
	house("house_slum2", 2900, 1790)
	for x in [300, 800, 2100, 2750]:
		house("house_green" if x % 500 == 100 else "house_inn", x, 2230)

	prop("fountain", 1536, 1120, Vector2(130, 70))
	for p in [[1450, 1135], [1622, 1135], [1450, 1070], [1622, 1070]]:
		prop("plant", p[0], p[1])
	prop("stall", 1800, 1020, Vector2(200, 60))
	prop("stall_veg", 1290, 990, Vector2(160, 50))
	prop("stall_cloth", 1320, 1300, Vector2(160, 50))
	prop("stall_pot", 1760, 1330, Vector2(160, 50))
	prop("well", 770, 870, Vector2(70, 40))
	prop("signpost", 1400, 870, Vector2(20, 16))
	prop("chest", 1130, 810, Vector2(54, 24))
	for p in [[1950, 1060], [2560, 1620], [1180, 1330], [380, 1010]]:
		prop("cart", p[0], p[1], Vector2(110, 40))
	for p in [[1416, 560], [1656, 560], [1416, 800], [1656, 800], [2240, 560], [830, 560]]:
		prop("banner", p[0], p[1], Vector2(16, 10))
	for p in [[1400, 1005], [1670, 1005], [1400, 1210], [1670, 1210], [1400, 700], [1670, 700], [1400, 1560], [1670, 1560], [640, 950], [2200, 960], [2700, 960], [240, 950]]:
		prop("lamp", p[0], p[1], Vector2(14, 10))
		glow(Vector2(p[0], p[1] - 90), 110)
	for p in [[1390, 1150], [1690, 1150]]:
		prop("bench", p[0], p[1], Vector2(70, 18))
	for p in [[1650, 1000], [1935, 990], [1220, 960], [330, 1420], [690, 1420], [2480, 1590], [2800, 1570], [2170, 1350]]:
		prop("barrel", p[0], p[1], Vector2(32, 18))
	for p in [[240, 1430], [870, 1425], [2420, 1620], [2380, 1600], [2850, 1680], [2950, 1500], [2200, 1500]]:
		prop("crate", p[0], p[1], Vector2(44, 30))
	for i in 12:
		prop("fence", 1960 + i * 48, 1140, Vector2(48, 12))
		prop("fence", 80 + i * 48, 1900 - 46, Vector2(48, 12))

	# trees, bushes and flowers on free grass
	var taken: Array = []
	for r in grounds:
		taken.append(r[0].grow(36))
	for b in buildings:
		taken.append(b[0].grow(50))
	var placed := 0
	var trees := 0
	var tries := 0
	while placed < 420 and tries < 6000:
		tries += 1
		var p := Vector2(randf_range(40, size.x - 40), randf_range(80, size.y - 20))
		if taken.any(func(r): return r.has_point(p)):
			continue
		placed += 1
		if trees < 75 and placed % 4 == 0:
			trees += 1
			prop("tree", p.x, p.y, Vector2(30, 20))
			if trees % 5 == 0:
				particles(p + Vector2(0, -130), Color(0.55, 0.8, 0.3, 0.9), 6, 6.0, Vector2(12, 14), Vector2(50, 30), 16.0, 5.0)
			taken.append(Rect2(p - Vector2(60, 40), Vector2(120, 80)))
		else:
			prop("bush" if placed % 6 == 0 else "flower%d" % (placed % 3), p.x, p.y)

	g._pickup_all([Vector2(1180, 700), Vector2(2000, 1180), Vector2(660, 1140), Vector2(1700, 660), Vector2(2760, 1180), Vector2(200, 1500), Vector2(1100, 1500), Vector2(2400, 2100)],
		[Vector2(130, 740), Vector2(3000, 700), Vector2(900, 2080), Vector2(2040, 1600)])

	particles(Vector2(1536, 1050), Color("#cdeeff"), 40, 0.8, Vector2(0, 260), Vector2(4, 2), 110.0, 5.0)
	particles(Vector2(1536, 1000), Color(1.0, 0.72, 0.8, 0.85), 70, 9.0, Vector2(9, 6), Vector2(1500, 800), 14.0, 5.0)
	for i in 7:
		var c := Sprite2D.new()
		c.texture = g._tex("cloud")
		c.position = Vector2(i * 470, 200 + (i % 3) * 700)
		c.z_index = 7
		g.add_child(c)
		g.clouds.append(c)
	g.daylight = CanvasModulate.new()
	g.add_child(g.daylight)
	_room()

func _room() -> void:
	var r: Rect2 = g.ROOM
	var dark := ColorRect.new()
	dark.color = Color("#140d0a")
	dark.position = r.position - Vector2(600, 400)
	dark.size = r.size + Vector2(1200, 800)
	dark.z_index = -21
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(dark)
	_rect("floor", Rect2(r.position, r.size), -19)
	_rect("iwall", Rect2(r.position, Vector2(r.size.x, 192)), -18)
	solid(Vector2(r.get_center().x, 120), Vector2(r.size.x, 190))
	solid(Vector2(r.get_center().x, r.end.y + 20), Vector2(r.size.x, 40))
	solid(Vector2(r.position.x - 20, r.get_center().y), Vector2(40, r.size.y))
	solid(Vector2(r.end.x + 20, r.get_center().y), Vector2(40, r.size.y))
	shade_edge(Rect2(r.position.x, 192, r.size.x, 56))
	shade_edge(Rect2(r.position.x, 192, 44, r.size.y - 192), "left")
	shade_edge(Rect2(r.end.x - 44, 192, 44, r.size.y - 192), "right")
	for x in [4420, 4730]:
		shaft(Vector2(x, 160), 66, 340, 70.0, Color(1.0, 0.72, 0.45))
	for x in [4330, 4640, 4990]:
		prop("sconce", x, 150)
		glow(Vector2(x, 122), 80)
		g.glows.back().modulate.a = 0.4
		g.glows.back().add_to_group("room_lamps")
	prop("painting2", 4560, 140)
	var rug := prop("rug", 4576, 560)
	rug.z_index = -5
	for x in [4090, 4230, 4920]:
		prop("shelf", x, 236, Vector2(130, 30))
	prop("window_in", 4420, 150)
	prop("window_in", 4730, 150)
	prop("door", 5060, 196)
	prop("counter", 4840, 372, Vector2(280, 40))
	for p in [[4230, 440], [4320, 600]]:
		prop("table", p[0], p[1], Vector2(100, 40))
		prop("stool", p[0] - 80, p[1] + 6)
		prop("stool", p[0] + 80, p[1] + 6)
	prop("loot", 4090, 640, Vector2(100, 30))
	prop("loot", 5070, 600, Vector2(100, 30))
	for p in [[4040, 300], [4044, 370], [5110, 300]]:
		prop("barrel", p[0], p[1], Vector2(32, 18))
	for p in [[4980, 650], [4038, 500], [5112, 430]]:
		prop("crate", p[0], p[1], Vector2(44, 30))
	for p in [[4700, 344], [4230, 408], [5010, 346]]:
		prop("candle", p[0], p[1])
		glow(Vector2(p[0], p[1] - 40), 120)
		g.glows.back().modulate.a = 0.45
