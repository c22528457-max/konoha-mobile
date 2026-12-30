extends CanvasLayer
signal fps_selected(value:int)
signal resolution_selected(value:float)
signal opened
signal closed
const FPS_OPTIONS:=[30, 45, 60, 90, 120, 144, 0]
const RES_OPTIONS:=[0.5, 0.6, 0.75, 0.8, 0.9, 1.0, 1.2, 1.5, 2.0]
var root:Control
var panel:PanelContainer
var close_button:Button
var _font:SystemFont
var _theme:Theme
var _fps_buttons:Dictionary ={}
var _res_buttons:Dictionary ={}
var current_fps:= 60
var current_resolution:= 0.8
var _fps_info_label:Label
var _res_info_label:Label
func _ready() -> void:
    layer = 40
    visible = false
    process_mode = Node.PROCESS_MODE_ALWAYS
    _build_theme()
    _build_ui()
    root.resized.connect(_layout)
    _layout.call_deferred()
func _build_theme() -> void:
    _font = SystemFont.new()
    _font.font_names = PackedStringArray([
        "Microsoft YaHei UI", "Microsoft YaHei", "Noto Sans CJK SC", "Noto Sans SC",
        "Source Han Sans SC", "PingFang SC", "Droid Sans Fallback", "sans-serif"
   ])
    var th:= Theme.new()
    th.default_font = _font
    th.default_font_size = 18
    _theme = th
func _panel_style(color:Color, border:= Color(1, 1, 1, 0.16), radius:= 18) -> StyleBoxFlat:
    var sb:= StyleBoxFlat.new()
    sb.bg_color = color
    sb.border_color = border
    sb.set_border_width_all(1)
    sb.set_corner_radius_all(radius)
    sb.content_margin_left = 34
    sb.content_margin_right = 34
    sb.content_margin_top = 26
    sb.content_margin_bottom = 24
    return sb
func _label(text:String, size:int, color:Color) -> Label:
    var l:= Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l
func _style_choice(b:Button) -> void:
    b.toggle_mode = true
    b.focus_mode = Control.FOCUS_NONE
    b.custom_minimum_size = Vector2(84, 54)
    b.add_theme_font_size_override("font_size", 19)
    b.add_theme_color_override("font_color", Color("#e7eef8"))
    b.add_theme_color_override("font_hover_color", Color("#ffffff"))
    b.add_theme_color_override("font_pressed_color", Color("#1f150b"))
    b.add_theme_color_override("font_focus_color", Color("#ffffff"))
    b.add_theme_stylebox_override("normal", _panel_style(Color(0.1, 0.15, 0.24, 0.95), Color(1, 1, 1, 0.12), 11))
    b.add_theme_stylebox_override("hover", _panel_style(Color(0.16, 0.23, 0.35, 0.98), Color(1, 1, 1, 0.26), 11))
    b.add_theme_stylebox_override("pressed", _panel_style(Color(0.96, 0.52, 0.2, 0.98), Color(1.0, 0.84, 0.58, 0.9), 11))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
