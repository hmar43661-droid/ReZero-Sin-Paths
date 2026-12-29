extends Control
# Light over the title art: a soft shade behind the buttons, sun rays and drifting petals.

var t := 0.0
var bits: Array = []
var lively := true

func _init(high := true) -> void:
	lively = high
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in (46 if high else 18):
		bits.append([rng.randf(), rng.randf(), rng.randf_range(0.02, 0.06), rng.randf_range(3.0, 8.0), rng.randf_range(0.0, TAU), i % 3 == 0])

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _draw() -> void:
	var s := size
	# shade on the left so the title and buttons stand out
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x * 0.55, 0), Vector2(s.x * 0.55, s.y), Vector2(0, s.y)]),
		PackedColorArray([Color(0.09, 0.05, 0.2, 0.62), Color(0.09, 0.05, 0.2, 0.0), Color(0.09, 0.05, 0.2, 0.0), Color(0.09, 0.05, 0.2, 0.72)]))
	if lively:
		for i in 4:
			var a := 0.035 + 0.02 * sin(t * 0.5 + i * 1.7)
			var x := s.x * (0.42 + i * 0.13) + sin(t * 0.21 + i) * 30.0
			draw_polygon(PackedVector2Array([Vector2(x, -10), Vector2(x + 50, -10), Vector2(x - 190, s.y), Vector2(x - 330, s.y)]),
				PackedColorArray([Color(1, 0.95, 0.75, a * 2.2), Color(1, 0.95, 0.75, a * 2.2), Color(1, 0.95, 0.75, 0), Color(1, 0.95, 0.75, 0)]))
	for b in bits:
		var p := Vector2(fposmod(b[0] * s.x + t * b[2] * 420.0 + sin(t + b[4]) * 18.0, s.x + 40.0) - 20.0,
			fposmod(b[1] * s.y + t * b[2] * 620.0, s.y + 40.0) - 20.0)
		if b[5]:
			var glow: float = 0.45 + 0.4 * sin(t * 2.0 + b[4])
			draw_circle(p, b[3] * 0.45, Color(1.0, 0.95, 0.7, glow))
		else:
			draw_set_transform(p, t * 1.4 + b[4], Vector2(1.0, 0.55 + 0.35 * sin(t * 2.2 + b[4])))
			draw_rect(Rect2(-b[3] / 2.0, -b[3] / 2.0, b[3], b[3]), Color(1.0, 0.72, 0.82, 0.85))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
