extends RefCounted
# Story cutscenes: the opening, the alley, the three visits to the Loot House and Return by Death.

var g: Node2D
var letterbox: Array[ColorRect] = []

const C := Vector2(4576, 480)   # middle of the Loot House floor

func _init(game: Node2D) -> void:
	g = game

func wait(t: float) -> void:
	await g.get_tree().create_timer(t).timeout

func move(node: Node2D, to: Vector2, time: float, trans := Tween.TRANS_QUAD) -> Tween:
	var tw := g.create_tween()
	tw.tween_property(node, "position", to, time).set_trans(trans).set_ease(Tween.EASE_OUT)
	return tw

# Walk somewhere with the right animation for the direction.
func walk(node: Node2D, to: Vector2, speed := 190.0) -> void:
	var d: Vector2 = to - node.position
	if d.length() < 4.0:
		return
	g.face(node, d, speed / 20.0)
	var tw := g.create_tween()
	tw.tween_property(node, "position", to, d.length() / speed)
	await tw.finished
	if is_instance_valid(node):
		g.rest(node)

# An arc through the air, for jumps and knockbacks.
func jump(node: Node2D, to: Vector2, height: float, time: float) -> void:
	var from := node.position
	var s: Sprite2D = node.get_child(1)
	var tw := g.create_tween()
	tw.tween_method(func(t: float):
		node.position = from.lerp(to, t)
		s.offset.y = -108.0 - sin(t * PI) * height * 2.0 / node.get_meta("size"), 0.0, 1.0, time)
	await tw.finished
	s.offset.y = -108.0

func look(node: Node2D, at: Node2D) -> void:
	var to: Vector2 = at.position - node.position
	var name: String = g.dir_name(to)
	node.set_meta("last_dir", name)
	if g.has_pose(node, name):
		g.pose(node, name)
	else:
		node.get_child(1).flip_h = to.x < 0

func title_card(text: String) -> void:
	var v := ColorRect.new()
	v.color = Color.BLACK
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g._full(v, g.root)
	var label: Label = g._label(text, 44, Color("#f8e8d0"))
	v.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate.a = 0.0
	var tw := g.create_tween()
	tw.tween_property(label, "modulate:a", 1.0, 0.8)
	tw.tween_interval(1.6)
	tw.tween_property(label, "modulate:a", 0.0, 0.6)
	await tw.finished
	v.queue_free()

func shake(power: float, time := 0.3) -> void:
	var tw := g.create_tween()
	for i in int(time / 0.03):
		var k := power * (1.0 - i / (time / 0.03))
		tw.tween_property(g.camera, "offset", Vector2(randf_range(-k, k), randf_range(-k, k)), 0.03)
	tw.tween_property(g.camera, "offset", Vector2.ZERO, 0.03)

func cam(at: Vector2, zoom := 1.4, time := 0.5) -> void:
	var tw := g.create_tween().set_parallel()
	tw.tween_property(g.camera, "position", at - g.player.position, time).set_trans(Tween.TRANS_SINE)
	tw.tween_property(g.camera, "zoom", Vector2(zoom, zoom), time).set_trans(Tween.TRANS_SINE)

func cam_reset() -> void:
	var tw := g.create_tween().set_parallel()
	tw.tween_property(g.camera, "position", Vector2(0, -40), 0.4)
	tw.tween_property(g.camera, "zoom", Vector2(1.4, 1.4), 0.4)

func bars(on: bool) -> void:
	if letterbox.is_empty():
		for i in 2:
			var r := ColorRect.new()
			r.color = Color.BLACK
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			g.root.add_child(r)
			r.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
			letterbox.append(r)
	var tw := g.create_tween().set_parallel()
	tw.tween_property(letterbox[0], "offset_bottom", 56.0 if on else 0.0, 0.3)
	tw.tween_property(letterbox[1], "offset_top", -56.0 if on else 0.0, 0.3)

func flash(color: Color, time := 0.35) -> void:
	var r := ColorRect.new()
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g._full(r, g.root)
	var tw := g.create_tween()
	tw.tween_property(r, "color:a", 0.0, time)
	tw.tween_callback(r.queue_free)

func burst(pos: Vector2, color: Color, amount: int, speed: float, size := 6.0, gravity := 500.0, life := 0.45) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount if g.high else maxi(1, amount / 2)
	p.lifetime = life
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, gravity)
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	p.color = color
	p.z_index = 20
	p.emitting = true
	g.add_child(p)
	g.get_tree().create_timer(life + 0.3).timeout.connect(p.queue_free)

func dust(pos: Vector2) -> void:
	burst(pos + Vector2(0, -4), Color(0.93, 0.86, 0.72, 0.8), 6, 50.0, 6.0, -30.0, 0.35)

