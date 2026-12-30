extends Control
var cut = null
var font_cn:SystemFont
var font_title:SystemFont
var font_bold:SystemFont
var _pulse:= 0.0
func _ready() -> void:
    name = "DevaCutsceneOverlay"
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    process_mode = Node.PROCESS_MODE_ALWAYS
    _ensure_fonts()
    set_process(true)
func _ensure_fonts() -> void:
    font_cn = SystemFont.new()
    font_cn.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "Source Han Sans SC", "SimHei", "Arial Unicode MS"])
    font_bold = SystemFont.new()
    font_bold.font_names = font_cn.font_names
    font_bold.font_weight = 700
    font_title = SystemFont.new()
    font_title.font_names = PackedStringArray(["STZhongsong", "Songti SC", "SimSun", "Noto Serif CJK SC", "Source Han Serif SC", "STSong", "Microsoft YaHei"])
    font_title.font_weight = 700
func _process(delta:float) -> void:
    _pulse += delta
    if cut == null:
        return
    var r:= get_viewport_rect()
    if size != r.size:
        size = r.size
        position = Vector2.ZERO
    queue_redraw()
func _draw() -> void:
    if cut == null:
        return
    var t:float = float(cut.t)
    var dur:float = float(cut.duration)
    var impact:float = float(cut.impact_time)
    var dt:float = t - impact
    var W:= size.x
    var H:= size.y
    if W < 10.0 or H < 10.0:
        return
    var night:float = clampf(float(cut.night), 0.0, 1.0)
    var ui_a:float = clampf((t - 0.12) / 0.65, 0.0, 1.0) * clampf((dur - t) / 0.55, 0.0, 1.0)
    draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.02, 0.1, 0.04 * night + 0.02))
    _vignette(Color(0.0, 0.0, 0.02, 0.24 + 0.16 * night))
    if bool(cut.pain_on_screen) and bool(cut.overlay_ripple):
        var p_head:Vector2 = cut.pain_head_screen
        var visible_k:float = 1.0
        if t < 1.0:
            visible_k = clampf(t / 1.0, 0.0, 1.0)
        if dt > 0.0:
            visible_k *= clampf(1.0 - dt / 2.6, 0.0, 1.0)
        if visible_k > 0.02:
            _rinnegan_ripple(p_head, W, H, t, visible_k, night)
    var charge:float = clampf(float(cut.charge), 0.0, 1.0)
    if charge > 0.01 and dt < 0.03 and bool(cut.pain_on_screen):
        _charge_fx(cut.pain_hand_screen, W, H, charge, t)
    if dt > 0.0 and dt < 7.5:
        _dust_fx(W, H, dt, t)
    if dt >= -0.02:
        _shockwave_fx(W, H, dt, t)
    var bar_h:float = minf(H * 0.108, 86.0) * ui_a
    if bar_h > 0.5:
        draw_rect(Rect2(0, 0, W, bar_h), Color(0.0, 0.0, 0.0, 0.94))
        draw_rect(Rect2(0, H - bar_h, W, bar_h), Color(0.0, 0.0, 0.0, 0.94))
    var sub:String = str(cut.subtitle_text)
    var sub_a:float = clampf(float(cut.subtitle_alpha), 0.0, 1.0)
    if sub != "" and sub_a > 0.01:
        var fs:int = int(clampf(W * 0.031, 22.0, 36.0))
        if bool(cut.subtitle_big):
            fs = int(clampf(W * 0.043, 28.0, 48.0))
        var y:float = H - bar_h - 36.0
        _text_center(font_bold if bool(cut.subtitle_big) else font_cn, y, sub, fs, Color(0.96, 0.92, 0.88, sub_a))
    if dt >= 0.0 and dt < 2.4:
        var ta:float = clampf(1.0 -(dt - 1.5) / 0.8, 0.0, 1.0)
        var grow:float = clampf(dt / 0.22, 0.0, 1.0)
        var fs2:int = int(clampf(W * 0.082, 52.0, 104.0) *(0.86 + 0.14 * grow))
        var ty:float = H * 0.36
        _text_center(font_title, ty, "超 ・ 神 罗 天 征", fs2, Color(0.98, 0.93, 0.86, ta), Color(0.35, 0.1, 0.3, 0.7 * ta), 10)
        var fs3:int = int(clampf(W * 0.024, 18.0, 28.0))
        _text_center(font_bold, ty + fs2 * 0.72, "天 道 · 佩 恩", fs3, Color(0.8, 0.58, 1.0, ta * 0.95))
    var intro_a:float = clampf(1.0 - t / 1.0, 0.0, 1.0)
    var outro_a:float = clampf((t -(dur - 0.85)) / 0.5, 0.0, 1.0)
    var black_a:float = maxf(intro_a, outro_a)
    if dt >= 0.0:
        var fl:float = exp(- dt / 0.11) * 0.92 + exp(- dt / 0.42) * 0.12
        fl = clampf(fl, 0.0, 0.96)
        if fl > 0.01:
            draw_rect(Rect2(0, 0, W, H), Color(0.98, 0.94, 1.0, fl))
    if black_a > 0.005:
        draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.005, 0.02, black_a))
