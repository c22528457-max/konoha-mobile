extends Node3D
signal request_restart
signal request_change_hero
signal request_title
const GameRulesScript = preload("res://scripts/game_rules.gd")
const BattleUIScript = preload("res://scripts/battle_ui.gd")
const BattleEnemyViewScript = preload("res://scripts/battle_enemy_view.gd")
const BattleFxScript = preload("res://scripts/battle_fx.gd")
const DevaCutsceneScript = preload("res://scripts/deva_cutscene.gd")
const PainBossFxScript = preload("res://scripts/pain_boss_fx.gd")
const HeroSkillCinematicsScript = preload("res://scripts/hero_skill_cinematics.gd")
const PX2M:= 0.025
const MAP_ANCHOR_PX:= Vector2(360.0, 700.0)
const CAMERA_PITCH:= 50.0
const CAMERA_DISTANCE:= 17.0
const CAMERA_FOV:= 50.0
const CAMERA_YAW:= 0.0
const BOSS_VISUAL_SCALE:= 1.22
const BOSS_CHAMELEON_VISUAL_SCALE:= 1.45
const MADARA_ULT_HOLD:= 0.5
const ENEMY_BASE_RADIUS_PX:={"chameleon":18.0, "panda":27.0, "rhino":28.0, "crab":21.0}
const HERO_IDS:=["naruto", "sasuke", "sakura", "madara"]
const ENEMY_TYPES:=["rhino", "crab", "panda", "chameleon"]
const MINION_POOL_KEY:= "minion"
const PAIN_ACTOR_IDS:=["pain_human", "pain_hell", "pain_animal", "pain_deva", "pain_asura", "pain_preta"]
var player = null
var camera_rig = null
var terrain = null
var world_root = null
var hud = null
var ui:CanvasLayer = null
var fx:Node3D = null
var _pain_fx:Node = null
var _hero_cine:Node = null
var rules = null
var active:= false
var capture_keys:= true
var audio_enabled:= true
var _paused:= false
var _hero_id:= "naruto"
var _anchor:= Vector3.ZERO
var _scenes:Dictionary ={}
var _assets_loaded:= false
var _mobile_hint:= false
var _time:= 0.0
var _reborn_used:= false
var _cutscene_active:= false
var _deva_cutscene:Node = null
var _deva_cutscene_played:= false
var _views_hidden_for_cutscene:= false
var _enemy_views:Dictionary ={}
var _enemy_pools:Dictionary ={}
var _minion_views:Dictionary ={}
var _dying_views:Array[Dictionary] =[]
var _prev_enemy_px:Dictionary ={}
var _clone_views:Dictionary ={}
var _hero_rig:Node3D = null
var _hero_model:Node3D = null
var _fallback_hero_node:Node3D = null
var _hero_action_t:= 0.0
var _hero_action_dur:= 0.24
var _hero_action_kind:= "attack"
var _hero_hurt_t:= 0.0
var _hero_mats:Dictionary ={}
var _hero_ap:AnimationPlayer = null
var _hero_anims:Array[String] =[]
var _hero_action_anim:= ""
var _hero_action_anim_left:= 0.0
var _hero_move_time:= 0.0
var _hero_loco:= "Idle"
var _madara_susanoo_nodes:Array[Node3D] =[]
var _cam_saved:Dictionary ={}
var _shake_t:= 0.0
var _shake_dur:= 0.0
var _shake_strength:= 0.0
var _shake_on:= false
var _susanoo_left:= 0.0
var _kirin_active:= false
var _kirin_left:= 0.0
var _kirin_total:= 3.0
var _kirin_pos:= Vector2.ZERO
var _kirin_radius:= 330.0
var _meteor_active:= false
var _meteor_left:= 0.0
var _meteor_total:= 5.0
var _susanoo_collision_on:= false
var _sakura_phase:= ""
var _sakura_punch_left:= 0.0
var _sakura_dir:= Vector2.ZERO
var _sakura_range:= 780.0
var _sakura_half:= 84.0
var _dash_was_active:= false
var _kb_ult_down:= false
var _kb_ult_t:= 0.0
var _kb_ult_fired:= false
var _sfx_pool:Array[AudioStreamPlayer] =[]
var _sfx_streams:Dictionary ={}
var _audio_ready:= false
func _ready() -> void:
    set_process(true)
    set_process_unhandled_input(true)
    visible = true
func setup(p_player, p_camera_rig, p_terrain, p_world_root, p_hud = null) -> void:
    player = p_player
    camera_rig = p_camera_rig
    terrain = p_terrain
    world_root = p_world_root
    hud = p_hud
    if not _assets_loaded:
        _load_assets()
    if ui == null:
        _ensure_ui()
    if fx == null:
        _ensure_fx()
    _ensure_pain_fx()
    _ensure_hero_cine()
    _setup_audio()
func _ensure_ui() -> void:
    if ui != null and is_instance_valid(ui):
        return
    ui = BattleUIScript.new()
    ui.name = "BattleUI"
    add_child(ui)
    _connect_ui()
func _ensure_fx() -> void:
    if fx != null and is_instance_valid(fx):
        return
    fx = BattleFxScript.new()
    fx.name = "BattleFx"
    add_child(fx)
func _ensure_pain_fx() -> void:
    if _pain_fx != null and is_instance_valid(_pain_fx):
        return
    _pain_fx = PainBossFxScript.new()
    _pain_fx.name = "PainBossFx"
    add_child(_pain_fx)
    _pain_fx.setup(Callable(self, "_px_to_world"))
func _ensure_hero_cine() -> void:
    if _hero_cine != null and is_instance_valid(_hero_cine):
        return
    _hero_cine = HeroSkillCinematicsScript.new()
    _hero_cine.name = "HeroSkillCinematics"
    add_child(_hero_cine)
    if player != null and camera_rig != null:
        _hero_cine.setup(Callable(self, "_px_to_world"), player, camera_rig)
func _connect_ui() -> void:
    if ui == null:
        return
    ui.attack_pressed.connect(func():press_attack())
    ui.skill_pressed.connect(func():press_skill())
    ui.ult_pressed.connect(func():press_ult())
    ui.ult_hold.connect(_on_ult_hold)
    ui.jump_pressed.connect(func():handle_jump())
    ui.skill_aimed.connect(_on_skill_aimed)
    ui.ult_aimed.connect(_on_ult_aimed)
    ui.pause_pressed.connect(func():set_paused(true))
    ui.resume_pressed.connect(func():set_paused(false))
    ui.restart_pressed.connect(_on_request_restart)
    ui.change_hero_pressed.connect(_on_request_change_hero)
    ui.title_pressed.connect(_on_request_title)
    ui.upgrade_picked.connect(_on_upgrade_picked)
func _load_assets() -> void:
    _assets_loaded = true
    for hid in HERO_IDS:
        _store_scene("hero_" + hid, "res://assets/actors/hero_%s.glb" % hid)
    for et in ENEMY_TYPES:
        _store_scene("monster_" + et, "res://assets/actors/monster_%s.glb" % et)
    for pa in PAIN_ACTOR_IDS:
        _store_scene(pa, "res://assets/actors/%s.glb" % pa)
func _store_scene(key:String, path:String) -> void:
    if _scenes.has(key):
        return
    var res = null
    if ResourceLoader.exists(path):
        res = load(path)
    if res is PackedScene:
        _scenes[key] = res
        return
    if FileAccess.file_exists(path):
        res = _runtime_load_glb(path)
        if res is PackedScene:
            _scenes[key] = res
            print("[Battle] runtime-loaded GLB(not imported):%s" % path)
            return
    push_warning("BattleController:missing asset " + path)
func _runtime_load_glb(path:String) -> PackedScene:
    if not ClassDB.class_exists("GLTFDocument"):
        return null
    var doc:= GLTFDocument.new()
    var state:= GLTFState.new()
    var err:= doc.append_from_file(path, state)
    if err != OK:
        push_warning("BattleController:GLTF parse failed(%d):%s" %[err, path])
        return null
    var node:= doc.generate_scene(state)
    if node == null:
        return null
    var ps:= PackedScene.new()
    var perr:= ps.pack(node)
    node.free()
    if perr != OK:
        push_warning("BattleController:GLTF pack failed(%d):%s" %[perr, path])
        return null
    return ps
func _setup_audio() -> void:
    if _audio_ready:
        return
    _audio_ready = true
    for pth in["res://assets/audio/land.wav", "res://assets/audio/jump.wav",
            "res://assets/audio/shinra_tensei.wav", "res://assets/audio/naraka_judgment.wav",
            "res://assets/audio/asura_barrage.wav", "res://assets/audio/human_soul.wav",
            "res://assets/audio/preta_absorb.wav"]:
        if ResourceLoader.exists(pth):
            var st = load(pth)
            if st is AudioStream:
                _sfx_streams[pth.get_file().get_basename()] = st
    for i in 4:
        var p:= AudioStreamPlayer.new()
        p.name = "BattleSfx%d" % i
        add_child(p)
        _sfx_pool.append(p)
