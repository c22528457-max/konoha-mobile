extends CanvasLayer
signal start_requested
signal settings_requested
const PANO_PATH:= "res://assets/ui/konoha_panorama.png"
const PAN_PERIOD:= 26.0
var root:Control
var viewport_container:SubViewportContainer
var pano_viewport:SubViewport
var pano_bg:TextureRect
var pan_camera:Camera2D
var shade_rect:TextureRect
var settings_button:Button
var start_button:Button
var status_label:Label
var title_label:Label
var _font:SystemFont
var _theme:Theme
var _time:= 0.0
var _world_ready:= false
var _pan_range:= 0.0
var _bg_width:= 0.0
var _pan_cam_y:= 0.0
func _ready() -> void:
    layer = 20
    _build_theme()
    _build_ui()
    root.resized.connect(_layout)
    _layout.call_deferred()
    set_process(true)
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
func _button_style(bg:Color, border:= Color(1, 1, 1, 0.2)) -> StyleBoxFlat:
    var sb:= StyleBoxFlat.new()
    sb.bg_color = bg
    sb.border_color = border
    sb.set_border_width_all(1)
    sb.set_corner_radius_all(16)
    sb.content_margin_left = 26
    sb.content_margin_right = 26
    sb.content_margin_top = 14
    sb.content_margin_bottom = 14
    return sb
func _style_button(b:Button, primary:= false) -> void:
    b.focus_mode = Control.FOCUS_NONE
    b.add_theme_font_size_override("font_size", 28 if primary else 18)
    b.add_theme_color_override("font_color", Color("#fff8ee") if primary else Color("#f3f6fb"))
    b.add_theme_color_override("font_hover_color", Color("#ffffff"))
    b.add_theme_color_override("font_pressed_color", Color("#2a1608"))
    b.add_theme_color_override("font_disabled_color", Color("#d7c8b9"))
    if primary:
        b.add_theme_stylebox_override("normal", _button_style(Color(0.92, 0.46, 0.15, 0.97), Color(1.0, 0.82, 0.55, 0.9)))
        b.add_theme_stylebox_override("hover", _button_style(Color(1.0, 0.56, 0.22, 1.0), Color(1.0, 0.9, 0.7, 1.0)))
        b.add_theme_stylebox_override("pressed", _button_style(Color(0.96, 0.52, 0.2, 1.0)))
        b.add_theme_stylebox_override("disabled", _button_style(Color(0.34, 0.28, 0.24, 0.9)))
    else:
        b.add_theme_stylebox_override("normal", _button_style(Color(0.08, 0.12, 0.19, 0.82)))
        b.add_theme_stylebox_override("hover", _button_style(Color(0.14, 0.21, 0.32, 0.94)))
        b.add_theme_stylebox_override("pressed", _button_style(Color(0.96, 0.5, 0.2, 0.96)))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
func _label(text:String, size:int, color:Color) -> Label:
    var l:= Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l
func _make_gradient(colors:Array, offsets:Array, horizontal:bool) -> GradientTexture2D:
    var g:= Gradient.new()
    g.colors = PackedColorArray(colors)
    g.offsets = PackedFloat32Array(offsets)
    var tex:= GradientTexture2D.new()
    tex.gradient = g
    tex.width = 256 if horizontal else 8
    tex.height = 8 if horizontal else 256
    tex.fill_from = Vector2(0.0, 0.0)
    tex.fill_to = Vector2(1.0, 0.0) if horizontal else Vector2(0.0, 1.0)
    return tex
