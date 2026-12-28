extends RefCounted
# Cutscenes: the opening, the duel between Reinhard and Elsa, and Return by Death.

var g: Node2D

func _init(game: Node2D) -> void:
	g = game

func wait(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func move(node: Node2D, to: Vector2, time: float, trans := Tween.TRANS_QUAD) -> Tween:
	var tw := g.create_tween()
	tw.tween_property(node, "position", to, time).set_trans(trans).set_ease(Tween.EASE_OUT)
	return tw

func shake(power: float, time := 0.3) -> void:
	var tw := g.create_tween()
	for i in int(time / 0.03):
		var k := power * (1.0 - i / (time / 0.03))
		tw.tween_property(g.camera, "offset", Vector2(randf_range(-k, k), randf_range(-k, k)), 0.03)
	tw.tween_property(g.camera, "offset", Vector2.ZERO, 0.03)

func flash(color: Color, time := 0.35) -> void:
	var r := ColorRect.new()
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g._full(r, g.root)
	var tw := g.create_tween()
	tw.tween_property(r, "color:a", 0.0, time)
	tw.tween_callback(r.queue_free)

func sparks(pos: Vector2, color: Color, amount := 26, speed := 380.0) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 1.0
	p.amount = amount if g.high else amount / 2
	p.lifetime = 0.45
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 500)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 7.0
	p.color = color
	p.z_index = 20
	g.add_child(p)
	g.get_tree().create_timer(1.0).timeout.connect(p.queue_free)

func slash(pos: Vector2, angle: float, color: Color, radius := 70.0) -> void:
	# A crescent that sweeps and fades.
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 13:
		pts.append(Vector2.from_angle(lerpf(-1.3, 1.3, i / 12.0)) * radius)
	for i in range(12, -1, -1):
		var t := i / 12.0
		pts.append(Vector2.from_angle(lerpf(-1.3, 1.3, t)) * (radius - sin(t * PI) * radius * 0.35))
	poly.polygon = pts
	poly.color = color
	poly.position = pos
	poly.rotation = angle - 0.7
	poly.z_index = 19
	g.add_child(poly)
	var tw := g.create_tween().set_parallel()
	tw.tween_property(poly, "rotation", angle + 0.7, 0.16)
	tw.tween_property(poly, "scale", Vector2(1.35, 1.35), 0.22)
	tw.tween_property(poly, "modulate:a", 0.0, 0.24)
	tw.chain().tween_callback(poly.queue_free)

func ghost(actor: Node2D) -> void:
	# Afterimage behind a fast fighter.
	var s: Sprite2D = actor.get_child(1)
	var c := s.duplicate() as Sprite2D
	c.position = actor.position + s.position
	c.modulate = Color(0.7, 0.6, 1.0, 0.55)
	c.z_index = 18
	g.add_child(c)
	var tw := g.create_tween()
	tw.tween_property(c, "modulate:a", 0.0, 0.22)
	tw.tween_callback(c.queue_free)

func dash(actor: Node2D, to: Vector2, time := 0.18) -> void:
	g.pose(actor, "run", 18.0)
	actor.get_child(1).flip_h = to.x < actor.position.x
	move(actor, to, time, Tween.TRANS_CUBIC)
	for i in 4:
		ghost(actor)
		await wait(time / 4.0)

