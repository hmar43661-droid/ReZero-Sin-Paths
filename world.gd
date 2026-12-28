extends Node2D

const TILE := 32
const WORLD_SIZE := Vector2(1280, 960)
const SINS := ["الكبرياء", "الغضب", "الجشع", "الكسل", "الشهوة", "الشراهة", "الحسد"]
const SIN_DESC := [
    "تؤمن أن بإمكانك تغيير مصير الجميع بقوتك وإرادتك.",
    "تواجه الظلم مباشرة، حتى لو أشعلت المواجهة صراعاً أكبر.",
    "تبحث عن كل معلومة وحليف وفرصة لصالحك.",
    "تتجنب المخاطرة وتبحث عن الطريق الأقل كلفة.",
    "تسعى إلى القرب والروابط العاطفية وتضعها فوق الحسابات.",
    "تريد معرفة كل شيء وتجربة كل احتمال.",
    "تقارن مصيرك بالآخرين وترفض أن تبقى في الظل."
]

var player: CharacterBody2D
var hud: CanvasLayer
var message_label: Label
var dialogue_panel: Panel
var dialogue_label: Label
var next_button: Button
var choices_box: VBoxContainer
var sin_panel: Panel
var touch_layer: Control
var dialogue_lines: Array[String] = []
var dialogue_index := 0
var current_sin := ""
var chapter := 0
var insignia_found := false
var rom_puzzle_solved := false
var unlocked := {}
var flags := {}
var interactables: Array[Dictionary] = []

func _ready() -> void:
    player = get_node("Player")
    _setup_world()
    _build_hud()
    _show_sin_selection()

func _process(_delta: float) -> void:
    player.can_move = not dialogue_panel.visible and not is_instance_valid(sin_panel)
    if Input.is_action_just_pressed("interact") and not dialogue_panel.visible and not sin_panel.visible:
        _interact()

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#6f9a70"))
    for x in range(0, int(WORLD_SIZE.x), TILE):
        for y in range(0, int(WORLD_SIZE.y), TILE):
            var shade := ((x / TILE + y / TILE) % 2 == 0)
            draw_rect(Rect2(x, y, TILE, TILE), Color("#739e73") if shade else Color("#6d966d"))
    # Cobblestone roads and plaza
    draw_rect(Rect2(0, 390, WORLD_SIZE.x, 120), Color("#b7a17c"))
    draw_rect(Rect2(565, 0, 150, WORLD_SIZE.y), Color("#b7a17c"))
    draw_rect(Rect2(430, 320, 420, 260), Color("#c5ae87"))
    for x in range(0, 1280, 32):
        draw_line(Vector2(x, 390), Vector2(x, 510), Color("#a18c6d"), 1)
    # Trees
    for p in [Vector2(90,100),Vector2(160,160),Vector2(1090,110),Vector2(1170,210),Vector2(100,760),Vector2(1140,790),Vector2(1040,680)]:
        draw_rect(Rect2(p.x-5,p.y+8,10,17),Color("#79533a"))
        draw_rect(Rect2(p.x-15,p.y-8,30,25),Color("#356b48"))
        draw_rect(Rect2(p.x-10,p.y-15,20,14),Color("#478657"))
    # Buildings: simple readable pixel-art silhouettes
    _draw_building(Vector2(150,250), "نُزُل المدينة", Color("#9d6650"))
    _draw_building(Vector2(900,245), "متجر", Color("#8a6c9d"))
    _draw_building(Vector2(170,620), "بيت قديم", Color("#9b815c"))
    _draw_building(Vector2(930,650), "مبنى الحرس", Color("#6b7894"))
    _draw_building(Vector2(590,90), "بوابة السوق", Color("#8c7654"))
    # الشخصيات
    for item in interactables:
        if item.type == "npc":
            var p: Vector2 = item.position
            draw_circle(p + Vector2(0, -8), 7, Color("#f1c5a4"))
            draw_rect(Rect2(p.x - 7, p.y - 2, 14, 15), Color("#7b5ea7"))
            draw_string(ThemeDB.fallback_font, p + Vector2(-20, -20), item.title, HORIZONTAL_ALIGNMENT_CENTER, 40, 12, Color.WHITE)

