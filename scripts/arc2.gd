extends RefCounted
# Arc 2, "The Turbulent Week": who stands where, what each spot does and the cutscenes.

const World2 := preload("res://scripts/world_arc2.gd")
const WALLS := ["bedroom", "hall", "dining", "library", "kitchen"]

var g: Node2D
var c: RefCounted
var cast := {}
var dirt := {}
var cleaned := 0
var petra_done := false
var kids_met: Array = []
var shown: Array = []

func _init(game: Node2D) -> void:
	g = game
	c = game.cinema

func at(area: String, x: float, y: float) -> Vector2:
	return World2.AREAS[area].position + Vector2(x, y)

func add(id: String, who: String, area: String, x: float, y: float, size := 1.1) -> Node2D:
	var n: Node2D = g.actor(who, at(area, x, y), size)
	cast[id] = n
	return n

func clear_cast() -> void:
	for n in cast.values():
		if is_instance_valid(n):
			n.queue_free()
	cast.clear()
	for n in dirt.values():
		if is_instance_valid(n):
			n.queue_free()
	dirt.clear()

# Who is standing around in this area at this point of the story.
func populate() -> void:
	clear_cast()
	var a: String = g.area
	var step: int = g.step
	if a == "hall" and step >= 12:
		_worker(add("rem", "rem", "hall", 500, 480), "hall", [[500, 480, "sweep"], [900, 300, "tray"], [220, 300, "sweep"], [760, 520, "sweep"]])
		_worker(add("ram", "ram", "hall", 1420, 330), "hall", [[1420, 330, "sweep"], [1150, 500, "sweep"], [1660, 320, "sweep"], [1500, 540, "sweep"]])
	if a == "library":
		add("beatrice", "beatrice", "library", 576, 450)
	if a == "dining" and step == 10:
		for who in SEATS:
			g.seat(add(who, who, "dining", 0, 0), at("dining", SEATS[who], 402))
		add("puck", "puck", "dining", 360, 320, 1.0)
	if a == "kitchen" and step >= 12:
		_worker(add("rem", "rem", "kitchen", 330, 540), "kitchen", [[330, 540, "tray"], [820, 540, "tray"], [576, 320, "sweep"]])
	if a == "garden" and step >= 16:
		_worker(add("ram", "ram", "garden", 1300, 830), "garden", [[1300, 830, "sweep"], [700, 830, "sweep"], [960, 640, "sweep"]])
	if a == "bedroom" and step >= 12 and step < 21:
		_worker(add("ram", "ram", "bedroom", 800, 520), "bedroom", [[800, 520, "sweep"], [430, 560, "sweep"], [900, 330, "sweep"]])
	if a == "garden" and step >= 13:
		add("emilia", "emilia", "garden", 400, 880)
		add("puck", "puck", "garden", 350, 870, 1.0)
	if a == "village":
		add("petra", "petra", "village", 940, 730, 1.05)
		add("boy", "villager_boy", "village", 1180, 640)
		add("girl", "villager_girl", "village", 1240, 860)
		add("man", "villager_man", "village", 560, 660)
		add("woman", "villager_woman", "village", 1620, 780)
	if a == "hall" and step in [12, 17, 25]:
		var places := [Vector2(330, 520), Vector2(760, 580), Vector2(1020, 330), Vector2(1300, 540), Vector2(1640, 400), Vector2(1760, 570)]
		for i in (3 if step == 17 else 6):
			if i < cleaned:
				continue
			var s := Sprite2D.new()
			s.texture = g._tex("dirt")
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			s.position = at("hall", places[i].x, places[i].y)
			s.z_index = -4
			g.add_child(s)
			dirt[i] = s

const SEATS := {"emilia": 420, "ram": 498, "roswaal": 576, "rem": 654}

# Give someone chores: they walk from job to job and do each for a few seconds.
func _worker(node: Node2D, area: String, jobs: Array) -> void:
	var list: Array = []
	for j in jobs:
		list.append([at(area, j[0], j[1]), j[2]])
	node.set_meta("jobs", list)
	node.set_meta("job", 0)
	node.set_meta("work", randf_range(1.0, 2.5))