func _play_sfx(key:String, gain_db:float = -8.0, pitch:float = 1.0) -> void:
    if not audio_enabled or not _audio_ready or _sfx_pool.is_empty():
        return
    if not _sfx_streams.has(key):
        return
    var p:AudioStreamPlayer = null
    for cand in _sfx_pool:
        if not cand.playing:
            p = cand
            break
    if p == null:
        return
    p.stream = _sfx_streams[key]
    p.volume_db = gain_db
    p.pitch_scale = pitch
    p.play()
func start(hero_id:String) -> void:
    if not _assets_loaded:
        _load_assets()
    if player == null or not is_instance_valid(player):
        push_error("BattleController.start:player is null")
        return
    _ensure_ui()
    _ensure_fx()
    _ensure_pain_fx()
    _ensure_hero_cine()
    if _hero_cine != null and player != null and camera_rig != null:
        _hero_cine.setup(Callable(self, "_px_to_world"), player, camera_rig)
    if active or rules != null:
        _teardown_session(false)
    _hero_id = hero_id if HERO_IDS.has(hero_id) else "naruto"
    _paused = false
    _reborn_used = false
    _cutscene_active = false
    _deva_cutscene_played = false
    _views_hidden_for_cutscene = false
    _restore_world_variant()
    _anchor = Vector3(player.global_position.x, _ground_y(player.global_position.x, player.global_position.z), player.global_position.z)
    rules = GameRulesScript.new()
    rules.event.connect(_on_rule_event)
    _reset_timers()
    _save_camera()
    _apply_battle_camera()
    _apply_hero_visual(_hero_id)
    if player.get("yaw_target") != null:
        player.yaw_target = 0.0
    if player.has_method("set_move_input"):
        player.set_move_input(Vector3.ZERO, false)
    if player.has_method("set_move_speed_override"):
        player.set_move_speed_override(0.0)
    var gp:Vector3 = player.global_position
    player.global_position = Vector3(gp.x, _ground_y(gp.x, gp.z), gp.z)
    active = true
    _prev_enemy_px.clear()
    if fx != null:
        fx.clear_all()
    if _pain_fx != null and is_instance_valid(_pain_fx):
        _pain_fx.clear_all()
    if _hero_cine != null and is_instance_valid(_hero_cine):
        _hero_cine.clear_all()
    ui.open_battle(rules, camera_rig, terrain, _anchor, _hero_id, _mobile_hint)
    rules.start(_hero_id)
    ui.set_hero(_hero_id)
    _sync_ui_state()
    _animate_hero(0.0)
    _play_sfx("jump", -16.0, 0.7)
func stop() -> void:
    if ui != null and is_instance_valid(ui):
        ui.close_battle()
    _teardown_session(true)
    if rules != null and rules.event.is_connected(_on_rule_event):
        rules.event.disconnect(_on_rule_event)
    rules = null
    active = false
    _paused = false
    _kb_ult_down = false
    _kb_ult_fired = false
    if player != null and is_instance_valid(player):
        if player.has_method("set_move_input"):
            player.set_move_input(Vector3.ZERO, false)
        if player.has_method("set_move_speed_override"):
            player.set_move_speed_override(-1.0)
        if player.get("dash_active") != null:
            player.dash_active = false
        if player.get("velocity") != null:
            var v:Vector3 = player.velocity
            player.velocity = Vector3(0.0, v.y, 0.0)
        if player.has_method("set_input_enabled"):
            player.set_input_enabled(true)
func is_active() -> bool:
    return active
func set_paused(p:bool) -> void:
    if not active:
        return
    if p:
        if rules == null or rules.mode != "play" or _paused:
            return
        _paused = true
        _kb_ult_down = false
        _kb_ult_fired = false
        if ui != null:
            ui.set_paused(true)
    else:
        if not _paused:
            return
        _paused = false
        if ui != null:
            ui.set_paused(false)
func is_paused() -> bool:
    return _paused
func is_input_blocked() -> bool:
    if not active or _paused or rules == null:
        return true
    if _cutscene_active:
        return true
    if rules.mode != "play":
        return true
    if ui != null and ui.is_any_overlay_open():
        return true
    return false
func get_joystick_vec() -> Vector2:
    if is_input_blocked() or ui == null:
        return Vector2.ZERO
    return ui.get_joystick_vec()
func press_attack() -> bool:
    if is_input_blocked() or rules == null:
        return false
    return rules.player_attack()
func press_skill(aim:Vector2 = Vector2.ZERO) -> bool:
    if is_input_blocked() or rules == null:
        return false
    var use_aim:= aim
    if _hero_id == "sakura" and use_aim.length() <= 0.001:
        var mv:= _move_input_2d()
        if mv.length() > 0.15:
            use_aim = mv.normalized()
    return rules.cast_skill(use_aim)
func press_ult(aim:Vector2 = Vector2.ZERO) -> bool:
    if is_input_blocked() or rules == null:
        return false
    return rules.cast_ult(aim)
func handle_jump() -> bool:
    if is_input_blocked() or player == null or not is_instance_valid(player):
        return false
    if player.has_method("request_jump"):
        player.request_jump()
        return true
    return false
func handle_ult_down() -> void:
    if is_input_blocked():
        return
    if _hero_id == "madara":
        _kb_ult_down = true
        _kb_ult_t = 0.0
        _kb_ult_fired = false
    else:
        press_ult()
func handle_ult_up() -> void:
    if _hero_id != "madara" or not _kb_ult_down:
        return
    _kb_ult_down = false
    if not _kb_ult_fired and not is_input_blocked():
        press_ult()
    _kb_ult_fired = false
func _on_ult_hold() -> void:
    if is_input_blocked() or rules == null:
        return
    rules.cast_ult_hold()
func _on_skill_aimed(drag:Vector2) -> void:
    if is_input_blocked():
        return
    var w2:= _screen_drag_to_world2d(drag)
    press_skill(w2)
func _on_ult_aimed(drag:Vector2) -> void:
    if is_input_blocked() or rules == null:
        return
    var w2:= _screen_drag_to_world2d(drag)
    if _hero_id == "sasuke":
        var aim:Vector2 = rules.player_pos + w2 * 2.4 * float(rules.skill_rad_mult)
        rules.cast_ult(aim)
    else:
        rules.cast_ult(w2)
func _press_upgrade_key(index:int) -> void:
    if rules == null or rules.mode != "levelup" or _paused:
        return
    if ui != null and not ui.pick_upgrade_by_key(index):
        return
    rules.choose_upgrade(index)
func _on_upgrade_picked(index:int) -> void:
    if rules == null or rules.mode != "levelup" or _paused:
        return
    rules.choose_upgrade(index)
func _screen_drag_to_world2d(drag:Vector2) -> Vector2:
    if camera_rig != null and camera_rig.has_method("get_right_ground") and camera_rig.has_method("get_forward_ground"):
        var rg:Vector3 = camera_rig.get_right_ground()
        var fg:Vector3 = camera_rig.get_forward_ground()
        var d3:= rg * drag.x + fg *(- drag.y)
        return Vector2(d3.x, d3.z)
    return drag
func _move_input_2d() -> Vector2:
    if player != null and is_instance_valid(player):
        var md = player.get("move_dir")
        if md is Vector3 and(md as Vector3).length() > 0.1:
            return Vector2(md.x, md.z)
    if ui != null:
        var j:Vector2 = ui.get_joystick_vec()
        if j.length() > 0.12:
            var w:= _screen_drag_to_world2d(j)
            if w.length() > 0.001:
                return w.normalized()
    return Vector2.ZERO
func _unhandled_input(event:InputEvent) -> void:
    if not active or not capture_keys:
        return
    if _cutscene_active:
        return
    if not(event is InputEventKey):
        return
    var ke:= event as InputEventKey
    if ke.echo:
        return
    var key:= ke.keycode
    var pressed:= ke.pressed
    if key == KEY_ESCAPE:
        if pressed:
            if _paused:
                set_paused(false)
            elif rules != null and rules.mode == "play":
                set_paused(true)
        get_viewport().set_input_as_handled()
        return
    if _paused:
        if pressed and(key == KEY_ENTER or key == KEY_KP_ENTER):
            set_paused(false)
            get_viewport().set_input_as_handled()
        return
    if rules == null:
        return
    if rules.mode == "levelup":
        if pressed:
            match key:
                KEY_1, KEY_KP_1:
                    _press_upgrade_key(0)
                    get_viewport().set_input_as_handled()
                KEY_2, KEY_KP_2:
                    _press_upgrade_key(1)
                    get_viewport().set_input_as_handled()
                KEY_3, KEY_KP_3:
                    _press_upgrade_key(2)
                    get_viewport().set_input_as_handled()
        return
    if rules.mode != "play":
        return
    match key:
        KEY_J:
            if pressed:
                press_attack()
            get_viewport().set_input_as_handled()
        KEY_K:
            if pressed:
                press_skill()
            get_viewport().set_input_as_handled()
        KEY_L:
            if pressed:
                handle_ult_down()
            else:
                handle_ult_up()
            get_viewport().set_input_as_handled()
        KEY_SPACE:
            if pressed:
                handle_jump()
            get_viewport().set_input_as_handled()
        KEY_P:
            if pressed:
                set_paused(true)
            get_viewport().set_input_as_handled()
