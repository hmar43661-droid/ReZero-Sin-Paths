extends RefCounted
# Roswaal mansion, Arlam village and the forest around it.

const AREAS := {
	"capital": Rect2(0, 0, 3072, 2304),
	"loot": Rect2(4000, 0, 1152, 672),
	"bedroom": Rect2(0, 3000, 1152, 672),
	"hall": Rect2(2000, 3000, 1920, 672),
	"dining": Rect2(4600, 3000, 1152, 672),
	"library": Rect2(6400, 3000, 1152, 672),
	"garden": Rect2(0, 4600, 1920, 1248),
	"village": Rect2(2600, 4600, 2112, 1392),
	"forest": Rect2(5400, 4600, 2112, 1392),
	"kitchen": Rect2(8200, 3000, 1152, 672),
	"cliff": Rect2(8200, 4600, 1536, 960),
}
const ROOMS := ["loot", "bedroom", "hall", "dining", "library", "kitchen"]
# from -> to -> [door position, arrival position], both relative to their area
const DOORS := {
	"bedroom": {"hall": [Vector2(900, 236), Vector2(220, 300)]},
	"hall": {"bedroom": [Vector2(220, 236), Vector2(900, 300)], "dining": [Vector2(640, 236), Vector2(576, 300)],
		"library": [Vector2(1150, 236), Vector2(576, 300)], "kitchen": [Vector2(1660, 236), Vector2(576, 560)], "garden": [Vector2(960, 640), Vector2(960, 560)]},
	"dining": {"hall": [Vector2(576, 236), Vector2(640, 300)]},
	"library": {"hall": [Vector2(576, 236), Vector2(1150, 300)]},
	"kitchen": {"hall": [Vector2(576, 650), Vector2(1660, 300)]},
	"cliff": {"garden": [Vector2(1490, 720), Vector2(150, 816)]},
	"garden": {"cliff": [Vector2(50, 816), Vector2(1390, 720)], "hall": [Vector2(960, 470), Vector2(960, 580)], "village": [Vector2(1870, 800), Vector2(150, 720)]},
	"village": {"garden": [Vector2(60, 720), Vector2(1780, 800)], "forest": [Vector2(2050, 720), Vector2(150, 720)]},
	"forest": {"village": [Vector2(60, 720), Vector2(1960, 720)]},
}

var s: RefCounted   # the capital builder, reused for its helpers
var g: Node2D

func _init(scenery: RefCounted) -> void:
	s = scenery
	g = scenery.g

func _o(area: String) -> Vector2:
	return AREAS[area].position

func _prop(area: String, tex: String, x: float, y: float, block := Vector2.ZERO) -> Node2D:
	var p := _o(area) + Vector2(x, y)
	return s.prop(tex, p.x, p.y, block)

func _flat(area: String, tex: String, r: Rect2, z := -17) -> void:
	s._rect(tex, Rect2(_o(area) + r.position, r.size), z)

func _edges(r: Rect2, top: float) -> void:
	s.solid(Vector2(r.get_center().x, r.position.y + top / 2.0), Vector2(r.size.x, top))
	s.solid(Vector2(r.get_center().x, r.end.y + 20), Vector2(r.size.x, 40))
	s.solid(Vector2(r.position.x - 20, r.get_center().y), Vector2(40, r.size.y))
	s.solid(Vector2(r.end.x + 20, r.get_center().y), Vector2(40, r.size.y))

func _backdrop(area: String, color: Color) -> void:
	var r: Rect2 = AREAS[area]
	var c := ColorRect.new()
	c.color = color
	c.position = r.position - Vector2(200, 200)
	c.size = r.size + Vector2(400, 440)
	c.z_index = -21
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(c)

func _light(area: String, x: float, y: float, radius := 130, power := 0.45) -> void:
	s.glow(_o(area) + Vector2(x, y), radius)
	g.glows.back().modulate.a = power
	g.glows.back().add_to_group("room_lamps")