func tick(delta: float) -> void:
	if g.busy or not g.lines.is_empty():
		return
	for n in cast.values():
		if not is_instance_valid(n) or not n.has_meta("jobs"):
			continue
		if g.player.position.distance_to(n.position) < 80.0:
			g.rest(n)
			continue
		var jobs: Array = n.get_meta("jobs")
		var i: int = n.get_meta("job")
		var to: Vector2 = jobs[i][0]
		var gap: Vector2 = to - n.position
		if gap.length() > 3.0:
			n.position += gap.normalized() * minf(gap.length(), 70.0 * delta)
			g.face(n, gap, 6.0)
			continue
		var what: String = jobs[i][1]
		if g.has_pose(n, what):
			g.pose(n, what)
		var left: float = n.get_meta("work") - delta
		var s: Sprite2D = n.get_child(1)
		if what == "sweep":
			s.position.x = sin(left * 7.0) * 3.0
			if int(left * 2.2) != int((left + delta) * 2.2):
				c.dust(n.position + Vector2(randf_range(-30, 30), 0))
		if left <= 0.0:
			s.position.x = 0.0
			n.set_meta("job", (i + 1) % jobs.size())
			left = randf_range(2.0, 4.5)
		n.set_meta("work", left)

func spots() -> Array:
	var list: Array = []
	var a: String = g.area
	var origin: Vector2 = World2.AREAS[a].position
	for target in World2.DOORS.get(a, {}):
		list.append({"id": "door", "to": target, "pos": origin + World2.DOORS[a][target][0], "label": "enter"})
	for i in dirt:
		list.append({"id": "clean", "n": i, "pos": dirt[i].position, "label": "clean"})
	for id in cast:
		if is_instance_valid(cast[id]) and cast[id].visible and id != "puck":
			list.append({"id": id, "pos": cast[id].position, "label": "talk"})
	if a == "bedroom":
		list.append({"id": "bed", "pos": origin + Vector2(330, 450), "label": "sleep"})
	if a == "garden":
		list.append({"id": "shop", "pos": origin + Vector2(660, 800), "label": "shop"})
	if a == "forest" and g.step == 25:
		list.append({"id": "hunt", "pos": origin + Vector2(640, 700), "label": "hunt"})
	return list

# The area and point the current objective is in.
func target() -> Array:
	match g.step:
		10: return ["dining", Vector2(576, 340)]
		11, 14, 18, 20: return ["library", Vector2(576, 450)]
		12: return ["hall", Vector2(960, 340)]
		13: return ["garden", Vector2(400, 880)]
		15: return ["bedroom", Vector2(330, 450)]
		16: return ["hall", Vector2(960, 340)]
		17: return ["hall", Vector2(960, 340)] if cleaned < 3 else ["bedroom", Vector2(330, 450)]
		19: return ["village", Vector2(940, 730)]
		21, 23: return ["forest", Vector2(640, 700)]
	return []

func goal() -> Vector2:
	var t := target()
	if t.is_empty() or g.combat.active:
		return Vector2(-1000, -1000)
	if g.area == t[0]:
		if g.step in [12, 16, 17] and not dirt.is_empty():
			return dirt[dirt.keys()[0]].position
		return World2.AREAS[t[0]].position + t[1]
	# otherwise point at the door that leads the right way
	var came := {g.area: ""}
	var queue := [g.area]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		for next in World2.DOORS.get(here, {}):
			if not next in came:
				came[next] = here
				queue.append(next)
	var step_to: String = t[0]
	while came.get(step_to, "") != g.area:
		if not step_to in came:
			return Vector2(-1000, -1000)
		step_to = came[step_to]
	return World2.AREAS[g.area].position + World2.DOORS[g.area][step_to][0]

func travel(to: String, pos: Vector2) -> void:
	g._sfx("door")
	c.flash(Color.BLACK, 0.45)
	g.go(to, World2.AREAS[to].position + pos)
	enter()

# Scenes that start by themselves when Subaru walks in.
func enter() -> void:
	var a: String = g.area
	var sight := {13: "garden", 19: "village", 21: "forest"}
	if sight.get(g.step, "") == a and not a in shown:
		shown.append(a)
		await c.establish(a)
	if a == "kitchen" and g.step >= 12 and g.step < 21 and not a in shown:
		shown.append(a)
		await g.talk("kitchen_lesson")
	match g.step:
		10:
			if a == "dining": breakfast()
		11:
			if a == "library": meet_beatrice()
		14:
			if a == "library": magic_lesson()
		16:
			if a == "hall": second_morning()
		18:
			if a == "library": curse_lesson()
		20:
			if a == "library": lift_curse()
		21:
			if a == "forest": first_hunt()
		23:
			if a == "forest": last_hunt()

