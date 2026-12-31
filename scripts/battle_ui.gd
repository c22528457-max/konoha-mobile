extends CanvasLayer
signal attack_pressed
signal skill_pressed
signal ult_pressed
signal ult_hold
signal jump_pressed
signal skill_aimed(drag:Vector2)
signal ult_aimed(drag:Vector2)
signal pause_pressed
signal resume_pressed
signal restart_pressed
signal change_hero_pressed
signal title_pressed
signal upgrade_picked(index:int)
const PX2M:= 0.025
const MAP_ANCHOR_PX:= Vector2(360.0, 700.0)
const VIEW_W:= 720.0
const SCREEN_W:= 1280.0
const SCREEN_H:= 720.0
const COL_BG:= Color("#0b131b")
const COL_CREAM:= Color("#f4ead8")
const COL_MUTED:= Color("#a9b6ba")
const COL_GOLD:= Color("#e8b25d")
const COL_GOLD_DIM:= Color("#9d7b49")
const COL_VERMILION:= Color("#d85f36")
const COL_VERMILION_HI:= Color("#ef7c4d")
const COL_VERMILION_DARK:= Color("#ad4726")
const COL_RED:= Color("#e85a4a")
const COL_GREEN:= Color("#6fcf8f")
const COL_PINK:= Color("#f08ab4")
const COL_PURPLE:= Color("#b58cff")
const COL_CYAN:= Color("#8fd8ff")
const HERO_NAMES:={"naruto":"漩涡鸣人", "sasuke":"宇智波佐助", "sakura":"春野樱", "madara":"宇智波斑"}
const HERO_TIPS:={
    "naruto":"影分身会吸引通灵兽仇恨 · 大螺旋丸自动锁定最近敌人并清场",
    "sasuke":"拖动「技 / 奥」按钮可精确选点 · 麒麟落点固定，可打提前量",
    "sakura":"没有近身目标时自动蓄力 · 认真一拳蓄力期间无敌 · 樱花跃可穿怪",
    "madara":"短按奥义=天碍震星，长按 0.5 秒=完全体须佐（进入后 普攻=双刀横斩 / 技=双刀地裂斩）· 致死自动秽土转生",
}
const HERO_BTN:={
    "naruto":{"skill":"影分身", "ult":"大螺旋丸"},
    "sasuke":{"skill":"豪火球", "ult":"千鸟麒麟"},
    "sakura":{"skill":"樱花跃", "ult":"认真一拳"},
    "madara":{"skill":"半身须佐", "ult":"天碍/须佐"},
}
const UPGRADE_LOOK:={
    "atk":{"g":"攻", "c":Color("#f08a4b")}, "spd":{"g":"速", "c":Color("#f0b35a")},
    "rng":{"g":"范", "c":Color("#e8c46a")}, "multi":{"g":"多", "c":Color("#e8b25d")},
    "skdmg":{"g":"奥", "c":Color("#e271a4")}, "skrad":{"g":"域", "c":Color("#d98ac0")},
    "skcd":{"g":"冷", "c":Color("#8fb8e8")}, "hp":{"g":"命", "c":Color("#7fcf9a")},
    "heal":{"g":"愈", "c":Color("#8fd6a8")}, "pick":{"g":"吸", "c":Color("#8fc7e8")},
    "xp":{"g":"经", "c":Color("#b8a6ef")}, "spd2":{"g":"移", "c":Color("#93d0c8")},
    "shadow":{"g":"影", "c":Color("#b08cff")},
}
var font_sans:SystemFont
var font_bold:SystemFont
var font_title:SystemFont
var font_mono:SystemFont
var _rules = null
var _camera_rig = null
var _cam:Camera3D = null
var _terrain = null
var _anchor:= Vector3.ZERO
var _hero_id:= "naruto"
var _hero_color:= COL_GOLD
var _active:= false
var _paused:= false
var _input_accept:= true
var _built:= false
var _mobile_hint:= false
var root:Control
var _world_canvas:WorldCanvas
var _top_canvas:TopCanvas
var _controls:Control
var _joystick:JoystickView
var _btn_attack:ActionButton
var _btn_skill:ActionButton
var _btn_ult:ActionButton
var _btn_jump:ActionButton
var _pause_btn:Button
var _upgrade_overlay:Control
var _upgrade_cards:Array[Button] =[]
var _upgrade_glyph:Array[Label] =[]
var _upgrade_name:Array[Label] =[]
var _upgrade_lv:Array[Label] =[]
var _upgrade_desc:Array[Label] =[]
var _upgrade_key:Array[Label] =[]
var _upgrade_title:Label
var _upgrade_sub:Label
var _upgrade_sig:= ""
var _levelup_open_t:= 0.0
var _pause_overlay:Control
var _pause_sub:Label
var _result_overlay:Control
var _result_title:Label
var _result_sub:Label
var _result_stats:Array[Label] =[]
var _result_panel:PanelContainer
var _result_delay:= 0.0
var _result_visible:= false
var _result_mode:= ""
var _ring_style:={}
var sakura_ult_phase:= ""
var sakura_ult_dir:= Vector2.ZERO
var sakura_ult_range:= 780.0
var sakura_ult_half:= 84.0
var kirin_active:= false
var kirin_pos:= Vector2.ZERO
var kirin_radius:= 330.0
var kirin_left:= 0.0
var kirin_total:= 3.0
var kirin_age:= 0.0
var meteor_active:= false
var meteor_left:= 0.0
var meteor_total:= 5.0
var susanoo_left:= 0.0
var reborn_used:= false
var dash_state_now:Dictionary ={}
var charging_now:= false
var charge_now:= 0.0
var _joystick_vec:= Vector2.ZERO
var _dmg:Array[Dictionary] =[]
var _rings:Array[Dictionary] =[]
var _warn_circles:Array[Dictionary] =[]
var _slashes:Array[Dictionary] =[]
var _bolts:Array[Dictionary] =[]
var _pain_fx:Array[Dictionary] =[]
var _preta_active:= 0.0
var _preta_pos:= Vector2.ZERO
var _preta_radius:= 270.0
var _banner_text:= ""
var _banner_t:= 0.0
var _banner_total:= 0.0
var _banner_kind:= "info"
var _boss_intro_t:= 0.0
var _boss_intro_total:= 2.4
var _boss_intro_name:= ""
var _boss_intro_index:= 0
var _alert_text:= ""
var _alert_t:= 0.0
var _flash_t:= 0.0
var _flash_total:= 0.0
var _flash_color:= Color.WHITE
var _hurt_t:= 0.0
var _hurt_total:= 0.3
var _aim_kind:= ""
var _aim_start:= Vector2.ZERO
var _aim_current:= Vector2.ZERO
var _aim_touch_index:= -1
var _ult_hold_t:= 0.0
var _ult_hold_fired:= false
var _hold_limit:= 0.5
var _screen_size:= Vector2(1280, 720)
var _time:= 0.0
func _ready() -> void:
    layer = 30
    set_process(true)
    set_process_input(true)
    _ensure_fonts()
    _ensure_built()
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
    _ensure_fonts()
    _ring_style ={
        "panel":_flat(Color(0.035, 0.052, 0.07, 0.86), 14, Color(0.91, 0.72, 0.44, 0.32), 1, 14.0, 10.0, 8),
        "panel_dark":_flat(Color(0.028, 0.04, 0.055, 0.92), 12, Color(0.91, 0.72, 0.44, 0.24), 1, 10.0, 8.0, 6),
        "pill":_flat(Color(0.028, 0.038, 0.05, 0.86), 16, Color(0.91, 0.72, 0.44, 0.42), 1, 12.0, 5.0, 5),
        "boss":_flat(Color(0.075, 0.03, 0.028, 0.92), 14, Color(0.92, 0.48, 0.34, 0.72), 1, 18.0, 10.0, 12),
        "boss_final":_flat(Color(0.095, 0.026, 0.03, 0.95), 14, Color(0.98, 0.76, 0.42, 0.92), 2, 18.0, 10.0, 14),
        "card":_flat(Color(0.052, 0.072, 0.094, 0.98), 18, Color(0.91, 0.72, 0.44, 0.42), 1, 22.0, 18.0, 16),
        "intro_band":_flat(Color(0.07, 0.02, 0.018, 0.88), 0, Color(0.93, 0.66, 0.38, 0.55), 0, 0.0, 0.0, 10),
        "tip":_flat(Color(0.022, 0.034, 0.048, 0.68), 12, Color(0.91, 0.72, 0.44, 0.2), 1, 0.0, 0.0),
    }
    root = Control.new()
    root.name = "BattleUI"
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    _world_canvas = WorldCanvas.new()
    _world_canvas.name = "WorldCanvas"
    _world_canvas.ui = self
    _world_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _world_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(_world_canvas)
    _top_canvas = TopCanvas.new()
    _top_canvas.name = "TopCanvas"
    _top_canvas.ui = self
    _top_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _top_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(_top_canvas)
    _controls = Control.new()
    _controls.name = "Controls"
    _controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(_controls)
    _joystick = JoystickView.new()
    _joystick.name = "Joystick"
    _joystick.ui_owner = self
    _joystick.anchor_left = 0.0
    _joystick.anchor_top = 1.0
    _joystick.anchor_right = 0.0
    _joystick.anchor_bottom = 1.0
    _joystick.offset_left = 18.0
    _joystick.offset_top = -282.0
    _joystick.offset_right = 282.0
    _joystick.offset_bottom = -18.0
    _controls.add_child(_joystick)
    _joystick.vector_changed.connect(_on_joystick_changed)
    _btn_ult = _make_action_button("ult", 54.0, 108.0, 110.0, "奥", "奥义", "L", COL_VERMILION_HI)
    _btn_skill = _make_action_button("skill", 42.0, 232.0, 100.0, "技", "技能", "K", COL_GOLD)
    _btn_attack = _make_action_button("attack", 38.0, 108.0, 230.0, "攻", "普攻", "J", COL_GOLD)
    _btn_jump = _make_action_button("jump", 36.0, 236.0, 212.0, "跃", "跳跃", "Space", Color("#8fc7e8"))
    _pause_btn = Button.new()
    _pause_btn.name = "PauseButton"
    _pause_btn.text = "暂停 Esc"
    _pause_btn.focus_mode = Control.FOCUS_NONE
    _pause_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    _pause_btn.anchor_left = 1.0
    _pause_btn.anchor_top = 0.0
    _pause_btn.anchor_right = 1.0
    _pause_btn.anchor_bottom = 0.0
    _pause_btn.offset_left = -128.0
    _pause_btn.offset_top = 14.0
    _pause_btn.offset_right = -18.0
    _pause_btn.offset_bottom = 58.0
    _style_small_button(_pause_btn)
    _pause_btn.pressed.connect(func():pause_pressed.emit())
    _controls.add_child(_pause_btn)
    _build_upgrade_overlay()
    _build_pause_overlay()
    _build_result_overlay()
    visible = _active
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
        sb.shadow_color = Color(0, 0, 0, 0.38)
        sb.shadow_size = shadow
        sb.shadow_offset = Vector2(0, 5)
    return sb
func _style_small_button(b:Button, primary:bool = false) -> void:
    b.focus_mode = Control.FOCUS_NONE
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    b.add_theme_font_override("font", font_bold if primary else font_sans)
    b.add_theme_font_size_override("font_size", 17 if primary else 14)
    var radius:= 11
    if primary:
        b.add_theme_stylebox_override("normal", _flat(COL_VERMILION, radius, Color("#f3a473"), 1, 22.0, 10.0, 6))
        b.add_theme_stylebox_override("hover", _flat(COL_VERMILION_HI, radius, Color("#ffd1a6"), 1, 22.0, 10.0, 8))
        b.add_theme_stylebox_override("pressed", _flat(COL_VERMILION_DARK, radius, COL_VERMILION, 1, 22.0, 10.0))
        b.add_theme_stylebox_override("disabled", _flat(Color(0.16, 0.17, 0.18, 0.7), radius, Color.TRANSPARENT, 0, 22.0, 10.0))
        b.add_theme_color_override("font_color", Color("#fff8ed"))
        b.add_theme_color_override("font_hover_color", Color.WHITE)
        b.add_theme_color_override("font_pressed_color", Color("#ffe9d7"))
        b.add_theme_color_override("font_disabled_color", Color(0.6, 0.62, 0.63, 0.8))
    else:
        b.add_theme_stylebox_override("normal", _flat(Color(0.045, 0.064, 0.085, 0.82), radius, Color(0.91, 0.72, 0.44, 0.42), 1, 16.0, 9.0, 4))
        b.add_theme_stylebox_override("hover", _flat(Color(0.095, 0.125, 0.155, 0.96), radius, Color(0.93, 0.76, 0.49, 0.82), 1, 16.0, 9.0, 6))
        b.add_theme_stylebox_override("pressed", _flat(Color(0.22, 0.15, 0.1, 0.96), radius, COL_GOLD, 1, 16.0, 9.0))
        b.add_theme_stylebox_override("disabled", _flat(Color(0.08, 0.09, 0.1, 0.6), radius, Color(0.5, 0.5, 0.5, 0.3), 1, 16.0, 9.0))
        b.add_theme_color_override("font_color", COL_CREAM)
        b.add_theme_color_override("font_hover_color", Color("#fff5e1"))
        b.add_theme_color_override("font_pressed_color", COL_GOLD)
        b.add_theme_color_override("font_disabled_color", Color(0.58, 0.6, 0.61, 0.85))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
func _make_action_button(kind:String, r:float, cx:float, cy:float, icon_text:String, label_text:String, key_text:String, accent:Color) -> ActionButton:
    var b:= ActionButton.new()
    b.name = "Btn_" + kind
    b.kind = kind
    b.radius = r
    b.icon_text = icon_text
    b.name_text = label_text
    b.key_text = key_text
    b.accent = accent
    b.font_bold = font_bold
    b.font_sans = font_sans
    b.font_mono = font_mono
    b.custom_minimum_size = Vector2(r * 2.0 + 16.0, r * 2.0 + 16.0)
    b.size = b.custom_minimum_size
    b.anchor_left = 1.0
    b.anchor_top = 1.0
    b.anchor_right = 1.0
    b.anchor_bottom = 1.0
    var half:= r + 10.0
    b.offset_left = - cx - half
    b.offset_right = - cx + half
    b.offset_top = - cy - half
    b.offset_bottom = - cy + half
    b.pressed_down.connect(_on_action_down.bind(kind))
    b.released.connect(_on_action_up.bind(kind))
    _controls.add_child(b)
    return b
func open_battle(rules, camera_rig, terrain, anchor:Vector3, hero_id:String, mobile_hint:bool = false) -> void:
    _ensure_fonts()
    _ensure_built()
    _rules = rules
    _camera_rig = camera_rig
    _terrain = terrain
    _anchor = anchor
    _hero_id = hero_id if HERO_NAMES.has(hero_id) else "naruto"
    _mobile_hint = mobile_hint
    _cam = null
    if _camera_rig != null and _camera_rig.has_method("get_camera"):
        _cam = _camera_rig.get_camera()
    _active = true
    visible = true
    _paused = false
    _result_visible = false
    _result_mode = ""
    _result_delay = 0.0
    _input_accept = true
    _joystick.locked = false
    _reset_transients()
    _upgrade_overlay.visible = false
    _pause_overlay.visible = false
    _result_overlay.visible = false
    _upgrade_sig = ""
    _levelup_open_t = 0.0
    _apply_hero_ui()
    _joystick.reset_stick()
    _cancel_aim()
    _update_screen_size()
    visible = true
func close_battle() -> void:
    _active = false
    visible = false
    _paused = false
    _result_visible = false
    _upgrade_overlay.visible = false
    _pause_overlay.visible = false
    _result_overlay.visible = false
    _joystick.reset_stick()
    _cancel_aim()
    _rules = null
    _camera_rig = null
    _cam = null
    _reset_transients()
func set_anchor(anchor:Vector3) -> void:
    _anchor = anchor
func set_hero(hero_id:String) -> void:
    _hero_id = hero_id if HERO_NAMES.has(hero_id) else "naruto"
    _apply_hero_ui()
func get_joystick_vec() -> Vector2:
    if not _active or not _input_accept:
        return Vector2.ZERO
    return _joystick_vec
func reset_joystick() -> void:
    if _joystick != null:
        _joystick.reset_stick()
func set_paused(p:bool) -> void:
    _paused = p
    if p:
        reset_joystick()
        _cancel_aim()
        if _rules != null and _rules.mode == "play":
            _refresh_pause_texts()
            _pause_overlay.visible = true
    else:
        _pause_overlay.visible = false
func is_paused() -> bool:
    return _paused
func is_any_overlay_open() -> bool:
    return _upgrade_overlay.visible or _pause_overlay.visible or _result_overlay.visible