func slash(pos: Vector2, angle: float, color: Color, radius := 70.0) -> void:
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
	tw.tween_property(poly, "modulate:a", 0.0, 0.26)
	tw.chain().tween_callback(poly.queue_free)

func ghost(node: Node2D) -> void:
	var s: Sprite2D = node.get_child(1)
	var c := s.duplicate() as Sprite2D
	c.position = node.position + s.position
	c.modulate = Color(0.75, 0.6, 1.0, 0.5)
	c.z_index = 18
	g.add_child(c)
	var tw := g.create_tween()
	tw.tween_property(c, "modulate:a", 0.0, 0.25)
	tw.tween_callback(c.queue_free)

func dash(node: Node2D, to: Vector2, time := 0.2) -> void:
	var d: Vector2 = to - node.position
	g.face(node, Vector2(d.x, 0), 18.0, true)
	move(node, to, time, Tween.TRANS_CUBIC)
	for i in 5:
		ghost(node)
		await wait(time / 5.0)

# A blow: flash, sparks, shake and a tiny freeze so it lands with weight.
func impact(pos: Vector2, color := Color("#fff3b0"), power := 14.0, sound := "sword") -> void:
	g._sfx(sound)
	slash(pos, randf() * TAU, color)
	burst(pos, color, 22, 380.0)
	flash(Color(1, 1, 1, 0.3), 0.14)
	shake(power)
	Engine.time_scale = 0.15
	await g.get_tree().create_timer(0.07, true, false, true).timeout
	Engine.time_scale = 1.0

func hurt(node: Node2D) -> void:
	var s: Sprite2D = node.get_child(1)
	s.modulate = Color(1.0, 0.35, 0.35)
	g.create_tween().tween_property(s, "modulate", Color.WHITE, 0.35)

func ice(from: Vector2, to: Vector2) -> void:
	var shard := Polygon2D.new()
	shard.polygon = PackedVector2Array([Vector2(-16, 0), Vector2(0, -6), Vector2(22, 0), Vector2(0, 6)])
	shard.color = Color("#bdeeff")
	shard.position = from
	shard.rotation = (to - from).angle()
	shard.z_index = 20
	g.add_child(shard)
	var tw := g.create_tween()
	tw.tween_property(shard, "position", to, 0.22)
	tw.tween_callback(func():
		burst(shard.position, Color("#d8f6ff"), 10, 180.0, 5.0)
		shard.queue_free())

func place(id: String, pos: Vector2, pose := "idle") -> Node2D:
	var n: Node2D = g.npcs[id]
	n.position = pos
	n.visible = true
	g.pose(n, pose)
	n.get_child(1).flip_h = false
	return n

func hero_to(pos: Vector2, speed := 190.0) -> void:
	var d: Vector2 = pos - g.player.position
	if d.length() < 4.0:
		return
	g.face(g.hero, d, speed / 20.0)
	var tw := g.create_tween()
	tw.tween_property(g.player, "position", pos, d.length() / speed)
	await tw.finished
	g.rest(g.hero)

