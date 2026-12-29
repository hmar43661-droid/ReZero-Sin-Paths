extends RefCounted
# Real-time fights against the forest beasts.

signal done(win: bool)

var g: Node2D
var active := false
var enemies: Array[Node2D] = []
var hp := 5
var left := 0
var invul := 0.0
var cool := 0.0
var spawn_clock := 0.0
var ally: Node2D
var ally_clock := 0.0
var hearts: HBoxContainer
# name: [health, walking pace, lunge pace, run frames]
const KINDS := {"wolf": [2, 85.0, 240.0, 6], "boar": [4, 65.0, 205.0, 6], "demon": [5, 55.0, 185.0, 5]}

func _init(game: Node2D) -> void:
	g = game

func start(total: int, helper: Node2D = null) -> void:
	_clear()
	left = total
	hp = max_hp()
	invul = 1.0
	cool = 0.0
	spawn_clock = 0.6
	ally = helper
	ally_clock = 1.0
	active = true
	if hearts == null:
		hearts = HBoxContainer.new()
		g.root.add_child(hearts)
		hearts.set_anchors_preset(Control.PRESET_CENTER_TOP)
		hearts.offset_left = -130
		hearts.offset_top = 92
	_draw_hearts()

func max_hp() -> int:
	return 6 if "charm" in g.owned else 5

func heal() -> void:
	hp = mini(max_hp(), hp + 1)
	_draw_hearts()