func handle_event(kind:String, data:Dictionary) -> void:
    match kind:
        "banner":
            _banner_text = str(data.get("text", ""))
            _banner_t = float(data.get("t", 0.0))
            _banner_total = maxf(0.01, _banner_t)
            _banner_kind = str(data.get("kind", "info"))
        "damage_number":
            _add_damage_number(data)
        "explosion":
            _on_explosion(data)
        "screen_flash":
            _flash_total = maxf(0.05, float(data.get("duration", 0.24)))
            _flash_t = _flash_total
            _flash_color = Color(1.0, 0.97, 0.9, 0.82)
        "screen_shake":
            pass
        "boss_spawn":
            _boss_intro_t = _boss_intro_total
            _boss_intro_name = str(data.get("name", "通灵兽王"))
            _boss_intro_index = int(data.get("index", data.get("kind", 0)))
            _alert_t = 0.0
            var bsp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(bsp, 140.0, Color("#f0a05a"), 0.7, 0.16, 5.0)
            _add_ring(bsp, 280.0, Color("#ffd27a"), 0.9, 0.28, 7.0)
        "boss_skill":
            _on_boss_skill(data)
        "spawn":
            if not bool(data.get("boss", false)):
                var sp:Vector2 = data.get("pos", Vector2(360, 700))
                _add_ring(sp, 44.0, Color("#e6d6b6"), 0.3, 0.06, 2.4)
        "level_up":
            if _rules != null:
                _add_ring(_rules.player_pos, 170.0, Color("#ffd98a"), 0.55, 0.1, 4.0)
        "boss_died":
            var bp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(bp, 320.0, Color("#ffd27a"), 0.9, 0.22, 7.0)
            _add_ring(bp, 640.0, Color("#ff9a5a"), 1.2, 0.1, 4.0)
        "hit":
            var hp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(hp, 34.0, Color("#fff0c8"), 0.18, 0.0, 2.2)
        "enemy_died":
            var ep:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(ep, 60.0, Color("#ffd9a8"), 0.32, 0.1, 3.0)
        "player_hurt":
            _hurt_total = 0.32
            _hurt_t = _hurt_total
            var pos:Vector2 = data.get("pos", Vector2(360, 700))
            _add_damage_number({"pos":pos + Vector2(0, -26), "value":float(data.get("value", 0.0)), "kind":"player", "source":str(data.get("source", ""))})
        "player_heal":
            var hpos:Vector2 = data.get("pos", _rules.player_pos if _rules != null else Vector2(360, 700))
            _add_damage_number({"pos":hpos, "value":float(data.get("value", 0.0)), "kind":"heal", "source":str(data.get("source", ""))})
            _add_ring(hpos, 52.0, Color("#8fe6a8"), 0.32, 0.08, 3.0)
        "pickup_xp":
            var xp_pos:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(xp_pos, 26.0, Color("#8fd8ff"), 0.22, 0.05, 2.0)
        "pickup_blood":
            var bl_pos:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(bl_pos, 44.0, Color("#ff8a98"), 0.35, 0.08, 3.0)
        "revive":
            _flash_total = 0.5
            _flash_t = 0.5
            _flash_color = Color(1.0, 0.82, 0.45, 0.65)
            _alert_text = "秽土转生 · 以 65% 生命重返战场！"
            _alert_t = 2.2
            reborn_used = true
        "ult":
            _on_ult(data)
        "skill":
            _on_skill(data)
        "sakura_ult_hit":
            _on_sakura_ult_hit(data)
        "kirin_tick":
            _on_kirin_tick(data)
        "meteor_crack":
            _flash_total = 0.3
            _flash_t = 0.3
            _flash_color = Color(1.0, 0.55, 0.25, 0.25)
        "ult_meteor_end":
            pass
        "clone_spawn":
            var cp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(cp, 52.0, Color("#f7b267"), 0.35, 0.1, 3.0)
        "clone_died":
            var dp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(dp, 64.0, Color("#cfe6ff"), 0.4, 0.1, 3.0)
        "dash_hit":
            var dhp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(dhp, 80.0, Color("#ffb3cf"), 0.35, 0.14, 4.0)
        "minion_spawn":
            var mp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(mp, 38.0, Color("#c9a0ff"), 0.36, 0.08, 2.6)
        "panda_summon":
            var pp:Vector2 = data.get("pos", Vector2(360, 700))
            _add_ring(pp, 96.0, Color("#ffd27a"), 0.5, 0.12, 3.6)
        "paralyze":
            pass
        _:
            pass
func pick_upgrade_by_key(index:int) -> bool:
    if not _upgrade_overlay.visible:
        return false
    if _levelup_open_t < 0.18:
        return false
    upgrade_picked.emit(index)
    return true
func reset_all() -> void:
    pass
func _reset_transients() -> void:
    _dmg.clear()
    _rings.clear()
    _warn_circles.clear()
    _slashes.clear()
    _bolts.clear()
    _pain_fx.clear()
    _preta_active = 0.0
    _banner_text = ""
    _banner_t = 0.0
    _boss_intro_t = 0.0
    _alert_text = ""
    _alert_t = 0.0
    _flash_t = 0.0
    _hurt_t = 0.0
    sakura_ult_phase = ""
    kirin_active = false
    meteor_active = false
    susanoo_left = 0.0
    reborn_used = false
    dash_state_now ={}
    charging_now = false
    charge_now = 0.0
func _apply_hero_ui() -> void:
    var btn:Dictionary = HERO_BTN.get(_hero_id, HERO_BTN["naruto"])
    if _btn_skill != null:
        _btn_skill.name_text = str(btn["skill"])
    if _btn_ult != null:
        _btn_ult.name_text = str(btn["ult"])
    _hero_color = COL_GOLD
    if _rules != null:
        _hero_color = Color.from_string(str(_rules.hero_color), COL_GOLD)
    elif _hero_id == "naruto":
        _hero_color = Color("#f0a34b")
    elif _hero_id == "sasuke":
        _hero_color = Color("#7b8fe8")
    elif _hero_id == "sakura":
        _hero_color = Color("#e271a4")
    elif _hero_id == "madara":
        _hero_color = Color("#c46a6a")
    if _btn_skill != null:
        _btn_skill.accent = _hero_color
    if _btn_ult != null:
        _btn_ult.accent = _hero_color.lightened(0.12)
    if _btn_attack != null:
        _btn_attack.accent = COL_GOLD
func _process(delta:float) -> void:
    _time += delta
    _tick_timers(delta)
    if not _built:
        return
    if _active and _world_canvas != null:
        _world_canvas.queue_redraw()
        _top_canvas.queue_redraw()
    if not _active or _rules == null:
        return
    _update_screen_size()
    var r = _rules
    charging_now = r.is_charging()
    charge_now = r.get_charge_time()
    dash_state_now = r.get_dash_state()
    _btn_skill.cooldown = float(r.skill_cd)
    _btn_skill.cooldown_max = maxf(0.01, float(r.skill_cd_max))
    _btn_ult.cooldown = float(r.ult_cd)
    _btn_ult.cooldown_max = maxf(0.01, float(r.ult_cd_max))
    _btn_attack.cooldown = 0.0
    _btn_jump.cooldown = 0.0
    if _hero_id == "madara" and _btn_skill != null and _btn_attack != null:
        var sus_now:bool = susanoo_left > 0.0
        var sk_txt:= "双刀地裂斩" if sus_now else "半身须佐"
        if _btn_skill.name_text != sk_txt:
            _btn_skill.name_text = sk_txt
        var atk_txt:= "双刀横斩" if sus_now else "普攻"
        if _btn_attack.name_text != atk_txt:
            _btn_attack.name_text = atk_txt
    var accept:bool = r.mode == "play" and not _paused
    set_input_accept(accept)
    _pause_btn.disabled =(r.mode != "play") or _paused or _result_visible
    if _aim_kind == "ult" and _hero_id == "madara" and not _ult_hold_fired:
        _ult_hold_t += delta
        _btn_ult.hold_progress = clampf(_ult_hold_t / _hold_limit, 0.0, 1.0)
        if _ult_hold_t >= _hold_limit:
            _ult_hold_fired = true
            _ult_hold_t = 0.0
            _btn_ult.hold_progress = 1.0
            ult_hold.emit()
    elif _aim_kind != "ult":
        _btn_ult.hold_progress = 0.0
    if r.mode == "levelup" and not _paused:
        if not _upgrade_overlay.visible:
            _open_upgrade()
        else:
            _refresh_upgrade()
        _levelup_open_t += delta
    elif _upgrade_overlay.visible:
        _cleanup_upgrade_overlay()
    var is_end:bool = r.mode == "over" or r.mode == "win"
    if is_end and not _result_visible:
        _result_delay += delta
        if _result_delay >= 0.5:
            _show_result(r.mode == "win")
    elif not is_end and _result_visible:
        _hide_result()
func _update_screen_size() -> void:
    if root != null:
        _screen_size = root.size
func _tick_timers(delta:float) -> void:
    if _banner_t > 0.0:
        _banner_t = maxf(0.0, _banner_t - delta)
    if _boss_intro_t > 0.0:
        _boss_intro_t = maxf(0.0, _boss_intro_t - delta)
    if _alert_t > 0.0:
        _alert_t = maxf(0.0, _alert_t - delta)
    if _flash_t > 0.0:
        _flash_t = maxf(0.0, _flash_t - delta)
    if _hurt_t > 0.0:
        _hurt_t = maxf(0.0, _hurt_t - delta)
    if _levelup_open_t < 10.0:
        _levelup_open_t += 0.0
    if not _dmg.is_empty():
        for i in range(_dmg.size() - 1, -1, -1):
            var d:Dictionary = _dmg[i]
            d["t"] = float(d["t"]) + delta
            if float(d["t"]) >= float(d["dur"]):
                _dmg.remove_at(i)
    if not _rings.is_empty():
        for i in range(_rings.size() - 1, -1, -1):
            var rg:Dictionary = _rings[i]
            rg["t"] = float(rg["t"]) + delta
            if float(rg["t"]) >= float(rg["dur"]):
                _rings.remove_at(i)
    if not _warn_circles.is_empty():
        for i in range(_warn_circles.size() - 1, -1, -1):
            var wc:Dictionary = _warn_circles[i]
            wc["t"] = float(wc["t"]) + delta
            if float(wc["t"]) >= float(wc["dur"]):
                _warn_circles.remove_at(i)
    if not _slashes.is_empty():
        for i in range(_slashes.size() - 1, -1, -1):
            var sl:Dictionary = _slashes[i]
            sl["t"] = float(sl["t"]) + delta
            if float(sl["t"]) >= float(sl["dur"]):
                _slashes.remove_at(i)
    if not _bolts.is_empty():
        for i in range(_bolts.size() - 1, -1, -1):
            var b:Dictionary = _bolts[i]
            b["t"] = float(b["t"]) + delta
            if float(b["t"]) >= float(b["dur"]):
                _bolts.remove_at(i)
    if not _pain_fx.is_empty():
        for i in range(_pain_fx.size() - 1, -1, -1):
            var pf:Dictionary = _pain_fx[i]
            pf["t"] = float(pf["t"]) + delta
            if float(pf["t"]) >= float(pf["dur"]):
                _pain_fx.remove_at(i)
    if _preta_active > 0.0:
        _preta_active = maxf(0.0, _preta_active - delta)
    for b in[_btn_attack, _btn_skill, _btn_ult, _btn_jump]:
        if b != null:
            b.tick(delta)
    if _pause_overlay.visible:
        pass
func set_input_accept(accept:bool) -> void:
    if accept and not _input_accept:
        _input_accept = true
        _joystick.locked = false
    elif not accept and _input_accept:
        _input_accept = false
        _joystick.locked = true
        _joystick.reset_stick()
        _cancel_aim()
        _dismiss_buttons()
func _dismiss_buttons() -> void:
    for b in[_btn_attack, _btn_skill, _btn_ult, _btn_jump]:
        if b != null:
            b.cancel_press()
func _on_joystick_changed(vec:Vector2) -> void:
    _joystick_vec = vec
func _on_action_down(screen_pos:Vector2, kind:String) -> void:
    if not _active or not _input_accept:
        return
    if kind == "attack":
        _btn_attack.pulse()
        attack_pressed.emit()
        return
    if kind == "jump":
        _btn_jump.pulse()
        jump_pressed.emit()
        return
    _aim_kind = kind
    _aim_start = screen_pos
    _aim_current = screen_pos
    _aim_touch_index = -1
    if kind == "skill" and _btn_skill != null:
        _aim_touch_index = int(_btn_skill._touch_index)
    elif kind == "ult" and _btn_ult != null:
        _aim_touch_index = int(_btn_ult._touch_index)
    _ult_hold_t = 0.0
    _ult_hold_fired = false
    if kind == "skill":
        _btn_skill.pulse()
    else:
        _btn_ult.pulse()
func _on_action_up(screen_pos:Vector2, kind:String) -> void:
    if kind == "skill" or kind == "ult":
        if _aim_kind == kind:
            _aim_current = screen_pos
            _finish_aim(kind)
func _finish_aim(kind:String) -> void:
    if _aim_kind != kind:
        return
    var drag:= _aim_current - _aim_start
    var fired_hold:= _ult_hold_fired
    _aim_kind = ""
    _aim_touch_index = -1
    _ult_hold_t = 0.0
    _ult_hold_fired = false
    if _btn_ult != null:
        _btn_ult.hold_progress = 0.0
    if kind == "ult" and fired_hold:
        return
    if drag.length() >= 24.0:
        if kind == "skill":
            skill_aimed.emit(drag)
        else:
            ult_aimed.emit(drag)
    else:
        if kind == "skill":
            skill_pressed.emit()
        else:
            ult_pressed.emit()
func _cancel_aim() -> void:
    _aim_kind = ""
    _aim_touch_index = -1
    _ult_hold_t = 0.0
    _ult_hold_fired = false
    if _btn_ult != null:
        _btn_ult.hold_progress = 0.0
func _input(event:InputEvent) -> void:
    if _aim_kind == "":
        return
    if event is InputEventMouseMotion:
        if _aim_touch_index == -1:
            _aim_current =(event as InputEventMouseMotion).position
    elif event is InputEventScreenDrag:
        var sd:= event as InputEventScreenDrag
        if _aim_touch_index >= 0 and sd.index == _aim_touch_index:
            _aim_current = sd.position
    elif event is InputEventMouseButton:
        var mb:= event as InputEventMouseButton
        if _aim_touch_index == -1 and mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
            _aim_current = mb.position
            _finish_aim(_aim_kind)
    elif event is InputEventScreenTouch:
        var st:= event as InputEventScreenTouch
        if not st.pressed and _aim_touch_index >= 0 and st.index == _aim_touch_index:
            _aim_current = st.position
            _finish_aim(_aim_kind)
func _screen_to_world2d(drag:Vector2) -> Vector2:
    if _camera_rig != null and _camera_rig.has_method("get_right_ground") and _camera_rig.has_method("get_forward_ground"):
        var rg:Vector3 = _camera_rig.get_right_ground()
        var fg:Vector3 = _camera_rig.get_forward_ground()
        var d3:= rg * drag.x + fg *(- drag.y)
        return Vector2(d3.x, d3.z)
    return drag
func _aim_target_px() -> Dictionary:
    if _rules == null:
        return{}
    var drag:= _aim_current - _aim_start
    var w2:= _screen_to_world2d(drag)
    var dir:= w2.normalized() if w2.length() > 0.001 else Vector2.ZERO
    var origin:Vector2 = _rules.player_pos
    var skrad:= float(_rules.skill_rad_mult)
    if _aim_kind == "ult":
        if _hero_id == "sasuke":
            var target:= origin + w2 * 2.4 * skrad
            var rel:= target - origin
            var max_r:= 600.0 * skrad
            if rel.length() > max_r:
                target = origin + rel.normalized() * max_r
            return{"kind":"circle", "pos":target, "radius":330.0 * skrad}
        elif _hero_id == "naruto":
            return{"kind":"circle", "pos":origin + dir * 310.0 * skrad, "radius":334.8 * skrad}
        elif _hero_id == "sakura":
            return{"kind":"corridor", "pos":origin, "dir":dir, "length":780.0 * skrad, "half":84.0 * skrad}
        return{}
    else:
        if _hero_id == "sasuke":
            return{"kind":"circle", "pos":origin + dir * 260.0 * skrad, "radius":150.0 * skrad}
        elif _hero_id == "sakura":
            return{"kind":"corridor", "pos":origin, "dir":dir, "length":300.0, "half":22.0 + 22.0}
        elif _hero_id == "madara":
            if susanoo_left > 0.0:
                return{"kind":"corridor", "pos":origin, "dir":dir, "length":690.0, "half":58.0}
            return{"kind":"circle", "pos":origin, "radius":245.0 * skrad}
    return{"kind":"circle", "pos":origin + dir * 180.0, "radius":40.0}
func _add_damage_number(data:Dictionary) -> void:
    if _dmg.size() >= 64:
        _dmg.pop_front()
    var value:= float(data.get("value", 0.0))
    if value < 0.05:
        return
    var kind:= str(data.get("kind", "enemy"))
    var source:= str(data.get("source", ""))
    var pos2:Vector2 = data.get("pos", Vector2(360, 700))
    var color:= Color("#fff3d6")
    var size:= 18
    if kind == "player":
        color = Color("#ff6e5c")
        size = 20
    elif kind == "heal":
        color = Color("#8fe6a8")
        size = 19
    else:
        if source == "sakura_ult" or source == "sakura_dash" or source == "madara_slash" or source == "madara_slam" or source == "madara_meteor":
            color = Color("#ffd98a")
            size = 22
        elif source == "kirin" or source == "fireball" or source == "big_rasengan":
            color = Color("#ffe9b0")
            size = 21
        elif source == "clone" or source == "attack":
            color = Color("#fff3d6")
            size = 18
        else:
            color = Color("#fff0c8")
        if bool(data.get("boss", false)):
            size += 2
    var txt:= ""
    if value >= 1000.0:
        txt = str(int(round(value)))
    elif value >= 10.0:
        txt = str(int(round(value)))
    else:
        txt = "%.1f" % value
    var world:Vector3
    if kind == "player" or kind == "heal":
        world = world_of_px(pos2 + Vector2(0, -18), 1.9)
        if kind == "heal":
            world = world_of_px(pos2, 1.9)
    else:
        world = world_of_px(pos2, 1.35 + randf_range(0.0, 0.25))
    _dmg.append({
        "world":world, "text":txt, "color":color, "size":size, "kind":kind,
        "t":0.0, "dur":0.82 if kind == "enemy" else 0.9,
        "ox":randf_range(-14.0, 14.0), "oy":randf_range(-8.0, 2.0),
    })