func _on_request_restart() -> void:
    var hero:= _hero_id
    request_restart.emit()
    if active or rules != null:
        start(hero)
func _on_request_change_hero() -> void:
    stop()
    request_change_hero.emit()
func _on_request_title() -> void:
    stop()
    request_title.emit()
func restart() -> void:
    _on_request_restart()
func change_hero() -> void:
    _on_request_change_hero()
func return_to_title() -> void:
    _on_request_title()
func _process(delta:float) -> void:
    if not active:
        return
    _time += delta
    if _cutscene_active:
        return
    _update_camera_shake(delta)
    if rules == null:
        return
    if _kb_ult_down and not _kb_ult_fired:
        if is_input_blocked():
            _kb_ult_down = false
        else:
            _kb_ult_t += delta
            if _kb_ult_t >= MADARA_ULT_HOLD:
                _kb_ult_fired = true
                rules.cast_ult_hold()
    if _paused:
        _set_speed(0.0, delta, true)
        _sync_ui_state()
        return
    var px:= _world_to_px(player.global_position)
    if rules.mode == "play":
        rules.set_player_pos(px)
        var md:Vector3 = player.get("move_dir") if player != null else Vector3.ZERO
        if md is Vector3 and(md as Vector3).length() > 0.08 and not rules.is_player_move_locked():
            rules.set_player_facing(Vector2(md.x, md.z).normalized())
    rules.update(delta)
    if _cutscene_active:
        return
    if rules.mode == "play":
        _tick_battle_timers(delta)
    _sync_dash(delta)
    _set_speed(rules.get_move_speed_px() * PX2M, delta, rules.is_player_move_locked() or rules.mode != "play")
    _sync_ui_state()
    _sync_enemy_views(delta)
    _sync_minion_views(delta)
    _sync_clone_views(delta)
    _animate_hero(delta)
    if fx != null:
        var fx_dt:float = delta if rules.mode == "play" else 0.0
        fx.tick(fx_dt, rules.projectiles, Callable(self, "_px_to_world"))
        var sus_on:bool = _susanoo_left > 0.0 and rules.mode == "play"
        var sus_moving:= false
        if sus_on:
            sus_moving = _move_input_2d().length() > 0.12 and not rules.is_player_move_locked()
        _sync_susanoo_collision(sus_on)
        fx.set_susanoo(sus_on, player.global_position, fx_dt, sus_moving, deg_to_rad(float(player.current_yaw)))
    if _pain_fx != null and is_instance_valid(_pain_fx):
        _pain_fx.tick(delta if rules.mode == "play" else 0.0)
    if _hero_cine != null and is_instance_valid(_hero_cine):
        _hero_cine.tick(delta if rules.mode == "play" else 0.0)
func _tick_battle_timers(delta:float) -> void:
    if _susanoo_left > 0.0:
        _susanoo_left = maxf(0.0, _susanoo_left - delta)
        if _susanoo_left <= 0.0:
            _sync_susanoo_collision(false)
    if _kirin_left > 0.0:
        _kirin_left = maxf(0.0, _kirin_left - delta)
        if _kirin_left <= 0.0:
            _kirin_active = false
    if _meteor_left > 0.0:
        _meteor_left = maxf(0.0, _meteor_left - delta)
        if _meteor_left <= 0.0:
            _meteor_active = false
    if _sakura_punch_left > 0.0:
        _sakura_punch_left = maxf(0.0, _sakura_punch_left - delta)
        if _sakura_punch_left <= 0.0:
            _sakura_phase = ""
func _sync_ui_state() -> void:
    if ui == null or not is_instance_valid(ui):
        return
    ui.sakura_ult_phase = _sakura_phase if rules != null and rules.mode == "play" else ""
    ui.sakura_ult_dir = _sakura_dir
    ui.sakura_ult_range = _sakura_range
    ui.sakura_ult_half = _sakura_half
    ui.kirin_active = _kirin_active and rules != null and rules.mode == "play"
    ui.kirin_pos = _kirin_pos
    ui.kirin_radius = _kirin_radius
    ui.kirin_left = _kirin_left
    ui.kirin_total = maxf(0.01, _kirin_total)
    ui.kirin_age = maxf(0.0, _kirin_total - _kirin_left)
    ui.meteor_active = _meteor_active and rules != null and rules.mode == "play"
    ui.meteor_left = _meteor_left
    ui.meteor_total = maxf(0.01, _meteor_total)
    ui.susanoo_left = _susanoo_left
    ui.reborn_used = _reborn_used
func _sync_susanoo_collision(on:bool) -> void:
    if on == _susanoo_collision_on:
        return
    _susanoo_collision_on = on
    if player == null or not is_instance_valid(player):
        return
    if on:
        if player.has_method("set_body_radius"):
            player.set_body_radius(2.4)
    else:
        if player.has_method("reset_collision_radius"):
            player.reset_collision_radius()
func _set_speed(speed_mps:float, delta:float, lock:bool) -> void:
    if player == null or not is_instance_valid(player):
        return
    if player.has_method("set_move_speed_override"):
        player.set_move_speed_override(speed_mps)
    if lock:
        if not bool(player.get("dash_active") if player.get("dash_active") != null else false):
            if player.get("move_dir") != null:
                player.move_dir = Vector3.ZERO
            if player.get("velocity") != null:
                var v:Vector3 = player.velocity
                player.velocity = Vector3(move_toward(v.x, 0.0, 90.0 * delta), v.y, move_toward(v.z, 0.0, 90.0 * delta))
func _sync_dash(delta:float) -> void:
    if player == null or not is_instance_valid(player):
        return
    var ds:Dictionary = rules.get_dash_state()
    var now_active:bool = not ds.is_empty() and bool(ds.get("active", false))
    if now_active:
        var pos2:Vector2 = ds.get("pos", rules.player_pos)
        var w:= _px_to_world(pos2)
        player.global_position = Vector3(w.x, w.y, w.z)
        _dash_was_active = true
    elif _dash_was_active:
        _dash_was_active = false
        if player.get("dash_active") != null and bool(player.get("dash_active")):
            player.dash_active = false
        if player.get("velocity") != null:
            var v:Vector3 = player.velocity
            player.velocity = Vector3(0.0, v.y, 0.0)
        var w2:= _px_to_world(rules.player_pos)
        player.global_position = Vector3(w2.x, w2.y, w2.z)