func beast_sprite(kind: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = g._tex(kind + "_run")
	s.hframes = KINDS[kind][3]
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2(0.8, 0.8)
	return s

func _draw_hearts() -> void:
	for c in hearts.get_children():
		c.queue_free()
	for i in max_hp():
		var t := TextureRect.new()
		t.texture = g._tex("heart")
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.modulate = Color.WHITE if i < hp else Color(0.2, 0.2, 0.2, 0.6)
		hearts.add_child(t)

func _clear() -> void:
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()

func stop() -> void:
	active = false
	_clear()
	if hearts != null:
		for c in hearts.get_children():
			c.queue_free()

func _spawn() -> void:
	var e := Node2D.new()
	var shadow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 14:
		pts.append(Vector2(cos(TAU * i / 14.0) * 30, sin(TAU * i / 14.0) * 8))
	shadow.polygon = pts
	shadow.color = Color(0, 0, 0, 0.35)
	e.add_child(shadow)
	var kind: String = KINDS.keys()[randi() % KINDS.size()]
	var s := beast_sprite(kind)
	s.offset = Vector2(0, -62)
	e.add_child(s)
	var side := 1.0 if randf() < 0.5 else -1.0
	var r: Rect2 = g.World2.AREAS["forest"]
	e.position = (g.player.position + Vector2(side * randf_range(300, 420), randf_range(-190, 190))).clamp(r.position + Vector2(60, 100), r.end - Vector2(60, 40))
	e.set_meta("hp", KINDS[kind][0])
	e.set_meta("kind", kind)
	e.set_meta("clock", randf() * 4.0)
	e.set_meta("knock", Vector2.ZERO)
	g.world.add_child(e)
	enemies.append(e)
	g.cinema.burst(e.position, Color("#2a1f38"), 14, 140.0, 8.0, -40.0)

func hurt_enemy(e: Node2D, damage: int, from: Vector2) -> void:
	var life: int = e.get_meta("hp") - damage
	e.set_meta("hp", life)
	e.set_meta("knock", (e.position - from).normalized() * 420.0)
	var s: Sprite2D = e.get_child(1)
	s.modulate = Color(3, 3, 3)
	g.create_tween().tween_property(s, "modulate", Color.WHITE, 0.25)
	g.cinema.burst(e.position + Vector2(0, -30), Color("#c9a7ff"), 8, 220.0)
	g._sfx("hit")
	if life <= 0:
		enemies.erase(e)
		g.quests.event("beast")
		var body := Sprite2D.new()
		body.texture = g._tex(e.get_meta("kind") + "_down")
		body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		body.scale = Vector2(0.8, 0.8)
		body.offset = Vector2(0, -62)
		body.flip_h = s.flip_h
		body.position = e.position
		g.world.add_child(body)
		var tw := g.create_tween()
		tw.tween_interval(0.5)
		tw.tween_property(body, "modulate:a", 0.0, 0.6)
		tw.tween_callback(body.queue_free)
		g.cinema.burst(e.position + Vector2(0, -25), Color("#3a2a48"), 26, 200.0, 9.0, -60.0, 0.6)
		e.queue_free()

# Subaru's swing: short reach, little damage.
func attack() -> void:
	if not active or cool > 0.0:
		return
	cool = 0.42
	var aim := Vector2.from_angle(g.DIRS.find(g.hero.get_meta("last_dir", "front")) * PI / 4.0)
	var best: Node2D = null
	for e in enemies:
		if e.position.distance_to(g.player.position) < 120.0 and (best == null or e.position.distance_to(g.player.position) < best.position.distance_to(g.player.position)):
			best = e
	if best != null:
		aim = (best.position - g.player.position).normalized()
	g.pose(g.hero, "point")
	g.player_sprite.flip_h = aim.x < 0
	g._sfx("sword")
	g.cinema.slash(g.player.position + Vector2(0, -40) + aim * 24.0, aim.angle(), Color("#fff3b0"), 62.0)
	if best != null:
		hurt_enemy(best, 2 if "stick" in g.owned else 1, g.player.position)

func tick(delta: float) -> void:
	if not active:
		return
	cool = maxf(0.0, cool - delta)
	invul = maxf(0.0, invul - delta)
	if cool <= 0.15 and g.hero.get_meta("pose") == "point":
		g.rest(g.hero)
	g.player_sprite.modulate.a = 0.45 if invul > 0.0 and int(invul * 12.0) % 2 == 0 else 1.0
	spawn_clock -= delta
	if spawn_clock <= 0.0 and left > 0 and enemies.size() < 3:
		spawn_clock = 1.3
		left -= 1
		_spawn()
	for e in enemies.duplicate():
		var knock: Vector2 = e.get_meta("knock")
		var to: Vector2 = g.player.position - e.position
		var t: float = e.get_meta("clock") + delta
		e.set_meta("clock", t)
		# run in, pause, lunge
		var lunge := fmod(t, 2.2) >= 1.5
		var pace: float = KINDS[e.get_meta("kind")][2 if lunge else 1]
		if knock.length() > 20.0:
			e.position += knock * delta
			e.set_meta("knock", knock * (1.0 - delta * 6.0))
		elif to.length() > 26.0:
			e.position += to.normalized() * pace * delta
		var s: Sprite2D = e.get_child(1)
		s.flip_h = to.x < 0
		var kind: String = e.get_meta("kind")
		# bare the fangs when close
		var biting := to.length() < 75.0
		var want: String = kind + ("_bite" if biting else "_run")
		if e.get_meta("look", kind + "_run") != want:
			e.set_meta("look", want)
			s.frame = 0
			s.hframes = 1 if biting else KINDS[kind][3]
			s.texture = g._tex(want)
		if not biting:
			s.frame = int(t * (13.0 if lunge else 8.0)) % s.hframes
		if to.length() < 40.0 and invul <= 0.0:
			hp -= 1
			invul = 1.3
			_draw_hearts()
			g._sfx("hurt")
			g.cinema.shake(14.0)
			g.cinema.hurt(g.hero)
			e.set_meta("knock", -to.normalized() * 380.0)
			if hp <= 0:
				stop()
				done.emit(false)
				return
	if ally != null:
		_ally(delta)
	if left == 0 and enemies.is_empty():
		stop()
		g.player_sprite.modulate.a = 1.0
		done.emit(true)

# Rem and her morning star.
func _ally(delta: float) -> void:
	ally_clock -= delta
	var target: Node2D = null
	for e in enemies:
		if target == null or e.position.distance_to(ally.position) < target.position.distance_to(ally.position):
			target = e
	var want: Vector2 = g.player.position + Vector2(-90, 20)
	if target != null:
		want = target.position + (ally.position - target.position).normalized() * 130.0
	var d := want - ally.position
	if d.length() > 12.0:
		ally.position += d.normalized() * minf(230.0 * delta, d.length())
		g.face(ally, d, 11.0)
	else:
		g.rest(ally)
	if target != null and ally_clock <= 0.0 and target.position.distance_to(ally.position) < 220.0:
		ally_clock = 1.5
		flail(ally, target.position + Vector2(0, -30))
		hurt_enemy(target, 4, ally.position)

func flail(from_node: Node2D, to: Vector2) -> void:
	var from := from_node.position + Vector2(0, -55)
	var chain := Line2D.new()
	chain.width = 5.0
	chain.default_color = Color("#aab0be")
	chain.z_index = 20
	g.add_child(chain)
	var ball := Sprite2D.new()
	ball.texture = g._tex("flail")
	ball.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ball.z_index = 21
	g.add_child(ball)
	var side := (to - from).orthogonal().normalized() * 90.0
	var tw := g.create_tween()
	tw.tween_method(func(t: float):
		var p := from.lerp(to, sin(t * PI)) + side * sin(t * TAU) * 0.6
		ball.position = p
		ball.rotation = t * 14.0
		chain.points = PackedVector2Array([from, from.lerp(p, 0.5) + side * sin(t * PI) * 0.3, p]), 0.0, 1.0, 0.42)
	tw.tween_callback(func():
		chain.queue_free()
		ball.queue_free())
