extends Node3D
signal finished
const OverlayScript = preload("res://scripts/deva_cutscene_overlay.gd")
const DURATION:= 17.2
const IMPACT_TIME:= 9.6
const HOVER_HEIGHT:= 22.0
const PAIN_MODEL_SCALE:= 17.0
const MODEL_YAW_OFFSET:= PI
var player:Node3D
var world_root:Node3D
var chunk_manager:Node
var main_node:Node
var terrain = null
var audio_enabled:= true
var camera:Camera3D
var overlay_layer:CanvasLayer
var overlay:Control
var pain_root:Node3D
var pain_holder:Node3D
var pain_model:Node3D
var aura_outer:MeshInstance3D
var aura_inner:MeshInstance3D
var light_node:OmniLight3D
var audio_player:AudioStreamPlayer
var sky_sprite:Sprite3D
var rinnegan_sprite:Sprite3D
var cam_spot:SpotLight3D
var debris:Array[Dictionary] =[]
var rng:= RandomNumberGenerator.new()
var t:= 0.0
var duration:= DURATION
var impact_time:= IMPACT_TIME
var hover_pos:= Vector3(10.0, 40.0, 20.0)
var player_start:= Vector3.ZERO
var night:= 0.0
var charge:= 0.0
var pain_on_screen:= false
var pain_center_screen:= Vector2.ZERO
var pain_head_screen:= Vector2.ZERO
var pain_hand_screen:= Vector2.ZERO
var subtitle_text:= ""
var subtitle_alpha:= 0.0
var subtitle_big:= false
var overlay_ripple:= false
var _impact_done:= false
var _swapped:= false
var _finished:= false
var _prewarmed:= 0
var _env_saved:= false
var _pain_world:= Vector3.ZERO
var _pain_anim:AnimationPlayer
var _pain_anim_name:= ""
func _ready() -> void:
    name = "DevaCutscene"
    process_mode = Node.PROCESS_MODE_ALWAYS
    set_process(true)
    rng.seed = 20261229
func setup(p_main:Node, p_player:Node3D, p_world_root:Node3D, p_chunk_manager:Node, p_terrain = null, p_audio_enabled:bool = true) -> void:
    main_node = p_main
    player = p_player
    world_root = p_world_root
    chunk_manager = p_chunk_manager
    terrain = p_terrain
    audio_enabled = p_audio_enabled
    player_start = player.global_position if player != null else Vector3.ZERO
    hover_pos = Vector3(player_start.x, HOVER_HEIGHT, player_start.z - 20.0)
    camera = Camera3D.new()
    camera.name = "DevaCutsceneCamera"
    camera.near = 0.08
    camera.far = 420.0
    camera.fov = 55.0
    add_child(camera)
    camera.current = true
    _build_pain()
    _build_light()
    _build_debris()
    _build_backdrop()
    _build_camera_light()
    overlay_layer = CanvasLayer.new()
    overlay_layer.name = "DevaOverlayLayer"
    overlay_layer.layer = 45
    add_child(overlay_layer)
    overlay = OverlayScript.new()
    overlay.cut = self
    overlay_layer.add_child(overlay)
    if main_node != null and main_node.has_method("cinematic_env_save"):
        main_node.call("cinematic_env_save")
        _env_saved = true
    if main_node != null and main_node.has_method("cinematic_env_apply"):
        main_node.call("cinematic_env_apply", 0.0, 0.0)
    if chunk_manager != null:
        if chunk_manager.has_method("load_destroyed_manifest"):
            var ok:bool = bool(chunk_manager.call("load_destroyed_manifest"))
            if ok and chunk_manager.has_method("prewarm_destroyed"):
                _prewarmed = int(chunk_manager.call("prewarm_destroyed"))
    _start_audio()
    _update_timeline(0.0)
    _update_pain(0.0)
    _update_camera(0.0)
    _update_debris(0.0)
    _update_backdrop()
    _update_overlay_state()