func interact(spot: Dictionary) -> void:
	if spot.id in ["rem", "ram", "beatrice", "roswaal", "emilia"]:
		g.quests.event("greet", spot.id)
	if spot.id in ["petra", "boy", "girl", "man", "woman"]:
		g.quests.event("village", spot.id)
	match spot.id:
		"shop":
			g._show_shop()
		"hunt":
			hunt()
		"door":
			var to: String = spot.to
			if (to == "village" and g.step < 19) or (to == "forest" and not g.step in [21, 23, 25]):
				g._say("not_yet")
				return
			travel(to, World2.DOORS[g.area][to][1])
		"clean":
			clean(spot.n)
		"bed":
			sleep()
		"emilia":
			if g.step == 13:
				c.look(cast.emilia, g.player)
				await g.talk("garden_talk")
				g._advance_story(14)
			else:
				g._say("emilia_idle")
		"petra":
			if g.step == 19 and not petra_done:
				c.look(cast.petra, g.player)
				await g.talk("petra_meet")
				petra_done = true
				village_progress()
			else:
				g._say("petra_idle")
		"boy", "girl":
			if g.step == 19 and not spot.id in kids_met:
				await g.talk("kid_" + spot.id)
				kids_met.append(spot.id)
				village_progress()
			else:
				g._say("kid_idle")
		"man":
			g._say("villager_man")
		"woman":
			await g.talk("villager_woman")
			g._show_shop()
		"rem":
			g._say("rem_idle")
		"ram":
			g._say("ram_idle")
		"beatrice":
			g._say("beatrice_idle")
		"roswaal":
			g._say("roswaal_idle")

func clean(n: int) -> void:
	g._cutscene(true)
	g._sfx("step")
	var broom := Sprite2D.new()
	broom.texture = g._tex("broom")
	broom.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	broom.position = dirt[n].position + Vector2(-30, -40)
	broom.z_index = 15
	g.add_child(broom)
	g.pose(g.hero, "point")
	var tw := g.create_tween()
	for i in 3:
		tw.tween_property(broom, "position:x", broom.position.x + 56, 0.18)
		tw.tween_callback(func(): c.dust(dirt[n].position))
		tw.tween_property(broom, "position:x", broom.position.x, 0.18)
	tw.parallel().tween_property(dirt[n], "modulate:a", 0.0, 0.3)
	await tw.finished
	broom.queue_free()
	g.rest(g.hero)
	g._sfx("success")
	dirt[n].queue_free()
	dirt.erase(n)
	cleaned += 1
	g.quests.event("clean")
	if g.step == 25 and dirt.is_empty():
		cleaned = 0   # it gets dirty again for the next visit
	g._cutscene(false)
	if cleaned == 2 and g.step < 25:
		await g.talk("chores_half")
	if g.step == 12 and dirt.is_empty():
		await g.talk("chores_done")
		cleaned = 0
		g._advance_story(13)
	elif g.step == 17 and dirt.is_empty():
		await g.talk("chores_second")

func village_progress() -> void:
	if not (petra_done and kids_met.size() == 2):
		return
	g._cutscene(true)
	var p: Vector2 = g.player.position
	var pup := Sprite2D.new()
	pup.texture = g._tex("puppy")
	pup.hframes = 4
	pup.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pup.position = p + Vector2(320, -30)
	pup.flip_h = true
	pup.z_index = 10
	g.add_child(pup)
	await g.talk("puppy_comes")
	var run := g.create_tween()
	run.tween_property(pup, "position", p + Vector2(40, -30), 1.0)
	run.parallel().tween_method(func(t: float): pup.frame = int(t * 12.0) % 4, 0.0, 1.0, 1.0)
	await run.finished
	await c.impact(p + Vector2(20, -40), Color("#ff8fab"), 10.0, "door")
	c.hurt(g.hero)
	await g.talk("puppy_bite")
	var away := g.create_tween()
	pup.flip_h = false
	away.tween_property(pup, "position", p + Vector2(500, -200), 0.8)
	await away.finished
	pup.queue_free()
	g._cutscene(false)
	petra_done = false
	kids_met.clear()
	g._advance_story(20)