func _on_rule_event(kind:String, data:Dictionary) -> void:
    if not active:
        return
    if ui != null and is_instance_valid(ui):
        ui.handle_event(kind, data)
    if _hero_cine != null and is_instance_valid(_hero_cine):
        _hero_cine.handle_event(kind, data)
    match kind:
        "attack":
            if str(data.get("source", "")) != "clone":
                _hero_trigger_anim("Attack", 0.46)
            if _is_susanoo_active() and str(data.get("style", "")) == "madara_blade_fan" and fx != null:
                fx.susanoo_play_action("Attack", 0.72)
            _on_attack_event(data)
        "skill":
            _hero_trigger_anim("Cast", 0.56)
            if _is_susanoo_active() and str(data.get("skill", "")) == "susanoo_slash" and fx != null:
                fx.susanoo_play_action("Skill", 0.72)
            _on_skill_event(data)
        "ult":
            _hero_trigger_anim("Ult", 1.2 if str(data.get("skill", "")) == "meteor" else 0.92)
            _on_ult_event(data)
        "sakura_ult_hit":
            _sakura_phase = "release"
            _sakura_punch_left = 0.3
        "dash_hit":
            _pose("attack", 0.2)
            _hero_trigger_anim("Attack", 0.3)
        "hit":
            var v = _enemy_views.get(int(data.get("enemy_id", -1)))
            if v != null and is_instance_valid(v):
                var col:= Color(1.0, 1.0, 1.0)
                if str(data.get("source", "")) == "kirin":
                    col = Color(0.72, 0.86, 1.0)
                elif str(data.get("source", "")) in["madara_slam", "madara_slash", "sakura_ult"]:
                    col = Color(1.0, 0.82, 0.6)
                v.flash(col, 0.09)
        "player_hurt":
            _hero_hurt_t = 0.24
            _pose("hurt", 0.24)
            _hero_trigger_anim("Hurt", 0.24)
            _apply_shake({"duration":0.16, "strength":0.35})
        "revive":
            _reborn_used = true
            _hero_hurt_t = 0.0
            _pose("cast", 0.4)
            _hero_trigger_anim("Cast", 0.7)
        "dash":
            if bool(data.get("active", false)):
                _start_player_dash(data)
            else:
                if player != null and player.get("dash_active") != null and bool(player.get("dash_active")):
                    player.dash_active = false
                if player != null and player.get("velocity") != null:
                    var v:Vector3 = player.velocity
                    player.velocity = Vector3(0.0, v.y, 0.0)
        "screen_shake":
            _apply_shake(data)
        "boss_spawn":
            _apply_shake({"duration":0.55, "strength":0.8})
            _play_sfx("land", -6.0, 0.62)
            if int(data.get("kind", data.get("index", -1))) == 5 and not _deva_cutscene_played and not _cutscene_active:
                _begin_deva_cutscene()
        "boss_died":
            _apply_shake({"duration":0.65, "strength":1.15})
            _play_sfx("land", -4.0, 0.55)
        "enemy_died":
            if bool(data.get("boss", false)):
                _play_sfx("land", -6.0, 0.6)
        "explosion":
            _sfx_on_explosion(data)
        "boss_skill":
            _sfx_on_boss_skill(data)
            _on_pain_boss_skill(data)
        "kirin_tick":
            _play_sfx("land", -10.0, 1.25)
        "meteor_tick":
            _play_sfx("land", -7.0, 0.5)
        "meteor_end":
            _meteor_active = false
            _meteor_left = 0.0
        "level_up":
            _pose("cast", 0.3)
        "win":
            _pose("cast", 0.5)
        "lose":
            _hero_hurt_t = 0.4
        "run_start":
            pass
        _:
            pass
func _on_attack_event(data:Dictionary) -> void:
    var style:= str(data.get("style", "swing"))
    var is_clone:= str(data.get("source", "")) == "clone"
    var from_px:Vector2 = data.get("pos", rules.player_pos)
    if not is_clone:
        _pose("punch" if style == "punch" else("cast" if style == "sakura_throw" else "attack"), 0.24 if style != "punch" else 0.3)
    var targets:Array = data.get("targets", [])
    if targets.is_empty() or fx == null:
        return
    var col:= Color("#8fd8ff")
    var dur:= 0.16
    match style:
        "chidori":
            col = Color("#bfe0ff")
            dur = 0.14
        "rasengan":
            col = Color("#f7b267") if is_clone else Color("#8fd8ff")
            dur = 0.18
        "sakura_throw":
            col = Color("#ffe1a8")
            dur = 0.12
        _:
            return
    var from_w:Vector3 = _px_to_world(from_px)
    var n:= 0
    for t in targets:
        if n >= 4:
            break
        var tp:Vector2 = t.get("pos", from_px)
        fx.spawn_quick_orb(from_w, _px_to_world(tp), col, dur)
        n += 1
func _on_skill_event(data:Dictionary) -> void:
    var skill:= str(data.get("skill", ""))
    match skill:
        "shadow_clones":
            _pose("cast", 0.34)
        "fireball":
            _pose("cast", 0.32)
        "sakura_dash":
            _pose("cast", 0.16)
        "half_slam":
            _pose("slam", 0.82)
        "susanoo_slash":
            _pose("attack", 0.3)
        _:
            _pose("cast", 0.28)
func _on_ult_event(data:Dictionary) -> void:
    var skill:= str(data.get("skill", ""))
    match skill:
        "big_rasengan":
            _pose("cast", 0.42)
        "kirin":
            _pose("cast", 0.55)
            _kirin_active = true
            _kirin_pos = data.get("pos", Vector2(360, 700))
            _kirin_radius = float(data.get("radius", 330.0))
            _kirin_total = maxf(0.2, float(data.get("end_age", 3.0)))
            _kirin_left = _kirin_total
        "serious_punch":
            _pose("punch", 0.95)
            _sakura_phase = "charge"
            _sakura_punch_left = float(data.get("charge_duration", 0.65)) + float(data.get("release_duration", 0.3))
            _sakura_dir = data.get("dir", Vector2(1, 0))
            _sakura_range = float(data.get("range", 780.0))
            _sakura_half = float(data.get("half_width", 84.0))
        "meteor":
            _pose("slam", 2.2)
            _meteor_total = maxf(0.2, float(data.get("duration", 5.0)))
            _meteor_left = _meteor_total
            _meteor_active = true
            if fx != null:
                var fdir = data.get("facing", Vector2(0.0, -1.0))
                var fv:= Vector3(0.0, 0.0, -1.0)
                if fdir is Vector2:
                    fv = Vector3((fdir as Vector2).x, 0.0, (fdir as Vector2).y)
                fx.start_meteor(_px_to_world(rules.player_pos), fv)
        "susanoo":
            _pose("cast", 0.6)
            _susanoo_left = float(data.get("duration", 10.0))
            _play_sfx("land", -12.0, 0.8)
        _:
            _pose("cast", 0.4)
func _start_player_dash(data:Dictionary) -> void:
    if player == null or not is_instance_valid(player):
        return
    var dir2:Vector2 = data.get("dir", Vector2(1, 0))
    var speed_px:= float(data.get("speed_px", 950.0))
    var dist_px:= float(data.get("distance_px", 300.0))
    var speed_mps:= speed_px * PX2M
    var dur:= dist_px / maxf(1.0, speed_px)
    if player.has_method("start_dash"):
        player.start_dash(Vector3(dir2.x, 0.0, dir2.y), speed_mps, dur)
    else:
        pass
func _pose(kind:String, dur:float) -> void:
    _hero_action_kind = kind
    _hero_action_dur = maxf(0.05, dur)
    _hero_action_t = _hero_action_dur
func _apply_shake(data:Dictionary) -> void:
    var dur:= maxf(0.05, float(data.get("duration", 0.25)))
    var strength:= float(data.get("strength", 0.5))
    if _shake_t > 0.0:
        _shake_dur = maxf(_shake_dur, dur)
        _shake_t = maxf(_shake_t, dur)
        _shake_strength = maxf(_shake_strength, strength)
    else:
        _shake_dur = dur
        _shake_t = dur
        _shake_strength = strength
func _sfx_on_explosion(data:Dictionary) -> void:
    var src:= str(data.get("source", ""))
    var radius:= float(data.get("radius", 100.0))
    if src == "asura_missile":
        _play_sfx("land", -15.0, 1.55)
        return
    if src == "madara_meteor_impact" or src == "sakura_burst" or radius >= 150.0:
        _play_sfx("land", -6.0, 0.6 if radius < 400.0 else 0.45)
func _sfx_on_boss_skill(data:Dictionary) -> void:
    var sk:= str(data.get("skill", ""))
    match sk:
        "human_soul_charge":
            _play_sfx("human_soul", -7.0, 1.0)
        "asura_barrage":
            _play_sfx("asura_barrage", -5.0, 1.0)
        "naraka_hit":
            _play_sfx("naraka_judgment", -5.0, 1.0)
        "preta_absorb_start":
            _play_sfx("preta_absorb", -7.0, 1.0)
        "shinra_release":
            _play_sfx("shinra_tensei", -3.0, 1.0)
        "entourage", "animal_summon":
            _play_sfx("land", -16.0, 1.25)
func _on_pain_boss_skill(data:Dictionary) -> void:
    var sk:= str(data.get("skill", ""))
    for vid in _enemy_views.keys():
        var v = _enemy_views[vid]
        if v != null and is_instance_valid(v) and v.has_method("pain_trigger"):
            v.pain_trigger(sk, data)
    if _pain_fx != null and is_instance_valid(_pain_fx):
        _pain_fx.handle_event(sk, data)
func _save_camera() -> void:
    if camera_rig == null or not _cam_saved.is_empty():
        return
    _cam_saved ={
        "yaw":float(camera_rig.yaw_deg), "pitch":float(camera_rig.pitch_deg),
        "dist":float(camera_rig.distance_target), "dist_now":float(camera_rig.distance),
        "fov":float(camera_rig.fov), "focus":float(camera_rig.focus_height),
    }
func _apply_battle_camera() -> void:
    if camera_rig == null:
        return
    camera_rig.yaw_deg = CAMERA_YAW
    camera_rig.pitch_deg = CAMERA_PITCH
    camera_rig.fov = CAMERA_FOV
    camera_rig.focus_height = 1.35
    camera_rig.set_distance(CAMERA_DISTANCE)
    camera_rig.distance = CAMERA_DISTANCE
    if camera_rig.has_method("snap"):
        camera_rig.snap()
    _reset_cam_shake()
