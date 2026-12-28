extends CanvasLayer
signal sprint_changed(enabled:bool)
signal jump_requested
signal quality_changed(index:int, quality_name:String)
signal reset_camera_requested
signal settings_requested
const QUALITY_NAMES:=["省电", "均衡", "高"]
const JOY_RADIUS:= 86.0
class JoystickView extends Control:
    var active:= false
    var base_pos:= Vector2.ZERO
    var knob_pos:= Vector2.ZERO
    var radius:= 86.0
    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    func show_joystick(base:Vector2, vector:Vector2) -> void:
        active = true
        base_pos = base
        knob_pos = base + vector.limit_length(1.0) * radius
        queue_redraw()
    func hide_joystick() -> void:
        active = false
        queue_redraw()
    func _draw() -> void:
        if not active:
            return
        draw_circle(base_pos, radius, Color(0.04, 0.07, 0.12, 0.42))
        draw_arc(base_pos, radius, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.55), 3.0, true)
        draw_arc(base_pos, radius * 0.52, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.16), 2.0, true)
        draw_circle(knob_pos, radius * 0.36, Color(1.0, 0.54, 0.2, 0.88))
        draw_arc(knob_pos, radius * 0.36, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.8), 2.5, true)
        draw_circle(knob_pos, radius * 0.12, Color(1.0, 0.88, 0.68, 0.95))