func _draw_building(pos: Vector2, label: String, wall: Color) -> void:
    draw_rect(Rect2(pos.x-65,pos.y-42,130,88), wall)
    draw_rect(Rect2(pos.x-75,pos.y-53,150,20), Color("#543f48"))
    draw_rect(Rect2(pos.x-12,pos.y+12,24,34), Color("#4a3530"))
    draw_rect(Rect2(pos.x-48,pos.y-20,22,22), Color("#b8d5d2"))
    draw_rect(Rect2(pos.x+26,pos.y-20,22,22), Color("#b8d5d2"))
    draw_string(ThemeDB.fallback_font, Vector2(pos.x-48,pos.y-60), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#fff3d7"))

func _setup_world() -> void:
    player.position = Vector2(630, 710)
    _ensure_interact_input()
    _add_solid_border()
    _add_interactable("إميليا", Vector2(650, 435), "emilia")
    _add_interactable("ريمه", Vector2(760, 445), "rem")
    _add_interactable("رام", Vector2(800, 445), "ram")
    _add_interactable("روم", Vector2(220, 620), "rom")
    _add_interactable("فيلت", Vector2(980, 430), "felt")
    _add_interactable("رينهارد", Vector2(1020, 470), "reinhard")
    _add_door("النُزُل", Vector2(150, 300), "inn", "ما الشيء الذي يرافقك في كل مكان ولا تستطيع لمسه؟", "ظلك")
    _add_door("المتجر", Vector2(900, 295), "shop", "ما الشيء الذي كلما أخذت منه كبر؟", "الحفرة")
    _add_door("البيت القديم", Vector2(170, 670), "old_house", "أنا أتكلم بلا فم وأسمع بلا أذن، فمن أنا؟", "الصدى")
    _add_door("مبنى الحرس", Vector2(930, 700), "guard", "ما الذي يفتح الأبواب دون أن يتحرك؟", "المفتاح")

func _add_solid_border() -> void:
    var w := WORLD_SIZE.x
    var h := WORLD_SIZE.y
    for r in [Rect2(0, -20, w, 20), Rect2(0, h, w, 20), Rect2(-20, 0, 20, h), Rect2(w, 0, 20, h)]:
        var body := StaticBody2D.new()
        var shape := RectangleShape2D.new()
        shape.size = r.size
        var c := CollisionShape2D.new()
        c.shape = shape
        c.position = r.get_center()
        body.add_child(c)
        add_child(body)

func _add_interactable(title: String, pos: Vector2, id: String) -> void:
    interactables.append({"title": title, "position": pos, "id": id, "type": "npc"})

func _add_door(title: String, pos: Vector2, id: String, question: String, answer: String) -> void:
    interactables.append({"title": title, "position": pos, "id": id, "type": "door", "question": question, "answer": answer})

func _build_hud() -> void:
    hud = CanvasLayer.new(); add_child(hud)
    var root := Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hud.add_child(root)
    message_label = Label.new(); message_label.position = Vector2(18, 12); message_label.size = Vector2(760, 42)
    message_label.add_theme_font_size_override("font_size", 16); message_label.add_theme_color_override("font_color", Color.WHITE)
    message_label.text = "استكشف العاصمة — اقترب من الشخصيات واضغط تفاعل"; root.add_child(message_label)
    _build_dialogue(root)
    _build_touch_controls(root)

func _build_dialogue(root: Control) -> void:
    dialogue_panel = Panel.new(); dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    dialogue_panel.offset_left = 20; dialogue_panel.offset_right = -20; dialogue_panel.offset_top = -190; dialogue_panel.offset_bottom = -18
    dialogue_panel.visible = false; root.add_child(dialogue_panel)
    dialogue_label = Label.new(); dialogue_label.position = Vector2(18, 12); dialogue_label.size = Vector2(900, 100)
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; dialogue_label.add_theme_font_size_override("font_size", 17)
    dialogue_panel.add_child(dialogue_label)
    choices_box = VBoxContainer.new(); choices_box.position = Vector2(18, 112); choices_box.size = Vector2(620, 60); dialogue_panel.add_child(choices_box)
    next_button = Button.new(); next_button.text = "التالي"; next_button.position = Vector2(720, 125); next_button.size = Vector2(130, 42)
    next_button.pressed.connect(_next_dialogue); dialogue_panel.add_child(next_button)

func _build_touch_controls(root: Control) -> void:
    touch_layer = Control.new(); touch_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.add_child(touch_layer)
    _make_move_button("▲", Vector2(78, -150), Vector2.UP)
    _make_move_button("▼", Vector2(78, -55), Vector2.DOWN)
    _make_move_button("◀", Vector2(30, -102), Vector2.LEFT)
    _make_move_button("▶", Vector2(126, -102), Vector2.RIGHT)
    var interact_btn := Button.new(); interact_btn.text = "تفاعل"; interact_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    interact_btn.position = Vector2(-145,-100); interact_btn.size = Vector2(120,60); interact_btn.pressed.connect(_interact); touch_layer.add_child(interact_btn)

func _make_move_button(label: String, offset: Vector2, dir: Vector2) -> void:
    var b := Button.new(); b.text = label; b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); b.position = offset; b.size = Vector2(48,48)
    b.button_down.connect(func(): player.mobile_direction = dir)
    b.button_up.connect(func():
        if player.mobile_direction == dir:
            player.mobile_direction = Vector2.ZERO
    )
    touch_layer.add_child(b)

