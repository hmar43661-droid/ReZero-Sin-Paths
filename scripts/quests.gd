extends RefCounted
# Side tasks. Finishing one pays coins to spend in the shop.

const Inv := preload("res://scripts/inventory.gd")
# id, event, goal, reward, repeatable, name [en, ar], what to do [en, ar]
const LIST := [
	["vendor", "vendor", 1, 3, false, ["First words", "أول سالفة"], ["Talk to the fruit seller.", "احجي ويا أبو الفواكه."]],
	["chest", "chest", 1, 2, false, ["Pack your things", "رتب غراضك"], ["Open the storage chest.", "افتح صندوق المخزن."]],
	["coins", "pickup", 5, 5, false, ["Sharp eyes", "عين حادة"], ["Pick up coins or fruit around the capital.", "لم عملات أو تفاح من العاصمة."]],
	["buy", "buy", 1, 3, false, ["First purchase", "أول تسوقة"], ["Buy something from a shop.", "اشتري شي من الدكان."]],
	["arc1", "arc1", 1, 20, false, ["The silver-haired girl", "أم الشعر الفضي"], ["Finish Arc 1.", "خلص الآرك الأول."]],
	["greet", "greet", 5, 8, false, ["Good neighbour", "جيران طيبين"], ["Talk to five people of the mansion.", "احجي ويا خمسة من أهل القصر."]],
	["clean", "clean", 6, 10, true, ["Spotless", "نظافة تامة"], ["Clean six dirty spots.", "نظف ست أماكن وسخة."]],
	["village", "village", 4, 8, false, ["Friend of Arlam", "صديق آرلام"], ["Talk to four people in Arlam village.", "احجي ويا أربعة بقرية آرلام."]],
	["beasts", "beast", 10, 15, true, ["Beast hunter", "صياد الوحوش"], ["Defeat ten mabeasts.", "اقضي على عشر وحوش."]],
	["arc2", "arc2", 1, 40, false, ["The turbulent week", "الأسبوع المضطرب"], ["Finish Arc 2.", "خلص الآرك الثاني."]],
]

var g: Node2D
var data := {}   # id -> {"n": count, "done": bool, "times": int, "seen": []}

func _init(game: Node2D) -> void:
	g = game

func entry(id: String) -> Dictionary:
	if not data.has(id):
		data[id] = {"n": 0, "done": false, "times": 0, "seen": []}
	return data[id]

# A key makes the same person or thing count only once.
func event(name: String, key := "") -> void:
	for q in LIST:
		if q[1] != name:
			continue
		var e := entry(q[0])
		if e.done or (key != "" and key in e.seen):
			continue
		if key != "":
			e.seen.append(key)
		e.n += 1
		if e.n >= q[2]:
			e.times += 1
			if q[4]:
				e.n = 0
				e.seen = []
			else:
				e.done = true
			Inv.add(g.inv.bag, "coin", q[3])
			g._sfx("quest_done")
			g.banner("%s  ·  %s  +%d ●" % [g.tr2("quest_done"), g.loc(q[5]), q[3]])
			g._refresh_hotbar()
		g._store()
