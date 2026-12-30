extends CanvasLayer
signal start_requested
signal explore_requested
signal hokage_explore_requested
signal map_switch_requested(map_id:String)
signal hero_cycle_requested
signal quality_selected(quality:String)
signal fps_selected(cap:int)
signal scale_selected(scale:float)
signal adaptive_selected(enabled:bool)
signal stats_selected(enabled:bool)
signal bgm_selected(volume:float)
signal sfx_selected(volume:float)
signal reset_camera_requested
signal jump_requested
signal joystick_changed(vec:Vector2)
signal sprint_changed(enabled:bool)
signal settings_closed
const COL_BG:= Color("#0b131b")
const COL_INK:= Color("#111c26")
const COL_INK2:= Color("#182531")
const COL_PANEL:= Color(0.045, 0.068, 0.092, 0.86)
const COL_CREAM:= Color("#f4ead8")
const COL_MUTED:= Color("#adbabd")
const COL_GOLD:= Color("#e8b25d")
const COL_GOLD_DIM:= Color("#9d7b49")
const COL_VERMILION:= Color("#d85f36")
const COL_VERMILION_HI:= Color("#ef7c4d")
const COL_VERMILION_DARK:= Color("#ad4726")
const COL_GREEN:= Color("#6f9c7e")
const EXPLORE_HERO_NAMES:={
    "naruto":"鸣人", "sasuke":"佐助", "sakura":"小樱", "madara":"斑",
}
var settings:Dictionary ={}
var budget:Dictionary ={}
var mobile_ui:= false
var _built:= false
var font_sans:SystemFont
var font_bold:SystemFont
var font_title:SystemFont
var font_mono:SystemFont
var root:Control
var menu_root:Control
var hud_root:Control
var settings_overlay:Control
var loading_overlay:Control
var _menu_pano:TextureRect
var _menu_pano_base_pos:= Vector2.ZERO
var _menu_time:= 0.0
var _menu_quality_label:Label
var _perf_label:Label
var _objective_label:Label
var _hint_label:Label
var _desktop_hint:Label
var _sprint_button:Button
var _jump_button:Button
var _map_button:Button
var _hero_button:Button
var _touch_hint:Label
var _explore_map:= "village"
var _explore_hero_id:= ""
var _joystick:JoystickView
var _toast:PanelContainer
var _toast_label:Label
var _toast_tween:Tween
var _loading_title:Label
var _loading_status:Label
var _loading_bar:ProgressBar
var _loading_progress:= 0.0
var _loading_target:= 0.0
var _loading_time:= 0.0
var _settings_panel:PanelContainer
var _quality_note:Label
var _budget_label:Label
var _quality_buttons:Dictionary ={}
var _fps_buttons:Dictionary ={}
var _scale_buttons:Dictionary ={}
var _bgm_buttons:Dictionary ={}
var _sfx_buttons:Dictionary ={}
var _adaptive_check:CheckButton
var _stats_check:CheckButton
var _settings_title:Label
var _setting_sync:= false
var _menu_buttons:Array[Button] =[]
var _joystick_vec:= Vector2.ZERO
var _sprint_enabled:= false
var _last_drawn:= 0.0
func _ready() -> void:
    layer = 20
    _ensure_fonts()
    if not _built:
        _build()
func configure(p_settings:Dictionary, p_budget:Dictionary, p_mobile_ui:bool) -> void:
    settings = p_settings.duplicate(true)
    budget = p_budget.duplicate(true)
    mobile_ui = p_mobile_ui
    if not _built:
        _build()
    sync_settings(settings)
    _configure_mobile_ui()
func _ensure_fonts() -> void:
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
func _build() -> void:
    _built = true
    root = Control.new()
    root.name = "UI"
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    _build_menu()
    _build_hud()
    _build_settings()
    _build_loading()
    set_process(true)
func _process(delta:float) -> void:
    if menu_root != null and menu_root.visible:
        _menu_time += delta
        if _menu_pano != null and _menu_pano.texture != null:
            if _menu_pano.size.x > 1.0:
                _menu_pano.pivot_offset = _menu_pano.size * 0.5
            _menu_pano.scale = Vector2.ONE *(1.022 + 0.01 * sin(_menu_time * 0.085))
            _menu_pano.position = _menu_pano_base_pos + Vector2(sin(_menu_time * 0.062) * 7.0, cos(_menu_time * 0.048) * 4.0)
    if loading_overlay != null and loading_overlay.visible:
        _loading_time += delta
        _loading_progress = move_toward(_loading_progress, _loading_target, delta * 26.0)
        if _loading_bar != null:
            _loading_bar.value = _loading_progress
        if _loading_status != null:
            var dots:= int(_loading_time * 2.4) % 4
            var base:String = str(_loading_status.get_meta("base_text", _loading_status.text))
            _loading_status.set_meta("base_text", base)
            _loading_status.text = base + ".".repeat(dots)
func _full_control(parent:Control, name_str:String) -> Control:
    var c:= Control.new()
    c.name = name_str
    c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    c.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(c)
    return c
