extends Node3D
const CameraRigScript = preload("res://scripts/camera_rig.gd")
const PlayerScript = preload("res://scripts/player.gd")
const ChunkManagerScript = preload("res://scripts/chunk_manager.gd")
const TerrainScript = preload("res://scripts/terrain.gd")
const HUDScript = preload("res://scripts/hud.gd")
const StartScreenScript = preload("res://scripts/start_screen.gd")
const SettingsPanelScript = preload("res://scripts/settings_panel.gd")
const AudioDirectorScript = preload("res://scripts/audio_director.gd")
const QUALITY_NAMES:=["省电", "均衡", "高"]
const QUALITY_SCALES:=[0.6, 0.8, 1.0]
const JOY_RADIUS:= 86.0
const MOUSE_SENS:= 0.0052
const TOUCH_SENS:= 0.0065
var manifest:Dictionary ={}
var config:Dictionary ={}
var terrain
var player
var camera_rig
var chunk_manager
var hud
var start_screen
var settings_panel
var audio_director
var paper_mat:ShaderMaterial
var landmarks:Array =[]
var discovered:Dictionary ={}
var discovered_count:= 0
var bounds_min_b:= Vector2(-258.0, -486.0)
var bounds_max_b:= Vector2(288.0, 14.0)
var quality_index:= 1
var startup_done:= false
var _args:Dictionary ={}
var joy_touch:= -1
var joy_base:= Vector2.ZERO
var joy_vec:= Vector2.ZERO
var cam_touches:Dictionary ={}
var pinch_start_dist:= 0.0
var pinch_start_zoom:= 9.0
var mouse_buttons_down:Dictionary ={}
var capture_mode:= false
var capture_shot:= ""
var capture_delay:= 2.0
var capture_at = null
var capture_yaw:= 0.0
var capture_zoom:= 0.0
var capture_face:= 0.0
var verbose:= false
var _stats_timer:= 0.0
var _verbose_timer:= 0.0
var _load_seconds:= 0.0
var _bench_active:= false
var use_mouse_camera:= true
var automation_input_guard:= false
var effective_render_scale:= 0.8
var target_render_scale:= 0.8
var fps_limit:= 60
var _display_rate_pending:= false
var _display_rate_target:= 60
var _display_rate_retry:= 0.0
var _display_rate_attempts:= 0
var game_started:= false
var _ui_modal_open:= false
var _cli_max_fps_present:= false
var _resolution_locked:= false
var _adaptive_enabled:= true
var _adaptive_grace:= 4.0
var _adaptive_timer:= 0.0
var _adaptive_frames:= 0
var _adaptive_slow_windows:= 0
var _adaptive_fast_windows:= 0
func _ready() -> void:
    use_mouse_camera = not OS.has_feature("mobile")
    _args = _parse_args()
    capture_mode = _args.has("shot")
    capture_shot = str(_args.get("shot", ""))
    capture_delay = float(_args.get("delay", "2.0"))
    if _args.has("at"):
        var parts:= str(_args["at"]).split(", ")
        if parts.size() >= 2:
            capture_at = Vector2(float(parts[0]), float(parts[1]))
    capture_yaw = float(_args.get("yaw", "0"))
    capture_zoom = float(_args.get("zoom", "0"))
    capture_face = float(_args.get("face", "nan"))
    verbose = _args.has("verbose")
    automation_input_guard = capture_mode or _args.has("bench")
    _adaptive_enabled = not automation_input_guard
    _cli_max_fps_present = false
    for raw_arg in OS.get_cmdline_args():
        var sarg:= str(raw_arg)
        if sarg == "--max-fps" or sarg.begins_with("--max-fps="):
            _cli_max_fps_present = true
            break
    _show_hud_early()
    await get_tree().process_frame
    await get_tree().process_frame
    var load_t0:= Time.get_ticks_msec()
    _load_assets_and_world()
    _load_seconds =(Time.get_ticks_msec() - load_t0) / 1000.0
    startup_done = true
    if start_screen != null:
        start_screen.set_world_ready(true)
    if automation_input_guard or _args.has("autostart"):
        start_game(true)
    elif audio_director != null:
        audio_director.start_music()
    if verbose:
        print("KONOHA_READY load_seconds=%.2f chunks=%d active_tris=%d" %[_load_seconds, chunk_manager.get_active_cell_count(), chunk_manager.get_active_triangles()])
    if capture_mode:
        _run_capture()
    elif _args.has("bench"):
        _run_stream_benchmark()
func _parse_args() -> Dictionary:
    var d:={}
    for raw in OS.get_cmdline_user_args():
        var s:= str(raw)
        if not s.begins_with("--"):
            continue
        var body:= s.substr(2)
        var eq:= body.find("=")
        if eq >= 0:
            d[body.substr(0, eq)] = body.substr(eq + 1)
        else:
            d[body] = "1"
    return d
