extends CanvasLayer
signal hero_chosen(hero_id:String)
signal cancelled
signal selection_changed(hero_id:String)
const HERO_ORDER:=["naruto", "sasuke", "sakura", "madara"]
const HERO_DATA:={
    "naruto":{
        "name":"漩涡鸣人", "epithet":"木叶的橙色闪光", "role":"影分身 · 范围爆发",
        "accent":Color("#f0a34b"), "accent2":Color("#ffd27a"),
        "quote":"说到做到，这就是我的忍道！",
        "skills":[
            {"tag":"影分身之术", "desc":"召出 2 个影分身协同作战，升级后最多 5 个；分身会吸引通灵兽仇恨，只会自动普攻。"},
            {"tag":"大螺旋丸", "desc":"朝最近敌人掷出巨型螺旋丸，飞行后旋转膨胀并爆炸，清除范围内的杂兵。"},
        ],
        "stat":"上手难度 ★☆☆",
    },
    "sasuke":{
        "name":"宇智波佐助", "epithet":"写轮眼的天才", "role":"远程 · 控场",
        "accent":Color("#7b8fe8"), "accent2":Color("#b9c6ff"),
        "quote":"这双眼睛，能看穿一切。",
        "skills":[
            {"tag":"火遁·豪火球", "desc":"向指定方向喷出大火球，命中后爆炸，对圆形范围内的敌人造成范围伤害。"},
            {"tag":"千鸟·麒麟", "desc":"指定落点召唤麒麟落雷：5 段雷击并麻痹 2 秒；拖动按钮可自由选点。"},
        ],
        "stat":"上手难度 ★★☆",
    },
    "sakura":{
        "name":"春野樱", "epithet":"怪力医疗忍者", "role":"蓄力 · 突进",
        "accent":Color("#e271a4"), "accent2":Color("#ffb3cf"),
        "quote":"别小看女人的力量！",
        "skills":[
            {"tag":"怪力·认真一拳", "desc":"蓄力后轰出贯穿走廊的冲击波：首个目标吃全额伤害，身后敌人吃 80% 溅射。"},
            {"tag":"樱花跃 / 蓄力", "desc":"向指定方向冲刺，全程无敌并撞伤路径上的敌人；没有近身目标时会自动蓄力强化下一拳。"},
        ],
        "stat":"上手难度 ★★☆",
    },
    "madara":{
        "name":"宇智波斑", "epithet":"战场上的修罗", "role":"无双 · 必杀",
        "accent":Color("#c46a6a"), "accent2":Color("#ffb0a0"),
        "quote":"你也想起舞吗？",
        "skills":[
            {"tag":"须佐能乎 / 天碍震星", "desc":"短按天碍震星：召唤陨石连砸 5 段；长按 0.5 秒进入完全体须佐能乎 10 秒，刀刀必杀。"},
            {"tag":"半身须佐 / 秽土转生", "desc":"重拳砸地瞬杀周围敌人；每局一次，致死时以 65% 生命复活。"},
        ],
        "stat":"上手难度 ★★★",
    },
}
const COL_BG:= Color("#0b131b")
const COL_CREAM:= Color("#f4ead8")
const COL_MUTED:= Color("#a9b6ba")
const COL_GOLD:= Color("#e8b25d")
const COL_GOLD_DIM:= Color("#9d7b49")
const COL_VERMILION:= Color("#d85f36")
const COL_VERMILION_HI:= Color("#ef7c4d")
const COL_VERMILION_DARK:= Color("#ad4726")
const COL_PANEL:= Color(0.045, 0.068, 0.092, 0.9)
var font_sans:SystemFont
var font_bold:SystemFont
var font_title:SystemFont
var font_mono:SystemFont
var root:Control
var _bg_pano:TextureRect
var _cards:Dictionary ={}
var _card_portraits:Dictionary ={}
var _card_badges:Dictionary ={}
var _selected:= "naruto"
var _selected_label:Label
var _enter_btn:Button
var _back_btn:Button
var _built:= false
var _open_time:= 0.0
var _last_click_id:= ""
var _last_click_ms:= 0
var _want_open:= false
var _mode:= "battle"
var _map_id:= "village"
var _eyebrow_label:Label
var _title_label:Label
var _sub_label:Label
var _tip1_label:Label
var _tip2_label:Label
var _hint_label:Label
func _ready() -> void:
    layer = 40
    _ensure_fonts()
    _ensure_built()
    visible = _want_open
    set_process(true)