func _restore_camera() -> void:
    if camera_rig == null:
        return
    _reset_cam_shake()
    if _cam_saved.is_empty():
        return
    camera_rig.yaw_deg = float(_cam_saved.get("yaw", 0.0))
    camera_rig.pitch_deg = float(_cam_saved.get("pitch", 45.0))
    camera_rig.fov = float(_cam_saved.get("fov", 48.0))
    camera_rig.focus_height = float(_cam_saved.get("focus", 1.35))
    camera_rig.set_distance(float(_cam_saved.get("dist", 15.0)))
    camera_rig.distance = float(_cam_saved.get("dist_now", float(_cam_saved.get("dist", 15.0))))
    if camera_rig.has_method("snap"):
        camera_rig.snap()
    _cam_saved.clear()
func _get_cam() -> Camera3D:
    if camera_rig == null:
        return null
    if camera_rig.has_method("get_camera"):
        return camera_rig.get_camera() as Camera3D
    var c = camera_rig.get("camera")
    return c as Camera3D
func _reset_cam_shake() -> void:
    var cam:= _get_cam()
    if cam != null:
        cam.h_offset = 0.0
        cam.v_offset = 0.0
    _shake_on = false
    _shake_t = 0.0
    _shake_strength = 0.0
func _update_camera_shake(delta:float) -> void:
    if _shake_t > 0.0:
        _shake_t = maxf(0.0, _shake_t - delta)
        var k:= _shake_t / maxf(0.01, _shake_dur)
        var amp:= _shake_strength * 0.24 * k
        var cam:= _get_cam()
        if cam != null:
            cam.h_offset = sin(_time * 73.0) * amp
            cam.v_offset = cos(_time * 59.0) * amp * 0.8
            _shake_on = true
        if _shake_t <= 0.0:
            _reset_cam_shake()
    elif _shake_on:
        _reset_cam_shake()
func _apply_hero_visual(hero_id:String) -> void:
    _clear_hero_visual()
    var scene = _scenes.get("hero_" + hero_id)
    if scene == null or not(scene is PackedScene):
        push_warning("BattleController:hero model missing for " + hero_id)
        return
    var rig:= Node3D.new()
    rig.name = "HeroRig"
    var model:=(scene as PackedScene).instantiate() as Node3D
    if model == null:
        rig.queue_free()
        return
    model.name = "HeroModel"
    rig.add_child(model)
    _tune_hero_model(model, hero_id)
    _setup_hero_animation(model, hero_id)
    _hero_model = model
    if player.has_method("set_external_visual"):
        player.set_external_visual(rig)
        _hero_rig = rig
    else:
        _hero_rig = rig
        player.add_child(rig)
        var old_visual = player.get("_visual")
        if old_visual is Node3D:
            (old_visual as Node3D).visible = false
        _fallback_hero_node = rig
func _clear_hero_visual() -> void:
    if player != null and is_instance_valid(player) and player.has_method("clear_external_visual"):
        player.clear_external_visual()
    if _fallback_hero_node != null and is_instance_valid(_fallback_hero_node):
        _fallback_hero_node.queue_free()
        if player != null and is_instance_valid(player):
            var old_visual = player.get("_visual")
            if old_visual is Node3D:
                (old_visual as Node3D).visible = true
    _fallback_hero_node = null
    _hero_rig = null
    _hero_model = null
    _hero_ap = null
    _hero_anims.clear()
    _hero_action_anim = ""
    _hero_action_anim_left = 0.0
    _hero_move_time = 0.0
    _hero_loco = "Idle"
    _madara_susanoo_nodes.clear()
func _collect_meshes(node:Node, out:Array) -> void:
    if node is MeshInstance3D:
        out.append(node)
    for ch in node.get_children():
        _collect_meshes(ch, out)
func _tune_hero_model(model:Node3D, hero_id:String) -> void:
    var meshes:Array =[]
    _collect_meshes(model, meshes)
    var override_mat:StandardMaterial3D = null
    var has_hero_rig:= not model.find_children("*", "AnimationPlayer", true, false).is_empty()
    if hero_id == "sasuke" and not has_hero_rig:
        override_mat = _hero_mat(Color("#2c3859"), Color("#8499d8"), 0.08)
    elif hero_id == "sakura" and not has_hero_rig:
        override_mat = _hero_mat(Color("#df6b98"), Color("#ffc4da"), 0.04)
    var headless:= DisplayServer.get_name() == "headless"
    for m in meshes:
        var mi:= m as MeshInstance3D
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        if headless:
            continue
        if override_mat != null:
            mi.material_override = override_mat
        elif hero_id == "madara":
            if mi.mesh != null:
                for si in mi.mesh.get_surface_count():
                    var mat = mi.get_active_material(si)
                    if mat is BaseMaterial3D:
                        var d = mat.duplicate()
                        var bm:= d as BaseMaterial3D
                        bm.metallic = minf(bm.metallic, 0.15)
                        bm.roughness = maxf(bm.roughness, 0.58)
                        bm.emission_enabled = true
                        bm.emission = Color(0.13, 0.11, 0.13)
                        bm.emission_energy_multiplier = 0.45
                        mi.set_surface_override_material(si, bm)
func _hero_mat(albedo:Color, rim:Color, metal:float) -> StandardMaterial3D:
    var key:= albedo.to_html(false) + str(metal)
    if _hero_mats.has(key):
        return _hero_mats[key]
    var m:= StandardMaterial3D.new()
    m.albedo_color = albedo
    m.roughness = 0.6
    m.metallic = metal
    m.rim_enabled = true
    m.rim = 0.4
    m.rim_tint = 0.65
    m.emission_enabled = true
    m.emission = rim
    m.emission_energy_multiplier = 0.1
    _hero_mats[key] = m
    return m
func _mi_is_susanoo(mi:MeshInstance3D) -> bool:
    if mi == null:
        return false
    if mi.name.to_lower().contains("susano"):
        return true
    if mi.mesh != null:
        for si in mi.mesh.get_surface_count():
            var mat = mi.get_active_material(si)
            if mat != null and mat.resource_name.to_lower().contains("susano"):
                return true
    return false
func _setup_hero_animation(model:Node3D, hero_id:String) -> void:
    _hero_ap = null
    _hero_anims.clear()
    _hero_action_anim = ""
    _hero_action_anim_left = 0.0
    _hero_move_time = 0.0
    _hero_loco = "Idle"
    _madara_susanoo_nodes.clear()
    var aps:= model.find_children("*", "AnimationPlayer", true, false)
    if not aps.is_empty():
        _hero_ap = aps[0] as AnimationPlayer
    if _hero_ap != null:
        for nm in _hero_ap.get_animation_list():
            _hero_anims.append(str(nm))
        for nm2 in["Idle", "Walk", "Jog", "Run"]:
            if _hero_anims.has(nm2):
                var a:= _hero_ap.get_animation(nm2)
                if a != null:
                    a.loop_mode = Animation.LOOP_LINEAR
        for nm3 in["Attack", "Cast", "Ult", "Hurt"]:
            if _hero_anims.has(nm3):
                var a2:= _hero_ap.get_animation(nm3)
                if a2 != null:
                    a2.loop_mode = Animation.LOOP_NONE
        if _hero_anims.has("Idle"):
            _hero_ap.play("Idle")
        elif not _hero_anims.is_empty():
            _hero_ap.play(_hero_anims[0])
    if hero_id == "madara":
        var meshes:Array =[]
        _collect_meshes(model, meshes)
        for m in meshes:
            var mi:= m as MeshInstance3D
            if _mi_is_susanoo(mi):
                _madara_susanoo_nodes.append(mi)
                mi.visible = false
func _hero_trigger_anim(nm:String, dur:float) -> void:
    if _hero_ap == null or not _hero_anims.has(nm):
        return
    _hero_ap.speed_scale = 1.0
    _hero_ap.play(nm, 0.06)
    _hero_action_anim = nm
    _hero_action_anim_left = maxf(0.15, dur)
    _hero_loco = nm
func _set_hero_loco(want:String, speed_mps:float, susanoo:bool) -> void:
    if _hero_ap == null:
        return
    if not _hero_anims.has(want):
        if want == "Jog":
            want = "Walk" if speed_mps < 2.4 else "Run"
        if not _hero_anims.has(want) and _hero_anims.has("Idle"):
            want = "Idle"
        elif not _hero_anims.has(want):
            return
    if _hero_ap.current_animation != want or not _hero_ap.is_playing():
        var cycles:=["Walk", "Jog", "Run"]
        var old_anim:= str(_hero_ap.current_animation)
        var cycle_switch:bool = cycles.has(old_anim) and cycles.has(want)
        var phase:= 0.0
        if cycle_switch and _hero_ap.is_playing():
            var old_len:= _hero_ap.get_animation(old_anim).length
            if old_len > 0.01:
                phase = fposmod(_hero_ap.current_animation_position, old_len) / old_len
        var blend:= 0.22 if cycle_switch else 0.16
        _hero_ap.play(want, blend)
        if cycle_switch:
            var new_len:= _hero_ap.get_animation(want).length
            if new_len > 0.01:
                _hero_ap.seek(phase * new_len, true)
        _hero_loco = want
    var sc:= 1.0
    if want == "Walk":
        sc = clampf(speed_mps / 1.6, 0.7, 1.35) *(0.86 if susanoo else 1.0)
    elif want == "Jog":
        sc = clampf(speed_mps / 3.2, 0.72, 1.35)
    elif want == "Run":
        sc = clampf(speed_mps / 5.0, 0.8, 1.4)
    _hero_ap.speed_scale = sc