# ---------- the alley ----------
func alley() -> void:
	g._cutscene(true)
	g.pose(g.hero, "idle")
	var p: Vector2 = g.player.position
	var thugs: Array[Node2D] = [g.actor("ton", p + Vector2(330, -10), 1.15), g.actor("chin", p + Vector2(-330, 10), 1.1), g.actor("kan", p + Vector2(380, 40), 1.05)]
	var emilia: Node2D = g.npcs["emilia"]
	var puck: Node2D = g.npcs["puck"]
	g._music("danger")
	walk(thugs[1], p + Vector2(-110, 6), 170.0)
	walk(thugs[2], p + Vector2(170, 36), 170.0)
	await walk(thugs[0], p + Vector2(105, -6), 170.0)
	look(thugs[0], g.player)
	look(thugs[1], g.player)
	look(thugs[2], g.player)
	await g.talk("thugs" if g.step == 1 else "thugs_again")
	var pick: int = await g.ask("alley1" if g.step == 1 else "alley2")
	if g.step == 1:
		# first meeting: Subaru loses, the silver-haired girl steps in
		if pick == 0:
			await hero_to(p + Vector2(60, -4), 260.0)
		await impact(g.player.position + Vector2(0, -50), Color("#ffd6a0"), 16.0, "door")
		hurt(g.hero)
		g.pose(g.hero, "fall")
		await wait(0.8)
		var felt := place("felt", p + Vector2(-600, -40), "walk")
		g._sfx("step")
		await dash(felt, p + Vector2(600, -46), 0.9)
		felt.visible = false
		emilia.position = p + Vector2(-420, -10)
		emilia.visible = true
		puck.position = emilia.position + Vector2(-40, 0)
		puck.visible = true
		walk(puck, p + Vector2(-260, -20), 260.0)
		await walk(emilia, p + Vector2(-200, 0), 230.0)
		g.pose(emilia, "point")
		await g.talk("stop")
		for i in 9:
			g._sfx("sword")
			ice(emilia.position + Vector2(30, -70), thugs[i % 3].position + Vector2(randf_range(-20, 20), -50))
			await wait(0.09)
		shake(10.0)
		await _flee(thugs, p)
		g.pose(g.hero, "idle")
		await walk(emilia, p + Vector2(-70, 0), 170.0)
		await g.talk("meet")
		g._cutscene(false)
		g._advance_story(2)
	elif pick == 0:
		await hero_to(p + Vector2(60, -4), 300.0)
		await impact(g.player.position + Vector2(0, -50), Color("#ff4d6d"), 24.0)
		hurt(g.hero)
		flash(Color(0.8, 0.0, 0.1, 0.75), 0.6)
		g.pose(g.hero, "fall")
		await g.talk("stabbed")
		await _rbd()
		_drop(thugs)
		g._cutscene(false)
		g._advance_story(6)
		await g.talk("again2")
	else:
		g.pose(g.hero, "point")
		await g.talk("guards")
		var rein: Node2D = g.npcs["reinhard"]
		rein.position = p + Vector2(20, -420)
		rein.visible = true
		g.pose(rein, "idle")
		await jump(rein, p + Vector2(10, 46), 120.0, 0.45)
		g._sfx("door")
		burst(rein.position, Color("#e8d8b0"), 36, 280.0, 7.0)
		shake(18.0)
		await wait(0.5)
		await g.talk("rein_alley")
		await _flee(thugs, p)
		g.pose(g.hero, "idle")
		await g.talk("rein_after")
		await walk(rein, p + Vector2(-500, 30), 260.0)
		rein.visible = false
		g._cutscene(false)
		g._advance_story(7)

func _flee(thugs: Array[Node2D], p: Vector2) -> void:
	for i in thugs.size():
		walk(thugs[i], p + Vector2(560 + i * 40, i * 20 - 10), 420.0)
	await wait(1.6)
	_drop(thugs)

func _drop(nodes: Array) -> void:
	for n in nodes:
		if is_instance_valid(n):
			n.queue_free()

# ---------- the Loot House ----------
func _enter() -> void:
	g._cutscene(true)
	g._sfx("door")
	flash(Color.BLACK, 0.8)
	g._inside()
	for n in ["emilia", "puck", "reinhard", "felt", "rom"]:
		g.npcs[n].visible = false
	g._night(true)
	# warm lamp light indoors instead of the blue night outside
	g.create_tween().tween_property(g.daylight, "color", Color(0.93, 0.87, 0.9), 1.0).set_delay(0.05)
	cam(C + Vector2(0, 70), 1.4, 0.1)

func _leave(to: int) -> void:
	flash(Color.BLACK, 0.9)
	g._outside(g.LOOT_DOOR + Vector2(0, 40))
	g.pose(g.hero, "idle")
	g.daylight.color = Color.WHITE
	g._cutscene(false)
	g._advance_story(to)

func _elsa_arrives() -> Node2D:
	g._music("danger")
	g._sfx("door")
	var elsa: Node2D = g.actor("elsa", Vector2(5060, 250), 1.2)
	await g.talk("elsa_door")
	await walk(elsa, C + Vector2(250, -30), 140.0)
	return elsa

func first_visit() -> void:
	_enter()
	var rom := place("rom", Vector2(4840, 340))
	var felt := place("felt", C + Vector2(120, -40))
	var emilia := place("emilia", Vector2(4500, 640))
	var puck := place("puck", Vector2(4450, 630))
	walk(emilia, C + Vector2(-150, 30), 170.0)
	walk(puck, C + Vector2(-200, 20), 170.0)
	await hero_to(C + Vector2(-60, 20), 170.0)
	look(felt, g.player)
	await g.talk("visit1")
	puck.visible = false
	var elsa := await _elsa_arrives()
	await g.talk("elsa_threat")
	var pick: int = await g.ask("visit1")
	if pick == 0:
		await hero_to(C + Vector2(100, -10), 320.0)
	else:
		await hero_to(C + Vector2(-260, -60), 260.0)
		await wait(0.3)
	await dash(elsa, g.player.position + Vector2(48, -4), 0.18)
	await impact(g.player.position + Vector2(0, -55), Color("#ff4d6d"), 24.0)
	hurt(g.hero)
	flash(Color(0.8, 0.0, 0.1, 0.7), 0.5)
	g.pose(g.hero, "fall")
	await wait(0.5)
	await dash(elsa, emilia.position + Vector2(52, 0), 0.22)
	await impact(emilia.position + Vector2(0, -55), Color("#ff4d6d"), 18.0)
	g.pose(emilia, "fall")
	await walk(elsa, C + Vector2(300, 120), 90.0)
	await g.talk("dying1")
	await _rbd()
	elsa.queue_free()
	felt.visible = false
	rom.visible = false
	g._cutscene(false)
	g._advance_story(4)
	await g.talk("again")