func _ensure_fonts() -> void:
    if font_sans != null:
        return
    font_sans = SystemFont.new()
    font_sans.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "Source Han Sans SC", "SimHei", "Arial Unicode MS"])
    font_sans.allow_system_fallback = true
    font_bold = SystemFont.new()
    font_bold.font_names = font_sans.font_names
    font_bold.font_weight = 700
    font_bold.allow_system_fallback = true
    font_title = SystemFont.new()
    font_title.font_names = PackedStringArray(["STZhongsong", "Songti SC", "SimSun", "Noto Serif CJK SC", "Source Han Serif SC", "STSong", "Microsoft YaHei"])
    font_title.font_weight = 700
    font_title.allow_system_fallback = true
    font_mono = SystemFont.new()
    font_mono.font_names = PackedStringArray(["Cascadia Mono", "Consolas", "DejaVu Sans Mono", "Microsoft YaHei UI"])
    font_mono.allow_system_fallback = true
func _ensure_built() -> void:
    if _built:
        return
    _built = true
    root = Control.new()
    root.name = "HeroSelectRoot"
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(root)
    _build_backdrop()
    _build_layout()
    _refresh_cards()
    _refresh_footer()
func _flat(bg:Color, radius:int = 14, border:Color = Color(0, 0, 0, 0), border_w:int = 0, pad_h:float = 18.0, pad_v:float = 12.0, shadow:int = 0) -> StyleBoxFlat:
    var sb:= StyleBoxFlat.new()
    sb.bg_color = bg
    sb.set_corner_radius_all(radius)
    sb.set_border_width_all(border_w)
    sb.border_color = border
    sb.content_margin_left = pad_h
    sb.content_margin_right = pad_h
    sb.content_margin_top = pad_v
    sb.content_margin_bottom = pad_v
    if shadow > 0:
        sb.shadow_color = Color(0, 0, 0, 0.36)
        sb.shadow_size = shadow
        sb.shadow_offset = Vector2(0, 5)
    return sb
func _label(text:String, size:int = 16, color:Color = COL_CREAM, font:Font = null, align:int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
    var l:= Label.new()
    l.text = text
    l.horizontal_alignment = align
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.add_theme_font_override("font", font if font != null else font_sans)
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.0))
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l
func _style_button(b:Button, primary:bool = false, compact:bool = false) -> void:
    b.focus_mode = Control.FOCUS_NONE
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    b.add_theme_font_override("font", font_bold if primary else font_sans)
    b.add_theme_font_size_override("font_size", 21 if primary else(14 if compact else 17))
    var pad_h:= 28.0 if primary else(13.0 if compact else 22.0)
    var pad_v:= 13.0 if primary else(8.0 if compact else 11.0)
    var radius:= 14 if primary else 11
    if primary:
        b.add_theme_stylebox_override("normal", _flat(COL_VERMILION, radius, Color("#f3a473"), 1, pad_h, pad_v, 8))
        b.add_theme_stylebox_override("hover", _flat(COL_VERMILION_HI, radius, Color("#ffd1a6"), 1, pad_h, pad_v, 10))
        b.add_theme_stylebox_override("pressed", _flat(COL_VERMILION_DARK, radius, COL_VERMILION, 1, pad_h, pad_v))
        b.add_theme_stylebox_override("disabled", _flat(Color(0.3, 0.3, 0.3, 0.6), radius, Color.TRANSPARENT, 0, pad_h, pad_v))
        b.add_theme_color_override("font_color", Color("#fff8ed"))
        b.add_theme_color_override("font_hover_color", Color.WHITE)
        b.add_theme_color_override("font_pressed_color", Color("#ffe9d7"))
    else:
        b.add_theme_stylebox_override("normal", _flat(Color(0.055, 0.08, 0.105, 0.78), radius, Color(0.91, 0.72, 0.44, 0.32), 1, pad_h, pad_v))
        b.add_theme_stylebox_override("hover", _flat(Color(0.1, 0.14, 0.17, 0.95), radius, Color(0.93, 0.76, 0.49, 0.78), 1, pad_h, pad_v))
        b.add_theme_stylebox_override("pressed", _flat(Color(0.22, 0.15, 0.1, 0.96), radius, COL_GOLD, 1, pad_h, pad_v))
        b.add_theme_stylebox_override("disabled", _flat(Color(0.1, 0.12, 0.13, 0.6), radius, Color.TRANSPARENT, 0, pad_h, pad_v))
        b.add_theme_color_override("font_color", COL_CREAM)
        b.add_theme_color_override("font_hover_color", Color("#fff5e1"))
        b.add_theme_color_override("font_pressed_color", COL_GOLD)
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
func _gradient_texture(c0:Color, c1:Color, from:Vector2, to:Vector2) -> GradientTexture2D:
    var g:= Gradient.new()
    g.offsets = PackedFloat32Array([0.0, 1.0])
    g.colors = PackedColorArray([c0, c1])
    var t:= GradientTexture2D.new()
    t.gradient = g
    t.width = 64
    t.height = 64
    t.fill_from = from
    t.fill_to = to
    return t