func _is_susanoo_active() -> bool:
    if _hero_id != "madara":
        return false
    if _susanoo_left > 0.0:
        return true
    if rules != null and rules.mode == "play" and float(rules.get("_madara_susanoo_t")) > 0.0:
        return true
    return false
func _animate_hero_animated(delta:float) -> void:
    var speed_mps:= 0.0
    if player != null and is_instance_valid(player):
        var v = player.get("velocity")
        if v is Vector3:
            speed_mps = Vector2(v.x, v.z).length()
    var susanoo:= _is_susanoo_active()
    var half_wrap:= false
    if _hero_cine != null and is_instance_valid(_hero_cine) and _hero_cine.has_method("has_half_susanoo_model_active"):
        half_wrap = bool(_hero_cine.has_half_susanoo_model_active())
    if _hero_model != null and is_instance_valid(_hero_model):
        _hero_model.visible = not susanoo and not half_wrap
    var mv:= _move_input_2d()
    var moving:= false
    if rules != null and rules.mode == "play" and not rules.is_player_move_locked():
        moving = mv.length() > 0.12 and rules.get_move_speed_px() > 1.0
    if not moving and speed_mps > 0.35:
        moving = true
    if moving:
        _hero_move_time += delta
    else:
        _hero_move_time = 0.0
    if _hero_action_anim_left > 0.0:
        _hero_action_anim_left = maxf(0.0, _hero_action_anim_left - delta)
        if _hero_action_anim_left > 0.0:
            _hero_model.rotation = Vector3.ZERO
            _hero_model.scale = Vector3.ONE
            _hero_model.position = Vector3(0.0, (0.05 + 0.03 * sin(_time * 4.2)) if susanoo else 0.0, 0.0)
            return
        _hero_action_anim = ""
    var want:= "Idle"
    if moving:
        if susanoo:
            want = "Walk"
        else:
            var max_speed:= 0.0
            if rules != null:
                max_speed = rules.get_move_speed_px() * PX2M
            var ratio:= 0.0
            if max_speed > 0.05:
                ratio = clampf(speed_mps / max_speed, 0.0, 1.0)
            else:
                ratio = clampf(mv.length(), 0.0, 1.0)
            var run_thr:= 0.62 if _hero_loco == "Run" else 0.7
            var jog_thr:= 0.26 if _hero_loco == "Jog" else 0.34
            if _hero_move_time < 0.16:
                want = "Walk"
            elif _hero_move_time < 0.34:
                want = "Jog" if(ratio >= 0.3 or speed_mps > 1.1) else "Walk"
            elif ratio >= run_thr:
                want = "Run"
            elif ratio >= jog_thr:
                want = "Jog"
            elif ratio >= 0.34:
                want = "Jog"
            else:
                want = "Walk"
    _set_hero_loco(want, speed_mps, susanoo)
    _hero_model.rotation = Vector3.ZERO
    _hero_model.scale = Vector3.ONE
    if susanoo:
        _hero_model.position = Vector3(0.0, 0.05 + 0.03 * sin(_time * 4.2), 0.0)
    else:
        _hero_model.position = Vector3.ZERO
func _animate_hero(delta:float) -> void:
    if _hero_model == null or not is_instance_valid(_hero_model):
        return
    if _hero_ap != null:
        _animate_hero_animated(delta)
        return
    if _hero_action_t > 0.0:
        _hero_action_t = maxf(0.0, _hero_action_t - delta)
    if _hero_hurt_t > 0.0:
        _hero_hurt_t = maxf(0.0, _hero_hurt_t - delta)
    var rx:= sin(_time * 2.1) * 0.012
    var rz:= 0.0
    var py:= 0.0
    var pz:= 0.0
    var sy:= 1.0
    if _hero_action_t > 0.0:
        var k:= 1.0 - _hero_action_t / maxf(0.01, _hero_action_dur)
        var env:= sin(clampf(k, 0.0, 1.0) * PI)
        match _hero_action_kind:
            "attack":
                rx += -0.32 * env
                pz += -0.16 * env
                rz += 0.05 * env
            "cast":
                rx += -0.2 * env
                pz += -0.08 * env
                py += 0.05 * env
                sy += 0.02 * env
            "punch":
                rx += -0.3 * env
                pz += -0.3 * env
                rz += -0.08 * env
            "slam":
                rx += -0.36 * env
                pz += -0.14 * env
                py += 0.06 * env
            "hurt":
                rx += 0.28 * env
                pz += 0.14 * env
                rz += 0.04 * env
    if _hero_hurt_t > 0.0:
        var hk:= _hero_hurt_t / 0.24
        var hw:= sin(hk * PI)
        rx += 0.16 * hw
        pz += 0.08 * hw
    if rules != null and rules.mode == "play":
        if _hero_id == "sakura" and rules.is_charging():
            var cf:= clampf(rules.get_charge_time() / 4.0, 0.0, 1.0)
            rx += 0.1 * cf
            sy -= 0.03 * cf
        if _hero_id == "madara" and _susanoo_left > 0.0:
            py += 0.06 + 0.04 * sin(_time * 4.2)
    _hero_model.position = Vector3(0.0, py, pz)
    _hero_model.rotation = Vector3(rx, 0.0, rz)
    _hero_model.scale = Vector3(1.0, sy, 1.0)
func _new_enemy_view(e:Dictionary) -> Node3D:
    var view = BattleEnemyViewScript.new()
    var et:= str(e.get("type", "panda"))
    var is_boss:= bool(e.get("boss", false))
    if is_boss:
        var actor:= str(e.get("actor", ""))
        if actor != "" and _scenes.has(actor):
            view.name = "Boss_" + str(e.get("boss_id", actor))
            add_child(view)
            var atint:= Color.from_string(str(e.get("actor_tint", "")), Color.WHITE)
            var has_atint:= str(e.get("actor_tint", "")) != ""
            var asc:= float(e.get("actor_scale", 14.0)) * BOSS_VISUAL_SCALE
            var at_str:= float(e.get("actor_tint_strength", 0.62 if has_atint else 0.0)) if has_atint else 0.0
            view.setup(_scenes.get(actor), actor, true, atint, at_str, asc, false, float(e.get("radius", 28.0)) * PX2M)
            view.set_meta("pool_key", "")
            return view
        view.name = "Boss_" + str(e.get("boss_id", et))
        add_child(view)
        var tint:= Color.from_string(str(e.get("tint", "")), Color.WHITE)
        var has_tint:= str(e.get("tint", "")) != ""
        var sc:= float(e.get("model_scale", 1.0))
        sc *= BOSS_CHAMELEON_VISUAL_SCALE if et == "chameleon" else BOSS_VISUAL_SCALE
        view.setup(_scenes.get("monster_" + et), et, true, tint, 0.85 if has_tint else 0.0, sc, false, float(e.get("radius", 28.0)) * PX2M)
        view.set_meta("pool_key", "")
        return view
    var key:= str(e.get("_pool_key", et))
    view.name = "Enemy_%s_%d" %[key, int(e.get("id", 0))]
    add_child(view)
    if key == MINION_POOL_KEY:
        view.setup(_scenes.get("monster_panda"), "panda", false, Color("#6f4a96"), 1.0, 0.5, true, 0.4)
    else:
        view.setup(_scenes.get("monster_" + et), et, false, Color.WHITE, 0.0, 1.0, false, float(ENEMY_BASE_RADIUS_PX.get(et, 20.0)) * PX2M)
    view.set_meta("pool_key", key)
    return view
func _acquire_enemy_view(e:Dictionary, pool_key:String) -> Node3D:
    var pool:Array = _enemy_pools.get(pool_key, [])
    while not pool.is_empty():
        var v = pool.pop_back()
        if is_instance_valid(v):
            return v
    var e2:Dictionary = e.duplicate()
    e2["_pool_key"] = pool_key
    return _new_enemy_view(e2)