func _text_center(font:Font, baseline:float, text:String, fs:int, color:Color, outline_color:Color = Color(0.0, 0.0, 0.0, 0.65), outline_px:int = -1) -> void:
    if fs <= 0:
        return
    var w:float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
    var pos:= Vector2((size.x - w) * 0.5, baseline)
    var opx:int = outline_px if outline_px > 0 else maxi(3, int(round(float(fs) * 0.14)))
    draw_string_outline(font, pos + Vector2(1.5, 2.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, opx + 2, Color(0.0, 0.0, 0.0, 0.45 * color.a))
    draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, opx, outline_color)
    draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
func _vignette(col:Color) -> void:
    var W:= size.x
    var H:= size.y
    var bands:= 10
    for i in bands:
        var f:float = float(i + 1) / float(bands)
        var a:float = col.a * f * f
        var c:= Color(col.r, col.g, col.b, a)
        var dx:float = W * 0.055 * f
        var dy:float = H * 0.075 * f
        draw_rect(Rect2(0.0, H * 0.15 *(1.0 - f), W, H * 0.15 * f + 1.0), c)
        draw_rect(Rect2(0.0, H - H * 0.18 *(1.0 - f), W, H * 0.18 * f + 1.0), c)
        draw_rect(Rect2(0.0, 0.0, dx, H), c)
        draw_rect(Rect2(W - dx, 0.0, dx, H), c)
func _ring(center:Vector2, radius:float, color:Color, width:float, segments:int = 72) -> void:
    if radius < 0.5 or color.a <= 0.004:
        return
    draw_arc(center, radius, 0.0, TAU, segments, color, width, true)
func _glow(center:Vector2, radius:float, color:Color, strength:float) -> void:
    if radius < 0.5 or strength <= 0.004:
        return
    var layers:= 9
    for i in range(layers, 0, -1):
        var f:float = float(i) / float(layers)
        draw_circle(center, radius * f, Color(color.r, color.g, color.b, color.a * strength *(1.0 - f * 0.86)))
func _ellipse_pts(center:Vector2, rx:float, ry:float, n:int = 48) -> PackedVector2Array:
    var pts:= PackedVector2Array()
    for i in n + 1:
        var a:= TAU * float(i) / float(n)
        pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
    return pts
func _rinnegan_ripple(c:Vector2, W:float, H:float, t:float, k:float, night:float) -> void:
    _glow(c, minf(W, H) * 0.42, Color(0.34, 0.12, 0.55), 0.2 * k *(0.55 + 0.45 * night))
    var base:float = minf(W, H) * 0.105
    for i in 7:
        var ph:float = t * 0.38 + float(i) * 0.19
        var rr:float = base *(1.0 + float(i) * 0.62 + 0.08 * sin(ph * 2.0))
        var a:float =(0.34 - float(i) * 0.036) * k *(0.65 + 0.35 * sin(ph * 1.7 + 0.7))
        var col:= Color(0.72, 0.52, 1.0, maxf(0.0, a))
        _ring(c, rr, col, 5.0 - float(i) * 0.35, 80)
        _ring(c, rr + 10.0, Color(0.92, 0.82, 1.0, maxf(0.0, a * 0.35)), 2.0, 80)
    if k > 0.2:
        for j in 9:
            var ang:float = t * 0.5 + float(j) * TAU / 9.0
            var rr2:float = base * 4.9
            var p:= c + Vector2(cos(ang), sin(ang) * 0.62) * rr2
            if p.x > -40.0 and p.x < W + 40.0 and p.y > -40.0 and p.y < H + 40.0:
                draw_circle(p, 4.5 + 1.2 * sin(t * 2.0 + float(j)), Color(0.82, 0.68, 1.0, 0.34 * k))
    var flare:float = base *(3.4 + 0.5 * sin(t * 1.2))
    draw_line(c + Vector2(- flare, 0), c + Vector2(flare, 0), Color(0.78, 0.62, 1.0, 0.1 * k), 14.0, true)
    draw_line(c + Vector2(0, - flare * 0.7), c + Vector2(0, flare * 0.7), Color(0.78, 0.62, 1.0, 0.1 * k), 14.0, true)