# ---------- morning scenes ----------
func start() -> void:
	g._cutscene(true)
	cleaned = 0
	petra_done = false
	kids_met.clear()
	shown.clear()
	g.quests.event("arc1")
	g.step = 9
	g._store()
	await c.journey()
	await c.title_card(g.tr2("arc2_title"))
	g.go("bedroom", at("bedroom", 330, 480))
	g.pose(g.hero, "fall")
	var rem := add("rem", "rem", "bedroom", 760, 470)
	var ram := add("ram", "ram", "bedroom", 830, 500)
	g._music("emotional")
	c.cam(at("bedroom", 520, 470), 1.55, 0.1)
	await g.talk("wake_mansion")
	g.pose(g.hero, "idle")
	c.walk(ram, at("bedroom", 500, 520), 150.0)
	await c.walk(rem, at("bedroom", 440, 460), 150.0)
	c.look(rem, g.player)
	c.look(ram, g.player)
	await g.talk("maids_meet")
	c.cam_reset()
	g._cutscene(false)
	g._advance_story(10)

func breakfast() -> void:
	g._cutscene(true)
	g._music("emotional")
	c.cam(at("dining", 576, 420), 1.55, 0.8)
	await c.hero_to(at("dining", 732, 300), 170.0)
	await c.hero_to(at("dining", 732, 322), 80.0)
	g.seat(g.hero, at("dining", 732, 402))
	await c.wait(0.4)
	await g.talk("breakfast")
	await g.ask("work")
	await g.talk("hired")
	await leave_table()
	c.cam_reset()
	g._cutscene(false)
	g._advance_story(11)

# The meeting ends on screen: everyone gets up and goes about their day.
func leave_table() -> void:
	for n in [g.hero, cast.emilia, cast.roswaal, cast.rem, cast.ram]:
		g.stand(n)
	g.player.position = at("dining", 732, 322)
	for who in SEATS:
		cast[who].position.y -= 80.0
	g._sfx("step")
	await c.wait(0.5)
	c.cam(at("dining", 576, 400), 1.4, 0.8)
	await g.talk("after_breakfast")
	var door := at("dining", 576, 262)
	c.walk(cast.roswaal, door, 80.0)
	await c.wait(0.9)
	_exit(cast.roswaal)
	c.walk(cast.emilia, at("dining", 500, 300), 130.0)
	g.pose(cast.rem, "tray")
	c.walk(cast.ram, at("dining", 200, 580), 130.0)
	await c.wait(1.0)
	await c.walk(cast.emilia, door, 110.0)
	_exit(cast.emilia)
	_exit(cast.get("puck"))
	await c.walk(cast.rem, door, 130.0)
	_exit(cast.rem)
	g.pose(cast.ram, "sweep")
	for i in 4:
		c.dust(cast.ram.position + Vector2(-20 + i * 14, 0))
		g._sfx("sweep")
		await c.wait(0.35)
	await c.hero_to(at("dining", 860, 330), 140.0)

func _exit(node: Node2D) -> void:
	if node == null or not is_instance_valid(node):
		return
	var tw := g.create_tween()
	tw.tween_property(node, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func(): node.visible = false)

func meet_beatrice() -> void:
	g._cutscene(true)
	await c.hero_to(at("library", 576, 560), 150.0)
	await g.talk("beatrice_meet")
	g._sfx("success")
	c.burst(g.player.position + Vector2(0, -60), Color("#c9a7ff"), 40, 260.0, 7.0, -100.0, 0.8)
	c.flash(Color(0.7, 0.55, 1.0, 0.6), 0.6)
	await c.jump(g.hero, g.hero.position, 40.0, 0.4)
	await g.talk("beatrice_push")
	cleaned = 0
	g._cutscene(false)
	g._advance_story(12)

func magic_lesson() -> void:
	g._cutscene(true)
	await c.hero_to(at("library", 576, 560), 150.0)
	await g.talk("magic")
	for i in 3:
		g._sfx("sword")
		c.burst(at("library", 456 + i * 120, 420), [Color("#ff8a5a"), Color("#7fd3f7"), Color("#9bd35a")][i], 30, 120.0, 7.0, -160.0, 0.9)
		await c.wait(0.4)
	await g.talk("magic_after")
	g._cutscene(false)
	g._advance_story(15)