func _room(area: String, floor_tex: String) -> void:
	var r: Rect2 = AREAS[area]
	_backdrop(area, Color("#120c18"))
	s._rect(floor_tex, r, -19)
	s._rect("mwall", Rect2(r.position, Vector2(r.size.x, 192)), -18)
	# the floor carries on, dimmed, under the dialogue box instead of a black gap
	var below: TextureRect = s._rect(floor_tex, Rect2(r.position.x, r.end.y, r.size.x, 240), -20)
	below.modulate = Color(0.42, 0.36, 0.45)
	var ledge := ColorRect.new()
	ledge.color = Color("#3a2230")
	ledge.position = Vector2(r.position.x, r.end.y)
	ledge.size = Vector2(r.size.x, 14)
	ledge.z_index = -19
	ledge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(ledge)
	_edges(r, 210)
	var o := r.position
	s.shade_edge(Rect2(o.x, o.y + 192, r.size.x, 56))
	s.shade_edge(Rect2(o.x, o.y + 192, 48, r.size.y - 192), "left")
	s.shade_edge(Rect2(o.x + r.size.x - 48, o.y + 192, 48, r.size.y - 192), "right")
	for target in DOORS[area]:
		var at: Vector2 = DOORS[area][target][0]
		if at.y < 300:
			_prop(area, "mdoor", at.x, 200)
		else:
			_flat(area, "carpet", Rect2(at.x - 64, at.y - 20, 128, minf(52.0, r.size.y - at.y + 20.0)), -16)

func build() -> void:
	# Subaru's room
	_room("bedroom", "parquet")
	_prop("bedroom", "bed", 300, 420, Vector2(130, 130))
	_prop("bedroom", "wardrobe", 90, 262, Vector2(100, 30))
	_prop("bedroom", "desk", 620, 270, Vector2(140, 40))
	_prop("bedroom", "chair", 620, 330)
	_prop("bedroom", "mwindow", 470, 168)
	_prop("bedroom", "mwindow", 760, 168)
	_prop("bedroom", "painting", 300, 120)
	_flat("bedroom", "carpet", Rect2(500, 430, 320, 160))
	_light("bedroom", 620, 240)
	# the long corridor
	_room("hall", "parquet")
	_flat("hall", "carpet", Rect2(0, 340, 1920, 96))
	for x in [420, 880, 1400]:
		_prop("hall", "mwindow", x, 170)
		_light("hall", x, 150, 110, 0.3)
	_prop("hall", "painting", 1540, 120)
	_prop("hall", "painting", 80, 120)
	for x in [420, 1400]:
		_prop("hall", "chandelier", x, 90).z_index = 4
	for p in [[60, 620], [1860, 620], [1860, 260]]:
		_prop("hall", "flowerbed", p[0], p[1], Vector2(120, 30))
	# dining room
	_room("dining", "parquet")
	_flat("dining", "carpet", Rect2(230, 300, 700, 250))
	_prop("dining", "longtable", 576, 470, Vector2(370, 80))
	for x in [420, 498, 576, 654, 732]:
		_prop("dining", "chair", x, 374)
	for x in [200, 960]:
		_prop("dining", "mwindow", x, 170)
		_prop("dining", "flowerbed", x, 640, Vector2(120, 30))
	_prop("dining", "painting", 380, 130)
	_prop("dining", "chandelier", 576, 120).z_index = 4
	_light("dining", 576, 440, 230, 0.35)
	# the forbidden library
	_room("library", "lfloor")
	_flat("library", "circle", Rect2(432, 340, 288, 288), -16)
	for x in [80, 230, 380, 772, 922, 1072]:
		_prop("library", "bookshelf", x, 262, Vector2(140, 40))
	for p in [[90, 470], [1060, 470], [90, 640], [1060, 640]]:
		_prop("library", "bookshelf", p[0], p[1], Vector2(140, 40))
	for p in [[300, 620], [860, 380], [880, 640], [260, 390]]:
		_prop("library", "bookpile", p[0], p[1], Vector2(60, 20))
	_prop("library", "desk", 576, 380, Vector2(140, 40))
	for x in [280, 576, 870]:
		_light("library", x, 300, 150, 0.4)
	_light("library", 576, 490, 190, 0.35)
	_decorate()
	_kitchen()
	_cliff()
	_garden()
	_village()
	_forest()

