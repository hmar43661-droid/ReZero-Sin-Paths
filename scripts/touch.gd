extends Control
# Floating joystick on the left half; works with several fingers and with the mouse.
var vector := Vector2.ZERO
var enabled := false:
	set(v):
		enabled = v
		if not v:
			_release()
var finger := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO
const R := 90.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _release() -> void:
	finger = -1
	vector = Vector2.ZERO
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		var p: Vector2 = make_input_local(event).position
		if event.pressed and finger == -1 and p.x < size.x * 0.5 and p.y > size.y * 0.25:
			finger = event.index
			origin = p
			knob = p
			queue_redraw()
		elif not event.pressed and event.index == finger:
			_release()
	elif event is InputEventScreenDrag and event.index == finger:
		var p: Vector2 = make_input_local(event).position
		knob = origin + (p - origin).limit_length(R)
		vector = (knob - origin) / R
		if vector.length() < 0.18:
			vector = Vector2.ZERO
		queue_redraw()

func _draw() -> void:
	var o := origin if finger != -1 else Vector2(170, size.y - 170)
	var k := knob if finger != -1 else o
	draw_circle(o, R, Color(0, 0, 0, 0.28))
	draw_arc(o, R, 0, TAU, 48, Color(1, 0.93, 0.75, 0.75), 4.0)
	draw_circle(k, 40, Color(1, 0.86, 0.55, 0.9))