# ---------- duel ----------
func duel() -> void:
	var c: Vector2 = g.player.position + Vector2(-60, 100)
	c.x = clampf(c.x, 420.0, g.MAP.x * g.T - 420.0)
	var cam_home: Vector2 = g.camera.position
	g.create_tween().tween_property(g.camera, "position", c - g.player.position + Vector2(0, -40), 0.5)
	# Moonlight, so the fighters stay readable.
	var night_color: Color = g.daylight.color
	g.create_tween().tween_property(g.daylight, "color", Color(0.82, 0.8, 1.0), 0.5)
	var elsa: Node2D = g.actor("elsa", c + Vector2(-330, 0), 1.25)
	var rein: Node2D = g.actor("reinhard", c + Vector2(230, -600), 1.2)
	g.npcs["reinhard"].visible = false
	g.pose(elsa, "run", 12.0)
	await move(elsa, c + Vector2(-170, 0), 0.5).finished
	g.pose(elsa, "point")
	await wait(0.35)
	await move(rein, c + Vector2(190, 0), 0.28, Tween.TRANS_EXPO).finished
	g._sfx("door")
	sparks(rein.position, Color("#d9c6a0"), 30, 260)
	shake(16.0)
	rein.get_child(1).flip_h = true
	g.pose(rein, "idle", 4.0)
	await wait(0.6)
	for round in 3:
		var high_hit := Vector2(0, -50 - round * 16)
		dash(elsa, c + Vector2(-34, round * 14 - 14), 0.16)
		await dash(rein, c + Vector2(34, round * 14 - 14), 0.16)
		g._sfx("sword")
		slash(c + high_hit, 0.0, Color("#c9a7ff"))
		slash(c + high_hit, PI, Color("#ffe27a"))
		sparks(c + high_hit, Color("#fff3b0"))
		flash(Color(1, 1, 1, 0.45), 0.18)
		shake(12.0 + round * 5.0)
		await wait(0.14)
		var spread := 150.0 + round * 25.0
		var lift := -70.0 if round == 1 else 30.0
		g.pose(elsa, "front")
		g.pose(rein, "point")
		elsa.get_child(1).flip_h = false
		move(elsa, c + Vector2(-spread, lift), 0.3)
		await move(rein, c + Vector2(spread, -lift * 0.4), 0.3).finished
		await wait(0.18)
	# Elsa leaps, Reinhard gathers light and ends it.
	g.pose(elsa, "run", 20.0)
	await move(elsa, c + Vector2(-240, -150), 0.35).finished
	g.pose(rein, "point")
	rein.get_child(1).flip_h = true
	g.create_tween().tween_property(g.daylight, "color", Color(0.4, 0.36, 0.62), 0.4)
	for i in 6:
		sparks(rein.position + Vector2(-20, -60), Color("#ffe98a"), 14, 140 + i * 30)
		shake(3.0 + i * 2.0, 0.15)
		await wait(0.13)
	var from: Vector2 = rein.position + Vector2(-40, -55)
	var dir := (elsa.position + Vector2(0, -55) - from).normalized()
	var beam := Polygon2D.new()
	beam.polygon = PackedVector2Array([Vector2(0, -10), Vector2(900, -110), Vector2(900, 110), Vector2(0, 10)])
	beam.color = Color(1.0, 0.95, 0.7, 0.95)
	beam.position = from
	beam.rotation = dir.angle()
	beam.scale = Vector2(0.02, 1)
	beam.z_index = 21
	g.add_child(beam)
	g._sfx("sword")
	g._sfx("success")
	flash(Color(1, 1, 0.9, 0.9), 0.8)
	shake(34.0, 0.8)
	var tw := g.create_tween()
	tw.tween_property(beam, "scale:x", 1.0, 0.12)
	tw.tween_interval(0.3)
	tw.tween_property(beam, "modulate:a", 0.0, 0.4)
	tw.tween_callback(beam.queue_free)
	var away := g.create_tween().set_parallel()
	away.tween_property(elsa, "position", elsa.position + Vector2(-600, -330), 0.7)
	away.tween_property(elsa.get_child(1), "rotation", -TAU * 2.0, 0.7)
	await wait(1.0)
	elsa.queue_free()
	g.create_tween().tween_property(g.daylight, "color", night_color, 0.6)
	rein.get_child(1).flip_h = true
	g.pose(rein, "idle", 4.0)
	await wait(0.7)
	rein.queue_free()
	g.npcs["reinhard"].visible = true
	g.create_tween().tween_property(g.camera, "position", cam_home, 0.5)