func sleep() -> void:
	if g.step == 15:
		night_one()
	elif g.step == 17:
		if cleaned >= 3:
			night_two()
		else:
			g._say("work_first")
	else:
		g._say("not_tired")

func _lie_down() -> void:
	g._cutscene(true)
	clear_cast()
	g.player.position = at("bedroom", 300, 424)
	g.pose(g.hero, "fall")
	g._night(true)
	g._music("")

func night_one() -> void:
	_lie_down()
	await g.talk("night_one")
	for i in 4:
		g._sfx("door")
		c.flash(Color(0.4, 0.0, 0.3, 0.45), 0.5)
		c.shake(6.0 + i * 5.0, 0.4)
		await c.wait(0.7 - i * 0.1)
	await g.talk("night_one_die")
	await c._rbd()
	cleaned = 0
	g._cutscene(false)
	g._advance_story(16)
	await g.talk("again_mansion")

func second_morning() -> void:
	g._cutscene(true)
	await c.hero_to(at("hall", 420, 400), 170.0)
	var rem: Node2D = cast.rem
	var ram: Node2D = cast.ram
	c.walk(ram, at("hall", 560, 360), 220.0)
	await c.walk(rem, at("hall", 520, 450), 160.0)
	c.look(rem, g.player)
	c.look(ram, g.player)
	await g.talk("second_morning")
	cleaned = 0
	g._cutscene(false)
	g._advance_story(17)

func night_two() -> void:
	_lie_down()
	await g.talk("night_two")
	var pick: int = await g.ask("night")
	await g.talk("chain_sound")
	g.go("cliff", at("cliff", 1200, 720))
	g._night(true)
	clear_cast()
	g._music("danger")
	g.pose(g.hero, "idle")
	await c.hero_to(at("cliff", 640, 520), 220.0)
	await g.talk("cliff_wait")
	var rem := add("rem", "rem", "cliff", 1420, 720)
	await c.walk(rem, at("cliff", 900, 560), 90.0)
	c.look(rem, g.player)
	c.look(g.hero, rem)
	await g.talk("rem_night")
	if pick == 0:
		await c.hero_to(at("cliff", 330, 520), 280.0)
	g.combat.flail(rem, g.player.position + Vector2(0, -40))
	await c.wait(0.22)
	await c.impact(g.player.position + Vector2(0, -50), Color("#ff4d6d"), 24.0)
	c.hurt(g.hero)
	g.pose(g.hero, "fall")
	c.flash(Color(0.8, 0.0, 0.1, 0.7), 0.6)
	await g.talk("die_two")
	await c._rbd()
	await g.talk("again_three")
	await avoid_loop()
	cleaned = 0
	g._cutscene(false)
	g._advance_story(18)
	await g.talk("again_four")

# A whole attempt spent hiding from Rem, and what it costs.
func avoid_loop() -> void:
	g._cutscene(true)
	clear_cast()
	g.go("bedroom", at("bedroom", 330, 480))
	clear_cast()
	g._music("emotional")
	g.pose(g.hero, "kneel")
	await g.talk("avoid_morning")
	await g.ask("avoid")
	await g.talk("avoid_hide")
	c.flash(Color.BLACK, 1.2)
	await c.wait(0.5)
	g.go("hall", at("hall", 640, 420))
	clear_cast()
	g.pose(g.hero, "idle")
	var ram := add("ram", "ram", "hall", 240, 330)
	g.pose(ram, "kneel")
	c.cam(at("hall", 440, 380), 1.6, 0.8)
	await c.hero_to(at("hall", 420, 380), 120.0)
	await g.talk("rem_gone")
	g.pose(ram, "cast")
	g._sfx("sword")
	for i in 5:
		c.slash(g.player.position + Vector2(randf_range(-60, 60), randf_range(-80, 0)), randf() * TAU, Color("#b8f0c0"), 60.0)
		await c.wait(0.08)
	var beatrice := add("beatrice", "beatrice", "hall", 330, 400)
	c.burst(beatrice.position + Vector2(0, -50), Color("#c9a7ff"), 60, 240.0, 8.0, -60.0, 0.8)
	c.flash(Color(0.7, 0.55, 1.0, 0.7), 0.7)
	c.shake(10.0, 0.3)
	await g.talk("beatrice_shield")
	c.flash(Color.BLACK, 1.0)
	await c.wait(0.4)
	clear_cast()
	g.go("library", at("library", 576, 560))
	clear_cast()
	add("beatrice", "beatrice", "library", 576, 450)
	g.pose(g.hero, "kneel")
	await g.talk("lost_day")
	await c._rbd()
	clear_cast()