# Plants, lamps, pictures and window light. Nothing here blocks the way.
func _decorate() -> void:
	for w in [["bedroom", 470], ["bedroom", 760], ["hall", 420], ["hall", 880], ["hall", 1400], ["dining", 200], ["dining", 960]]:
		s.shaft(_o(w[0]) + Vector2(w[1], 170), 74, 330)
	# bedroom
	_flat("bedroom", "rug_round", Rect2(170, 440, 240, 132), -16)
	_prop("bedroom", "chest", 190, 300)
	_prop("bedroom", "plant", 1090, 290)
	_prop("bedroom", "vase", 1090, 640)
	_prop("bedroom", "painting2", 610, 130)
	_prop("bedroom", "sconce", 200, 150)
	_light("bedroom", 200, 130, 90, 0.4)
	# corridor
	for x in [330, 535, 775, 1290, 1520, 1780]:
		_prop("hall", "plant" if x % 2 == 0 else "vase", x, 244)
	for x in [1010, 1270, 1800]:
		_prop("hall", "armor", x, 232)
	for x in [130, 310, 750, 1060, 1500]:
		_prop("hall", "sconce", x, 140)
		_light("hall", x, 112, 75, 0.45)
	_prop("hall", "painting2", 1010, 130)
	_prop("hall", "painting2", 1270, 130)
	# dining room
	_prop("dining", "fireplace", 810, 240, Vector2(130, 30))
	_light("dining", 810, 220, 140, 0.55)
	_prop("dining", "plant", 70, 260)
	_prop("dining", "plant", 1085, 260)
	_prop("dining", "armor", 280, 234)
	_prop("dining", "painting2", 710, 130)
	_prop("dining", "vase", 90, 480)
	_prop("dining", "vase", 1062, 480)
	# library
	_flat("library", "rug_round", Rect2(60, 530, 220, 121), -16)
	for x in [480, 672]:
		_prop("library", "sconce", x, 140)
		_light("library", x, 112, 100, 0.45)
	_prop("library", "plant", 690, 250)
	_prop("library", "vase", 465, 250)
	for a in ["hall", "dining", "library", "bedroom"]:
		var r: Rect2 = AREAS[a]
		s.particles(r.get_center() + Vector2(0, 40), Color(1.0, 0.95, 0.75, 0.35) if a != "library" else Color(0.78, 0.65, 1.0, 0.5),
			22, 7.0, Vector2(2, 3), Vector2(r.size.x / 2.0 - 60, 180), 8.0, 3.5)

func _garden() -> void:
	var r: Rect2 = AREAS["garden"]
	_backdrop("garden", Color("#4f8a42"))
	s._rect("grass0", r, -19)
	_flat("garden", "path", Rect2(864, 432, 192, 816))
	_flat("garden", "path", Rect2(0, 768, 1920, 96))
	_edges(r, 430)
	_prop("garden", "mansion", 960, 448)
	for i in 8:
		_prop("garden", "hedge", 96 + i * 96, 620, Vector2(96, 30))
		_prop("garden", "hedge", 1150 + i * 96, 620, Vector2(96, 30))
	for p in [[240, 760], [500, 760], [240, 960], [500, 960], [1400, 980], [1650, 980]]:
		_prop("garden", "flowerbed", p[0], p[1], Vector2(130, 40))
	_prop("garden", "gazebo", 380, 1180, Vector2(160, 30))
	_prop("garden", "fountain", 1400, 720, Vector2(130, 60))
	_prop("garden", "gate", 1840, 770)
	_prop("garden", "stall_cloth", 660, 772, Vector2(150, 40))
	for y in [900, 1060, 1210]:
		for x in [840, 1080]:
			_prop("garden", "lamp", x, y, Vector2(14, 10))
			_light("garden", x, y - 90, 90, 0.4)
	for x in [760, 1160]:
		_prop("garden", "bench", x, 1000, Vector2(70, 18))
	for p in [[800, 480], [1120, 480], [700, 480], [1220, 480]]:
		_prop("garden", "vase", p[0], p[1])
	for p in [[320, 800], [420, 800], [320, 1000], [420, 1000], [1320, 1020], [1480, 1020], [1570, 1020]]:
		_prop("garden", "bush", p[0], p[1])
	if g.high:
		s.particles(_o("garden") + Vector2(960, 900), Color(1.0, 0.75, 0.85, 0.85), 40, 8.0, Vector2(10, 7), Vector2(900, 320), 14.0, 5.0)
		s.particles(_o("garden") + Vector2(1400, 650), Color("#cdeeff"), 30, 0.8, Vector2(0, 260), Vector2(4, 2), 110.0, 5.0)
	for p in [[80, 1200], [760, 1210], [1180, 1200], [1860, 1220], [1860, 520], [60, 520]]:
		_prop("garden", "tree", p[0], p[1], Vector2(30, 20))
	for i in 60:
		_prop("garden", "flower%d" % (i % 3), randf_range(40, 1880), randf_range(660, 1230))