func _start_audio() -> void:
    if not audio_enabled:
        return
    var path:= "res://assets/audio/deva_cinematic.wav"
    if not ResourceLoader.exists(path):
        return
    var st = load(path)
    if not(st is AudioStream):
        return
    var best:= _best_audio_stream(st)
    audio_player = AudioStreamPlayer.new()
    audio_player.name = "DevaCinematicAudio"
    audio_player.stream = best
    audio_player.volume_db = -1.5
    add_child(audio_player)
    audio_player.play()
func _best_audio_stream(st:AudioStream) -> AudioStream:
    return st
func _runtime_load_glb(path:String) -> PackedScene:
    if not FileAccess.file_exists(path) or not ClassDB.class_exists("GLTFDocument"):
        return null
    var doc:= GLTFDocument.new()
    var state:= GLTFState.new()
    var err:= doc.append_from_file(path, state)
    if err != OK:
        return null
    var node:= doc.generate_scene(state)
    if node == null:
        return null
    var ps:= PackedScene.new()
    ps.pack(node)
    node.free()
    return ps
func _build_pain() -> void:
    pain_root = Node3D.new()
    pain_root.name = "DevaSkyRoot"
    add_child(pain_root)
    pain_holder = Node3D.new()
    pain_holder.name = "DevaHolder"
    pain_root.add_child(pain_holder)
    var path:= "res://assets/actors/pain_deva.glb"
    var scene:PackedScene = null
    if ResourceLoader.exists(path):
        var res = load(path)
        if res is PackedScene:
            scene = res
    if scene == null:
        scene = _runtime_load_glb(path)
    if scene != null:
        pain_model = scene.instantiate() as Node3D
        if pain_model != null:
            pain_holder.add_child(pain_model)
            pain_model.scale = Vector3.ONE * PAIN_MODEL_SCALE
            for node in pain_model.find_children("*", "MeshInstance3D", true, false):
                var mi:= node as MeshInstance3D
                mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
                mi.extra_cull_margin = 8.0
            _pain_anim = _find_anim_player(pain_model)
            if _pain_anim != null:
                for an in _pain_anim.get_animation_list():
                    var d:= _pain_anim.get_animation(an)
                    if d != null:
                        d.loop_mode = Animation.LOOP_LINEAR
                _play_pain_anim("Idle", 0.0)
    var sphere:= SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    sphere.radial_segments = 64
    sphere.rings = 32
    var m_out:= StandardMaterial3D.new()
    m_out.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m_out.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m_out.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    m_out.albedo_color = Color(0.46, 0.24, 0.94, 0.055)
    m_out.cull_mode = BaseMaterial3D.CULL_DISABLED
    m_out.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    aura_outer = MeshInstance3D.new()
    aura_outer.name = "DevaAuraOuter"
    aura_outer.mesh = sphere
    aura_outer.material_override = m_out
    aura_outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    aura_outer.position = Vector3(0.0, 7.4, 0.0)
    pain_root.add_child(aura_outer)
    var m_in:= m_out.duplicate() as StandardMaterial3D
    m_in.albedo_color = Color(0.78, 0.62, 1.0, 0.028)
    aura_inner = MeshInstance3D.new()
    aura_inner.name = "DevaAuraInner"
    aura_inner.mesh = sphere
    aura_inner.material_override = m_in
    aura_inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    aura_inner.position = Vector3(0.0, 7.2, 0.0)
    pain_root.add_child(aura_inner)
    aura_outer.visible = false
    aura_inner.visible = false