func _bargain() -> bool:
	while true:
		var pick: int = await g.ask("trade", "“%s”" % g.loc(g.D.SIN_LINES[g.sin_index]))
		if pick == 1:
			await g.talk("grab")
			continue
		if not g.Inv.take(g.inv.bag, "phone"):
			await g.talk("nophone")
			return false
		return true
	return false

func _photo(felt: Node2D) -> void:
	g.pose(g.hero, "point")
	await wait(0.3)
	g._sfx("click")
	flash(Color.WHITE, 0.6)
	burst(felt.position + Vector2(0, -70), Color("#fff6c2"), 18, 160.0, 5.0, 0.0, 0.6)
	await wait(0.6)
	g.pose(g.hero, "idle")

func second_visit() -> void:
	_enter()
	var rom := place("rom", Vector2(4840, 340))
	await hero_to(Vector2(4760, 470), 170.0)
	await g.talk("rom2")
	var felt := place("felt", Vector2(4576, 660))
	g._sfx("door")
	await walk(felt, Vector2(4640, 470), 230.0)
	look(felt, g.player)
	g.player_sprite.flip_h = true
	await g.talk("felt2")
	if not await _bargain():
		_leave(5)
		return
	await _photo(felt)
	await g.talk("deal")
	var elsa := await _elsa_arrives()
	await g.talk("elsa_threat2")
	var pick: int = await g.ask("visit2")
	g.pose(rom, "point")
	await walk(rom, elsa.position + Vector2(70, 0), 260.0)
	await dash(elsa, rom.position + Vector2(-60, 0), 0.14)
	await impact(rom.position + Vector2(0, -80), Color("#ff4d6d"), 20.0)
	hurt(rom)
	g.pose(rom, "fall")
	if pick == 1:
		await hero_to(felt.position + Vector2(60, 0), 320.0)
	await dash(elsa, g.player.position + Vector2(52, -4), 0.2)
	await impact(g.player.position + Vector2(0, -55), Color("#ff4d6d"), 26.0)
	hurt(g.hero)
	flash(Color(0.8, 0.0, 0.1, 0.7), 0.5)
	g.pose(g.hero, "fall")
	await dash(elsa, felt.position + Vector2(50, 0), 0.2)
	await impact(felt.position + Vector2(0, -50), Color("#ff4d6d"), 16.0)
	g.pose(felt, "fall")
	await g.talk("dying2")
	await _rbd()
	elsa.queue_free()
	felt.visible = false
	rom.visible = false
	g._cutscene(false)
	g._advance_story(6)
	await g.talk("again2")

func final_visit() -> void:
	_enter()
	var rom := place("rom", Vector2(4840, 340))
	var felt := place("felt", C + Vector2(110, -10))
	await hero_to(C + Vector2(-60, 0), 170.0)
	look(felt, g.player)
	await g.talk("visit3")
	if not await _bargain():
		_leave(7)
		return
	await _photo(felt)
	await g.talk("appraise")
	await g.talk("hesitate")
	# she arrives for her insignia before the deal is closed
	var emilia := place("emilia", Vector2(4576, 660))
	var puck := place("puck", Vector2(4500, 670))
	g._sfx("door")
	walk(puck, C + Vector2(-230, 40), 260.0)
	await walk(emilia, C + Vector2(-180, 50), 200.0)
	look(emilia, felt)
	await g.talk("emilia_wants")
	await g.talk("worry")
	var elsa := await _elsa_arrives()
	await g.talk("elsa_threat3")
	await showdown(elsa, rom, felt, emilia, puck)