func _recycle_view(view) -> void:
    if view == null or not is_instance_valid(view):
        return
    if bool(view.is_boss):
        view.queue_free()
        return
    view.release()
    var key:= str(view.get_meta("pool_key", view.view_type))
    if key == "":
        view.queue_free()
        return
    if not _enemy_pools.has(key):
        _enemy_pools[key] =[]
    var pool:Array = _enemy_pools[key]
    if pool.size() < 56:
        pool.append(view)
    else:
        view.queue_free()
func _sync_enemy_views(delta:float) -> void:
    if rules == null:
        return
    var seen:Dictionary ={}
    for e in rules.enemies:
        var id:= int(e["id"])
        seen[id] = true
        var view = _enemy_views.get(id)
        var cur:Vector2 = e["pos"]
        var prev:Vector2 = _prev_enemy_px.get(id, cur)
        var state:= str(e.get("rhino_state", "spent"))
        var is_boss:= bool(e.get("boss", false))
        var yaw:= 0.0
        var moving:= false
        if state == "lock" or state == "wait":
            var rdir:Vector2 = e.get("rhino_dir", Vector2.ZERO)
            if rdir.length() > 0.01:
                yaw = atan2(- rdir.x, - rdir.y)
                moving = state == "lock"
            else:
                var d2:Vector2 = rules.player_pos - cur
                yaw = atan2(- d2.x, - d2.y) if d2.length() > 0.01 else 0.0
                moving = state == "lock"
        elif(cur - prev).length_squared() > 0.0004:
            yaw = atan2(-(cur.x - prev.x), -(cur.y - prev.y))
            moving = true
        else:
            var d2p:Vector2 = rules.player_pos - cur
            if d2p.length() > 1.0 and(state == "spent" or is_boss):
                yaw = atan2(- d2p.x, - d2p.y)
        if view == null or not is_instance_valid(view):
            view = _acquire_enemy_view(e, str(e.get("type", "panda")) if not is_boss else "__boss__")
            _enemy_views[id] = view
            view.acquire(_px_to_world(cur), yaw)
        if not is_boss:
            var base_r:= float(ENEMY_BASE_RADIUS_PX.get(str(e.get("type", "panda")), 20.0))
            var smult:= float(e.get("stat_mult", 1.0))
            view.size_scale = clampf(float(e.get("radius", base_r)) / base_r, 0.45, 1.4) *(1.16 if smult > 1.0 else 1.0)
            view.set_empowered(smult > 1.0)
        var alive:bool = view.tick(delta, _px_to_world(cur), yaw, moving, bool(e.get("stealthed", false)), float(e.get("paralyze_t", 0.0)) > 0.0)
        _prev_enemy_px[id] = cur
        if not alive:
            _enemy_views.erase(id)
            _prev_enemy_px.erase(id)
    for id in _enemy_views.keys():
        if seen.has(id):
            continue
        var v = _enemy_views[id]
        _enemy_views.erase(id)
        _prev_enemy_px.erase(id)
        if v != null and is_instance_valid(v):
            v.die_pop()
            _dying_views.append({"view":v, "t":0.0, "pos":v.global_position, "yaw":v.rotation.y})
    for i in range(_dying_views.size() - 1, -1, -1):
        var d:Dictionary = _dying_views[i]
        var dv = d["view"]
        d["t"] = float(d["t"]) + delta
        if dv == null or not is_instance_valid(dv):
            _dying_views.remove_at(i)
            continue
        var still:bool = dv.tick(delta, d["pos"], float(d["yaw"]), false, false, false)
        if not still or float(d["t"]) > 0.6:
            _dying_views.remove_at(i)
            _recycle_view(dv)
func _sync_minion_views(delta:float) -> void:
    if rules == null:
        return
    var seen:Dictionary ={}
    for m in rules.minions:
        var id:= int(m["id"])
        seen[id] = true
        var view = _minion_views.get(id)
        var cur:Vector2 = m["pos"]
        var prev:Vector2 = _prev_enemy_px.get(- id, cur)
        var yaw:= 0.0
        var moving:= false
        if(cur - prev).length_squared() > 0.0004:
            yaw = atan2(-(cur.x - prev.x), -(cur.y - prev.y))
            moving = true
        else:
            var d2p:Vector2 = rules.player_pos - cur
            if d2p.length() > 1.0:
                yaw = atan2(- d2p.x, - d2p.y)
        if view == null or not is_instance_valid(view):
            var fake:={"id":id, "type":"panda", "_pool_key":MINION_POOL_KEY}
            view = _acquire_enemy_view(fake, MINION_POOL_KEY)
            _minion_views[id] = view
            view.acquire(_px_to_world(cur), yaw)
        var alive:bool = view.tick(delta, _px_to_world(cur), yaw, moving, false, false)
        _prev_enemy_px[- id] = cur
        if not alive:
            _minion_views.erase(id)
            _prev_enemy_px.erase(- id)
    for id in _minion_views.keys():
        if seen.has(id):
            continue
        var v = _minion_views[id]
        _minion_views.erase(id)
        _prev_enemy_px.erase(- int(id))
        if v != null and is_instance_valid(v):
            v.die_pop()
            _dying_views.append({"view":v, "t":0.0, "pos":v.global_position, "yaw":v.rotation.y})
func _clear_all_enemy_views() -> void:
    for id in _enemy_views.keys():
        _recycle_view(_enemy_views[id])
    _enemy_views.clear()
    for id in _minion_views.keys():
        _recycle_view(_minion_views[id])
    _minion_views.clear()
    for d in _dying_views:
        _recycle_view(d["view"])
    _dying_views.clear()
    _prev_enemy_px.clear()
func is_deva_cutscene_active() -> bool:
    return _cutscene_active
func skip_deva_cutscene() -> void:
    if _cutscene_active and _deva_cutscene != null and is_instance_valid(_deva_cutscene):
        if _deva_cutscene.has_method("skip_to_end"):
            _deva_cutscene.call("skip_to_end")
func _begin_deva_cutscene() -> void:
    if _cutscene_active or not active:
        return
    _cutscene_active = true
    _deva_cutscene_played = true
    _kb_ult_down = false
    _kb_ult_fired = false
    if player != null and is_instance_valid(player):
        if player.has_method("set_move_input"):
            player.set_move_input(Vector3.ZERO, false)
        if player.has_method("set_move_speed_override"):
            player.set_move_speed_override(0.0)
        if player.get("velocity") != null:
            var v:Vector3 = player.velocity
            player.velocity = Vector3(0.0, v.y, 0.0)
    if ui != null and is_instance_valid(ui):
        ui.visible = false
        ui.set_process(false)
    if fx != null and is_instance_valid(fx):
        fx.visible = false
    _views_hidden_for_cutscene = true
    for id in _enemy_views.keys():
        var v = _enemy_views[id]
        if v != null and is_instance_valid(v):
            v.visible = false
    for id in _minion_views.keys():
        var mv = _minion_views[id]
        if mv != null and is_instance_valid(mv):
            mv.visible = false
    for id in _clone_views.keys():
        var cv = _clone_views[id]
        if cv != null and is_instance_valid(cv):
            cv.visible = false
    if camera_rig != null:
        var cam:= _get_cam()
        if cam != null:
            cam.current = false
        if camera_rig.has_method("set_process"):
            camera_rig.set_process(false)
    var main_node = get_tree().current_scene
    var cm = null
    if main_node != null:
        cm = main_node.get("chunk_manager")
    _deva_cutscene = DevaCutsceneScript.new()
    add_child(_deva_cutscene)
    _deva_cutscene.finished.connect(_on_deva_cutscene_finished)
    var use_audio:bool = audio_enabled
    if main_node != null and main_node.get("args") is Dictionary and(main_node.get("args") as Dictionary).has("no-audio"):
        use_audio = false
    _deva_cutscene.setup(main_node, player, world_root, cm, terrain, use_audio)
func _restore_views_after_cutscene() -> void:
    if _views_hidden_for_cutscene:
        for id in _enemy_views.keys():
            var v = _enemy_views[id]
            if v != null and is_instance_valid(v):
                v.visible = true
        for id in _minion_views.keys():
            var mv = _minion_views[id]
            if mv != null and is_instance_valid(mv):
                mv.visible = true
        for id in _clone_views.keys():
            var cv = _clone_views[id]
            if cv != null and is_instance_valid(cv):
                cv.visible = true
        _views_hidden_for_cutscene = false
    if fx != null and is_instance_valid(fx):
        fx.visible = true
    if ui != null and is_instance_valid(ui):
        ui.visible = true
        ui.set_process(true)
    if camera_rig != null:
        if camera_rig.has_method("set_process"):
            camera_rig.set_process(true)
        var cam2:= _get_cam()
        if cam2 != null:
            cam2.current = true
        if camera_rig.has_method("snap"):
            camera_rig.snap()
    if player != null and is_instance_valid(player):
        if player.has_method("set_move_speed_override"):
            player.set_move_speed_override(-1.0)
