extends Node3D
const HudScript = preload("res://scripts/hud.gd")
const PlayerScript = preload("res://scripts/player.gd")
const CameraRigScript = preload("res://scripts/camera_rig.gd")
const ChunkManagerScript = preload("res://scripts/chunk_manager.gd")
const OriginalTreesScript = preload("res://scripts/original_trees.gd")
const HeroSelectScript = preload("res://scripts/hero_select.gd")
const ExploreHeroScript = preload("res://scripts/explore_hero.gd")
const ExploreMapScript = preload("res://scripts/explore_map.gd")
const EXPLORE_HERO_IDS:=["naruto", "sasuke", "sakura", "madara"]
var args:Dictionary ={}
var settings:Dictionary ={}
var budget:Dictionary ={}
var is_mobile:= false
var mobile_ui:= false
var manifest:Dictionary ={}
var game_config:Dictionary ={}
var terrain:KonohaTerrain
var hud
var player
var camera_rig
var chunk_manager
var trees
var tree_material:ShaderMaterial
var hero_select
var battle
var explore_hero
var explore_map
var explore_zone:= "village"
var mode:= "explore"
var selected_hero:= "naruto"
var _battle_starting:= false
var _select_mode:= "battle"
var _select_map:= "village"
var _pending_explore_map:= "village"
var info_measure:Dictionary ={}
var world_root:Node3D
var environment:Environment
var sun:DirectionalLight3D
var world_env:WorldEnvironment
var sky_mat:ProceduralSkyMaterial
var _cinematic_env_active:= false
var _cinematic_env_saved:Dictionary ={}
var detail_material:ShaderMaterial
var fast_material:ShaderMaterial
var base_meshes:Array[MeshInstance3D] =[]
var base_lod1_meshes:Array[MeshInstance3D] =[]
var terrain_meshes:Array[MeshInstance3D] =[]
var base_collision_body:StaticBody3D
var base_tris:= 0
var base_lod0_tris:= 0
var base_lod1_tris:= 0
var terrain_tris:= 0
var state:= "menu"
var _starting:= false
var _world_ready:= false
var _automation:= false
var _capture_mode:= false
var _bench_mode:= false
var _vista_mode:= false
var _walk_mode:= false
var _clean:= false
var _hud_requested:= false
var _state_time:= 0.0
var _stats_timer:= 0.0
var _landmark_timer:= 0.0
var _effective_scale:= 1.0
var _adaptive_factor:= 1.0
var _adapt_acc_time:= 0.0
var _adapt_frames:= 0
var _adapt_low_count:= 0
var _adapt_high_count:= 0
var _adaptive_active:= false
var _discovered:Dictionary ={}
var _next_landmark_name:= ""
var _next_landmark_dist:= 0.0
var _prev_next_text:= ""
var _rmb_down:= false
var _lmb_down:= false
var _touch_cam:Dictionary ={}
var _pinch_last:= 0.0
var _joy_vec:= Vector2.ZERO
var _sprint_toggle:= false
var _input_enabled:= false
var _mouse_captured:= false
var _bgm:AudioStreamPlayer
var _sfx_pool:Array[AudioStreamPlayer] =[]
var _sfx_streams:Dictionary ={}
var _audio_ready:= false
var _bench_route:Array[Vector2i] =[]
var _bench_points:Array =[]
var _bench_cum:PackedFloat32Array = PackedFloat32Array()
var _bench_total:= 0.0
var _bench_travelled:= 0.0
var _bench_speed:= 14.0
var _bench_max_seconds:= 0.0
var _bench_out_path:= ""
var _bench_elapsed:= 0.0
var _bench_last_usec:= 0
var _bench_frames:Array[float] =[]
var _bench_tris:Array[float] =[]
var _bench_chunk_tris:Array[float] =[]
var _bench_drawn:Array[float] =[]
var _bench_calls:Array[float] =[]
var _bench_lod0:Array[float] =[]
var _bench_lod1:Array[float] =[]
var _bench_lod2:Array[float] =[]
var _bench_pending:Array[float] =[]
var _bench_started:= false
var _bench_done:= false
var _vista_root:Node3D
var _vista_cam:Camera3D
var _walk_pts:Array =[]
var _walk_travelled:= 0.0
var _walk_last_pos:= Vector3.ZERO
var _walk_samples:Array =[]
var _walk_elapsed:= 0.0
var _walk_done:= false
var _walk_step_max:= 0.0
var _walk_blocked_frames:= 0
var _walk_test_seconds:= 24.0
var _walk_last_usec:= 0
var _walk_last_progress_usec:= 0
var _walk_stuck_time:= 0.0
var _walk_waypoint:= 0
var _walk_total_moved:= 0.0
func _ready() -> void:
    name = "KonohaMain"
    args = _parse_args()
    settings = KonohaConfig.load_settings()
    _apply_cli_overrides()
    is_mobile = OS.has_feature("mobile")
    mobile_ui = is_mobile or args.has("mobile-ui")
    _automation = args.has("shot") or args.has("menu-shot") or args.has("bench") or args.has("vista-shot") or args.has("walk-test") or args.has("flow-shot") or args.has("jump-test") or args.has("select-shot") or args.has("battle-auto") or args.has("roam-shot") or args.has("roam-test")
    _capture_mode = args.has("shot") or args.has("menu-shot") or args.has("vista-shot") or args.has("flow-shot") or args.has("select-shot") or args.has("battle-auto") or args.has("roam-shot")
    _bench_mode = args.has("bench")
    _vista_mode = args.has("vista-shot")
    _walk_mode = args.has("walk-test")
    _clean = args.has("clean")
    _hud_requested = args.has("hud") and not _clean
    _load_game_config_early()
    get_window().title = "木叶村 · 掌上漫游 | Konoha Portable Edition"
    _setup_audio()
    _setup_hud()
    _apply_engine_fps()
    if args.has("flow-shot"):
        await _run_flow()
    elif args.has("roam-test"):
        await _run_roam_test()
    elif args.has("roam-shot"):
        await _run_roam_shot()
    elif args.has("select-shot"):
        await _run_select_shot()
    elif args.has("battle-auto"):
        await _run_battle_auto()
    elif args.has("menu-shot"):
        await _run_menu_shot()
    elif args.has("shot"):
        await _run_shot()
    elif args.has("bench"):
        await _run_bench()
    elif args.has("vista-shot"):
        await _run_vista()
    elif args.has("walk-test"):
        await _run_walk_test()
    elif args.has("jump-test"):
        await _run_jump_test()
    else:
        state = "menu"
        hud.show_menu()
        if args.has("open-settings"):
            hud.open_settings()
        if _bgm != null and not args.has("no-audio"):
            _bgm.play()
        if args.has("autostart"):
            await get_tree().process_frame
            await _start_game()
            if args.has("quit-after"):
                await get_tree().create_timer(float(str(args["quit-after"]))).timeout
                print("AUTOSTART_RESULT " + JSON.stringify({"state":state, "effective_scale":_effective_scale, "adaptive_active":_adaptive_active, "adaptive_factor":_adaptive_factor, "fps":Engine.get_frames_per_second(), "scene_tris":chunk_manager.get_active_triangles() if chunk_manager != null else 0}))
                get_tree().quit()
func _parse_args() -> Dictionary:
    var out:Dictionary ={}
    var user_args:= OS.get_cmdline_user_args()
    for tok in user_args:
        var s:= str(tok)
        if not s.begins_with("--"):
            continue
        s = s.substr(2)
        var eq:= s.find("=")
        if eq >= 0:
            out[s.substr(0, eq)] = s.substr(eq + 1)
        else:
            out[s] = true
    return out
func _apply_cli_overrides() -> void:
    if args.has("quality"):
        var q:= str(args["quality"]).to_lower()
        for k in["low", "balanced", "high", "extreme", "省电", "均衡", "高", "极致"]:
            if q == k or q == str(KonohaConfig.QUALITY_LABELS.get(k, "")):
                if k in["省电", "均衡", "高", "极致"]:
                    q ={"省电":"low", "均衡":"balanced", "高":"high", "极致":"extreme"}[k]
                settings["quality"] = q
                settings["render_scale"] = float(KonohaConfig.preset(q)["scale"])
                break
    if args.has("scale"):
        settings["render_scale"] = clampf(float(str(args["scale"])), 0.5, 2.0)
    if args.has("fps"):
        settings["fps_cap"] = clampi(int(str(args["fps"])), 30, 144)
    if args.has("no-adaptive"):
        settings["adaptive"] = false
    if args.has("no-stats"):
        settings["show_stats"] = false
func _load_game_config_early() -> void:
    game_config = _read_json("res://assets/game.json")
    budget = game_config.get("budget", {})
    if budget.is_empty():
        budget ={
            "character_tris_lod0":18000, "monster_tris_lod0":28000,
            "active_characters":6, "active_monsters":3,
        }
func _setup_hud() -> void:
    hud = HudScript.new()
    add_child(hud)
    hud.configure(settings, budget, mobile_ui)
    hud.start_requested.connect(_on_start_requested)
    hud.explore_requested.connect(_on_explore_requested)
    hud.hokage_explore_requested.connect(_on_hokage_explore_requested)
    hud.map_switch_requested.connect(_on_map_switch_requested)
    hud.hero_cycle_requested.connect(_on_hero_cycle_requested)
    hud.quality_selected.connect(_on_quality_selected)
    hud.fps_selected.connect(_on_fps_selected)
    hud.scale_selected.connect(_on_scale_selected)
    hud.adaptive_selected.connect(_on_adaptive_selected)
    hud.stats_selected.connect(_on_stats_selected)
    hud.bgm_selected.connect(_on_bgm_selected)
    hud.sfx_selected.connect(_on_sfx_selected)
    hud.reset_camera_requested.connect(_on_reset_camera)
    hud.jump_requested.connect(_on_jump_requested)
    hud.joystick_changed.connect(_on_joystick_changed)
    hud.sprint_changed.connect(_on_sprint_changed)
    hud.settings_closed.connect(_on_settings_closed)
    hud.budget = budget.duplicate(true)
    hud.sync_settings(settings)
func _setup_audio() -> void:
    if args.has("no-audio"):
        return
    _audio_ready = true
    var bgm_path:= "res://assets/audio/bgm_village_loop.wav"
    if ResourceLoader.exists(bgm_path):
        _bgm = AudioStreamPlayer.new()
        _bgm.name = "BGM"
        add_child(_bgm)
        var stream = load(bgm_path)
        if stream is AudioStreamWAV:
            stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
            stream.loop_begin = 0
            stream.loop_end = int(round(stream.get_length() * float(stream.mix_rate)))
        _bgm.stream = stream
        _bgm.volume_db = _bgm_db()
        _bgm.finished.connect(func():
            if _bgm != null and not args.has("no-audio"):
                _bgm.play())
    for surf in["gravel", "grass", "stone", "wood"]:
        var arr:Array[AudioStream] =[]
        for i in range(1, 5):
            var p:= "res://assets/audio/step_%s_%d.wav" %[surf, i]
            if ResourceLoader.exists(p):
                var st = load(p)
                if st is AudioStream:
                    arr.append(st)
        _sfx_streams[surf] = arr
    for i in 8:
        var p:= AudioStreamPlayer.new()
        p.name = "SFX%d" % i
        add_child(p)
        _sfx_pool.append(p)
func _bgm_db() -> float:
    var v:= float(settings.get("bgm_volume", 0.65))
    if v <= 0.001:
        return -80.0
    return linear_to_db(v) - 3.0
func _sfx_db() -> float:
    var v:= float(settings.get("sfx_volume", 0.85))
    if v <= 0.001:
        return -80.0
    return linear_to_db(v) - 2.0
func _play_step(surface:String, sprinting:bool) -> void:
    if not _audio_ready or _sfx_pool.is_empty():
        return
    var key:= surface
    if not _sfx_streams.has(key) or(_sfx_streams[key] as Array).is_empty():
        key = "stone"
    var arr:Array = _sfx_streams.get(key, [])
    if arr.is_empty():
        return
    var stream:AudioStream = arr[randi() % arr.size()]
    var p:AudioStreamPlayer = null
    for cand in _sfx_pool:
        if not cand.playing:
            p = cand
            break
    if p == null:
        p = _sfx_pool[randi() % _sfx_pool.size()]
    p.stream = stream
    p.volume_db = _sfx_db() +(1.5 if sprinting else 0.0) + randf_range(-2.0, 0.5)
    p.pitch_scale = randf_range(0.94, 1.08) *(1.06 if sprinting else 1.0)
    p.play()
func _play_one_shot(path:String, gain_db:float = 0.0, pitch:float = 1.0) -> void:
    if not _audio_ready or _sfx_pool.is_empty() or not ResourceLoader.exists(path):
        return
    var stream = load(path)
    if not(stream is AudioStream):
        return
    var p:AudioStreamPlayer = null
    for cand in _sfx_pool:
        if not cand.playing:
            p = cand
            break
    if p == null:
        p = _sfx_pool[randi() % _sfx_pool.size()]
    p.stream = stream
    p.volume_db = _sfx_db() + gain_db
    p.pitch_scale = pitch
    p.play()
func _play_jump() -> void:
    _play_one_shot("res://assets/audio/jump.wav", -2.0, 1.0)
func _play_land(_surface:String) -> void:
    _play_one_shot("res://assets/audio/land.wav", -1.0, 0.96)
func _apply_engine_fps() -> void:
    if args.has("max-fps"):
        Engine.max_fps = clampi(int(str(args["max-fps"])), 15, 240)
    elif _bench_mode or _vista_mode:
        Engine.max_fps = 0
    else:
        Engine.max_fps = int(settings.get("fps_cap", 60))
func _on_start_requested() -> void:
    if _starting or _battle_starting:
        return
    _show_hero_select()
func _on_explore_requested() -> void:
    if _starting or _battle_starting:
        return
    _show_hero_select("explore", "village")
func _on_hokage_explore_requested() -> void:
    if _starting or _battle_starting:
        return
    _show_hero_select("explore", "hokage")
func _show_hero_select(p_mode:String = "battle", p_map:String = "village") -> void:
    _select_mode = "explore" if p_mode == "explore" else "battle"
    _select_map = "hokage" if p_map == "hokage" else "village"
    if hero_select == null:
        hero_select = HeroSelectScript.new()
        hero_select.name = "HeroSelect"
        add_child(hero_select)
        hero_select.hero_chosen.connect(_on_hero_chosen)
        hero_select.cancelled.connect(_on_hero_cancelled)
    hud.hide_menu()
    state = "select"
    hero_select.open(_select_mode, _select_map)
func _on_hero_chosen(hero_id:String) -> void:
    if not["naruto", "sasuke", "sakura", "madara"].has(hero_id):
        hero_id = "naruto"
    selected_hero = hero_id
    var chosen_mode:= _select_mode
    var chosen_map:= _select_map
    _select_mode = "battle"
    _select_map = "village"
    if chosen_mode == "explore":
        _pending_explore_map = chosen_map
        _start_game("explore", hero_id)
    else:
        _pending_explore_map = "village"
        _start_game("battle", hero_id)
func _on_hero_cancelled() -> void:
    if state == "select":
        state = "menu"
        hud.show_menu()
func _ensure_battle() -> void:
    if battle == null:
        var BattleScript = load("res://scripts/battle_controller.gd")
        if BattleScript == null:
            push_error("battle_controller.gd missing")
            return
        battle = BattleScript.new()
        battle.name = "BattleController"
        add_child(battle)
        battle.setup(player, camera_rig, terrain, world_root, hud)
        battle.request_change_hero.connect(_on_battle_change_hero)
        battle.request_title.connect(_on_battle_title)
    battle.setup(player, camera_rig, terrain, world_root, hud)