func _label(text:String, size:int = 18, color:Color = COL_CREAM, font:Font = null, align:int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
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
        sb.shadow_color = Color(0, 0, 0, 0.32)
        sb.shadow_size = shadow
        sb.shadow_offset = Vector2(0, 5)
    return sb
func _style_button(b:Button, primary:bool = false, compact:bool = false) -> void:
    b.focus_mode = Control.FOCUS_NONE
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    b.add_theme_font_override("font", font_bold if primary else font_sans)
    b.add_theme_font_size_override("font_size", 21 if primary else(14 if compact else 16))
    var pad_h:= 24.0 if primary else(13.0 if compact else 18.0)
    var pad_v:= 14.0 if primary else(8.0 if compact else 10.0)
    var radius:= 14 if primary else(10 if compact else 11)
    if primary:
        b.add_theme_stylebox_override("normal", _flat(COL_VERMILION, radius, Color("#f3a473"), 1, pad_h, pad_v, 8))
        b.add_theme_stylebox_override("hover", _flat(COL_VERMILION_HI, radius, Color("#ffd1a6"), 1, pad_h, pad_v, 10))
        b.add_theme_stylebox_override("pressed", _flat(COL_VERMILION_DARK, radius, COL_VERMILION, 1, pad_h, pad_v))
        b.add_theme_stylebox_override("disabled", _flat(Color(0.3, 0.3, 0.3, 0.6), radius, Color.TRANSPARENT, 0, pad_h, pad_v))
        b.add_theme_color_override("font_color", Color("#fff8ed"))
        b.add_theme_color_override("font_hover_color", Color.WHITE)
        b.add_theme_color_override("font_pressed_color", Color("#ffe9d7"))
    else:
        b.add_theme_stylebox_override("normal", _flat(Color(0.055, 0.08, 0.105, 0.72), radius, Color(0.91, 0.72, 0.44, 0.28), 1, pad_h, pad_v))
        b.add_theme_stylebox_override("hover", _flat(Color(0.1, 0.14, 0.17, 0.94), radius, Color(0.93, 0.76, 0.49, 0.72), 1, pad_h, pad_v))
        b.add_theme_stylebox_override("pressed", _flat(Color(0.22, 0.15, 0.1, 0.95), radius, COL_GOLD, 1, pad_h, pad_v))
        b.add_theme_stylebox_override("disabled", _flat(Color(0.1, 0.12, 0.13, 0.6), radius, Color.TRANSPARENT, 0, pad_h, pad_v))
        b.add_theme_color_override("font_color", COL_CREAM)
        b.add_theme_color_override("font_hover_color", Color("#fff5e1"))
        b.add_theme_color_override("font_pressed_color", COL_GOLD)
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
func _make_option_button(text:String, compact:bool = true) -> Button:
    var b:= Button.new()
    b.text = text
    b.toggle_mode = false
    _style_button(b, false, compact)
    b.custom_minimum_size = Vector2(0, 38 if compact else 44)
    return b
func _set_option_selected(button:Button, selected:bool) -> void:
    if selected:
        button.add_theme_stylebox_override("normal", _flat(Color(0.86, 0.64, 0.33, 0.96), 10, Color("#ffe5b7"), 1, 13.0, 8.0, 3))
        button.add_theme_color_override("font_color", Color("#1c140a"))
        button.add_theme_color_override("font_hover_color", Color("#1c140a"))
    else:
        button.add_theme_stylebox_override("normal", _flat(Color(0.055, 0.08, 0.105, 0.72), 10, Color(0.91, 0.72, 0.44, 0.28), 1, 13.0, 8.0))
        button.add_theme_color_override("font_color", COL_CREAM)
        button.add_theme_color_override("font_hover_color", Color("#fff5e1"))
func _make_gradient_material(dark_alpha:float, dir:Vector2, start_v:float, extent:float, power:float) -> ShaderMaterial:
    var mat:= ShaderMaterial.new()
    mat.shader = load("res://shaders/ui_gradient.gdshader")
    mat.set_shader_parameter("dark_color", Color(0.025, 0.038, 0.052, dark_alpha))
    mat.set_shader_parameter("clear_color", Color(0.025, 0.038, 0.052, 0.0))
    mat.set_shader_parameter("dir", dir)
    mat.set_shader_parameter("start", start_v)
    mat.set_shader_parameter("extent", extent)
    mat.set_shader_parameter("power", power)
    return mat
func _gradient_rect(parent:Control, dark_alpha:float, dir:Vector2, start_v:float, extent:float, power:float) -> ColorRect:
    var r:= ColorRect.new()
    r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    r.color = Color.WHITE
    r.material = _make_gradient_material(dark_alpha, dir, start_v, extent, power)
    parent.add_child(r)
    return r
func _spacer(parent:Node, height:float) -> Control:
    var c:= Control.new()
    c.custom_minimum_size = Vector2(0, height)
    c.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(c)
    return c
func _build_menu() -> void:
    menu_root = Control.new()
    menu_root.name = "TitleScreen"
    menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_root.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(menu_root)
    var bg:= ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color("#0d1822")
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    menu_root.add_child(bg)
    _menu_pano = TextureRect.new()
    _menu_pano.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _menu_pano.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    _menu_pano.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    _menu_pano.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _menu_pano.pivot_offset = Vector2(640, 360)
    var pano_path:= "res://assets/ui/vista_hero.jpg"
    if not ResourceLoader.exists(pano_path):
        pano_path = "res://assets/ui/vista_hero.png"
    if ResourceLoader.exists(pano_path):
        _menu_pano.texture = load(pano_path)
    menu_root.add_child(_menu_pano)
    _gradient_rect(menu_root, 0.93, Vector2(1, 0), 0.0, 0.72, 1.15)
    _gradient_rect(menu_root, 0.9, Vector2(0, -1), -1.0, 0.62, 1.25)
    _gradient_rect(menu_root, 0.35, Vector2(0, 1), -0.25, 0.25, 1.0)
    var block:= VBoxContainer.new()
    block.name = "TitleBlock"
    block.anchor_left = 0.0
    block.anchor_top = 0.5
    block.anchor_right = 0.0
    block.anchor_bottom = 0.5
    block.offset_left = 78.0
    block.offset_top = -248.0
    block.offset_right = 820.0
    block.offset_bottom = 270.0
    block.add_theme_constant_override("separation", 6)
    block.mouse_filter = Control.MOUSE_FILTER_IGNORE
    menu_root.add_child(block)
    var brand_row:= HBoxContainer.new()
    brand_row.add_theme_constant_override("separation", 10)
    brand_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    block.add_child(brand_row)
    var emblem_path:= "res://assets/ui/icon.svg"
    if ResourceLoader.exists(emblem_path):
        var emblem:= TextureRect.new()
        emblem.texture = load(emblem_path)
        emblem.custom_minimum_size = Vector2(34, 34)
        emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
        brand_row.add_child(emblem)
    var brand_text:= _label("K O N O H A V I L L A G E · 木 叶 村", 14, COL_GOLD, font_mono)
    brand_row.add_child(brand_text)
    _spacer(block, 8)
    var title:= _label("木叶村", 106, Color("#fff6e6"), font_title)
    title.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.07, 0.55))
    title.add_theme_constant_override("outline_size", 4)
    title.custom_minimum_size = Vector2(0, 128)
    block.add_child(title)
    var sub_row:= HBoxContainer.new()
    sub_row.add_theme_constant_override("separation", 14)
    sub_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    block.add_child(sub_row)
    var subline:= _label("忍 界 生 存 战", 34, COL_GOLD, font_title)
    sub_row.add_child(subline)
    var tag:= _label("S H I N O B I S U R V I V A L · 村 内 + 火 影 岩 双 地 图", 12, COL_MUTED, font_mono)
    tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    sub_row.add_child(tag)
    _spacer(block, 8)
    var rule:= ColorRect.new()
    rule.color = COL_GOLD
    rule.custom_minimum_size = Vector2(58, 3)
    rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
    rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
    block.add_child(rule)
    _spacer(block, 10)
    var desc:= _label("纸艺忍乡，烟火长街。局内保留原版村内建筑与 13, 203 棵原版树，24 米小区块、邻接预加载；\n漫游可换上 3D 忍者、拖出自由视角并跳跃，还可前往火影岩观景；生存战有通灵兽与六道首领等你迎战。", 17, Color(0.93, 0.91, 0.86, 0.94), font_sans)
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    desc.custom_minimum_size = Vector2(640, 0)
    block.add_child(desc)
    _spacer(block, 24)
    var btn_row:= HBoxContainer.new()
    btn_row.add_theme_constant_override("separation", 14)
    block.add_child(btn_row)
    var start_btn:= Button.new()
    start_btn.text = "开始生存战 ▶"
    start_btn.custom_minimum_size = Vector2(252, 60)
    _style_button(start_btn, true)
    start_btn.pressed.connect(func():start_requested.emit())
    btn_row.add_child(start_btn)
    _menu_buttons.append(start_btn)
    var roam_btn:= Button.new()
    roam_btn.text = "自由漫游"
    roam_btn.custom_minimum_size = Vector2(132, 60)
    _style_button(roam_btn, false)
    roam_btn.pressed.connect(func():explore_requested.emit())
    btn_row.add_child(roam_btn)
    _menu_buttons.append(roam_btn)
    var hokage_btn:= Button.new()
    hokage_btn.text = "火影岩漫游"
    hokage_btn.custom_minimum_size = Vector2(132, 60)
    _style_button(hokage_btn, false)
    hokage_btn.pressed.connect(func():hokage_explore_requested.emit())
    btn_row.add_child(hokage_btn)
    _menu_buttons.append(hokage_btn)
    var settings_btn:= Button.new()
    settings_btn.text = "设置"
    settings_btn.custom_minimum_size = Vector2(96, 60)
    _style_button(settings_btn, false)
    settings_btn.pressed.connect(open_settings)
    btn_row.add_child(settings_btn)
    _menu_buttons.append(settings_btn)
    _spacer(block, 10)
    _menu_quality_label = _label("当前画质：均衡 · 85% · 帧率上限 60", 13, Color(0.8, 0.83, 0.83, 0.9), font_mono)
    block.add_child(_menu_quality_label)
    var hint_text:= "漫游：WASD/摇杆移动 · 鼠标左键或右键拖动 / 单指拖动 旋转自由视角 · 滚轮/双指 缩放 · 跳跃按钮或空格 · J/K/L 动作展示 ｜ 生存战：J 普攻 K 技能 L 奥义，升级 1 / 2 / 3"
    _desktop_hint = _label(hint_text, 12, Color(0.78, 0.82, 0.82, 0.88), font_sans)
    _desktop_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _desktop_hint.custom_minimum_size = Vector2(720, 0)
    block.add_child(_desktop_hint)
    var top_btn:= Button.new()
    top_btn.name = "MenuSettings"
    top_btn.text = "设置"
    top_btn.anchor_left = 1.0
    top_btn.anchor_top = 0.0
    top_btn.anchor_right = 1.0
    top_btn.anchor_bottom = 0.0
    top_btn.offset_left = -142.0
    top_btn.offset_top = 34.0
    top_btn.offset_right = -38.0
    top_btn.offset_bottom = 78.0
    _style_button(top_btn, false)
    top_btn.pressed.connect(open_settings)
    menu_root.add_child(top_btn)
    _menu_buttons.append(top_btn)
    var ver:= _label("v%s · 村内 + 火影岩双地图 · 同人练习原型" % KonohaConfig.VERSION, 12, Color(0.8, 0.83, 0.82, 0.82), font_mono, HORIZONTAL_ALIGNMENT_RIGHT)
    ver.anchor_left = 1.0
    ver.anchor_top = 1.0
    ver.anchor_right = 1.0
    ver.anchor_bottom = 1.0
    ver.offset_left = -470.0
    ver.offset_top = -42.0
    ver.offset_right = -34.0
    ver.offset_bottom = -20.0
    menu_root.add_child(ver)
    var credit:= _label("场景原型 · Konoha-Village / lijiankuan · 个人学习用途", 12, Color(0.8, 0.83, 0.82, 0.7), font_sans)
    credit.anchor_top = 1.0
    credit.anchor_bottom = 1.0
    credit.offset_left = 38.0
    credit.offset_top = -42.0
    credit.offset_right = 600.0
    credit.offset_bottom = -20.0
    menu_root.add_child(credit)
