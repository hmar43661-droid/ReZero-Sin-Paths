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

func _draw() -> void:
	var k: float = size.x / (g.MAP.x * g.T)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#5f9e4a"))
	for r in g.scenery.grounds:
		draw_rect(Rect2(r[0].position * k, r[0].size * k), r[1])
	draw_rect(Rect2(Vector2(1440, 1872) * k, Vector2(192, 144) * k), Color("#b08456"))
	for b in g.scenery.buildings:
		draw_rect(Rect2(b[0].position * k, b[0].size * k), b[1])
		draw_rect(Rect2(b[0].position * k, b[0].size * k), Color(0, 0, 0, 0.55), false, 2.0)
	var font: Font = g.theme_res.default_font
	for place in [["p_castle", Vector2(1536, 560)], ["p_market", Vector2(1536, 940)], ["p_alley", Vector2(520, 1500)], ["p_slums", Vector2(2640, 1700)], ["p_loot", Vector2(2640, 1420)]]:
		var at: Vector2 = place[1] * k
		draw_string_outline(font, at - Vector2(100, 0), g.tr2(place[0]), HORIZONTAL_ALIGNMENT_CENTER, 200, 18, 6, Color("#3b1d52"))
		draw_string(font, at - Vector2(100, 0), g.tr2(place[0]), HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color.WHITE)
	var goal: Vector2 = g.goal_pos()
	if goal.x > 0:
		draw_circle(goal * k, 10.0 + sin(t * 6.0) * 3.0, Color("#ffd23f"))
		draw_arc(goal * k, 17.0, 0, TAU, 24, Color("#3b1d52"), 3.0)
	var me: Vector2 = (Vector2(2640, 1520) if g.inside else g.player.position) * k
	draw_circle(me, 9.0, Color("#3b1d52"))
	draw_circle(me, 6.0, Color("#ff5d5d"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#f6d79a"), false, 6.0)
