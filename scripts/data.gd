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
	"talk": ["Talk", "تحدث"], "enter": ["Enter", "ادخل"], "map": ["Map", "الخريطة"],
	"p_castle": ["Royal Castle", "القلعة الملكية"], "p_market": ["Market", "السوق"], "p_alley": ["Back alley", "الزقاق"], "p_slums": ["Slums", "الأحياء الفقيرة"], "p_loot": ["Loot House", "بيت المسروقات"],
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
	["A new world. Ask at the fruit stall how things work here.", "عالم جديد. اسأل يم بسطة الفواكه شلون الأمور هنا."],
	["Explore the back alley west of the market.", "استكشف الزقاق غرب السوق."],
	["Help her: ask the fruit stall about the thief.", "ساعدها: اسأل يم بسطة الفواكه عن الحرامية."],
	["Go to the Loot House in the slums (south-east).", "روح لبيت المسروقات بالأحياء الفقيرة (جنوب شرق)."],
	["You're back? Talk to the fruit seller.", "رجعت؟ احجي ويا أبو الفواكه."],
	["Get to the Loot House before the thief does.", "اوصل لبيت المسروقات قبل الحرامية."],
	["You need help. Walk into the back alley again.", "تحتاج مساعدة. ادخل الزقاق مرة ثانية."],
	["Reinhard is near. Go and trade for the insignia.", "راينهارد قريب. روح بادل على الشارة."],
	["Arc 1 complete! Explore the capital.", "خلص الآرك الأول! تجول بالعاصمة."],
]
const ARCS := [
	["Arc 1 · The Capital", "الآرك ١ · العاصمة", ["subaru", "emilia", "puck", "felt", "rom", "elsa", "reinhard", "ton", "chin", "kan"]],
	["Arc 2 · The Mansion", "الآرك ٢ · القصر", ["ram", "rem", "beatrice", "roswaal"]],
	["Arc 3 · Return to the Capital", "الآرك ٣ · الرجوع للعاصمة", ["priscilla", "al", "felix", "julius", "wilhelm", "mimi"]],
	["Arc 4 · The Sanctuary", "الآرك ٤ · الملاذ", ["garfiel", "echidna", "frederica"]],
	["Arc 5 · City of Water", "الآرك ٥ · مدينة الماء", ["regulus"]],
]
const NAMES := {
	"subaru": ["Subaru", "سوبارو"], "emilia": ["Emilia", "إميليا"], "satella": ["Satella?", "ساتيلا؟"],
	"girl": ["Silver-haired girl", "البنية أم الشعر الفضي"], "felt": ["Felt", "فيلت"], "reinhard": ["Reinhard", "راينهارد"],
	"rom": ["Old Rom", "العم روم"], "vendor": ["Fruit seller", "أبو الفواكه"], "stranger": ["???", "؟؟؟"], "": ["", ""],
	"puck": ["Puck", "باك"], "ton": ["Ton", "تون"], "chin": ["Chin", "تشين"], "kan": ["Kan", "كان"], "elsa": ["Elsa", "إلسا"], "ram": ["Ram", "رام"], "rem": ["Rem", "ريم"], "beatrice": ["Beatrice", "بياتريس"], "roswaal": ["Roswaal", "روزوال"],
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
		["subaru", "Okay. Step one: find out how this place works. That fruit stall looks friendly... ish.", "زين. أول خطوة: أفهم شلون يمشي هذا المكان. بسطة الفواكه تبين مرحبة... تقريباً."],
	],
	"money": [
		["vendor", "Welcome! Fresh appas, sweetest in the capital of Lugunica!", "هلا بيك! آبا طازج، أحلى شي بعاصمة لوغونيكا!"],
		["subaru", "I'll take one. Do you accept... yen?", "آخذ وحدة. تقبلون... ين ياباني؟"],
		["vendor", "Never seen that in my life. Holy coins, gold, silver, copper. No coins, no appa!", "بحياتي ما شايف هيج. عملة مقدسة، ذهب، فضة، نحاس. ماكو فلوس ماكو تفاح!"],
		["subaru", "So I'm broke. In a fantasy world. Fantastic. I'll go get some air.", "يعني مفلس. وبعالم خيالي. روعة. خل أروح أشم هوا."],
	],
	"thugs": [
		["ton", "Well, look at this. Strange clothes, soft hands.", "شوفوا منو إجانا. ملابس غريبة وإيدين ناعمة."],
		["chin", "Empty your pockets and nobody gets hurt. Much.", "فرغ جيوبك ومحد يتأذى. هواي."],
		["kan", "Yeah! What Chin said!", "إي! مثل ما كال تشين!"],
		["subaru", "Ah, the tutorial fight. Surely this is where my hidden power wakes up.", "آها، معركة التدريب. أكيد هنا تطلع قوتي المخفية."],
	],
	"stop": [["girl", "That's enough. Step away from him.", "يكفي. ابتعدوا عنه."]],
	"meet": [
		["girl", "Excuse me. Have you seen a small insignia? A girl just snatched it from me.", "عفواً، شفت شارة صغيرة؟ هسه وحدة خطفتها مني."],
		["subaru", "That blur that ran past? You saved me, so let me help you find it.", "ذاك الخيال اللي ركض؟ إنتي خلصتيني، خليني أساعدج تلكيها."],
		["girl", "You don't owe me anything. I didn't do it for you.", "ما إلك دين يمي. ما سويتها علمودك."],
		["subaru", "Then I'm not helping for you either. What's your name?", "لعد آني هم ما راح أساعد علمودج. شسمج؟"],
		["satella", "...Call me Satella.", "...سميني ساتيلا."],
		["puck", "I'm Puck. I'm watching you, kid. Help my girl and we'll get along.", "آني باك. عيني عليك يا ولد. ساعد بنتي ونصير أصدقاء."],
	],
	"vendor": [
		["vendor", "A blonde girl, fast as the wind? That's Felt. She sells what she takes.", "بنية شقرة سريعة مثل الهوا؟ هاي فيلت. تبيع اللي تاخذه."],
		["vendor", "Try the Loot House down in the slums. Old Rom runs it. Go before dark.", "روح لبيت المسروقات بالأحياء الفقيرة. صاحبه العم روم. روح قبل الظلمة."],
		["satella", "Then that's where we're going.", "إذن هناك راح نروح."],
	],
	"vendor_again": [
		["vendor", "Welcome! Fresh appas! ...First time here, stranger?", "هلا بيك! آبا طازج! ...أول مرة أشوفك يا غريب؟"],
		["subaru", "First time? We just spoke. The girl, the insignia, the Loot House...", "أول مرة؟ هسه حجينا. البنية والشارة وبيت المسروقات..."],
		["vendor", "I'd remember clothes like yours. Buy something or move along.", "ملابس مثل هاي ما تنسى. اشتري لو امشي."],
		["subaru", "The sun's back where it was. And she isn't with me. Did I... go back in time?", "الشمس رجعت بمكانها. وهيه مو وياي. آني... رجعت بالزمن؟"],
		["subaru", "If that wasn't a dream, I have to reach the Loot House first.", "إذا ما جان حلم، لازم أوصل لبيت المسروقات قبلها."],
	],
	"vendor_idle": [["vendor", "Fresh appas! Two copper coins each.", "تفاح طازج! الوحدة بعملتين."]],
	"buy": [["vendor", "Two coins, one appa. Here you go!", "عملتين بتفاحة. تفضل!"]],
	"veg": [["", "Crates of vegetables you have never seen. One of them blinks.", "صناديق خضروات ما شايفها بحياتك. وحدة منهن رمشت."]],
	"cloth": [["", "Bolts of dyed cloth. Nothing here looks like a tracksuit.", "لفات قماش ملونة. ماكو شي يشبه التراكسوت."]],
	"well": [["", "Cool water at the bottom. Your reflection looks tired.", "مي بارد بالقعر. انعكاسك يبين تعبان."]],
	"sign": [["", "The letters are unreadable. The arrows point to the castle and the slums.", "الحروف ما تنقرا. الأسهم تأشر للقلعة وللأحياء الفقيرة."]],
	"visit1": [
		["rom", "Customers, at this hour? Speak up, the pair of you.", "زباين بهالوقت؟ احجوا إنتو الاثنين."],
		["subaru", "We're looking for an insignia. A girl named Felt took it.", "ندور على شارة. أخذتها وحدة اسمها فيلت."],
		["felt", "Depends. What'll you pay?", "حسب. شكد تدفعون؟"],
		["satella", "It's mine. I won't pay for what's mine.", "هاي مالتي. ما أدفع على شي هو إلي."],
	],
	"elsa_door": [["", "The door creaks. A woman in black steps in out of the dusk.", "الباب يصرّ. وحدة لابسة أسود تدخل من ظلمة المغرب."]],
	"elsa_threat": [["stranger", "Such a lively room. I'd love to see what's inside all of you.", "شكد غرفة حيوية. أحب أشوف شكو داخلكم."]],
	"elsa_threat2": [["elsa", "I hired you to steal it, Felt, not to sell it to someone else.", "وظفتج تبوكيها يا فيلت، مو تبيعيها لغيري."]],
	"elsa_threat3": [
		["elsa", "A change of buyer? Then the deal is off... along with your heads.", "المشتري تغير؟ إذن الصفقة انلغت... ورؤوسكم وياها."],
		["subaru", "Not this time. I've seen your every move.", "مو هالمرة. شايف كل حركاتج."],
	],
	"dying1": [
		["subaru", "Cold... I can't move. Wait... just wait for me...", "برد... ما أگدر أتحرك. انتظري... بس انتظريني..."],
		["", "Her hand slips from yours. I will save you. I swear it.", "إيدها تنزلق من إيدك. راح أخلصج. أحلف."],
	],
	"dying2": [["subaru", "Again... the same ending. Then I'll go back. As many times as it takes.", "مرة ثانية... نفس النهاية. إذن أرجع. شكد ما يحتاج."]],
	"again": [
		["", "Your chest tightens. You are standing by the stall again. The sun is high.", "صدرك يضيق. رجعت واكف يم البسطة. والشمس بنص السما."],
		["subaru", "Huh? My stomach's fine. The fruit stall... was I dreaming?", "ها؟ بطني سالمة. بسطة الفواكه... جنت دا أحلم؟"],
	],
	"again2": [
		["subaru", "Return by Death. I die, the world rewinds, and only I remember.", "العودة بالموت. أموت، والعالم يرجع، وبس آني أتذكر."],
		["subaru", "I can't beat her alone. I need someone strong. The alley... there were guards nearby.", "ما أگدرلها وحدي. أحتاج واحد قوي. الزقاق... جان أكو حرس قريبين."],
	],
	"rom2": [
		["rom", "A customer in strange clothes. What brings you to my place?", "زبون بملابس غريبة. شجابك لمكاني؟"],
		["subaru", "Felt is coming with an insignia. I want to buy it.", "فيلت جاية وياها شارة. أريد أشتريها."],
		["rom", "Now how would you know that? Sit. Drink your milk.", "وإنت منين تدري؟ اكعد. اشرب حليبك."],
	],
	"felt2": [
		["felt", "Old man, I got it! ...Who's this?", "عمو، جبتها! ...منو هذا؟"],
		["rom", "Says he wants to buy what you're carrying.", "يكول يريد يشتري اللي وياج."],
		["felt", "I've already got a buyer. Make it worth my while.", "عندي مشتري أصلاً. خليها تستاهل."],
	],
	"visit3": [
		["rom", "Back again? Funny, I feel like I've poured you milk before.", "رجعت؟ غريبة، أحس سبق وصبيتلك حليب."],
		["felt", "You want the insignia? Show me what you've got.", "تريد الشارة؟ راويني شعندك."],
	],
	"deal": [
		["subaru", "This is a 'metia'. A camera inside freezes a moment in time. Say cheese!", "هذا «ميتيا». بيه كاميرا تجمّد اللحظة. ابتسمي!"],
		["felt", "That's... me? Inside the little box?", "هاي... آني؟ داخل الصندوق الزغير؟"],
		["rom", "Well, I'll be. That's worth twenty holy coins, easy.", "شنو هذا... يسوى عشرين عملة مقدسة وأكثر."],
		["felt", "Deal! Your box for the insignia.", "اتفقنا! صندوقك مقابل الشارة."],
	],
	"grab": [["felt", "Grabbing? In my own hideout? Try a real offer.", "تخطف؟ وبمكاني؟ قدم عرض عدل."]],
	"nophone": [["subaru", "My phone... I must have left it in the storage chest.", "موبايلي... أكيد خليته بصندوق المخزن."]],
	"thugs_again": [
		["ton", "Oi. You with the strange clothes.", "هيه. أبو الملابس الغريبة."],
		["subaru", "You three again. Ton, Chin, Kan. Right on schedule.", "إنتو مرة ثانية. تون وتشين وكان. بالموعد بالضبط."],
		["chin", "How does he know our names?!", "منين يعرف أسامينا؟!"],
	],
	"stabbed": [["subaru", "A knife... I got careless... Fine. One more time.", "سكين... غفلت... ماشي. مرة لخ."]],
	"guards": [["subaru", "GUARDS! SOMEBODY HELP! THREE ON ONE OVER HERE!", "يا حرس! فزعة! ثلاثة على واحد هنا!"]],
	"rein_alley": [
		["reinhard", "That will do. Reinhard van Astrea. Shall we continue?", "كافي هيج. آني راينهارد فان أستريا. نكمل؟"],
		["ton", "The Sword Saint?! Run!", "قديس السيف؟! اهربوا!"],
	],
	"rein_after": [
		["subaru", "You saved me. A silver-haired girl might need you too, in the slums tonight.", "خلصتني. أكو بنية شعرها فضي يمكن تحتاجك هم، الليلة بالأحياء الفقيرة."],
		["reinhard", "Then if trouble finds you, shout. I have good ears.", "إذن إذا صارت مشكلة صيح. سمعي قوي."],
	],
	"rom_down": [["subaru", "Old man! Hang on!", "عمو! اصمد!"]],
	"emilia_in": [
		["satella", "I found you, thief. ...And who are you, cutting up people?", "لكيتج يا حرامية. ...وإنتي منو تكصين بالناس؟"],
		["puck", "Bad luck, lady. My daughter's here, and so am I.", "حظج مو زين. بنتي هنا، وآني وياها."],
	],
	"puck_fade": [["puck", "It's past my bedtime... Don't let anything happen to her.", "فات وقت نومي... لا تخلي شي يصيرلها."]],
	"rein_in": [
		["subaru", "REINHARD!", "راينهارد!"],
		["reinhard", "You called, so I came. The Bowel Hunter, I presume.", "صحت وإجيت. صائدة الأحشاء، مو؟"],
		["reinhard", "Felt, get behind me. This won't take long.", "فيلت، صيري وراي. ما تطول."],
	],
	"rein_sword": [["reinhard", "An old sword will have to do. Witness the line of the Sword Saint.", "سيف عتيق يكفي. شوفي نسل قديس السيف."]],
	"calm": [
		["subaru", "Is it... over? We actually made it past sunset.", "خلصت...؟ صدك عبرنا المغرب."],
		["satella", "You really found it. Why go so far for a stranger?", "صدك لكيتها. ليش تتعب هالكد لوحدة ما تعرفها؟"],
		["elsa", "Not... yet.", "بعد... ما خلصت."],
	],
	"name": [
		["satella", "Don't move! Why did you jump in front of me?", "لا تتحرك! ليش ذبيت نفسك كدامي؟"],
		["subaru", "You can pay me back with one thing... your real name.", "ردي الدين بشغلة وحدة... اسمج الحقيقي."],
		["emilia", "...Emilia. Just Emilia. Thank you, Subaru.", "...إميليا. إميليا وبس. شكراً سوبارو."],
		["subaru", "Emilia... That was worth every single loop.", "إميليا... تستاهل كل دورة."],
	],
	"end": [["", "ARC 1 COMPLETE. The mansion awaits in Arc 2.", "خلص الآرك الأول. القصر ينتظرك بالآرك الثاني."]],
	"reinhard": [["reinhard", "The capital is calm today. Walk with care all the same.", "العاصمة هادئة اليوم. بس دير بالك."]],
	"after": [["emilia", "Come by the mansion soon. Lord Roswaal will want to meet you.", "مرّ على القصر قريباً. اللورد روزوال يريد يشوفك."]],
	"locked_door": [["", "The door is shut. There's no reason to go in yet.", "الباب مقفول. بعد ماكو سبب تدخل."]],
}
# Faces for particular lines: scene -> line number -> mood
const MOODS := {
	"intro": {1: "shocked", 2: "worried", 3: "neutral"}, "money": {1: "happy", 2: "angry", 3: "sad"},
	"thugs": {0: "happy", 1: "angry", 2: "happy", 3: "happy"}, "stop": {0: "angry"},
	"meet": {0: "worried", 1: "happy", 2: "neutral", 3: "happy", 4: "embarrassed"},
	"vendor": {2: "neutral"}, "vendor_again": {1: "confused", 3: "shocked", 4: "worried"},
	"visit1": {0: "surprised", 2: "happy", 3: "angry"}, "elsa_threat": {0: "happy"}, "elsa_threat2": {0: "happy"}, "elsa_threat3": {0: "happy", 1: "angry"},
	"dying1": {0: "sad"}, "dying2": {0: "sad"}, "again": {1: "confused"}, "again2": {0: "worried", 1: "angry"},
	"rom2": {0: "surprised", 1: "neutral", 2: "surprised"}, "felt2": {0: "happy", 2: "angry"}, "visit3": {0: "confused", 1: "happy"},
	"deal": {0: "happy", 1: "shocked", 2: "surprised", 3: "happy"}, "grab": {0: "angry"}, "nophone": {0: "confused"},
	"thugs_again": {0: "angry", 1: "happy", 2: "shocked"}, "stabbed": {0: "sad"}, "guards": {0: "shocked"},
	"rein_alley": {0: "neutral", 1: "shocked"}, "rein_after": {0: "happy", 1: "happy"}, "rom_down": {0: "shocked"},
	"emilia_in": {0: "angry"}, "puck_fade": {}, "rein_in": {0: "shocked", 1: "happy", 2: "angry"},
	"calm": {0: "surprised", 1: "surprised"}, "name": {0: "worried", 1: "happy", 2: "happy", 3: "happy"}, "after": {0: "happy"},
}
# Text of the opening cinematic
const OPENING := [
	["Late night. Just a quick trip to the convenience store...", "آخر الليل. بس طلعة سريعة للماركت..."],
	["...why is the air suddenly so warm?", "...ليش الجو صار دافي فجأة؟"],
	["ARC 1  ·  THE CAPITAL", "الآرك ١  ·  العاصمة"],
]
const CHOICES := {
	"alley1": [["Fight them", "قاتلهم"], ["Talk your way out", "دبرها بالحجي"]],
	"alley2": [["Fight them", "قاتلهم"], ["Shout for the guards", "صيح على الحرس"]],
	"trade": [["Offer your phone", "اعرض موبايلك"], ["Snatch the insignia", "اخطف الشارة"]],
	"visit1": [["Stand in front of her", "وكف كدامها"], ["Hide behind the barrels", "اختل ورا البراميل"]],
	"visit2": [["Let Rom handle it", "عوفها على روم"], ["Protect Felt", "احمي فيلت"]],
}