func load_panorama() -> void:
    if _menu_pano == null:
        return
    var pano_path:= "res://assets/ui/vista_hero.jpg"
    if not ResourceLoader.exists(pano_path):
        pano_path = "res://assets/ui/vista_hero.png"
    if ResourceLoader.exists(pano_path):
        _menu_pano.texture = load(pano_path)
        _menu_pano.pivot_offset = Vector2(640, 360)
func show_menu() -> void:
    _build_if_needed()
    menu_root.visible = true
    hud_root.visible = false
    settings_overlay.visible = false
    loading_overlay.visible = false
func hide_menu() -> void:
    _build_if_needed()
    menu_root.visible = false
func _build_if_needed() -> void:
    if not _built:
        _ensure_fonts()
        _build()
func show_hud() -> void:
    _build_if_needed()
    hud_root.visible = true
    menu_root.visible = false
func hide_hud() -> void:
    if hud_root != null:
        hud_root.visible = false
func hide_all_gameplay_ui() -> void:
    hide_hud()
    if _joystick != null:
        _joystick.visible = false
func set_hud_visible(visible_flag:bool) -> void:
    if hud_root != null:
        hud_root.visible = visible_flag
func _build_hud() -> void:
    hud_root = Control.new()
    hud_root.name = "HUD"
    hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.visible = false
    root.add_child(hud_root)
    var card:= PanelContainer.new()
    card.name = "InfoCard"
    card.anchor_left = 0.0
    card.anchor_top = 0.0
    card.anchor_right = 0.0
    card.anchor_bottom = 0.0
    card.offset_left = 22.0
    card.offset_top = 22.0
    card.offset_right = 414.0
    card.offset_bottom = 208.0
    card.mouse_filter = Control.MOUSE_FILTER_IGNORE
    card.add_theme_stylebox_override("panel", _flat(Color(0.035, 0.055, 0.075, 0.8), 16, Color(0.91, 0.72, 0.44, 0.28), 1, 18.0, 14.0, 8))
    hud_root.add_child(card)
    var v:= VBoxContainer.new()
    v.add_theme_constant_override("separation", 5)
    v.mouse_filter = Control.MOUSE_FILTER_IGNORE
    card.add_child(v)
    var head:= HBoxContainer.new()
    head.add_theme_constant_override("separation", 8)
    head.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(head)
    var dot:= ColorRect.new()
    dot.color = COL_GOLD
    dot.custom_minimum_size = Vector2(5, 18)
    dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
    head.add_child(dot)
    head.add_child(_label("木叶村 · 掌上漫游", 20, Color("#fff6e6"), font_bold))
    var ver:= _label("v%s" % KonohaConfig.VERSION, 11, COL_GOLD_DIM, font_mono)
    ver.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    head.add_child(ver)
    _objective_label = _label("探索木叶村 · 已发现 0 / 12 个地标", 14, COL_GOLD, font_sans)
    v.add_child(_objective_label)
    _hint_label = _label("下一处：火影楼", 14, Color(0.88, 0.89, 0.86, 0.92), font_sans)
    v.add_child(_hint_label)
    var div:= ColorRect.new()
    div.color = Color(1, 1, 1, 0.1)
    div.custom_minimum_size = Vector2(0, 1)
    div.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(div)
    _perf_label = _label("FPS 60 · 均衡画质 85%\n场景 0.0 万面", 13, Color(0.84, 0.87, 0.85, 0.94), font_mono)
    _perf_label.add_theme_constant_override("line_spacing", 4)
    _perf_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(_perf_label)
    var top_bar:= HBoxContainer.new()
    top_bar.name = "TopButtons"
    top_bar.anchor_left = 1.0
    top_bar.anchor_top = 0.0
    top_bar.anchor_right = 1.0
    top_bar.anchor_bottom = 0.0
    top_bar.offset_left = -512.0
    top_bar.offset_top = 22.0
    top_bar.offset_right = -22.0
    top_bar.offset_bottom = 64.0
    top_bar.alignment = BoxContainer.ALIGNMENT_END
    top_bar.add_theme_constant_override("separation", 8)
    top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.add_child(top_bar)
    _hero_button = Button.new()
    _hero_button.name = "HeroSwitchButton"
    _hero_button.text = "忍者：鸣人"
    _hero_button.custom_minimum_size = Vector2(112, 42)
    _hero_button.focus_mode = Control.FOCUS_NONE
    _hero_button.tooltip_text = "切换漫游中的 3D 忍者（鸣人 / 佐助 / 小樱 / 斑）"
    _style_button(_hero_button, false)
    _hero_button.pressed.connect(func():hero_cycle_requested.emit())
    top_bar.add_child(_hero_button)
    _map_button = Button.new()
    _map_button.name = "MapSwitchButton"
    _map_button.text = "前往火影岩"
    _map_button.custom_minimum_size = Vector2(130, 42)
    _map_button.focus_mode = Control.FOCUS_NONE
    _map_button.tooltip_text = "在木叶村与火影岩观景地图之间切换"
    _style_button(_map_button, true)
    _map_button.pressed.connect(_on_map_button_pressed)
    top_bar.add_child(_map_button)
    var reset_btn:= Button.new()
    reset_btn.text = "重置视角"
    reset_btn.custom_minimum_size = Vector2(96, 42)
    reset_btn.focus_mode = Control.FOCUS_NONE
    _style_button(reset_btn, false)
    reset_btn.pressed.connect(func():reset_camera_requested.emit())
    top_bar.add_child(reset_btn)
    var settings_btn:= Button.new()
    settings_btn.text = "设置"
    settings_btn.custom_minimum_size = Vector2(78, 42)
    settings_btn.focus_mode = Control.FOCUS_NONE
    _style_button(settings_btn, false)
    settings_btn.pressed.connect(open_settings)
    top_bar.add_child(settings_btn)
    _sprint_button = Button.new()
    _sprint_button.text = "疾跑：关"
    _sprint_button.toggle_mode = true
    _sprint_button.anchor_left = 1.0
    _sprint_button.anchor_top = 1.0
    _sprint_button.anchor_right = 1.0
    _sprint_button.anchor_bottom = 1.0
    _sprint_button.offset_left = -152.0
    _sprint_button.offset_top = -96.0
    _sprint_button.offset_right = -32.0
    _sprint_button.offset_bottom = -42.0
    _sprint_button.focus_mode = Control.FOCUS_NONE
    _style_button(_sprint_button, false)
    _sprint_button.add_theme_stylebox_override("pressed", _flat(Color(0.86, 0.64, 0.33, 0.96), 11, Color("#ffe5b7"), 1, 18.0, 10.0))
    _sprint_button.add_theme_color_override("font_pressed_color", Color("#1c140a"))
    _sprint_button.toggled.connect(_on_sprint_toggled)
    _sprint_button.visible = false
    hud_root.add_child(_sprint_button)
    _jump_button = Button.new()
    _jump_button.text = "跳跃"
    _jump_button.name = "ExploreJumpButton"
    _jump_button.anchor_left = 1.0
    _jump_button.anchor_top = 1.0
    _jump_button.anchor_right = 1.0
    _jump_button.anchor_bottom = 1.0
    _jump_button.offset_left = -160.0
    _jump_button.offset_top = -170.0
    _jump_button.offset_right = -30.0
    _jump_button.offset_bottom = -104.0
    _jump_button.focus_mode = Control.FOCUS_NONE
    _jump_button.tooltip_text = "跳跃（键盘 Space）"
    _jump_button.add_theme_font_override("font", font_bold)
    _jump_button.add_theme_font_size_override("font_size", 22)
    _style_button(_jump_button, true)
    _jump_button.pressed.connect(func():jump_requested.emit())
    _jump_button.visible = true
    hud_root.add_child(_jump_button)
    _joystick = JoystickView.new()
    _joystick.name = "Joystick"
    _joystick.anchor_left = 0.0
    _joystick.anchor_top = 1.0
    _joystick.anchor_right = 0.0
    _joystick.anchor_bottom = 1.0
    _joystick.offset_left = 28.0
    _joystick.offset_top = -224.0
    _joystick.offset_right = 224.0
    _joystick.offset_bottom = -28.0
    _joystick.visible = false
    _joystick.vector_changed.connect(_on_joystick_changed)
    hud_root.add_child(_joystick)
    _desktop_hint = _label("WASD 移动 · 鼠标左/右键拖动 旋转自由视角 · 滚轮缩放 · Shift 疾跑 · 空格/按钮 跳跃 · J/K/L 动作 · R 重置视角", 12, Color(0.92, 0.92, 0.88, 0.86), font_mono, HORIZONTAL_ALIGNMENT_CENTER)
    _desktop_hint.anchor_left = 0.5
    _desktop_hint.anchor_top = 1.0
    _desktop_hint.anchor_right = 0.5
    _desktop_hint.anchor_bottom = 1.0
    _desktop_hint.offset_left = -430.0
    _desktop_hint.offset_top = -38.0
    _desktop_hint.offset_right = 430.0
    _desktop_hint.offset_bottom = -15.0
    hud_root.add_child(_desktop_hint)
    _touch_hint = _label("左下摇杆 移动 · 单指拖动空白处 旋转视角 · 双指 缩放 · 右下 跳跃", 13, Color(0.92, 0.92, 0.88, 0.86), font_mono, HORIZONTAL_ALIGNMENT_CENTER)
    _touch_hint.anchor_left = 0.5
    _touch_hint.anchor_top = 1.0
    _touch_hint.anchor_right = 0.5
    _touch_hint.anchor_bottom = 1.0
    _touch_hint.offset_left = -360.0
    _touch_hint.offset_top = -44.0
    _touch_hint.offset_right = 360.0
    _touch_hint.offset_bottom = -14.0
    _touch_hint.visible = false
    hud_root.add_child(_touch_hint)
    _toast = PanelContainer.new()
    _toast.name = "Toast"
    _toast.anchor_left = 0.5
    _toast.anchor_top = 1.0
    _toast.anchor_right = 0.5
    _toast.anchor_bottom = 1.0
    _toast.offset_left = -250.0
    _toast.offset_top = -186.0
    _toast.offset_right = 250.0
    _toast.offset_bottom = -136.0
    _toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _toast.add_theme_stylebox_override("panel", _flat(Color(0.04, 0.06, 0.08, 0.88), 24, Color(0.91, 0.72, 0.44, 0.6), 1, 24.0, 10.0, 6))
    _toast.modulate.a = 0.0
    _toast.visible = false
    hud_root.add_child(_toast)
    _toast_label = _label("发现地点 · 火影楼", 17, COL_CREAM, font_bold, HORIZONTAL_ALIGNMENT_CENTER)
    _toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _toast.add_child(_toast_label)