func _village() -> void:
	var r: Rect2 = AREAS["village"]
	_backdrop("village", Color("#4f8a42"))
	s._rect("grass0", r, -19)
	s.water(Rect2(r.position.x, r.position.y + 1310, r.size.x, 82))
	s.solid(Vector2(r.get_center().x, r.position.y + 1360), Vector2(r.size.x, 90))
	_flat("village", "path", Rect2(0, 672, 2112, 96))
	_flat("village", "plaza", Rect2(816, 576, 480, 336))
	_flat("village", "path", Rect2(1008, 912, 96, 300))
	_edges(r, 60)
	_prop("village", "field_wheat", 170, 900)
	_prop("village", "field_wheat", 370, 900)
	_prop("village", "field_cab", 1700, 940)
	_prop("village", "field_cab", 1900, 940)
	for p in [["cottage", 300, 560], ["cottage2", 660, 500], ["cottage3", 1430, 520], ["cottage", 1800, 580],
			["cottage3", 330, 1220], ["cottage2", 750, 1230], ["cottage", 1400, 1200], ["cottage3", 1850, 1210]]:
		_prop("village", p[0], p[1], p[2], Vector2(150, 90))
		_light("village", p[1] - 44, p[2] - 60, 70, 0.4)
		_light("village", p[1] + 44, p[2] - 60, 70, 0.4)
	_prop("village", "well", 1056, 650, Vector2(70, 40))
	for p in [[470, 660], [960, 800], [1500, 660], [1900, 800]]:
		_prop("village", "lamp", p[0], p[1], Vector2(14, 10))
		_light("village", p[0], p[1] - 130, 100, 0.4)
	for p in [[440, 560], [800, 520], [1300, 520], [480, 1180], [1540, 1190], [1980, 1180]]:
		_prop("village", "barrel", p[0], p[1], Vector2(32, 18))
	for p in [[190, 560], [1680, 580], [900, 1200]]:
		_prop("village", "crate", p[0], p[1], Vector2(44, 30))
	for p in [[960, 880], [1180, 880]]:
		_prop("village", "bench", p[0], p[1], Vector2(70, 18))
	for p in [[520, 590], [1620, 620], [560, 1060], [1650, 1060]]:
		_prop("village", "hay", p[0], p[1], Vector2(80, 40))
	for p in [[880, 640], [1230, 420]]:
		_prop("village", "cart", p[0], p[1], Vector2(110, 40))
	_prop("village", "stall_veg", 1200, 640, Vector2(150, 40))
	for i in 9:
		_prop("village", "fence", 1150 + i * 48, 1010, Vector2(48, 12))
	for p in [[90, 200], [90, 1260], [1000, 250], [1980, 280], [2040, 1260], [1180, 1290], [60, 950], [520, 240], [1680, 240], [2060, 620], [860, 1110]]:
		_prop("village", "tree", p[0], p[1], Vector2(30, 20))
	for i in 60:
		_prop("village", "bush" if i % 7 == 0 else "flower%d" % (i % 3), randf_range(40, 2070), randf_range(140, 1270))
	s.particles(r.position + Vector2(1056, 700), Color(0.6, 0.82, 0.35, 0.9), 24, 8.0, Vector2(14, 8), Vector2(1000, 500), 14.0, 5.0)

func _forest() -> void:
	var r: Rect2 = AREAS["forest"]
	_backdrop("forest", Color("#1c3428"))
	s._rect("dgrass", r, -19)
	s.water(Rect2(r.position.x, r.position.y + 52, r.size.x, 76))
	_flat("forest", "slum", Rect2(0, 672, 1248, 96))
	_edges(r, 135)
	for i in 330:
		var p := Vector2(randf_range(10, 2100), randf_range(200, 1390))
		# keep the trail and the clearings open for fighting
		if Rect2(330, 430, 620, 540).has_point(p) or Rect2(1160, 390, 680, 620).has_point(p) or (p.y > 640 and p.y < 830 and p.x < 1260):
			continue
		_prop("forest", "pine2" if i % 3 == 0 else "pine", p.x, p.y, Vector2(34, 22))
	for i in 90:
		var thing: String = ["fern", "fern", "bush", "fern", "rock", "shroom", "log"][i % 7]
		_prop("forest", thing, randf_range(60, 2050), randf_range(200, 1360))
	for x in [420, 760, 1320, 1700]:
		s.shaft(r.position + Vector2(x, 120), 80, 700, 180.0, Color(0.75, 0.95, 0.75))
	s.particles(r.get_center(), Color(0.85, 1.0, 0.45, 0.9), 60, 5.0, Vector2(0, -3), Vector2(1000, 600), 14.0, 4.0)