func _charge_fx(c:Vector2, W:float, H:float, charge:float, t:float) -> void:
    var max_r:float = minf(W, H) * 0.14
    for i in 34:
        var seed_v:float = float(i) * 12.9898
        var ang:float = fmod(seed_v, TAU)
        var speed:float = 0.65 + 0.55 * fmod(seed_v * 0.37, 1.0)
        var prog:float = fmod(t * speed + fmod(seed_v * 0.71, 1.0), 1.0)
        var d0:float = max_r *(3.3 *(1.0 - prog) + 0.9)
        var d1:float = maxf(8.0, d0 - 34.0 - 44.0 * charge)
        var p0:= c + Vector2(cos(ang), sin(ang)) * d0
        var p1:= c + Vector2(cos(ang), sin(ang)) * d1
        var a:float = 0.55 * charge *(0.45 + 0.55 * prog)
        var col:= Color(0.86, 0.78, 1.0, a) if i % 3 != 0 else Color(0.62, 0.42, 1.0, a)
        draw_line(p0, p1, col, 2.0 + 2.0 * charge, true)
        if i % 5 == 0:
            draw_circle(p0, 2.6 + 2.0 * charge, col)
    var pulse:float = 0.85 + 0.15 * sin(t * 22.0)
    var orb_r:float = max_r *(0.06 + 0.42 * charge * charge) * pulse
    _glow(c, orb_r * 2.0, Color(0.48, 0.24, 0.92), 0.5 * charge)
    _glow(c, orb_r * 1.2, Color(0.78, 0.62, 1.0), 0.72 * charge)
    _glow(c, orb_r * 0.65, Color(1.0, 0.97, 1.0), 0.95 * charge)
    for i in 3:
        var rr:float = orb_r *(1.7 + 0.45 * i) + 6.0 * sin(t * 9.0 + i)
        _ring(c, rr, Color(0.88, 0.76, 1.0, 0.38 * charge), 3.0, 48)
    if charge > 0.86:
        var k:float =(charge - 0.86) / 0.14
        _ring(c, max_r *(0.6 + 2.2 * k), Color(0.96, 0.9, 1.0, 0.55 *(1.0 - k * 0.6)), 4.0, 72)
func _shockwave_fx(W:float, H:float, dt:float, _t:float) -> void:
    if dt < 0.0:
        dt = 0.0
    var c:Vector2 = cut.pain_center_screen if bool(cut.pain_on_screen) else Vector2(W * 0.5, H * 0.4)
    var diag:float = sqrt(W * W + H * H)
    var k:float = clampf(dt / 1.35, 0.0, 1.0)
    var fade:float = clampf(1.0 - k, 0.0, 1.0)
    if dt < 0.9:
        var a0:float = clampf(1.0 - dt / 0.9, 0.0, 1.0)
        _glow(c, diag *(0.06 + 0.3 * clampf(dt / 0.35, 0.0, 1.0)), Color(1.0, 0.98, 1.0), 0.95 * a0)
        _glow(c, diag *(0.1 + 0.42 * clampf(dt / 0.55, 0.0, 1.0)), Color(0.62, 0.38, 1.0), 0.55 * a0)
    var rays:int = 36
    for i in rays:
        var ang:float = float(i) * TAU / float(rays) + 0.035 * sin(float(i) * 7.3)
        var inner:float = diag *(0.1 + 0.26 * k)
        var outer:float = diag *(0.28 + 0.62 * k)
        if i % 2 == 0:
            inner = diag *(0.16 + 0.38 * k)
            outer = diag *(0.36 + 0.68 * k)
        var a1:float = 0.86 * fade * fade
        var p0:= c + Vector2(cos(ang), sin(ang)) * inner
        var p1:= c + Vector2(cos(ang), sin(ang)) * outer
        draw_line(p0, p1, Color(0.98, 0.93, 1.0, a1), 5.0 + 4.0 * fade, true)
        draw_line(p0, p1, Color(0.64, 0.42, 1.0, a1 * 0.7), 12.0 * fade + 4.0, true)
    for j in 4:
        var kk:float = clampf(dt /(0.85 + 0.2 * float(j)), 0.0, 1.0)
        if kk <= 0.0:
            continue
        var ease_k:float = 1.0 - pow(1.0 - kk, 2.6)
        var rr:float = diag *(0.045 + 0.68 * ease_k) *(1.0 + 0.1 * float(j))
        var aa:float =(1.0 - kk) *(1.0 - kk) * 0.95
        var cols:=[Color(1.0, 0.99, 1.0, aa), Color(0.86, 0.72, 1.0, aa * 0.92), Color(0.56, 0.34, 0.96, aa * 0.86), Color(0.92, 0.88, 1.0, aa * 0.7)]
        var wd:float =(44.0 *(1.0 - kk) + 6.0) if j == 0 else(20.0 *(1.0 - kk) + 2.0)
        _ring(c, rr, cols[j], wd, 96)
    for j in 2:
        var k2:float = clampf(dt /(1.05 + 0.28 * float(j)), 0.0, 1.0)
        var rx:float = diag *(0.1 + 0.76 * k2)
        var ry:float = H *(0.035 + 0.24 * k2)
        var col:= Color(0.86, 0.72, 1.0, 0.5 *(1.0 - k2) *(1.0 - k2))
        draw_polyline(_ellipse_pts(Vector2(c.x, minf(H * 0.78, c.y + H * 0.2)), rx, ry, 60), col, 6.0, true)