func _load_json(path:String) -> Variant:
    if not FileAccess.file_exists(path):
        push_error("缺少 JSON:" + path)
        return null
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    return parsed
func _show_hud_early() -> void:
    hud = HUDScript.new()
    add_child(hud)
    hud.show_loading("正在载入木叶村…", "正在装配街区与高度场，首次进入需要几秒")
    hud.quality_changed.connect(_on_quality_changed)
    hud.reset_camera_requested.connect(_on_reset_camera_requested)
    hud.jump_requested.connect(_on_jump_requested)
    hud.settings_requested.connect(_open_settings)
    if automation_input_guard:
        hud.block_buttons(true)
        use_mouse_camera = false
    hud.visible = automation_input_guard
    _setup_environment()
    start_screen = StartScreenScript.new()
    start_screen.name = "StartScreen"
    add_child(start_screen)
    start_screen.start_requested.connect(_on_start_requested)
    start_screen.settings_requested.connect(_open_settings)
    start_screen.set_world_ready(false)
    settings_panel = SettingsPanelScript.new()
    settings_panel.name = "SettingsPanel"
    add_child(settings_panel)
    settings_panel.fps_selected.connect(_on_fps_selected)
    settings_panel.resolution_selected.connect(_on_resolution_selected)
    settings_panel.opened.connect(_on_settings_opened)
    settings_panel.closed.connect(_on_settings_closed)
    audio_director = AudioDirectorScript.new()
    add_child(audio_director)
    if automation_input_guard and start_screen != null:
        start_screen.dismiss()
func _on_start_requested() -> void:
    start_game()
func start_game(automatic:= false) -> void:
    if game_started:
        return
    game_started = true
    if start_screen != null:
        start_screen.dismiss()
    if hud != null:
        hud.set_minimap_enabled(true)
    if hud != null:
        hud.visible = true
        hud.hide_loading()
    if player != null:
        player.move_locked = false
    apply_fps_limit(fps_limit)
    if audio_director != null and not automation_input_guard:
        audio_director.start_music()
    if not automatic and hud != null:
        hud.show_toast("欢迎来到木叶村 · 右上角「设置」可调帧率与分辨率", 2.8)
func _open_settings() -> void:
    if settings_panel == null or automation_input_guard:
        return
    if settings_panel.is_open():
        return
    settings_panel.set_values(fps_limit, target_render_scale)
    settings_panel.open_panel()
func _on_settings_opened() -> void:
    _ui_modal_open = true
    _cancel_touch_controls()
func _on_settings_closed() -> void:
    _ui_modal_open = false
    _cancel_touch_controls()
func _cancel_touch_controls() -> void:
    # 设置面板会吞掉后续触摸事件，必须主动清掉摇杆/触摸状态，否则关闭设置后会继续移动。
    joy_touch = -1
    joy_vec = Vector2.ZERO
    cam_touches.clear()
    pinch_start_dist = 0.0
    mouse_buttons_down.clear()
    if hud != null:
        hud.hide_joystick()
    if player != null:
        player.set_move_input(Vector3.ZERO, false)
