extends RefCounted
# People who walk around on their own: the capital, the village and the mansion.

# who, area, route (positions inside the area), walking speed
const ROUTES := [
	["merchant", "capital", [Vector2(1700, 1060), Vector2(1700, 1180), Vector2(1900, 1070)], 55],
	["guard", "capital", [Vector2(1460, 620), Vector2(1460, 900), Vector2(1620, 900), Vector2(1620, 620)], 62],
	["guard", "capital", [Vector2(500, 1010), Vector2(1300, 1010)], 60],
	["shopper", "capital", [Vector2(1300, 1040), Vector2(1430, 1180), Vector2(1700, 1180), Vector2(1800, 1070)], 58],
	["villager_woman", "capital", [Vector2(2500, 1000), Vector2(1750, 1000), Vector2(1750, 1240)], 64],
	["villager_man", "capital", [Vector2(200, 1020), Vector2(1100, 1030), Vector2(1400, 1150)], 72],
	["oldman", "capital", [Vector2(1420, 1180), Vector2(1420, 1360), Vector2(1660, 1360)], 34],
	["youth", "capital", [Vector2(1520, 1700), Vector2(1520, 1280), Vector2(1900, 1180), Vector2(2600, 1040)], 96],
	["lady", "capital", [Vector2(1640, 760), Vector2(1900, 1000), Vector2(2900, 1010)], 56],
	["farmer", "capital", [Vector2(3000, 1060), Vector2(2000, 1060), Vector2(1560, 1400), Vector2(1560, 1850)], 68],
	["villager_boy", "capital", [Vector2(1360, 1100), Vector2(1700, 1090), Vector2(1600, 1250), Vector2(1380, 1220)], 118],
	["villager_girl", "capital", [Vector2(1300, 1080), Vector2(1660, 1060), Vector2(1640, 1230), Vector2(1350, 1200)], 110],
	["granny", "capital", [Vector2(760, 990), Vector2(980, 990)], 28],
	["farmer", "village", [Vector2(400, 720), Vector2(900, 720), Vector2(960, 850)], 60],
	["granny", "village", [Vector2(1180, 600), Vector2(1300, 700), Vector2(1600, 700)], 30],
	["youth", "village", [Vector2(1900, 720), Vector2(1200, 720), Vector2(1100, 880), Vector2(820, 720)], 80],
	["shopper", "village", [Vector2(700, 600), Vector2(760, 900), Vector2(600, 720)], 52],
	["villager_boy", "village", [Vector2(1300, 940), Vector2(1600, 900), Vector2(1550, 1010), Vector2(1280, 1030)], 115],
	["villager_girl", "village", [Vector2(1250, 960), Vector2(1560, 930), Vector2(1500, 1040)], 108],
]

var g: Node2D
var people: Array = []

func _init(game: Node2D) -> void:
	g = game
	var index := 0
	for r in ROUTES:
		var origin: Vector2 = g.World2.AREAS[r[1]].position
		var route: Array = []
		for p in r[2]:
			route.append(origin + p)
		var node: Node2D = g.actor(r[0], route[0], 1.1)
		index += 1
		people.append({"node": node, "area": r[1], "route": route, "speed": float(r[3]), "to": 1, "wait": fmod(index * 0.7, 3.0), "back": false})

func step(delta: float) -> void:
	for p in people:
		var node: Node2D = p.node
		var here: bool = g.area == p.area
		node.visible = here
		if not here:
			continue
		var target: Vector2 = p.route[p.to]
		var near: bool = g.player.position.distance_to(node.position) < 46.0
		if p.wait > 0.0 or near or not g.lines.is_empty():
			p.wait = maxf(0.0, p.wait - delta)
			g.rest(node)
			continue
		var gap := target - node.position
		var move: float = p.speed * delta
		if gap.length() <= move:
			node.position = target
			if p.to == p.route.size() - 1:
				p.back = true
			elif p.to == 0:
				p.back = false
			p.to += -1 if p.back else 1
			p.wait = randf_range(0.4, 2.8) if randf() < 0.6 else 0.0
		else:
			node.position += gap.normalized() * move
			g.face(node, gap, clampf(p.speed / 11.0, 3.5, 10.0))
