extends Control
# The capital seen from above, with the player and the current goal.

var g: Node2D
var t := 0.0

func _init(game: Node2D) -> void:
	g = game
	custom_minimum_size = Vector2(704, 528)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

const PLACES := {"bedroom": Vector2(120, 120), "hall": Vector2(352, 120), "library": Vector2(584, 120), "dining": Vector2(352, 40),
	"garden": Vector2(352, 270), "village": Vector2(352, 390), "forest": Vector2(584, 390), "kitchen": Vector2(584, 40), "cliff": Vector2(120, 270)}

func _tree(at: Vector2) -> void:
	draw_circle(at + Vector2(1, 2), 6.0, Color(0, 0, 0, 0.3))
	draw_circle(at, 6.0, Color("#2f6b34"))
	draw_circle(at - Vector2(2, 2), 3.5, Color("#66a84e"))

func _house(r: Rect2, color: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.28))
	draw_rect(r, color)
	var half := Rect2(r.position, Vector2(r.size.x, r.size.y * 0.45))
	draw_rect(half, color.lightened(0.22))
	draw_line(Vector2(r.position.x, half.end.y), Vector2(r.end.x, half.end.y), color.darkened(0.4), 2.0)
	draw_rect(r, Color("#2e1a22"), false, 2.0)
	if r.size.x < 120 and r.size.y > 14:
		draw_rect(Rect2(r.get_center().x - 3, r.end.y - 9, 6, 9), Color("#3b2414"))

# Little pictures that tell the rooms apart.
func _icon(a: String, at: Vector2) -> void:
	var gold := Color("#ffe08a")
	match a:
		"bedroom":
			draw_rect(Rect2(at + Vector2(-11, -5), Vector2(22, 11)), Color("#8a7ad0"))
			draw_rect(Rect2(at + Vector2(-9, -4), Vector2(7, 9)), Color.WHITE)
		"library":
			for i in 5:
				draw_rect(Rect2(at + Vector2(-11 + i * 4.5, -8 + i % 2 * 3), Vector2(3.5, 15 - i % 2 * 3)), [Color("#c0506a"), Color("#5a8ac0"), Color("#70a860"), gold, Color("#a080d0")][i])
		"dining":
			draw_circle(at, 8.0, Color.WHITE)
			draw_circle(at, 4.0, Color("#d9923f"))
		"garden":
			for i in 5:
				draw_circle(at + Vector2.from_angle(TAU * i / 5.0) * 6.0, 4.0, Color("#ff9ac0"))
			draw_circle(at, 3.5, gold)
		"village":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-11, -1), at + Vector2(0, -10), at + Vector2(11, -1)]), Color("#c78a3a"))
			draw_rect(Rect2(at + Vector2(-8, -1), Vector2(16, 9)), Color("#eadbb4"))
		"forest":
			for x in [-8, 8, 0]:
				draw_colored_polygon(PackedVector2Array([at + Vector2(x - 7, 8), at + Vector2(x, -9), at + Vector2(x + 7, 8)]), Color("#3f7a50"))
		_:
			draw_rect(Rect2(at + Vector2(-9, -7), Vector2(18, 15)), Color("#e8e0ee"))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-12, -6), at + Vector2(0, -12), at + Vector2(12, -6)]), Color("#6a6ab0"))

func _mansion() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#35483a"))
	var font: Font = g.theme_res.default_font
	for i in 90:
		_tree(Vector2(14 + (i * 137) % 676, 14 + (i * 89) % 500))
	for a in PLACES:
		for b in g.World2.DOORS[a]:
			draw_line(PLACES[a], PLACES[b], Color("#d9bd8a"), 8.0)
	var t: Array = g.arc2.target()
	for a in PLACES:
		var r := Rect2(PLACES[a] - Vector2(92, 32), Vector2(184, 64))
		draw_rect(r, Color("#8a5a9a") if a == g.area else Color("#4a3a5e"))
		draw_rect(r, Color("#ffd23f") if not t.is_empty() and t[0] == a else Color("#f6d79a"), false, 6.0 if not t.is_empty() and t[0] == a else 2.0)
		_icon(a, PLACES[a] + Vector2(0, -9))
		draw_string(font, PLACES[a] + Vector2(-90, 24), g.tr2("a_" + a), HORIZONTAL_ALIGNMENT_CENTER, 180, 16, Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#f6d79a"), false, 6.0)

func _draw() -> void:
	if g.step >= 9:
		_mansion()
		return
	var k: float = size.x / (g.MAP.x * g.T)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#5f9e4a"))
	for r in g.scenery.grounds:
		draw_rect(Rect2(r[0].position * k, r[0].size * k), r[1])
	draw_rect(Rect2(Vector2(1440, 1872) * k, Vector2(192, 144) * k), Color("#b08456"))
	# keep the trees off roads and roofs
	for i in 260:
		var at := Vector2(12 + (i * 193) % 682, 12 + (i * 71) % 470)
		var world_at := at / k
		if not g.scenery.grounds.any(func(r): return r[0].grow(70).has_point(world_at)) and not g.scenery.buildings.any(func(r): return r[0].grow(60).has_point(world_at)):
			_tree(at)
	for b in g.scenery.buildings:
		_house(Rect2(b[0].position * k, b[0].size * k), b[1])
	draw_circle(Vector2(1536, 1120) * k, 9.0, Color("#c8ced8"))
	draw_circle(Vector2(1536, 1120) * k, 6.0, Color("#4aa7d8"))
	var font: Font = g.theme_res.default_font
	for place in [["p_castle", Vector2(1536, 560)], ["p_market", Vector2(1536, 940)], ["p_alley", Vector2(520, 1500)], ["p_slums", Vector2(2640, 1700)], ["p_loot", Vector2(2640, 1420)]]:
		var at: Vector2 = place[1] * k
		draw_string_outline(font, at - Vector2(100, 0), g.tr2(place[0]), HORIZONTAL_ALIGNMENT_CENTER, 200, 18, 6, Color("#3b1d52"))
		draw_string(font, at - Vector2(100, 0), g.tr2(place[0]), HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color.WHITE)
	var goal: Vector2 = g.goal_pos()
	if goal.x > 0:
		draw_circle(goal * k, 10.0 + sin(t * 6.0) * 3.0, Color("#ffd23f"))
		draw_arc(goal * k, 17.0, 0, TAU, 24, Color("#3b1d52"), 3.0)
	var me: Vector2 = (Vector2(2640, 1520) if g.area != "capital" else g.player.position) * k
	draw_circle(me, 9.0, Color("#3b1d52"))
	draw_circle(me, 6.0, Color("#ff5d5d"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#f6d79a"), false, 6.0)