func _notification(what:int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
        _cancel_touch_controls()
    elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
        _request_display_refresh_rate(fps_limit)
func _on_fps_selected(value:int) -> void:
    if automation_input_guard:
        return
    fps_limit = clampi(value, 0, 240)
    apply_fps_limit(fps_limit)
    settings_panel.set_values(fps_limit, target_render_scale)
    _save_settings()
    _refresh_fps_panel_later()
func _refresh_fps_panel_later() -> void:
    # 屏幕模式切换完成后，把设置面板里的“当前屏幕刷新率”刷新为真实值。
    await get_tree().create_timer(0.6).timeout
    if settings_panel != null:
        settings_panel.set_values(fps_limit, target_render_scale)
func _on_resolution_selected(value:float) -> void:
    if automation_input_guard:
        return
    set_render_target(value, true, true)
    settings_panel.set_values(fps_limit, target_render_scale)
    _save_settings()
func apply_fps_limit(value:int) -> void:
    if _cli_max_fps_present:
        return
    Engine.max_fps = maxi(0, value)
    fps_limit = maxi(0, value)
    _request_display_refresh_rate(fps_limit)
func _request_display_refresh_rate(fps:int) -> void:
    # Android 15 起，应用不主动请求时系统可能一直停在 60Hz。这里通过
    # Surface.setFrameRate 把 90/120/144 的帧率上限真正传给显示系统。
    if not OS.has_feature("android"):
        return
    _display_rate_target = fps
    _display_rate_pending = true
    _display_rate_retry = 0.0
    _display_rate_attempts = 0
    _try_apply_display_refresh_rate()
func _try_apply_display_refresh_rate() -> void:
    if not _display_rate_pending:
        return
    _display_rate_retry = 0.5
    _display_rate_attempts += 1
    if _apply_display_refresh_rate(_display_rate_target) or _display_rate_attempts >= 12:
        _display_rate_pending = false
func _android_max_refresh_rate(runtime) -> float:
    var best:= 0.0
    var activity = runtime.getActivity()
    if activity == null or JavaClassWrapper.get_exception() != null:
        return 0.0
    var display = activity.getDisplay()
    if display == null or JavaClassWrapper.get_exception() != null:
        return 0.0
    var modes = display.getSupportedModes()
    if modes == null or JavaClassWrapper.get_exception() != null:
        return 0.0
    for mode in modes:
        if mode == null:
            continue
        var r = mode.getRefreshRate()
        if JavaClassWrapper.get_exception() != null:
            return best
        if r is float or r is int:
            best = maxf(best, float(r))
    return best
func _apply_display_refresh_rate(fps:int) -> bool:
    if not OS.has_feature("android"):
        return false
    if not Engine.has_singleton("AndroidRuntime"):
        return false
    var runtime = Engine.get_singleton("AndroidRuntime")
    if runtime == null:
        return false
    var version = JavaClassWrapper.wrap("android.os.Build$VERSION")
    if version == null or JavaClassWrapper.get_exception() != null:
        return false
    var sdk:= int(version.SDK_INT)
    if sdk < 30:
        return false
    var context = runtime.getApplicationContext()
    if context == null or JavaClassWrapper.get_exception() != null:
        return false
    var godot_class = JavaClassWrapper.wrap("org.godotengine.godot.Godot")
    if godot_class == null or JavaClassWrapper.get_exception() != null:
        return false
    var godot = godot_class.getInstance(context)
    if godot == null or JavaClassWrapper.get_exception() != null:
        return false
    var render_view = godot.getRenderView()
    if render_view == null or JavaClassWrapper.get_exception() != null:
        return false
    var view = render_view.getView()
    if view == null or JavaClassWrapper.get_exception() != null:
        return false
    var holder = view.getHolder()
    if holder == null or JavaClassWrapper.get_exception() != null:
        return false
    var surface = holder.getSurface()
    if surface == null or JavaClassWrapper.get_exception() != null:
        return false
    var valid = surface.isValid()
    if JavaClassWrapper.get_exception() != null or not valid:
        return false
    var rate:= float(fps)
    if fps <= 0:
        rate = _android_max_refresh_rate(runtime)
        if rate <= 0.0:
            rate = 144.0
    if sdk >= 31:
        # CHANGE_FRAME_RATE_ALWAYS = 1，确保切换档位时屏幕真的换模式。
        surface.setFrameRate(rate, 0, 1)
    else:
        surface.setFrameRate(rate, 0)
    return JavaClassWrapper.get_exception() == null
func _read_saved_settings() -> Dictionary:
    var out:={"fps_limit":60, "render_scale":-1.0, "render_manual":false, "quality_index":-1 }
    if automation_input_guard:
        return out
    var cf:= ConfigFile.new()
    if cf.load("user://settings.cfg") != OK:
        return out
    var f:= int(cf.get_value("performance", "fps_limit", 60))
    if f in[30, 45, 60, 90, 120, 144, 0]:
        out.fps_limit = f
    var rs:= float(cf.get_value("performance", "render_scale", -1.0))
    if rs >= 0.5 and rs <= 2.0:
        out.render_scale = rs
        out.render_manual = bool(cf.get_value("performance", "render_manual", true))
    var q:= int(cf.get_value("performance", "quality_index", -1))
    if q >= 0 and q <= 2:
        out.quality_index = q
    return out
func _save_settings() -> void:
    if automation_input_guard:
        return
    var cf:= ConfigFile.new()
    cf.set_value("performance", "fps_limit", fps_limit)
    cf.set_value("performance", "render_scale", target_render_scale)
    cf.set_value("performance", "render_manual", _resolution_locked)
    cf.set_value("performance", "quality_index", quality_index)
    cf.save("user://settings.cfg")
func _setup_environment() -> void:
    var env:= Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.72, 0.78, 0.85)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.64, 0.68, 0.75)
    env.ambient_light_energy = 0.78
    env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
    env.fog_enabled = true
    env.fog_mode = Environment.FOG_MODE_DEPTH
    env.fog_light_color = Color(0.72, 0.78, 0.85)
    env.fog_light_energy = 1.0
    env.fog_depth_begin = 50.0
    env.fog_depth_end = 108.0
    env.fog_depth_curve = 1.0
    env.fog_sky_affect = 0.0
    var we:= WorldEnvironment.new()
    we.name = "VillageEnvironment"
    we.environment = env
    add_child(we)
    var sun:= DirectionalLight3D.new()
    sun.name = "PaperSun"
    sun.rotation_degrees = Vector3(-52.0, -35.0, 0.0)
    sun.light_color = Color(1.0, 0.96, 0.9)
    sun.light_energy = 1.1
    sun.shadow_enabled = false
    add_child(sun)