func curse_lesson() -> void:
	g._cutscene(true)
	await c.hero_to(at("library", 576, 560), 150.0)
	await g.talk("curse")
	g._cutscene(false)
	petra_done = false
	kids_met.clear()
	g._advance_story(19)

func lift_curse() -> void:
	g._cutscene(true)
	await c.hero_to(at("library", 576, 560), 150.0)
	await g.talk("lift")
	for i in 14:
		c.burst(g.player.position + Vector2(cos(i * 0.9) * 40, -50 + sin(i * 0.9) * 40), Color("#c9a7ff"), 5, 40.0, 6.0, -120.0, 0.6)
		await c.wait(0.07)
	c.burst(g.player.position + Vector2(0, -50), Color("#2a0f30"), 40, 200.0, 10.0, -60.0, 0.9)
	g._sfx("success")
	await g.talk("lifted")
	g._night(true)
	g._music("danger")
	var ram := add("ram", "ram", "library", 576, 300)
	await c.walk(ram, at("library", 700, 500), 220.0)
	c.look(ram, g.player)
	await g.talk("kids_missing")
	g._night(false)
	g._cutscene(false)
	g._advance_story(21)

# ---------- the forest ----------
# After Arc 2 the woods still hold a few strays: fight them for the hunting reward.
func hunt() -> void:
	g._cutscene(true)
	await _fight(6, null, "retry_hunt")
	g._night(false)
	g._music("emotional")
	g.pose(g.hero, "idle")
	g._cutscene(false)

func _fight(total: int, helper: Node2D, retry_scene: String) -> void:
	while true:
		g._night(true)
		g._music("danger")
		g.combat.start(total, helper)
		g._cutscene(false)
		g.cinema.bars(false)
		var win: bool = await g.combat.done
		g._cutscene(true)
		if win:
			return
		g.player_sprite.modulate.a = 1.0
		g.pose(g.hero, "fall")
		c.flash(Color(0.8, 0.0, 0.1, 0.7), 0.6)
		await g.talk("beast_death")
		await c._rbd()
		g.go("forest", at("forest", 620, 700))
		helper = _forest_helper(helper != null)
		await g.talk(retry_scene)

func _forest_helper(wanted: bool) -> Node2D:
	if not wanted:
		return null
	return add("rem", "rem", "forest", 500, 720)

func first_hunt() -> void:
	g._cutscene(true)
	g._night(true)
	g._music("danger")
	await c.hero_to(at("forest", 620, 700), 190.0)
	var petra := add("petra", "petra", "forest", 860, 640, 1.05)
	var boy := add("boy", "villager_boy", "forest", 920, 700)
	var girl := add("girl", "villager_girl", "forest", 830, 730)
	g.pose(petra, "pray")
	await g.talk("found_kids")
	await _fight(6, null, "retry_hunt")
	g.pose(g.hero, "idle")
	await g.talk("kids_safe")
	for n in [petra, boy, girl]:
		if is_instance_valid(n):
			c.walk(n, at("forest", 120, 720), 240.0)
	await c.wait(1.6)
	populate()
	# Rem joins and the pack comes back
	var rem := add("rem", "rem", "forest", 200, 720)
	await c.walk(rem, g.player.position + Vector2(-80, 0), 300.0)
	await g.talk("rem_joins")
	await _fight(8, rem, "retry_rem")
	rem = cast.rem
	g.pose(g.hero, "idle")
	await rem_rage(rem)