func _build_backdrop() -> void:
    var sky_path:= "res://assets/textures/deva_storm_sky.png"
    if ResourceLoader.exists(sky_path):
        var st = load(sky_path)
        if st is Texture2D:
            sky_sprite = Sprite3D.new()
            sky_sprite.name = "DevaStormSkyBackdrop"
            sky_sprite.texture = st
            sky_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
            sky_sprite.shaded = false
            sky_sprite.double_sided = false
            sky_sprite.no_depth_test = false
            sky_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
            sky_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
            sky_sprite.pixel_size = 200.0 / float(st.get_width())
            sky_sprite.modulate = Color(1.0, 1.0, 1.0, 0.0)
            sky_sprite.position = hover_pos + Vector3(0.0, 16.0, 0.0)
            add_child(sky_sprite)
    var rp:= "res://assets/textures/deva_rinnegan.png"
    if ResourceLoader.exists(rp):
        var rt = load(rp)
        if rt is Texture2D:
            rinnegan_sprite = Sprite3D.new()
            rinnegan_sprite.name = "DevaRinneganHalo"
            rinnegan_sprite.texture = rt
            rinnegan_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
            rinnegan_sprite.shaded = false
            rinnegan_sprite.double_sided = false
            rinnegan_sprite.no_depth_test = false
            rinnegan_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
            rinnegan_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
            rinnegan_sprite.pixel_size = 30.0 / float(rt.get_width())
            rinnegan_sprite.modulate = Color(0.74, 0.54, 1.0, 0.0)
            rinnegan_sprite.position = hover_pos + Vector3(0.0, 8.0, 0.0)
            add_child(rinnegan_sprite)
func _build_camera_light() -> void:
    if camera == null:
        return
    cam_spot = SpotLight3D.new()
    cam_spot.name = "DevaCutsceneKeyLight"
    cam_spot.light_color = Color("#d9c8ff")
    cam_spot.light_energy = 5.8
    cam_spot.light_specular = 0.7
    cam_spot.spot_range = 130.0
    cam_spot.spot_angle = 24.0
    cam_spot.spot_angle_attenuation = 0.8
    cam_spot.spot_attenuation = 0.7
    cam_spot.shadow_enabled = false
    camera.add_child(cam_spot)
func _build_light() -> void:
    light_node = OmniLight3D.new()
    light_node.name = "DevaPurpleLight"
    light_node.light_color = Color(0.58, 0.38, 1.0)
    light_node.light_energy = 1.4
    light_node.omni_range = 34.0
    light_node.omni_attenuation = 1.3
    light_node.light_specular = 0.6
    light_node.shadow_enabled = false
    light_node.position = Vector3(0.0, 7.5, 0.0)
    pain_root.add_child(light_node)
func _find_anim_player(root:Node) -> AnimationPlayer:
    if root is AnimationPlayer:
        return root as AnimationPlayer
    for ch in root.get_children():
        var ap:= _find_anim_player(ch)
        if ap != null:
            return ap
    return null
func _play_pain_anim(key:String, blend:float = 0.25) -> void:
    if _pain_anim == null:
        return
    var pick:= ""
    for an in _pain_anim.get_animation_list():
        var s:= str(an)
        if s == key or s.ends_with("/" + key) or s.ends_with("_" + key) or s.begins_with(key + "_"):
            pick = s
            break
    if pick == "" or pick == _pain_anim_name:
        return
    _pain_anim_name = pick
    _pain_anim.play(pick, blend)
func _make_rock_mesh() -> Mesh:
    var m:= SphereMesh.new()
    m.radius = 0.5
    m.height = 1.0
    m.radial_segments = 6
    m.rings = 3
    return m