func _configure_mobile_ui() -> void:
    if _joystick != null:
        _joystick.visible = mobile_ui
    if _sprint_button != null:
        _sprint_button.visible = mobile_ui
    if _jump_button != null:
        _jump_button.visible = true
        _jump_button.text = "跳跃" if mobile_ui else "跳跃 Space"
    if _desktop_hint != null:
        _desktop_hint.visible = not mobile_ui and hud_root != null and hud_root.visible
    if _touch_hint != null:
        _touch_hint.visible = mobile_ui and hud_root != null and hud_root.visible
func _on_map_button_pressed() -> void:
    map_switch_requested.emit("village" if _explore_map == "hokage" else "hokage")
func set_explore_zone(zone_id:String, landmarks_total:int = 12) -> void:
    _explore_map = zone_id
    if _map_button != null:
        _map_button.text = "返回木叶村" if zone_id == "hokage" else "前往火影岩"
    if _objective_label != null and zone_id == "hokage":
        _objective_label.text = "火影岩漫游 · 自由观景"
    if _hint_label != null and zone_id == "hokage":
        _hint_label.text = "拖动 旋转自由视角 · 滚轮/双指 缩放 · 空格/按钮 跳跃 · 顶部按钮返回木叶村"
func set_explore_hero(hero_id:String) -> void:
    _explore_hero_id = hero_id
    if _hero_button != null:
        _hero_button.text = "忍者：%s" % str(EXPLORE_HERO_NAMES.get(hero_id, hero_id))