func _on_explosion(data:Dictionary) -> void:
    var pos2:Vector2 = data.get("pos", Vector2(360, 700))
    var radius:= float(data.get("radius", 120.0))
    var col:= Color.from_string(str(data.get("color", "#ffd27a")), Color("#ffd27a"))
    var src:= str(data.get("source", ""))
    var idx:= int(data.get("index", 0))
    if src == "madara_meteor_impact":
        _flash_total = 0.35 if idx < 3 else 0.5
        _flash_t = _flash_total
        _flash_color = Color(1.0, 0.72, 0.42, 0.35 if idx < 3 else 0.62)
        _add_ring(pos2, radius, Color("#ffb066"), 0.95 + 0.15 * float(idx), 0.1 + 0.03 * float(idx), 8.0)
        _add_ring(pos2, radius * 0.72, Color("#ffe0a8"), 0.55, 0.16, 5.0)
        return
    _add_ring(pos2, radius, col, 0.5, 0.14, 5.0)
    _add_ring(pos2, radius * 0.72, col.lightened(0.35), 0.36, 0.1, 3.0)
    if src == "sakura_burst" or src == "fireball":
        _flash_total = 0.14
        _flash_t = 0.14
        _flash_color = Color(1.0, 0.78, 0.55, 0.25)
func _on_boss_skill(data:Dictionary) -> void:
    var skill:= str(data.get("skill", ""))
    var pos2:Vector2 = data.get("pos", Vector2(360, 700))
    match skill:
        "charge_lock":
            _alert_text = "冲撞预警！离开红色冲撞路线"
            _alert_t = 1.4
            _add_ring(pos2, 170.0, Color("#ff6a4a"), 0.5, 0.18, 4.0)
        "charge_start":
            _alert_text = "犀牛王冲撞！"
            _alert_t = 1.0
        "barrage":
            _alert_text = "弹幕齐射！注意躲避橙色弹丸"
            _alert_t = 1.4
        "summon_adds":
            _alert_text = "熊猫王召唤了%s！" % str(data.get("name", "小熊猫"))
            _alert_t = 1.5
            _add_ring(pos2, 240.0, Color("#ffd27a"), 0.7, 0.18, 5.0)
        "entourage":
            _alert_text = "畜生道 · 通灵之术！"
            _alert_t = 1.6
            _pain_fx.append({"type":"summon_circle", "pos":pos2, "t":0.0, "dur":0.95,
                "radius":150.0, "color":Color("#ffd27a")})
            _add_ring(pos2, 260.0, Color("#ffd27a"), 0.75, 0.18, 6.0)
            _add_ring(pos2, 420.0, Color("#c9a0ff"), 1.0, 0.08, 4.0)
        "stealth":
            if bool(data.get("stealthed", false)):
                _alert_text = "变色龙王潜入了暗影……"
                _alert_t = 1.2
        "human_soul_charge":
            _alert_text = "人间道 · 灵魂抽取"
            _alert_t = 1.1
            _pain_fx.append({"type":"human_charge", "pos":pos2, "target":data.get("target", pos2), "t":0.0,
                "dur":maxf(0.1, float(data.get("duration", 0.55))), "color":Color("#bfe8ff")})
            _add_ring(pos2, 96.0, Color("#8fd8ff"), 0.55, 0.1, 3.6)
        "human_soul_hit":
            var ht:Vector2 = data.get("target", pos2)
            _alert_text = "灵魂抽取！" if bool(data.get("hit", false)) else "灵魂抽取落空"
            _alert_t = 0.9
            _pain_fx.append({"type":"human_hit", "pos":pos2, "target":ht, "t":0.0, "dur":0.6,
                "hit":bool(data.get("hit", false)), "color":Color("#d8f4ff")})
            _add_ring(ht, 72.0, Color("#d8f4ff"), 0.55, 0.16, 5.0)
            _add_ring(ht, 130.0, Color("#8fd8ff"), 0.75, 0.08, 3.0)
        "asura_charge":
            _alert_text = "修罗道 · 机关连射"
            _alert_t = 1.1
            _pain_fx.append({"type":"asura_charge", "pos":pos2, "aim":data.get("aim", Vector2(0, 1)), "t":0.0,
                "dur":maxf(0.1, float(data.get("duration", 0.65))), "color":Color("#c39bff")})
            _add_ring(pos2, 88.0, Color("#b58cff"), 0.5, 0.14, 4.0)
        "asura_barrage":
            _alert_text = "修罗道 · 导弹齐射！"
            _alert_t = 0.9
            _pain_fx.append({"type":"asura_muzzle", "pos":pos2, "aim":data.get("aim", Vector2(0, 1)), "t":0.0,
                "dur":0.42, "count":int(data.get("count", 5)), "color":Color("#c39bff")})
            _add_ring(pos2, 150.0, Color("#b58cff"), 0.45, 0.16, 5.0)
        "naraka_charge":
            var nc:Vector2 = data.get("center", pos2)
            var nr:= float(data.get("radius", 190.0))
            _alert_text = "地狱道 · 阎王审判"
            _alert_t = 1.2
            _pain_fx.append({"type":"naraka_charge", "center":nc, "radius":nr, "t":0.0,
                "dur":maxf(0.1, float(data.get("duration", 0.95))), "color":Color("#ff5a3a")})
        "naraka_hit":
            var nh:Vector2 = data.get("center", pos2)
            var nhr:= float(data.get("radius", 190.0))
            _alert_text = "阎王审判！"
            _alert_t = 1.0
            _pain_fx.append({"type":"naraka_hit", "center":nh, "radius":nhr, "t":0.0, "dur":0.95,
                "color":Color("#ff5a3a")})
            _add_ring(nh, nhr, Color("#ff5a3a"), 0.75, 0.22, 8.0)
            _add_ring(nh, nhr * 0.62, Color("#ffd2a8"), 0.52, 0.14, 5.0)
            _flash_total = 0.22
            _flash_t = _flash_total
            _flash_color = Color(0.72, 0.16, 0.1, 0.48)
        "preta_charge":
            _alert_text = "饿鬼道 · 查克拉吸收"
            _alert_t = 1.1
            _pain_fx.append({"type":"preta_charge", "pos":pos2, "t":0.0,
                "dur":maxf(0.1, float(data.get("duration", 0.6))), "color":Color("#7dffcb")})
            _add_ring(pos2, 120.0, Color("#6ee7b7"), 0.55, 0.12, 4.0)
        "preta_absorb_start":
            _preta_active = float(data.get("duration", 3.0))
            _preta_pos = pos2
            _preta_radius = float(data.get("radius", 270.0))
            _alert_text = "饿鬼道 · 查克拉吸收！"
            _alert_t = 1.4
            _add_ring(pos2, 150.0, Color("#6ee7b7"), 0.6, 0.16, 5.0)
            _add_ring(pos2, 300.0, Color("#a7f3d0"), 0.9, 0.08, 3.0)
        "preta_drain":
            _pain_fx.append({"type":"preta_drain", "pos":pos2, "target":data.get("target", pos2), "t":0.0,
                "dur":0.38, "color":Color("#7dffcb")})
        "preta_pulse":
            _add_ring(pos2, 180.0, Color("#6ee7b7"), 0.5, 0.08, 3.0)
        "preta_absorb_end":
            _preta_active = 0.0
            _add_ring(pos2, 230.0, Color("#a7f3d0"), 0.55, 0.06, 3.0)
        "shinra_charge":
            var sr:= float(data.get("radius", 330.0))
            _alert_text = "神罗天征 · 蓄力"
            _alert_t = 1.2
            _pain_fx.append({"type":"shinra_charge", "pos":pos2, "radius":sr, "t":0.0,
                "dur":maxf(0.1, float(data.get("duration", 0.85))), "color":Color("#d9c8ff")})
            _add_ring(pos2, 150.0, Color("#b58cff"), 0.55, 0.12, 4.0)
        "shinra_release":
            var srr:= float(data.get("radius", 330.0))
            _alert_text = "神罗天征！"
            _alert_t = 1.3
            _pain_fx.append({"type":"shinra_release", "pos":pos2, "radius":srr, "t":0.0, "dur":0.95,
                "color":Color("#e6dcff")})
            _add_ring(pos2, srr, Color("#e6dcff"), 0.7, 0.24, 9.0)
            _add_ring(pos2, srr * 0.72, Color("#b58cff"), 0.55, 0.18, 6.0)
            _add_ring(pos2, srr * 1.28, Color("#8f6aff"), 0.9, 0.08, 4.0)
            _flash_total = 0.2
            _flash_t = _flash_total
            _flash_color = Color(0.78, 0.68, 1.0, 0.55)
        "animal_summon":
            var sm:Vector2 = data.get("target", pos2)
            _pain_fx.append({"type":"summon_circle", "pos":sm, "t":0.0, "dur":0.62,
                "radius":float(data.get("radius", 70.0)), "color":Color("#ffd27a")})
            _add_ring(sm, 70.0, Color("#ffd27a"), 0.45, 0.14, 4.0)
            _add_ring(sm, 112.0, Color("#c9a0ff"), 0.62, 0.08, 3.0)
        "animal_summon_big":
            _pain_fx.append({"type":"summon_circle", "pos":pos2, "t":0.0, "dur":0.95,
                "radius":150.0, "color":Color("#ffd27a")})
func _on_ult(data:Dictionary) -> void:
    var hero:= str(data.get("hero", ""))
    var skill:= str(data.get("skill", ""))
    if skill == "kirin":
        kirin_active = true
        kirin_pos = data.get("pos", Vector2(360, 700))
        kirin_radius = float(data.get("radius", 330.0))
        kirin_total = float(data.get("end_age", 3.0))
        kirin_left = kirin_total
        kirin_age = 0.0
        _alert_text = "千鸟·麒麟 · 落点锁定！"
        _alert_t = 1.2
    elif skill == "serious_punch":
        sakura_ult_phase = "charge"
        sakura_ult_dir = data.get("dir", Vector2(1, 0))
        sakura_ult_range = float(data.get("range", 780.0))
        sakura_ult_half = float(data.get("half_width", 84.0))
    elif skill == "meteor":
        meteor_total = float(data.get("duration", 5.0))
        meteor_left = meteor_total
        _alert_text = "天 碍 震 星"
        _alert_t = 2.4
    elif skill == "susanoo":
        _alert_text = "完全体·须佐能乎！"
        _alert_t = 2.0
        _flash_total = 0.3
        _flash_t = 0.3
        _flash_color = Color(0.62, 0.42, 1.0, 0.38)
    elif skill == "big_rasengan":
        _alert_text = "大螺旋丸！"
        _alert_t = 1.0
func _on_skill(data:Dictionary) -> void:
    var skill:= str(data.get("skill", ""))
    if skill == "half_slam":
        var pos2:Vector2 = data.get("pos", Vector2(360, 700))
        var radius:= float(data.get("radius", 245.0))
        var delay:= float(data.get("delay", 0.82))
        _warn_circles.append({"center":pos2, "radius":radius, "t":0.0, "dur":delay + 0.12, "color":Color("#6f9dff")})
    elif skill == "susanoo_slash":
        _slashes.append({
            "origin":data.get("pos", Vector2(360, 700)), "dir":data.get("dir", Vector2(1, 0)),
            "length":float(data.get("length", 690.0)), "half":float(data.get("half_width", 58.0)),
            "t":0.0, "dur":0.3, "color":Color("#b58cff"),
        })
    elif skill == "shadow_clones":
        var pos2:Vector2 = data.get("pos", Vector2(360, 700))
        _add_ring(pos2, 110.0, Color("#f7b267"), 0.45, 0.12, 4.0)
    elif skill == "sakura_dash":
        pass
func _on_sakura_ult_hit(data:Dictionary) -> void:
    sakura_ult_phase = "release"
    _flash_total = 0.26
    _flash_t = _flash_total
    _flash_color = Color(1.0, 0.86, 0.92, 0.6)
    var hit_pos:Vector2 = data.get("hit_pos", data.get("primary_pos", _rules.player_pos if _rules != null else Vector2(360, 700)))
    _add_ring(hit_pos, 150.0, Color("#ffc2d8"), 0.45, 0.16, 6.0)
    _add_ring(hit_pos, 360.0, Color("#ff9ec4"), 0.7, 0.08, 4.0)
    var dir:Vector2 = data.get("dir", Vector2(1, 0))
    _slashes.append({
        "origin":data.get("origin", hit_pos), "dir":dir,
        "length":float(data.get("range", 780.0)), "half":float(data.get("half_width", 84.0)),
        "t":0.0, "dur":0.35, "color":Color("#ffc2d8"),
    })
func _on_kirin_tick(data:Dictionary) -> void:
    var pos2:Vector2 = data.get("pos", Vector2(360, 700))
    var radius:= float(data.get("radius", 330.0))
    _add_ring(pos2, radius, Color("#bfe6ff"), 0.62, 0.2, 7.0)
    var bolts:Array = data.get("bolts", [])
    for b in bolts:
        var to2:Vector2 = b.get("to", pos2)
        var from2:Vector2 = b.get("from", to2 + Vector2(0, -260))
        var to_w:= world_of_px(to2, 0.1)
        var from_w:= Vector3(to_w.x +(from2.x - to2.x) * PX2M, to_w.y + 11.0, to_w.z +(from2.y - to2.y) * PX2M)
        _bolts.append({"from":from_w, "to":to_w, "t":0.0, "dur":0.3, "seed":randf() * 100.0, "color":Color("#dff2ff")})
func _add_ring(center:Vector2, radius_px:float, color:Color, dur:float = 0.5, fill_alpha:float = 0.12, width:float = 4.0) -> void:
    if _rings.size() >= 28:
        _rings.pop_front()
    _rings.append({
        "center":center, "radius":maxf(1.0, radius_px), "color":color, "t":0.0, "dur":maxf(0.05, dur),
        "fill":fill_alpha, "width":width, "start":0.62,
    })
func _on_restart_button() -> void:
    if _result_visible or _pause_overlay.visible:
        restart_pressed.emit()
func _on_change_hero_button() -> void:
    if _result_visible or _pause_overlay.visible:
        change_hero_pressed.emit()
func _on_title_button() -> void:
    if _result_visible or _pause_overlay.visible:
        title_pressed.emit()