# The whole fight.
func showdown(elsa: Node2D, rom: Node2D, felt: Node2D, emilia: Node2D, puck: Node2D) -> void:
	await hero_to(C + Vector2(-330, -40), 260.0)
	cam(C + Vector2(0, 30), 1.45)
	# Puck's ice
	await g.talk("puck_in")
	g.pose(emilia, "point")
	await dash(elsa, emilia.position + Vector2(130, 0), 0.2)
	for i in 4:
		ice(puck.position + Vector2(20, -40), elsa.position + Vector2(0, -60))
		await wait(0.06)
	await impact(puck.position + Vector2(40, -60), Color("#bdeeff"), 14.0)
	for wave in 3:
		var spot: Vector2 = [C + Vector2(230, -60), C + Vector2(130, 130), C + Vector2(300, 40)][wave]
		for i in 7:
			g._sfx("sword")
			ice(puck.position + Vector2(20, -40), elsa.position + Vector2(randf_range(-30, 30), randf_range(-90, -20)))
			await wait(0.07)
		ghost(elsa)
		await jump(elsa, spot, 110.0, 0.34)
		slash(elsa.position + Vector2(-30, -60), PI, Color("#bdeeff"), 80.0)
		burst(elsa.position + Vector2(-30, -60), Color("#d8f6ff"), 24, 300.0)
		shake(8.0)
	# night falls
	await g.talk("puck_fade")
	burst(puck.position + Vector2(0, -40), Color("#bdeeff"), 30, 90.0, 6.0, -120.0, 1.2)
	puck.visible = false
	await g.talk("alone")
	await hero_to(felt.position + Vector2(-60, 20), 300.0)
	for i in 2:
		g.pose(emilia, "point")
		await dash(elsa, emilia.position + Vector2(70, 0), 0.2)
		await impact(emilia.position + Vector2(40, -60), Color("#c9a7ff"), 12.0)
		for k in 4:
			ice(emilia.position + Vector2(0, -60), elsa.position + Vector2(0, -50))
		await jump(elsa, C + Vector2(240, -40 + i * 90), 80.0, 0.3)
	# Old Rom steps in and is badly hurt
	g.pose(rom, "run", 14.0)
	await jump(rom, elsa.position + Vector2(90, 10), 60.0, 0.4)
	look(rom, elsa)
	g.pose(rom, "point")
	await impact(rom.position + Vector2(-60, -50), Color("#e8c48a"), 14.0, "door")
	await dash(elsa, rom.position + Vector2(-60, 0), 0.12)
	await impact(rom.position + Vector2(0, -80), Color("#ff4d6d"), 20.0)
	hurt(rom)
	g.pose(rom, "fall")
	await jump(rom, C + Vector2(380, 40), 70.0, 0.4)
	await g.talk("rom_down")
	await g.talk("flee")
	g.pose(felt, "run", 12.0)
	await dash(felt, Vector2(4576, 690), 0.6)
	g._sfx("door")
	felt.visible = false
	g.pose(emilia, "point")
	await dash(elsa, emilia.position + Vector2(110, -10), 0.4)
	await g.talk("cornered")
	# the Sword Saint
	var rein: Node2D = g.npcs["reinhard"]
	cam(C + Vector2(0, -130), 1.35, 0.15)
	var holes: Node2D = g.scenery.prop("hole", 4600, 192)
	g._sfx("door")
	g._sfx("success")
	flash(Color.WHITE, 0.7)
	shake(30.0, 0.6)
	burst(Vector2(4600, 140), Color("#a8744a"), 60, 460.0, 10.0, 700.0, 0.9)
	rein.position = Vector2(4600, 210)
	rein.visible = true
	g.pose(rein, "run", 12.0)
	jump(elsa, C + Vector2(270, 40), 90.0, 0.4)
	await jump(rein, C + Vector2(0, 30), 110.0, 0.45)
	burst(rein.position, Color("#e8d8b0"), 30, 260.0, 7.0)
	look(rein, elsa)
	g.pose(rein, "idle")
	look(elsa, rein)
	felt.position = Vector2(4576, 680)
	felt.visible = true
	walk(felt, Vector2(4090, 430), 260.0)
	cam(C + Vector2(0, 70), 1.4)
	await g.talk("rein_in")
	# she heals Rom while he fights
	await walk(emilia, rom.position + Vector2(-70, 6), 300.0)
	g.pose(emilia, "idle")
	var heal := CPUParticles2D.new()
	heal.position = rom.position + Vector2(0, -20)
	heal.amount = 24
	heal.lifetime = 1.0
	heal.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	heal.emission_rect_extents = Vector2(44, 10)
	heal.gravity = Vector2(0, -90)
	heal.scale_amount_min = 3.0
	heal.scale_amount_max = 6.0
	heal.color = Color(0.6, 1.0, 0.75, 0.85)
	heal.z_index = 19
	g.add_child(heal)
	await g.talk("heal")
	cam(C + Vector2(0, 30), 1.45)
	var points := [Vector2(20, -40), Vector2(-120, 110), Vector2(180, -90), Vector2(210, 120), Vector2(-40, -70), Vector2(60, 60)]
	for i in points.size():
		var meet: Vector2 = C + points[i]
		dash(elsa, meet + Vector2(44, 0), 0.19)
		await dash(rein, meet + Vector2(-44, 0), 0.19)
		look(elsa, rein)
		look(rein, elsa)
		g.pose(rein, "point")
		g.pose(elsa, "point")
		await impact(meet + Vector2(0, -60 - (i % 3) * 18), Color("#ffe27a") if i % 2 == 0 else Color("#c9a7ff"), 9.0 + i * 3.0)
		slash(meet + Vector2(0, -60), PI, Color("#c9a7ff"), 90.0)
		await wait(0.06)
		jump(elsa, meet + Vector2(170, -30 if i % 2 == 0 else 50), 70.0 + i * 8.0, 0.24)
		await jump(rein, meet + Vector2(-140, 20), 20.0, 0.24)
	await jump(elsa, C + Vector2(320, -60), 140.0, 0.45)
	await g.talk("rein_sword")
	cam(C + Vector2(40, -20), 1.7, 0.8)
	g.pose(rein, "point")
	look(rein, elsa)
	g.create_tween().tween_property(g.daylight, "color", Color(0.55, 0.48, 0.75), 0.6)
	for i in 10:
		burst(rein.position + Vector2(randf_range(-90, 90), randf_range(-40, 20)), Color("#ffe98a"), 5, 40.0, 5.0, -420.0, 0.6)
		shake(2.0 + i * 1.6, 0.12)
		await wait(0.1)
	cam(C + Vector2(60, 0), 1.4, 0.15)
	beam(rein.position + Vector2(30, -60), elsa.position + Vector2(0, -50))
	await wait(0.1)
	hurt(elsa)
	await jump(elsa, Vector2(5080, 620), 120.0, 0.5)
	g.pose(elsa, "idle")
	heal.emitting = false
	g.create_tween().tween_property(g.daylight, "color", Color(0.93, 0.87, 0.9), 0.8)
	await wait(1.0)
	await g.talk("calm")
	# one last blade, and Subaru in the way
	look(elsa, emilia)
	await wait(0.3)
	g.pose(g.hero, "point")
	hero_to(emilia.position + Vector2(70, 0), 620.0)
	await dash(elsa, emilia.position + Vector2(130, 0), 0.4)
	g.player.position = emilia.position + Vector2(70, 0)
	await impact(g.player.position + Vector2(0, -50), Color("#ff4d6d"), 30.0)
	hurt(g.hero)
	await jump(elsa, Vector2(4600, 215), 150.0, 0.5)
	elsa.queue_free()
	heal.queue_free()
	g._music("emotional")
	g.pose(g.hero, "idle")
	walk(rein, C + Vector2(-60, -60), 260.0)
	await walk(emilia, g.player.position + Vector2(-66, 6), 200.0)
	look(emilia, g.player)
	cam(g.player.position + Vector2(-30, 40), 1.7, 1.0)
	await g.talk("name")
	# the insignia comes back, and shines in the wrong hand
	await walk(felt, emilia.position + Vector2(-70, 0), 220.0)
	await g.talk("give_back")
	g._sfx("success")
	for i in 3:
		burst(felt.position + Vector2(10, -55), Color("#ff6a8a"), 20, 110.0, 7.0, -60.0, 0.8)
		flash(Color(1.0, 0.4, 0.5, 0.35), 0.4)
		await wait(0.25)
	walk(rein, felt.position + Vector2(-60, 0), 200.0)
	await g.talk("glow")
	await g.talk("warn")
	walk(rein, Vector2(4576, 690), 170.0)
	await walk(felt, Vector2(4620, 690), 170.0)
	felt.visible = false
	rein.visible = false
	g.pose(g.hero, "fall")
	g._sfx("door")
	await g.talk("collapse")
	flash(Color.WHITE, 1.4)
	await wait(0.4)
	holes.queue_free()
	rom.visible = false
	cam_reset()
	_leave(8)
	await g.talk("end")
	g.arc2.start()