class MinimapView extends Control:
    var world_min:= Vector2(-264.0, -496.0)
    var world_max:= Vector2(288.0, 14.0)
    var player_blender:= Vector2.ZERO
    var heading:= 0.0
    var markers:Array =[]
    var map_terrain = null
    var map_texture:Texture2D
    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        clip_contents = true
        custom_minimum_size = Vector2(168, 168)
    func set_player(pos:Vector2, yaw_rad:float) -> void:
        player_blender = pos
        heading = yaw_rad
        queue_redraw()
    func set_markers(m:Array) -> void:
        markers = m
        queue_redraw()
    func set_terrain(t) -> void:
        map_terrain = t
        _build_map_texture()
        queue_redraw()
    func _build_map_texture() -> void:
        if map_terrain == null or not map_terrain.loaded:
            map_texture = null
            return
        var res:= 192
        var img:= Image.create(res, res, false, Image.FORMAT_RGBA8)
        img.fill(Color(0, 0, 0, 0))
        var span:= world_max - world_min
        if span.x <= 0.0 or span.y <= 0.0:
            map_texture = ImageTexture.create_from_image(img)
            return
        var min_h:= 1000000.0
        var max_h:= -1000000.0
        for h in map_terrain.heights:
            min_h = minf(min_h, float(h))
            max_h = maxf(max_h, float(h))
        var hspan:= maxf(0.01, max_h - min_h)
        var stone:= Color(0.50, 0.50, 0.47)
        var gravel:= Color(0.66, 0.57, 0.40)
        var grass:= Color(0.20, 0.38, 0.22)
        var tw:= int(map_terrain.width)
        var th:= int(map_terrain.height)
        var tcell:= float(map_terrain.cell)
        var tx0:= float(map_terrain.x_min)
        var ty0:= float(map_terrain.y_min)
        for py in range(res):
            var by:= world_max.y - (float(py) + 0.5) / float(res) * span.y
            var iy:= int(floor((by - ty0) / tcell))
            if iy < 0 or iy >= th:
                continue
            for px in range(res):
                var bx:= world_min.x + (float(px) + 0.5) / float(res) * span.x
                var ix:= int(floor((bx - tx0) / tcell))
                if ix < 0 or ix >= tw:
                    continue
                var idx:= iy * tw + ix
                var col:= stone
                if map_terrain.surface_loaded and idx < map_terrain.surfaces.size():
                    var code:= int(map_terrain.surfaces[idx])
                    if code == 2:
                        col = grass
                    elif code == 1:
                        col = gravel
                var hf:= clampf((float(map_terrain.heights[idx]) - min_h) / hspan, 0.0, 1.0)
                col = col.lightened(0.08 + hf * 0.32)
                var dx:= float(px) + 0.5 - float(res) * 0.5
                var dy:= float(py) + 0.5 - float(res) * 0.5
                var d:= sqrt(dx * dx + dy * dy)
                var edge:= float(res) * 0.5 - 1.0
                col.a = clampf(edge - d + 1.0, 0.0, 1.0)
                img.set_pixel(px, py, col)
        map_texture = ImageTexture.create_from_image(img)
    func _map_point(p:Vector2) -> Vector2:
        var span:= world_max - world_min
        if span.x <= 0.0 or span.y <= 0.0:
            return size * 0.5
        var norm:= (p - world_min) / span
        return Vector2(norm.x * size.x, (1.0 - norm.y) * size.y)
    func _draw() -> void:
        var r:= minf(size.x, size.y) * 0.5 - 3.0
        var c:= size * 0.5
        draw_circle(c, r + 4.0, Color(0.03, 0.05, 0.08, 0.78))
        if map_texture != null:
            draw_texture_rect(map_texture, Rect2(Vector2.ZERO, size), false)
        else:
            draw_circle(c, r, Color(0.17, 0.26, 0.22, 0.92))
        # 圆边与北向标记
        draw_arc(c, r, 0.0, TAU, 72, Color(1, 0.82, 0.55, 0.8), 2.0, true)
        draw_polyline(PackedVector2Array([c + Vector2(-4, -r + 1), c + Vector2(0, -r - 4), c + Vector2(4, -r + 1)]), Color(1.0, 0.88, 0.6, 0.95), 2.0, true)
        for m in markers:
            if not(m is Dictionary):
                continue
            var p:= Vector2(float(m.get("bx", m.get("x", 0.0))), float(m.get("by", m.get("z", 0.0))))
            var q:= _map_point(p)
            draw_circle(q, 2.7, Color(0.12, 0.08, 0.04, 0.85))
            draw_circle(q, 1.9, Color(1.0, 0.78, 0.34, 0.98))
        var dir:= Vector2(-sin(heading), -cos(heading))
        if dir.length() < 0.01:
            dir = Vector2.UP
        dir = dir.normalized()
        var p2:= _map_point(player_blender)
        var side:= Vector2(-dir.y, dir.x)
        var tip:= p2 + dir * 9.0
        var tail:= p2 - dir * 6.0
        # 小苦无：旋转的刀身 + 圆环
        draw_line(tail, tip, Color(1, 0.9, 0.62, 0.98), 3.2, true)
        draw_colored_polygon(PackedVector2Array([tip, p2 - dir * 1.5 + side * 3.5, p2 - dir * 4.2, p2 - dir * 1.5 - side * 3.5]), Color(1, 0.78, 0.28, 0.98))
        draw_arc(p2 - dir * 7.2, 2.7, 0.0, TAU, 16, Color(0.95, 0.92, 0.82, 0.95), 1.6, true)
        draw_circle(tip, 1.7, Color(1, 1, 1, 0.95))

var root:Control
var joy_view:JoystickView
var minimap_view:MinimapView
var info_panel:PanelContainer
var title_label:Label
var objective_label:Label
var stats_label:Label
var reset_button:Button
var quality_button:Button
var settings_button:Button
var sprint_button:Button
var jump_button:Button
var toast_panel:PanelContainer
var toast_label:Label
var loading_overlay:ColorRect
var loading_title:Label
var loading_sub:Label
var quality_index:= 1
var sprint_on:= false
var _toast_tween:Tween = null
var _font:SystemFont
var _theme:Theme
func _ready() -> void:
    layer = 10
    _build_theme()
    _build_ui()
func _build_theme() -> void:
    _font = SystemFont.new()
    _font.font_names = PackedStringArray([
        "Microsoft YaHei UI", "Microsoft YaHei", "Noto Sans CJK SC", "Noto Sans SC",
        "Source Han Sans SC", "PingFang SC", "Droid Sans Fallback", "sans-serif"
   ])
    var th:= Theme.new()
    th.default_font = _font
    th.default_font_size = 17
    _theme = th