func _show_sin_selection() -> void:
    sin_panel = Panel.new(); sin_panel.set_anchors_preset(Control.PRESET_CENTER); sin_panel.position = Vector2(-230,-220); sin_panel.size = Vector2(460,440); hud.add_child(sin_panel)
    var title := Label.new(); title.text = "اختر مسار الخطيئة"; title.position = Vector2(20,14); title.size = Vector2(420,35); title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; title.add_theme_font_size_override("font_size",22); sin_panel.add_child(title)
    var desc := Label.new(); desc.text = "اختيارك يغيّر بعض الحوارات والقرارات والأحداث."; desc.position = Vector2(20,50); desc.size = Vector2(420,35); desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; sin_panel.add_child(desc)
    var list := VBoxContainer.new(); list.position = Vector2(55,95); list.size = Vector2(350,320); sin_panel.add_child(list)
    for i in range(SINS.size()):
        var b := Button.new(); b.text = SINS[i] + " — " + SIN_DESC[i]; b.custom_minimum_size.y = 38; b.pressed.connect(func(): _choose_sin(SINS[i])); list.add_child(b)

func _choose_sin(sin_name: String) -> void:
    current_sin = sin_name
    sin_panel.queue_free()
    _start_intro()

func _start_intro() -> void:
    _say([
        "تبدأ الحكاية بعد لحظة غامضة تنقلك إلى عالم لا تعرف قوانينه.",
        "تجد نفسك في شوارع العاصمة الملكية، بلا مال ولا تفسير لما حدث.",
        "تلمح فتاة ذات شعر فضي تبحث عن غرض مفقود. اسمها إميليا.",
        "مسار الخطيئة الذي اخترته هو: " + current_sin + ". سيؤثر في بعض قراراتك القادمة.",
        "هدفك الأول: ساعد إميليا في العثور على شارتها المفقودة. استكشف الساحة وتحدث مع الناس."
    ])

func _interact() -> void:
    if dialogue_panel.visible: return
    var nearest: Dictionary = {}; var best := 58.0
    for item in interactables:
        var d: float = player.global_position.distance_to(item.position)
        if d < best: best = d; nearest = item
    if nearest.is_empty():
        _message("اقترب أكثر من شخصية أو باب حتى تتفاعل معه."); return
    if nearest.type == "npc": _talk(str(nearest.id))
    else: _try_door(nearest)