func _build_debris() -> void:
    var rock_mesh:= _make_rock_mesh()
    var mat:= StandardMaterial3D.new()
    mat.albedo_color = Color(0.16, 0.155, 0.16)
    mat.roughness = 0.88
    mat.metallic = 0.0
    mat.emission_enabled = true
    mat.emission = Color(0.13, 0.07, 0.2)
    mat.emission_energy_multiplier = 0.28
    var count:= 46
    for i in count:
        var mi:= MeshInstance3D.new()
        mi.name = "LiftRock%d" % i
        mi.mesh = rock_mesh
        mi.material_override = mat
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        var ang:= rng.randf() * TAU
        var rad:= 4.0 + rng.randf() * 26.0
        var bx:= hover_pos.x + cos(ang) * rad
        var bz:= hover_pos.z + sin(ang) * rad * 1.25 + 6.0
        var by:= player_start.y + 0.15
        if terrain != null and terrain.has_method("height_at_godot"):
            by = float(terrain.height_at_godot(bx, bz)) + 0.15
        var s:= 0.18 + rng.randf() * 0.62
        mi.scale = Vector3(s * rng.randf_range(0.8, 1.8), s * rng.randf_range(0.55, 1.2), s * rng.randf_range(0.8, 1.6))
        mi.position = Vector3(bx, by, bz)
        mi.visible = false
        add_child(mi)
        var dir:= Vector3(bx - hover_pos.x, 0.0, bz - hover_pos.z)
        if dir.length() < 0.01:
            dir = Vector3(1, 0, 0)
        dir = dir.normalized()
        debris.append({
            "node":mi, "base":Vector3(bx, by, bz), "lift":3.0 + rng.randf() * 14.0,
            "phase":rng.randf() * TAU, "spin":Vector3(rng.randf_range(-1.8, 1.8), rng.randf_range(-1.5, 1.5), rng.randf_range(-1.8, 1.8)),
            "dir":dir, "scale":mi.scale, "sink":rng.randf() * 0.5,
        })
func _subtitle_for(ts:float) -> Dictionary:
    var items:=[
        [0.9, 3.7, "天 道 · 佩 恩　降 临", true],
        [4.1, 6.4, "感受痛苦……思考痛苦……", false],
        [6.4, 8.35, "接受痛苦……", false],
        [8.5, 9.58, "神 罗 天 征", true],
        [11.8, 14.7, "从现在起，让世界感受痛苦。", false],
        [14.9, 16.6, "木叶……化为废墟。", false],
    ]
    for it in items:
        var a:float = float(it[0]);var b:float = float(it[1])
        if ts >= a and ts <= b:
            var ia:float = clampf((ts - a) / 0.28, 0.0, 1.0)
            var oa:float = clampf((b - ts) / 0.32, 0.0, 1.0)
            return{"text":str(it[2]), "alpha":ia * oa, "big":bool(it[3])}
    return{"text":"", "alpha":0.0, "big":false}
func _update_timeline(dt:float) -> void:
    var storm:float = smoothstep(0.0, 1.0, clampf(t / 5.2, 0.0, 1.0))
    var destroyed:float = 0.0
    if t >= impact_time:
        destroyed = smoothstep(0.0, 1.0, clampf((t - impact_time) / 1.4, 0.0, 1.0))
    night = storm
    charge = smoothstep(0.0, 1.0, clampf((t - 6.7) /(impact_time - 6.7), 0.0, 1.0))
    if t >= impact_time:
        charge = 0.0
    if main_node != null and main_node.has_method("cinematic_env_apply"):
        main_node.call("cinematic_env_apply", storm, destroyed)
    var sub:= _subtitle_for(t)
    subtitle_text = str(sub["text"])
    subtitle_alpha = float(sub["alpha"])
    subtitle_big = bool(sub["big"])
func _pain_position_now() -> Vector3:
    var start_y:= hover_pos.y + 108.0
    var k:= smoothstep(0.0, 1.0, clampf(t / 4.8, 0.0, 1.0))
    k = 1.0 - pow(1.0 - k, 2.4)
    var y:= lerpf(start_y, hover_pos.y, k)
    if t > 4.8:
        y = hover_pos.y + 0.55 * sin((t - 4.8) * 1.05)
    return Vector3(hover_pos.x, y, hover_pos.z)