func _build_ui() -> void:
    root = Control.new()
    root.name = "SettingsRoot"
    root.theme = _theme
    root.mouse_filter = Control.MOUSE_FILTER_STOP
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    var dim:= ColorRect.new()
    dim.color = Color(0.015, 0.025, 0.045, 0.74)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center:= CenterContainer.new()
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    panel = PanelContainer.new()
    panel.name = "SettingsPanel"
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.065, 0.095, 0.15, 0.97), Color(1.0, 0.78, 0.5, 0.36), 20))
    panel.custom_minimum_size = Vector2(940, 0)
    center.add_child(panel)
    var vb:= VBoxContainer.new()
    vb.add_theme_constant_override("separation", 12)
    vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(vb)
    var title_row:= HBoxContainer.new()
    title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    vb.add_child(title_row)
    var title:= _label("设置", 36, Color("#ffe3bd"))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_row.add_child(title)
    var badge:= _label("性能与画质", 15, Color("#9fb4cf"))
    badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    title_row.add_child(badge)
    vb.add_child(_label("帧率上限", 23, Color("#f2f6fb")))
    vb.add_child(_label("限制最高帧率，降低发热、耗电与掉帧。屏幕刷新率低于所选值时，实际帧率不会超过屏幕刷新率。", 14, Color("#a9bad0")))
    _fps_info_label = _label("", 13, Color("#8fa3bd"))
    _fps_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    vb.add_child(_fps_info_label)
    var fps_flow:= HFlowContainer.new()
    fps_flow.add_theme_constant_override("h_separation", 8)
    fps_flow.add_theme_constant_override("v_separation", 8)
    vb.add_child(fps_flow)
    for fps in FPS_OPTIONS:
        var b:= Button.new()
        b.text = "不限" if int(fps) == 0 else str(fps)
        _style_choice(b)
        b.pressed.connect(func():_select_fps(int(fps)))
        fps_flow.add_child(b)
        _fps_buttons[int(fps)] = b
    var spacer:= Control.new()
    spacer.custom_minimum_size = Vector2(0, 6)
    vb.add_child(spacer)
    vb.add_child(_label("3D 渲染分辨率", 23, Color("#f2f6fb")))
    vb.add_child(_label("格式为“逻辑视口 × 比例”。手动选定后会固定 3D 渲染比例，不再被自动降分辨率覆盖；切回画质按钮会恢复该档默认值。", 14, Color("#a9bad0")))
    _res_info_label = _label("", 13, Color("#8fa3bd"))
    _res_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    vb.add_child(_res_info_label)
    var res_flow:= HFlowContainer.new()
    res_flow.add_theme_constant_override("h_separation", 8)
    res_flow.add_theme_constant_override("v_separation", 8)
    vb.add_child(res_flow)
    for res in RES_OPTIONS:
        var b2:= Button.new()
        b2.text = "%d%%" % int(round(float(res) * 100.0))
        b2.custom_minimum_size = Vector2(92, 54)
        _style_choice(b2)
        b2.pressed.connect(func():_select_resolution(float(res)))
        res_flow.add_child(b2)
        _res_buttons[float(res)] = b2
    var footer:= HBoxContainer.new()
    footer.add_theme_constant_override("separation", 14)
    footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    vb.add_child(footer)
    var note:= _label("提示：画质按钮决定默认 3D 分辨率；场景始终使用完整 LOD0，不再切远距 LOD1。", 13, Color("#8fa3bd"))
    note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    footer.add_child(note)
    close_button = Button.new()
    close_button.name = "SettingsCloseButton"
    close_button.text = "完成"
    close_button.focus_mode = Control.FOCUS_NONE
    close_button.custom_minimum_size = Vector2(132, 56)
    close_button.add_theme_font_size_override("font_size", 21)
    close_button.add_theme_color_override("font_color", Color("#20150b"))
    close_button.add_theme_stylebox_override("normal", _panel_style(Color(0.96, 0.6, 0.27, 0.98), Color(1, 0.86, 0.62, 0.9), 13))
    close_button.add_theme_stylebox_override("hover", _panel_style(Color(1.0, 0.68, 0.34, 1.0), Color(1, 0.92, 0.75, 1.0), 13))
    close_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.9, 0.5, 0.2, 1.0), Color(1, 0.86, 0.62, 0.9), 13))
    close_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    close_button.pressed.connect(close_panel)
    footer.add_child(close_button)
    set_values(current_fps, current_resolution)
func _layout() -> void:
    if root == null:
        return
    if panel:
        panel.reset_size()
func set_values(fps:int, resolution:float) -> void:
    current_fps = fps
    current_resolution = resolution
    for k in _fps_buttons.keys():
        (_fps_buttons[k] as Button).set_pressed_no_signal(int(k) == fps)
    for k in _res_buttons.keys():
        (_res_buttons[k] as Button).set_pressed_no_signal(absf(float(k) - resolution) < 0.001)
    if _fps_info_label != null:
        var cap_text:= "不限" if fps <= 0 else str(fps)
        var refresh:= DisplayServer.screen_get_refresh_rate()
        if refresh > 0.0:
            _fps_info_label.text = "当前帧率上限：%s 帧 · 当前屏幕刷新率：%d Hz。实际帧率不会超过屏幕刷新率；「不限」会自动请求最高刷新率。" %[cap_text, int(round(refresh))]
        else:
            _fps_info_label.text = "当前帧率上限：%s 帧；未读取到屏幕刷新率。" %[cap_text]
    if _res_info_label != null:
        var vp_size:= get_viewport().get_visible_rect().size
        var rw:= int(round(vp_size.x * resolution))
        var rh:= int(round(vp_size.y * resolution))
        _res_info_label.text = "当前 3D 渲染：%d × %d（逻辑视口 %d × %d）" %[rw, rh, int(round(vp_size.x)), int(round(vp_size.y))]
func _select_fps(fps:int) -> void:
    current_fps = fps
    set_values(current_fps, current_resolution)
    fps_selected.emit(fps)
func _select_resolution(resolution:float) -> void:
    current_resolution = resolution
    set_values(current_fps, current_resolution)
    resolution_selected.emit(resolution)
func open_panel() -> void:
    visible = true
    opened.emit()
func close_panel() -> void:
    if not visible:
        return
    visible = false
    closed.emit()
func is_open() -> bool:
    return visible