func rem_rage(rem: Node2D) -> void:
	await g.talk("rem_rage")
	_oni(rem, true)
	var beasts: Array = []
	for i in 6:
		var b: Sprite2D = g.combat.beast_sprite(["wolf", "boar", "demon"][i % 3])
		b.position = g.player.position + Vector2.from_angle(TAU * i / 6.0) * 330.0 + Vector2(0, -30)
		b.flip_h = cos(TAU * i / 6.0) > 0
		b.z_index = 12
		g.add_child(b)
		beasts.append(b)
	for i in 3:
		await c.dash(rem, beasts[i].position + Vector2(-60, 30), 0.14)
		g.combat.flail(rem, beasts[i].position)
		await c.wait(0.2)
		await c.impact(beasts[i].position, Color("#7fd3f7"), 14.0)
		beasts[i].queue_free()
	await g.talk("protect_rem")
	await c.hero_to(rem.position + Vector2(50, 0), 420.0)
	for i in range(3, 6):
		var tw := g.create_tween()
		tw.tween_property(beasts[i], "position", g.player.position + Vector2(randf_range(-20, 20), -40), 0.2)
		await tw.finished
		await c.impact(g.player.position + Vector2(0, -40), Color("#ff4d6d"), 16.0 + i * 2.0, "door")
		c.hurt(g.hero)
		beasts[i].queue_free()
	g.pose(g.hero, "fall")
	await g.talk("bitten")
	_oni(rem, false)
	c.flash(Color.BLACK, 1.4)
	await c.wait(0.3)
	clear_cast()
	g.go("bedroom", at("bedroom", 330, 480))
	g.pose(g.hero, "fall")
	var beatrice := add("beatrice", "beatrice", "bedroom", 520, 480)
	var ram := add("ram", "ram", "bedroom", 620, 520)
	c.look(ram, g.player)
	g._music("emotional")
	await g.talk("after_bites")
	await past()
	g.pose(g.hero, "idle")
	await g.talk("go_back")
	beatrice.visible = false
	g._cutscene(false)
	g._advance_story(23)

# Rem's horn: a cold aura around her while it is out.
func _oni(node: Node2D, on: bool) -> void:
	var old := node.get_node_or_null("oni")
	if old != null:
		old.queue_free()
	var s: Sprite2D = node.get_child(1)
	s.self_modulate = Color(0.85, 0.95, 1.35) if on else Color.WHITE
	if not on:
		return
	g._sfx("success")
	c.flash(Color(0.5, 0.8, 1.0, 0.6), 0.5)
	c.shake(16.0, 0.5)
	var p := CPUParticles2D.new()
	p.name = "oni"
	p.position = Vector2(0, -50)
	p.amount = 40
	p.lifetime = 0.7
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(24, 40)
	p.gravity = Vector2(0, -260)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 7.0
	p.color = Color(0.55, 0.8, 1.0, 0.8)
	node.add_child(p)