func _update_pain(dt:float) -> void:
    _pain_world = _pain_position_now()
    pain_root.position = _pain_world
    var sc_k:= smoothstep(0.0, 1.0, clampf(t / 3.2, 0.0, 1.0))
    var sc:= lerpf(0.52, 1.0, sc_k)
    if t >= impact_time:
        var di:float = t - impact_time
        sc *= 1.0 + 0.1 * exp(- di / 0.35)
        sc += 0.012 * sin(t * 7.0) * exp(- di / 0.9)
    pain_root.scale = Vector3(sc, sc, sc)
    pain_holder.rotation = Vector3(0.045 * sin(t * 0.85), 0.0, 0.032 * sin(t * 0.68 + 1.2))
    if camera != null and pain_model != null:
        var to_cam:= camera.global_position - _pain_world
        to_cam.y = 0.0
        if to_cam.length() > 0.1:
            pain_model.rotation.y = atan2(to_cam.x, to_cam.z) + MODEL_YAW_OFFSET
        if pain_model != null:
            pain_model.position = Vector3.ZERO
    if _pain_anim != null:
        if t < 4.8:
            _play_pain_anim("Idle", 0.2)
        elif t < 8.45:
            _play_pain_anim("Channel", 0.35)
        elif t < impact_time:
            _play_pain_anim("Cast", 0.2)
        elif t < impact_time + 2.4:
            _play_pain_anim("Strike", 0.1)
        else:
            _play_pain_anim("Idle", 0.4)
    if aura_outer != null and aura_inner != null:
        var pulse:float = 0.85 + 0.15 * sin(t * 2.2)
        var aura_k:float = 0.55 + 0.45 * smoothstep(0.0, 1.0, clampf(t / 5.0, 0.0, 1.0))
        if t >= impact_time:
            aura_k *= 1.0 + 0.8 * exp(-(t - impact_time) / 0.7)
        aura_outer.scale = Vector3.ONE *(11.5 * pulse * aura_k)
        aura_inner.scale = Vector3.ONE *(6.8 * pulse * aura_k)
        var mo:= aura_outer.material_override as StandardMaterial3D
        if mo != null:
            mo.albedo_color = Color(0.46, 0.24, 0.94, 0.01 + 0.014 * aura_k + 0.018 * charge)
        var mi:= aura_inner.material_override as StandardMaterial3D
        if mi != null:
            mi.albedo_color = Color(0.8, 0.64, 1.0, 0.005 + 0.01 * aura_k + 0.02 * charge)
    if light_node != null:
        light_node.light_energy = 1.5 + 0.8 * sin(t * 1.7) * 0.25 + charge * 2.6 +(1.6 if t >= impact_time else 0.0) * clampf(1.0 -(t - impact_time) / 1.2, 0.0, 1.0)