func _build_ui() -> void:
    root = Control.new()
    root.name = "StartRoot"
    root.theme = _theme
    root.mouse_filter = Control.MOUSE_FILTER_STOP
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    viewport_container = SubViewportContainer.new()
    viewport_container.name = "PanoramaCameraView"
    viewport_container.stretch = true
    viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
    viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(viewport_container)
    pano_viewport = SubViewport.new()
    pano_viewport.name = "PanoramaViewport"
    pano_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    pano_viewport.handle_input_locally = false
    pano_viewport.msaa_2d = Viewport.MSAA_DISABLED
    pano_viewport.size = Vector2i(1280, 720)
    viewport_container.add_child(pano_viewport)
    pano_bg = TextureRect.new()
    pano_bg.name = "KonohaPanorama"
    pano_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    pano_bg.stretch_mode = TextureRect.STRETCH_SCALE
    pano_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    pano_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    if ResourceLoader.exists(PANO_PATH):
        pano_bg.texture = load(PANO_PATH)
    pano_viewport.add_child(pano_bg)
    pan_camera = Camera2D.new()
    pan_camera.name = "SlowPanCamera"
    pan_camera.position_smoothing_enabled = false
    pano_viewport.add_child(pan_camera)
    pan_camera.make_current()
    var vignette:= TextureRect.new()
    vignette.texture = _make_gradient(
        [Color(0.02, 0.035, 0.06, 0.26), Color(0.02, 0.035, 0.06, 0.1)], [0.0, 0.55], true)
    vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    vignette.stretch_mode = TextureRect.STRETCH_SCALE
    vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(vignette)
    vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade_rect = TextureRect.new()
    shade_rect.name = "BottomShade"
    shade_rect.texture = _make_gradient(
        [Color(0.02, 0.03, 0.055, 0.0), Color(0.02, 0.03, 0.055, 0.45), Color(0.02, 0.03, 0.055, 0.9)],
        [0.25, 0.62, 1.0], false)
    shade_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    shade_rect.stretch_mode = TextureRect.STRETCH_SCALE
    shade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(shade_rect)
    shade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var chip:= Label.new()
    chip.name = "PanoramaChip"
    chip.text = "全景巡礼 · 完整火影岩与后山"
    chip.add_theme_font_size_override("font_size", 15)
    chip.add_theme_color_override("font_color", Color("#f5deb8"))
    var chip_sb:= _button_style(Color(0.06, 0.09, 0.14, 0.68), Color(1, 1, 1, 0.18))
    chip_sb.content_margin_left = 16
    chip_sb.content_margin_right = 16
    chip_sb.content_margin_top = 8
    chip_sb.content_margin_bottom = 8
    chip.add_theme_stylebox_override("normal", chip_sb)
    chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(chip)
    settings_button = Button.new()
    settings_button.name = "SettingsButton"
    settings_button.text = "设置"
    _style_button(settings_button, false)
    settings_button.pressed.connect(func():settings_requested.emit())
    root.add_child(settings_button)
    title_label = _label("木叶村 · 掌上漫游", 62, Color("#fff2dd"))
    title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
    title_label.add_theme_constant_override("shadow_offset_x", 2)
    title_label.add_theme_constant_override("shadow_offset_y", 4)
    root.add_child(title_label)
    var subtitle:= _label("纸色木叶 · 手机探索原型", 22, Color("#ffca94"))
    subtitle.name = "Subtitle"
    root.add_child(subtitle)
    var tip:= _label("局内 45° 俯视只加载地面与村落街区；火影岩、后山等上层风景仅在这张全景中展示。", 15, Color("#d5e0ed"))
    tip.name = "LayerTip"
    root.add_child(tip)
    start_button = Button.new()
    start_button.name = "StartButton"
    start_button.text = "载入世界…"
    start_button.disabled = true
    start_button.custom_minimum_size = Vector2(310, 88)
    _style_button(start_button, true)
    start_button.pressed.connect(_on_start_pressed)
    root.add_child(start_button)
    status_label = _label("正在准备村落…", 14, Color("#b8c7d9"))
    status_label.name = "StatusLabel"
    root.add_child(status_label)
func _layout() -> void:
    if root == null:
        return
    var sz:= root.size
    if sz.x <= 1.0 or sz.y <= 1.0:
        return
    var isz:= Vector2i(maxi(1, int(round(sz.x))), maxi(1, int(round(sz.y))))
    if pano_viewport.size != isz:
        pano_viewport.size = isz
    var tex:= pano_bg.texture
    var img_w:= float(tex.get_width()) if tex != null else 1920.0
    var img_h:= float(tex.get_height()) if tex != null else 600.0
    var s:= maxf(sz.x / img_w, sz.y / img_h)
    _bg_width = img_w * s
    _pan_range = maxf(0.0, _bg_width - sz.x)
    pano_bg.position = Vector2.ZERO
    pano_bg.size = Vector2(_bg_width, img_h * s)
    _pan_cam_y = sz.y * 0.5
    if settings_button:
        settings_button.reset_size()
        settings_button.position = Vector2(sz.x - 24.0 - settings_button.size.x, 22.0)
    if root.get_node_or_null("PanoramaChip") != null:
        var chip:Label = root.get_node("PanoramaChip")
        chip.reset_size()
        chip.position = Vector2(24.0, 22.0)
    if title_label:
        title_label.reset_size()
        title_label.position = Vector2(56.0, sz.y - 348.0)
    var sub:= root.get_node_or_null("Subtitle") as Label
    if sub:
        sub.reset_size()
        sub.position = Vector2(60.0, sz.y - 272.0)
    var tip_l:= root.get_node_or_null("LayerTip") as Label
    if tip_l:
        tip_l.reset_size()
        tip_l.position = Vector2(60.0, sz.y - 236.0)
    if start_button:
        start_button.position = Vector2(58.0, sz.y - 194.0)
    if status_label:
        status_label.reset_size()
        status_label.position = Vector2(62.0, sz.y - 94.0)
func _process(delta:float) -> void:
    _time += delta
    if pan_camera == null or pano_viewport == null:
        return
    var phase:= _time / PAN_PERIOD
    var offset01:= 0.5 - 0.5 * cos(phase * TAU)
    pan_camera.position = Vector2(float(pano_viewport.size.x) * 0.5 + offset01 * _pan_range, _pan_cam_y)
func set_world_ready(ready:bool) -> void:
    _world_ready = ready
    if start_button:
        start_button.disabled = not ready
        start_button.text = "开始游戏" if ready else "载入世界…"
    if status_label:
        status_label.text = "点击「开始游戏」进入 45° 俯视探索" if ready else "正在准备村落…"
func _on_start_pressed() -> void:
    if _world_ready:
        start_requested.emit()
func dismiss() -> void:
    visible = false
    set_process(false)
    if pan_camera:
        pan_camera.enabled = false
    if root:
        root.visible = false