func _gradient_rect(parent:Control, c0:Color, c1:Color, from:Vector2, to:Vector2) -> TextureRect:
    var r:= TextureRect.new()
    r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    r.texture = _gradient_texture(c0, c1, from, to)
    r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    r.stretch_mode = TextureRect.STRETCH_SCALE
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(r)
    return r
func _load_texture(path:String) -> Texture2D:
    if ResourceLoader.exists(path):
        var res = load(path)
        if res is Texture2D:
            return res
    if FileAccess.file_exists(path):
        var img:= Image.new()
        var err:= img.load(path)
        if err == OK and not img.is_empty():
            return ImageTexture.create_from_image(img)
    return null
func _spacer(parent:Node, h:float) -> Control:
    var c:= Control.new()
    c.custom_minimum_size = Vector2(0, h)
    c.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(c)
    return c
func _build_backdrop() -> void:
    var bg:= ColorRect.new()
    bg.name = "Backdrop"
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color("#0b131b")
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(bg)
    _bg_pano = TextureRect.new()
    _bg_pano.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _bg_pano.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    _bg_pano.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    _bg_pano.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _bg_pano.modulate = Color(0.62, 0.66, 0.72, 1.0)
    for p in["res://assets/ui/vista_hero.jpg", "res://assets/ui/vista_hero.png"]:
        var tex:= _load_texture(p)
        if tex != null:
            _bg_pano.texture = tex
            break
    root.add_child(_bg_pano)
    _gradient_rect(root, Color(0.03, 0.05, 0.07, 0.95), Color(0.03, 0.05, 0.07, 0.62), Vector2(0, 0), Vector2(1, 0))
    _gradient_rect(root, Color(0.03, 0.05, 0.07, 0.3), Color(0.03, 0.05, 0.07, 0.96), Vector2(0, 0), Vector2(0, 1))
    var hair:= ColorRect.new()
    hair.color = Color(0.91, 0.7, 0.36, 0.72)
    hair.anchor_right = 1.0
    hair.offset_left = 0.0
    hair.offset_top = 0.0
    hair.offset_right = 0.0
    hair.offset_bottom = 2.0
    hair.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(hair)