func _load_assets_and_world() -> void:
    var man = _load_json("res://assets/manifest.json")
    if man == null or not(man is Dictionary):
        push_error("无法读取 manifest.json")
        return
    manifest = man
    var cfg = _load_json("res://assets/game.json")
    if cfg != null and cfg is Dictionary:
        config = cfg
    else:
        config ={}
    landmarks = config.get("landmarks", [])
    for lm in landmarks:
        discovered[str(lm.name)] = false
    discovered_count = 0
    var b = config.get("bounds_blender", {})
    if not b.is_empty():
        bounds_min_b = Vector2(float(b.get("x_min", -258.0)), float(b.get("y_min", -486.0)))
        bounds_max_b = Vector2(float(b.get("x_max", 288.0)), float(b.get("y_max", 14.0)))
    terrain = TerrainScript.new()
    terrain.load_from_manifest(manifest.get("terrain", {}))
    if hud != null:
        hud.set_minimap_bounds(bounds_min_b - Vector2(20.0, 20.0), bounds_max_b + Vector2(20.0, 20.0))
        hud.set_minimap_terrain(terrain)
        hud.set_minimap_markers(landmarks)
        hud.set_minimap_enabled(false)
    paper_mat = ShaderMaterial.new()
    paper_mat.shader = load("res://shaders/paper.gdshader")
    var saved:= _read_saved_settings()
    var qidx:= 1
    if _args.has("quality"):
        var qs:= str(_args["quality"]).to_lower()
        if qs == "low" or qs == "省电" or qs == "0":
            qidx = 0
        elif qs == "high" or qs == "高" or qs == "2":
            qidx = 2
        else:
            qidx = 1
    elif int(saved.get("quality_index", -1)) >= 0:
        qidx = int(saved["quality_index"])
    elif config.has("quality_default"):
        var dv:= str(config.get("quality_default", "均衡"))
        if dv == "省电" or dv == "low":
            qidx = 0
        elif dv == "高" or dv == "high":
            qidx = 2
    apply_quality(qidx)
    if not _args.has("quality") and not automation_input_guard and float(saved.get("render_scale", -1.0)) > 0.0:
        set_render_target(float(saved["render_scale"]), true, bool(saved.get("render_manual", true)))
    fps_limit = int(saved.get("fps_limit", 60))
    if automation_input_guard:
        fps_limit = 60 if capture_mode else 0
    settings_panel.set_values(fps_limit, target_render_scale)
    apply_fps_limit(fps_limit)
    var spawn_b = config.get("spawn_blender", {"x":10.0, "y":-150.0 })
    var sx:= float(spawn_b.get("x", 10.0))
    var sy:= float(spawn_b.get("y", -150.0))
    player = PlayerScript.new()
    player.terrain = terrain
    add_child(player)
    player.footstep.connect(audio_director.play_footstep)
    _place_player_at_blender(sx, sy)
    camera_rig = CameraRigScript.new()
    camera_rig.name = "CameraRig"
    add_child(camera_rig)
    camera_rig.target = player
    camera_rig.set_yaw_degrees(float(config.get("camera_yaw_deg", 0.0)))
    camera_rig.set_distance(float(config.get("camera_zoom", 9.0)))
    var colliders ={}
    var collision_resource_loaded:= false
    if ResourceLoader.exists("res://assets/colliders.res"):
        var res = load("res://assets/colliders.res")
        if res != null:
            colliders = res
            collision_resource_loaded = true
    if not collision_resource_loaded:
        var col_data = _load_json("res://assets/colliders.json")
        if col_data != null and col_data is Dictionary:
            colliders = col_data
    chunk_manager = ChunkManagerScript.new()
    add_child(chunk_manager)
    chunk_manager.setup(manifest, colliders, paper_mat)
    chunk_manager.set_lod_policy(_lod_policy_for_quality(quality_index), false)
    chunk_manager.load_base_sync()
    chunk_manager.preload_initial(player)
    hud.update_objective(discovered_count, landmarks.size())
    _update_discovery(false)
    hud.update_stats("预热中…")
    _stats_timer = 0.0
    _verbose_timer = 0.0
func _place_player_at_blender(bx:float, by:float) -> void:
    if player == null:
        return
    var gx:= bx
    var gz:= - by
    var h:float = terrain.height_at_godot(gx, gz) if terrain != null else 0.0
    player.global_position = Vector3(gx, h, gz)
    player.velocity = Vector3.ZERO
    if camera_rig != null:
        camera_rig.snap()
func _clamp_player_to_bounds() -> void:
    if player == null:
        return
    var bx:float = player.global_position.x
    var by:float = - player.global_position.z
    var nx:= clampf(bx, bounds_min_b.x, bounds_max_b.x)
    var ny:= clampf(by, bounds_min_b.y, bounds_max_b.y)
    if not is_equal_approx(nx, bx) or not is_equal_approx(ny, by):
        player.global_position.x = nx
        player.global_position.z = - ny
        if terrain != null and terrain.loaded:
            player.global_position.y = terrain.height_at_godot(nx, - ny)
func apply_quality(index:int) -> void:
    quality_index = clampi(index, 0, QUALITY_NAMES.size() - 1)
    if hud != null:
        hud.set_quality_index(quality_index)
    set_render_target(float(QUALITY_SCALES[quality_index]), true, false)
    if chunk_manager != null:
        chunk_manager.set_lod_policy(_lod_policy_for_quality(quality_index))
func _reset_adaptive_state() -> void:
    _adaptive_grace = 3.0
    _adaptive_timer = 0.0
    _adaptive_frames = 0
    _adaptive_slow_windows = 0
    _adaptive_fast_windows = 0
func set_render_target(scale:float, update_panel:= true, manual:= false) -> void:
    target_render_scale = clampf(scale, 0.5, 2.0)
    effective_render_scale = target_render_scale
    _resolution_locked = manual
    _reset_adaptive_state()
    var vp:= get_viewport()
    if vp != null:
        vp.scaling_3d_scale = target_render_scale
    if update_panel and settings_panel != null:
        settings_panel.set_values(fps_limit, target_render_scale)
func _lod_policy_for_quality(_index:int) -> int:
    # 房屋碎片主要来自远距离 LOD1。这里始终使用完整 LOD0；
    # 画质按钮只负责默认 3D 渲染分辨率。
    return 0
func _on_quality_changed(index:int, _quality_name:String) -> void:
    if automation_input_guard:
        return
    apply_quality(index)
    if settings_panel != null:
        settings_panel.set_values(fps_limit, target_render_scale)
    _save_settings()
func _on_reset_camera_requested() -> void:
    if automation_input_guard:
        return
    if camera_rig != null:
        camera_rig.reset_view()
func _on_jump_requested() -> void:
    if automation_input_guard or not startup_done or player == null:
        return
    player.request_jump()