func _update_camera(dt:float) -> void:
    if camera == null:
        return
    var pc:= player_start
    var pn:= _pain_world
    var cam_pos:= Vector3.ZERO
    var target:= Vector3.ZERO
    var fov:= 55.0
    if t < 4.2:
        var u:float = clampf(t / 4.2, 0.0, 1.0)
        var s:float = smoothstep(0.0, 1.0, u)
        cam_pos = pc + Vector3(0.0, 2.1 + 0.7 * s, 6.0 + 2.8 * s)
        target = pn + Vector3(0.0, 7.0, 0.0)
        if t < 1.6:
            var k:float = smoothstep(0.0, 1.0, clampf(t / 1.6, 0.0, 1.0))
            var horizon_target:= pc + Vector3(0.0, 11.0, -36.0)
            target = horizon_target.lerp(target, k)
        fov = lerpf(58.0, 53.0, u)
    elif t < 8.4:
        var u:float = clampf((t - 4.2) / 4.2, 0.0, 1.0)
        var su:float = smoothstep(0.0, 1.0, u)
        var ang:float = lerpf(-0.55, 0.36, su)
        var rad:float = lerpf(20.5, 17.0, su)
        cam_pos = hover_pos + Vector3(sin(ang) * rad, lerpf(-15.0, -11.0, su), cos(ang) * rad)
        cam_pos.y = maxf(cam_pos.y, pc.y + 8.0)
        target = hover_pos + Vector3(0.0, 6.8, 0.0)
        fov = lerpf(43.0, 39.0, su)
    elif t < 12.8:
        var u2:float = clampf((t - 8.4) / 4.4, 0.0, 1.0)
        var su2:float = smoothstep(0.0, 1.0, u2)
        var di:float = maxf(0.0, t - impact_time)
        var pull:float = smoothstep(0.0, 1.0, clampf(di / 2.2, 0.0, 1.0))
        cam_pos = pc + Vector3(lerpf(10.0, 15.5, su2) + 5.0 * pull, lerpf(28.0, 33.0, su2) + 4.0 * pull, lerpf(46.0, 53.0, su2) + 5.0 * pull)
        target = pc + Vector3(lerpf(0.0, 0.8, su2), lerpf(29.5, 27.5, su2) - 2.0 * pull, lerpf(-16.0, -9.0, su2))
        fov = lerpf(66.0, 70.0, su2)
    else:
        var u3:float = clampf((t - 12.8) / maxf(0.1, duration - 12.8), 0.0, 1.0)
        var su3:float = smoothstep(0.0, 1.0, u3)
        cam_pos = pc + Vector3(lerpf(7.8, 4.8, su3), lerpf(11.8, 10.0, su3), lerpf(13.8, 10.8, su3))
        target = pc + Vector3(lerpf(-1.6, -2.4, su3), 2.5, lerpf(-8.0, -9.5, su3))
        fov = 55.0
    var rumble:float = 0.035 + 0.1 * charge
    if t >= impact_time:
        var di2:float = t - impact_time
        rumble = 0.9 * exp(- di2 / 0.55) + 0.22 * exp(- di2 / 2.6) + 0.03
    camera.global_position = cam_pos
    camera.look_at(target, Vector3.UP)
    camera.fov = fov
    camera.h_offset = sin(t * 79.0 + 0.7) * rumble * 0.3 + sin(t * 31.0) * rumble * 0.12
    camera.v_offset = cos(t * 67.0 + 0.3) * rumble * 0.28 + sin(t * 23.0 + 1.1) * rumble * 0.1
    if t >= impact_time:
        var di3:float = t - impact_time
        camera.rotate_object_local(Vector3(0, 0, 1), 0.016 * exp(- di3 / 0.45) * sin(di3 * 27.0))
func _update_debris(dt:float) -> void:
    if debris.is_empty():
        return
    var charge_u:float = smoothstep(0.0, 1.0, clampf((t - 2.2) / 7.0, 0.0, 1.0))
    var di:float = t - impact_time
    for d in debris:
        var node:MeshInstance3D = d["node"]
        var base:Vector3 = d["base"]
        var ph:float = float(d["phase"])
        if di < 0.0:
            node.visible = charge_u > 0.02
            var lift:float = float(d["lift"]) * charge_u
            var sway:= Vector3(sin(t * 0.9 + ph) * 0.55, 0.0, cos(t * 0.78 + ph * 1.3) * 0.55) * charge_u
            node.position = base + Vector3(0.0, lift + 0.25 * sin(t * 1.8 + ph) * charge_u, 0.0) + sway
            node.rotation += Vector3(d["spin"] as Vector3) * dt *(0.15 + charge_u * 1.6)
            var s0:Vector3 = d["scale"] as Vector3
            node.scale = s0 *(0.7 + 0.3 * charge_u)
        else:
            node.visible = di < 2.8
            if di >= 2.8:
                continue
            var dir:Vector3 = d["dir"]
            var fly:float = di * 20.0 + di * di * 7.0
            var fall:float = 0.5 * 9.0 * di * di
            var p:= node.position
            p.x = base.x + dir.x * fly + sin(di * 4.0 + ph) * 0.4
            p.z = base.z + dir.z * fly
            p.y = maxf(base.y - 0.2, base.y + float(d["lift"]) - fall *(0.4 + float(d["sink"])))
            node.position = p
            node.rotation += Vector3(d["spin"] as Vector3) * dt * 2.6
            var fade_s:float = clampf(1.0 -(di - 1.2) / 1.6, 0.0, 1.0)
            node.scale =(d["scale"] as Vector3) *(0.7 + 0.3 * fade_s)