# Inside the kitchen: hearth, stoves and the long work tables.
func _kitchen() -> void:
	_room("kitchen", "kfloor")
	_prop("kitchen", "hearth", 576, 262, Vector2(180, 40))
	_light("kitchen", 576, 220, 190, 0.6)
	for x in [790, 900]:
		_prop("kitchen", "stove", x, 262, Vector2(96, 40))
		_light("kitchen", x, 200, 80, 0.4)
	_prop("kitchen", "sink", 330, 262, Vector2(100, 40))
	_prop("kitchen", "dishshelf", 100, 266, Vector2(130, 30))
	_prop("kitchen", "dishshelf", 1050, 266, Vector2(130, 30))
	for x in [330, 800]:
		_prop("kitchen", "pans", x, 130)
	for p in [[330, 470], [820, 470]]:
		_prop("kitchen", "preptable", p[0], p[1], Vector2(190, 50))
		_prop("kitchen", "stool", p[0] - 130, p[1] + 6)
	for p in [[80, 610], [180, 640]]:
		_prop("kitchen", "sacks", p[0], p[1], Vector2(80, 30))
	for p in [[1100, 420], [1100, 500], [60, 420]]:
		_prop("kitchen", "barrel", p[0], p[1], Vector2(32, 18))
	for p in [[1070, 640], [990, 650]]:
		_prop("kitchen", "crate", p[0], p[1], Vector2(70, 30))
	s.particles(_o("kitchen") + Vector2(576, 170), Color(0.9, 0.9, 0.95, 0.35), 14, 2.5, Vector2(0, -20), Vector2(20, 4), 24.0, 9.0)

# The high ground behind the mansion, with the whole valley below.
func _cliff() -> void:
	var r: Rect2 = AREAS["cliff"]
	_backdrop("cliff", Color("#4f8a42"))
	s._rect("grass0", r, -19)
	var view := Sprite2D.new()
	view.texture = g._tex("valley")
	view.centered = false
	view.position = r.position
	view.scale = Vector2(r.size.x / view.texture.get_width(), 390.0 / view.texture.get_height())
	view.z_index = -18
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g.add_child(view)
	var rim := ColorRect.new()
	rim.color = Color("#7a665e")
	rim.position = r.position + Vector2(0, 388)
	rim.size = Vector2(r.size.x, 22)
	rim.z_index = -17
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(rim)
	_flat("cliff", "path", Rect2(768, 672, 768, 96), -17)
	_edges(r, 440)
	for i in 34:
		_prop("cliff", "rock", 20 + i * 46, 420 + (i * 7) % 16)
	for i in 8:
		_prop("cliff", "fence", 80 + i * 48, 446)
		_prop("cliff", "fence", 1080 + i * 48, 446)
	for p in [[70, 620], [60, 900], [420, 940], [1100, 930], [1470, 930], [1480, 560]]:
		_prop("cliff", "tree", p[0], p[1], Vector2(30, 20))
	for i in 80:
		_prop("cliff", "bush" if i % 8 == 0 else "flower%d" % (i % 3), randf_range(40, 1500), randf_range(470, 930))
	for i in 3:
		var c := Sprite2D.new()
		c.texture = g._tex("cloud")
		c.position = r.position + Vector2(200 + i * 520, 250 + (i % 2) * 40)
		c.modulate = Color(1, 1, 1, 0.55)
		c.z_index = -17
		g.add_child(c)
		var tw: Tween = g.create_tween().set_loops()
		tw.tween_property(c, "position:x", c.position.x + 160.0, 14.0 + i * 3.0)
		tw.tween_property(c, "position:x", c.position.x, 14.0 + i * 3.0)
	s.particles(r.position + Vector2(760, 700), Color(1.0, 0.8, 0.86, 0.9), 50, 6.0, Vector2(40, 6), Vector2(800, 300), 30.0, 5.0)