func _build_upgrade_overlay() -> void:
    _upgrade_overlay = Control.new()
    _upgrade_overlay.name = "LevelUpOverlay"
    _upgrade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _upgrade_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    _upgrade_overlay.visible = false
    root.add_child(_upgrade_overlay)
    var dim:= ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.018, 0.028, 0.04, 0.8)
    dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _upgrade_overlay.add_child(dim)
    var center:= CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _upgrade_overlay.add_child(center)
    var panel:= PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _flat(Color(0.04, 0.058, 0.078, 0.985), 24, Color(0.91, 0.72, 0.44, 0.5), 1, 34.0, 24.0, 22))
    panel.custom_minimum_size = Vector2(980, 0)
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    center.add_child(panel)
    var v:= VBoxContainer.new()
    v.add_theme_constant_override("separation", 9)
    v.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(v)
    var tag:= _label("L E V E L U P · 忍 者 成 长", 13, COL_GOLD, font_mono, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(tag)
    _upgrade_title = _label("升级！选择一项强化", 38, Color("#fff6e6"), font_title, HORIZONTAL_ALIGNMENT_CENTER)
    _upgrade_title.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.06, 0.55))
    _upgrade_title.add_theme_constant_override("outline_size", 3)
    v.add_child(_upgrade_title)
    _upgrade_sub = _label("战斗已冻结 —— 选择后继续", 14, COL_MUTED, font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(_upgrade_sub)
    _spacer(v, 8)
    var row:= HBoxContainer.new()
    row.add_theme_constant_override("separation", 16)
    row.alignment = BoxContainer.ALIGNMENT_CENTER
    row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(row)
    for i in 3:
        var card:= Button.new()
        card.name = "Choice%d" % i
        card.focus_mode = Control.FOCUS_NONE
        card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        card.custom_minimum_size = Vector2(292, 264)
        card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        card.pressed.connect(_on_choice_pressed.bind(i))
        row.add_child(card)
        _upgrade_cards.append(card)
        var pad:= MarginContainer.new()
        pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        pad.add_theme_constant_override("margin_left", 22)
        pad.add_theme_constant_override("margin_right", 22)
        pad.add_theme_constant_override("margin_top", 16)
        pad.add_theme_constant_override("margin_bottom", 14)
        pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
        card.add_child(pad)
        var cv:= VBoxContainer.new()
        cv.add_theme_constant_override("separation", 4)
        cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
        pad.add_child(cv)
        var top:= HBoxContainer.new()
        top.add_theme_constant_override("separation", 8)
        top.mouse_filter = Control.MOUSE_FILTER_IGNORE
        cv.add_child(top)
        var key_l:= _label("1", 13, COL_CREAM, font_mono)
        key_l.add_theme_stylebox_override("normal", _flat(Color(0.09, 0.12, 0.145, 0.95), 7, Color(0.91, 0.72, 0.44, 0.55), 1, 9.0, 2.0))
        key_l.custom_minimum_size = Vector2(28, 26)
        key_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        top.add_child(key_l)
        _upgrade_key.append(key_l)
        var glyph_l:= _label("攻", 36, COL_GOLD, font_title, HORIZONTAL_ALIGNMENT_RIGHT)
        glyph_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        top.add_child(glyph_l)
        _upgrade_glyph.append(glyph_l)
        _spacer(cv, 4)
        _upgrade_name.append(_label("攻击强化", 25, Color("#fff6e6"), font_title))
        cv.add_child(_upgrade_name[_upgrade_name.size() - 1])
        _upgrade_lv.append(_label("Lv.0 → Lv.1", 12, COL_GOLD, font_mono))
        cv.add_child(_upgrade_lv[_upgrade_lv.size() - 1])
        var sep:= ColorRect.new()
        sep.custom_minimum_size = Vector2(0, 1)
        sep.color = Color(0.91, 0.72, 0.44, 0.26)
        sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
        cv.add_child(sep)
        _spacer(cv, 4)
        var desc_l:= _label("", 15, Color(0.86, 0.88, 0.86, 0.96), font_sans)
        desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        desc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
        desc_l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
        cv.add_child(desc_l)
        _upgrade_desc.append(desc_l)
        var foot:= _label("点击卡牌 / 按数字键选择", 12, COL_MUTED, font_sans)
        cv.add_child(foot)
    _spacer(v, 6)
    var hint:= _label("升级期间时间、敌人与弹道全部冻结 · 连续升级会连续出现三选一 · 多次升级可叠加", 12, Color(0.72, 0.77, 0.78, 0.9), font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(hint)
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
func _spacer(parent:Node, h:float) -> Control:
    var c:= Control.new()
    c.custom_minimum_size = Vector2(0, h)
    c.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(c)
    return c
func _choice_style(accent:Color, hover:bool = false) -> StyleBoxFlat:
    if hover:
        return _flat(Color(0.08, 0.085, 0.105, 0.99), 16, Color(accent.r, accent.g, accent.b, 0.95), 2, 0.0, 0.0, 12)
    return _flat(Color(0.058, 0.076, 0.1, 0.97), 16, Color(accent.r, accent.g, accent.b, 0.46), 2, 0.0, 0.0, 8)
func _open_upgrade() -> void:
    _upgrade_overlay.visible = true
    _upgrade_sig = ""
    _levelup_open_t = 0.0
    reset_joystick()
    _cancel_aim()
    _dismiss_buttons()
    _refresh_upgrade()
func _cleanup_upgrade_overlay() -> void:
    _upgrade_overlay.visible = false
    _upgrade_sig = ""
    _levelup_open_t = 0.0
func _refresh_upgrade() -> void:
    if _rules == null:
        return
    var choices:Array = _rules.get_choices()
    var pick_ids:Array =[]
    for ch in choices:
        pick_ids.append(str(ch.get("id", "")))
    var sig:= ", ".join(pick_ids) + "|" + str(_rules.player_level) + "|" + str(_rules.pending_levels)
    if sig == _upgrade_sig:
        return
    _upgrade_sig = sig
    _levelup_open_t = 0.0
    if choices.is_empty():
        _upgrade_overlay.visible = false
        return
    _upgrade_title.text = "升级！选择一项强化"
    var pending:= int(_rules.pending_levels)
    var lv:= int(_rules.player_level)
    if pending > 1:
        _upgrade_sub.text = "等级 Lv.%d · 连续升级，还需选择 %d 次（每次从 3 项中选 1）" %[lv, pending]
    else:
        _upgrade_sub.text = "等级 Lv.%d · 选择后立即继续战斗（战斗已冻结）" % lv
    for i in 3:
        var btn:Button = _upgrade_cards[i]
        if i >= choices.size():
            btn.visible = false
            continue
        btn.visible = true
        var ch:Dictionary = choices[i]
        var id:= str(ch.get("id", ""))
        var look:Dictionary = UPGRADE_LOOK.get(id, {"g":"强", "c":COL_GOLD})
        var acc:Color = look["c"]
        btn.add_theme_stylebox_override("normal", _choice_style(acc))
        btn.add_theme_stylebox_override("hover", _choice_style(acc, true))
        btn.add_theme_stylebox_override("pressed", _choice_style(acc, true))
        btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        _upgrade_key[i].text = str(i + 1)
        _upgrade_glyph[i].text = str(look["g"])
        _upgrade_glyph[i].add_theme_color_override("font_color", acc.lightened(0.12))
        _upgrade_name[i].text = str(ch.get("name", id))
        var cur:= int(ch.get("level", 0))
        var nxt:= int(ch.get("next_level", cur + 1))
        var mx:= int(ch.get("max", 0))
        _upgrade_lv[i].text = "Lv.%d → Lv.%d / 上限 %d" %[cur, nxt, mx]
        _upgrade_lv[i].add_theme_color_override("font_color", acc.lightened(0.25))
        _upgrade_desc[i].text = str(ch.get("desc", ""))
func _on_choice_pressed(index:int) -> void:
    if not _upgrade_overlay.visible:
        return
    if _levelup_open_t < 0.18:
        return
    upgrade_picked.emit(index)
func _build_pause_overlay() -> void:
    _pause_overlay = Control.new()
    _pause_overlay.name = "PauseOverlay"
    _pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    _pause_overlay.visible = false
    root.add_child(_pause_overlay)
    var dim:= ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.016, 0.026, 0.038, 0.8)
    dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _pause_overlay.add_child(dim)
    var center:= CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _pause_overlay.add_child(center)
    var panel:= PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _flat(Color(0.04, 0.058, 0.078, 0.985), 24, Color(0.91, 0.72, 0.44, 0.5), 1, 38.0, 26.0, 22))
    panel.custom_minimum_size = Vector2(560, 0)
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    center.add_child(panel)
    var v:= VBoxContainer.new()
    v.add_theme_constant_override("separation", 10)
    v.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(v)
    v.add_child(_label("P A U S E D · 暂 停", 13, COL_GOLD, font_mono, HORIZONTAL_ALIGNMENT_CENTER))
    var title:= _label("暂停", 46, Color("#fff6e6"), font_title, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(title)
    _pause_sub = _label("", 14, COL_MUTED, font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(_pause_sub)
    var sep:= ColorRect.new()
    sep.custom_minimum_size = Vector2(0, 1)
    sep.color = Color(0.91, 0.72, 0.44, 0.32)
    sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(sep)
    var help:= _label("WASD / 摇杆 移动 · J 普攻 · K 技能 · L 奥义 · Space 跳跃\n拖动「技能 / 奥义」按钮瞄准后松手施放（轻点=自动瞄准）\n斑：短按奥义=天碍震星；长按 0.5 秒=完全体须佐能乎", 13, Color(0.82, 0.85, 0.85, 0.95), font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(help)
    _spacer(v, 6)
    var btn_row:= HBoxContainer.new()
    btn_row.add_theme_constant_override("separation", 10)
    btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
    btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(btn_row)
    var resume:= Button.new()
    resume.text = "继续战斗"
    resume.custom_minimum_size = Vector2(150, 50)
    _style_small_button(resume, true)
    resume.pressed.connect(func():resume_pressed.emit())
    btn_row.add_child(resume)
    var restart:= Button.new()
    restart.text = "重新开始"
    restart.custom_minimum_size = Vector2(126, 50)
    _style_small_button(restart)
    restart.pressed.connect(_on_restart_button)
    btn_row.add_child(restart)
    var change:= Button.new()
    change.text = "更换英雄"
    change.custom_minimum_size = Vector2(126, 50)
    _style_small_button(change)
    change.pressed.connect(_on_change_hero_button)
    btn_row.add_child(change)
    var title_btn:= Button.new()
    title_btn.text = "返回标题"
    title_btn.custom_minimum_size = Vector2(126, 50)
    _style_small_button(title_btn)
    title_btn.pressed.connect(_on_title_button)
    btn_row.add_child(title_btn)
func _refresh_pause_texts() -> void:
    if _pause_sub == null or _rules == null:
        return
    _pause_sub.text = "%s · 生存 %s · 等级 Lv.%d · 击杀 %d · 兽王 %d / %d" %[
        str(_rules.hero_name), _fmt_time(float(_rules.time)), int(_rules.player_level), int(_rules.kills),
        int(_rules.bosses_defeated), int(_rules.boss_total),
    ]
func _build_result_overlay() -> void:
    _result_overlay = Control.new()
    _result_overlay.name = "ResultOverlay"
    _result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    _result_overlay.visible = false
    root.add_child(_result_overlay)
    var dim:= ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.014, 0.022, 0.032, 0.83)
    dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _result_overlay.add_child(dim)
    var center:= CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _result_overlay.add_child(center)
    _result_panel = PanelContainer.new()
    _result_panel.add_theme_stylebox_override("panel", _flat(Color(0.04, 0.056, 0.074, 0.985), 24, Color(0.91, 0.72, 0.44, 0.52), 1, 44.0, 28.0, 24))
    _result_panel.custom_minimum_size = Vector2(680, 0)
    _result_panel.mouse_filter = Control.MOUSE_FILTER_STOP
    center.add_child(_result_panel)
    var v:= VBoxContainer.new()
    v.add_theme_constant_override("separation", 8)
    v.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _result_panel.add_child(v)
    var tag:= _label("B A T T L E R E P O R T · 忍 界 生 存 战", 12, COL_GOLD, font_mono, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(tag)
    _result_title = _label("胜 利", 64, Color("#ffe9b0"), font_title, HORIZONTAL_ALIGNMENT_CENTER)
    _result_title.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03, 0.6))
    _result_title.add_theme_constant_override("outline_size", 4)
    v.add_child(_result_title)
    _result_sub = _label("", 18, Color("#f4ead8"), font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(_result_sub)
    var sep:= ColorRect.new()
    sep.custom_minimum_size = Vector2(0, 1)
    sep.color = Color(0.91, 0.72, 0.44, 0.32)
    sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(sep)
    _spacer(v, 4)
    var stat_names:=["生存时间", "击杀通灵兽", "忍者等级", "击败兽王"]
    for nm in stat_names:
        var row:= HBoxContainer.new()
        row.add_theme_constant_override("separation", 8)
        row.mouse_filter = Control.MOUSE_FILTER_IGNORE
        v.add_child(row)
        var k:= _label(str(nm), 16, COL_MUTED, font_sans)
        k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(k)
        var val:= _label("—", 18, Color("#fff2dc"), font_bold, HORIZONTAL_ALIGNMENT_RIGHT)
        row.add_child(val)
        _result_stats.append(val)
    _spacer(v, 6)
    var btn_row:= HBoxContainer.new()
    btn_row.add_theme_constant_override("separation", 12)
    btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
    btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(btn_row)
    var retry:= Button.new()
    retry.text = "重新开始 ↻"
    retry.custom_minimum_size = Vector2(196, 56)
    _style_small_button(retry, true)
    retry.pressed.connect(_on_restart_button)
    btn_row.add_child(retry)
    var change:= Button.new()
    change.text = "更换英雄"
    change.custom_minimum_size = Vector2(168, 56)
    _style_small_button(change)
    change.pressed.connect(_on_change_hero_button)
    btn_row.add_child(change)
    var title_btn:= Button.new()
    title_btn.text = "返回标题"
    title_btn.custom_minimum_size = Vector2(156, 56)
    _style_small_button(title_btn)
    title_btn.pressed.connect(_on_title_button)
    btn_row.add_child(title_btn)
    var hint:= _label("更换英雄将退出当前战斗并打开选人界面 · 返回标题回到木叶村主界面", 12, COL_MUTED, font_sans, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(hint)
func _show_result(win:bool) -> void:
    if _rules == null:
        return
    _result_visible = true
    _result_mode = "win" if win else "over"
    _result_delay = 0.0
    reset_joystick()
    _cancel_aim()
    _dismiss_buttons()
    _upgrade_overlay.visible = false
    _pause_overlay.visible = false
    var r = _rules
    if win:
        _result_title.text = "胜 利"
        _result_title.add_theme_color_override("font_color", Color("#ffe9b0"))
        _result_sub.text = "六道通灵王已伏诛 · 木叶得救了！"
        _result_panel.add_theme_stylebox_override("panel", _flat(Color(0.055, 0.05, 0.035, 0.985), 24, Color(0.98, 0.78, 0.42, 0.82), 2, 44.0, 28.0, 24))
        _flash_total = 0.45
        _flash_t = 0.45
        _flash_color = Color(1.0, 0.86, 0.52, 0.45)
    else:
        _result_title.text = "战 败"
        _result_title.add_theme_color_override("font_color", Color("#ff8a70"))
        var msg:= str(r.death_message)
        var killer:= str(r.killer_name)
        if msg != "":
            _result_sub.text = msg
        elif killer != "":
            _result_sub.text = "你倒在了「%s」的攻势之下" % killer
        else:
            _result_sub.text = "你倒下了 —— 但忍道尚未终结"
        _result_panel.add_theme_stylebox_override("panel", _flat(Color(0.052, 0.034, 0.036, 0.985), 24, Color(0.9, 0.44, 0.34, 0.72), 1, 44.0, 28.0, 24))
    _result_stats[0].text = _fmt_time(float(r.time))
    _result_stats[1].text = "%d 只" % int(r.kills)
    _result_stats[2].text = "Lv.%d" % int(r.player_level)
    _result_stats[3].text = "%d / %d" %[int(r.bosses_defeated), int(r.boss_total)]
    _result_title.pivot_offset = _result_title.size * 0.5
    _result_overlay.visible = true
    _result_overlay.modulate.a = 0.0
    if is_inside_tree():
        var tw:= create_tween()
        tw.tween_property(_result_overlay, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
func _hide_result() -> void:
    _result_visible = false
    _result_mode = ""
    _result_delay = 0.0
    _result_overlay.visible = false
func _ground_y(x:float, z:float) -> float:
    if _terrain != null:
        if _terrain.has_method("height_at_godot"):
            return float(_terrain.height_at_godot(x, z))
    return _anchor.y
func world_of_px(px:Vector2, y_off:float = 0.0) -> Vector3:
    var x:= _anchor.x +(px.x - MAP_ANCHOR_PX.x) * PX2M
    var z:= _anchor.z +(px.y - MAP_ANCHOR_PX.y) * PX2M
    return Vector3(x, _ground_y(x, z) + y_off, z)
func _proj(w:Vector3) -> Vector2:
    if _cam == null:
        return Vector2(-99999, -99999)
    if _cam.is_position_behind(w):
        return Vector2(-99999, -99999)
    return _cam.unproject_position(w)
func _tw(font:Font, text:String, size:int) -> float:
    return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
func _txt(c:CanvasItem, font:Font, pos:Vector2, text:String, size:int, color:Color, outline:bool = true, align:int = HORIZONTAL_ALIGNMENT_LEFT, width:float = -1.0) -> void:
    if outline:
        c.draw_string_outline(font, pos, text, align, width, size, maxi(2, int(round(size * 0.2))), Color(0.02, 0.03, 0.04, 0.62 * color.a))
    c.draw_string(font, pos, text, align, width, size, color)
func _txt_c(c:CanvasItem, font:Font, cx:float, baseline:float, text:String, size:int, color:Color, outline:bool = true) -> void:
    var w:= _tw(font, text, size)
    _txt(c, font, Vector2(cx - w * 0.5, baseline), text, size, color, outline)
func _txt_r(c:CanvasItem, font:Font, right_x:float, baseline:float, text:String, size:int, color:Color, outline:bool = true) -> void:
    var w:= _tw(font, text, size)
    _txt(c, font, Vector2(right_x - w, baseline), text, size, color, outline)
func _fmt_time(sec:float) -> String:
    var s:= maxi(0, int(floor(sec)))
    return "%02d:%02d" %[s / 60, s % 60]
func _bar(c:CanvasItem, rect:Rect2, frac:float, fill:Color, bg:Color = Color(0.015, 0.022, 0.03, 0.9), radius:int = 5) -> void:
    var f:= clampf(frac, 0.0, 1.0)
    c.draw_style_box(_flat(bg, radius, Color(0, 0, 0, 0.5), 1, 0.0, 0.0), rect)
    if f > 0.004:
        var inner:= Rect2(rect.position + Vector2(1.5, 1.5), Vector2(maxf(2.0, (rect.size.x - 3.0) * f), rect.size.y - 3.0))
        c.draw_style_box(_flat(fill, maxi(1, radius - 1), Color(0, 0, 0, 0), 0, 0.0, 0.0), inner)
        if inner.size.x > 8.0 and inner.size.y > 6.0:
            c.draw_rect(Rect2(inner.position.x + 3.0, inner.position.y + 1.0, inner.size.x - 6.0, 1.6), Color(1, 1, 1, 0.2))
func _diamond(c:CanvasItem, center:Vector2, r:float, color:Color) -> void:
    var pts:= PackedVector2Array([center + Vector2(0, - r), center + Vector2(r, 0), center + Vector2(0, r), center + Vector2(- r, 0)])
    c.draw_colored_polygon(pts, color)
func _ring_points(center_px:Vector2, radius_px:float, segments:int = 30, y_off:float = 0.1) -> PackedVector2Array:
    var pts:= PackedVector2Array()
    if _cam == null:
        return pts
    for i in segments:
        var a:= TAU * float(i) / float(segments)
        var px:= center_px + Vector2(cos(a), sin(a)) * radius_px
        var w:= world_of_px(px, y_off)
        if _cam.is_position_behind(w):
            return PackedVector2Array()
        pts.append(_cam.unproject_position(w))
    return pts
func _corridor_points(origin_px:Vector2, dir:Vector2, length_px:float, half_px:float, segs:int = 8) -> PackedVector2Array:
    var pts:= PackedVector2Array()
    if _cam == null:
        return pts
    var d:= dir.normalized() if dir.length() > 0.001 else Vector2(1, 0)
    var side:= Vector2(- d.y, d.x)
    for i in range(segs + 1):
        var px:= origin_px + d *(length_px * float(i) / float(segs)) + side * half_px
        var w:= world_of_px(px, 0.12)
        if _cam.is_position_behind(w):
            return PackedVector2Array()
        pts.append(_cam.unproject_position(w))
    for i in range(segs, -1, -1):
        var px2:= origin_px + d *(length_px * float(i) / float(segs)) - side * half_px
        var w2:= world_of_px(px2, 0.12)
        if _cam.is_position_behind(w2):
            return PackedVector2Array()
        pts.append(_cam.unproject_position(w2))
    return pts
func _draw_ground_circle(c:CanvasItem, center_px:Vector2, radius_px:float, fill:Color, outline:Color, width:float = 3.0, segments:int = 30) -> void:
    var pts:= _ring_points(center_px, radius_px, segments)
    if pts.size() < 3:
        return
    if fill.a > 0.002:
        c.draw_colored_polygon(pts, fill)
    if outline.a > 0.002:
        var closed:= PackedVector2Array(pts)
        closed.append(pts[0])
        c.draw_polyline(closed, outline, width, true)
func _draw_ground_corridor(c:CanvasItem, origin_px:Vector2, dir:Vector2, length_px:float, half_px:float, fill:Color, outline:Color, width:float = 3.0) -> void:
    var pts:= _corridor_points(origin_px, dir, length_px, half_px)
    if pts.size() < 4:
        return
    if fill.a > 0.002:
        c.draw_colored_polygon(pts, fill)
    if outline.a > 0.002:
        var closed:= PackedVector2Array(pts)
        closed.append(pts[0])
        c.draw_polyline(closed, outline, width, true)
func _ring_screen(c:CanvasItem, center:Vector2, radius:float, color:Color, width:float) -> void:
    if radius > 0.8 and color.a > 0.004:
        c.draw_arc(center, radius, 0.0, TAU, 40, color, width, true)
func _proj_ground(px:Vector2, y_off:float = 0.15) -> Vector2:
    return _proj(world_of_px(px, y_off))
func _draw_pain_fx(c:Control) -> void:
    if _rules == null:
        return
    var r = _rules
    var now:= _time
    if _preta_active > 0.0:
        var pc:= Color("#6ee7b7")
        var ppulse:= 0.5 + 0.5 * sin(now * 9.0)
        _draw_ground_circle(c, _preta_pos, _preta_radius, Color(pc.r, pc.g, pc.b, 0.06 + 0.05 * ppulse),
            Color(pc.r, pc.g, pc.b, 0.66), 3.2)
        _draw_ground_circle(c, _preta_pos, _preta_radius * 0.62, Color(0, 0, 0, 0),
            Color(0.74, 1.0, 0.88, 0.36 + 0.28 * ppulse), 2.2, 28)
        var bp:= _proj(world_of_px(_preta_pos, 1.7))
        if bp.x > -9000.0:
            for i in 4:
                var rr:= 38.0 + 27.0 * float(i) + 9.0 * sin(now * 5.0 + float(i))
                c.draw_arc(bp, rr, now * 2.1 + float(i), now * 2.1 + float(i) + 2.5, 30,
                    Color(0.58, 0.96, 0.8, 0.55 - 0.09 * float(i)), 3.4, true)
            if(r.player_pos as Vector2).distance_to(_preta_pos) <= _preta_radius:
                var ppt:= _proj(world_of_px(r.player_pos, 1.0))
                if ppt.x > -9000.0:
                    c.draw_line(ppt, bp, Color(0.52, 0.94, 0.76, 0.38), 9.0, true)
                    c.draw_line(ppt, bp, Color(0.9, 1.0, 0.94, 0.82), 2.6, true)
                    for j in 4:
                        var f:= fmod(now * 1.8 + float(j) * 0.25, 1.0)
                        var q:= ppt.lerp(bp, f)
                        c.draw_circle(q, 4.2 + 1.2 * sin(now * 7.0 + float(j)), Color(0.7, 1.0, 0.86, 0.62))
    for pf in _pain_fx:
        var k:float = clampf(float(pf["t"]) / maxf(0.01, float(pf["dur"])), 0.0, 1.0)
        var a:float = 1.0 - k
        var typ:= str(pf["type"])
        if typ == "human_charge":
            var p0:= _proj(world_of_px(pf["pos"], 1.25))
            var p1:= _proj(world_of_px(pf["target"], 0.95))
            if p0.x > -9000.0 and p1.x > -9000.0:
                var gr:= 0.5 + 0.5 * sin(now * 16.0)
                c.draw_line(p0, p1, Color(0.45, 0.75, 1.0, 0.22 + 0.25 * k), 8.0, true)
                c.draw_line(p0, p1, Color(0.86, 0.97, 1.0, 0.42 + 0.35 * gr), 2.2, true)
                _ring_screen(c, p0, 20.0 + 12.0 * gr, Color(0.62, 0.86, 1.0, 0.68), 3.0)
                _ring_screen(c, p1, 26.0 + 24.0 * k + 7.0 * gr, Color(0.88, 0.97, 1.0, 0.6), 2.6)
                for j in 3:
                    var wy:= fmod(now * 1.6 + float(j) / 3.0, 1.0)
                    var wp:= p1 + Vector2(sin(now * 2.0 + float(j) * 2.1) * 16.0, -18.0 - 48.0 * wy)
                    c.draw_circle(wp, 5.0 - 2.0 * wy, Color(0.8, 0.95, 1.0, 0.55 *(1.0 - wy)))
        elif typ == "human_hit":
            var hp0:= _proj(world_of_px(pf["pos"], 1.25))
            var hp1:= _proj(world_of_px(pf["target"], 0.95))
            var hhit:bool = bool(pf.get("hit", false))
            if hp0.x > -9000.0 and hp1.x > -9000.0:
                c.draw_line(hp0, hp1, Color(0.55, 0.8, 1.0, 0.55 * a), 16.0 * a + 3.0, true)
                c.draw_line(hp0, hp1, Color(0.94, 0.99, 1.0, 0.94 * a), 5.0 * a + 1.0, true)
                _ring_screen(c, hp1, 26.0 + 80.0 * k, Color(0.88, 0.97, 1.0, 0.8 * a), 4.0)
                _ring_screen(c, hp1, 18.0 + 48.0 * k, Color(0.55, 0.8, 1.0, 0.55 * a), 2.5)
            if hhit and hp1.x > -9000.0:
                var sx:= hp1.x + sin(now * 2.4) * 10.0
                var sy:= hp1.y - 26.0 - 66.0 * k
                c.draw_circle(Vector2(sx, sy - 28.0), 11.0, Color(0.86, 0.97, 1.0, 0.72 * a))
                c.draw_colored_polygon(PackedVector2Array([Vector2(sx - 13.0, sy - 15.0), Vector2(sx + 13.0, sy - 15.0),
                    Vector2(sx + 8.0, sy + 26.0), Vector2(sx, sy + 38.0), Vector2(sx - 8.0, sy + 26.0)]),
                    Color(0.74, 0.93, 1.0, 0.46 * a))
                c.draw_circle(Vector2(sx, sy - 28.0), 22.0, Color(0.4, 0.72, 1.0, 0.14 * a))
                for j in 4:
                    var ang:= now * 1.4 + float(j) * 1.57
                    c.draw_circle(Vector2(sx + cos(ang) * 22.0, sy - 6.0 + sin(ang) * 14.0), 3.2, Color(0.9, 0.98, 1.0, 0.65 * a))
        elif typ == "asura_charge":
            var ap0:= _proj(world_of_px(pf["pos"], 1.15))
            var aimv:Vector2 = pf.get("aim", Vector2(0, 1))
            var ap1:= _proj(world_of_px((pf["pos"] as Vector2) + aimv * 260.0, 1.15))
            if ap0.x > -9000.0:
                var dirv:= Vector2(1, 0)
                if ap1.x > -9000.0:
                    dirv =(ap1 - ap0).normalized()
                var ortho:= dirv.orthogonal()
                var cc:= Color(0.78, 0.58, 1.0)
                for j in 3:
                    var ang2:= now *(2.2 + 0.5 * float(j)) + float(j) * 1.1
                    var r1:= 26.0 + 6.0 * float(j)
                    var pts:= PackedVector2Array()
                    for q in 6:
                        var aa:= ang2 + float(q) * TAU / 6.0
                        pts.append(ap0 + Vector2(cos(aa), sin(aa)) * r1)
                    pts.append(pts[0])
                    c.draw_polyline(pts, Color(cc.r, cc.g, cc.b, 0.72 *(0.35 + 0.65 * k)), 2.6, true)
                c.draw_line(ap0, ap0 + dirv * 180.0, Color(cc.r, cc.g, cc.b, 0.24 + 0.25 * k), 3.0, true)
                c.draw_line(ap0 - dirv * 28.0, ap0 + dirv * 28.0, Color(0.94, 0.88, 1.0, 0.82), 3.0, true)
                c.draw_line(ap0 - ortho * 20.0, ap0 + ortho * 20.0, Color(0.94, 0.88, 1.0, 0.82), 3.0, true)
                for j in 6:
                    var f2:= fmod(now * 2.2 + float(j) / 6.0, 1.0)
                    var pp2:= ap0 + dirv * 180.0 *(1.0 - f2 * 0.9) + ortho * sin(f2 * 6.0 + float(j)) * 24.0
                    c.draw_circle(pp2, 3.0 + 2.0 * f2, Color(0.86, 0.7, 1.0, 0.72 *(1.0 - f2 * 0.5)))
        elif typ == "asura_muzzle":
            var mp0:= _proj(world_of_px(pf["pos"], 1.15))
            var maim:Vector2 = pf.get("aim", Vector2(0, 1))
            var mp1:= _proj(world_of_px((pf["pos"] as Vector2) + maim * 200.0, 1.15))
            if mp0.x > -9000.0 and mp1.x > -9000.0:
                var md:=(mp1 - mp0).normalized()
                var cnt:int = int(pf.get("count", 5))
                for j in cnt:
                    var off:=(-0.4 + 0.8 * float(j) / float(maxi(1, cnt - 1)))
                    var dd:= md.rotated(off)
                    c.draw_line(mp0, mp0 + dd *(130.0 + 90.0 * k), Color(0.8, 0.62, 1.0, 0.72 * a), 7.0 * a + 1.5, true)
                    c.draw_line(mp0, mp0 + dd *(130.0 + 90.0 * k), Color(0.98, 0.94, 1.0, 0.9 * a), 2.4, true)
                _ring_screen(c, mp0, 18.0 + 54.0 * k, Color(0.92, 0.84, 1.0, 0.8 * a), 4.0)
                c.draw_circle(mp0, 24.0 * a + 6.0, Color(1.0, 0.96, 1.0, 0.75 * a))
        elif typ == "naraka_charge":
            var nc:Vector2 = pf["center"]
            var nr:float = float(pf["radius"])
            var np:= _proj_ground(nc, 0.16)
            if np.x > -9000.0:
                var pls:= 0.5 + 0.5 * sin(now * 11.0)
                _draw_ground_circle(c, nc, nr, Color(0.55, 0.08, 0.04, 0.1 + 0.1 * pls),
                    Color(1.0, 0.34, 0.22, 0.72 + 0.22 * pls), 4.0)
                _draw_ground_circle(c, nc, maxf(8.0, nr *(1.0 - k * 0.72)), Color(0, 0, 0, 0),
                    Color(1.0, 0.62, 0.42, 0.42 + 0.38 * k), 2.6)
                var ry2:= nr *(0.55 + 0.45 * k)
                for j in 12:
                    var ang3:= now * 0.8 + float(j) * TAU / 12.0
                    var a3:= _proj_ground(nc + Vector2(cos(ang3), sin(ang3)) * ry2, 0.16)
                    var b3:= _proj_ground(nc + Vector2(cos(ang3), sin(ang3)) *(ry2 + 22.0), 0.16)
                    if a3.x > -9000.0 and b3.x > -9000.0:
                        c.draw_line(a3, b3, Color(1.0, 0.42, 0.28, 0.62 + 0.25 * pls), 3.0, true)
                if k > 0.72:
                    c.draw_circle(np, 12.0 + 10.0 * pls, Color(1.0, 0.62, 0.4, 0.85))
        elif typ == "naraka_hit":
            var nh:Vector2 = pf["center"]
            var nhr:float = float(pf["radius"])
            var nbase:= _proj_ground(nh, 0.12)
            if nbase.x > -9000.0:
                _draw_ground_circle(c, nh, nhr *(0.4 + 0.8 * k), Color(0.85, 0.16, 0.08, 0.26 * a),
                    Color(1.0, 0.48, 0.3, 0.9 * a), 6.0)
                _draw_ground_circle(c, nh, nhr *(0.2 + 0.55 * k), Color(0, 0, 0, 0),
                    Color(1.0, 0.72, 0.46, 0.62 * a), 3.2)
                var ntop:= _proj_ground(nh, 8.8)
                if ntop.x > -9000.0:
                    var wtop:float = 30.0 + 58.0 * k
                    var wbase:float = 64.0 + 70.0 * k
                    var tiers:=[
                        [Color(0.98, 0.84, 0.62, 0.26 * a), 1.0, 1.0],
                        [Color(1.0, 0.52, 0.24, 0.46 * a), 0.6, 0.66],
                        [Color(1.0, 0.92, 0.78, 0.72 * a), 0.26, 0.32],
                    ]
                    for t in tiers:
                        var tw:float = wtop * float(t[1])
                        var wb:float = wbase * float(t[2])
                        c.draw_colored_polygon(PackedVector2Array([
                            Vector2(nbase.x - wb, nbase.y), Vector2(nbase.x + wb, nbase.y),
                            Vector2(ntop.x + tw, ntop.y), Vector2(ntop.x - tw, ntop.y)]), t[0])
                    var eye_y:float = ntop.y +(nbase.y - ntop.y) * 0.34
                    var eye_dx:float = 22.0 + 10.0 * k
                    for sgn in[-1.0, 1.0]:
                        var ep:= Vector2(ntop.x + sgn * eye_dx, eye_y)
                        c.draw_circle(ep, 14.0, Color(1.0, 0.3, 0.14, 0.34 * a))
                        c.draw_circle(ep, 6.0 + 2.0 * sin(now * 18.0), Color(1.0, 0.86, 0.62, 0.92 * a))
                    for j in 9:
                        var fx0:= nbase.x + sin(float(j) * 2.3) *(wbase * 0.8)
                        var fy0:= nbase.y - fmod(now * 3.2 + float(j) * 0.37, 1.0) *(nbase.y - ntop.y) * 0.9
                        c.draw_circle(Vector2(fx0 + sin(now * 5.0 + float(j)) * 14.0, fy0),
                            10.0 + 8.0 * float(j % 3), Color(1.0, 0.48 + 0.1 * float(j % 3), 0.2, 0.3 * a))
        elif typ == "preta_charge":
            var pp0:= _proj(world_of_px(pf["pos"], 1.3))
            if pp0.x > -9000.0:
                for j in 3:
                    var rad2:= 44.0 + 32.0 * float(j) + 10.0 * sin(now * 8.0 + float(j))
                    c.draw_arc(pp0, rad2, now *(2.0 + float(j)) + float(j), now *(2.0 + float(j)) + float(j) + 2.6, 30,
                        Color(0.48, 0.94, 0.74, 0.62 - 0.12 * float(j)), 3.6, true)
                for j in 8:
                    var ang4:= now * 3.4 + float(j) * TAU / 8.0
                    var r4:= 30.0 + 14.0 * sin(now * 9.0 + float(j))
                    c.draw_circle(pp0 + Vector2(cos(ang4), sin(ang4)) * r4, 3.6, Color(0.78, 1.0, 0.9, 0.82))
        elif typ == "preta_drain":
            var dp0:= _proj(world_of_px(pf["pos"], 1.4))
            var dp1:= _proj(world_of_px(pf["target"], 1.0))
            if dp0.x > -9000.0 and dp1.x > -9000.0:
                var dvec:= dp1 - dp0
                var dn:= dvec.normalized() if dvec.length() > 1.0 else Vector2.RIGHT
                var ortho2:= dn.orthogonal()
                for j in 3:
                    var wave:= sin(now * 13.0 + float(j) * 2.0) * 18.0
                    c.draw_polyline(PackedVector2Array([dp0, dp0.lerp(dp1, 0.35) + ortho2 * wave, dp0.lerp(dp1, 0.7) - ortho2 * wave, dp1]),
                        Color(0.5, 0.96, 0.78, 0.55 * a), 4.0 - float(j) * 0.6, true)
                for j in 5:
                    var f3:= fmod(now * 2.6 + float(j) * 0.2, 1.0)
                    c.draw_circle(dp0.lerp(dp1, f3), 4.5 + 1.6 * sin(now * 8.0 + float(j)), Color(0.82, 1.0, 0.92, 0.84 * a))
                _ring_screen(c, dp1, 26.0 + 20.0 *(1.0 - a), Color(0.6, 0.97, 0.8, 0.62 * a), 3.0)
        elif typ == "shinra_charge":
            var sc0:Vector2 = pf["pos"]
            var scr:float = float(pf["radius"])
            var sp0:= _proj(world_of_px(sc0, 1.25))
            if sp0.x > -9000.0:
                var pcol:= Color(0.8, 0.68, 1.0)
                var pulse2:= 0.5 + 0.5 * sin(now * 13.0)
                _draw_ground_circle(c, sc0, scr, Color(0.52, 0.34, 0.96, 0.07 + 0.08 * k),
                    Color(0.82, 0.7, 1.0, 0.55 + 0.35 * k), 3.6)
                _draw_ground_circle(c, sc0, scr *(1.0 - 0.55 * k), Color(0, 0, 0, 0),
                    Color(0.92, 0.86, 1.0, 0.4 + 0.42 * k), 2.4, 28)
                for j in 3:
                    var rad3:= 150.0 * float(j + 1) *(0.55 + 0.45 * k) * 0.3 + 22.0
                    _ring_screen(c, sp0, rad3 + 10.0 * pulse2, Color(pcol.r, pcol.g, pcol.b, 0.5 * k + 0.15), 3.0)
                for j in 26:
                    var ang5:= float(j) * TAU / 26.0 + now * 0.9
                    var f5:= fmod(now * 1.5 + float(j) * 0.137, 1.0)
                    var d5:=(1.0 - f5) * 180.0 *(0.6 + 0.4 * k) + 12.0
                    var q5:= sp0 + Vector2(cos(ang5), sin(ang5) * 0.72) * d5
                    c.draw_line(q5, q5 - Vector2(cos(ang5), sin(ang5) * 0.72) *(16.0 + 20.0 * k),
                        Color(0.88, 0.8, 1.0, 0.7 * k), 2.6, true)
                    c.draw_circle(q5, 2.4 + 2.0 * k, Color(0.95, 0.9, 1.0, 0.82))
                var orb_r:float =(12.0 + 44.0 * k) *(0.9 + 0.1 * pulse2)
                for j in range(7, 0, -1):
                    var ff:= float(j) / 7.0
                    c.draw_circle(sp0, orb_r * 2.4 * ff, Color(0.46, 0.24, 0.94, 0.11 * k *(1.0 - ff * 0.5)))
                c.draw_circle(sp0, orb_r * 1.05, Color(0.84, 0.72, 1.0, 0.78 * k + 0.1))
                c.draw_circle(sp0, orb_r * 0.66, Color(1.0, 0.98, 1.0, 0.9 * k + 0.08))
        elif typ == "shinra_release":
            var srp:Vector2 = pf["pos"]
            var srr2:float = float(pf["radius"])
            var sp1:= _proj(world_of_px(srp, 1.3))
            if sp1.x > -9000.0:
                _draw_ground_circle(c, srp, srr2 *(0.35 + 1.15 * k), Color(0.62, 0.46, 1.0, 0.28 * a),
                    Color(0.92, 0.86, 1.0, 0.92 * a), 8.0 * a + 2.0)
                _draw_ground_circle(c, srp, srr2 *(0.22 + 0.82 * k), Color(0, 0, 0, 0),
                    Color(1.0, 1.0, 1.0, 0.72 * a), 3.6 * a + 1.0)
                var edge:= _proj(world_of_px(srp + Vector2(srr2, 0.0), 1.3))
                var R:float = maxf(48.0, absf(edge.x - sp1.x))
                for j in range(6, 0, -1):
                    var ff2:= float(j) / 6.0
                    c.draw_circle(sp1, R * 0.55 * ff2 *(0.5 + 0.5 * k), Color(1.0, 0.97, 1.0, 0.2 * a *(1.0 - ff2 * 0.6)))
                for j in 4:
                    var kk:float = clampf(k * 1.12 - float(j) * 0.07, 0.0, 1.0)
                    if kk <= 0.0:
                        continue
                    var ease_k:float = 1.0 - pow(1.0 - kk, 2.4)
                    var rr5:= R *(0.12 + 1.2 * ease_k) *(1.0 + 0.14 * float(j))
                    var aa:float =(1.0 - kk) *(1.0 - kk)
                    var col5:= Color(1.0, 0.99, 1.0, 0.95 * aa) if j == 0 else(Color(0.86, 0.72, 1.0, 0.85 * aa) if j == 1 else Color(0.6, 0.38, 0.98, 0.75 * aa))
                    _ring_screen(c, sp1, rr5, col5, (38.0 *(1.0 - kk) + 7.0) if j == 0 else(16.0 *(1.0 - kk) + 2.5))
                for j in 28:
                    var ang6:= float(j) * TAU / 28.0 + 0.04 * sin(float(j) * 7.1)
                    var inner6:= R *(0.1 + 0.26 * k)
                    var outer6:= R *(0.38 + 1.15 * k) *(1.25 if j % 2 == 0 else 1.0)
                    var aa6:float = 0.88 * a * a
                    c.draw_line(sp1 + Vector2(cos(ang6), sin(ang6)) * inner6, sp1 + Vector2(cos(ang6), sin(ang6)) * outer6,
                        Color(0.98, 0.94, 1.0, aa6), 5.0 + 5.0 * a, true)
                    c.draw_line(sp1 + Vector2(cos(ang6), sin(ang6)) * inner6, sp1 + Vector2(cos(ang6), sin(ang6)) * outer6,
                        Color(0.64, 0.42, 1.0, aa6 * 0.65), 13.0 * a + 3.0, true)
                c.draw_circle(sp1, R * 0.24 *(1.0 - k * 0.6), Color(1.0, 0.99, 1.0, 0.86 * a))
        elif typ == "summon_circle":
            var sp2:Vector2 = pf["pos"]
            var srad:float = float(pf["radius"])
            var scol:Color = pf.get("color", Color("#ffd27a"))
            var grow:float = 0.35 + 0.65 * minf(1.0, k * 1.8)
            _draw_ground_circle(c, sp2, srad * grow, Color(scol.r, scol.g, scol.b, 0.1 + 0.12 * a),
                Color(scol.r, scol.g, scol.b, 0.82 * a), 4.0)
            _draw_ground_circle(c, sp2, srad * grow * 0.62, Color(0, 0, 0, 0),
                Color(0.86, 0.66, 1.0, 0.75 * a), 2.4, 26)
            var star_pts:= PackedVector2Array()
            for q in 11:
                var idx:= q % 5
                var ang7:= - PI * 0.5 + now * 0.6 + float(idx) * TAU * 2.0 / 5.0
                var pstar:= _proj_ground(sp2 + Vector2(cos(ang7), sin(ang7)) * srad * 0.82 * grow, 0.14)
                if pstar.x > -9000.0:
                    star_pts.append(pstar)
            if star_pts.size() >= 3:
                c.draw_polyline(star_pts, Color(1.0, 0.86, 0.55, 0.78 * a), 2.8, true)
            var spc:= _proj(world_of_px(sp2, 1.0))
            if spc.x > -9000.0:
                for j in 7:
                    var ang8:= float(j) * TAU / 7.0 + 0.3
                    var dist8:= 18.0 + 62.0 * k
                    var p8:= spc + Vector2(cos(ang8) * dist8, sin(ang8) * dist8 * 0.5 - 20.0 * k)
                    c.draw_circle(p8, 14.0 - 5.0 * k, Color(0.88, 0.86, 0.8, 0.46 * a))
                    c.draw_circle(p8 + Vector2(6, -5), 8.0 - 2.0 * k, Color(0.97, 0.95, 0.9, 0.36 * a))
func _draw_world(c:Control) -> void:
    if not _active or _rules == null:
        return
    if _cam == null:
        return
    var r = _rules
    var W:float = c.size.x
    var H:float = c.size.y
    var cam:= _cam
    var pulse:= 0.5 + 0.5 * sin(_time * 8.0)
    if meteor_active:
        var mk:= 1.0 - clampf(meteor_left / maxf(0.01, meteor_total), 0.0, 1.0)
        var melapsed:= maxf(0.0, meteor_total - meteor_left)
        var mp:Vector2 = r.player_pos
        _draw_ground_circle(c, mp, 2600.0, Color(1.0, 0.36, 0.2, 0.02 + 0.025 * mk), Color(1.0, 0.62, 0.34, 0.42), 2.5)
        if melapsed < 2.65:
            _draw_ground_circle(c, mp, 520.0, Color(1.0, 0.56, 0.28, 0.025 + 0.04 * mk), Color(1.0, 0.82, 0.52, 0.45 + 0.22 * pulse), 2.5)
        elif melapsed < 3.65:
            _draw_ground_circle(c, mp, 520.0, Color(1.0, 0.46, 0.24, 0.02 + 0.02 * pulse), Color(1.0, 0.62, 0.34, 0.36), 2.0)
        c.draw_rect(Rect2(0, 0, W, H), Color(0.65, 0.16, 0.06, 0.03 + 0.05 * mk + 0.02 * pulse))
    if sakura_ult_phase != "":
        var grow:= 1.0
        var phase_pulse:= 0.36 + 0.2 * sin(_time * 26.0)
        if sakura_ult_phase == "charge":
            grow = 0.35 + 0.65 *(1.0 - clampf(_levelup_open_t, 0.0, 0.0))
        var col:= Color(1.0, 0.55, 0.72, 0.16 + 0.1 * phase_pulse)
        var line_col:= Color(1.0, 0.72, 0.84, 0.75 if sakura_ult_phase == "release" else 0.55)
        _draw_ground_corridor(c, r.player_pos, sakura_ult_dir, sakura_ult_range, sakura_ult_half, col, line_col, 4.0 if sakura_ult_phase == "release" else 2.5)
        var end_px:Vector2 = r.player_pos + sakura_ult_dir * sakura_ult_range
        var a:= _proj(world_of_px(r.player_pos, 0.14))
        var b:= _proj(world_of_px(end_px, 0.14))
        if a.x > -9000.0 and b.x > -9000.0:
            c.draw_dashed_line(a, b, Color(1.0, 0.86, 0.92, 0.55), 3.0, 16.0, false, true)
    if not _slashes.is_empty():
        for sl in _slashes:
            var k:= clampf(float(sl["t"]) / float(sl["dur"]), 0.0, 1.0)
            var a:=(1.0 - k)
            var cc:Color = sl["color"]
            _draw_ground_corridor(c, sl["origin"], sl["dir"], float(sl["length"]) *(0.55 + 0.45 * k), float(sl["half"]) *(1.0 + 0.35 * k),
                Color(cc.r, cc.g, cc.b, 0.22 * a), Color(cc.r, cc.g, cc.b, 0.75 * a), 4.0)
    if not dash_state_now.is_empty() and bool(dash_state_now.get("active", false)):
        var ddir:Vector2 = dash_state_now.get("dir", Vector2(1, 0))
        var dstart:Vector2 = dash_state_now.get("start_pos", r.player_pos)
        var dpos:Vector2 = dash_state_now.get("pos", r.player_pos)
        var drem:= float(dash_state_now.get("remaining_px", 0.0))
        _draw_ground_corridor(c, dpos, ddir, drem + 40.0, 22.0 + 8.0, Color(1.0, 0.62, 0.8, 0.2), Color(1.0, 0.78, 0.88, 0.66), 3.0)
        _draw_ground_circle(c, dstart, 34.0, Color(1.0, 0.6, 0.8, 0.1), Color(1.0, 0.75, 0.86, 0.35), 2.0)
    if kirin_active:
        var kp:Vector2 = kirin_pos
        var krad:float = kirin_radius
        var kage:float = maxf(0.0, kirin_total - kirin_left)
        var building:= kage < 0.8
        var fa:= 0.1 + 0.06 * pulse +(0.16 if building else 0.0)
        _draw_ground_circle(c, kp, krad, Color(0.52, 0.72, 1.0, fa), Color(0.78, 0.9, 1.0, 0.82 if building else 0.55), 4.0 if building else 3.0)
        _draw_ground_circle(c, kp, krad * 0.55, Color(0, 0, 0, 0.0), Color(0.72, 0.86, 1.0, 0.4 + 0.25 * pulse), 2.0, 24)
        var cw:= world_of_px(kp, 0.2)
        var cp:= _proj(cw)
        if cp.x > -9000.0:
            c.draw_arc(cp, 26.0 + 6.0 * pulse, 0.0, TAU, 32, Color(0.82, 0.93, 1.0, 0.85), 3.0, true)
            c.draw_arc(cp, 40.0 + 10.0 * pulse, 0.0, TAU, 32, Color(0.62, 0.8, 1.0, 0.45), 2.0, true)
            if building:
                _txt_c(c, font_bold, cp.x, cp.y - 46.0, "麒 麟 降 临", 18, Color("#eaf5ff"))
    for e in r.enemies:
        if str(e.get("type", "")) != "rhino":
            continue
        var state:= str(e.get("rhino_state", "spent"))
        if state != "lock" and state != "wait" and state != "charge":
            continue
        if float(e.get("paralyze_t", 0.0)) > 0.0:
            continue
        var dir:Vector2 = e.get("rhino_dir", Vector2.ZERO)
        if dir.length() < 0.01:
            dir =(r.player_pos -(e.pos as Vector2))
            if dir.length() < 0.01:
                continue
            dir = dir.normalized()
        dir = dir.normalized()
        var half:= float(e.radius) + 22.0
        var ep:Vector2 = e.pos
        if state == "lock":
            var dist:= minf(420.0, maxf(240.0, (r.player_pos - ep).length()))
            _draw_ground_corridor(c, ep, dir, dist, half, Color(1.0, 0.72, 0.24, 0.1 + 0.05 * pulse), Color(1.0, 0.8, 0.36, 0.55 + 0.25 * pulse), 3.0)
        elif state == "wait":
            var dist2:= maxf(120.0, float(e.get("rhino_lock_distance", 240.0)))
            _draw_ground_corridor(c, ep, dir, dist2, half, Color(1.0, 0.28, 0.18, 0.22 + 0.08 * pulse), Color(1.0, 0.42, 0.28, 0.92), 4.5)
        else:
            var rem:= maxf(60.0, float(e.get("rhino_remaining", 120.0)))
            _draw_ground_corridor(c, ep, dir, rem, half * 0.92, Color(1.0, 0.34, 0.16, 0.3), Color(1.0, 0.58, 0.28, 0.95), 5.0)
            _draw_ground_corridor(c, ep - dir * 130.0, dir, 130.0, half * 0.8, Color(1.0, 0.45, 0.2, 0.16), Color(1.0, 0.6, 0.3, 0.35), 3.0)
        var top_w:= world_of_px(ep, 1.0 + float(e.radius) * 0.025 * 2.0 + 0.9)
        var tp:= _proj(top_w)
        if tp.x > -9000.0 and tp.x > -30.0 and tp.x < W + 30.0 and tp.y > -30.0 and tp.y < H + 30.0:
            c.draw_circle(tp, 14.0 + 2.0 * pulse, Color(0.85, 0.22, 0.14, 0.92))
            c.draw_arc(tp, 14.0 + 2.0 * pulse, 0.0, TAU, 24, Color(1.0, 0.82, 0.55, 0.9), 2.0, true)
            _txt_c(c, font_bold, tp.x, tp.y + 7.0, "!", 20, Color("#fff6e0"), false)
    if charging_now:
        var cf:= clampf(charge_now / 4.0, 0.0, 1.0)
        var cr:= 64.0 + 116.0 * cf
        var full:= cf >= 0.999
        var ccol:= Color(1.0, 0.78, 0.45, 0.82) if full else Color(1.0, 0.56, 0.74, 0.64)
        _draw_ground_circle(c, r.player_pos, cr, Color(1.0, 0.6, 0.78, 0.05 + 0.06 * cf), ccol, 2.5 + 1.5 * cf)
        if full:
            _draw_ground_circle(c, r.player_pos, cr + 12.0 + 8.0 * pulse, Color(0, 0, 0, 0), Color(1.0, 0.85, 0.55, 0.35 + 0.3 * pulse), 2.0)
    for wc in _warn_circles:
        var k:= clampf(float(wc["t"]) / float(wc["dur"]), 0.0, 1.0)
        var cc:Color = wc["color"]
        var rr:= float(wc["radius"]) *(0.92 + 0.08 * k)
        _draw_ground_circle(c, wc["center"], rr, Color(cc.r, cc.g, cc.b, 0.12 + 0.1 * k), Color(cc.r, cc.g, cc.b, 0.88 - 0.5 * k), 4.0)
        _draw_ground_circle(c, wc["center"], rr *(0.35 + 0.65 * k), Color(0, 0, 0, 0), Color(cc.r, cc.g, cc.b, 0.5 *(1.0 - k)), 2.0)
    _draw_pain_fx(c)
    for rg in _rings:
        var k:= clampf(float(rg["t"]) / float(rg["dur"]), 0.0, 1.0)
        var ease_k:= 1.0 - pow(1.0 - k, 2.2)
        var rr2:= float(rg["radius"]) * lerpf(float(rg["start"]), 1.0, ease_k)
        var cc2:Color = rg["color"]
        var alpha:=(1.0 - k)
        alpha = alpha * alpha if k > 0.5 else alpha
        _draw_ground_circle(c, rg["center"], rr2, Color(cc2.r, cc2.g, cc2.b, float(rg["fill"]) * alpha),
            Color(cc2.r, cc2.g, cc2.b, 0.82 * alpha), float(rg["width"]), 32)
    for b in _bolts:
        var k:= clampf(float(b["t"]) / float(b["dur"]), 0.0, 1.0)
        var p0:= _proj(b["from"])
        var p1:= _proj(b["to"])
        if p0.x < -9000.0 or p1.x < -9000.0:
            continue
        var pts:= PackedVector2Array()
        var seg:= 9
        var seed_v:= float(b["seed"])
        for i in range(seg + 1):
            var f:= float(i) / float(seg)
            var p:= p0.lerp(p1, f)
            if i > 0 and i < seg:
                var off:= sin(seed_v + float(i) * 2.7) * 26.0 *(1.0 - absf(f - 0.5) * 1.2)
                p += Vector2(off, 0.0)
            pts.append(p)
        var a:= 1.0 - k * k
        c.draw_polyline(pts, Color(0.55, 0.78, 1.0, 0.35 * a), 9.0, true)
        c.draw_polyline(pts, Color(0.88, 0.95, 1.0, 0.92 * a), 3.0, true)
        c.draw_circle(p1, 10.0 + 14.0 * k, Color(0.8, 0.92, 1.0, 0.75 * a))
        c.draw_arc(p1, 22.0 + 34.0 * k, 0.0, TAU, 20, Color(0.8, 0.92, 1.0, 0.55 * a), 3.0, true)
    if cam != null:
        var orb_n:= 0
        for o in r.xp_orbs:
            if orb_n >= 72:
                break
            var opx:Vector2 = o.get("pos", Vector2.ZERO)
            var op:= _proj(world_of_px(opx, 0.42))
            if op.x < -9000.0 or op.x < -20.0 or op.x > W + 20.0 or op.y < -20.0 or op.y > H + 20.0:
                continue
            var ot:= _time * 3.2 + float(int(o.get("id", 1))) * 0.7
            var pulse_o:= 0.5 + 0.5 * sin(ot)
            c.draw_circle(op, 9.0 + 2.5 * pulse_o, Color(0.35, 0.76, 1.0, 0.16 + 0.1 * pulse_o))
            c.draw_circle(op, 4.6 + 0.9 * pulse_o, Color(0.66, 0.92, 1.0, 0.96))
            c.draw_circle(op + Vector2(-1.4, -1.4), 1.6, Color(1, 1, 1, 0.92))
            orb_n += 1
        for bp in r.blood_packs:
            var bpx:Vector2 = bp.get("pos", Vector2.ZERO)
            var bpp:= _proj(world_of_px(bpx, 0.62))
            if bpp.x < -9000.0 or bpp.x < -24.0 or bpp.x > W + 24.0 or bpp.y < -24.0 or bpp.y > H + 24.0:
                continue
            var bt:= _time * 4.0
            var br:= 13.0 + 2.2 * sin(bt)
            c.draw_circle(bpp, br + 6.0, Color(1.0, 0.32, 0.4, 0.16))
            c.draw_circle(bpp, br, Color(0.94, 0.28, 0.36, 0.95))
            c.draw_rect(Rect2(bpp.x - 5.5, bpp.y - 1.9, 11.0, 3.8), Color(1.0, 0.96, 0.93, 0.96))
            c.draw_rect(Rect2(bpp.x - 1.9, bpp.y - 5.5, 3.8, 11.0), Color(1.0, 0.96, 0.93, 0.96))
            c.draw_arc(bpp, br + 8.0, 0.0, TAU, 24, Color(1.0, 0.66, 0.7, 0.45 + 0.25 *(0.5 + 0.5 * sin(bt))), 2.0, true)
    if _aim_kind != "" and _aim_current.distance_to(_aim_start) >= 24.0:
        var tg:= _aim_target_px()
        if not tg.is_empty():
            var kind:= str(tg.get("kind", ""))
            var col:= Color(1.0, 0.86, 0.58, 0.9) if _aim_kind == "ult" else Color(0.78, 0.88, 1.0, 0.9)
            if kind == "circle":
                _draw_ground_circle(c, tg["pos"], float(tg["radius"]), Color(col.r, col.g, col.b, 0.1), Color(col.r, col.g, col.b, 0.88), 3.5)
                var cen:= _proj(world_of_px(tg["pos"], 0.2))
                if cen.x > -9000.0:
                    c.draw_arc(cen, 16.0, 0.0, TAU, 24, col, 3.0, true)
                    c.draw_line(cen + Vector2(-26, 0), cen + Vector2(26, 0), col, 2.0, true)
                    c.draw_line(cen + Vector2(0, -26), cen + Vector2(0, 26), col, 2.0, true)
            elif kind == "corridor":
                if(tg["dir"] as Vector2).length() > 0.01:
                    _draw_ground_corridor(c, tg["pos"], tg["dir"], float(tg["length"]), float(tg["half"]), Color(col.r, col.g, col.b, 0.12), Color(col.r, col.g, col.b, 0.86), 3.5)
        c.draw_line(_aim_start, _aim_current, Color(0.02, 0.03, 0.04, 0.55), 6.0, true)
        c.draw_line(_aim_start, _aim_current, Color(1.0, 0.9, 0.7, 0.92), 2.5, true)
        var dv:= _aim_current - _aim_start
        if dv.length() > 1.0:
            var nd:= dv.normalized()
            var tip:= _aim_current
            c.draw_colored_polygon(PackedVector2Array([tip, tip - nd * 16.0 + nd.orthogonal() * 8.0, tip - nd * 16.0 - nd.orthogonal() * 8.0]), Color(1.0, 0.9, 0.7, 0.95))
    var player_px:Vector2 = r.player_pos
    for e in r.enemies:
        if bool(e.get("boss", false)):
            continue
        if bool(e.get("stealthed", false)):
            continue
        var ep:Vector2 = e["pos"]
        if ep.distance_squared_to(player_px) > 1500.0 * 1500.0:
            continue
        var r_px:= float(e["radius"])
        var top_w:= world_of_px(ep, 0.95 + r_px * 0.025 * 1.9)
        if cam.is_position_behind(top_w):
            continue
        var sp:= cam.unproject_position(top_w)
        if sp.x < -80.0 or sp.x > W + 80.0 or sp.y < -60.0 or sp.y > H + 60.0:
            continue
        var hp:= float(e["hp"])
        var mx:= maxf(1.0, float(e["max_hp"]))
        var frac:= clampf(hp / mx, 0.0, 1.0)
        var bw:= clampf(28.0 + r_px * 0.62, 34.0, 66.0)
        var bh:= 5.0 +(2.0 if r_px >= 27.0 else 0.0)
        var bx:= sp.x - bw * 0.5
        var by:= sp.y - 9.0
        c.draw_rect(Rect2(bx - 2.0, by - 2.0, bw + 4.0, bh + 4.0), Color(0.02, 0.028, 0.036, 0.86))
        c.draw_rect(Rect2(bx - 2.0, by - 2.0, bw + 4.0, bh + 4.0), Color(0, 0, 0, 0.5), false, 1.0)
        var fill:= Color("#ef6b4f")
        if bool(e.get("add", false)):
            fill = Color("#e8b25d")
        if float(e.get("paralyze_t", 0.0)) > 0.0:
            fill = Color("#7fb8ff")
        if frac > 0.0:
            c.draw_rect(Rect2(bx, by, maxf(2.0, bw * frac), bh), fill)
            c.draw_rect(Rect2(bx, by, maxf(2.0, bw * frac), 1.5), Color(1, 1, 1, 0.26))
        if str(e.get("rhino_state", "")) == "charge":
            _txt_c(c, font_bold, sp.x, by - 8.0, "冲撞!", 12, Color("#ffd27a"))
        elif float(e.get("paralyze_t", 0.0)) > 0.0:
            _txt_c(c, font_bold, sp.x, by - 8.0, "麻痹", 11, Color("#bfe0ff"))
    if _flash_t > 0.0 and _flash_total > 0.001:
        var fk:= clampf(_flash_t / _flash_total, 0.0, 1.0)
        c.draw_rect(Rect2(0, 0, W, H), Color(_flash_color.r, _flash_color.g, _flash_color.b, _flash_color.a * fk))
    if _hurt_t > 0.0:
        var hk:= clampf(_hurt_t / maxf(0.01, _hurt_total), 0.0, 1.0)
        c.draw_rect(Rect2(0, 0, W, H), Color(0.8, 0.12, 0.1, 0.07 * hk))
        var bands:=[[128.0, 0.035], [82.0, 0.05], [42.0, 0.075]]
        for b in bands:
            var bh:= float(b[0])
            var ba:= float(b[1])
            c.draw_rect(Rect2(0, 0, W, bh), Color(0.78, 0.12, 0.09, ba * hk))
            c.draw_rect(Rect2(0, H - bh, W, bh), Color(0.78, 0.12, 0.09, ba * hk))
    for d in _dmg:
        var k:= clampf(float(d["t"]) / float(d["dur"]), 0.0, 1.0)
        var w:Vector3 = d["world"]
        w.y += 1.0 * k
        var p:= _proj(w)
        if p.x < -9000.0:
            continue
        if p.x < -40.0 or p.x > W + 40.0 or p.y < -30.0 or p.y > H + 30.0:
            continue
        var a:= 1.0
        if k > 0.62:
            a = clampf((1.0 - k) / 0.38, 0.0, 1.0)
        var pop:= 1.0
        if k < 0.16:
            pop = 0.72 + 0.48 *(k / 0.16)
        var col:Color = d["color"]
        var size:= int(round(float(d["size"]) * pop))
        var pos:= p + Vector2(float(d["ox"]), float(d["oy"]) - 14.0 * k)
        var txt:= str(d["text"])
        var wdt:= _tw(font_bold, txt, size)
        if d["kind"] == "player":
            _txt(c, font_bold, Vector2(pos.x - wdt * 0.5, pos.y), "-" + txt, size, Color(col.r, col.g, col.b, a))
        elif d["kind"] == "heal":
            _txt(c, font_bold, Vector2(pos.x - wdt * 0.5, pos.y), "+" + txt, size, Color(col.r, col.g, col.b, a))
        else:
            _txt(c, font_bold, Vector2(pos.x - wdt * 0.5, pos.y), txt, size, Color(col.r, col.g, col.b, a))
func _draw_top(c:Control) -> void:
    if not _active or _rules == null:
        return
    var r = _rules
    var W:float = c.size.x
    var H:float = c.size.y
    var cx:float = W * 0.5
    var accent:= _hero_color
    var card:= Rect2(16.0, 14.0, 354.0, 124.0)
    c.draw_style_box(_ring_style["panel"], card)
    c.draw_rect(Rect2(16.0, 28.0, 4.0, 44.0), Color(accent.r, accent.g, accent.b, 0.95))
    _txt(c, font_bold, Vector2(32.0, 43.0), str(r.hero_name), 21, Color("#fff6e6"))
    var lv_txt:= "Lv.%d" % int(r.player_level)
    _txt_r(c, font_bold, 352.0, 42.0, lv_txt, 17, COL_GOLD)
    var hp:= float(r.player_hp)
    var mhp:= maxf(1.0, float(r.player_max_hp))
    var hpf:= clampf(hp / mhp, 0.0, 1.0)
    var hp_col:= Color("#e2574a")
    if hpf > 0.55:
        hp_col = Color("#e86a4a")
    elif hpf > 0.28:
        hp_col = Color("#e8a04a")
    else:
        hp_col = Color("#e84a4a")
    if r.is_player_invulnerable():
        hp_col = hp_col.lerp(Color("#ffd27a"), 0.45 + 0.25 * sin(_time * 18.0))
    _bar(c, Rect2(32.0, 53.0, 320.0, 17.0), hpf, hp_col, Color(0.02, 0.028, 0.036, 0.92), 6)
    _txt_c(c, font_bold, 192.0, 67.0, "%d / %d" %[int(ceil(hp)), int(round(mhp))], 12, Color("#fff8ec"))
    if hp < 35.0:
        var low_pulse:= 0.55 + 0.45 * sin(_time * 9.0)
        c.draw_arc(Vector2(40.0, 61.5), 9.0, 0.0, TAU, 20, Color(1.0, 0.45, 0.36, 0.7 * low_pulse), 2.0, true)
    var xp:= float(r.player_xp)
    var xpn:= maxf(1.0, float(r.player_xp_next))
    var xpf:= clampf(xp / xpn, 0.0, 1.0)
    _bar(c, Rect2(32.0, 76.0, 320.0, 7.0), xpf, COL_GOLD, Color(0.03, 0.04, 0.05, 0.9), 4)
    _txt(c, font_sans, Vector2(32.0, 98.0), "经验 %.0f / %.0f" %[xp, xpn], 11, Color(0.8, 0.84, 0.84, 0.95), false)
    _txt_r(c, font_mono, 352.0, 98.0, "NEXT %.0f" % maxf(0.0, xpn - xp), 10, Color(0.72, 0.77, 0.78, 0.9), false)
    var status:= ""
    var status_col:= COL_CREAM
    match _hero_id:
        "naruto":
            if not r.clones.is_empty():
                var mn:= 99.0
                for cl in r.clones:
                    mn = minf(mn, float(cl.get("life_t", 5.0)))
                status = "影分身 ×%d · 剩余 %.1fs" %[r.clones.size(), maxf(0.0, mn)]
                status_col = Color("#ffd08a")
            else:
                status = "影分身之术 · 待命（K）"
                status_col = COL_MUTED
        "sasuke":
            if float(r.ult_cd) > 0.05:
                status = "千鸟·麒麟 · 冷却 %.1fs" % float(r.ult_cd)
                status_col = COL_MUTED
            else:
                status = "千鸟·麒麟 · 就绪（L）"
                status_col = Color("#b9c6ff")
        "sakura":
            if charging_now:
                status = "蓄力中 %.1f / 4.0 （怪力加成 +%d%%）" %[charge_now, int(round(charge_now / 4.0 * 100.0))]
                status_col = Color("#ffc2d8")
            else:
                status = "蓄力 %.1f / 4.0 · 近身自动出拳" % charge_now
                status_col = COL_MUTED
        "madara":
            if susanoo_left > 0.0:
                status = "完全体·须佐能乎 %.1fs" % susanoo_left
                status_col = Color("#c9b0ff")
            elif reborn_used:
                status = "秽土转生 · 已触发"
                status_col = COL_MUTED
            else:
                status = "秽土转生 · 可用（致死复活 65%）"
                status_col = Color("#ffb0a0")
        _:
            status = ""
    c.draw_circle(Vector2(37.0, 113.0), 3.0, Color(status_col.r, status_col.g, status_col.b, 0.9))
    _txt(c, font_sans, Vector2(45.0, 117.0), status, 12, status_col, false)
    if _hero_id == "sakura" and charging_now:
        _bar(c, Rect2(270.0, 108.0, 82.0, 7.0), clampf(charge_now / 4.0, 0.0, 1.0), Color("#ff9ec4"), Color(0.03, 0.04, 0.05, 0.9), 4)
    var tp:= Rect2(cx - 192.0, 14.0, 384.0, 94.0)
    c.draw_style_box(_ring_style["panel"], tp)
    _txt(c, font_bold, Vector2(cx - 176.0, 45.0), "生存 " + _fmt_time(float(r.time)), 23, Color("#fff6e6"))
    _txt_r(c, font_bold, cx + 176.0, 45.0, "击杀 %d" % int(r.kills), 17, COL_GOLD)
    c.draw_rect(Rect2(cx - 4.0, 26.0, 1.0, 22.0), Color(0.91, 0.72, 0.44, 0.3))
    var pip_y:= 61.0
    var pip_gap:= 22.0
    var total_w:= pip_gap * 5.0
    for i in int(r.boss_total):
        var px:float = cx - total_w * 0.5 + pip_gap * float(i)
        if i < int(r.bosses_defeated):
            _diamond(c, Vector2(px, pip_y), 6.0, COL_GOLD)
            _diamond(c, Vector2(px, pip_y), 2.6, Color("#fff6e0"))
        else:
            var alive:bool = r.boss_alive and int(r.boss_index) == i
            var col:= Color(1.0, 0.52, 0.38, 0.75 + 0.25 * sin(_time * 7.0)) if alive else Color(0.45, 0.48, 0.5, 0.75)
            _diamond(c, Vector2(px, pip_y), 5.2, Color(0.02, 0.03, 0.04, 0.8))
            _diamond(c, Vector2(px, pip_y), 3.8, col)
    var next_text:= ""
    var next_col:= Color(0.84, 0.86, 0.85, 0.94)
    if r.boss_alive:
        next_text = "兽王战中 · 第 %d / %d 只" %[int(r.boss_index) + 1, int(r.boss_total)]
        next_col = Color("#ffc7a0")
    elif int(r.bosses_defeated) >= int(r.boss_total):
        next_text = "六道通灵王已伏诛 · 木叶安全"
        next_col = COL_GOLD
    elif r.mode == "play" and float(r.next_boss_in) >= 0.0 and str(r.next_boss_name) != "":
        next_text = "下一位：%s %s" %[str(r.next_boss_name), _fmt_time(float(r.next_boss_in))]
        next_col = Color("#ffd9a8")
        if float(r.next_boss_in) <= 10.0:
            next_col = next_col.lerp(Color("#ff8a70"), 0.5 + 0.5 * sin(_time * 10.0))
    elif int(r.bosses_defeated) == 5:
        next_text = "六道通灵王将在 60 秒后降临"
        next_col = Color("#ffd9a8")
    else:
        next_text = "兽王整备中…"
        next_col = COL_MUTED
    _txt_c(c, font_bold, cx, 88.0, next_text, 12, next_col)
    if r.boss_alive:
        var final_boss:= int(r.boss_index) == 5
        var bw:= 600.0 if final_boss else 540.0
        var bx:float = cx - bw * 0.5
        var by:= 116.0
        c.draw_style_box(_ring_style["boss_final" if final_boss else "boss"], Rect2(bx - 18.0, by, bw + 36.0, 70.0))
        var bname:= str(r.boss_name)
        _txt(c, font_title, Vector2(bx, by + 25.0), bname, 21, Color("#fff2e2"))
        _txt_r(c, font_bold, bx + bw, by + 24.0, ("最终首领" if final_boss else "第 %d / %d 只" %[int(r.boss_index) + 1, int(r.boss_total)]), 12, Color("#ffd27a") if final_boss else Color("#ffc0a0"))
        var bhp:= float(r.boss_hp)
        var bmax:= maxf(1.0, float(r.boss_max_hp))
        var bf:= clampf(bhp / bmax, 0.0, 1.0)
        var bh_col:= Color("#e04a3c") if not final_boss else Color("#e8483a")
        _bar(c, Rect2(bx, by + 35.0, bw, 19.0), bf, bh_col, Color(0.04, 0.018, 0.016, 0.94), 6)
        if bf > 0.012:
            var fill_w:=(bw - 3.0) * bf
            c.draw_rect(Rect2(bx + 1.5, by + 36.5, fill_w, 2.0), Color(1.0, 0.72, 0.56, 0.34))
            if final_boss:
                c.draw_rect(Rect2(bx + 1.5, by + 49.0, fill_w, 2.5), Color(0.98, 0.82, 0.5, 0.55))
        _txt_c(c, font_bold, cx, by + 50.0, "%d / %d" %[int(ceil(bhp)), int(round(bmax))], 12, Color("#fff6ea"))
        c.draw_rect(Rect2(bx + bw * 0.5 - 1.0, by + 35.0, 2.0, 19.0), Color(1.0, 0.9, 0.72, 0.35))
        if final_boss:
            var rune_c:= Vector2(bx - 32.0, by + 35.0)
            c.draw_arc(rune_c, 10.0, 0.0, TAU, 24, Color(0.95, 0.72, 0.42, 0.85), 2.0, true)
            c.draw_arc(rune_c, 5.5, 0.0, TAU, 20, Color(0.95, 0.72, 0.42, 0.7), 1.6, true)
            c.draw_circle(rune_c, 2.2, Color(0.95, 0.72, 0.42, 0.9))
            c.draw_arc(Vector2(bx + bw + 32.0, by + 35.0), 10.0, 0.0, TAU, 24, Color(0.95, 0.72, 0.42, 0.85), 2.0, true)
            c.draw_circle(Vector2(bx + bw + 32.0, by + 35.0), 3.2, Color(0.95, 0.72, 0.42, 0.9))
    if _boss_intro_t > 0.0:
        var total:= _boss_intro_total
        var k:= 1.0 - clampf(_boss_intro_t / total, 0.0, 1.0)
        var a:= 1.0
        if k < 0.14:
            a = k / 0.14
        elif k > 0.8:
            a =(1.0 - k) / 0.2
        a = clampf(a, 0.0, 1.0)
        var slide:=(1.0 - clampf(k / 0.16, 0.0, 1.0)) * -28.0
        var band_w:= minf(W - 150.0, 880.0)
        var bx:float = cx - band_w * 0.5
        var by:= 194.0 + slide
        c.draw_style_box(_ring_style["intro_band"], Rect2(bx, by, band_w, 132.0))
        c.draw_rect(Rect2(bx, by, band_w, 2.0), Color(0.95, 0.72, 0.42, 0.7 * a))
        c.draw_rect(Rect2(bx, by + 130.0, band_w, 2.0), Color(0.95, 0.72, 0.42, 0.7 * a))
        var final_b:= _boss_intro_index == 5
        _txt_c(c, font_mono, cx, by + 28.0, "精 英 通 灵 兽 王 来 袭", 13, Color(0.98, 0.78, 0.48, a))
        _txt_c(c, font_title, cx, by + 82.0, _boss_intro_name, 42, Color(1.0, 0.94, 0.84, a))
        var sub_txt:= "最终首领 · 第 6 / 6 只 · 击败它即可拯救木叶" if final_b else "第 %d / %d 只 · 击败全部 6 只兽王即可胜利" %[_boss_intro_index + 1, 6]
        _txt_c(c, font_sans, cx, by + 112.0, sub_txt, 14, Color(0.94, 0.82, 0.66, 0.95 * a))
        for side in[-1.0, 1.0]:
            _diamond(c, Vector2(cx + side * 220.0, by + 70.0), 7.0, Color(0.96, 0.74, 0.42, 0.8 * a))
            c.draw_line(Vector2(cx + side * 236.0, by + 70.0), Vector2(cx + side * 330.0, by + 70.0), Color(0.96, 0.74, 0.42, 0.5 * a), 1.5, true)
    if _boss_intro_t <= 0.0:
        if _banner_t > 0.0 and _banner_text != "":
            var bp:= 1.0 - clampf(_banner_t / maxf(0.01, _banner_total), 0.0, 1.0)
            var ba:= 1.0
            if bp < 0.12:
                ba = bp / 0.12
            elif bp > 0.78:
                ba =(1.0 - bp) / 0.22
            ba = clampf(ba, 0.0, 1.0)
            var bcol:= Color("#fff2dc")
            match _banner_kind:
                "good":bcol = Color("#ffe6a8")
                "pain":bcol = Color("#ffb08a")
                "skill":bcol = Color("#ffe0b0")
                "info":bcol = Color("#f4ead8")
            var tw:= _tw(font_bold, _banner_text, 21)
            var pill_w:= clampf(tw + 60.0, 240.0, W - 160.0)
            var pill_x:float = cx - pill_w * 0.5
            c.draw_style_box(_ring_style["pill"], Rect2(pill_x, 200.0, pill_w, 42.0))
            _txt_c(c, font_bold, cx, 228.0, _banner_text, 21, Color(bcol.r, bcol.g, bcol.b, ba))
        elif _alert_t > 0.0 and _alert_text != "":
            var aa:= clampf(_alert_t / 0.35, 0.0, 1.0)
            var aw:= _tw(font_bold, _alert_text, 20)
            var apill:= clampf(aw + 58.0, 220.0, W - 160.0)
            c.draw_style_box(_ring_style["pill"], Rect2(cx - apill * 0.5, 200.0, apill, 40.0))
            _txt_c(c, font_bold, cx, 227.0, _alert_text, 20, Color(1.0, 0.82, 0.55, aa))
    var tip:String = HERO_TIPS.get(_hero_id, "")
    if _hero_id == "madara" and susanoo_left > 0.0:
        tip = "完全体须佐：普攻 双刀横斩 / 技 双刀地裂斩（CD 9 秒）· 无敌 %.1f 秒" % susanoo_left
    if _hero_id == "madara" and susanoo_left <= 0.0 and str(r.mode) == "play":
        var hint_txt:= "长按 0.5 秒 = 完全体须佐"
        if _aim_kind == "ult":
            hint_txt = "继续按住… %d%%" % int(round(clampf(_ult_hold_t / _hold_limit, 0.0, 1.0) * 100.0))
        var hw:= _tw(font_bold, hint_txt, 12) + 28.0
        var hx:float = clampf(W - 108.0 - hw * 0.5, 12.0, W - hw - 12.0)
        var hy:float = H - 312.0
        c.draw_style_box(_ring_style["pill"], Rect2(hx, hy, hw, 28.0))
        _txt_c(c, font_bold, hx + hw * 0.5, hy + 19.0, hint_txt, 12, Color(1.0, 0.92, 0.64, 0.98))
    var tip2:= "WASD 移动 · J 普攻 · K 技能 · L 奥义 · Space 跳跃 · Esc 暂停 · 拖动技能/奥义可瞄准"
    if _mobile_hint:
        tip2 = "左下摇杆移动 · 右下按键施放 · 按住技能/奥义拖动可瞄准"
    var tw1:= _tw(font_sans, tip, 12)
    var tw2:= _tw(font_sans, tip2, 10)
    var tip_w:= clampf(maxf(tw1, tw2) + 44.0, 240.0, minf(620.0, maxf(240.0, W - 680.0)))
    var tip_y:= H - 50.0
    if _hero_id == "sakura":
        tip_y = H - 46.0
    c.draw_style_box(_ring_style["tip"], Rect2(cx - tip_w * 0.5, tip_y, tip_w, 44.0))
    if tip != "":
        _txt_c(c, font_sans, cx, tip_y + 19.0, tip, 12, Color(0.96, 0.94, 0.87, 0.94))
    _txt_c(c, font_sans, cx, tip_y + 36.0, tip2, 10, Color(0.86, 0.88, 0.86, 0.78))
    if _hero_id == "sakura":
        var cf2:= clampf(charge_now / 4.0, 0.0, 1.0)
        var cbar_w:= 240.0
        var cbar_x:float = cx - cbar_w * 0.5
        var cbar_y:float = H - 68.0
        var label:= "蓄力 %.1f / 4.0" % charge_now
        if cf2 >= 0.999:
            label = "蓄力已满 · 下一拳伤害 +100%"
        _txt_c(c, font_bold, cx, cbar_y - 7.0, label, 12, Color(1.0, 0.86, 0.62) if cf2 >= 0.999 else Color("#ffc2d8"))
        _bar(c, Rect2(cbar_x, cbar_y, cbar_w, 8.0), cf2, Color("#ffb35e") if cf2 >= 0.999 else Color("#ff9ec4"), Color(0.03, 0.04, 0.05, 0.9), 4)
class WorldCanvas extends Control:
    var ui = null
    func _draw() -> void:
        if ui != null:
            ui._draw_world(self)
class TopCanvas extends Control:
    var ui = null
    func _draw() -> void:
        if ui != null:
            ui._draw_top(self)
class JoystickView extends Control:
    signal vector_changed(vec:Vector2)
    var ui_owner = null
    var locked:= false
    var _active_touch:= -1
    var _mouse_active:= false
    var _knob:= Vector2.ZERO
    var _stick_radius:= 76.0
    var _dead_zone:= 0.13
    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_STOP
        focus_mode = Control.FOCUS_NONE
    func _update_stick(local_pos:Vector2) -> void:
        if locked:
            return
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
        if locked:
            return
        if event is InputEventScreenTouch:
            var st:= event as InputEventScreenTouch
            if st.pressed and _active_touch == -1:
                _active_touch = st.index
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
        var dim:= 0.55 if locked else 1.0
        draw_circle(c, r, Color(0.025, 0.045, 0.062, 0.46 * dim))
        draw_arc(c, r - 2.0, 0.0, TAU, 64, Color(0.92, 0.74, 0.46, 0.62 * dim), 2.4, true)
        draw_arc(c, r * 0.62, 0.0, TAU, 48, Color(0.92, 0.74, 0.46, 0.2 * dim), 1.4, true)
        for i in 4:
            var ang:= float(i) * PI * 0.5
            var dir:= Vector2(cos(ang), sin(ang))
            draw_line(c + dir *(r - 12.0), c + dir *(r - 5.0), Color(0.96, 0.84, 0.62, 0.72 * dim), 2.4, true)
        var kp:= c + _knob * _stick_radius
        draw_circle(kp + Vector2(0, 4.0), 38.0, Color(0, 0, 0, 0.28))
        draw_circle(kp, 36.0, Color(0.07, 0.1, 0.12, 0.62 * dim))
        draw_circle(kp, 31.0, Color(0.95, 0.89, 0.78, 0.95 * dim))
        draw_circle(kp + Vector2(-8.0, -9.0), 10.0, Color(1.0, 0.98, 0.93, 0.42 * dim))
        draw_arc(kp, 31.0, 0.0, TAU, 48, Color(0.9, 0.72, 0.43, 0.88 * dim), 2.2, true)
class ActionButton extends Control:
    signal pressed_down(screen_pos:Vector2)
    signal released(screen_pos:Vector2)
    var kind:= ""
    var icon_text:= "技":
        set(v):
            if icon_text != v:
                icon_text = v
                _redraw_if_ready()
    var name_text:= "技能":
        set(v):
            if name_text != v:
                name_text = v
                _redraw_if_ready()
    var key_text:= "K":
        set(v):
            if key_text != v:
                key_text = v
                _redraw_if_ready()
    var accent:= Color("#e8b25d"):
        set(v):
            if accent != v:
                accent = v
                _redraw_if_ready()
    var radius:= 40.0:
        set(v):
            if not is_equal_approx(radius, v):
                radius = v
                _redraw_if_ready()
    var cooldown:= 0.0:
        set(v):
            if not is_equal_approx(cooldown, v):
                cooldown = v
                _redraw_if_ready()
    var cooldown_max:= 1.0:
        set(v):
            if not is_equal_approx(cooldown_max, v):
                cooldown_max = v
                _redraw_if_ready()
    var hold_progress:= 0.0:
        set(v):
            if not is_equal_approx(hold_progress, v):
                hold_progress = v
                _redraw_if_ready()
    var dim:= false:
        set(v):
            if dim != v:
                dim = v
                _redraw_if_ready()
    var font_bold:Font
    var font_sans:Font
    var font_mono:Font
    var _down:= false
    var _touch_index:= -1
    var _mouse_down:= false
    var _pulse:= 0.0
    func _redraw_if_ready() -> void:
        if is_inside_tree():
            queue_redraw()
    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_STOP
        focus_mode = Control.FOCUS_NONE
        mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    func tick(delta:float) -> void:
        if _pulse > 0.0:
            _pulse = maxf(0.0, _pulse - delta * 5.0)
            queue_redraw()
    func pulse() -> void:
        _pulse = 1.0
        queue_redraw()
    func _to_view(local:Vector2) -> Vector2:
        return get_global_transform() * local
    func _begin(local:Vector2) -> void:
        if _down:
            return
        _down = true
        _pulse = 1.0
        pressed_down.emit(_to_view(local))
        queue_redraw()
    func _end(local:Vector2) -> void:
        if not _down:
            return
        _down = false
        released.emit(_to_view(local))
        queue_redraw()
    func cancel_press() -> void:
        _down = false
        _touch_index = -1
        _mouse_down = false
        hold_progress = 0.0
        queue_redraw()
    func _gui_input(event:InputEvent) -> void:
        if event is InputEventScreenTouch:
            var st:= event as InputEventScreenTouch
            if st.pressed and _touch_index == -1 and not _down:
                _touch_index = st.index
                _begin(st.position)
            elif not st.pressed and st.index == _touch_index:
                _touch_index = -1
                _end(st.position)
            accept_event()
        elif event is InputEventMouseButton:
            var mb:= event as InputEventMouseButton
            if mb.button_index == MOUSE_BUTTON_LEFT:
                if mb.pressed:
                    _mouse_down = true
                    _begin(mb.position)
                elif _mouse_down:
                    _mouse_down = false
                    _end(mb.position)
                accept_event()
    func _draw() -> void:
        var c:= size * 0.5
        var rr:= radius *(1.0 - 0.05 * _pulse) *(0.94 if _down else 1.0)
        var cd:= maxf(0.0, cooldown)
        var on_cd:= cd > 0.02
        draw_circle(c + Vector2(0, 4), rr + 2.0, Color(0, 0, 0, 0.34))
        draw_circle(c, rr, Color(0.052, 0.072, 0.092, 0.92 if not _down else 0.98))
        draw_arc(c, rr - 2.0, 0.0, TAU, 56, Color(accent.r, accent.g, accent.b, 0.92 if not on_cd else 0.38), 3.2, true)
        draw_arc(c, rr - 7.0, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.26 if not on_cd else 0.12), 1.3, true)
        if _down or _pulse > 0.0:
            draw_arc(c, rr - 1.0, 0.0, TAU, 40, Color(1.0, 0.94, 0.8, 0.55 * _pulse), 5.0, true)
        if on_cd and cooldown_max > 0.001:
            var frac:= clampf(cd / cooldown_max, 0.0, 1.0)
            var pts:= PackedVector2Array([c])
            var steps:= 36
            for i in range(steps + 1):
                var a:= - PI * 0.5 + TAU * frac * float(i) / float(steps)
                pts.append(c + Vector2(cos(a), sin(a)) *(rr - 5.0))
            if pts.size() >= 3:
                draw_colored_polygon(pts, Color(0.015, 0.022, 0.03, 0.68))
            draw_arc(c, rr - 4.0, - PI * 0.5, - PI * 0.5 + TAU * frac, 40, Color(accent.r, accent.g, accent.b, 0.75), 3.0, true)
        if hold_progress > 0.001:
            draw_arc(c, rr - 1.0, - PI * 0.5, - PI * 0.5 + TAU * clampf(hold_progress, 0.0, 1.0), 44, Color(1.0, 0.92, 0.64, 0.98), 5.0, true)
        var icon_size:= int(clampf(rr * 0.58, 17.0, 30.0))
        var name_size:= int(clampf(rr * 0.27, 10.0, 13.0))
        var icon_col:= accent.lightened(0.32)
        if on_cd:
            icon_col = Color(0.64, 0.67, 0.69, 0.9)
        if _down:
            icon_col = Color(1.0, 0.98, 0.92)
        if on_cd:
            var cd_txt:= "%.1f" % cd if cd < 10.0 else "%d" % int(ceil(cd))
            var w:= _tw(font_bold, cd_txt, icon_size + 2)
            draw_string_outline(font_bold, c + Vector2(- w * 0.5, icon_size * 0.36), cd_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, icon_size + 2, 4, Color(0.02, 0.03, 0.04, 0.75))
            draw_string(font_bold, c + Vector2(- w * 0.5, icon_size * 0.36), cd_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, icon_size + 2, Color("#fff4e2"))
            var nm_w:= _tw(font_sans, name_text, name_size)
            draw_string(font_sans, c + Vector2(- nm_w * 0.5, rr * 0.56), name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size, Color(0.82, 0.84, 0.84, 0.86))
        else:
            var iw:= _tw(font_bold, icon_text, icon_size)
            draw_string_outline(font_bold, c + Vector2(- iw * 0.5, icon_size * 0.34 - rr * 0.1), icon_text, HORIZONTAL_ALIGNMENT_LEFT, -1, icon_size, 4, Color(0.02, 0.03, 0.04, 0.72))
            draw_string(font_bold, c + Vector2(- iw * 0.5, icon_size * 0.34 - rr * 0.1), icon_text, HORIZONTAL_ALIGNMENT_LEFT, -1, icon_size, icon_col)
            var nw:= _tw(font_sans, name_text, name_size)
            draw_string_outline(font_sans, c + Vector2(- nw * 0.5, rr * 0.58), name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size, 3, Color(0.02, 0.03, 0.04, 0.7))
            draw_string(font_sans, c + Vector2(- nw * 0.5, rr * 0.58), name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size, Color(0.96, 0.92, 0.84, 0.96))
        if key_text != "":
            var ks:= 10
            var kw:= _tw(font_mono, key_text, ks) + 12.0
            var kp:= c + Vector2(rr * 0.52, - rr * 0.92)
            var kr:= Rect2(kp.x, kp.y, kw, 18.0)
            draw_style_box(_flat_pill(), kr)
            draw_string(font_mono, Vector2(kp.x + 6.0, kp.y + 13.0), key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, ks, Color(0.96, 0.9, 0.8, 0.96))
    func _flat_pill() -> StyleBoxFlat:
        var sb:= StyleBoxFlat.new()
        sb.bg_color = Color(0.028, 0.038, 0.05, 0.88)
        sb.set_corner_radius_all(9)
        sb.set_border_width_all(1)
        sb.border_color = Color(0.91, 0.72, 0.44, 0.5)
        return sb
    func _tw(font:Font, text:String, size:int) -> float:
        if font == null:
            return float(text.length() * size) * 0.6
        return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