func _talk(id: String) -> void:
    match id:
        "emilia":
            if not insignia_found:
                _say(["إميليا: هل رأيت شارة صغيرة؟ إنها مهمة جداً بالنسبة لي.", "Subaru: سأساعدك في البحث. هل تعرفين أين يمكن أن تكون؟", "إميليا: آخر مرة رأيتها قرب الأزقة التجارية. اسأل فيلت أو روم."])
            else:
                _say(["إميليا: لقد ساعدتني أكثر مما تتصور. سأحاول معرفة المزيد عن هذا العالم معك."])
        "rem": _say(["ريمه: لا نعرفك جيداً بعد، لكن تصرفاتك ستحدد إن كان بإمكاننا الوثوق بك."])
        "ram": _say(["رام: لا تجعل ثقتك بنفسك أكبر من خبرتك، أيها الغريب."])
        "rom": _say(["روم: تبحث عن الشارة؟ المكان هنا لا يخلو من الأسرار. حل لغز البيت القديم أولاً."])
        "felt":
            if not insignia_found:
                _say(["فيلت: وجدت شيئاً يلمع، لكن لن أعطيك أي معلومة مجاناً.", "فيلت: أثبت أنك تعرف كيف تفكر. اسأل روم عن العلامة التي تركها اللص."])
            else: _say(["فيلت: يبدو أنك أنهيت ما بدأت به. لا تذكر اسمي في السوق!"])
        "reinhard": _say(["رينهارد: لا يبدو أنك من هذه البلاد. إذا احتجت إلى مساعدة، حاول ألا تتسرع في اتخاذ القرار."])

func _try_door(item: Dictionary) -> void:
    var id: String = item.id
    if unlocked.get(id, false):
        _enter_location(str(item.title), id); return
    var box := ConfirmationDialog.new(); box.title = "لغز: " + str(item.title)
    var content := VBoxContainer.new()
    var question := Label.new(); question.text = str(item.question)
    var line := LineEdit.new(); line.placeholder_text = "اكتب إجابتك"
    content.add_child(question); content.add_child(line); box.add_child(content); add_child(box)
    box.register_text_enter(line)
    box.confirmed.connect(func():
        if line.text.strip_edges().to_lower() == str(item.answer).to_lower():
            unlocked[id] = true; _message("تم حل اللغز! أصبح المكان مفتوحاً.");
            _enter_location(str(item.title), id)
        else: _message("الإجابة غير صحيحة. حاول مرة أخرى.")
        box.queue_free()
    )
    box.canceled.connect(func(): box.queue_free())
    box.popup_centered(Vector2i(420,180))

func _enter_location(title: String, id: String) -> void:
    match id:
        "inn": _say(["دخلت النُزُل. تسمع أحاديث المسافرين عن اختيار المرشحين للعرش.", "حصلت على معلومة: بعض سكان العاصمة يعرفون شيئاً عن الشارة."])
        "shop": _say(["داخل المتجر، تجد خريطة صغيرة للأزقة التجارية.", "تم تحديث دفتر المهام: ابحث عن أثر الشارة قرب السوق."])
        "old_house":
            insignia_found = true
            _say(["في البيت القديم تجد قطعة قماش تحمل أثراً فضياً.", "تبدو مرتبطة بالشارة التي تبحث عنها. عد إلى إميليا."])
        "guard": _say(["الحارس: المنطقة مغلقة مؤقتاً. لا تدخل إلا بعد أن تنهي مهمتك في السوق."])

func _say(lines: Array) -> void:
    dialogue_lines.clear()
    for line in lines: dialogue_lines.append(str(line))
    dialogue_index = 0; dialogue_panel.visible = true; choices_box.visible = false; _refresh_dialogue()

func _refresh_dialogue() -> void:
    dialogue_label.text = dialogue_lines[dialogue_index] if dialogue_index < dialogue_lines.size() else ""
    next_button.text = "إنهاء" if dialogue_index >= dialogue_lines.size()-1 else "التالي"

func _next_dialogue() -> void:
    dialogue_index += 1
    if dialogue_index >= dialogue_lines.size(): dialogue_panel.visible = false
    else: _refresh_dialogue()

func _message(text: String) -> void:
    message_label.text = text

func _ensure_interact_input() -> void:
    if not InputMap.has_action("interact"): InputMap.add_action("interact")
    var e := InputEventKey.new(); e.physical_keycode = KEY_E; InputMap.action_add_event("interact", e)