func _panel_style(alpha:= 0.82, color:= Color(0.07, 0.1, 0.16)) -> StyleBoxFlat:
    var sb:= StyleBoxFlat.new()
    sb.bg_color = Color(color.r, color.g, color.b, alpha)
    sb.border_color = Color(1.0, 1.0, 1.0, 0.13)
    sb.set_border_width_all(1)
    sb.set_corner_radius_all(14)
    sb.content_margin_left = 16
    sb.content_margin_right = 16
    sb.content_margin_top = 12
    sb.content_margin_bottom = 12
    return sb
func _button_style(bg:Color, border:= Color(1, 1, 1, 0.16)) -> StyleBoxFlat:
    var sb:= StyleBoxFlat.new()
    sb.bg_color = bg
    sb.border_color = border
    sb.set_border_width_all(1)
    sb.set_corner_radius_all(12)
    sb.content_margin_left = 16
    sb.content_margin_right = 16
    sb.content_margin_top = 10
    sb.content_margin_bottom = 10
    return sb
func _style_button(b:Button, toggle:= false) -> void:
    b.focus_mode = Control.FOCUS_NONE
    b.custom_minimum_size = Vector2(124, 48)
    b.add_theme_font_size_override("font_size", 17)
    b.add_theme_color_override("font_color", Color("#f3f6fb"))
    b.add_theme_color_override("font_hover_color", Color("#ffffff"))
    b.add_theme_color_override("font_pressed_color", Color("#1e150c"))
    b.add_theme_color_override("font_focus_color", Color("#ffffff"))
    b.add_theme_stylebox_override("normal", _button_style(Color(0.13, 0.19, 0.29, 0.9)))
    b.add_theme_stylebox_override("hover", _button_style(Color(0.18, 0.26, 0.39, 0.95)))
    b.add_theme_stylebox_override("pressed", _button_style(Color(0.96, 0.5, 0.2, 0.96), Color(1, 0.8, 0.55, 0.8)))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    b.add_theme_stylebox_override("disabled", _button_style(Color(0.2, 0.2, 0.2, 0.5)))
func _label(text:String, size:int, color:Color) -> Label:
    var l:= Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l