func _update_overlay_state() -> void:
    pain_on_screen = false
    if camera != null:
        var chest:= _pain_world + Vector3(0.0, 7.6, 0.0)
        var head:= _pain_world + Vector3(0.0, 13.4, 0.0)
        var hand:= _pain_world + Vector3(1.2, 9.2, 0.45)
        if not camera.is_position_behind(chest):
            pain_on_screen = true
            pain_center_screen = camera.unproject_position(chest)
            pain_head_screen = camera.unproject_position(head)
            pain_hand_screen = camera.unproject_position(hand)
        else:
            pain_center_screen = Vector2(-99999, -99999)
            pain_head_screen = pain_center_screen
            pain_hand_screen = pain_center_screen
func _update_backdrop() -> void:
    if camera == null:
        return
    var di:float = t - impact_time
    if sky_sprite != null:
        sky_sprite.visible = t < 8.35
        if sky_sprite.visible:
            var view_dir:= - camera.global_transform.basis.z
            sky_sprite.position = camera.global_position + view_dir * 115.0 - camera.global_transform.basis.y * 2.0
            var a:float = smoothstep(0.0, 1.0, clampf((t - 0.15) / 3.2, 0.0, 1.0))
            sky_sprite.modulate = Color(1.0, 1.0, 1.0, clampf(a, 0.0, 1.0))
            var s:float = 1.0 + 0.022 * sin(t * 0.38)
            sky_sprite.scale = Vector3(s, s, s)
    if rinnegan_sprite != null:
        var eye_c:= _pain_world + Vector3(0.0, 6.8, 0.0)
        var eye_dir:= eye_c - camera.global_position
        if eye_dir.length() < 0.01:
            eye_dir = Vector3(0.0, 0.0, -1.0)
        eye_dir = eye_dir.normalized()
        rinnegan_sprite.position = eye_c + eye_dir * 26.0
        var ra:float = clampf((t - 1.4) / 2.6, 0.0, 1.0) *(0.2 + 0.26 * smoothstep(0.0, 1.0, clampf(t / 6.0, 0.0, 1.0))) + 0.24 * charge
        if di > 0.0:
            ra *= clampf(1.0 - di / 2.6, 0.0, 1.0)
        ra = clampf(ra, 0.0, 0.58)
        var rp:float = 0.92 + 0.05 * sin(t * 1.5) + 0.2 * charge
        rinnegan_sprite.scale = Vector3(rp, rp, rp)
        rinnegan_sprite.modulate = Color(0.66, 0.48, 0.95, ra)
func _do_impact() -> void:
    if _impact_done:
        return
    _impact_done = true
    if chunk_manager != null and chunk_manager.has_method("swap_to_destroyed"):
        _swapped = bool(chunk_manager.call("swap_to_destroyed"))
func _process(delta:float) -> void:
    if _finished:
        return
    t += delta
    _update_timeline(delta)
    _update_pain(delta)
    _update_camera(delta)
    _update_debris(delta)
    _update_backdrop()
    _update_overlay_state()
    if not _impact_done and t >= impact_time:
        _do_impact()
    if t >= duration:
        _finish()
func _finish() -> void:
    if _finished:
        return
    if not _impact_done:
        _do_impact()
    _finished = true
    if audio_player != null and is_instance_valid(audio_player):
        audio_player.stop()
    emit_signal("finished")
func skip_to_end() -> void:
    if _finished:
        return
    if not _impact_done:
        _do_impact()
    t = duration
    _finish()
func get_overlay() -> Control:
    return overlay
