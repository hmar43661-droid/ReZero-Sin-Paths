extends RefCounted
# All on-screen text: [English, Arabic]

const UI := {
	"new": ["New Game", "لعبة جديدة"], "continue": ["Continue", "استمرار"],
	"chars": ["Characters", "الشخصيات"], "settings": ["Settings", "الإعدادات"],
	"language": ["Language", "اللغة"], "lang_name": ["English", "العربية"],
	"quality": ["Quality", "الجودة"], "high": ["High", "عالية"], "low": ["Low", "واطئة"],
	"fps": ["Frame rate", "الفريمات"], "back": ["Back", "رجوع"], "menu": ["Menu", "القائمة"],
	"subtitle": ["Sin Paths  ·  fan game", "مسارات الخطيئة  ·  لعبة معجبين"],
	"sin_title": ["Choose your Sin Path", "اختر مسار الخطيئة"],
	"locked": ["Coming soon", "قريباً"], "loop": ["Loop", "الدورة"],
	"music": ["Music", "الموسيقى"], "sound": ["Sounds", "المؤثرات"], "on": ["On", "شغالة"], "off": ["Off", "مطفية"],
	"bag": ["Backpack", "الحقيبة"], "chest": ["Storage chest", "صندوق المخزن"], "use": ["Use", "استعمل"], "open": ["Open", "افتح"],
	"pick": ["Tap an item to see it.", "اضغط على غرض حتى تشوفه."], "day": ["Day", "يوم"],
	"talk": ["Talk", "تحدث"], "enter": ["Enter", "ادخل"],
}
const SINS := [["Pride", "الكبرياء"], ["Wrath", "الغضب"], ["Greed", "الجشع"], ["Sloth", "الكسل"], ["Lust", "الشهوة"], ["Gluttony", "الشراهة"], ["Envy", "الحسد"]]
const SIN_LINES := [
	["I don't need luck. Watch me close this deal.", "ما أحتاج حظ. شوفوني شلون أخلص الصفقة."],
	["Stealing from someone who trusted nobody? Not happening.", "تبوكين من وحدة بعيدة عن بيتها؟ ما أقبل."],
	["Whatever they're paying you, mine is worth more.", "مهما دافعين إلج، اللي عندي أغلى."],
	["Let's just trade. Arguing is so much work.", "خلينا نتبادل وبس. الجدال متعب."],
	["I made a promise to a silver-haired girl. I'm keeping it.", "وعدت البنية أم الشعر الفضي، وراح أوفي."],
	["Tell me everything. Who hired you, and why?", "احجيلي كلشي. منو استأجرج وليش؟"],
	["Someone else gets to be the hero? Not this time.", "غيري يصير البطل؟ مو هالمرة."],
]
const GOALS := [
	["Look around. Someone near the fountain seems worried.", "استكشف. أكو وحدة يم النافورة تبين قلقانة."],
	["Ask at the fruit stall about the thief.", "اسأل عن الحرامية يم بسطة الفواكه."],
	["Find the Loot House in the slums (south-east).", "دور على بيت المسروقات بالأحياء الفقيرة (جنوب شرق)."],
	["Return the insignia to the girl at the fountain.", "رجع الشارة للبنية يم النافورة."],
	["Arc 1 complete! Explore freely.", "خلص الآرك الأول! تجول براحتك."],
]
const ARCS := [
	["Arc 1 · The Capital", "الآرك ١ · العاصمة", ["subaru", "emilia", "puck", "felt", "rom", "elsa", "reinhard"]],
	["Arc 2 · The Mansion", "الآرك ٢ · القصر", ["ram", "rem", "beatrice", "roswaal"]],
	["Arc 3 · Return to the Capital", "الآرك ٣ · الرجوع للعاصمة", ["priscilla", "al", "felix", "julius", "wilhelm", "mimi"]],
	["Arc 4 · The Sanctuary", "الآرك ٤ · الملاذ", ["garfiel", "echidna", "frederica"]],
	["Arc 5 · City of Water", "الآرك ٥ · مدينة الماء", ["regulus"]],
]
const NAMES := {
	"subaru": ["Subaru", "سوبارو"], "emilia": ["Emilia", "إميليا"], "satella": ["Satella?", "ساتيلا؟"],
	"girl": ["Silver-haired girl", "البنية أم الشعر الفضي"], "felt": ["Felt", "فيلت"], "reinhard": ["Reinhard", "راينهارد"],
	"rom": ["Old Rom", "العم روم"], "vendor": ["Fruit seller", "أبو الفواكه"], "stranger": ["???", "؟؟؟"], "": ["", ""],
	"puck": ["Puck", "باك"], "elsa": ["Elsa", "إلسا"], "ram": ["Ram", "رام"], "rem": ["Rem", "ريم"], "beatrice": ["Beatrice", "بياتريس"], "roswaal": ["Roswaal", "روزوال"],
	"priscilla": ["Priscilla", "بريسيلا"], "al": ["Al", "آل"], "felix": ["Felix", "فيليكس"], "julius": ["Julius", "يوليوس"],
	"wilhelm": ["Wilhelm", "ويلهيلم"], "mimi": ["Mimi", "ميمي"], "garfiel": ["Garfiel", "غارفيل"],
	"echidna": ["Echidna", "إيكيدنا"], "frederica": ["Frederica", "فريدريكا"], "regulus": ["Regulus", "ريغولوس"],
}
# Dialogue lines: [speaker, English, Arabic]
const SCENES := {
	"intro": [
		["", "One moment you were leaving a convenience store. The next...", "قبل لحظة جنت طالع من الماركت، وفجأة..."],
		["subaru", "Stone streets, lizard-drawn carts... don't tell me I've been summoned to another world?!", "شوارع حجر وعربات تجرها سحالي... لا تكلي انسحبت لعالم ثاني؟!"],
		["subaru", "No cheat powers, no welcome party. Just me, a tracksuit and a phone.", "لا قوى خارقة ولا استقبال. بس آني وتراكسوتي وموبايلي."],
	],
	"again": [
		["", "Your chest tightens. You are standing here again, and nobody remembers but you.", "صدرك يضيق. رجعت واكف هنا، ومحد يتذكر غيرك."],
		["subaru", "Return by Death... This time I know she comes at the trade. I need help before she does.", "العودة بالموت... هالمرة أعرف تجي وقت الصفقة. لازم ألكه مساعدة."],
	],
	"meet": [
		["girl", "Excuse me. Have you seen a small insignia? Someone just snatched it from me.", "عفواً، شفت شارة صغيرة؟ هسه وحدة خطفتها مني."],
		["subaru", "I haven't, but I'm great at finding things. Probably. What's your name?", "ما شفتها، بس آني شاطر بالتدوير. أظن. شسمج؟"],
		["satella", "...Call me Satella. The thief ran past the market stalls.", "...سميني ساتيلا. الحرامية ركضت من صوب البسطات."],
		["puck", "I'm watching you, kid. Help my girl and we'll get along.", "عيني عليك يا ولد. ساعد بنتي ونصير أصدقاء."],
		["subaru", "A talking cat... Leave it to me!", "بزونة تحجي... عوفيها عليّ!"],
	],
	"wait": [["satella", "The thief went toward the market stalls.", "الحرامية راحت صوب البسطات."]],
	"vendor": [
		["vendor", "A blonde girl, fast as the wind? That's Felt. She sells what she takes.", "بنية شقرة سريعة مثل الهوا؟ هاي فيلت. تبيع اللي تاخذه."],
		["vendor", "Try the Loot House down in the slums. Old Rom runs it. Watch your pockets.", "روح لبيت المسروقات بالأحياء الفقيرة. صاحبه العم روم. دير بالك على جيوبك."],
	],
	"vendor_idle": [["vendor", "Fresh appas! You buying or just looking?", "تفاح طازج! تشتري لو بس تباوع؟"]],
	"reinhard": [["reinhard", "You look lost, friend. If trouble finds you, shout. I have good ears.", "تبين ضايع يا صاحبي. إذا صارت مشكلة صيح، سمعي قوي."]],
	"loot": [
		["rom", "Hm? A customer in strange clothes. Sit. Felt, you've got a buyer.", "ها؟ زبون بملابس غريبة. اكعد. فيلت، إجاج مشتري."],
		["felt", "You want the insignia? Show me what you've got.", "تريد الشارة؟ راويني شعندك."],
	],
	"deal": [
		["subaru", "This is a 'metia'. It freezes a moment in time. Say cheese!", "هذا «ميتيا». يجمّد اللحظة. ابتسمي!"],
		["rom", "Well, I'll be... That's worth twenty holy coins, easy.", "شنو هذا... يسوى عشرين قطعة ذهب وأكثر."],
		["felt", "Deal! The insignia is yours.", "اتفقنا! الشارة إلك."],
		["", "The door creaks. Someone steps in out of the dusk.", "الباب يصرّ. أحد يدخل من ظلمة المغرب."],
		["stranger", "What a lovely reunion. I'll be taking that insignia... and your lives.", "شكد لمّة حلوة. آخذ الشارة... وأرواحكم."],
	],
	"grab": [["felt", "Grabbing? In my own hideout? Get out, and come back with a real offer.", "تخطف؟ وبمكاني؟ اطلع وارجع بعرض عدل."]],
	"shout": [["subaru", "REINHARD! You said to shout, so I'm SHOUTING!", "راينهارد! كلت صيح، وهياني دا أصيح!"]],
	"save": [
		["reinhard", "It's over. She fled. Is anyone hurt?", "خلصت. هربت. أحد تأذى؟"],
		["felt", "What kind of monster are you, knight...", "إنت أي نوع من الوحوش يا فارس..."],
		["rom", "My poor roof. Still... we're alive.", "سكف بيتي راح. بس... إحنا عايشين."],
		["subaru", "I've got the insignia. Time to give it back.", "الشارة عندي. وقت أرجعها."],
	],
	"death": [["", "Behind you, something moves. Too fast to see...", "وراك شي يتحرك. أسرع من إنك تشوفه..."]],
	"buy": [["vendor", "Two coins, one appa. Here you go!", "عملتين بتفاحة. تفضل!"]],
	"nophone": [["subaru", "My phone... I must have left it in the storage chest.", "موبايلي... أكيد خليته بصندوق المخزن."]],
	"noinsignia": [["subaru", "I left the insignia in the storage chest. Better get it.", "خليت الشارة بصندوق المخزن. خل أجيبها."]],
	"end": [
		["satella", "You really found it. Why would you go so far for a stranger?", "صدك لكيتها. ليش تتعب هالكد لوحدة ما تعرفها؟"],
		["subaru", "You can pay me back with one thing: your real name.", "ردي الدين بشغلة وحدة: اسمج الحقيقي."],
		["emilia", "...Emilia. Just Emilia. Thank you, Subaru.", "...إميليا. إميليا وبس. شكراً سوبارو."],
		["", "ARC 1 COMPLETE. The mansion awaits in Arc 2.", "خلص الآرك الأول. القصر ينتظرك بالآرك الثاني."],
	],
	"after": [["emilia", "Come by the mansion soon. Lord Roswaal will want to meet you.", "مرّ على القصر قريباً. اللورد روزوال يريد يشوفك."]],
	"locked_door": [["", "The door is shut. There's no reason to go in yet.", "الباب مقفول. بعد ماكو سبب تدخل."]],
}
# Subaru's face for particular lines: scene -> line number -> mood
const MOODS := {
	"intro": {1: "shocked", 2: "worried"}, "again": {1: "worried"}, "shout": {0: "shocked"},
	"meet": {0: "worried", 1: "happy", 2: "embarrassed", 4: "confused"},
	"loot": {0: "surprised", 1: "angry"}, "deal": {0: "happy", 1: "shocked", 2: "happy"},
	"grab": {0: "angry"}, "save": {1: "shocked", 2: "sad", 3: "happy"},
	"end": {0: "surprised", 1: "happy", 2: "happy"}, "after": {0: "happy"}, "noinsignia": {0: "worried"}, "nophone": {0: "confused"},
}
# Text of the opening cinematic
const OPENING := [
	["Late night. Just a quick trip to the convenience store...", "آخر الليل. بس طلعة سريعة للماركت..."],
	["...why is the air suddenly so warm?", "...ليش الجو صار دافي فجأة؟"],
	["ARC 1  ·  THE CAPITAL", "الآرك ١  ·  العاصمة"],
]
const CHOICES := {
	"trade": [["Offer your phone", "اعرض موبايلك"], ["Snatch the insignia", "اخطف الشارة"]],
	"fight": [["Fight her with a club", "قاتلها بالعصا"], ["Hide behind the counter", "اختل ورا الميز"], ["Shout for Reinhard", "صيح على راينهارد"]],
}