func _build_ui() -> void:
    root = Control.new()
    root.name = "HUDRoot"
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.theme = _theme
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    joy_view = JoystickView.new()
    joy_view.radius = JOY_RADIUS
    root.add_child(joy_view)
    minimap_view = MinimapView.new()
    minimap_view.name = "Minimap"
    root.add_child(minimap_view)
    info_panel = PanelContainer.new()
    info_panel.add_theme_stylebox_override("panel", _panel_style(0.8))
    info_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(info_panel)
    var vbox:= VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 4)
    vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
    info_panel.add_child(vbox)
    title_label = _label("木叶村 · 掌上漫游", 25, Color("#ffe3bd"))
    vbox.add_child(title_label)
    var sub:= _label("纸色木叶 · 手机探索原型", 13, Color("#a9bad0"))
    vbox.add_child(sub)
    objective_label = _label("探索木叶村：发现地标 0/0", 17, Color("#ffb066"))
    vbox.add_child(objective_label)
    stats_label = _label("正在载入…", 15, Color("#e7eef8"))
    vbox.add_child(stats_label)
    var hint:= _label("左半屏拖动移动 · 右半屏拖动转视角 · 双指缩放 · 右下跳跃", 13, Color("#a9bad0"))
    vbox.add_child(hint)
    var top_right:= HBoxContainer.new()
    top_right.name = "TopRight"
    top_right.add_theme_constant_override("separation", 10)
    top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(top_right)
    settings_button = Button.new()
    settings_button.name = "SettingsButton"
    settings_button.text = "设置"
    _style_button(settings_button)
    settings_button.pressed.connect(func():settings_requested.emit())
    top_right.add_child(settings_button)
    quality_button = Button.new()
    quality_button.text = "画质：" + QUALITY_NAMES[quality_index]
    _style_button(quality_button)
    quality_button.pressed.connect(_on_quality_pressed)
    top_right.add_child(quality_button)
    reset_button = Button.new()
    reset_button.text = "重置视角"
    _style_button(reset_button)
    reset_button.pressed.connect(func():reset_camera_requested.emit())
    top_right.add_child(reset_button)
    sprint_button = Button.new()
    sprint_button.name = "SprintButton"
    sprint_button.text = "疾跑：关"
    sprint_button.toggle_mode = true
    sprint_button.button_pressed = false
    sprint_button.custom_minimum_size = Vector2(158, 68)
    _style_button(sprint_button, true)
    sprint_button.add_theme_font_size_override("font_size", 21)
    sprint_button.toggled.connect(_on_sprint_toggled)
    root.add_child(sprint_button)
    jump_button = Button.new()
    jump_button.name = "JumpButton"
    jump_button.text = "跳跃"
    jump_button.custom_minimum_size = Vector2(150, 78)
    _style_button(jump_button)
    jump_button.add_theme_font_size_override("font_size", 25)
    jump_button.add_theme_stylebox_override("normal", _button_style(Color(0.8, 0.38, 0.12, 0.93), Color(1.0, 0.76, 0.45, 0.7)))
    jump_button.add_theme_stylebox_override("hover", _button_style(Color(0.92, 0.46, 0.16, 0.97), Color(1.0, 0.84, 0.58, 0.85)))
    jump_button.pressed.connect(func():jump_requested.emit())
    root.add_child(jump_button)
    toast_panel = PanelContainer.new()
    toast_panel.add_theme_stylebox_override("panel", _panel_style(0.86, Color(0.16, 0.1, 0.05)))
    toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    toast_panel.visible = false
    toast_panel.modulate.a = 0.0
    root.add_child(toast_panel)
    toast_label = _label("发现地标", 22, Color("#ffd49a"))
    toast_panel.add_child(toast_label)
    loading_overlay = ColorRect.new()
    loading_overlay.name = "LoadingOverlay"
    loading_overlay.color = Color(0.055, 0.08, 0.125, 1.0)
    loading_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(loading_overlay)
    loading_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center:= CenterContainer.new()
    loading_overlay.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var lv:= VBoxContainer.new()
    lv.add_theme_constant_override("separation", 10)
    center.add_child(lv)
    loading_title = _label("正在载入木叶村…", 34, Color("#ffe3bd"))
    loading_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lv.add_child(loading_title)
    loading_sub = _label("正在装配街区与高度场，首次进入需要几秒", 17, Color("#a9bad0"))
    loading_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    lv.add_child(loading_sub)
    root.resized.connect(_layout)
    _layout.call_deferred()
func _layout() -> void:
    if root == null:
        return
    var sz:= root.size
    if sz.x <= 1.0 or sz.y <= 1.0:
        return
    if info_panel:
        info_panel.reset_size()
        info_panel.position = Vector2(20.0, 16.0)
    if minimap_view:
        minimap_view.position = Vector2(20.0, info_panel.position.y + info_panel.size.y + 12.0) if info_panel != null else Vector2(20.0, 16.0)
        minimap_view.size = Vector2(168.0, 168.0)
    if quality_button and reset_button:
        var top_right:Control = quality_button.get_parent()
        top_right.reset_size()
        top_right.position = Vector2(sz.x - 20.0 - top_right.size.x, 16.0)
    if jump_button:
        jump_button.reset_size()
        jump_button.position = Vector2(sz.x - 22.0 - jump_button.size.x, sz.y - 22.0 - jump_button.size.y)
    if sprint_button:
        sprint_button.reset_size()
        var jump_left:float = jump_button.position.x if jump_button != null else sz.x - 22.0
        sprint_button.position = Vector2(jump_left - 12.0 - sprint_button.size.x, sz.y - 22.0 - sprint_button.size.y)
    if toast_panel:
        toast_panel.reset_size()
        toast_panel.position = Vector2((sz.x - toast_panel.size.x) * 0.5, sz.y * 0.7)
func update_minimap(player_blender:Vector2, yaw_rad:float, markers:Array =[]) -> void:
    if minimap_view == null:
        return
    minimap_view.set_markers(markers)
    minimap_view.set_player(player_blender, yaw_rad)