func _build_layout() -> void:
    var margin:= MarginContainer.new()
    margin.name = "Layout"
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 44)
    margin.add_theme_constant_override("margin_right", 44)
    margin.add_theme_constant_override("margin_top", 22)
    margin.add_theme_constant_override("margin_bottom", 20)
    margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(margin)
    var page:= VBoxContainer.new()
    page.name = "Page"
    page.add_theme_constant_override("separation", 12)
    page.mouse_filter = Control.MOUSE_FILTER_IGNORE
    margin.add_child(page)
    var header:= HBoxContainer.new()
    header.name = "Header"
    header.add_theme_constant_override("separation", 18)
    header.mouse_filter = Control.MOUSE_FILTER_IGNORE
    page.add_child(header)
    var head_left:= VBoxContainer.new()
    head_left.add_theme_constant_override("separation", 0)
    head_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
    header.add_child(head_left)
    _eyebrow_label = _label("K O N O H A S U R V I V A L · 忍 界 生 存 战", 12, COL_GOLD, font_mono)
    head_left.add_child(_eyebrow_label)
    var title_row:= HBoxContainer.new()
    title_row.add_theme_constant_override("separation", 16)
    title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    head_left.add_child(title_row)
    _title_label = _label("选择忍者", 46, Color("#fff6e6"), font_title)
    _title_label.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.06, 0.6))
    _title_label.add_theme_constant_override("outline_size", 4)
    title_row.add_child(_title_label)
    _sub_label = _label("木叶村已被通灵兽攻入 —— 撑过 6 位兽王，活到最后。", 15, Color(0.86, 0.88, 0.87, 0.92), font_sans)
    _sub_label.size_flags_vertical = Control.SIZE_SHRINK_END
    title_row.add_child(_sub_label)
    var head_right:= VBoxContainer.new()
    head_right.add_theme_constant_override("separation", 2)
    head_right.alignment = BoxContainer.ALIGNMENT_END
    head_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
    header.add_child(head_right)
    _tip1_label = _label("4 位可选忍者 · 3D 模型 + 完整技能", 13, COL_GOLD, font_bold, HORIZONTAL_ALIGNMENT_RIGHT)
    head_right.add_child(_tip1_label)
    _tip2_label = _label("每 60 秒一位通灵兽王 · 击败全部 6 位即可胜利", 12, COL_MUTED, font_sans, HORIZONTAL_ALIGNMENT_RIGHT)
    head_right.add_child(_tip2_label)
    var cards:= HBoxContainer.new()
    cards.name = "Cards"
    cards.add_theme_constant_override("separation", 16)
    cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
    cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
    page.add_child(cards)
    for i in HERO_ORDER.size():
        var hid:String = HERO_ORDER[i]
        var card:= _build_card(hid, i)
        cards.add_child(card)
    var footer:= HBoxContainer.new()
    footer.name = "Footer"
    footer.add_theme_constant_override("separation", 14)
    footer.custom_minimum_size = Vector2(0, 58)
    footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    page.add_child(footer)
    var foot_left:= VBoxContainer.new()
    foot_left.add_theme_constant_override("separation", 1)
    foot_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    foot_left.alignment = BoxContainer.ALIGNMENT_CENTER
    foot_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
    footer.add_child(foot_left)
    _selected_label = _label("当前选择：漩涡鸣人", 17, Color("#fff2dc"), font_bold)
    foot_left.add_child(_selected_label)
    _hint_label = _label("点击卡片选择 · 再次点击 / 点击「进入战斗」确认 · 键盘 1-4 选择，←/→ 切换，Enter 确认，Esc 返回", 12, COL_MUTED, font_sans)
    foot_left.add_child(_hint_label)
    _back_btn = Button.new()
    _back_btn.name = "BackButton"
    _back_btn.text = "← 返回"
    _back_btn.custom_minimum_size = Vector2(130, 54)
    _style_button(_back_btn, false)
    _back_btn.pressed.connect(_on_cancel_pressed)
    footer.add_child(_back_btn)
    _enter_btn = Button.new()
    _enter_btn.name = "EnterBattleButton"
    _enter_btn.text = "进入战斗 ▶"
    _enter_btn.custom_minimum_size = Vector2(238, 54)
    _style_button(_enter_btn, true)
    _enter_btn.pressed.connect(_on_confirm_pressed)
    footer.add_child(_enter_btn)