func get_explore_zone() -> String:
    return _explore_map
func get_jump_button() -> Button:
    return _jump_button
func _on_joystick_changed(vec:Vector2) -> void:
    _joystick_vec = vec
    joystick_changed.emit(vec)
func _on_sprint_toggled(enabled:bool) -> void:
    _sprint_enabled = enabled
    _sprint_button.text = "疾跑：开" if enabled else "疾跑：关"
    sprint_changed.emit(enabled)
func reset_joystick() -> void:
    if _joystick != null:
        _joystick.reset_stick()
    _joystick_vec = Vector2.ZERO
func reset_sprint() -> void:
    _sprint_enabled = false
    if _sprint_button != null:
        _sprint_button.button_pressed = false
        _sprint_button.text = "疾跑：关"
func get_joystick_vec() -> Vector2:
    return _joystick_vec
func get_sprint_enabled() -> bool:
    return _sprint_enabled
func set_sprint_enabled(enabled:bool) -> void:
    _sprint_enabled = enabled
    if _sprint_button != null:
        _sprint_button.button_pressed = enabled
        _sprint_button.text = "疾跑：开" if enabled else "疾跑：关"
func update_stats(stats:Dictionary) -> void:
    if _perf_label == null:
        return
    var show_stats:= bool(settings.get("show_stats", true))
    _perf_label.visible = show_stats
    if not show_stats:
        return
    var fps:= int(stats.get("fps", 0))
    var quality_label:= str(stats.get("quality_label", "均衡"))
    var scale_pct:= int(round(float(stats.get("effective_scale", 1.0)) * 100.0))
    var adaptive_tag:= " · 自适应" if bool(stats.get("adaptive_active", false)) else ""
    var active_tris:= float(stats.get("active_tris", 0.0))
    var drawn:= float(stats.get("drawn_primitives", 0.0))
    var calls:= int(stats.get("draw_calls", 0))
    var lod0:= int(stats.get("lod0", 0))
    var lod1:= int(stats.get("lod1", 0))
    var lod2:= int(stats.get("lod2", 0))
    var pending:= int(stats.get("pending", 0))
    var preload_ready:= int(stats.get("preload_ready", 0))
    var preload_need:= int(stats.get("preload_need", 0))
    var tree_visible:= int(stats.get("tree_visible", 0))
    var tree_tris:= float(stats.get("tree_tris", 0.0))
    var budget_tris:= float(stats.get("scene_budget_tris", 0.0))
    var reserve_pct:= int(round(float(stats.get("actor_reserve_ratio", 0.28)) * 100.0))
    _last_drawn = drawn
    var lines:Array[String] =[]
    lines.append("FPS %d · %s画质 %d%%%s" %[fps, quality_label, scale_pct, adaptive_tag])
    lines.append("场景 %.1f 万面 · 绘制 %.1f 万 · 调用 %d" %[active_tris / 10000.0, drawn / 10000.0, calls])
    lines.append("LOD L0×%d L1×%d L2×%d · 待载 %d · 邻接预载 %d/%d" %[lod0, lod1, lod2, pending, preload_ready, preload_need])
    lines.append("原版树 %d 棵可见 · %.1f 万面（近景原模 / 中景 LOD）" %[tree_visible, tree_tris / 10000.0])
    if budget_tris > 0.0:
        lines.append("自预算 %.0f 万内 · 演员预留 %d%%" %[budget_tris / 10000.0, reserve_pct])
    _perf_label.text = "\n".join(lines)