# ---------- death ----------
func death() -> void:
	var p: Vector2 = g.player.position
	var elsa: Node2D = g.actor("elsa", p + Vector2(-260, -20), 1.25)
	g.pose(elsa, "point")
	await wait(0.4)
	await dash(elsa, p + Vector2(46, -6), 0.14)
	g._sfx("sword")
	slash(p + Vector2(0, -55), -0.5, Color("#ff4d6d"), 100.0)
	sparks(p + Vector2(0, -55), Color("#c1121f"), 34)
	flash(Color(0.8, 0.0, 0.1, 0.75), 0.6)
	shake(24.0, 0.5)
	await wait(0.2)
	g._pose("fall")
	await wait(0.9)
	g._music("")
	g._sfx("rbd")
	var veil := ColorRect.new()
	veil.color = Color(0.12, 0.0, 0.18, 0.0)
	g._full(veil, g.root)
	g.create_tween().tween_property(veil, "color:a", 1.0, 1.6)
	# Shadow hands of the witch creep in from the edges.
	var size: Vector2 = veil.get_viewport_rect().size
	for i in 14:
		var hand := Line2D.new()
		var start := Vector2(randf() * size.x, -20.0 if i % 2 == 0 else size.y + 20.0)
		var mid := start.lerp(size / 2.0, 0.45) + Vector2(randf_range(-160, 160), randf_range(-90, 90))
		var curve := Curve.new()
		curve.add_point(Vector2(0, 1))
		curve.add_point(Vector2(1, 0.15))
		hand.width = 46.0
		hand.width_curve = curve
		hand.default_color = Color(0.02, 0.0, 0.05, 0.9)
		veil.add_child(hand)
		var target := size / 2.0 + Vector2(randf_range(-90, 90), randf_range(-60, 60))
		var tw := g.create_tween()
		tw.tween_method(func(t: float):
			var pts := PackedVector2Array()
			for k in 12:
				var u := t * k / 11.0
				pts.append(start.lerp(mid, u).lerp(mid.lerp(target, u), u))
			hand.points = pts, 0.0, 0.9, 1.5 + randf() * 0.6)
	await wait(2.6)
	elsa.queue_free()
	g.wake_up()
	g._sfx("restart")
	for child in veil.get_children():
		child.queue_free()
	var out := g.create_tween()
	out.tween_property(veil, "color", Color(1, 1, 1, 1), 0.25)
	out.tween_property(veil, "color:a", 0.0, 1.4)
	await out.finished
	veil.queue_free()
	await wait(0.6)

# ---------- opening ----------
func opening() -> void:
	var layer := Control.new()
	g._full(layer, g.root)
	var size: Vector2 = layer.get_viewport_rect().size
	var sky := ColorRect.new()
	sky.color = Color("#0d0f2b")
	g._full(sky, layer)
	for i in 110:
		var star := ColorRect.new()
		star.size = Vector2.ONE * (3 if i % 7 else 6)
		star.position = Vector2(randf() * size.x, randf() * size.y * 0.55)
		star.color = Color(1, 1, 0.85, randf_range(0.3, 1.0))
		layer.add_child(star)
	var ground := ColorRect.new()
	ground.color = Color("#23262f")
	ground.position = Vector2(0, size.y * 0.72)
	ground.size = Vector2(size.x, size.y * 0.3)
	layer.add_child(ground)
	var store := Sprite2D.new()
	store.texture = load("res://assets/world/store.png")
	store.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	store.position = Vector2(size.x * 0.5, size.y * 0.72 - 210)
	layer.add_child(store)
	var hero := Sprite2D.new()
	hero.texture = load("res://assets/sprites/subaru_walk.png")
	hero.hframes = hero.texture.get_width() / 128
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.scale = Vector2(2.0, 2.0)
	hero.position = Vector2(size.x * 0.5 + 250, size.y * 0.72 - 92)
	layer.add_child(hero)
	var text: Label = g._label("", 30, Color.WHITE)
	layer.add_child(text)
	text.position = Vector2(0, size.y * 0.82)
	text.size = Vector2(size.x, 60)
	var lines: Array = g.D.OPENING
	text.text = lines[0][g.lang]
	g._sfx("door")
	var walk := g.create_tween()
	walk.tween_property(hero, "position:x", size.x * 0.25, 3.6)
	var t := 0.0
	while t < 3.6:
		hero.flip_h = true
		hero.frame = int(t * 9.0) % hero.hframes
		await wait(0.05)
		t += 0.05
	hero.texture = load("res://assets/sprites/subaru_front.png")
	hero.hframes = 1
	text.text = lines[1][g.lang]
	await wait(1.8)
	g._sfx("sword")
	flash(Color(1, 1, 1, 1), 1.6)
	layer.queue_free()
	# Fly over the capital before handing over control.
	var home: Vector2 = g.camera.position
	g.camera.position_smoothing_enabled = false
	g.camera.position = Vector2(960, 520) - g.player.position
	var card: Label = g._label(lines[2][g.lang], 54, Color.WHITE)
	card.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	card.add_theme_constant_override("outline_size", 16)
	g.root.add_child(card)
	card.position = Vector2(0, size.y * 0.4)
	card.size = Vector2(size.x, 80)
	await wait(1.2)
	var pan := g.create_tween()
	pan.tween_property(g.camera, "position", home, 2.4).set_trans(Tween.TRANS_SINE)
	g.create_tween().tween_property(card, "modulate:a", 0.0, 2.0)
	await pan.finished
	card.queue_free()
	g.camera.position_smoothing_enabled = true