# The story of the two sisters, told over their sprites.
func past() -> void:
	var v := ColorRect.new()
	v.color = Color(0.16, 0.09, 0.07, 1.0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g._full(v, g.root)
	var size: Vector2 = v.get_viewport_rect().size
	var fire := CPUParticles2D.new()
	fire.position = Vector2(size.x / 2.0, size.y + 20)
	fire.amount = 90
	fire.lifetime = 3.0
	fire.preprocess = 2.0
	fire.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fire.emission_rect_extents = Vector2(size.x / 2.0, 6)
	fire.direction = Vector2(0, -1)
	fire.gravity = Vector2(0, -70)
	fire.initial_velocity_max = 90.0
	fire.scale_amount_min = 3.0
	fire.scale_amount_max = 9.0
	fire.color = Color(1.0, 0.5, 0.15, 0.7)
	fire.emitting = false
	v.add_child(fire)
	var sisters: Array = []
	for i in 2:
		var pic := Sprite2D.new()
		pic.texture = load("res://assets/sprites/%s_front.png" % ["ram", "rem"][i])
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.scale = Vector2(2.1, 2.1)
		pic.position = Vector2(size.x * (0.4 + i * 0.2), size.y * 0.36)
		pic.modulate = Color(1.0, 0.85, 0.7)
		v.add_child(pic)
		sisters.append(pic)
	var label: Label = g._label("", 26, Color("#f8e8d0"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(label)
	label.position = Vector2(size.x * 0.12, size.y * 0.72)
	label.size = Vector2(size.x * 0.76, size.y * 0.3)
	for i in g.D.PAST.size():
		if i == 2:
			fire.emitting = true
		if i == 3:
			g._sfx("door")
			sisters[0].modulate = Color(0.6, 0.45, 0.45)
		label.text = g.loc(g.D.PAST[i])
		label.modulate.a = 0.0
		var tw := g.create_tween()
		tw.tween_property(label, "modulate:a", 1.0, 0.6)
		tw.tween_interval(3.0)
		tw.tween_property(label, "modulate:a", 0.0, 0.4)
		await tw.finished
	var out := g.create_tween()
	out.tween_property(v, "modulate:a", 0.0, 0.8)
	await out.finished
	v.queue_free()

func last_hunt() -> void:
	g._cutscene(true)
	g._night(true)
	g._music("danger")
	await c.hero_to(at("forest", 620, 700), 190.0)
	var ram := add("ram", "ram", "forest", 520, 740)
	await g.talk("search_rem")
	await _fight(10, null, "retry_last")
	g.pose(g.hero, "idle")
	ram = cast.get("ram")
	if ram == null or not is_instance_valid(ram):
		ram = add("ram", "ram", "forest", 520, 740)
	# wind magic clears the rest
	await g.talk("ram_wind")
	for i in 16:
		c.slash(g.player.position + Vector2(randf_range(-260, 260), randf_range(-190, 120)), randf() * TAU, Color("#b8f0c0"), 60.0)
		g._sfx("sword")
		await c.wait(0.05)
	var rem := add("rem", "rem", "forest", 1100, 700)
	_oni(rem, true)
	await c.walk(rem, g.player.position + Vector2(170, 0), 200.0)
	await g.talk("rem_wild")
	var pick: int = await g.ask("horn")
	if pick == 1:
		await g.talk("call_fail")
		await c.dash(rem, g.player.position + Vector2(56, 0), 0.25)
		await c.impact(g.player.position + Vector2(0, -50), Color("#7fd3f7"), 18.0)
		c.hurt(g.hero)
	await c.hero_to(rem.position + Vector2(-54, 0), 420.0)
	g.pose(g.hero, "point")
	await c.impact(rem.position + Vector2(0, -105), Color("#fff3b0"), 22.0, "click")
	_oni(rem, false)
	g.pose(g.hero, "idle")
	g._music("emotional")
	c.look(rem, g.player)
	c.cam(g.player.position + Vector2(30, 40), 1.75, 0.8)
	await g.talk("horn_hit")
	await g.ask("persuade")
	await g.talk("persuaded")
	c.cam_reset()
	# more beasts gather; the lord of the mansion ends it
	var beasts: Array = []
	for i in 12:
		var b: Sprite2D = g.combat.beast_sprite(["wolf", "boar", "demon"][i % 3])
		b.position = g.player.position + Vector2.from_angle(TAU * i / 12.0) * Vector2(360, 220)
		b.flip_h = cos(TAU * i / 12.0) > 0
		b.z_index = 12
		g.add_child(b)
		beasts.append(b)
	g._music("danger")
	await g.talk("surrounded")
	var ros := add("roswaal", "roswaal", "forest", 620, 200)
	ros.position = g.player.position + Vector2(0, -420)
	await c.jump(ros, g.player.position + Vector2(-40, -120), 140.0, 0.9)
	await g.talk("roswaal_arrives")
	g._sfx("sword")
	g._sfx("success")
	for b in beasts:
		c.burst(b.position, Color("#ff7a2a"), 45, 260.0, 12.0, -260.0, 0.9)
		c.burst(b.position, Color("#ffe27a"), 18, 160.0, 8.0, -200.0, 0.7)
		b.queue_free()
		c.shake(16.0, 0.12)
		await c.wait(0.05)
	c.flash(Color(1.0, 0.55, 0.2, 0.85), 1.2)
	await g.talk("forest_end")
	c.flash(Color.BLACK, 1.4)
	await c.wait(0.3)
	epilogue()

func epilogue() -> void:
	g._night(false)
	clear_cast()
	g.go("bedroom", at("bedroom", 330, 480))
	g.pose(g.hero, "idle")
	g._music("emotional")
	var rem := add("rem", "rem", "bedroom", 440, 470)
	var emilia := add("emilia", "emilia", "bedroom", 900, 300)
	c.look(rem, g.player)
	await g.talk("rem_morning")
	await c.walk(emilia, at("bedroom", 240, 500), 200.0)
	await g.talk("emilia_morning")
	await c.title_card(g.tr2("arc2_done"))
	g.quests.event("arc2")
	g._cutscene(false)
	g._advance_story(25)