func update_objective(discovered:int, total:int, next_name:String, next_dist:float) -> void:
    if _objective_label == null:
        return
    _objective_label.text = "探索木叶村 · 已发现 %d / %d 个地标" %[discovered, total]
    if next_name != "":
        _hint_label.text = "下一处：%s · %s" %[next_name, _format_distance(next_dist)]
    else:
        _hint_label.text = "全部地标已发现，自由漫游木叶村吧"
func _format_distance(d:float) -> String:
    if d >= 1000.0:
        return "%.1f km" %(d / 1000.0)
    return "%d m" % int(round(d))
func show_toast(text:String, duration:float = 2.6) -> void:
    if _toast == null:
        return
    _toast_label.text = text
    if _toast_tween != null and _toast_tween.is_valid():
        _toast_tween.kill()
    _toast.visible = true
    _toast.modulate.a = 0.0
    _toast_tween = create_tween()
    _toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.22)
    _toast_tween.tween_interval(duration)
    _toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)
    _toast_tween.tween_callback(func():_toast.visible = false)
func clear_toast() -> void:
    if _toast_tween != null and _toast_tween.is_valid():
        _toast_tween.kill()
    if _toast != null:
        _toast.visible = false
        _toast.modulate.a = 0.0
func _build_settings() -> void:
    settings_overlay = Control.new()
    settings_overlay.name = "SettingsOverlay"
    settings_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    settings_overlay.visible = false
    root.add_child(settings_overlay)
    var dim:= ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.015, 0.025, 0.038, 0.78)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    settings_overlay.add_child(dim)
    _settings_panel = PanelContainer.new()
    _settings_panel.name = "SettingsPanel"
    _settings_panel.anchor_left = 0.5
    _settings_panel.anchor_top = 0.5
    _settings_panel.anchor_right = 0.5
    _settings_panel.anchor_bottom = 0.5
    _settings_panel.offset_left = -464.0
    _settings_panel.offset_top = -328.0
    _settings_panel.offset_right = 464.0
    _settings_panel.offset_bottom = 328.0
    _settings_panel.add_theme_stylebox_override("panel", _flat(Color(0.045, 0.068, 0.092, 0.98), 22, Color(0.91, 0.72, 0.44, 0.38), 1, 34.0, 24.0, 18))
    settings_overlay.add_child(_settings_panel)
    var outer:= VBoxContainer.new()
    outer.add_theme_constant_override("separation", 8)
    _settings_panel.add_child(outer)
    var head:= HBoxContainer.new()
    outer.add_child(head)
    _settings_title = _label("设置", 32, Color("#fff6e6"), font_title)
    _settings_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(_settings_title)
    var close_x:= Button.new()
    close_x.text = "完成"
    close_x.custom_minimum_size = Vector2(94, 38)
    _style_button(close_x, false, true)
    close_x.pressed.connect(close_settings)
    head.add_child(close_x)
    var scroll:= ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
    outer.add_child(scroll)
    var body:= VBoxContainer.new()
    body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 9)
    scroll.add_child(body)
    body.add_child(_label("画质档位", 15, COL_GOLD, font_bold))
    var qflow:= HFlowContainer.new()
    qflow.add_theme_constant_override("h_separation", 8)
    qflow.add_theme_constant_override("v_separation", 8)
    body.add_child(qflow)
    for q in KonohaConfig.QUALITY_ORDER:
        var b:= _make_option_button("%s %s" %[KonohaConfig.label(q), KonohaConfig.scale_label(float(KonohaConfig.preset(q)["scale"]))], true)
        b.pressed.connect(func():_on_quality_button(q))
        qflow.add_child(b)
        _quality_buttons[q] = b
    _quality_note = _label("", 13, Color(0.82, 0.85, 0.84, 0.92), font_sans)
    _quality_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _quality_note.custom_minimum_size = Vector2(820, 0)
    body.add_child(_quality_note)
    body.add_child(_label("帧率上限（30 / 60 FPS）", 15, COL_GOLD, font_bold))
    var fflow:= HFlowContainer.new()
    fflow.add_theme_constant_override("h_separation", 8)
    fflow.add_theme_constant_override("v_separation", 8)
    body.add_child(fflow)
    for cap in KonohaConfig.FPS_OPTIONS:
        var b:= _make_option_button("%d FPS" % cap, true)
        b.pressed.connect(func():_on_fps_button(cap))
        fflow.add_child(b)
        _fps_buttons[cap] = b
    body.add_child(_label("3D 渲染分辨率（最高 100%）", 15, COL_GOLD, font_bold))
    var sflow:= HFlowContainer.new()
    sflow.add_theme_constant_override("h_separation", 8)
    sflow.add_theme_constant_override("v_separation", 8)
    body.add_child(sflow)
    for sc in KonohaConfig.SCALE_OPTIONS:
        var b:= _make_option_button(KonohaConfig.scale_label(float(sc)), true)
        b.pressed.connect(func():_on_scale_button(float(sc)))
        sflow.add_child(b)
        _scale_buttons[sc] = b
    var toggles:= HBoxContainer.new()
    toggles.add_theme_constant_override("separation", 26)
    body.add_child(toggles)
    _adaptive_check = CheckButton.new()
    _adaptive_check.text = "自适应分辨率（低帧率时自动降低 3D 分辨率）"
    _adaptive_check.add_theme_font_override("font", font_sans)
    _adaptive_check.add_theme_font_size_override("font_size", 14)
    _adaptive_check.add_theme_color_override("font_color", COL_CREAM)
    _adaptive_check.add_theme_color_override("font_hover_color", Color.WHITE)
    _adaptive_check.add_theme_color_override("font_pressed_color", COL_GOLD)
    _adaptive_check.toggled.connect(_on_adaptive_toggled)
    toggles.add_child(_adaptive_check)
    _stats_check = CheckButton.new()
    _stats_check.text = "显示性能统计"
    _stats_check.add_theme_font_override("font", font_sans)
    _stats_check.add_theme_font_size_override("font_size", 14)
    _stats_check.add_theme_color_override("font_color", COL_CREAM)
    _stats_check.add_theme_color_override("font_hover_color", Color.WHITE)
    _stats_check.add_theme_color_override("font_pressed_color", COL_GOLD)
    _stats_check.toggled.connect(_on_stats_toggled)
    toggles.add_child(_stats_check)
    var audio_row:= HBoxContainer.new()
    audio_row.add_theme_constant_override("separation", 12)
    body.add_child(audio_row)
    audio_row.add_child(_label("音乐", 15, COL_GOLD, font_bold))
    for item in[["关", 0.0], ["低", 0.35], ["中", 0.65], ["高", 0.9]]:
        var b:= _make_option_button(str(item[0]), true)
        b.pressed.connect(func():_on_bgm_button(float(item[1])))
        audio_row.add_child(b)
        _bgm_buttons[float(item[1])] = b
    _spacer(audio_row, 0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
    audio_row.add_child(_label("音效", 15, COL_GOLD, font_bold))
    for item in[["关", 0.0], ["低", 0.4], ["中", 0.85], ["高", 1.0]]:
        var b:= _make_option_button(str(item[0]), true)
        b.pressed.connect(func():_on_sfx_button(float(item[1])))
        audio_row.add_child(b)
        _sfx_buttons[float(item[1])] = b
    var budget_panel:= PanelContainer.new()
    budget_panel.add_theme_stylebox_override("panel", _flat(Color(0.1, 0.16, 0.16, 0.76), 12, Color(0.49, 0.69, 0.58, 0.45), 1, 14.0, 10.0))
    body.add_child(budget_panel)
    _budget_label = _label("", 13, Color(0.88, 0.92, 0.88, 0.96), font_sans)
    _budget_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _budget_label.add_theme_constant_override("line_spacing", 3)
    budget_panel.add_child(_budget_label)
    var foot:= HBoxContainer.new()
    foot.alignment = BoxContainer.ALIGNMENT_END
    foot.add_theme_constant_override("separation", 10)
    outer.add_child(foot)
    var done_btn:= Button.new()
    done_btn.text = "完成"
    done_btn.custom_minimum_size = Vector2(132, 46)
    _style_button(done_btn, true)
    done_btn.add_theme_font_size_override("font_size", 18)
    done_btn.pressed.connect(close_settings)
    foot.add_child(done_btn)
func _build_loading() -> void:
    loading_overlay = Control.new()
    loading_overlay.name = "LoadingOverlay"
    loading_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    loading_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    loading_overlay.visible = false
    root.add_child(loading_overlay)
    var bg:= ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color("#0b141c")
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    loading_overlay.add_child(bg)
    _gradient_rect(loading_overlay, 0.55, Vector2(1, 1), 0.45, 0.7, 1.4)
    var center:= VBoxContainer.new()
    center.anchor_left = 0.5
    center.anchor_top = 0.5
    center.anchor_right = 0.5
    center.anchor_bottom = 0.5
    center.offset_left = -330.0
    center.offset_top = -132.0
    center.offset_right = 330.0
    center.offset_bottom = 132.0
    center.alignment = BoxContainer.ALIGNMENT_CENTER
    center.add_theme_constant_override("separation", 12)
    loading_overlay.add_child(center)
    var kicker:= _label("K O N O H A V I L L A G E", 13, COL_GOLD, font_mono, HORIZONTAL_ALIGNMENT_CENTER)
    center.add_child(kicker)
    _loading_title = _label("正在进入木叶村", 42, Color("#fff6e6"), font_title, HORIZONTAL_ALIGNMENT_CENTER)
    center.add_child(_loading_title)
    _loading_status = _label("正在装配街区与高度场", 15, Color(0.85, 0.88, 0.86, 0.92), font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    _loading_status.set_meta("base_text", "正在装配街区与高度场")
    center.add_child(_loading_status)
    _spacer(center, 4)
    _loading_bar = ProgressBar.new()
    _loading_bar.show_percentage = false
    _loading_bar.min_value = 0.0
    _loading_bar.max_value = 100.0
    _loading_bar.value = 4.0
    _loading_bar.custom_minimum_size = Vector2(430, 5)
    _loading_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    var bg_sb:= _flat(Color(1, 1, 1, 0.12), 3, Color.TRANSPARENT, 0, 0, 0)
    var fill_sb:= _flat(COL_GOLD, 3, Color.TRANSPARENT, 0, 0, 0)
    _loading_bar.add_theme_stylebox_override("background", bg_sb)
    _loading_bar.add_theme_stylebox_override("fill", fill_sb)
    center.add_child(_loading_bar)
    var tip:= _label("高精度场景首次载入需要几秒；进入后将按街区流式加载，不卡顿。", 13, Color(0.78, 0.82, 0.82, 0.78), font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    center.add_child(tip)
func open_settings() -> void:
    _build_if_needed()
    settings_overlay.visible = true
    _sync_settings_widgets()
    if _menu_quality_label != null:
        _menu_quality_label.visible = false
    close_x_focus()
func close_x_focus() -> void:
    pass
func close_settings() -> void:
    if settings_overlay != null:
        settings_overlay.visible = false
    if _joystick != null:
        _joystick.reset_stick()
    settings_closed.emit()
func is_settings_open() -> bool:
    return settings_overlay != null and settings_overlay.visible
func is_ui_blocking() -> bool:
    if menu_root != null and menu_root.visible:
        return true
    if settings_overlay != null and settings_overlay.visible:
        return true
    if loading_overlay != null and loading_overlay.visible:
        return true
    return false
func _on_quality_button(q:String) -> void:
    if _setting_sync:
        return
    quality_selected.emit(q)
func _on_fps_button(cap:int) -> void:
    if _setting_sync:
        return
    fps_selected.emit(cap)
func _on_scale_button(sc:float) -> void:
    if _setting_sync:
        return
    scale_selected.emit(sc)
func _on_adaptive_toggled(enabled:bool) -> void:
    if _setting_sync:
        return
    adaptive_selected.emit(enabled)
func _on_stats_toggled(enabled:bool) -> void:
    if _setting_sync:
        return
    stats_selected.emit(enabled)
func _on_bgm_button(vol:float) -> void:
    if _setting_sync:
        return
    bgm_selected.emit(vol)
func _on_sfx_button(vol:float) -> void:
    if _setting_sync:
        return
    sfx_selected.emit(vol)
func sync_settings(p_settings:Dictionary) -> void:
    settings = p_settings.duplicate(true)
    if not _built:
        return
    _sync_settings_widgets()
    _configure_mobile_ui()
    if _menu_quality_label != null:
        var q:= str(settings.get("quality", "balanced"))
        _menu_quality_label.text = "当前画质：%s · %s · 帧率上限 %d · %s" %[KonohaConfig.label(q), KonohaConfig.scale_label(float(settings.get("render_scale", 1.0))), int(settings.get("fps_cap", 60)), "自适应开启" if bool(settings.get("adaptive", true)) else "自适应关闭"]
    if _perf_label != null:
        _perf_label.visible = bool(settings.get("show_stats", true))
func _sync_settings_widgets() -> void:
    if _settings_panel == null:
        return
    _setting_sync = true
    var q:= str(settings.get("quality", "balanced"))
    for key in _quality_buttons.keys():
        _set_option_selected(_quality_buttons[key], str(key) == q)
    _quality_note.text = "%s · %s" %[KonohaConfig.preset(q)["subtitle"], KonohaConfig.preset(q)["note"]]
    for key in _fps_buttons.keys():
        _set_option_selected(_fps_buttons[key], int(key) == int(settings.get("fps_cap", 60)))
    var cur_scale:= float(settings.get("render_scale", 1.0))
    var matched:= false
    for key in _scale_buttons.keys():
        var sel:= absf(float(key) - cur_scale) < 0.004
        if sel:
            matched = true
        _set_option_selected(_scale_buttons[key], sel)
    if not matched:
        for key in _scale_buttons.keys():
            _set_option_selected(_scale_buttons[key], false)
    _adaptive_check.button_pressed = bool(settings.get("adaptive", true))
    _stats_check.button_pressed = bool(settings.get("show_stats", true))
    for key in _bgm_buttons.keys():
        _set_option_selected(_bgm_buttons[key], absf(float(key) - float(settings.get("bgm_volume", 0.65))) < 0.01)
    for key in _sfx_buttons.keys():
        _set_option_selected(_sfx_buttons[key], absf(float(key) - float(settings.get("sfx_volume", 0.85))) < 0.01)
    _update_budget_label()
    _setting_sync = false
func _update_budget_label() -> void:
    if _budget_label == null:
        return
    var q:= str(settings.get("quality", "balanced"))
    var cap:= KonohaConfig.actor_capacity(q, budget)
    _budget_label.text = "性能预算 · 场景 %.0f 万面以内；另预留 %.0f 万面（%d%%）给已接入的角色、怪物与特效。\n实例规划：%d 名角色 × %s 万面 + %d 只怪物 × %s 万面 = %s 万面，仍余 %.0f 万面；合计约 %.0f 万面。\n画质越高预算越大；原版树与建筑会按档位自动切换 LOD。" %[
        float(cap["scene_budget_tris"]) / 10000.0,
        float(cap["actor_budget_tris"]) / 10000.0,
        int(round(float(cap["reserve_ratio"]) * 100.0)),
        int(cap["active_characters"]), ("%.1f" %(float(cap["character_tris_lod0"]) / 10000.0)),
        int(cap["active_monsters"]), ("%.1f" %(float(cap["monster_tris_lod0"]) / 10000.0)),
        ("%.1f" %(float(cap["planned_cast_tris"]) / 10000.0)),
        float(cap["headroom_tris"]) / 10000.0,
        float(cap["total_budget_tris"]) / 10000.0,
    ]
func show_loading(title:String = "正在进入木叶村", status:String = "正在装配街区与高度场") -> void:
    _build_if_needed()
    loading_overlay.visible = true
    settings_overlay.visible = false
    _loading_title.text = title
    _loading_status.set_meta("base_text", status)
    _loading_status.text = status
    _loading_progress = 4.0
    _loading_target = 8.0
    _loading_time = 0.0
    if _loading_bar != null:
        _loading_bar.value = _loading_progress
func set_loading_progress(value:float, status:String = "") -> void:
    _loading_target = clampf(value, 0.0, 100.0)
    if status != "" and _loading_status != null:
        _loading_status.set_meta("base_text", status)
        _loading_status.text = status
func hide_loading() -> void:
    if loading_overlay != null:
        loading_overlay.visible = false
class JoystickView extends Control:
    signal vector_changed(vec:Vector2)
    var _active_touch:= -1
    var _mouse_active:= false
    var _knob:= Vector2.ZERO
    var _stick_radius:= 68.0
    var _dead_zone:= 0.13
    var _is_touch:= false
    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_STOP
        focus_mode = Control.FOCUS_NONE
    func _update_stick(local_pos:Vector2) -> void:
        var center:= size * 0.5
        var delta:= local_pos - center
        var max_len:= _stick_radius
        if delta.length() > max_len:
            delta = delta.normalized() * max_len
        _knob = delta / max_len
        var out:= _knob
        if out.length() < _dead_zone:
            out = Vector2.ZERO
        vector_changed.emit(out)
        queue_redraw()
    func reset_stick() -> void:
        _active_touch = -1
        _mouse_active = false
        _knob = Vector2.ZERO
        vector_changed.emit(Vector2.ZERO)
        queue_redraw()
    func _gui_input(event:InputEvent) -> void:
        if event is InputEventScreenTouch:
            var st:= event as InputEventScreenTouch
            if st.pressed and _active_touch == -1:
                _active_touch = st.index
                _is_touch = true
                _update_stick(st.position)
                accept_event()
            elif not st.pressed and st.index == _active_touch:
                reset_stick()
                accept_event()
        elif event is InputEventScreenDrag:
            var sd:= event as InputEventScreenDrag
            if sd.index == _active_touch:
                _update_stick(sd.position)
                accept_event()
        elif event is InputEventMouseButton:
            var mb:= event as InputEventMouseButton
            if mb.button_index == MOUSE_BUTTON_LEFT:
                if mb.pressed:
                    _mouse_active = true
                    _is_touch = false
                    _update_stick(mb.position)
                    accept_event()
                elif _mouse_active:
                    reset_stick()
                    accept_event()
        elif event is InputEventMouseMotion:
            var mm:= event as InputEventMouseMotion
            if _mouse_active:
                _update_stick(mm.position)
                accept_event()
    func _draw() -> void:
        var c:= size * 0.5
        var r:= minf(c.x, c.y) - 4.0
        draw_circle(c, r, Color(0.025, 0.045, 0.062, 0.48))
        draw_arc(c, r - 2.0, 0.0, TAU, 64, Color(0.92, 0.74, 0.46, 0.62), 2.2, true)
        draw_arc(c, r * 0.62, 0.0, TAU, 48, Color(0.92, 0.74, 0.46, 0.2), 1.2, true)
        for i in 4:
            var ang:= float(i) * PI * 0.5
            var dir:= Vector2(cos(ang), sin(ang))
            draw_line(c + dir *(r - 10.0), c + dir *(r - 4.0), Color(0.96, 0.84, 0.62, 0.7), 2.0, true)
        var kp:= c + _knob * _stick_radius
        draw_circle(kp, 35.0, Color(0.07, 0.1, 0.12, 0.55))
        draw_circle(kp, 30.0, Color(0.95, 0.89, 0.78, 0.96))
        draw_circle(kp + Vector2(-8.0, -9.0), 9.0, Color(1.0, 0.98, 0.93, 0.42))
        draw_arc(kp, 30.0, 0.0, TAU, 48, Color(0.9, 0.72, 0.43, 0.85), 2.0, true)