func _build_card(hero_id:String, index:int) -> Button:
    var d:Dictionary = HERO_DATA[hero_id]
    var accent:Color = d["accent"]
    var b:= Button.new()
    b.name = "Card_" + hero_id
    b.focus_mode = Control.FOCUS_NONE
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    b.custom_minimum_size = Vector2(204, 360)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.size_flags_vertical = Control.SIZE_EXPAND_FILL
    b.clip_contents = false
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    b.pressed.connect(_on_card_pressed.bind(hero_id))
    b.mouse_entered.connect(_on_card_hover.bind(hero_id, true))
    b.mouse_exited.connect(_on_card_hover.bind(hero_id, false))
    _cards[hero_id] = b
    var pad:= MarginContainer.new()
    pad.name = "Pad"
    pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pad.add_theme_constant_override("margin_left", 14)
    pad.add_theme_constant_override("margin_right", 14)
    pad.add_theme_constant_override("margin_top", 14)
    pad.add_theme_constant_override("margin_bottom", 12)
    pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
    b.add_child(pad)
    var v:= VBoxContainer.new()
    v.name = "Body"
    v.add_theme_constant_override("separation", 7)
    v.mouse_filter = Control.MOUSE_FILTER_IGNORE
    pad.add_child(v)
    var frame:= PanelContainer.new()
    frame.name = "PortraitFrame"
    frame.custom_minimum_size = Vector2(0, 168)
    frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
    frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var frame_sb:= _flat(Color(0.025, 0.04, 0.058, 0.96), 12, Color(accent.r, accent.g, accent.b, 0.55), 1, 3.0, 3.0)
    frame.add_theme_stylebox_override("panel", frame_sb)
    v.add_child(frame)
    var portrait:= TextureRect.new()
    portrait.name = "Portrait"
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var ppath:= "res://assets/ui/heroes/%s.png" % hero_id
    portrait.texture = _load_texture(ppath)
    frame.add_child(portrait)
    _card_portraits[hero_id] = portrait
    var top_row:= HBoxContainer.new()
    top_row.add_theme_constant_override("separation", 8)
    top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(top_row)
    var num:= _label("%02d" %(index + 1), 13, accent, font_mono)
    top_row.add_child(num)
    var role:= _label(str(d["role"]), 12, Color(0.86, 0.88, 0.86, 0.9), font_sans)
    role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    role.clip_text = true
    top_row.add_child(role)
    var diff:= _label(str(d["stat"]), 11, COL_MUTED, font_mono, HORIZONTAL_ALIGNMENT_RIGHT)
    top_row.add_child(diff)
    var name_row:= HBoxContainer.new()
    name_row.add_theme_constant_override("separation", 8)
    name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(name_row)
    var name_l:= _label(str(d["name"]), 26, Color("#fff6e6"), font_title)
    name_row.add_child(name_l)
    var badge:= _label("✦ 已选择", 12, accent, font_bold, HORIZONTAL_ALIGNMENT_RIGHT)
    badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name_row.add_child(badge)
    _card_badges[hero_id] = badge
    v.add_child(_label(str(d["epithet"]) + " · " + str(d["quote"]), 12, Color(accent.r, accent.g, accent.b, 0.95), font_sans))
    var rule:= ColorRect.new()
    rule.color = Color(accent.r, accent.g, accent.b, 0.55)
    rule.custom_minimum_size = Vector2(0, 2)
    rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(rule)
    for sk in d["skills"]:
        var row:= HBoxContainer.new()
        row.add_theme_constant_override("separation", 8)
        row.mouse_filter = Control.MOUSE_FILTER_IGNORE
        v.add_child(row)
        var dot:= _label("◆", 11, accent, font_sans)
        dot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
        row.add_child(dot)
        var col:= VBoxContainer.new()
        col.add_theme_constant_override("separation", 1)
        col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        col.mouse_filter = Control.MOUSE_FILTER_IGNORE
        row.add_child(col)
        col.add_child(_label(str(sk["tag"]), 15, Color("#ffe9c8"), font_bold))
        var desc:= _label(str(sk["desc"]), 12, Color(0.84, 0.86, 0.85, 0.94), font_sans)
        desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        desc.custom_minimum_size = Vector2(0, 0)
        col.add_child(desc)
    return b