func set_minimap_enabled(enabled:bool) -> void:
    if minimap_view != null:
        minimap_view.visible = enabled
func set_minimap_markers(markers:Array) -> void:
    if minimap_view != null:
        minimap_view.set_markers(markers)
func update_minimap_blender(pos:Vector2, yaw_rad:float, markers:Array =[]) -> void:
    update_minimap(pos, yaw_rad, markers)
func set_minimap_bounds(mn:Vector2, mx:Vector2) -> void:
    if minimap_view != null:
        minimap_view.world_min = mn
        minimap_view.world_max = mx
        minimap_view.queue_redraw()
func set_minimap_terrain(t) -> void:
    if minimap_view != null:
        minimap_view.set_terrain(t)
func get_minimap_center() -> Vector2:
    if minimap_view == null:
        return Vector2(-2000.0, -2000.0)
    return minimap_view.position + minimap_view.size * 0.5
func get_minimap_radius() -> float:
    return 84.0
func get_minimap_lower_y() -> float:
    return get_minimap_center().y + get_minimap_radius()
func set_quality_index(index:int) -> void:
    quality_index = clampi(index, 0, QUALITY_NAMES.size() - 1)
    if quality_button:
        quality_button.text = "画质：" + QUALITY_NAMES[quality_index]
        _layout.call_deferred()
func set_sprint_enabled(enabled:bool) -> void:
    sprint_on = enabled
    if sprint_button:
        if sprint_button.button_pressed != enabled:
            sprint_button.set_pressed_no_signal(enabled)
        sprint_button.text = "疾跑：开" if enabled else "疾跑：关"
func _on_sprint_toggled(pressed:bool) -> void:
    sprint_on = pressed
    sprint_button.text = "疾跑：开" if pressed else "疾跑：关"
    _layout.call_deferred()
    sprint_changed.emit(pressed)
func _on_quality_pressed() -> void:
    quality_index =(quality_index + 1) % QUALITY_NAMES.size()
    set_quality_index(quality_index)
    quality_changed.emit(quality_index, QUALITY_NAMES[quality_index])
func update_stats(text:String) -> void:
    if stats_label and stats_label.text != text:
        stats_label.text = text
        _layout.call_deferred()
func update_objective(found:int, total:int) -> void:
    if objective_label:
        objective_label.text = "探索木叶村：发现地标 %d/%d" %[found, total]
func show_toast(text:String, duration:= 2.2) -> void:
    if toast_panel == null:
        return
    toast_label.text = text
    toast_panel.visible = true
    toast_panel.modulate.a = 1.0
    toast_panel.reset_size()
    _layout.call_deferred()
    if _toast_tween != null and _toast_tween.is_valid():
        _toast_tween.kill()
    _toast_tween = create_tween()
    _toast_tween.tween_interval(duration)
    _toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.45)
    _toast_tween.tween_callback(func():toast_panel.visible = false)
func show_loading(title_text:= "正在载入木叶村…", sub_text:= "") -> void:
    if loading_overlay == null:
        return
    loading_title.text = title_text
    if sub_text != "":
        loading_sub.text = sub_text
    loading_overlay.visible = true
func hide_loading() -> void:
    if loading_overlay:
        loading_overlay.visible = false
func show_joystick(base:Vector2, vector:Vector2) -> void:
    if joy_view:
        joy_view.show_joystick(base, vector)
func hide_joystick() -> void:
    if joy_view:
        joy_view.hide_joystick()
func is_over_button(pos:Vector2) -> bool:
    for b in[quality_button, reset_button, sprint_button, jump_button, settings_button]:
        if b != null and is_instance_valid(b) and b.visible and b.get_global_rect().has_point(pos):
            return true
    return false
func block_buttons(blocked:bool) -> void:
    for b in[quality_button, reset_button, sprint_button, jump_button, settings_button]:
        if b != null and is_instance_valid(b):
            b.mouse_filter = Control.MOUSE_FILTER_IGNORE if blocked else Control.MOUSE_FILTER_STOP
