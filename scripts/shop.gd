extends RefCounted
# What the merchants sell. Upgrades are bought once and kept.

const Inv := preload("res://scripts/inventory.gd")
const GOODS := [["appa", 3], ["chips", 2], ["bandage", 6]]
const UPGRADES := [
	["stick", 25, ["Sturdy stick", "عصا قوية"], ["Your strikes do double damage.", "ضربتك تأذي الضعف."]],
	["charm", 30, ["Lucky charm", "خرزة الحظ"], ["One extra heart in fights.", "قلب زايد بالقتال."]],
	["shoes", 20, ["Running shoes", "حذاء ركض"], ["Running tires you half as much.", "الركض يتعبك النص."]],
]