func _dust_fx(W:float, H:float, dt:float, t:float) -> void:
    var appear:float = clampf(dt / 0.55, 0.0, 1.0)
    var fade:float = clampf(1.0 -(dt - 4.5) / 3.0, 0.0, 1.0)
    var strength:float = appear * fade
    if strength <= 0.01:
        return
    var horizon_y:float = H * 0.62
    for i in 5:
        var f:float = float(i + 1) / 5.0
        draw_rect(Rect2(0.0, horizon_y - H * 0.11 * f, W, H * 0.11 * f + 1.0), Color(0.62, 0.25, 0.12, 0.035 * strength *(1.0 - f * 0.5)))
    for i in 34:
        var s1:float = fmod(float(i) * 17.31, 1.0)
        var s2:float = fmod(float(i) * 7.17 + 0.23, 1.0)
        var s3:float = fmod(float(i) * 3.91 + 0.51, 1.0)
        var rise:float = 1.0 - exp(- dt *(0.22 + 0.28 * s1))
        var x:float = W *(0.02 + 0.96 * s2) + sin(t *(0.35 + 0.3 * s3) + float(i)) * W * 0.045 *(0.35 + rise)
        var base_y:float = H *(0.7 + 0.24 * s3)
        var y:float = base_y + H *(0.07 + 0.22 * s1) * rise + H * 0.2 * s1 * clampf(dt / 4.0, 0.0, 1.0) *(1.0 - rise * 0.3)
        var rad:float =(H *(0.06 + 0.11 * s3) + H * 0.1 * rise) *(0.8 + 0.3 * sin(t * 1.1 + float(i)))
        var warm:float = 0.3 + 0.25 * s2
        var col:= Color(0.56 + 0.14 * warm, 0.45 + 0.09 * warm, 0.4 + 0.06 * warm, 0.15 * strength *(0.45 + 0.55 *(1.0 - s3)))
        draw_circle(Vector2(x, y), rad, col)
        draw_circle(Vector2(x - rad * 0.3, y - rad * 0.25), rad * 0.62, Color(0.72, 0.64, 0.6, 0.08 * strength))
    for i in 26:
        var s1:float = fmod(float(i) * 9.73 + 0.11, 1.0)
        var s2:float = fmod(float(i) * 4.37 + 0.67, 1.0)
        var x:float = W * s1 + sin(t * 0.8 + float(i)) * 26.0
        var y:float = H *(0.3 + 0.55 * s2) + H * 0.16 * clampf(dt / 4.0, 0.0, 1.0) + sin(t * 1.3 + float(i) * 2.0) * 16.0
        var a:float = strength *(0.35 + 0.55 * s2) *(0.55 + 0.45 * sin(t * 5.0 + float(i) * 1.7))
        draw_circle(Vector2(x, y), 2.0 + 2.5 * s1, Color(1.0, 0.62, 0.32, maxf(0.0, a)))
        draw_circle(Vector2(x, y), 6.0 + 4.0 * s1, Color(1.0, 0.42, 0.2, maxf(0.0, a * 0.18)))