func _start_game(start_mode:String = "explore", hero_id:String = "") -> void:
    if _starting or _battle_starting:
        return
    _starting = true
    state = "loading"
    var is_battle:= start_mode == "battle"
    hud.show_loading("正在进入木叶村" if not is_battle else "正在准备忍界生存战", "正在载入原版村内建筑、原版树与 24 米区块")
    await get_tree().process_frame
    await get_tree().process_frame
    if _bgm != null and not _bgm.playing:
        _bgm.play()
    var ok:bool = true
    if not _world_ready or player == null or chunk_manager == null or terrain == null:
        ok = await _build_world()
    if not ok:
        _starting = false
        hud.set_loading_progress(100.0, "载入失败：缺少场景资源")
        hud.show_toast("场景资源缺失，请检查 assets 目录", 6.0)
        state = "menu"
        return
    hud.set_loading_progress(100.0, "木叶村已就绪")
    await get_tree().process_frame
    hud.hide_loading()
    hud.hide_menu()
    if hero_select != null:
        hero_select.close()
    state = "playing"
    mode = "battle" if is_battle else "explore"
    _state_time = 0.0
    _input_enabled = true
    if explore_zone != "village":
        _leave_explore_zone_silent()
    if hero_id != "" and EXPLORE_HERO_IDS.has(hero_id):
        selected_hero = hero_id
    player.set_input_enabled(true)
    var spawn:Dictionary = game_config.get("spawn_blender", {"x":10.0, "y":-75.0})
    player.teleport_blender(float(spawn.get("x", 10.0)), float(spawn.get("y", -75.0)), float(game_config.get("camera_yaw_deg", 0.0)))
    if is_battle:
        if hero_id == "":
            hero_id = selected_hero
        selected_hero = hero_id
        _battle_starting = true
        hud.hide_hud()
        if explore_hero != null and is_instance_valid(explore_hero):
            explore_hero.clear()
        _ensure_battle()
        if battle != null:
            battle.start(hero_id)
        _battle_starting = false
        _apply_all_video_settings()
        _refresh_landmark_hud(true)
        _update_stats(0.0)
    else:
        if battle != null and battle.active:
            battle.stop()
        _leave_explore_zone_silent()
        hud.show_hud()
        if _clean:
            hud.hide_hud()
        camera_rig.set_distance_limits(5.5, 28.0)
        camera_rig.set_home_view(float(game_config.get("camera_yaw_deg", 0.0)), 45.0, float(game_config.get("camera_zoom", 15.0)))
        camera_rig.set_yaw_degrees(float(game_config.get("camera_yaw_deg", 0.0)))
        camera_rig.set_distance(float(game_config.get("camera_zoom", 15.0)))
        camera_rig.pitch_deg = 45.0
        camera_rig.snap()
        _apply_all_video_settings()
        _apply_explore_hero(selected_hero)
        hud.set_explore_zone("village", _landmark_count())
        _refresh_landmark_hud(true)
        _update_stats(0.0)
        var want_map:= _pending_explore_map
        _pending_explore_map = "village"
        if want_map == "hokage":
            if _switch_explore_zone("hokage", true):
                hud.show_toast("已抵达火影岩 · 拖动 旋转自由视角 · 滚轮/双指 缩放 · 空格/按钮 跳跃", 4.5)
            else:
                hud.show_toast("火影岩地图资源缺失，已留在木叶村", 4.5)
        else:
            hud.show_toast("自由漫游木叶村 · 拖动 旋转自由视角 · 空格/按钮 跳跃 · 顶部可前往火影岩", 4.0)
    _starting = false
func _on_battle_change_hero() -> void:
    mode = "explore"
    state = "select"
    hud.hide_hud()
    _show_hero_select()
func _on_battle_title() -> void:
    mode = "explore"
    state = "menu"
    _starting = false
    _input_enabled = false
    if player != null:
        player.set_input_enabled(false)
    hud.hide_hud()
    hud.hide_loading()
    hud.show_menu()
func _on_quality_selected(q:String) -> void:
    if not KonohaConfig.PRESETS.has(q):
        return
    settings["quality"] = q
    settings["render_scale"] = float(KonohaConfig.preset(q)["scale"])
    _adaptive_factor = 1.0
    _adaptive_active = false
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
    _apply_all_video_settings()
    if chunk_manager != null:
        chunk_manager.set_quality(KonohaConfig.preset(q))
    if trees != null:
        trees.set_quality(KonohaConfig.preset(q))
    if _world_ready and chunk_manager != null:
        chunk_manager.warm_start()
    if state == "playing":
        hud.show_toast("画质：%s · 渲染 %s" %[KonohaConfig.label(q), KonohaConfig.scale_label(float(settings["render_scale"]))], 1.8)
func _on_fps_selected(cap:int) -> void:
    settings["fps_cap"] = KonohaConfig.normalize_fps(cap)
    _adaptive_factor = 1.0
    _adaptive_active = false
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
    _apply_engine_fps()
func _on_scale_selected(sc:float) -> void:
    settings["render_scale"] = KonohaConfig.normalize_scale(sc)
    _adaptive_factor = 1.0
    _adaptive_active = false
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
    _apply_viewport()
func _on_adaptive_selected(enabled:bool) -> void:
    settings["adaptive"] = enabled
    _adaptive_factor = 1.0
    _adaptive_active = false
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
    _apply_viewport()
func _on_stats_selected(enabled:bool) -> void:
    settings["show_stats"] = enabled
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
func _on_bgm_selected(vol:float) -> void:
    settings["bgm_volume"] = clampf(vol, 0.0, 1.0)
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
    if _bgm != null:
        _bgm.volume_db = _bgm_db()
func _on_sfx_selected(vol:float) -> void:
    settings["sfx_volume"] = clampf(vol, 0.0, 1.0)
    KonohaConfig.save_settings(settings)
    hud.sync_settings(settings)
func _on_reset_camera() -> void:
    if camera_rig != null and state == "playing":
        camera_rig.reset_view()
func _on_jump_requested() -> void:
    if player == null or state != "playing" or _automation or hud.is_ui_blocking():
        return
    if mode == "battle":
        if battle != null and not battle.is_input_blocked():
            player.request_jump()
    else:
        player.request_jump()
func _on_joystick_changed(vec:Vector2) -> void:
    _joy_vec = vec
func _on_sprint_changed(enabled:bool) -> void:
    _sprint_toggle = enabled
func _on_settings_closed() -> void:
    if player != null and state == "playing":
        player.set_input_enabled(true)
func _landmark_count() -> int:
    var lm = game_config.get("landmarks", [])
    return(lm as Array).size() if lm is Array else 0
func _ensure_explore_hero() -> void:
    if player == null or world_root == null:
        return
    if explore_hero == null or not is_instance_valid(explore_hero):
        explore_hero = ExploreHeroScript.new()
        explore_hero.name = "ExploreHeroVisual"
        world_root.add_child(explore_hero)
        explore_hero.setup(player)
func _apply_explore_hero(id:String) -> void:
    selected_hero = id if EXPLORE_HERO_IDS.has(id) else "naruto"
    _ensure_explore_hero()
    if explore_hero != null:
        explore_hero.set_hero(selected_hero)
    if hud != null:
        hud.set_explore_hero(selected_hero)
func _ensure_explore_map() -> void:
    if player == null or camera_rig == null or chunk_manager == null or world_root == null:
        return
    if explore_map == null or not is_instance_valid(explore_map):
        explore_map = ExploreMapScript.new()
        explore_map.name = "ExploreMap"
        world_root.add_child(explore_map)
        explore_map.setup(player, camera_rig, chunk_manager, trees, terrain)
func _leave_explore_zone_silent() -> void:
    if explore_map != null and is_instance_valid(explore_map) and explore_map.is_in_hokage():
        explore_map.leave()
    explore_zone = "village"
func _switch_explore_zone(zone_id:String, quiet:bool = false) -> bool:
    var target:= "hokage" if zone_id == "hokage" else "village"
    if target == explore_zone:
        return true
    if player == null or camera_rig == null or mode != "explore":
        return false
    if target == "hokage":
        _ensure_explore_map()
        if explore_map == null:
            return false
        var ok:bool = explore_map.enter()
        if not ok:
            explore_zone = "village"
            if hud != null:
                hud.set_explore_zone("village", _landmark_count())
                if not quiet:
                    hud.show_toast("火影岩地图暂不可用（%s）· 已留在木叶村" % explore_map.missing_reason, 5.0)
            _refresh_landmark_hud(true)
            return false
        explore_zone = "hokage"
        if hud != null:
            hud.set_explore_zone("hokage")
            if not quiet:
                hud.show_toast("已抵达火影岩 · 拖动 旋转视角 · 滚轮/双指 缩放 · 空格/按钮 跳跃", 4.2)
        _adaptive_factor = 1.0
        _adaptive_active = false
        _apply_all_video_settings()
        _update_stats(0.0)
        return true
    if explore_map != null and is_instance_valid(explore_map) and explore_map.is_in_hokage():
        explore_map.leave()
    explore_zone = "village"
    if hud != null:
        hud.set_explore_zone("village", _landmark_count())
        if not quiet:
            hud.show_toast("已返回木叶村 · 继续探索 12 个地标", 3.0)
    _refresh_landmark_hud(true)
    _adaptive_factor = 1.0
    _adaptive_active = false
    _update_stats(0.0)
    return true
func _on_map_switch_requested(target:String) -> void:
    if state != "playing" or mode != "explore":
        return
    _switch_explore_zone("hokage" if target == "hokage" else "village")
func _on_hero_cycle_requested() -> void:
    if state != "playing" or mode != "explore":
        return
    var idx:= EXPLORE_HERO_IDS.find(selected_hero)
    var next_id:String = EXPLORE_HERO_IDS[(idx + 1) % EXPLORE_HERO_IDS.size()]
    _apply_explore_hero(next_id)
    if hud != null and explore_hero != null:
        var st:Dictionary = explore_hero.get_debug_state()
        var note:= "骨骼动画 Idle/Walk/Run/Jump" if bool(st.get("has_anim", false)) else("3D 模型（静态，程序化律动）" if bool(st.get("loaded", false)) else "纸偶回退")
        hud.show_toast("漫游忍者：%s · %s" %[explore_hero.get_hero_name(), note], 2.8)
func _read_json(path:String) -> Dictionary:
    if not FileAccess.file_exists(path):
        push_warning("Missing JSON:%s" % path)
        return{}
    var txt:= FileAccess.get_file_as_string(path)
    if txt.is_empty():
        return{}
    var parsed = JSON.parse_string(txt)
    if parsed is Dictionary:
        return parsed
    push_warning("Invalid JSON:%s" % path)
    return{}
func _build_world() -> bool:
    manifest = _read_json("res://assets/manifest.json")
    if manifest.is_empty():
        push_error("manifest.json missing")
        state = "menu"
        return false
    game_config = _read_json("res://assets/game.json")
    if game_config.is_empty():
        game_config ={"spawn_blender":{"x":10.0, "y":-75.0}, "camera_yaw_deg":0.0, "camera_zoom":15.0}
    _load_game_config_early()
    hud.budget = budget.duplicate(true)
    if world_root != null:
        world_root.queue_free()
        world_root = null
        trees = null
        chunk_manager = null
        player = null
        camera_rig = null
        battle = null
        explore_hero = null
        explore_map = null
        explore_zone = "village"
    world_root = Node3D.new()
    world_root.name = "World"
    add_child(world_root)
    move_child(world_root, 0)
    hud.set_loading_progress(12.0, "正在生成天空、光照与材质")
    await get_tree().process_frame
    _setup_environment()
    _setup_materials()
    hud.set_loading_progress(24.0, "正在载入高精度地面高度场")
    await get_tree().process_frame
    terrain = KonohaTerrain.new()
    if not terrain.load_from_manifest(manifest):
        push_error("Terrain failed to load")
        state = "menu"
        return false
    hud.set_loading_progress(38.0, "正在载入地形与远景建筑")
    await get_tree().process_frame
    terrain_tris = _instantiate_glb(str(manifest.get("terrain_file", "res://assets/terrain.glb")), terrain_meshes, false, "TerrainMesh")
    base_lod0_tris = _instantiate_glb(str(manifest.get("base_file", "res://assets/base.glb")), base_meshes, true, "BaseStructures")
    if str(manifest.get("base_lod1_file", "")) != "" and ResourceLoader.exists(str(manifest.get("base_lod1_file", ""))):
        base_lod1_tris = _instantiate_glb(str(manifest.get("base_lod1_file", "")), base_lod1_meshes, false, "BaseStructuresLOD1")
    else:
        base_lod1_tris = base_lod0_tris
    base_tris = base_lod0_tris
    hud.set_loading_progress(54.0, "正在构建碰撞与角色")
    await get_tree().process_frame
    _setup_base_collision()
    player = PlayerScript.new()
    player.name = "Player"
    world_root.add_child(player)
    player.setup(terrain)
    var bounds:Dictionary = game_config.get("bounds_blender", {})
    if not bounds.is_empty():
        var mnx:= float(bounds.get("min_x", -258.0)) + 3.0
        var mxx:= float(bounds.get("max_x", 288.0)) - 3.0
        var mny:= float(bounds.get("min_y", -486.0)) + 3.0
        var mxy:= float(bounds.get("max_y", 14.0)) - 3.0
        player.set_bounds(mnx, - mxy, mxx, - mny)
    player.footstep.connect(_play_step)
    player.jumped.connect(_play_jump)
    player.landed.connect(_play_land)
    var spawn:Dictionary = game_config.get("spawn_blender", {"x":10.0, "y":-75.0})
    player.teleport_blender(float(spawn.get("x", 10.0)), float(spawn.get("y", -75.0)), float(game_config.get("camera_yaw_deg", 0.0)))
    camera_rig = CameraRigScript.new()
    camera_rig.name = "CameraRig"
    world_root.add_child(camera_rig)
    camera_rig.setup(player, terrain)
    camera_rig.set_yaw_degrees(float(game_config.get("camera_yaw_deg", 0.0)))
    camera_rig.set_distance(float(game_config.get("camera_zoom", 15.0)))
    hud.set_loading_progress(62.0, "正在载入原始村内树（13, 203 棵 · LOD 实例）")
    await get_tree().process_frame
    if trees != null:
        trees.queue_free()
        trees = null
    tree_material = detail_material.duplicate()
    tree_material.set_shader_parameter("force_foliage", 1.0)
    trees = OriginalTreesScript.new()
    trees.name = "OriginalTrees"
    world_root.add_child(trees)
    var trees_ok:bool = trees.setup(player, terrain, tree_material, fast_material, "res://assets/trees/trees.json")
    if not trees_ok:
        push_warning("OriginalTrees failed to load;continuing without village trees")
    trees.set_quality(KonohaConfig.preset(str(settings.get("quality", "balanced"))))
    hud.set_loading_progress(72.0, "正在装配 24 米小区块与邻接预加载")
    await get_tree().process_frame
    chunk_manager = ChunkManagerScript.new()
    chunk_manager.name = "ChunkManager"
    world_root.add_child(chunk_manager)
    chunk_manager.setup(manifest, detail_material, fast_material, player)
    chunk_manager.set_base_triangles(base_tris + terrain_tris)
    chunk_manager.set_quality(KonohaConfig.preset(str(settings.get("quality", "balanced"))))
    _apply_materials_and_shadows()
    _apply_environment_preset()
    player.teleport_blender(float(spawn.get("x", 10.0)), float(spawn.get("y", -75.0)), float(game_config.get("camera_yaw_deg", 0.0)))
    camera_rig.snap()
    hud.set_loading_progress(84.0, "正在计算区块碰撞并同步首屏")
    await get_tree().process_frame
    chunk_manager.warm_start()
    await get_tree().process_frame
    hud.set_loading_progress(96.0, "正在预热邻接区块（预加载环）")
    await get_tree().process_frame
    _world_ready = true
    _discovered.clear()
    _adaptive_factor = 1.0
    _adaptive_active = false
    _apply_all_video_settings()
    return true
func _instantiate_glb(path:String, collect:Array[MeshInstance3D], cast_shadow:bool, node_name:String) -> int:
    if not ResourceLoader.exists(path):
        push_warning("Missing GLB:%s" % path)
        return 0
    var res = load(path)
    if not(res is PackedScene):
        push_warning("Not a PackedScene:%s" % path)
        return 0
    var node:Node =(res as PackedScene).instantiate()
    node.name = node_name
    world_root.add_child(node)
    var tris:= 0
    for mi in _collect_meshes(node):
        mi.material_override = null
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        mi.extra_cull_margin = 4.0
        collect.append(mi)
        if mi.mesh != null:
            tris += _mesh_triangle_count(mi.mesh)
    return tris