func _card_style(hero_id:String, hovered:bool, selected:bool) -> StyleBoxFlat:
    var accent:Color = HERO_DATA[hero_id]["accent"]
    if selected:
        var sb:= _flat(Color(0.085, 0.075, 0.07, 0.97), 16, accent, 3, 0.0, 0.0, 16)
        sb.border_color = Color(accent.r, accent.g, accent.b, 1.0)
        sb.shadow_color = Color(accent.r, accent.g, accent.b, 0.25)
        return sb
    if hovered:
        return _flat(Color(0.065, 0.082, 0.1, 0.95), 16, Color(0.93, 0.76, 0.49, 0.78), 1, 0.0, 0.0, 8)
    return _flat(Color(0.035, 0.052, 0.07, 0.9), 16, Color(0.91, 0.72, 0.44, 0.26), 1, 0.0, 0.0, 6)
func _refresh_cards() -> void:
    if _cards.is_empty():
        return
    for hid in HERO_ORDER:
        var b:Button = _cards[hid]
        var selected:bool = hid == _selected
        var hovered:bool = b.is_hovered()
        b.add_theme_stylebox_override("normal", _card_style(hid, hovered, selected))
        b.add_theme_stylebox_override("hover", _card_style(hid, true, selected))
        b.add_theme_stylebox_override("pressed", _card_style(hid, true, true))
        b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        var badge:Label = _card_badges[hid]
        badge.modulate.a = 1.0 if selected else 0.0
        var portrait:TextureRect = _card_portraits[hid]
        portrait.modulate = Color(1, 1, 1, 1.0) if selected else Color(0.86, 0.88, 0.92, 1.0)
        b.pivot_offset = b.size * 0.5
func _refresh_footer() -> void:
    if _selected_label == null:
        return
    var d:Dictionary = HERO_DATA[_selected]
    var accent:Color = d["accent"]
    _selected_label.text = "当前选择：%s · %s" %[str(d["name"]), str(d["role"])]
    _selected_label.add_theme_color_override("font_color", Color("#fff2dc"))
    if _mode == "explore":
        _enter_btn.text = "以 %s 开始漫游 ▶" % str(d["name"])
    else:
        _enter_btn.text = "以 %s 进入战斗 ▶" % str(d["name"])
func _refresh_mode_texts() -> void:
    if _enter_btn == null:
        return
    if _mode == "explore":
        var hokage:= _map_id == "hokage"
        if _eyebrow_label != null:
            _eyebrow_label.text = "K O N O H A R O A M · 自 由 漫 游"
        if _title_label != null:
            _title_label.text = "选择忍者 · 漫游"
        if _sub_label != null:
            _sub_label.text =("前往火影岩观景 —— 在历代火影岩像前自由取景、跳跃、摆动作。" if hokage else "以 3D 忍者之身漫游木叶村 —— 拖出自由视角、跳跃、逛遍村内。")
        if _tip1_label != null:
            _tip1_label.text = "漫游：3D 忍者模型 + 自由视角 + 跳跃"
        if _tip2_label != null:
            _tip2_label.text =("火影岩地图 · 木叶村北侧火影岩与崖壁建模" if hokage else "村内地图 · 原版村内建筑与 13, 203 棵原版树")
        if _hint_label != null:
            _hint_label.text = "点击卡片选择 · 再次点击 / 点击「开始漫游」确认 · 键盘 1-4 选择，←/→ 切换，Enter 确认，Esc 返回"
    else:
        if _eyebrow_label != null:
            _eyebrow_label.text = "K O N O H A S U R V I V A L · 忍 界 生 存 战"
        if _title_label != null:
            _title_label.text = "选择忍者"
        if _sub_label != null:
            _sub_label.text = "木叶村已被通灵兽攻入 —— 撑过 6 位兽王，活到最后。"
        if _tip1_label != null:
            _tip1_label.text = "4 位可选忍者 · 3D 模型 + 完整技能"
        if _tip2_label != null:
            _tip2_label.text = "每 60 秒一位通灵兽王 · 击败全部 6 位即可胜利"
        if _hint_label != null:
            _hint_label.text = "点击卡片选择 · 再次点击 / 点击「进入战斗」确认 · 键盘 1-4 选择，←/→ 切换，Enter 确认，Esc 返回"
