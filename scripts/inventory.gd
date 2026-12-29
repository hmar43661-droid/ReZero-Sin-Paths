extends RefCounted
# Bag, hotbar and storage chest.

const SLOTS := 24
const HOT := 8
const ITEMS := {
	"phone": {"name": ["Phone", "الموبايل"], "info": ["Your 'metia'. It might be worth a lot here.", "«الميتيا» مالتك. يمكن تسوى هواي هنا."]},
	"chips": {"name": ["Corn snack", "چبس ذرة"], "info": ["Restores 30 energy.", "يرجع ٣٠ طاقة."], "energy": 30},
	"coin": {"name": ["Copper coin", "عملة نحاس"], "info": ["Two coins buy an appa.", "عملتين تشتري تفاحة."]},
	"appa": {"name": ["Appa", "آبا (تفاح)"], "info": ["Restores 50 energy.", "يرجع ٥٠ طاقة."], "energy": 50},
	"bandage": {"name": ["Bandage", "ضماد"], "info": ["Heals one heart during a fight.", "يرجع قلب وقت القتال."], "energy": 20},
	"insignia": {"name": ["Insignia", "الشارة"], "info": ["It belongs to the silver-haired girl.", "تخص البنية أم الشعر الفضي."]},
}

var bag: Array = []
var chest: Array = []

func reset() -> void:
	bag = [["phone", 1], ["chips", 2]]
	chest = [["appa", 1]]

static func count(list: Array, id: String) -> int:
	for s in list:
		if s[0] == id:
			return s[1]
	return 0

static func add(list: Array, id: String, n := 1) -> bool:
	for s in list:
		if s[0] == id:
			s[1] += n
			return true
	if list.size() >= SLOTS:
		return false
	list.append([id, n])
	return true

static func take(list: Array, id: String, n := 1) -> bool:
	for i in list.size():
		if list[i][0] == id and list[i][1] >= n:
			list[i][1] -= n
			if list[i][1] == 0:
				list.remove_at(i)
			return true
	return false

static func slot(stack: Array, size: int, call := Callable()) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	if not stack.is_empty():
		var icon := TextureRect.new()
		icon.texture = load("res://assets/items/%s.png" % stack[0])
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(icon)
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		if stack[1] > 1:
			var n := Label.new()
			n.text = str(stack[1])
			n.add_theme_font_size_override("font_size", 18)
			n.add_theme_color_override("font_outline_color", Color.WHITE)
			n.add_theme_constant_override("outline_size", 6)
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(n)
			n.position = Vector2(size - 30, size - 30)
	if call.is_valid():
		b.pressed.connect(call)
	return b