func _mesh_triangle_count(mesh:Mesh) -> int:
    var total:= 0
    for s in mesh.get_surface_count():
        var arrays:= mesh.surface_get_arrays(s)
        if arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null:
            total +=(arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
        elif arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] != null:
            total +=(arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
    return total
func _collect_meshes(root:Node) -> Array:
    var out:Array =[]
    if root is MeshInstance3D:
        out.append(root)
    for child in root.get_children():
        out.append_array(_collect_meshes(child))
    return out
func _setup_base_collision() -> void:
    var path:= str(manifest.get("base_collision", "res://assets/collision/base.bin"))
    if path == "" or not FileAccess.file_exists(path):
        return
    var faces:= _read_collision_file(path)
    if faces.is_empty():
        return
    var shape:= ConcavePolygonShape3D.new()
    shape.backface_collision = true
    shape.set_faces(faces)
    base_collision_body = StaticBody3D.new()
    base_collision_body.name = "BaseCollision"
    base_collision_body.collision_layer = 2
    base_collision_body.collision_mask = 0
    var cs:= CollisionShape3D.new()
    cs.shape = shape
    base_collision_body.add_child(cs)
    world_root.add_child(base_collision_body)
func _read_collision_file(path:String) -> PackedVector3Array:
    var bytes:= FileAccess.get_file_as_bytes(path)
    var out:= PackedVector3Array()
    if bytes.size() < 8:
        return out
    var nfloats:= int(bytes.decode_u32(0))
    var arr:= bytes.slice(4).to_float32_array()
    nfloats = mini(nfloats, arr.size())
    var nverts:= nfloats / 3
    var ntri:= nverts / 3
    out.resize(ntri * 3)
    for i in ntri * 3:
        out[i] = Vector3(arr[i * 3], arr[i * 3 + 1], arr[i * 3 + 2])
    return out
func _setup_environment() -> void:
    environment = Environment.new()
    sky_mat = ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color("#2f5e83")
    sky_mat.sky_horizon_color = Color("#e9cda4")
    sky_mat.sky_curve = 0.12
    sky_mat.sky_energy_multiplier = 1.0
    sky_mat.ground_bottom_color = Color("#485b55")
    sky_mat.ground_horizon_color = Color("#dcb98d")
    sky_mat.ground_curve = 0.08
    sky_mat.sun_angle_max = 18.0
    sky_mat.sun_curve = 0.08
    var sky:= Sky.new()
    sky.sky_material = sky_mat
    sky.radiance_size = Sky.RADIANCE_SIZE_128
    environment.background_mode = Environment.BG_SKY
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_color = Color("#bfd2dc")
    environment.ambient_light_energy = 0.78
    environment.ambient_light_sky_contribution = 1.0
    environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
    environment.tonemap_mode = Environment.TONE_MAPPER_ACES
    environment.tonemap_exposure = 1.04
    environment.tonemap_white = 6.0
    environment.fog_enabled = true
    environment.fog_mode = Environment.FOG_MODE_DEPTH
    environment.fog_light_color = Color("#d8c8ae")
    environment.fog_light_energy = 0.85
    environment.fog_sun_scatter = 0.18
    environment.fog_density = 1.0
    environment.fog_sky_affect = 0.28
    environment.fog_aerial_perspective = 0.35
    environment.fog_depth_curve = 0.92
    environment.fog_depth_begin = 76.0
    environment.fog_depth_end = 130.0
    environment.adjustment_enabled = true
    environment.adjustment_brightness = 1.0
    environment.adjustment_contrast = 1.05
    environment.adjustment_saturation = 1.08
    world_env = WorldEnvironment.new()
    world_env.name = "WorldEnvironment"
    world_env.environment = environment
    world_root.add_child(world_env)
    sun = DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-47.0, -38.0, 0.0)
    sun.light_color = Color("#ffe2be")
    sun.light_energy = 1.38
    sun.light_specular = 0.45
    sun.shadow_enabled = true
    sun.shadow_opacity = 0.86
    sun.shadow_bias = 0.075
    sun.shadow_normal_bias = 1.15
    sun.shadow_blur = 1.1
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun.directional_shadow_max_distance = 70.0
    sun.directional_shadow_split_1 = 0.22
    sun.directional_shadow_fade_start = 0.8
    sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
    world_root.add_child(sun)
func _setup_materials() -> void:
    detail_material = ShaderMaterial.new()
    detail_material.shader = load("res://shaders/paper.gdshader")
    var noise_path:= "res://assets/textures/detail_noise.png"
    if ResourceLoader.exists(noise_path):
        detail_material.set_shader_parameter("detail_noise", load(noise_path))
    detail_material.set_shader_parameter("detail_strength", 0.17)
    detail_material.set_shader_parameter("detail_scale", 0.24)
    detail_material.set_shader_parameter("wind_strength", 0.1)
    detail_material.set_shader_parameter("backlight_strength", 0.16)
    detail_material.set_shader_parameter("tint", Color(1, 1, 1, 1))
    fast_material = ShaderMaterial.new()
    fast_material.shader = load("res://shaders/paper_fast.gdshader")
    fast_material.set_shader_parameter("tint", Color(1, 1, 1, 1))
func _apply_materials_and_shadows() -> void:
    var preset:= KonohaConfig.preset(str(settings.get("quality", "balanced")))
    if trees != null:
        trees.set_quality(preset)
    var detail:bool = bool(preset.get("detail", true))
    var shadows:bool = bool(preset.get("shadows", true))
    var mat:Material = detail_material if detail else fast_material
    var use_base_lod1:bool = str(settings.get("quality", "balanced")) in["low", "balanced"] and base_lod1_tris > 0
    for mi in base_meshes:
        mi.visible = not use_base_lod1
    for mi in base_lod1_meshes:
        mi.visible = use_base_lod1
    base_tris = base_lod1_tris if use_base_lod1 else base_lod0_tris
    var active_base:= base_lod1_meshes if use_base_lod1 else base_meshes
    for mi in active_base:
        mi.material_override = mat
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for mi in terrain_meshes:
        mi.material_override = mat
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if chunk_manager != null:
        chunk_manager.set_base_triangles(base_tris + terrain_tris)
func _apply_environment_preset() -> void:
    if environment == null:
        return
    if _cinematic_env_active:
        return
    var preset:= KonohaConfig.preset(str(settings.get("quality", "balanced")))
    environment.fog_depth_begin = float(preset.get("fog_begin", 70.0))
    environment.fog_depth_end = float(preset.get("fog_end", 120.0))
    environment.tonemap_exposure = float(preset.get("exposure", 1.04))
    environment.ambient_light_energy = float(preset.get("ambient_energy", 0.78))
    if sun != null:
        sun.light_energy = float(preset.get("sun_energy", 1.38))
        sun.shadow_enabled = bool(preset.get("shadows", true))
        sun.directional_shadow_max_distance = float(preset.get("shadow_distance", 70.0))
        var size:= int(preset.get("shadow_size", 2048))
        RenderingServer.directional_shadow_atlas_set_size(size, false)
func cinematic_env_save() -> void:
    if _cinematic_env_active or environment == null or sky_mat == null or sun == null:
        return
    _cinematic_env_saved ={
        "sky_top":sky_mat.sky_top_color,
        "sky_horizon":sky_mat.sky_horizon_color,
        "sky_energy":sky_mat.sky_energy_multiplier,
        "ground_bottom":sky_mat.ground_bottom_color,
        "ground_horizon":sky_mat.ground_horizon_color,
        "ambient_color":environment.ambient_light_color,
        "ambient_energy":environment.ambient_light_energy,
        "sun_color":sun.light_color,
        "sun_energy":sun.light_energy,
        "fog_color":environment.fog_light_color,
        "fog_energy":environment.fog_light_energy,
        "fog_density":environment.fog_density,
        "fog_begin":environment.fog_depth_begin,
        "fog_end":environment.fog_depth_end,
        "exposure":environment.tonemap_exposure,
        "saturation":environment.adjustment_saturation,
        "contrast":environment.adjustment_contrast,
        "brightness":environment.adjustment_brightness,
    }
    _cinematic_env_active = true
func cinematic_env_apply(storm:float, destruction:float) -> void:
    if environment == null or sky_mat == null or sun == null:
        return
    if not _cinematic_env_active:
        cinematic_env_save()
    var s:= clampf(storm, 0.0, 1.0)
    var d:= clampf(destruction, 0.0, 1.0)
    sky_mat.sky_top_color = Color("#2f5e83").lerp(Color("#1c0e2e"), s).lerp(Color("#1b1420"), d * 0.65)
    sky_mat.sky_horizon_color = Color("#e9cda4").lerp(Color("#7e2e4c"), s).lerp(Color("#7c4744"), d * 0.85)
    sky_mat.sky_energy_multiplier = lerpf(1.0, 0.86, s)
    sky_mat.ground_bottom_color = Color("#485b55").lerp(Color("#201726"), s)
    sky_mat.ground_horizon_color = Color("#dcb98d").lerp(Color("#5e2b3d"), s)
    sun.light_color = Color("#ffe2be").lerp(Color("#ffc4a4"), s).lerp(Color("#e2a68e"), d * 0.8)
    sun.light_energy = lerpf(lerpf(1.38, 0.74, s), 0.6, d)
    environment.ambient_light_color = Color("#bfd2dc").lerp(Color("#8f7cab"), s).lerp(Color("#8c7d88"), d * 0.7)
    environment.ambient_light_energy = lerpf(lerpf(0.78, 0.52, s), 0.46, d)
    environment.fog_light_color = Color("#d8c8ae").lerp(Color("#7d4760"), s).lerp(Color("#6f5a58"), d * 0.8)
    environment.fog_light_energy = lerpf(lerpf(0.85, 1.05, s), 1.08, d)
    environment.fog_density = lerpf(lerpf(1.0, 1.22, s), 1.42, d)
    environment.fog_depth_begin = lerpf(lerpf(76.0, 58.0, s), 40.0, d)
    environment.fog_depth_end = lerpf(lerpf(130.0, 360.0, s), 165.0, d)
    environment.tonemap_exposure = lerpf(lerpf(1.04, 0.96, s), 0.93, d)
    environment.adjustment_saturation = lerpf(lerpf(1.08, 0.94, s), 0.86, d)
    environment.adjustment_contrast = lerpf(1.05, 1.18, maxf(s, d * 0.65))
    environment.adjustment_brightness = lerpf(1.0, 0.94, s)
    if _bgm != null:
        _bgm.volume_db = _bgm_db() +(-24.0 if s > 0.04 else 0.0)
func cinematic_env_restore() -> void:
    if not _cinematic_env_active:
        return
    var sv:= _cinematic_env_saved
    _cinematic_env_active = false
    if environment != null and sky_mat != null and sun != null:
        sky_mat.sky_top_color = sv.get("sky_top", Color("#2f5e83"))
        sky_mat.sky_horizon_color = sv.get("sky_horizon", Color("#e9cda4"))
        sky_mat.sky_energy_multiplier = float(sv.get("sky_energy", 1.0))
        sky_mat.ground_bottom_color = sv.get("ground_bottom", Color("#485b55"))
        sky_mat.ground_horizon_color = sv.get("ground_horizon", Color("#dcb98d"))
        environment.ambient_light_color = sv.get("ambient_color", Color("#bfd2dc"))
        sun.light_color = sv.get("sun_color", Color("#ffe2be"))
        environment.fog_light_color = sv.get("fog_color", Color("#d8c8ae"))
        environment.fog_light_energy = float(sv.get("fog_energy", 0.85))
        environment.fog_density = float(sv.get("fog_density", 1.0))
        environment.adjustment_saturation = float(sv.get("saturation", 1.08))
        environment.adjustment_contrast = float(sv.get("contrast", 1.05))
        environment.adjustment_brightness = float(sv.get("brightness", 1.0))
        _apply_environment_preset()
    if _bgm != null:
        _bgm.volume_db = _bgm_db()
    _cinematic_env_saved.clear()
func _apply_viewport() -> void:
    var vp:= get_viewport()
    if vp == null:
        return
    var base_scale:= KonohaConfig.normalize_scale(float(settings.get("render_scale", 1.0)))
    var target:= base_scale * _adaptive_factor
    if _bench_mode or _capture_mode or _vista_mode:
        target = base_scale
    target = clampf(target, 0.4, 1.0)
    _effective_scale = target
    vp.scaling_3d_scale = target
    var preset:= KonohaConfig.preset(str(settings.get("quality", "balanced")))
    var msaa:= int(preset.get("msaa", 0))
    if is_mobile or mobile_ui:
        msaa = 0
    vp.msaa_3d = msaa
func _apply_all_video_settings() -> void:
    _apply_engine_fps()
    _apply_viewport()
    _apply_environment_preset()
    _apply_materials_and_shadows()
    if chunk_manager != null:
        chunk_manager.set_quality(KonohaConfig.preset(str(settings.get("quality", "balanced"))))
func _process(delta:float) -> void:
    _state_time += delta
    match state:
        "playing":
            _handle_player_input()
            _tick_adaptive(delta)
            _tick_stats(delta)
            if mode != "battle" and explore_zone == "village":
                _tick_landmarks(delta)
        "bench":
            _tick_bench(delta)
        "walk":
            _tick_walk(delta)
        _:
            pass
func _physics_process(delta:float) -> void:
    pass
func _handle_player_input() -> void:
    if player == null or camera_rig == null:
        return
    var blocked:bool = _automation or hud.is_ui_blocking()
    if mode == "battle" and battle != null and battle.is_input_blocked():
        blocked = true
    if blocked:
        if _input_enabled:
            _input_enabled = false
            player.set_input_enabled(false)
        _rmb_down = false
        _lmb_down = false
        return
    if not _input_enabled:
        _input_enabled = true
        player.set_input_enabled(true)
    var forward:Vector3 = camera_rig.get_forward_ground()
    var right:Vector3 = camera_rig.get_right_ground()
    var move:= Vector3.ZERO
    var joy:= Vector2.ZERO
    if mode == "battle" and battle != null:
        joy = battle.get_joystick_vec()
    elif mobile_ui:
        joy = hud.get_joystick_vec()
    if joy.length() > 0.08:
        move = forward *(- joy.y) + right * joy.x
    else:
        var v:= 0.0
        var h:= 0.0
        if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
            v += 1.0
        if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
            v -= 1.0
        if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
            h += 1.0
        if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
            h -= 1.0
        if v != 0.0 or h != 0.0:
            move =(forward * v + right * h)
            if move.length() > 1.0:
                move = move.normalized()
    var sprint:=(Input.is_key_pressed(KEY_SHIFT) or _sprint_toggle) and mode != "battle"
    player.set_move_input(move, sprint)
func _input(event:InputEvent) -> void:
    if event is InputEventKey:
        var ke:= event as InputEventKey
        if ke.pressed and not ke.echo:
            if ke.keycode == KEY_ESCAPE:
                if hud != null and hud.is_settings_open():
                    hud.close_settings()
                    get_viewport().set_input_as_handled()
                elif mode == "battle":
                    return
                elif state == "playing" and not _automation:
                    hud.open_settings()
                    get_viewport().set_input_as_handled()
            elif ke.keycode == KEY_R and state == "playing" and mode != "battle" and not _automation and hud != null and not hud.is_ui_blocking():
                camera_rig.reset_view()
            elif ke.keycode == KEY_SPACE and state == "playing" and mode != "battle" and not _automation and hud != null and not hud.is_ui_blocking():
                player.request_jump()
            elif state == "playing" and mode != "battle" and not _automation and hud != null and not hud.is_ui_blocking() and explore_hero != null and(ke.keycode == KEY_J or ke.keycode == KEY_K or ke.keycode == KEY_L):
                var kind:= "attack" if ke.keycode == KEY_J else("cast" if ke.keycode == KEY_K else "ult")
                if explore_hero.trigger_action(kind):
                    hud.show_toast("动作展示：%s" % kind.capitalize(), 1.2)
            elif ke.keycode == KEY_F11 and not _automation:
                var w:= get_window()
                w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
        return
    if state != "playing" or _automation or hud == null or hud.is_ui_blocking():
        _rmb_down = false
        _lmb_down = false
        return
    if event is InputEventMouseButton:
        var mb:= event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_LEFT:
            _lmb_down = mb.pressed and mode != "battle"
        elif mb.button_index == MOUSE_BUTTON_RIGHT:
            _rmb_down = mb.pressed
        elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
            camera_rig.zoom_by(0.9)
        elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            camera_rig.zoom_by(1.1)
    elif event is InputEventMouseMotion:
        var mm:= event as InputEventMouseMotion
        if mm.device == -1:
            return
        if mode != "battle" and(_lmb_down or _rmb_down):
            camera_rig.add_yaw(- mm.relative.x * 0.24)
            camera_rig.add_pitch(mm.relative.y * 0.18)
            get_viewport().set_input_as_handled()
        elif _rmb_down:
            camera_rig.add_yaw(- mm.relative.x * 0.24)
            get_viewport().set_input_as_handled()