func beam(from: Vector2, to: Vector2) -> void:
	var dir := (to - from).normalized()
	for layer in [[150.0, Color(1.0, 0.82, 0.35, 0.55)], [80.0, Color(1.0, 0.95, 0.7, 0.9)], [30.0, Color.WHITE]]:
		var w: float = layer[0]
		var b := Polygon2D.new()
		b.polygon = PackedVector2Array([Vector2(0, -8), Vector2(900, -w), Vector2(900, w), Vector2(0, 8)])
		b.color = layer[1]
		b.position = from
		b.rotation = dir.angle()
		b.scale = Vector2(0.02, 1)
		b.z_index = 21
		g.add_child(b)
		var tw := g.create_tween()
		tw.tween_property(b, "scale:x", 1.0, 0.12)
		tw.tween_interval(0.35)
		tw.tween_property(b, "modulate:a", 0.0, 0.45)
		tw.tween_callback(b.queue_free)
	g._sfx("sword")
	g._sfx("success")
	flash(Color(1, 1, 0.9, 0.95), 0.9)
	shake(36.0, 0.9)
	burst(to, Color("#fff3b0"), 60, 520.0, 9.0)

# ---------- between the arcs ----------
func _layer_sprite(tex: String, at: Vector2, parent: Node, size := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = g._tex(tex)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = at
	s.scale = Vector2(size, size)
	parent.add_child(s)
	return s

# A night ride from the capital to the Mathers mansion.
func journey() -> void:
	g._cutscene(true)
	var layer := Control.new()
	g._full(layer, g.root)
	layer.clip_contents = true
	var size: Vector2 = layer.get_viewport_rect().size
	var ground := size.y * 0.72
	var sky := TextureRect.new()
	sky.texture = load("res://assets/world/valley.png")
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky.position = Vector2.ZERO
	sky.size = Vector2(size.x * 1.25, ground + 20)
	layer.add_child(sky)
	sky.modulate = Color(1.0, 0.86, 0.86)
	var grass := ColorRect.new()
	grass.color = Color("#4f8a46")
	grass.position = Vector2(0, ground)
	grass.size = Vector2(size.x, size.y - ground)
	layer.add_child(grass)
	# three rows of trees, each passing at its own speed
	var rows := [[["pine2", "pine"], 14, ground - 40.0, 0.8, 70.0, Color(0.55, 0.62, 0.82)],
		[["pine", "tree", "pine2"], 9, ground + 8.0, 1.25, 180.0, Color(0.85, 0.88, 0.95)]]
	var trees: Array = []
	for row in rows:
		for i in int(row[1]):
			var tex: String = row[0][i % row[0].size()]
			var t := _layer_sprite(tex, Vector2(i * size.x * 1.3 / row[1] + randf() * 40.0, 0), layer, row[3])
			t.position.y = row[2] - t.texture.get_height() * row[3] / 2.0
			t.modulate = row[5]
			trees.append([t, row[4]])
	var house := _layer_sprite("mansion", Vector2.ZERO, layer, 1.0)
	var k := size.y * 0.66 / house.texture.get_height()
	house.scale = Vector2(k, k)
	var wide := house.texture.get_width() * k
	house.position = Vector2(size.x + wide, ground + 6.0 - house.texture.get_height() * k / 2.0)
	var road := TextureRect.new()
	road.texture = load("res://assets/world/road.png")
	road.stretch_mode = TextureRect.STRETCH_TILE
	road.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	road.position = Vector2(0, ground)
	road.size = Vector2(size.x + 960.0, 132)
	layer.add_child(road)
	var coach := _layer_sprite("carriage", Vector2.ZERO, layer, 1.0)
	coach.hframes = 6
	coach.position = Vector2(-260, ground + 66.0 - 108.0)
	var front: Array = []
	for i in 6:
		var f := _layer_sprite("bush" if i % 2 == 0 else "fern", Vector2(i * size.x / 5.0, size.y - 34.0), layer, 2.4)
		f.modulate = Color(0.55, 0.6, 0.72)
		front.append(f)
	var text: Label = g._label("", 28, Color.WHITE)
	text.add_theme_color_override("font_outline_color", Color("#1a1030"))
	text.add_theme_constant_override("outline_size", 10)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(text)
	text.position = Vector2(size.x * 0.1, size.y * 0.87)
	text.size = Vector2(size.x * 0.8, 90)
	var t := 0.0
	var line := -1
	var gait := 0.0
	var travel := 0.0
	while t < 13.0:
		var step: float = 0.033
		t += step
		if int(t / 4.4) != line and int(t / 4.4) < g.D.JOURNEY.size():
			line = int(t / 4.4)
			text.text = g.loc(g.D.JOURNEY[line])
			text.modulate.a = 0.0
			g.create_tween().tween_property(text, "modulate:a", 1.0, 0.7)
			g._sfx("page")
		# the world scrolls, then slows to a stop as the mansion arrives
		var pace := 1.0 - clampf((t - 9.0) / 2.5, 0.0, 1.0)
		var shift := step * 260.0 * pace
		travel += shift
		gait += step * 11.0 * maxf(pace, 0.0)
		coach.frame = int(gait) % 6
		coach.position.x = lerpf(-260.0, size.x * 0.34, minf(1.0, t / 4.0))
		road.position.x = -fposmod(travel, 480.0)
		for e in trees:
			var tree: Sprite2D = e[0]
			tree.position.x = fposmod(tree.position.x - step * e[1] * pace + 100.0, size.x * 1.3) - 100.0
		for f in front:
			f.position.x = fposmod(f.position.x - shift * 1.6 + 120.0, size.x * 1.2) - 120.0
		sky.position.x = -minf(size.x * 0.25, t * 18.0)
		var arrive := clampf((t - 6.5) / 4.5, 0.0, 1.0)
		house.position.x = lerpf(size.x + wide / 2.0, size.x - wide * 0.42, ease(arrive, -1.8))
		if t > 8.0:
			for e in trees:
				if e[0].position.x > house.position.x - wide / 2.0 and e[1] > 100.0:
					e[0].modulate.a = maxf(0.0, e[0].modulate.a - step)
		await wait(step)
	await wait(0.6)
	flash(Color.BLACK, 1.0)
	await wait(0.4)
	layer.queue_free()

# The camera looks over a new place before handing it to the player.
func establish(area: String) -> void:
	g._cutscene(true)
	var r: Rect2 = g.World2.AREAS[area]
	g.camera.position_smoothing_enabled = false
	g.camera.zoom = Vector2(1.1, 1.1)
	g.camera.position = r.position + r.size * Vector2(0.8, 0.45) - g.player.position
	var card: Label = g._label(g.tr2("a_" + area), 54, Color.WHITE)
	card.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	card.add_theme_constant_override("outline_size", 16)
	g.root.add_child(card)
	card.position = Vector2(0, 96)
	card.size = Vector2(card.get_viewport_rect().size.x, 80)
	g._sfx("success")
	var tw := g.create_tween()
	tw.tween_property(g.camera, "position", Vector2(0, -40), 2.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(g.camera, "zoom", Vector2(1.4, 1.4), 2.6).set_trans(Tween.TRANS_SINE)
	await tw.finished
	card.queue_free()
	g.camera.position_smoothing_enabled = true
	g._cutscene(false)

# ---------- Return by Death ----------
func _rbd() -> void:
	g._music("")
	g._sfx("rbd")
	var veil := ColorRect.new()
	veil.color = Color(0.12, 0.0, 0.18, 0.0)
	g._full(veil, g.root)
	g.create_tween().tween_property(veil, "color:a", 1.0, 1.6)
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
	cam_reset()
	g.wake_up()
	g._sfx("restart")
	for child in veil.get_children():
		child.queue_free()
	var out := g.create_tween()
	out.tween_property(veil, "color", Color(1, 1, 1, 1), 0.25)
	out.tween_property(veil, "color:a", 0.0, 1.4)
	await out.finished
	veil.queue_free()
	await wait(0.4)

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
	hero.hframes = hero.texture.get_width() / 256
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.scale = Vector2(1.1, 1.1)
	hero.position = Vector2(size.x * 0.5 + 250, size.y * 0.72 - 112)
	layer.add_child(hero)
	var text: Label = g._label("", 30, Color.WHITE)
	layer.add_child(text)
	text.position = Vector2(0, size.y * 0.82)
	text.size = Vector2(size.x, 60)
	var lines: Array = g.D.OPENING
	text.text = g.loc(lines[0])
	g._sfx("door")
	var walk := g.create_tween()
	walk.tween_property(hero, "position:x", size.x * 0.25, 3.6)
	var t := 0.0
	while t < 3.6:
		hero.flip_h = true
		hero.frame = int(t * 8.0) % hero.hframes
		await wait(0.05)
		t += 0.05
	hero.texture = load("res://assets/sprites/subaru_front.png")
	hero.hframes = 1
	text.text = g.loc(lines[1])
	await wait(1.8)
	g._sfx("sword")
	flash(Color(1, 1, 1, 1), 1.6)
	layer.queue_free()
	# Fly over the capital before handing over control.
	var home: Vector2 = g.camera.position
	g.camera.position_smoothing_enabled = false
	g.camera.position = Vector2(1536, 600) - g.player.position
	var card: Label = g._label(g.loc(lines[2]), 54, Color.WHITE)
	card.add_theme_color_override("font_outline_color", Color("#3b1d52"))
	card.add_theme_constant_override("outline_size", 16)
	g.root.add_child(card)
	card.position = Vector2(0, size.y * 0.4)
	card.size = Vector2(size.x, 80)
	await wait(1.2)
	var pan := g.create_tween()
	pan.tween_property(g.camera, "position", home, 3.4).set_trans(Tween.TRANS_SINE)
	g.create_tween().tween_property(card, "modulate:a", 0.0, 2.0)
	await pan.finished
	card.queue_free()
	g.camera.position_smoothing_enabled = true