func _unhandled_input(event:InputEvent) -> void:
    if automation_input_guard or not startup_done or camera_rig == null:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        var menu_key:= event as InputEventKey
        if not game_started and(menu_key.keycode == KEY_ENTER or menu_key.keycode == KEY_KP_ENTER):
            start_game()
            get_viewport().set_input_as_handled()
            return
    if not game_started or _ui_modal_open:
        return
    if event is InputEventKey:
        var key:= event as InputEventKey
        if key.pressed and not key.echo and(key.keycode == KEY_SPACE or key.physical_keycode == KEY_SPACE or key.keycode == KEY_J):
            _on_jump_requested()
            get_viewport().set_input_as_handled()
            return
    if event is InputEventMouseButton and use_mouse_camera:
        var mb:= event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
            camera_rig.zoom_by(0.92)
        elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
            camera_rig.zoom_by(1.08)
        elif mb.button_index in[MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
            if mb.pressed:
                mouse_buttons_down[mb.button_index] = true
            else:
                mouse_buttons_down.erase(mb.button_index)
    elif event is InputEventMouseMotion and use_mouse_camera:
        var mm:= event as InputEventMouseMotion
        if not mouse_buttons_down.is_empty():
            camera_rig.add_yaw(- mm.relative.x * MOUSE_SENS)
    elif event is InputEventScreenTouch:
        _handle_screen_touch(event as InputEventScreenTouch)
    elif event is InputEventScreenDrag:
        _handle_screen_drag(event as InputEventScreenDrag)
func _hud_viewport_size() -> Vector2:
    if hud != null and hud.root != null and hud.root.size.x > 1.0:
        return hud.root.size
    return get_viewport().get_visible_rect().size
func _handle_screen_touch(e:InputEventScreenTouch) -> void:
    var vp:= _hud_viewport_size()
    if e.pressed:
        if hud != null and hud.is_over_button(e.position):
            return
        if joy_touch == -1 and e.position.x < vp.x * 0.45 and e.position.y > vp.y * 0.28:
            joy_touch = e.index
            joy_base = e.position
            joy_vec = Vector2.ZERO
            hud.show_joystick(joy_base, joy_vec)
        else:
            if not cam_touches.has(e.index):
                cam_touches[e.index] = e.position
            if cam_touches.size() == 2:
                var ids:= cam_touches.keys()
                pinch_start_dist = cam_touches[ids[0]].distance_to(cam_touches[ids[1]])
                pinch_start_zoom = camera_rig.distance
    else:
        if e.index == joy_touch:
            joy_touch = -1
            joy_vec = Vector2.ZERO
            hud.hide_joystick()
        cam_touches.erase(e.index)
        if cam_touches.size() < 2:
            pinch_start_dist = 0.0
func _handle_screen_drag(e:InputEventScreenDrag) -> void:
    if e.index == joy_touch:
        var v:=(e.position - joy_base) / JOY_RADIUS
        joy_vec = v.limit_length(1.0)
        hud.show_joystick(joy_base, joy_vec)
        return
    if not cam_touches.has(e.index):
        return
    cam_touches[e.index] = e.position
    if cam_touches.size() == 1:
        camera_rig.add_yaw(- e.relative.x * TOUCH_SENS)
    elif cam_touches.size() >= 2 and pinch_start_dist > 1.0:
        var ids:= cam_touches.keys()
        var d:float = cam_touches[ids[0]].distance_to(cam_touches[ids[1]])
        if d > 1.0:
            camera_rig.set_distance(pinch_start_zoom * pinch_start_dist / d)
func _process(delta:float) -> void:
    if not startup_done or player == null or camera_rig == null:
        return
    if _display_rate_pending:
        _display_rate_retry -= delta
        if _display_rate_retry <= 0.0:
            _try_apply_display_refresh_rate()
    if not game_started:
        return
    if _ui_modal_open:
        player.set_move_input(Vector3.ZERO, false)
        return
    var axis:= Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        axis.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        axis.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        axis.y += 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        axis.y -= 1.0
    if axis.length() > 1.0:
        axis = axis.normalized()
    if joy_vec.length() > 0.05:
        axis += Vector2(joy_vec.x, - joy_vec.y)
        if axis.length() > 1.0:
            axis = axis.normalized()
    var world_dir:Vector3 = camera_rig.get_right_ground() * axis.x + camera_rig.get_forward_ground() * axis.y
    if world_dir.length() > 1.0:
        world_dir = world_dir.normalized()
    var sprinting:bool =(hud != null and hud.sprint_on) or Input.is_key_pressed(KEY_SHIFT)
    player.set_move_input(world_dir, sprinting)
    _clamp_player_to_bounds()
    if hud != null and player != null:
        hud.update_minimap(Vector2(player.global_position.x, - player.global_position.z), camera_rig.yaw, landmarks)
    _update_discovery(true)
    _stats_timer -= delta
    if _stats_timer <= 0.0:
        _stats_timer = 0.25
        _update_stats()
    _update_adaptive_resolution(delta)
    if verbose:
        _verbose_timer -= delta
        if _verbose_timer <= 0.0:
            _verbose_timer = 1.0
            print("KONOHA_STAT fps=%d active=%d tris=%d cached=%d pending=%d pos=(%.1f, %.1f) quality=%s" %[
                Engine.get_frames_per_second(), chunk_manager.get_active_cell_count(), chunk_manager.get_active_triangles(),
                chunk_manager.get_cached_cell_count(), chunk_manager.get_pending_count(),
                player.global_position.x, - player.global_position.z, QUALITY_NAMES[quality_index]])
    if _args.has("exit-after") and Time.get_ticks_msec() > int(float(_args["exit-after"]) * 1000.0) + int(_load_seconds * 1000.0):
        get_tree().quit(0)
func _update_stats() -> void:
    if hud == null or chunk_manager == null:
        return
    var tris:int = chunk_manager.get_active_triangles()
    var drawn:= Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
    var calls:= Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
    var lod1_count:int = chunk_manager.get_active_lod1_count()
    var base_scale:float = target_render_scale
    var adaptive_tag:= "" if absf(effective_render_scale - base_scale) < 0.005 else "·自适应"
    var fps_tag:= "不限" if fps_limit <= 0 else str(fps_limit)
    var refresh:= DisplayServer.screen_get_refresh_rate()
    var refresh_tag:= (" · 屏幕 %dHz" % int(round(refresh))) if refresh > 0.0 else ""
    var budget_tag:= ""
    var budget:= int(chunk_manager.get_render_budget())
    if budget > 0:
        budget_tag = "（上限 %.1f 万）" %[budget / 10000.0]
    var render_size:= _hud_viewport_size() * effective_render_scale
    var text:= "FPS %d · 帧率上限 %s%s · 街区 %d(LOD1:%d) · 场景 %.1f 万面%s\n实际绘制 %.1f 万面 · 调用 %d · 3D %.0f×%.0f · 画质：%s（%.0f%%%s）" %[
        Engine.get_frames_per_second(), fps_tag, refresh_tag,
        chunk_manager.get_active_cell_count(), lod1_count, tris / 10000.0, budget_tag,
        drawn / 10000.0, calls, render_size.x, render_size.y,
        QUALITY_NAMES[quality_index], effective_render_scale * 100.0, adaptive_tag]
    hud.update_stats(text)
func _update_adaptive_resolution(delta:float) -> void:
    if not _adaptive_enabled or _resolution_locked or not startup_done or chunk_manager == null:
        return
    if _adaptive_grace > 0.0:
        _adaptive_grace -= delta
        _adaptive_timer = 0.0
        _adaptive_frames = 0
        return
    _adaptive_timer += delta
    _adaptive_frames += 1
    if _adaptive_timer < 1.0:
        return
    var fps:= float(_adaptive_frames) / _adaptive_timer
    _adaptive_timer = 0.0
    _adaptive_frames = 0
    var base_scale:float = target_render_scale
    var min_scales:=[0.5, 0.55, 0.65]
    var min_scale:float = minf(base_scale, float(min_scales[quality_index]))
    if fps < 48.0:
        _adaptive_fast_windows = 0
        _adaptive_slow_windows += 1
        if _adaptive_slow_windows >= 2 and effective_render_scale > min_scale + 0.001:
            effective_render_scale = maxf(min_scale, effective_render_scale - 0.07)
            var vp:= get_viewport()
            if vp != null:
                vp.scaling_3d_scale = effective_render_scale
            _adaptive_slow_windows = 0
            if verbose:
                print("KONOHA_ADAPT fps=%.1f scale=%.2f quality=%s" %[fps, effective_render_scale, QUALITY_NAMES[quality_index]])
    elif fps > 55.0:
        _adaptive_slow_windows = 0
        _adaptive_fast_windows += 1
        if _adaptive_fast_windows >= 6 and effective_render_scale < base_scale - 0.001:
            effective_render_scale = minf(base_scale, effective_render_scale + 0.04)
            var vp2:= get_viewport()
            if vp2 != null:
                vp2.scaling_3d_scale = effective_render_scale
            _adaptive_fast_windows = 0
            if verbose:
                print("KONOHA_ADAPT fps=%.1f scale=%.2f quality=%s" %[fps, effective_render_scale, QUALITY_NAMES[quality_index]])
    else:
        _adaptive_slow_windows = 0
        _adaptive_fast_windows = 0
func _update_discovery(allow_toast:= true) -> void:
    if player == null or landmarks.is_empty():
        return
    var bx:float = player.global_position.x
    var by:float = - player.global_position.z
    for lm in landmarks:
        var nm:= str(lm.name)
        if discovered.get(nm, false):
            continue
        var lx:= float(lm.bx)
        var ly:= float(lm.by)
        var radius:= float(lm.get("radius", 20.0))
        if Vector2(bx, by).distance_to(Vector2(lx, ly)) <= radius:
            discovered[nm] = true
            discovered_count += 1
            if hud != null:
                hud.update_objective(discovered_count, landmarks.size())
                if allow_toast:
                    hud.show_toast("发现地标：" + nm)
            if discovered_count == landmarks.size() and hud != null and allow_toast:
                hud.show_toast("全部地标已发现！", 3.0)
func _run_capture() -> void:
    if audio_director != null:
        audio_director.footstep_playback_enabled = false
    if capture_at != null:
        _place_player_at_blender(capture_at.x, capture_at.y)
        if camera_rig != null:
            if _args.has("yaw"):
                camera_rig.set_yaw_degrees(capture_yaw)
            if capture_zoom > 0.0:
                camera_rig.set_distance(capture_zoom)
            camera_rig.snap()
        if not is_nan(capture_face) and player != null:
            player.face_yaw(deg_to_rad(capture_face))
            player._yaw_target = deg_to_rad(capture_face)
        chunk_manager.refresh_now()
        if hud != null:
            hud.hide_loading()
        await get_tree().process_frame
        await get_tree().process_frame
        chunk_manager.refresh_now()
        if hud != null:
            hud.update_objective(discovered_count, landmarks.size())
    _update_discovery(false)
    await get_tree().create_timer(maxf(0.2, capture_delay)).timeout
    await RenderingServer.frame_post_draw
    var img:= get_viewport().get_texture().get_image()
    var dir_abs:= capture_shot.get_base_dir()
    if dir_abs != "":
        DirAccess.make_dir_recursive_absolute(dir_abs)
    var err:= img.save_png(capture_shot)
    var result:={
        "shot":capture_shot, "saved":err == OK, "image_size":[img.get_width(), img.get_height()],
        "fps":Engine.get_frames_per_second(), "active_chunks":chunk_manager.get_active_cell_count(),
        "active_tris":chunk_manager.get_active_triangles(), "cached_chunks":chunk_manager.get_cached_cell_count(),
        "pending":chunk_manager.get_pending_count(), "quality":QUALITY_NAMES[quality_index],
        "render_scale":QUALITY_SCALES[quality_index], "position_blender":[player.global_position.x, - player.global_position.z],
        "load_seconds":_load_seconds,
    }
    print("CAPTURE_RESULT " + JSON.stringify(result))
    await get_tree().process_frame
    get_tree().quit(0 if err == OK else 1)
func _route_point(route:Array, seg_lens:Array, progress:float) -> Vector2:
    var remain:= progress
    for i in range(seg_lens.size()):
        var d:float = seg_lens[i]
        if remain <= d or i == seg_lens.size() - 1:
            var t:float = clampf(remain / maxf(d, 0.001), 0.0, 1.0)
            return route[i].lerp(route[i + 1], t)
        remain -= d
    return route[route.size() - 1]
func _run_stream_benchmark() -> void:
    _bench_active = true
    if audio_director != null:
        audio_director.footstep_playback_enabled = false
    player.move_locked = true
    var route_cfg = config.get("stream_route_blender", [])
    var route:Array =[]
    if route_cfg is Array and route_cfg.size() >= 2:
        for p in route_cfg:
            route.append(Vector2(float(p[0]), float(p[1])))
    if route.size() < 2:
        route =[
            Vector2(10.0, -80.0), Vector2(10.0, -150.0), Vector2(10.0, -240.0), Vector2(10.0, -340.0),
            Vector2(10.0, -450.0), Vector2(-30.0, -450.0), Vector2(-30.0, -330.0), Vector2(10.0, -230.0),
            Vector2(10.0, -120.0), Vector2(-150.0, -120.0), Vector2(-200.0, -300.0), Vector2(10.0, -300.0)
       ]
    var seg_lens:Array =[]
    var total_dist:= 0.0
    for i in range(1, route.size()):
        var d:float = route[i - 1].distance_to(route[i])
        seg_lens.append(d)
        total_dist += d
    var speed:= float(_args.get("bench_speed", "11.0"))
    var max_secs:= float(_args.get("bench_max_seconds", "0"))
    var bench_path:= str(_args.get("bench", ""))
    camera_rig.set_yaw_degrees(float(_args.get("yaw", str(config.get("bench_yaw_deg", 0.0)))))
    camera_rig.set_distance(float(config.get("camera_zoom", 15.0)))
    _place_player_at_blender(route[0].x, route[0].y)
    camera_rig.snap()
    chunk_manager.refresh_now()
    if hud != null:
        hud.hide_loading()
    await get_tree().create_timer(1.5).timeout
    var instanced_before:int = chunk_manager.total_chunks_instantiated
    var requests_before:int = chunk_manager.total_requests_started
    var dts:Array[float] =[]
    var tri_samples:Array[int] =[]
    var active_samples:Array[int] =[]
    var cached_samples:Array[int] =[]
    var pending_samples:Array[int] =[]
    var drawn_samples:Array[float] =[]
    var drawcall_samples:Array[float] =[]
    var lod1_samples:Array[int] =[]
    var progress:= 0.0
    var last_us:= Time.get_ticks_usec()
    var wall_start:= last_us
    var frames_over_25ms:= 0
    var frames_over_34ms:= 0
    var frames_over_50ms:= 0
    var slow_frames:Array =[]
    while progress < total_dist:
        await get_tree().process_frame
        var now:= Time.get_ticks_usec()
        var dt:= float(now - last_us) / 1000000.0
        last_us = now
        if dt <= 0.0:
            continue
        dts.append(dt)
        if dt > 0.025:
            frames_over_25ms += 1
        if dt > 0.034:
            frames_over_34ms += 1
        if dt > 0.05:
            frames_over_50ms += 1
        progress += speed * minf(dt, 0.25)
        var p:= _route_point(route, seg_lens, progress)
        _place_player_at_blender(p.x, p.y)
        camera_rig.snap()
        if dt > 0.025 and slow_frames.size() < 20:
            slow_frames.append({
                "frame":dts.size() - 1, "at_seconds":float(now - wall_start) / 1000000.0,
                "frame_ms":dt * 1000.0, "progress_m":progress,
                "pos_blender":[p.x, p.y], "active_chunks":chunk_manager.get_active_cell_count(),
                "pending":chunk_manager.get_pending_count(),
                "instantiated":chunk_manager.total_chunks_instantiated,
                "requests":chunk_manager.total_requests_started,
            })
        tri_samples.append(chunk_manager.get_active_triangles())
        active_samples.append(chunk_manager.get_active_cell_count())
        cached_samples.append(chunk_manager.get_cached_cell_count())
        pending_samples.append(chunk_manager.get_pending_count())
        drawn_samples.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
        drawcall_samples.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
        lod1_samples.append(chunk_manager.get_active_lod1_count())
        if max_secs > 0.0 and float(now - wall_start) / 1000000.0 >= max_secs:
            break
    var wall_seconds:= float(Time.get_ticks_usec() - wall_start) / 1000000.0
    var n:= dts.size()
    var sum_dt:= 0.0
    var max_dt:= 0.0
    for d in dts:
        sum_dt += d
        if d > max_dt:
            max_dt = d
    var sorted_dts:= dts.duplicate()
    sorted_dts.sort()
    var avg_dt:= sum_dt / maxf(1.0, float(n))
    var p95:float = float(sorted_dts[clampi(int(float(n) * 0.95), 0, maxi(0, n - 1))]) if n > 0 else 0.0
    var p99:float = float(sorted_dts[clampi(int(float(n) * 0.99), 0, maxi(0, n - 1))]) if n > 0 else 0.0
    var tri_avg:= 0
    var tri_max:= 0
    for t in tri_samples:
        tri_avg += t
        tri_max = maxi(tri_max, t)
    tri_avg = int(tri_avg / maxi(1, tri_samples.size()))
    var active_min:= 9999
    var active_max:= 0
    var active_avg:= 0
    for a in active_samples:
        active_avg += a
        active_min = mini(active_min, a)
        active_max = maxi(active_max, a)
    active_avg = int(active_avg / maxi(1, active_samples.size()))
    var drawn_avg:= 0.0
    var drawn_max:= 0.0
    for v in drawn_samples:
        drawn_avg += v
        drawn_max = maxf(drawn_max, v)
    drawn_avg /= maxf(1.0, float(drawn_samples.size()))
    var calls_avg:= 0.0
    var calls_max:= 0.0
    for v in drawcall_samples:
        calls_avg += v
        calls_max = maxf(calls_max, v)
    calls_avg /= maxf(1.0, float(drawcall_samples.size()))
    var lod1_avg:= 0.0
    var lod1_max:= 0
    for v in lod1_samples:
        lod1_avg += float(v)
        lod1_max = maxi(lod1_max, v)
    lod1_avg /= maxf(1.0, float(lod1_samples.size()))
    var result:={
        "route_distance_m":total_dist, "travelled_m":progress, "speed_mps":speed,
        "wall_seconds":wall_seconds, "frames":n,
        "avg_fps":1.0 / maxf(avg_dt, 0.0001), "avg_frame_ms":avg_dt * 1000.0,
        "p95_frame_ms":p95 * 1000.0, "p99_frame_ms":p99 * 1000.0, "max_frame_ms":max_dt * 1000.0,
        "frames_over_25ms":frames_over_25ms, "frames_over_34ms":frames_over_34ms, "frames_over_50ms":frames_over_50ms,
        "slow_frames":slow_frames,
        "active_chunks_min":active_min, "active_chunks_avg":active_avg, "active_chunks_max":active_max,
        "tris_avg":tri_avg, "tris_max":tri_max,
        "drawn_primitives_avg":drawn_avg, "drawn_primitives_max":drawn_max,
        "draw_calls_avg":calls_avg, "draw_calls_max":calls_max,
        "lod_policy":chunk_manager.lod_policy, "lod1_cells_avg":lod1_avg, "lod1_cells_max":lod1_max,
        "chunks_cached_max":cached_samples.max() if not cached_samples.is_empty() else 0,
        "pending_max":pending_samples.max() if not pending_samples.is_empty() else 0,
        "chunks_instantiated_during_run":chunk_manager.total_chunks_instantiated - instanced_before,
        "thread_requests_during_run":chunk_manager.total_requests_started - requests_before,
        "base_tris":chunk_manager.base_tris,
        "quality":QUALITY_NAMES[quality_index], "render_scale":QUALITY_SCALES[quality_index],
        "gpu":RenderingServer.get_video_adapter_name(), "gpu_vendor":RenderingServer.get_video_adapter_vendor(),
        "cpu":OS.get_processor_name(), "engine":Engine.get_version_info().get("string", ""),
    }
    if bench_path != "":
        var dir_abs:= bench_path.get_base_dir()
        if dir_abs != "":
            DirAccess.make_dir_recursive_absolute(dir_abs)
        var f:= FileAccess.open(bench_path, FileAccess.WRITE)
        if f != null:
            f.store_string(JSON.stringify(result, " "))
            f.close()
    var shot_path:= str(_args.get("bench-shot", ""))
    if shot_path != "":
        await RenderingServer.frame_post_draw
        var img:= get_viewport().get_texture().get_image()
        var dir_abs2:= shot_path.get_base_dir()
        if dir_abs2 != "":
            DirAccess.make_dir_recursive_absolute(dir_abs2)
        img.save_png(shot_path)
    print("BENCH_RESULT " + JSON.stringify(result))
    await get_tree().process_frame
    get_tree().quit(0)