func _on_card_pressed(hero_id:String) -> void:
    var now:= Time.get_ticks_msec()
    if _selected == hero_id and _last_click_id == hero_id and now - _last_click_ms < 650:
        _last_click_id = ""
        _last_click_ms = 0
        _confirm()
        return
    _last_click_id = hero_id
    _last_click_ms = now
    set_selected(hero_id)
func _on_card_hover(hero_id:String, entered:bool) -> void:
    if _cards.is_empty():
        return
    var b:Button = _cards[hero_id]
    var selected:bool = hero_id == _selected
    b.add_theme_stylebox_override("normal", _card_style(hero_id, entered, selected))
func _on_confirm_pressed() -> void:
    _confirm()
func _on_cancel_pressed() -> void:
    _cancel()
func _confirm() -> void:
    if not visible:
        return
    var hid:= _selected
    close()
    hero_chosen.emit(hid)
func _cancel() -> void:
    if not visible:
        return
    close()
    cancelled.emit()
func _unhandled_input(event:InputEvent) -> void:
    if not visible:
        return
    if event is InputEventKey:
        var ke:= event as InputEventKey
        if ke.pressed and not ke.echo:
            var handled:= true
            match ke.keycode:
                KEY_1, KEY_KP_1:
                    set_selected(HERO_ORDER[0])
                KEY_2, KEY_KP_2:
                    set_selected(HERO_ORDER[1])
                KEY_3, KEY_KP_3:
                    set_selected(HERO_ORDER[2])
                KEY_4, KEY_KP_4:
                    set_selected(HERO_ORDER[3])
                KEY_LEFT, KEY_A:
                    _cycle(-1)
                KEY_RIGHT, KEY_D:
                    _cycle(1)
                KEY_ENTER, KEY_KP_ENTER:
                    _confirm()
                KEY_ESCAPE, KEY_BACKSPACE:
                    _cancel()
                _:
                    handled = false
            if handled:
                get_viewport().set_input_as_handled()
func _cycle(step:int) -> void:
    var idx:= HERO_ORDER.find(_selected)
    if idx < 0:
        idx = 0
    idx = posmod(idx + step, HERO_ORDER.size())
    set_selected(HERO_ORDER[idx])
func open(mode:String = "battle", map_id:String = "village") -> void:
    _ensure_fonts()
    _ensure_built()
    if not HERO_DATA.has(_selected):
        _selected = "naruto"
    _mode = "explore" if mode == "explore" else "battle"
    _map_id = "hokage" if map_id == "hokage" else "village"
    _want_open = true
    visible = true
    _open_time = 0.0
    _last_click_id = ""
    _last_click_ms = 0
    _refresh_mode_texts()
    _refresh_cards()
    _refresh_footer()
    if root != null:
        root.modulate.a = 0.0
    if is_inside_tree() and root != null:
        var tw:= create_tween()
        tw.tween_property(root, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
func close() -> void:
    _want_open = false
    visible = false
    if root != null:
        root.modulate.a = 1.0
func is_open() -> bool:
    return visible
func set_selected(hero_id:String) -> void:
    if not HERO_DATA.has(hero_id):
        return
    if _selected == hero_id and _selected_label != null:
        return
    _selected = hero_id
    _refresh_cards()
    _refresh_footer()
    selection_changed.emit(_selected)
func get_selected() -> String:
    return _selected
func get_mode() -> String:
    return _mode
func get_map_id() -> String:
    return _map_id
func _process(delta:float) -> void:
    if not visible:
        return
    _open_time += delta
    if _bg_pano != null and _bg_pano.texture != null:
        _bg_pano.position = Vector2(sin(_open_time * 0.22) * 8.0, cos(_open_time * 0.17) * 5.0)
        _bg_pano.size = root.size + Vector2(24.0, 18.0)