func _on_deva_cutscene_finished() -> void:
    if _deva_cutscene != null and is_instance_valid(_deva_cutscene):
        _deva_cutscene.queue_free()
    _deva_cutscene = null
    _cutscene_active = false
    _restore_views_after_cutscene()
    if rules != null and ui != null and is_instance_valid(ui):
        for e in rules.enemies:
            if bool(e.get("boss", false)) and int(e.get("kind", -1)) == 5:
                ui.handle_event("boss_spawn", {"index":5, "kind":5, "name":str(e.get("name", "天道·佩恩")), "pos":e.get("pos", rules.player_pos)})
                break
    _play_sfx("land", -5.0, 0.55)
func _restore_world_variant() -> void:
    var main_node = get_tree().current_scene
    if main_node == null:
        return
    var cm = main_node.get("chunk_manager")
    if cm != null and cm.has_method("restore_original") and bool(cm.get("destroyed_mode")):
        cm.call("restore_original")
    if main_node.has_method("cinematic_env_restore"):
        main_node.call("cinematic_env_restore")
func _sync_clone_views(delta:float) -> void:
    if rules == null:
        return
    var seen:Dictionary ={}
    var scene = _scenes.get("hero_naruto")
    for c in rules.clones:
        var id:= int(c["id"])
        seen[id] = true
        var cv = _clone_views.get(id)
        if cv == null:
            if scene == null or not(scene is PackedScene):
                continue
            cv = _make_clone_view(scene)
            _clone_views[id] = cv
        var node:Node3D = cv["node"]
        var model:Node3D = cv["model"]
        var entries:Array = cv["mats"]
        var pos2:Vector2 = c["pos"]
        var w:= _px_to_world(pos2)
        node.global_position = w
        var facing:Vector2 = c.get("facing", Vector2(1, 0))
        var yaw:= atan2(- facing.x, - facing.y)
        node.rotation.y = lerp_angle(node.rotation.y, yaw, 1.0 - exp(-10.0 * delta))
        var life:= float(c.get("life_t", 5.0))
        var breath:= absf(sin(_time * 8.0 + float(id) * 1.7)) * 0.06
        model.position = Vector3(0.0, breath, 0.0)
        model.rotation.x = -0.06 + sin(_time * 6.0 + float(id)) * 0.02
        var fade:= clampf(life / 0.6, 0.0, 1.0)
        for ent in entries:
            var bm:BaseMaterial3D = ent["mat"]
            bm.albedo_color = Color(ent["base"].r, ent["base"].g, ent["base"].b, float(ent["base"].a) * fade)
        var sc:= 0.92 + 0.08 * fade
        model.scale = Vector3(sc, sc, sc)
    for id in _clone_views.keys():
        if seen.has(id):
            continue
        var cv2 = _clone_views[id]
        _clone_views.erase(id)
        if cv2 != null and cv2.has("node"):
            var n = cv2["node"]
            if n != null and is_instance_valid(n):
                n.queue_free()
func _make_clone_view(scene:PackedScene) -> Dictionary:
    var node:= Node3D.new()
    node.name = "ShadowClone"
    add_child(node)
    var model:= scene.instantiate() as Node3D
    if model == null:
        node.queue_free()
        return{"node":node, "model":null, "mats":[]}
    model.name = "Model"
    node.add_child(model)
    var entries:Array =[]
    var meshes:Array =[]
    _collect_meshes(model, meshes)
    for m in meshes:
        var mi:= m as MeshInstance3D
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        if mi.mesh == null:
            continue
        for si in mi.mesh.get_surface_count():
            var mat = mi.get_active_material(si)
            if mat is BaseMaterial3D:
                var d = mat.duplicate()
                var bm:= d as BaseMaterial3D
                var base_col:= bm.albedo_color
                bm.albedo_color = Color(base_col.r * 0.76, base_col.g * 0.88, base_col.b * 1.0, 0.82)
                bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
                bm.emission_enabled = true
                bm.emission = Color(0.3, 0.5, 0.92)
                bm.emission_energy_multiplier = 0.5
                mi.set_surface_override_material(si, bm)
                entries.append({"mat":bm, "base":bm.albedo_color})
    return{"node":node, "model":model, "mats":entries}
func _clear_clone_views() -> void:
    for id in _clone_views.keys():
        var cv = _clone_views[id]
        if cv != null and cv.has("node"):
            var n = cv["node"]
            if n != null and is_instance_valid(n):
                n.queue_free()
    _clone_views.clear()
func _reset_timers() -> void:
    _susanoo_left = 0.0
    _sync_susanoo_collision(false)
    _kirin_active = false
    _kirin_left = 0.0
    _kirin_total = 3.0
    _kirin_pos = Vector2.ZERO
    _kirin_radius = 330.0
    _meteor_active = false
    _meteor_left = 0.0
    _meteor_total = 5.0
    _sakura_phase = ""
    _sakura_punch_left = 0.0
    _sakura_dir = Vector2.ZERO
    _sakura_range = 780.0
    _sakura_half = 84.0
    _dash_was_active = false
    _hero_action_t = 0.0
    _hero_hurt_t = 0.0
    _kb_ult_down = false
    _kb_ult_t = 0.0
    _kb_ult_fired = false
    _shake_t = 0.0
    _shake_dur = 0.0
    _shake_strength = 0.0
func _teardown_session(restore_camera:bool) -> void:
    if _deva_cutscene != null and is_instance_valid(_deva_cutscene):
        _deva_cutscene.queue_free()
    _deva_cutscene = null
    _cutscene_active = false
    _views_hidden_for_cutscene = false
    _restore_world_variant()
    if camera_rig != null and camera_rig.has_method("set_process"):
        camera_rig.set_process(true)
    var cam:= _get_cam()
    if cam != null:
        cam.current = true
    _clear_all_enemy_views()
    _clear_clone_views()
    _clear_hero_visual()
    if fx != null and is_instance_valid(fx):
        fx.clear_all()
    if _pain_fx != null and is_instance_valid(_pain_fx):
        _pain_fx.clear_all()
    if _hero_cine != null and is_instance_valid(_hero_cine):
        _hero_cine.clear_all()
    if ui != null and is_instance_valid(ui):
        ui.close_battle()
    _reset_timers()
    _reset_cam_shake()
    if restore_camera:
        _restore_camera()
func _ground_y(x:float, z:float) -> float:
    if terrain != null:
        if terrain.has_method("height_at_godot"):
            return float(terrain.height_at_godot(x, z))
    return _anchor.y
func _px_to_world(px:Vector2) -> Vector3:
    var x:= _anchor.x +(px.x - MAP_ANCHOR_PX.x) * PX2M
    var z:= _anchor.z +(px.y - MAP_ANCHOR_PX.y) * PX2M
    return Vector3(x, _ground_y(x, z), z)
func _world_to_px(w:Vector3) -> Vector2:
    return Vector2(MAP_ANCHOR_PX.x +(w.x - _anchor.x) / PX2M, MAP_ANCHOR_PX.y +(w.z - _anchor.z) / PX2M)
func debug_snapshot() -> Dictionary:
    if rules == null:
        return{"active":active, "hero":_hero_id}
    return{
        "active":active, "paused":_paused, "hero":_hero_id, "mode":rules.mode,
        "time":rules.time, "kills":rules.kills, "level":rules.player_level,
        "hp":rules.player_hp, "enemies":rules.enemies.size(), "minions":rules.minions.size(),
        "clones":rules.clones.size(), "projectiles":rules.projectiles.size(),
        "enemy_views":_enemy_views.size(), "minion_views":_minion_views.size(),
        "clone_views":_clone_views.size(), "boss_alive":rules.boss_alive,
        "boss_name":rules.boss_name, "bosses_defeated":rules.bosses_defeated,
        "anchor":_anchor, "player_pos_px":_world_to_px(player.global_position) if player != null else Vector2.ZERO,
        "pool_sizes":_enemy_pools.size(), "ui_overlay":ui.is_any_overlay_open() if ui != null else false,
        "deva_cutscene_active":_cutscene_active,
        "destroyed_map":bool(get_tree().current_scene.get("chunk_manager").get("destroyed_mode")) if get_tree().current_scene != null and get_tree().current_scene.get("chunk_manager") != null else false,
    }
func debug_spawn(type:String, count:int = 1) -> void:
    if rules == null:
        return
    for i in count:
        rules.debug_spawn_enemy(type)
func debug_spawn_boss(index:int) -> void:
    if rules == null:
        return
    rules.debug_spawn_boss(index)
func debug_kill_all() -> void:
    if rules == null:
        return
    for e in rules.enemies.duplicate():
        rules.debug_kill_enemy(int(e["id"]))
func debug_set_time(t:float) -> void:
    if rules != null:
        rules.debug_set_time(t)