func _unhandled_input(event:InputEvent) -> void:
    if state != "playing" or _automation or hud == null or hud.is_ui_blocking():
        return
    if event is InputEventScreenTouch:
        var st:= event as InputEventScreenTouch
        if st.pressed:
            _touch_cam[st.index] = st.position
            if _touch_cam.size() == 2:
                var pts:= _touch_cam.values()
                _pinch_last =(pts[0] as Vector2).distance_to(pts[1] as Vector2)
        else:
            _touch_cam.erase(st.index)
            _pinch_last = 0.0
    elif event is InputEventScreenDrag:
        var sd:= event as InputEventScreenDrag
        if _touch_cam.has(sd.index):
            _touch_cam[sd.index] = sd.position
            if _touch_cam.size() == 2:
                var pts:= _touch_cam.values()
                var cur:float =(pts[0] as Vector2).distance_to(pts[1] as Vector2)
                if _pinch_last > 1.0 and cur > 1.0:
                    camera_rig.zoom_by(_pinch_last / cur)
                _pinch_last = cur
            elif _touch_cam.size() == 1:
                camera_rig.add_yaw(- sd.relative.x * 0.19)
                if mode != "battle":
                    camera_rig.add_pitch(sd.relative.y * 0.16)
func _notification(what:int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
        _rmb_down = false
        _lmb_down = false
        _touch_cam.clear()
func _tick_stats(delta:float) -> void:
    _stats_timer -= delta
    if _stats_timer > 0.0 or chunk_manager == null or hud == null:
        return
    _stats_timer = 0.25
    _update_stats(delta)
func _update_stats(_delta:float) -> void:
    if chunk_manager == null or hud == null:
        return
    var preset:= KonohaConfig.preset(str(settings.get("quality", "balanced")))
    var cs:Dictionary = chunk_manager.get_stats()
    var ts:Dictionary = trees.get_stats() if trees != null else{}
    var drawn:= Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
    var calls:= int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
    var stats:={
        "fps":Engine.get_frames_per_second(),
        "quality_label":KonohaConfig.label(str(settings.get("quality", "balanced"))),
        "effective_scale":_effective_scale,
        "adaptive_active":_adaptive_active and bool(settings.get("adaptive", true)),
        "active_tris":int(cs.get("active_tris", 0)) + int(ts.get("tris", 0)),
        "drawn_primitives":drawn,
        "draw_calls":calls,
        "lod0":cs.get("lod0", 0), "lod1":cs.get("lod1", 0), "lod2":cs.get("lod2", 0),
        "pending":cs.get("pending", 0),
        "preload_ready":cs.get("preload_ready", 0), "preload_need":cs.get("preload_need", 0),
        "center_cell":cs.get("center_cell", [0, 0]),
        "tree_visible":ts.get("visible", 0), "tree_total":ts.get("total", 0),
        "tree_lod0":ts.get("lod0", 0), "tree_lod1":ts.get("lod1", 0), "tree_lod2":ts.get("lod2", 0),
        "tree_tris":ts.get("tris", 0),
        "scene_budget_tris":preset.get("scene_budget_tris", 0),
        "actor_reserve_ratio":preset.get("actor_reserve_ratio", 0.28),
    }
    if explore_zone == "hokage" and explore_map != null and is_instance_valid(explore_map):
        stats["active_tris"] = int(explore_map.total_tris)
        stats["lod0"] = 0
        stats["lod1"] = 0
        stats["lod2"] = 0
        stats["pending"] = 0
        stats["preload_ready"] = 0
        stats["preload_need"] = 0
        stats["tree_visible"] = 0
        stats["tree_tris"] = 0.0
        stats["center_cell"] =[0, 0]
    hud.update_stats(stats)
func _tick_adaptive(delta:float) -> void:
    if not bool(settings.get("adaptive", true)) or _automation:
        return
    var cap:= maxf(30.0, float(settings.get("fps_cap", 60)))
    _adapt_acc_time += delta
    _adapt_frames += 1
    if _adapt_acc_time < 1.0:
        return
    var avg_fps:= float(_adapt_frames) / maxf(_adapt_acc_time, 0.001)
    _adapt_acc_time = 0.0
    _adapt_frames = 0
    if avg_fps < cap * 0.82:
        _adapt_low_count += 1
        _adapt_high_count = 0
    elif avg_fps > cap * 0.94:
        _adapt_high_count += 1
        _adapt_low_count = 0
    else:
        _adapt_low_count = 0
        _adapt_high_count = 0
    if _adapt_low_count >= 2:
        _adapt_low_count = 0
        _adaptive_factor = maxf(0.55, _adaptive_factor - 0.06)
        _adaptive_active = _adaptive_factor < 0.999
        _apply_viewport()
        print("KONOHA_ADAPT fps=%.1f -> factor=%.2f" %[avg_fps, _adaptive_factor])
    elif _adapt_high_count >= 5:
        _adapt_high_count = 0
        if _adaptive_factor < 0.999:
            _adaptive_factor = minf(1.0, _adaptive_factor + 0.035)
            _adaptive_active = _adaptive_factor < 0.999
            _apply_viewport()
            print("KONOHA_ADAPT fps=%.1f -> factor=%.2f" %[avg_fps, _adaptive_factor])
func _tick_landmarks(delta:float) -> void:
    _landmark_timer -= delta
    if _landmark_timer > 0.0:
        return
    _landmark_timer = 0.25
    _refresh_landmark_hud(false)
func _refresh_landmark_hud(force:bool) -> void:
    if player == null or game_config.is_empty() or hud == null:
        return
    if explore_zone != "village":
        return
    var landmarks:Array = game_config.get("landmarks", [])
    if landmarks.is_empty():
        return
    var bx:float = float(player.global_position.x)
    var by:float = - float(player.global_position.z)
    for lm in landmarks:
        var nm:= str(lm.get("name", ""))
        if _discovered.has(nm):
            continue
        var dx:float = bx - float(lm.get("x", 0.0))
        var dy:float = by - float(lm.get("y", 0.0))
        var radius:= float(lm.get("radius", 22.0))
        if dx * dx + dy * dy <= radius * radius:
            _discovered[nm] = true
            if not force:
                hud.show_toast("发现地点 · %s" % nm, 2.8)
    var best_d:= 1000000000000.0
    var best_name:= ""
    for lm in landmarks:
        var nm2:= str(lm.get("name", ""))
        if _discovered.has(nm2):
            continue
        var dx2:float = bx - float(lm.get("x", 0.0))
        var dy2:float = by - float(lm.get("y", 0.0))
        var d:= sqrt(dx2 * dx2 + dy2 * dy2)
        if d < best_d:
            best_d = d
            best_name = nm2
    _next_landmark_name = best_name
    _next_landmark_dist = 0.0 if best_name == "" else maxf(0.0, best_d - float(_landmark_radius(landmarks, best_name)))
    hud.update_objective(_discovered.size(), landmarks.size(), _next_landmark_name, _next_landmark_dist)
func _landmark_radius(landmarks:Array, nm:String) -> float:
    for lm in landmarks:
        if str(lm.get("name", "")) == nm:
            return float(lm.get("radius", 22.0))
    return 0.0
func _capture(path:String) -> bool:
    if path == "":
        return false
    await RenderingServer.frame_post_draw
    var img:= get_viewport().get_texture().get_image()
    if img == null:
        return false
    var dir:= path.get_base_dir()
    if dir != "":
        DirAccess.make_dir_recursive_absolute(dir)
    var err:= img.save_png(path)
    if err != OK:
        push_error("Failed to save screenshot %s(%d)" %[path, err])
        return false
    return true
func _capture_json(path:String, extra:Dictionary ={}) -> void:
    var out:={
        "shot":path,
        "saved":FileAccess.file_exists(path),
        "position_blender":[player.global_position.x, - player.global_position.z],
        "quality":KonohaConfig.label(str(settings.get("quality", "balanced"))),
        "render_scale":_effective_scale,
        "hud":hud != null and hud.hud_root != null and hud.hud_root.visible,
        "active_chunks":chunk_manager.get_active_cell_count() if chunk_manager != null else 0,
        "active_tris":chunk_manager.get_active_triangles() if chunk_manager != null else 0,
        "window_size":[get_window().size.x, get_window().size.y],
    }
    for k in extra.keys():
        out[k] = extra[k]
    print("CAPTURE_RESULT " + JSON.stringify(out))
func _setup_loaded_world_for_capture() -> bool:
    var ok:bool = await _build_world()
    if not ok:
        return false
    hud.hide_loading()
    hud.hide_menu()
    hud.hide_hud()
    state = "capture"
    _input_enabled = false
    if player != null:
        player.set_input_enabled(false)
    if player != null and args.has("at"):
        var parts:= str(args["at"]).split(", ")
        if parts.size() >= 2:
            player.teleport_blender(float(parts[0]), float(parts[1]), float(game_config.get("camera_yaw_deg", 0.0)))
    if camera_rig != null:
        if args.has("yaw"):
            camera_rig.set_yaw_degrees(float(str(args["yaw"])))
        if args.has("zoom"):
            camera_rig.set_distance(float(str(args["zoom"])))
        if args.has("face") and player != null:
            player.yaw_target = float(str(args["face"]))
            player.current_yaw = player.yaw_target
            if player._visual != null:
                player._visual.rotation.y = deg_to_rad(player.current_yaw)
        camera_rig.snap()
    _apply_all_video_settings()
    if args.has("hud") and not _clean and hud != null:
        hud.show_hud()
        _refresh_landmark_hud(true)
        _update_stats(0.0)
        hud.clear_toast()
    if args.has("toast") and hud != null:
        hud.show_toast(str(args["toast"]), 10.0)
    return true
func _run_menu_shot() -> void:
    state = "menu"
    hud.show_menu()
    if args.has("open-settings"):
        hud.open_settings()
    await get_tree().process_frame
    await get_tree().process_frame
    await get_tree().create_timer(float(str(args.get("delay", "1.4")))).timeout
    var out_path:= _normalize_path(str(args["menu-shot"]))
    var ok:bool = await _capture(out_path)
    print("MENU_CAPTURE_RESULT " + JSON.stringify({"shot":out_path, "saved":ok, "window":[get_window().size.x, get_window().size.y]}))
    get_tree().quit()
func _run_select_shot() -> void:
    state = "menu"
    hud.show_menu()
    await get_tree().process_frame
    await get_tree().process_frame
    _show_hero_select()
    await get_tree().create_timer(float(str(args.get("delay", "1.2")))).timeout
    var out_path:= _normalize_path(str(args["select-shot"]))
    var ok:bool = await _capture(out_path)
    print("SELECT_RESULT " + JSON.stringify({"shot":out_path, "saved":ok, "window":[get_window().size.x, get_window().size.y]}))
    if args.has("select-auto"):
        var hero:= str(args["select-auto"])
        hero_select.set_selected(hero)
        await get_tree().process_frame
        hero_select._confirm()
        await get_tree().create_timer(float(str(args.get("select-auto-wait", "9.0")))).timeout
        var info:={
            "state":state, "mode":mode, "hero":selected_hero,
            "battle_active":battle != null and battle.active,
            "rules_mode":battle.rules.mode if battle != null and battle.rules != null else "none",
            "enemies":battle.rules.enemies.size() if battle != null and battle.rules != null else 0,
            "hud_hidden":not hud.hud_root.visible,
            "chat":"ok",
        }
        if args.has("select-battle-shot"):
            var p2:= _normalize_path(str(args["select-battle-shot"]))
            info["battle_shot"] = p2
            info["saved"] = await _capture(p2)
        print("SELECT_AUTO_RESULT " + JSON.stringify(info))
    get_tree().quit()
func _run_battle_auto() -> void:
    var hero:= str(args["battle-auto"])
    if not["naruto", "sasuke", "sakura", "madara"].has(hero):
        hero = "naruto"
    await _start_game("battle", hero)
    if state != "playing" or battle == null:
        print("BATTLE_AUTO_RESULT " + JSON.stringify({"ok":false, "state":state}))
        get_tree().quit(2)
        return
    if args.has("battle-immortal") and battle.rules != null:
        battle.rules.player_max_hp = 1000000000.0
        battle.rules.player_hp = 1000000000.0
    if args.has("battle-pos") and player != null:
        var bp:= str(args["battle-pos"]).split(", ")
        if bp.size() >= 2:
            player.teleport_blender(float(bp[0]), - float(bp[1]), 0.0)
            if camera_rig != null:
                camera_rig.snap()
    if args.has("battle-lesson"):
        await _auto_battle_wait(float(str(args.get("battle-lesson", "3.0"))))
    if args.has("battle-levelup"):
        battle.rules.add_xp(1000.0)
        await get_tree().create_timer(1.0).timeout
    elif args.has("battle-boss"):
        battle.rules.debug_spawn_boss(int(str(args.get("battle-boss", "0"))))
        if args.has("battle-boss-wait"):
            await _auto_battle_wait(float(str(args["battle-boss-wait"])))
        else:
            await get_tree().create_timer(1.4).timeout
    else:
        await _auto_battle_wait(float(str(args.get("delay", "2.0"))))
    if args.has("battle-demo-madara") and hero == "madara":
        await _run_madara_battle_demo(str(args["battle-demo-madara"]))
    if args.has("battle-measure") and battle.rules != null:
        var secs:= float(str(args["battle-measure"]))
        battle.rules.player_max_hp = 1000000000.0
        battle.rules.player_hp = 1000000000.0
        var t0:= Time.get_ticks_usec()
        var last:= t0
        var frames:Array[float] =[]
        var draws:= 0.0
        var prims:= 0.0
        var n:= 0
        while float(Time.get_ticks_usec() - t0) / 1000000.0 < secs:
            await get_tree().process_frame
            if battle.rules != null and battle.rules.mode == "levelup":
                battle.rules.choose_upgrade(0)
            var now:= Time.get_ticks_usec()
            frames.append(float(now - last) / 1000.0)
            last = now
            draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
            prims += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
            n += 1
        var sorted:= frames.duplicate()
        sorted.sort()
        var sumf:= 0.0
        for f in frames:
            sumf += f
        var avg_ms:= sumf / maxf(1.0, float(frames.size()))
        info_measure ={
            "seconds":secs, "frames":frames.size(), "avg_ms":avg_ms, "avg_fps":1000.0 / maxf(0.001, avg_ms),
            "p95_ms":float(sorted[clampi(int(ceil(float(sorted.size()) * 0.95)) - 1, 0, sorted.size() - 1)]) if not sorted.is_empty() else 0.0,
            "p99_ms":float(sorted[clampi(int(ceil(float(sorted.size()) * 0.99)) - 1, 0, sorted.size() - 1)]) if not sorted.is_empty() else 0.0,
            "avg_draw_calls":draws / maxf(1.0, float(n)), "avg_primitives":prims / maxf(1.0, float(n)),
            "mode":battle.rules.mode, "level":battle.rules.player_level, "enemies":battle.rules.enemies.size(),
            "chunk_tris":chunk_manager.get_active_triangles() if chunk_manager != null else 0,
            "tree_tris":trees.get_visible_tris() if trees != null else 0,
        }
    var info:={
        "ok":true, "hero":hero, "mode":battle.rules.mode if battle.rules != null else "none",
        "time":battle.rules.time if battle.rules != null else 0.0,
        "kills":battle.rules.kills if battle.rules != null else 0,
        "level":battle.rules.player_level if battle.rules != null else 0,
        "enemies":battle.rules.enemies.size() if battle.rules != null else 0,
        "boss_name":battle.rules.boss_name if battle.rules != null else "",
        "cutscene_active":battle.is_deva_cutscene_active() if battle != null else false,
        "destroyed_map":bool(chunk_manager.get("destroyed_mode")) if chunk_manager != null else false,
        "player_world":[snappedf(battle.player.global_position.x, 0.1), snappedf(battle.player.global_position.y, 0.1), snappedf(battle.player.global_position.z, 0.1)] if battle != null and battle.player != null else[],
        "hp":battle.rules.player_hp if battle.rules != null else 0.0,
        "chunks":chunk_manager.get_stats() if chunk_manager != null else{},
        "trees":trees.get_stats() if trees != null else{},
        "fps":Engine.get_frames_per_second(),
        "draw_calls":int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
        "primitives":int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
        "window":[get_window().size.x, get_window().size.y],
    }
    if not info_measure.is_empty():
        info["measure"] = info_measure
        info["quality"] = str(settings.get("quality", "balanced"))
        info["effective_scale"] = _effective_scale
    if args.has("battle-shot"):
        var out_path:= _normalize_path(str(args["battle-shot"]))
        var saved:bool = await _capture(out_path)
        info["shot"] = out_path
        info["saved"] = saved
    print("BATTLE_AUTO_RESULT " + JSON.stringify(info))
    var f:= FileAccess.open(_normalize_path(str(args.get("battle-report", "user://battle_auto.json"))), FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(info, " "))
        f.close()
    if args.has("battle-quit-after"):
        await get_tree().create_timer(float(str(args["battle-quit-after"]))).timeout
    get_tree().quit()
func _run_madara_battle_demo(out_dir:String) -> void:
    if battle == null or battle.rules == null or battle.player == null:
        return
    var dir:= _normalize_path(out_dir)
    DirAccess.make_dir_recursive_absolute(dir)
    var p = battle.player
    p.set_input_enabled(true)
    var states:Dictionary ={}
    if battle.rules != null:
        battle.rules._spawn_timer = 99999.0
        if battle.rules.has_method("debug_kill_all"):
            battle.debug_kill_all()
    await get_tree().create_timer(0.35).timeout
    states["idle"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    await _capture(dir.path_join("madara_village_01_idle.png"))
    p.set_move_input(Vector3(0.0, 0.0, -1.0), false)
    await get_tree().create_timer(0.1).timeout
    states["walk"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    await _capture(dir.path_join("madara_village_02_walk.png"))
    await get_tree().create_timer(0.14).timeout
    states["jog"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    await _capture(dir.path_join("madara_village_02b_jog.png"))
    await get_tree().create_timer(0.85).timeout
    states["run"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    await _capture(dir.path_join("madara_village_03_run.png"))
    p.set_move_input(Vector3.ZERO, false)
    await get_tree().create_timer(0.55).timeout
    states["stop"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    for off_h in[Vector2(40, -150), Vector2(-120, -180), Vector2(170, -90)]:
        battle.rules.debug_spawn_enemy("panda", battle.rules.player_pos + off_h, {"hp":50000.0, "max_hp":50000.0})
    await get_tree().create_timer(0.3).timeout
    battle.rules.set_player_facing(Vector2(0.0, -1.0))
    battle.rules._madara_mini_cd = 0.0
    battle.rules._madara_skill_lock = 0.0
    battle.rules._madara_mini_lock = 0.0
    await _ui_tap(battle.ui._btn_skill)
    states["half_slam_ok"] = float(battle.rules.skill_cd) > 8.0
    await _wait_cine_time("_slam", 0.24, 2.0)
    await _capture(dir.path_join("madara_village_10_half_slam_raise.png"))
    states["half_slam_hero_hidden"] = not bool(battle._hero_model.visible) if battle._hero_model != null else false
    var hslam:Dictionary = battle._hero_cine._slam
    var hhalf:Dictionary = hslam.get("half", {})
    states["half_slam_model"] = str(hhalf.get("action", ""))
    states["half_slam_blue"] = str(battle._hero_cine._half_model_material().albedo_color)
    if hhalf.get("root") != null:
        var hroot:Node3D = hhalf["root"]
        states["half_slam_overlap_m"] = snappedf(Vector2(hroot.position.x - p.global_position.x, hroot.position.z - p.global_position.z).length(), 0.01)
    await _wait_cine_time("_slam", 0.5, 2.0)
    await _capture(dir.path_join("madara_village_11_half_slam_arms.png"))
    await _wait_cine_time("_slam", 0.83, 2.0)
    await _capture(dir.path_join("madara_village_12_half_slam_smash.png"))
    await _wait_cine_time("_slam", 0.98, 2.0)
    await _capture(dir.path_join("madara_village_13_half_slam_after.png"))
    await get_tree().create_timer(0.8).timeout
    states["half_slam_hero_restored"] = bool(battle._hero_model.visible) if battle._hero_model != null else false
    battle.debug_kill_all()
    await get_tree().create_timer(0.4).timeout
    battle.rules._ult_cd = 0.0
    await _ui_hold(battle.ui._btn_ult, 0.68)
    await get_tree().create_timer(1.25).timeout
    states["susanoo_left"] = float(battle._susanoo_left)
    states["susanoo_source"] = str(battle.fx._susanoo_model_source) if battle.fx != null else ""
    states["susanoo_anims"] = battle.fx._susanoo_model_anims.duplicate() if battle.fx != null else[]
    states["susanoo_idle_hero"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    states["susanoo_idle_model"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await _capture(dir.path_join("madara_village_04_susanoo_idle.png"))
    p.set_move_input(Vector3(0.0, 0.0, -1.0), false)
    await get_tree().create_timer(0.35).timeout
    states["susanoo_walk_hero"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    states["susanoo_walk_model"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await _capture(dir.path_join("madara_village_05_susanoo_walk.png"))
    await get_tree().create_timer(0.8).timeout
    states["susanoo_walk2_hero"] = str(battle._hero_ap.current_animation) if battle._hero_ap != null else "<no-ap>"
    states["susanoo_walk2_model"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await _capture(dir.path_join("madara_village_06_susanoo_walk2.png"))
    p.set_move_input(Vector3.ZERO, false)
    await get_tree().create_timer(0.45).timeout
    states["susanoo_stop_model"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    states["susanoo_radius"] = snappedf(float(p.get_collision_radius()), 0.01)
    states["susanoo_radius_scaled"] = bool(p.is_collision_radius_scaled())
    p.set_move_input(Vector3(-1.0, 0.0, 0.0), false)
    await get_tree().create_timer(0.95).timeout
    states["susanoo_turn_left_hero_yaw"] = snappedf(p.current_yaw, 0.1)
    states["susanoo_turn_left_rot_y"] = snappedf(rad_to_deg(battle.fx._susanoo_root.rotation.y), 0.1)
    states["susanoo_turn_left_anim"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await _capture(dir.path_join("madara_village_06b_susanoo_turn_left.png"))
    p.set_move_input(Vector3(0.0, 0.0, -1.0), false)
    await get_tree().create_timer(1.05).timeout
    states["susanoo_turn_fwd_hero_yaw"] = snappedf(p.current_yaw, 0.1)
    states["susanoo_turn_fwd_rot_y"] = snappedf(rad_to_deg(battle.fx._susanoo_root.rotation.y), 0.1)
    states["susanoo_turn_fwd_anim"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await _capture(dir.path_join("madara_village_06c_susanoo_turn_forward.png"))
    p.set_move_input(Vector3.ZERO, false)
    await get_tree().create_timer(0.4).timeout
    battle.rules.set_player_facing(Vector2(0.0, -1.0))
    battle.rules._attack_cd = 0.0
    await _ui_tap(battle.ui._btn_attack)
    await get_tree().create_timer(0.1).timeout
    states["attack_ok"] = float(battle.rules.get_snapshot()["attack_cd"]) > 1.2
    states["attack_model_anim"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await get_tree().create_timer(0.12).timeout
    await _capture(dir.path_join("madara_village_07_susanoo_attack.png"))
    await get_tree().create_timer(0.68).timeout
    states["after_attack_model_anim"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    battle.rules.set_player_facing(Vector2(0.0, -1.0))
    battle.rules._madara_mini_cd = 0.0
    await _ui_tap(battle.ui._btn_skill)
    await get_tree().create_timer(0.2).timeout
    states["skill_ok"] = float(battle.rules.skill_cd) > 8.0
    states["skill_model_anim"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    await _capture(dir.path_join("madara_village_08_susanoo_skill_raise.png"))
    await get_tree().create_timer(0.16).timeout
    await _capture(dir.path_join("madara_village_09_susanoo_skill_slam.png"))
    await get_tree().create_timer(0.55).timeout
    states["after_skill_model_anim"] = str(battle.fx._susanoo_model_ap.current_animation) if(battle.fx != null and battle.fx._susanoo_model_ap != null) else "<no-ap>"
    states["hero_model_visible"] = bool(battle._hero_model.visible) if battle._hero_model != null else false
    states["susanoo_left_end"] = float(battle._susanoo_left)
    states["susanoo_nodes"] = battle._madara_susanoo_nodes.size()
    battle.rules._madara_susanoo_t = 0.05
    battle._susanoo_left = 0.05
    await get_tree().create_timer(0.85).timeout
    states["susanoo_radius_after"] = snappedf(float(p.get_collision_radius()), 0.01)
    states["susanoo_hidden_after"] = not battle.fx._susanoo_root.visible
    p.teleport_blender(10.0, -118.0, 0.0)
    battle.rules.set_player_facing(Vector2(0.0, -1.0))
    if camera_rig != null:
        camera_rig.snap()
    await get_tree().create_timer(0.9).timeout
    if battle.rules.mode == "play":
        var rh_id:int = battle.rules.debug_spawn_enemy("rhino", battle.rules.player_pos + Vector2(230, -140), {"hp":20000.0, "max_hp":20000.0})
        for off_m in[Vector2(20, -160), Vector2(-130, -190), Vector2(150, -70)]:
            battle.rules.debug_spawn_enemy("panda", battle.rules.player_pos + off_m, {"hp":50000.0, "max_hp":50000.0})
        battle.rules.set_player_facing(Vector2(0.0, -1.0))
        battle.rules._ult_cd = 0.0
        battle.rules._madara_mini_cd = 0.0
        await get_tree().create_timer(0.25).timeout
        await _ui_tap(battle.ui._btn_ult)
        states["meteor_ok"] = bool(battle.rules._madara_cinematic_active)
        await _wait_cine_time("_meteor", 0.34, 2.5)
        await _capture(dir.path_join("madara_village_20_meteor_summon.png"))
        states["meteor_hero_hidden"] = not bool(battle._hero_model.visible) if battle._hero_model != null else false
        var mh:Dictionary = battle._hero_cine._meteor.get("half", {})
        states["meteor_half_model"] = str(mh.get("action", ""))
        if mh.get("root") != null:
            var mroot:Node3D = mh["root"]
            states["meteor_half_overlap_m"] = snappedf(Vector2(mroot.position.x - p.global_position.x, mroot.position.z - p.global_position.z).length(), 0.01)
        states["meteor_impact_world"] =[snappedf(battle.fx._meteor_impact.x, 0.1), snappedf(battle.fx._meteor_impact.z, 0.1)]
        await _wait_cine_time("_meteor", 0.68, 2.5)
        await _capture(dir.path_join("madara_village_21_small_meteor_fall.png"))
        await _wait_cine_time("_meteor", 1.1, 2.5)
        await _capture(dir.path_join("madara_village_22_small_meteor_landed.png"))
        states["meteor_small_visible"] = bool(battle.fx._meteor_small_root.visible)
        states["meteor_big_visible_early"] = bool(battle.fx._meteor_big_root.visible)
        await _wait_cine_time("_meteor", 2.02, 2.5)
        await _capture(dir.path_join("madara_village_23_big_meteor_enter.png"))
        await _wait_cine_time("_meteor", 2.3, 2.5)
        await _capture(dir.path_join("madara_village_24_big_meteor_above.png"))
        states["meteor_big_visible"] = bool(battle.fx._meteor_big_root.visible)
        states["meteor_big_radius_m"] = snappedf(float(battle.fx._meteor_big_rock.scale.x), 0.1)
        states["meteor_small_radius_m"] = snappedf(float(battle.fx._meteor_rock.scale.x), 0.1)
        await _wait_cine_time("_meteor", 2.48, 2.5)
        await _capture(dir.path_join("madara_village_25_big_meteor_smash.png"))
        await _wait_cine_time("_meteor", 2.76, 2.5)
        await _capture(dir.path_join("madara_village_26_small_meteor_shatter.png"))
        states["meteor_small_gone"] = bool(battle._hero_cine._meteor.get("small_gone", false))
        states["meteor_debris"] = int(battle._hero_cine._debris.size())
        await _wait_cine_time("_meteor", 3.06, 2.5)
        await _capture(dir.path_join("madara_village_27_meteor_crack.png"))
        await _wait_cine_time("_meteor", 3.72, 2.5)
        await _capture(dir.path_join("madara_village_28_big_meteor_blast.png"))
        await _wait_cine_time("_meteor", 4.12, 2.5)
        await _capture(dir.path_join("madara_village_29_meteor_aftermath.png"))
        await get_tree().create_timer(1.4).timeout
        states["meteor_ticks"] = int(battle.rules.get_snapshot().get("madara_meteor_ticks", 0))
        states["meteor_active_after"] = bool(battle._meteor_active)
        states["meteor_hero_cine_empty"] = battle._hero_cine._meteor.is_empty()
        states["meteor_hero_restored"] = bool(battle._hero_model.visible) if battle._hero_model != null else false
        var rh_hp:= -1.0
        for e in battle.rules.enemies:
            if int(e.get("id", -1)) == rh_id:
                rh_hp = float(e.get("hp", -1.0))
        states["meteor_rhino_hp"] = snappedf(rh_hp, 0.01)
        await _capture(dir.path_join("madara_village_30_meteor_end.png"))
    print("MADARA_DEMO " + JSON.stringify(states))
func _ui_pointer(btn:Control, pressed:bool) -> void:
    if btn == null or not is_instance_valid(btn):
        return
    var c:Vector2 = btn.get_global_rect().get_center()
    var ev:= InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = pressed
    ev.position = c
    ev.global_position = c
    ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
    get_viewport().push_input(ev, true)
func _ui_hold(btn:Control, sec:float) -> void:
    await get_tree().process_frame
    _ui_pointer(btn, true)
    await get_tree().create_timer(sec).timeout
    _ui_pointer(btn, false)
    await get_tree().process_frame
func _ui_tap(btn:Control, sec:float = 0.06) -> void:
    await _ui_hold(btn, sec)
func _wait_cine_time(key:String, target:float, max_sec:float = 3.0) -> bool:
    var t0:= Time.get_ticks_msec()
    while Time.get_ticks_msec() - t0 < int(max_sec * 1000.0):
        var hc = battle._hero_cine if battle != null else null
        if hc == null:
            return false
        var d = hc.get(key)
        if d == null or not(d is Dictionary) or(d as Dictionary).is_empty():
            return false
        if float((d as Dictionary).get("t", 0.0)) >= target:
            return true
        await get_tree().process_frame
    return false
func _auto_battle_wait(seconds:float) -> void:
    var t:= 0.0
    while t < seconds:
        await get_tree().process_frame
        t += get_process_delta_time()
        if battle != null and battle.rules != null and battle.rules.mode == "levelup":
            battle.rules.choose_upgrade(0)
func _run_shot() -> void:
    var out_path:= _normalize_path(str(args["shot"]))
    if not await _setup_loaded_world_for_capture():
        get_tree().quit(2)
        return
    var wait:= float(str(args.get("delay", "1.2")))
    await get_tree().create_timer(wait).timeout
    var ok:bool = await _capture(out_path)
    _capture_json(out_path, {"saved":ok, "pano":false})
    get_tree().quit()
func _write_json(path:String, data:Dictionary) -> void:
    var dir:= path.get_base_dir()
    if dir != "":
        DirAccess.make_dir_recursive_absolute(dir)
    var f:= FileAccess.open(path, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(data, " "))
        f.close()
func _roam_info(saved:bool, shot:String) -> Dictionary:
    var hinfo:Dictionary = explore_hero.get_debug_state() if explore_hero != null and is_instance_valid(explore_hero) else{}
    var zinfo:Dictionary = explore_map.get_status() if explore_map != null and is_instance_valid(explore_map) else{}
    var jump_btn = hud.get_jump_button() if hud != null else null
    var cam:={}
    if camera_rig != null and camera_rig.get_camera() != null:
        var fp:Vector3 = camera_rig.get_focus_point()
        var cp:Vector3 = camera_rig.get_camera().global_position
        cam ={
            "yaw":snappedf(camera_rig.yaw_deg, 0.01), "pitch":snappedf(camera_rig.pitch_deg, 0.01),
            "distance":snappedf(camera_rig.distance_target, 0.01),
            "focus":[snappedf(fp.x, 0.01), snappedf(fp.y, 0.01), snappedf(fp.z, 0.01)],
            "pos":[snappedf(cp.x, 0.01), snappedf(cp.y, 0.01), snappedf(cp.z, 0.01)],
        }
    return{
        "ok":saved, "shot":shot, "saved":saved,
        "state":state, "mode":mode, "explore_zone":explore_zone,
        "selected_hero":selected_hero,
        "hero_visual":hinfo,
        "zone":zinfo,
        "jump_button_visible":(jump_btn != null and jump_btn.is_visible_in_tree()),
        "jump_button_text":str(jump_btn.text) if jump_btn != null else "",
        "map_button_text":str(hud._map_button.text) if hud != null and hud._map_button != null else "",
        "player_pos":[snappedf(player.global_position.x, 0.01), snappedf(player.global_position.y, 0.01), snappedf(player.global_position.z, 0.01)] if player != null else[],
        "player_airborne":bool(player.get("_airborne")) if player != null else false,
        "player_speed":snappedf(Vector2(player.velocity.x, player.velocity.z).length(), 0.01) if player is CharacterBody3D else 0.0,
        "camera":cam,
        "terrain_loaded":terrain.loaded if terrain != null else false,
        "hud_visible":hud.hud_root != null and hud.hud_root.visible,
        "window":[get_window().size.x, get_window().size.y],
    }
func _rt_record(checks:Array, name_str:String, cond:bool, detail = null) -> bool:
    checks.append({"name":name_str, "pass":cond, "detail":detail})
    return cond
func _rt_wait_land(max_t:float = 1.8) -> Dictionary:
    var t:= 0.0
    var y0:float = player.global_position.y
    var peak:= y0
    var landed:= false
    while t < max_t:
        await get_tree().process_frame
        t += get_process_delta_time()
        peak = maxf(peak, player.global_position.y)
        if t > 0.12 and not bool(player.get("_airborne")):
            landed = true
            break
    return{"landed":landed, "peak":peak, "y0":y0, "t":t}
func _run_roam_test() -> void:
    var out_path:= _normalize_path(str(args["roam-test"]))
    var hero:= str(args.get("hero", "naruto"))
    if not EXPLORE_HERO_IDS.has(hero):
        hero = "naruto"
    var checks:Array =[]
    selected_hero = hero
    _pending_explore_map = "village"
    state = "menu"
    hud.show_menu()
    await get_tree().process_frame
    await get_tree().process_frame
    await _start_game("explore", hero)
    _rt_record(checks, "explore_started_in_village", state == "playing" and mode == "explore" and explore_zone == "village", {"state":state, "mode":mode, "zone":explore_zone})
    state = "capture"
    var hst:Dictionary = explore_hero.get_debug_state() if explore_hero != null and is_instance_valid(explore_hero) else{}
    _rt_record(checks, "hero_visual_loaded_3d", bool(hst.get("loaded", false)) and str(hst.get("fallback", "paper")) != "paper", {"source":hst.get("source_path", ""), "fallback":hst.get("fallback", ""), "has_anim":hst.get("has_anim", false), "height_m":hst.get("height_m", 0.0), "anim_names":hst.get("anim_names", [])})
    var paper = player.get("_visual")
    _rt_record(checks, "hero_is_not_paper_visual", player.external_visual != null and is_instance_valid(player.external_visual) and(paper == null or not(paper as Node3D).visible), {"external_visible":player.external_visual != null, "paper_hidden":paper == null or not(paper as Node3D).visible})
    var jb = hud.get_jump_button()
    _rt_record(checks, "explore_jump_button_visible_on_desktop", jb != null and jb.is_visible_in_tree(), {"text":str(jb.text) if jb != null else "", "mobile_ui":mobile_ui, "size":[jb.size.x, jb.size.y] if jb != null else[]})
    _automation = false
    state = "playing"
    player.set_input_enabled(true)
    await get_tree().process_frame
    var y_before:float = player.global_position.y
    hud.jump_requested.emit()
    await get_tree().process_frame
    var airborne_after_button:bool = bool(player.get("_airborne"))
    var jr:Dictionary = await _rt_wait_land(1.8)
    var jump_h:float = float(jr["peak"]) - y_before
    _rt_record(checks, "jump_button_triggers_player_jump", airborne_after_button and bool(jr["landed"]) and jump_h > 0.5, {"airborne_after_press":airborne_after_button, "landed":jr["landed"], "height_m":snappedf(jump_h, 0.01), "air_s":snappedf(float(jr["t"]), 0.01)})
    var gy_v:float = terrain.height_at_godot(player.global_position.x, player.global_position.z)
    _rt_record(checks, "jump_lands_on_village_terrain", bool(jr["landed"]) and absf(player.global_position.y - gy_v) < 0.06, {"player_y":snappedf(player.global_position.y, 0.01), "terrain_y":snappedf(gy_v, 0.01)})
    var space:= InputEventKey.new()
    space.keycode = KEY_SPACE
    space.physical_keycode = KEY_SPACE
    space.pressed = true
    _input(space)
    await get_tree().process_frame
    var airborne_after_space:bool = bool(player.get("_airborne"))
    await _rt_wait_land(1.8)
    _rt_record(checks, "keyboard_space_still_jumps", airborne_after_space, {"airborne":airborne_after_space})
    var yaw0:float = camera_rig.yaw_deg
    var pitch0:float = camera_rig.pitch_deg
    var mb:= InputEventMouseButton.new()
    mb.button_index = MOUSE_BUTTON_LEFT
    mb.pressed = true
    mb.device = 0
    _input(mb)
    var mm:= InputEventMouseMotion.new()
    mm.relative = Vector2(100, 40)
    mm.device = 0
    _input(mm)
    await get_tree().process_frame
    var yaw1:float = camera_rig.yaw_deg
    var pitch1:float = camera_rig.pitch_deg
    _rt_record(checks, "mouse_left_drag_rotates_yaw", absf((yaw1 - yaw0) -(-24.0)) < 0.2, {"yaw_before":snappedf(yaw0, 0.01), "yaw_after":snappedf(yaw1, 0.01)})
    _rt_record(checks, "mouse_left_drag_rotates_pitch", absf((pitch1 - pitch0) - 7.2) < 0.2, {"pitch_before":snappedf(pitch0, 0.01), "pitch_after":snappedf(pitch1, 0.01)})
    var mbr:= InputEventMouseButton.new()
    mbr.button_index = MOUSE_BUTTON_LEFT
    mbr.pressed = false
    mbr.device = 0
    _input(mbr)
    var mm2:= InputEventMouseMotion.new()
    mm2.relative = Vector2(80, 30)
    mm2.device = 0
    _input(mm2)
    await get_tree().process_frame
    _rt_record(checks, "mouse_motion_without_button_does_not_rotate", absf(camera_rig.yaw_deg - yaw1) < 0.01 and absf(camera_rig.pitch_deg - pitch1) < 0.01, {"yaw":snappedf(camera_rig.yaw_deg, 0.01), "pitch":snappedf(camera_rig.pitch_deg, 0.01)})
    var yawR:float = camera_rig.yaw_deg
    var mbr2:= InputEventMouseButton.new()
    mbr2.button_index = MOUSE_BUTTON_RIGHT
    mbr2.pressed = true
    mbr2.device = 0
    _input(mbr2)
    var mmR:= InputEventMouseMotion.new()
    mmR.relative = Vector2(-50, 0)
    mmR.device = 0
    _input(mmR)
    await get_tree().process_frame
    var mbr2u:= InputEventMouseButton.new()
    mbr2u.button_index = MOUSE_BUTTON_RIGHT
    mbr2u.pressed = false
    mbr2u.device = 0
    _input(mbr2u)
    _rt_record(checks, "mouse_right_drag_still_rotates_yaw", absf((camera_rig.yaw_deg - yawR) - 12.0) < 0.2, {"delta":snappedf(camera_rig.yaw_deg - yawR, 0.01)})
    var d0:float = camera_rig.distance_target
    var wu:= InputEventMouseButton.new()
    wu.button_index = MOUSE_BUTTON_WHEEL_UP
    wu.pressed = true
    wu.device = 0
    _input(wu)
    await get_tree().process_frame
    _rt_record(checks, "mouse_wheel_zooms_in", camera_rig.distance_target < d0 - 0.05, {"before":snappedf(d0, 0.01), "after":snappedf(camera_rig.distance_target, 0.01)})
    var yawT:float = camera_rig.yaw_deg
    var pitchT:float = camera_rig.pitch_deg
    var st:= InputEventScreenTouch.new()
    st.index = 0
    st.pressed = true
    st.position = Vector2(700, 400)
    _unhandled_input(st)
    var sd:= InputEventScreenDrag.new()
    sd.index = 0
    sd.position = Vector2(740, 430)
    sd.relative = Vector2(40, 30)
    _unhandled_input(sd)
    await get_tree().process_frame
    _rt_record(checks, "touch_drag_rotates_yaw", absf((camera_rig.yaw_deg - yawT) -(-7.6)) < 0.2, {"delta":snappedf(camera_rig.yaw_deg - yawT, 0.01)})
    _rt_record(checks, "touch_drag_rotates_pitch", absf((camera_rig.pitch_deg - pitchT) - 4.8) < 0.2, {"delta":snappedf(camera_rig.pitch_deg - pitchT, 0.01)})
    var stu:= InputEventScreenTouch.new()
    stu.index = 0
    stu.pressed = false
    stu.position = Vector2(740, 430)
    _unhandled_input(stu)
    var dP0:float = camera_rig.distance_target
    var tc0:= InputEventScreenTouch.new()
    tc0.index = 0
    tc0.pressed = true
    tc0.position = Vector2(600, 400)
    _unhandled_input(tc0)
    var tc1:= InputEventScreenTouch.new()
    tc1.index = 1
    tc1.pressed = true
    tc1.position = Vector2(800, 400)
    _unhandled_input(tc1)
    var sd1:= InputEventScreenDrag.new()
    sd1.index = 1
    sd1.position = Vector2(900, 400)
    sd1.relative = Vector2(100, 0)
    _unhandled_input(sd1)
    await get_tree().process_frame
    _rt_record(checks, "two_finger_pinch_zooms", camera_rig.distance_target < dP0 - 0.05, {"before":snappedf(dP0, 0.01), "after":snappedf(camera_rig.distance_target, 0.01)})
    for idx in[0, 1]:
        var tu:= InputEventScreenTouch.new()
        tu.index = idx
        tu.pressed = false
        tu.position = Vector2(900, 400)
        _unhandled_input(tu)
    _touch_cam.clear()
    camera_rig.reset_view()
    camera_rig.snap()
    var village_pos:Vector3 = player.global_position
    var village_yaw:float = camera_rig.yaw_deg
    state = "playing"
    hud.map_switch_requested.emit("hokage")
    await get_tree().process_frame
    _rt_record(checks, "hud_map_button_enters_hokage_rock", explore_zone == "hokage" and explore_map != null and explore_map.is_in_hokage(), {"zone":explore_zone, "map_button":str(hud._map_button.text), "objective":str(hud._objective_label.text)})
    var zst:Dictionary = explore_map.get_status() if explore_map != null else{}
    _rt_record(checks, "hokage_zone_assets_and_colliders_loaded", bool(zst.get("loaded", false)) and bool(zst.get("has_rock_collider", false)) and bool(zst.get("has_ground_collider", false)) and int(zst.get("tris", 0)) > 100000, {"tris":zst.get("tris", 0), "collision_tris":zst.get("collision_tris", 0), "glb_mb":snappedf(float(zst.get("glb_bytes", 0)) / 1048576.0, 0.01), "meshes":zst.get("meshes", 0), "height_range":zst.get("height_range", [])})
    _rt_record(checks, "player_spawned_in_hokage_zone", explore_zone == "hokage" and player.global_position.x > 1500.0 and player.terrain == explore_map.zone_terrain and camera_rig.terrain == explore_map.zone_terrain, {"pos":[snappedf(player.global_position.x, 0.01), snappedf(player.global_position.y, 0.01), snappedf(player.global_position.z, 0.01)]})
    var hk_gy:float = explore_map.zone_terrain.height_at_godot(player.global_position.x, player.global_position.z) if explore_map.zone_terrain != null else -999.0
    _rt_record(checks, "hokage_spawn_stands_on_heightfield", absf(player.global_position.y - hk_gy) < 0.06, {"player_y":snappedf(player.global_position.y, 0.01), "terrain_y":snappedf(hk_gy, 0.01)})
    var hk_cam:Camera3D = camera_rig.get_camera()
    _rt_record(checks, "hokage_camera_framed", camera_rig.get_current_distance() > 6.0 and hk_cam != null and hk_cam.global_position.y > explore_map.zone_terrain.height_at_godot(hk_cam.global_position.x, hk_cam.global_position.z) - 0.05, {"yaw":snappedf(camera_rig.yaw_deg, 0.01), "pitch":snappedf(camera_rig.pitch_deg, 0.01), "dist":snappedf(camera_rig.get_current_distance(), 0.01), "cam_y":snappedf(hk_cam.global_position.y, 0.01) if hk_cam != null else 0.0})
    _rt_record(checks, "hero_visual_survives_zone_switch", explore_hero != null and explore_hero.loaded and player.external_visual != null and is_instance_valid(player.external_visual), {"source":explore_hero.source_path if explore_hero != null else ""})
    var hk_y0:float = player.global_position.y
    hud.jump_requested.emit()
    await get_tree().process_frame
    var hk_air:bool = bool(player.get("_airborne"))
    var hkj:Dictionary = await _rt_wait_land(1.8)
    _rt_record(checks, "jump_works_in_hokage_zone", hk_air and bool(hkj["landed"]) and(float(hkj["peak"]) - hk_y0) > 0.5, {"airborne":hk_air, "landed":hkj["landed"], "height_m":snappedf(float(hkj["peak"]) - hk_y0, 0.01)})
    var hk_gy2:float = explore_map.zone_terrain.height_at_godot(player.global_position.x, player.global_position.z)
    _rt_record(checks, "hokage_jump_lands_on_zone_terrain", bool(hkj["landed"]) and absf(player.global_position.y - hk_gy2) < 0.06, {"player_y":snappedf(player.global_position.y, 0.01), "terrain_y":snappedf(hk_gy2, 0.01)})
    var hy0:float = camera_rig.yaw_deg
    var hp0:float = camera_rig.pitch_deg
    var hm:= InputEventMouseButton.new()
    hm.button_index = MOUSE_BUTTON_LEFT
    hm.pressed = true
    hm.device = 0
    _input(hm)
    var hmm:= InputEventMouseMotion.new()
    hmm.relative = Vector2(-160, 90)
    hmm.device = 0
    _input(hmm)
    await get_tree().process_frame
    var hmu:= InputEventMouseButton.new()
    hmu.button_index = MOUSE_BUTTON_LEFT
    hmu.pressed = false
    hmu.device = 0
    _input(hmu)
    _rt_record(checks, "hokage_free_camera_drag_changes_yaw_and_pitch", absf((camera_rig.yaw_deg - hy0) - 38.4) < 0.3 and absf((camera_rig.pitch_deg - hp0) - 16.2) < 0.3, {"yaw_delta":snappedf(camera_rig.yaw_deg - hy0, 0.01), "pitch_delta":snappedf(camera_rig.pitch_deg - hp0, 0.01)})
    await get_tree().create_timer(0.45).timeout
    var cam_now:Vector3 = camera_rig.get_camera().global_position
    _rt_record(checks, "hokage_camera_stays_above_terrain", cam_now.y >= explore_map.zone_terrain.height_at_godot(cam_now.x, cam_now.z) + 0.3, {"cam_pos":[snappedf(cam_now.x, 0.01), snappedf(cam_now.y, 0.01), snappedf(cam_now.z, 0.01)]})
    state = "capture"
    player.set_input_enabled(true)
    var p_start:Vector3 = player.global_position
    player.set_move_input(camera_rig.get_forward_ground(), true)
    await get_tree().create_timer(0.9).timeout
    var run_state:String = str(explore_hero.get_debug_state().get("state", "")) if explore_hero != null else ""
    var run_anim:String = str(explore_hero.get_debug_state().get("active_anim", "")) if explore_hero != null else ""
    var p_run:Vector3 = player.global_position
    var run_dist:float = Vector2(p_run.x - p_start.x, p_run.z - p_start.z).length()
    var run_gy:float = explore_map.zone_terrain.height_at_godot(p_run.x, p_run.z)
    player.set_move_input(camera_rig.get_forward_ground() * 0.52, false)
    await get_tree().create_timer(0.8).timeout
    var jog_state:String = str(explore_hero.get_debug_state().get("state", "")) if explore_hero != null else ""
    var jog_anim:String = str(explore_hero.get_debug_state().get("active_anim", "")) if explore_hero != null else ""
    player.set_move_input(camera_rig.get_forward_ground() * 0.22, false)
    await get_tree().create_timer(0.7).timeout
    var walk_state:String = str(explore_hero.get_debug_state().get("state", "")) if explore_hero != null else ""
    var walk_anim:String = str(explore_hero.get_debug_state().get("active_anim", "")) if explore_hero != null else ""
    player.set_move_input(Vector3.ZERO, false)
    await get_tree().create_timer(0.4).timeout
    var idle_state:String = str(explore_hero.get_debug_state().get("state", "")) if explore_hero != null else ""
    _rt_record(checks, "player_runs_in_hokage_zone", run_dist > 3.0 and absf(p_run.y - run_gy) < 0.3, {"run_dist_m":snappedf(run_dist, 0.01), "y_err":snappedf(absf(p_run.y - run_gy), 0.01)})
    _rt_record(checks, "hero_state_run_jog_walk_idle", run_state == "run" and jog_state == "jog" and walk_state == "walk" and idle_state == "idle", {"run":run_state, "jog":jog_state, "walk":walk_state, "idle":idle_state, "run_anim":run_anim, "jog_anim":jog_anim, "walk_anim":walk_anim, "has_anim":explore_hero.has_anim if explore_hero != null else false})
    player.request_jump()
    await get_tree().create_timer(0.22).timeout
    var jump_state:String = str(explore_hero.get_debug_state().get("state", "")) if explore_hero != null else ""
    await _rt_wait_land(1.8)
    _rt_record(checks, "hero_state_jump", jump_state == "jump", {"state":jump_state})
    state = "playing"
    hud.map_switch_requested.emit("village")
    await get_tree().process_frame
    _rt_record(checks, "hud_map_button_returns_to_village", explore_zone == "village" and not explore_map.is_in_hokage() and player.terrain == terrain and camera_rig.terrain == terrain, {"zone":explore_zone, "map_button":str(hud._map_button.text), "objective":str(hud._objective_label.text)})
    _rt_record(checks, "village_position_restored", player.global_position.distance_to(village_pos) < 0.5, {"before":[snappedf(village_pos.x, 0.01), snappedf(village_pos.y, 0.01), snappedf(village_pos.z, 0.01)], "after":[snappedf(player.global_position.x, 0.01), snappedf(player.global_position.y, 0.01), snappedf(player.global_position.z, 0.01)]})
    _rt_record(checks, "village_streaming_resumed", chunk_manager.is_processing() and(trees == null or trees.is_processing()), {"chunks_processing":chunk_manager.is_processing(), "trees_processing":trees.is_processing() if trees != null else false})
    _rt_record(checks, "village_camera_restored", absf(camera_rig.yaw_deg - village_yaw) < 0.5 and camera_rig.distance_target <= 28.01, {"yaw_before":snappedf(village_yaw, 0.01), "yaw_after":snappedf(camera_rig.yaw_deg, 0.01), "max_distance":camera_rig.max_distance})
    var good_map = explore_map
    var broken = ExploreMapScript.new()
    broken.name = "BrokenHokageMapTest"
    world_root.add_child(broken)
    broken.setup(player, camera_rig, chunk_manager, trees, terrain)
    broken.missing_reason = "simulated missing hokage assets"
    explore_map = broken
    var vpos_fb:Vector3 = player.global_position
    var fb_res:bool = _switch_explore_zone("hokage", true)
    _rt_record(checks, "missing_hokage_assets_fallback", (not fb_res) and explore_zone == "village" and player.global_position.distance_to(vpos_fb) < 0.5 and player.terrain == terrain and broken.missing_reason != "", {"entered":fb_res, "zone":explore_zone, "reason":broken.missing_reason})
    explore_map = good_map
    broken.queue_free()
    var prev_hero:String = selected_hero
    hud.hero_cycle_requested.emit()
    await get_tree().process_frame
    var h2:Dictionary = explore_hero.get_debug_state() if explore_hero != null else{}
    _rt_record(checks, "hud_hero_button_switches_3d_hero", selected_hero != prev_hero and str(h2.get("hero_id", "")) == selected_hero and bool(h2.get("loaded", false)), {"from":prev_hero, "to":selected_hero, "source":h2.get("source_path", ""), "has_anim":h2.get("has_anim", false), "fallback":h2.get("fallback", "")})
    state = "capture"
    var passed:= 0
    for c in checks:
        if bool(c.get("pass", false)):
            passed += 1
    var summary:={
        "passed":passed, "failed":checks.size() - passed, "total":checks.size(),
        "hero":selected_hero,
        "hero_visual":explore_hero.get_debug_state() if explore_hero != null else{},
        "zone_status":explore_map.get_status() if explore_map != null and is_instance_valid(explore_map) else{},
        "checks":checks,
        "window":[get_window().size.x, get_window().size.y],
        "mobile_ui":mobile_ui,
    }
    _write_json(out_path, summary)
    for c in checks:
        print("ROAM_TEST %s %s %s" %["PASS" if bool(c["pass"]) else "FAIL", str(c["name"]), JSON.stringify(c.get("detail"))])
    print("ROAM_TEST_RESULT " + JSON.stringify({"passed":passed, "failed":checks.size() - passed, "total":checks.size(), "report":out_path}))
    get_tree().quit(0 if passed == checks.size() else 2)
func _run_roam_shot() -> void:
    var out_path:= _normalize_path(str(args["roam-shot"]))
    var want_map:= str(args.get("roam-map", "village"))
    var hero:= str(args.get("hero", selected_hero))
    if not EXPLORE_HERO_IDS.has(hero):
        hero = "naruto"
    selected_hero = hero
    _pending_explore_map = "hokage" if want_map == "hokage" else "village"
    state = "menu"
    hud.show_menu()
    await get_tree().process_frame
    await get_tree().process_frame
    await _start_game("explore", hero)
    if state != "playing":
        print("ROAM_RESULT " + JSON.stringify({"ok":false, "state":state}))
        get_tree().quit(2)
        return
    state = "capture"
    hud.clear_toast()
    if args.has("no-hud"):
        hud.hide_hud()
    else:
        hud.show_hud()
    if camera_rig != null:
        if args.has("yaw"):
            camera_rig.set_yaw_degrees(float(str(args["yaw"])))
        if args.has("pitch"):
            camera_rig.set_pitch_degrees(float(str(args["pitch"])))
        if args.has("zoom"):
            camera_rig.set_distance(float(str(args["zoom"])))
        camera_rig.snap()
    player.set_input_enabled(true)
    if args.has("at"):
        var parts:= str(args["at"]).split(", ")
        if parts.size() >= 2:
            var ax:= float(parts[0])
            var az:= float(parts[1])
            if explore_zone == "hokage" and explore_map != null:
                ax += explore_map.offset.x
                az += explore_map.offset.z
            player.teleport_blender(ax, - az, player.current_yaw)
            if camera_rig != null:
                camera_rig.snap()
    var anim:= str(args.get("roam-anim", "idle"))
    var delay:= float(str(args.get("delay", "1.0")))
    await get_tree().create_timer(maxf(0.15, delay)).timeout
    if anim == "run":
        player.set_move_input(camera_rig.get_forward_ground(), true)
        await get_tree().create_timer(float(str(args.get("anim-time", "0.9")))).timeout
    elif anim == "jog":
        player.set_move_input(camera_rig.get_forward_ground() * 0.52, false)
        await get_tree().create_timer(float(str(args.get("anim-time", "0.9")))).timeout
    elif anim == "walk":
        player.set_move_input(camera_rig.get_forward_ground() * 0.22, false)
        await get_tree().create_timer(float(str(args.get("anim-time", "0.9")))).timeout
    elif anim == "jump":
        player.request_jump()
        await get_tree().create_timer(float(str(args.get("anim-time", "0.30")))).timeout
    elif anim == "attack" or anim == "cast" or anim == "ult":
        if explore_hero != null:
            explore_hero.trigger_action(anim)
        await get_tree().create_timer(float(str(args.get("anim-time", "0.22")))).timeout
    else:
        await get_tree().create_timer(0.25).timeout
    await get_tree().process_frame
    await get_tree().process_frame
    var ok:bool = await _capture(out_path)
    if anim == "run" or anim == "jog" or anim == "walk":
        player.set_move_input(Vector3.ZERO, false)
    var info:= _roam_info(ok, out_path)
    print("ROAM_RESULT " + JSON.stringify(info))
    var report_path:= str(args.get("roam-report", ""))
    if report_path != "":
        _write_json(_normalize_path(report_path), info)
    if args.has("roam-shot2"):
        var target2:= "hokage" if explore_zone == "village" else "village"
        if _switch_explore_zone(target2, true):
            hud.clear_toast()
            player.set_input_enabled(true)
            await get_tree().create_timer(0.7).timeout
            var p2:= _normalize_path(str(args["roam-shot2"]))
            var ok2:bool = await _capture(p2)
            print("ROAM_SHOT2_RESULT " + JSON.stringify(_roam_info(ok2, p2)))
    get_tree().quit(0 if ok else 2)
func _run_flow() -> void:
    state = "menu"
    hud.show_menu()
    await get_tree().process_frame
    await get_tree().process_frame
    await _start_game()
    if state != "playing":
        print("FLOW_RESULT " + JSON.stringify({"ok":false, "state":state}))
        get_tree().quit(2)
        return
    await get_tree().create_timer(float(str(args.get("delay", "1.8")))).timeout
    hud.hide_loading()
    hud.set_hud_visible(true)
    _refresh_landmark_hud(true)
    _update_stats(0.0)
    if args.has("no-toast"):
        hud.clear_toast()
    elif args.has("toast"):
        hud.clear_toast()
        hud.show_toast(str(args["toast"]), 30.0)
    var out_path:= _normalize_path(str(args["flow-shot"]))
    var ok:bool = await _capture(out_path)
    var info:Dictionary ={
        "ok":true, "state":state, "saved":ok,
        "quality":KonohaConfig.label(str(settings.get("quality", "balanced"))),
        "scene_tris":chunk_manager.get_active_triangles() if chunk_manager != null else 0,
        "active_cells":chunk_manager.get_active_cell_count() if chunk_manager != null else 0,
        "hud_visible":hud.hud_root.visible,
        "mobile_ui":mobile_ui,
        "window":[get_window().size.x, get_window().size.y],
    }
    print("FLOW_RESULT " + JSON.stringify(info))
    var f:= FileAccess.open(out_path.get_base_dir().path_join("flow_result.json"), FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(info, " "))
        f.close()
    get_tree().quit()
func _normalize_path(p:String) -> String:
    return p.replace("\\", "/")
func _run_bench() -> void:
    var out_path:= _normalize_path(str(args["bench"]))
    _bench_out_path = out_path
    if not await _setup_loaded_world_for_capture():
        get_tree().quit(2)
        return
    hud.hide_all_gameplay_ui()
    DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
    Engine.max_fps = 0
    _bench_speed = float(str(args.get("bench_speed", "14.0")))
    _bench_max_seconds = float(str(args.get("bench_max_seconds", "0.0")))
    var route:Array = game_config.get("stream_route_blender", [])
    if route.is_empty():
        route = game_config.get("bench_route_blender", [])
    if route.is_empty():
        push_error("No stream_route_blender in game.json")
        get_tree().quit(3)
        return
    _bench_points.clear()
    _bench_cum.clear()
    _bench_total = 0.0
    var prev:= Vector2.ZERO
    for i in route.size():
        var item = route[i]
        var bx:= 0.0
        var by:= 0.0
        if item is Array and item.size() >= 2:
            bx = float(item[0]);by = float(item[1])
        elif item is Dictionary:
            bx = float(item.get("x", 0.0));by = float(item.get("y", 0.0))
        var pt:= Vector2(bx, - by)
        _bench_points.append(pt)
        if i > 0:
            _bench_total += prev.distance_to(pt)
        _bench_cum.append(_bench_total)
        prev = pt
    _bench_travelled = 0.0
    _bench_elapsed = 0.0
    _bench_last_usec = 0
    _bench_frames.clear();_bench_tris.clear();_bench_chunk_tris.clear();_bench_drawn.clear();_bench_calls.clear()
    _bench_lod0.clear();_bench_lod1.clear();_bench_lod2.clear();_bench_pending.clear()
    _bench_started = false
    _bench_done = false
    state = "bench"
    _set_bench_position(0.0)
    camera_rig.snap()
    for i in 6:
        await get_tree().process_frame
    _tick_bench_begin()
    await get_tree().process_frame
func _tick_bench_begin() -> void:
    if _bench_done:
        return
    _bench_started = true
    _bench_last_usec = 0
func _bench_point_at(dist:float) -> Vector2:
    if _bench_points.is_empty():
        return Vector2.ZERO
    if dist <= 0.0:
        return _bench_points[0]
    if dist >= _bench_total:
        return _bench_points[_bench_points.size() - 1]
    for i in range(1, _bench_cum.size()):
        if _bench_cum[i] >= dist:
            var seg:= _bench_cum[i] - _bench_cum[i - 1]
            var t:= 0.0 if seg <= 0.0 else(dist - _bench_cum[i - 1]) / seg
            return(_bench_points[i - 1] as Vector2).lerp(_bench_points[i] as Vector2, t)
    return _bench_points[_bench_points.size() - 1]
func _set_bench_position(dist:float) -> void:
    if player == null or _bench_points.is_empty():
        return
    var p:= _bench_point_at(dist)
    var gy:= terrain.height_at_godot(p.x, p.y) if terrain != null else -20.0
    player.global_position = Vector3(p.x, gy, p.y)
    player.velocity = Vector3.ZERO
    player.current_yaw = player.yaw_target
    var ahead:= _bench_point_at(minf(_bench_total, dist + 1.5))
    var dir:= ahead - p
    if dir.length() > 0.01:
        var yaw:= rad_to_deg(atan2(- dir.x, - dir.y))
        if camera_rig != null:
            camera_rig.set_yaw_degrees(yaw)
            camera_rig.yaw_deg = yaw
        player.yaw_target = yaw
        player.current_yaw = yaw
        if player._visual != null:
            player._visual.rotation.y = deg_to_rad(yaw)
func _tick_bench(delta:float) -> void:
    if _bench_done or not _bench_started:
        return
    var now:= Time.get_ticks_usec()
    if _bench_last_usec == 0:
        _bench_last_usec = now
        return
    var frame_ms:= float(now - _bench_last_usec) / 1000.0
    _bench_last_usec = now
    _bench_elapsed += delta
    _bench_travelled += _bench_speed * delta
    if _bench_travelled > _bench_total:
        _bench_travelled = _bench_total
    _set_bench_position(_bench_travelled)
    var cs:Dictionary = chunk_manager.get_stats()
    _bench_frames.append(frame_ms)
    _bench_tris.append(float(cs.get("active_tris", 0)))
    _bench_chunk_tris.append(float(cs.get("chunk_tris", 0)))
    _bench_lod0.append(float(cs.get("lod0", 0)))
    _bench_lod1.append(float(cs.get("lod1", 0)))
    _bench_lod2.append(float(cs.get("lod2", 0)))
    _bench_pending.append(float(cs.get("pending", 0)))
    _bench_drawn.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
    _bench_calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
    if _bench_travelled >= _bench_total - 0.05 or(_bench_max_seconds > 0.0 and _bench_elapsed >= _bench_max_seconds):
        _bench_done = true
        _finish_bench()
func _finish_bench() -> void:
    if _bench_frames.is_empty():
        _bench_done = true
        return
    var n:= _bench_frames.size()
    var sorted_frames:Array = _bench_frames.duplicate()
    sorted_frames.sort()
    var sum_frames:= 0.0
    var over25:= 0
    var over34:= 0
    var over50:= 0
    for f in _bench_frames:
        sum_frames += f
        if f > 25.0:over25 += 1
        if f > 34.0:over34 += 1
        if f > 50.0:over50 += 1
    var avg_ms:= sum_frames / float(n)
    var p95:float = float(sorted_frames[clampi(int(ceil(float(n) * 0.95)) - 1, 0, n - 1)])
    var p99:float = float(sorted_frames[clampi(int(ceil(float(n) * 0.99)) - 1, 0, n - 1)])
    var max_ms:float = float(sorted_frames[n - 1])
    var result:={
        "quality":str(settings.get("quality", "balanced")),
        "quality_label":KonohaConfig.label(str(settings.get("quality", "balanced"))),
        "render_scale":_effective_scale,
        "visible_radius":chunk_manager.get_visible_radius(),
        "frames":n,
        "wall_seconds":_bench_elapsed,
        "route_distance_m":_bench_total,
        "travelled_m":_bench_travelled,
        "speed_mps":_bench_speed,
        "avg_frame_ms":avg_ms,
        "avg_fps":1000.0 / maxf(avg_ms, 0.001),
        "p95_frame_ms":p95,
        "p99_frame_ms":p99,
        "max_frame_ms":max_ms,
        "frames_over_25ms":over25,
        "frames_over_34ms":over34,
        "frames_over_50ms":over50,
        "avg_tris":_mean(_bench_tris),
        "max_tris":_max(_bench_tris),
        "avg_chunk_tris":_mean(_bench_chunk_tris),
        "max_chunk_tris":_max(_bench_chunk_tris),
        "avg_drawn_primitives":_mean(_bench_drawn),
        "max_drawn_primitives":_max(_bench_drawn),
        "avg_draw_calls":_mean(_bench_calls),
        "max_draw_calls":_max(_bench_calls),
        "avg_lod0":_mean(_bench_lod0),
        "max_lod0":_max(_bench_lod0),
        "avg_lod1":_mean(_bench_lod1),
        "max_lod1":_max(_bench_lod1),
        "avg_lod2":_mean(_bench_lod2),
        "max_lod2":_max(_bench_lod2),
        "max_pending":_max(_bench_pending),
        "base_tris":base_tris + terrain_tris,
        "terrain_tris":terrain_tris,
        "structures_base_tris":base_tris,
        "chunks_instantiated_total":chunk_manager.total_chunks_instantiated,
        "chunks_removed_total":chunk_manager.total_chunks_removed,
        "resource_requests_total":chunk_manager.total_requests_started,
        "collisions_built":chunk_manager.total_collisions_built,
        "collision_tris":chunk_manager.total_collision_tris,
        "hud_visible":false,
        "desktop_resolution":[get_window().size.x, get_window().size.y],
        "engine":str(Engine.get_version_info().get("string", "")),
        "os":OS.get_name(),
        "processor":OS.get_processor_name(),
        "gpu":RenderingServer.get_video_adapter_name(),
        "gpu_vendor":RenderingServer.get_video_adapter_vendor(),
        "timestamp":Time.get_datetime_string_from_system(),
    }
    var dir:= _bench_out_path.get_base_dir()
    if dir != "":
        DirAccess.make_dir_recursive_absolute(dir)
    var f:= FileAccess.open(_bench_out_path, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(result, " "))
        f.close()
    print("BENCH_RESULT " + JSON.stringify(result))
    state = "capture"
    get_tree().quit()
func _mean(arr:Array) -> float:
    if arr.is_empty():return 0.0
    var s:= 0.0
    for v in arr:s += float(v)
    return s / float(arr.size())
func _max(arr:Array) -> float:
    var m:= 0.0
    for v in arr:
        m = maxf(m, float(v))
    return m
func _run_vista() -> void:
    if not await _setup_loaded_world_for_capture():
        get_tree().quit(2)
        return
    state = "vista"
    hud.hide_all_gameplay_ui()
    if chunk_manager != null:
        chunk_manager.visible = false
        chunk_manager.set_process(false)
    if camera_rig != null:
        camera_rig.visible = false
        camera_rig.set_process(false)
    if player != null:
        player.visible = false
        player.set_physics_process(false)
    if trees != null:
        trees.visible = false
    environment.fog_depth_begin = 350.0
    environment.fog_depth_end = 1400.0
    environment.fog_light_energy = 0.62
    environment.fog_density = 1.0
    if sun != null:
        sun.directional_shadow_max_distance = 280.0
        sun.shadow_opacity = 0.72
    RenderingServer.directional_shadow_atlas_set_size(4096, false)
    var vp:= get_viewport()
    vp.msaa_3d = 0 if mobile_ui else 2
    _vista_root = Node3D.new()
    _vista_root.name = "VistaChunks"
    world_root.add_child(_vista_root)
    var lod_mode:= int(str(args.get("vista-lod", "0")))
    var loaded:= 0
    var failed:= 0
    var tris:= 0
    var core_only:= args.has("vista-core")
    for entry in manifest.get("chunks", []):
        if core_only:
            var ccx:= int(entry.get("cx", 0))
            var ccy:= int(entry.get("cy", 0))
            if ccx < -6 or ccx > 6 or ccy < -11 or ccy > -1:
                continue
        var path:= str(entry.get("file", ""))
        if lod_mode >= 1 and str(entry.get("lod1_file", "")) != "":
            path = str(entry["lod1_file"])
        if lod_mode >= 2 and str(entry.get("lod2_file", "")) != "":
            path = str(entry["lod2_file"])
        if path == "" or not ResourceLoader.exists(path):
            failed += 1
            continue
        var res = ResourceLoader.load(path, "PackedScene")
        if not(res is PackedScene):
            failed += 1
            continue
        var node:Node =(res as PackedScene).instantiate()
        if float(manifest.get("cell_size", 48.0)) < 30.0:
            node.position = Vector3.ZERO
        else:
            var cg = entry.get("center_godot", [0.0, 0.0, 0.0])
            node.position = Vector3(float(cg[0]), 0.0, float(cg[2]))
        for mi in _collect_meshes(node):
            mi.material_override = detail_material
            mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
            mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        _vista_root.add_child(node)
        loaded += 1
        if lod_mode == 0:
            tris += int(entry.get("tris", 0))
        elif lod_mode == 1:
            tris += int(entry.get("lod1_tris", entry.get("tris", 0)))
        else:
            tris += int(entry.get("lod2_tris", entry.get("tris", 0)))
        if loaded % 40 == 0:
            await get_tree().process_frame
    if args.has("vista-hokage"):
        var hk_root:= Node3D.new()
        hk_root.name = "VistaHokage"
        if args.has("vista-hokage-at"):
            var hp:= str(args["vista-hokage-at"]).split(", ")
            if hp.size() >= 3:
                hk_root.position = Vector3(float(hp[0]), float(hp[1]), float(hp[2]))
        _vista_root.add_child(hk_root)
        var vc_mat:= StandardMaterial3D.new()
        vc_mat.vertex_color_use_as_albedo = true
        vc_mat.vertex_color_is_srgb = false
        vc_mat.albedo_color = Color(1, 1, 1, 1)
        vc_mat.roughness = 0.94
        vc_mat.metallic = 0.0
        vc_mat.metallic_specular = 0.18
        vc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
        vc_mat.cull_mode = BaseMaterial3D.CULL_BACK
        var hk_tris:= 0
        for gpath in["res://assets/maps/hokage_rock/hokage_rock.glb", "res://assets/maps/hokage_rock/hokage_faces.glb"]:
            if not ResourceLoader.exists(gpath):
                continue
            var hres = load(gpath)
            if not(hres is PackedScene):
                continue
            var hnode:=(hres as PackedScene).instantiate() as Node3D
            if hnode == null:
                continue
            hnode.name = gpath.get_file().get_basename()
            hk_root.add_child(hnode)
            for hmi_raw in _collect_meshes(hnode):
                var hmi:= hmi_raw as MeshInstance3D
                if hmi == null or hmi.mesh == null:
                    continue
                if gpath.ends_with("hokage_rock.glb"):
                    var is_crop_chunk:= false
                    var anc:Node = hmi
                    while anc != null and anc != hnode:
                        if anc.name.to_lower().begins_with("chunk_"):
                            is_crop_chunk = true
                            break
                        anc = anc.get_parent()
                    if is_crop_chunk:
                        hmi.visible = false
                        continue
                hmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
                hmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
                hmi.extra_cull_margin = 8.0
                var hc:= false
                for hs in hmi.mesh.get_surface_count():
                    var harr:Array = hmi.mesh.surface_get_arrays(hs)
                    if harr.size() > Mesh.ARRAY_COLOR and harr[Mesh.ARRAY_COLOR] != null:
                        hc = true
                    if harr.size() > Mesh.ARRAY_INDEX and harr[Mesh.ARRAY_INDEX] != null:
                        hk_tris +=(harr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
                if hc:
                    hmi.material_override = vc_mat
                else:
                    for hs2 in hmi.mesh.get_surface_count():
                        var hm = hmi.mesh.surface_get_material(hs2)
                        if hm is BaseMaterial3D:
                            var hd:=(hm as BaseMaterial3D).duplicate() as BaseMaterial3D
                            hd.roughness = 0.92
                            hd.metallic = 0.0
                            hmi.set_surface_override_material(hs2, hd)
        print("VISTA_HOKAGE " + JSON.stringify({"tris":hk_tris, "root":hk_root.position}))
    _vista_cam = Camera3D.new()
    _vista_cam.name = "VistaCamera"
    _vista_cam.fov = float(str(args.get("vista-fov", "42.0")))
    _vista_cam.near = 0.5
    _vista_cam.far = 1200.0
    var cam_pos:= Vector3(10.0, 125.0, 560.0)
    var look_at:= Vector3(10.0, -15.0, 110.0)
    if args.has("vista-at"):
        var p:= str(args["vista-at"]).split(", ")
        if p.size() >= 3:
            cam_pos = Vector3(float(p[0]), float(p[1]), float(p[2]))
    if args.has("vista-look"):
        var l:= str(args["vista-look"]).split(", ")
        if l.size() >= 3:
            look_at = Vector3(float(l[0]), float(l[1]), float(l[2]))
    _vista_cam.position = cam_pos
    add_child(_vista_cam)
    _vista_cam.look_at(look_at, Vector3.UP)
    _vista_cam.current = true
    await get_tree().create_timer(float(str(args.get("delay", "1.8")))).timeout
    var out_path:= _normalize_path(str(args["vista-shot"]))
    var ok:bool = await _capture(out_path)
    print("VISTA_RESULT " + JSON.stringify({"shot":out_path, "saved":ok, "chunks":loaded, "failed":failed, "tris":tris, "window":[get_window().size.x, get_window().size.y], "camera":[cam_pos.x, cam_pos.y, cam_pos.z], "look_at":[look_at.x, look_at.y, look_at.z]}))
    get_tree().quit()
func _run_walk_test() -> void:
    var out_path:= _normalize_path(str(args["walk-test"]))
    if not await _setup_loaded_world_for_capture():
        get_tree().quit(2)
        return
    hud.hide_all_gameplay_ui()
    state = "walk"
    _walk_test_seconds = float(str(args.get("walk_seconds", "24.0")))
    var route:Array = game_config.get("walk_route_blender", game_config.get("stream_route_blender", []))
    _walk_pts.clear()
    for item in route:
        if item is Array and item.size() >= 2:
            _walk_pts.append(Vector2(float(item[0]), - float(item[1])))
    if _walk_pts.is_empty():
        _walk_pts =[Vector2(10.0, 75.0), Vector2(10.0, 130.0)]
    _walk_waypoint = 1
    _walk_elapsed = 0.0
    _walk_done = false
    _walk_last_usec = 0
    _walk_last_progress_usec = 0
    _walk_stuck_time = 0.0
    _walk_total_moved = 0.0
    _walk_step_max = 0.0
    _walk_samples.clear()
    _walk_last_pos = player.global_position
    player.set_input_enabled(true)
    if player != null:
        player._last_pos = player.global_position
        player.max_vertical_step = 0.0
        player.total_distance = 0.0
    await get_tree().process_frame
func _run_jump_test() -> void:
    var out_path:= _normalize_path(str(args["jump-test"]))
    if not await _setup_loaded_world_for_capture():
        get_tree().quit(2)
        return
    hud.hide_all_gameplay_ui()
    state = "capture"
    player.set_input_enabled(true)
    await get_tree().create_timer(0.5).timeout
    var y0:float = player.global_position.y
    var peak:= y0
    var landed:= false
    var land_surface:= ""
    player.request_jump()
    var t:= 0.0
    var air_time:= 0.0
    while t < 1.8:
        await get_tree().process_frame
        var dt:= get_process_delta_time()
        t += dt
        air_time += dt
        peak = maxf(peak, player.global_position.y)
        if not player._airborne and t > 0.12:
            landed = true
            land_surface = terrain.surface_at_godot(player.global_position.x, player.global_position.z)
            break
    var result:={
        "jump_height_m":peak - y0,
        "airborne_s":air_time,
        "landed":landed,
        "land_surface":land_surface,
        "start_y":y0,
        "end_y":player.global_position.y,
        "ground_height_m":terrain.height_at_godot(player.global_position.x, player.global_position.z),
        "player_vertical_error_m":absf(player.global_position.y - terrain.height_at_godot(player.global_position.x, player.global_position.z)) if landed else -1.0,
    }
    var dir:= out_path.get_base_dir()
    if dir != "":
        DirAccess.make_dir_recursive_absolute(dir)
    var f:= FileAccess.open(out_path, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(result, " "))
        f.close()
    print("JUMP_RESULT " + JSON.stringify(result))
    get_tree().quit()
func _tick_walk(delta:float) -> void:
    if _walk_done or player == null or camera_rig == null or terrain == null:
        return
    _walk_elapsed += delta
    if _walk_elapsed >= _walk_test_seconds:
        _finish_walk(out_path_from_args(), "timeout")
        return
    var pos:= Vector2(player.global_position.x, player.global_position.z)
    if _walk_waypoint >= _walk_pts.size():
        _finish_walk(out_path_from_args(), "route_complete")
        return
    var target:Vector2 = _walk_pts[_walk_waypoint]
    var to:= target - pos
    if to.length() < 3.0:
        _walk_waypoint += 1
        return
    var dir2:= to.normalized()
    var world_dir:= Vector3(dir2.x, 0.0, dir2.y)
    var yaw:= rad_to_deg(atan2(- world_dir.x, - world_dir.z))
    camera_rig.set_yaw_degrees(yaw)
    player.set_move_input(world_dir, true)
    var moved:= Vector2(player.global_position.x - _walk_last_pos.x, player.global_position.z - _walk_last_pos.z).length()
    _walk_total_moved += moved
    _walk_last_pos = player.global_position
    var now:= Time.get_ticks_usec()
    if _walk_last_usec > 0:
        var ms:= float(now - _walk_last_usec) / 1000.0
        if ms > _walk_step_max:
            _walk_step_max = ms
    _walk_last_usec = now
    if moved < 0.01:
        _walk_stuck_time += delta
        if _walk_stuck_time > 2.5:
            _finish_walk(out_path_from_args(), "blocked_near_%d_%d" %[int(pos.x), int(pos.y)])
    else:
        _walk_stuck_time = 0.0
func out_path_from_args() -> String:
    return _normalize_path(str(args.get("walk-test", "")))
func _finish_walk(out_path:String, reason:String) -> void:
    if _walk_done:
        return
    _walk_done = true
    if player != null:
        player.set_move_input(Vector3.ZERO, false)
    var result:={
        "reason":reason,
        "elapsed_s":_walk_elapsed,
        "waypoint_reached":_walk_waypoint,
        "waypoints":_walk_pts.size(),
        "total_moved_m":_walk_total_moved,
        "max_frame_ms":_walk_step_max,
        "max_vertical_step_m":player.max_vertical_step if player != null else 0.0,
        "total_player_distance":player.total_distance if player != null else 0.0,
        "end_position_blender":[player.global_position.x, - player.global_position.z] if player != null else[],
        "end_y":player.global_position.y if player != null else 0.0,
        "collision_count":chunk_manager.total_collisions_built if chunk_manager != null else 0,
        "collision_tris":chunk_manager.total_collision_tris if chunk_manager != null else 0,
    }
    var dir:= out_path.get_base_dir()
    if dir != "":
        DirAccess.make_dir_recursive_absolute(dir)
    var f:= FileAccess.open(out_path, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(result, " "))
        f.close()
    print("WALK_RESULT " + JSON.stringify(result))
    state = "capture"
    get_tree().quit()
