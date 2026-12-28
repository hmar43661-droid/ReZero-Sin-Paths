extends CharacterBody2D

@export var speed: float = 115.0
var mobile_direction := Vector2.ZERO
var facing := Vector2.DOWN

func _ready() -> void:
    var shape := RectangleShape2D.new()
    shape.size = Vector2(13, 13)
    $CollisionShape2D.shape = shape
    _ensure_input("move_up", [KEY_W, KEY_UP])
    _ensure_input("move_down", [KEY_S, KEY_DOWN])
    _ensure_input("move_left", [KEY_A, KEY_LEFT])
    _ensure_input("move_right", [KEY_D, KEY_RIGHT])

var can_move := true

func _physics_process(_delta: float) -> void:
    var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if mobile_direction != Vector2.ZERO:
        direction = mobile_direction.normalized()
    if not can_move:
        direction = Vector2.ZERO
    if direction != Vector2.ZERO:
        facing = direction
    velocity = direction * speed
    move_and_slide()
    queue_redraw()

func _draw() -> void:
    # Temporary pixel-style Subaru sprite; replaceable with a proper sprite sheet.
    draw_rect(Rect2(-6, -3, 12, 10), Color("#e6e3df"))
    draw_rect(Rect2(-7, -5, 14, 4), Color("#30313a"))
    draw_rect(Rect2(-6, -10, 12, 7), Color("#f1c5a4"))
    draw_rect(Rect2(-7, -12, 14, 5), Color("#292a31"))
    draw_rect(Rect2(-6, -13, 4, 3), Color("#292a31"))
    draw_rect(Rect2(2, -13, 5, 3), Color("#292a31"))
    draw_rect(Rect2(-5, 7, 4, 5), Color("#34343d"))
    draw_rect(Rect2(1, 7, 4, 5), Color("#34343d"))
    draw_rect(Rect2(-6, 12, 5, 2), Color("#e8a33e"))
    draw_rect(Rect2(1, 12, 5, 2), Color("#e8a33e"))
    draw_rect(Rect2(-4, -2, 8, 2), Color("#e89b32"))

func _ensure_input(action: String, keys: Array) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    for keycode in keys:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        if not InputMap.action_has_event(action, event):
            InputMap.action_add_event(action, event)
