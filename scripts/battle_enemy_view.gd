extends Node3D
var view_type:= ""
var is_boss:= false
var is_minion:= false
var scene_root:Node3D = null
var meshes:Array[MeshInstance3D] =[]
var anim_player:AnimationPlayer = null
var base_scale:= 1.0
var size_scale:= 1.0
var tint_color:= Color.WHITE
var tint_strength:= 0.0
var _mat_entries:Array[Dictionary] =[]
var _mats_ready:= false
var _stealth_alpha:= 1.0
var _stealthed:= false
var _flash_t:= 0.0
var _flash_dur:= 0.08
var _flash_color:= Color(1.0, 1.0, 1.0)
var _overlay_mode:= 0
var _flash_mat:StandardMaterial3D = null
var _paralyzed:= false
var _spawn_t:= 0.0
var _spawn_dur:= 0.2
var _dying_t:= -1.0
var _die_dur:= 0.24
var _move_phase:= 0.0
var _moving:= false
var _yaw:= 0.0
var _is_chameleon:= false
var _hover_base:= 0.0
var _is_boss_aura:= false
var _aura:MeshInstance3D = null
var _aura_mat:StandardMaterial3D = null
var _aura_base_scale:= 1.0
var _aura_phase:= 0.0
var _time:= 0.0
var _hit_wobble:= 0.0
var _extra_y:= 0.0
var _active:= false
const PAIN_RIG_ACTORS:=["pain_deva", "pain_asura", "pain_preta"]
const PAIN_STATIC_ACTORS:=["pain_human", "pain_hell", "pain_animal"]
var _pain_actor:= false
var _pain_static:= false
var _pain_model_root:Node3D = null
var _pain_anim:AnimationPlayer = null
var _pain_anim_return:= -1.0
var _pain_pose_kind:= ""
var _pain_pose_t:= 0.0
var _pain_pose_dur:= 0.0
var _pain_pose_rx:= 0.0
var _pain_pose_py:= 0.0
var _pain_pose_pz:= 0.0
var _pain_walk_phase:= 0.0
var _empowered:= false
var _aura_color_override:= Color(0.0, 0.0, 0.0, 0.0)
func setup(p_scene:PackedScene, p_type:String, p_boss:bool, p_tint:Color, p_tint_strength:float,
        p_scale:float, p_minion:bool = false, p_radius_m:float = 0.6) -> void:
    view_type = p_type
    is_boss = p_boss
    is_minion = p_minion
    base_scale = p_scale
    tint_color = p_tint
    tint_strength = p_tint_strength
    _is_chameleon = p_type == "chameleon"
    _hover_base =(0.22 * p_scale + 0.16) if _is_chameleon else 0.0
    _pain_actor = is_boss and PAIN_RIG_ACTORS.has(p_type)
    _pain_static = is_boss and PAIN_STATIC_ACTORS.has(p_type)
    if p_scene != null:
        scene_root = p_scene.instantiate() as Node3D
        if scene_root != null:
            scene_root.name = "Model"
            add_child(scene_root)
            _collect_meshes(scene_root)
    if _pain_actor:
        var rig_top:Node3D = scene_root.find_child("Sketchfab_model", true, false) as Node3D if scene_root != null else null
        if rig_top == null and scene_root != null:
            rig_top = scene_root.get_child(0) as Node3D
        if rig_top != null:
            rig_top.rotation = Vector3(rig_top.rotation.x, rig_top.rotation.y + PI, rig_top.rotation.z)
            rig_top.scale = Vector3(2.0, 2.0, 2.0)
        var pain_aps:= scene_root.find_children("*", "AnimationPlayer", true, false) if scene_root != null else[]
        if not pain_aps.is_empty():
            _pain_anim = pain_aps[0] as AnimationPlayer
            _setup_pain_animations()
    elif _pain_static and scene_root != null:
        for ch in scene_root.get_children():
            if ch is Node3D:
                _pain_model_root = ch as Node3D
                break
        var static_aps:= scene_root.find_children("*", "AnimationPlayer", true, false)
        if not static_aps.is_empty():
            _pain_anim = static_aps[0] as AnimationPlayer
            _setup_pain_animations()
    if scene_root != null:
        var aps:= scene_root.find_children("*", "AnimationPlayer", true, false)
        if not aps.is_empty():
            anim_player = aps[0] as AnimationPlayer
            if anim_player != null and _is_chameleon:
                var anim_name:= "Ability" if is_boss else "Swim"
                var list:= anim_player.get_animation_list()
                if not list.has(anim_name) and list.size() > 0:
                    anim_name = str(list[0])
                if list.has(anim_name):
                    var anim:= anim_player.get_animation(anim_name)
                    if anim != null:
                        anim.loop_mode = Animation.LOOP_LINEAR
                    anim_player.speed_scale = 1.15 if is_boss else 1.4
                    anim_player.play(anim_name)
                    anim_player.seek(randf() * maxf(0.05, anim.length if anim != null else 1.0), true)
    _mats_ready = false
    _prepare_materials()
    for m in meshes:
        m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if is_boss else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    _flash_mat = StandardMaterial3D.new()
    _flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    _flash_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.85)
    _flash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    _flash_mat.no_depth_test = false
    if is_boss and p_tint_strength > 0.0:
        _build_aura(p_tint, p_radius_m)
    visible = false
    _dying_t = -1.0
    _active = false
func _collect_meshes(node:Node) -> void:
    if node is MeshInstance3D:
        meshes.append(node as MeshInstance3D)
    for ch in node.get_children():
        _collect_meshes(ch)
func _setup_pain_animations() -> void:
    if _pain_anim == null:
        return
    var names:= _pain_anim.get_animation_list()
    for nm in["Idle", "Channel", "Walk"]:
        if names.has(nm):
            var a:= _pain_anim.get_animation(nm)
            if a != null:
                a.loop_mode = Animation.LOOP_LINEAR
    for nm2 in["Cast", "Strike"]:
        if names.has(nm2):
            var a2:= _pain_anim.get_animation(nm2)
            if a2 != null:
                a2.loop_mode = Animation.LOOP_NONE
    if names.has("Idle"):
        _pain_anim.play("Idle")
    _pain_anim_return = -1.0
    _pain_pose_kind = ""
func _play_pain_anim(nm:String, return_after:float = -1.0) -> void:
    if _pain_anim == null or not _pain_anim.is_inside_tree():
        return
    if not _pain_anim.get_animation_list().has(nm):
        return
    if _pain_anim.current_animation == nm and nm in["Idle", "Channel"]:
        _pain_anim_return = return_after
        return
    _pain_anim.stop()
    _pain_anim.play(nm)
    _pain_anim_return = return_after
func pain_trigger(skill:String, data:Dictionary ={}) -> void:
    if not _pain_actor and not _pain_static:
        return
    if _pain_actor:
        match skill:
            "asura_charge":
                _play_pain_anim("Cast", 99.0)
            "asura_barrage":
                _play_pain_anim("Strike", 0.68)
            "preta_charge":
                _play_pain_anim("Cast", 99.0)
            "preta_absorb_start":
                _play_pain_anim("Channel", float(data.get("duration", 3.0)) + 0.4)
            "preta_absorb_end":
                _play_pain_anim("Idle", -1.0)
            "shinra_charge":
                _play_pain_anim("Cast", 99.0)
            "shinra_release":
                _play_pain_anim("Strike", 0.7)
        return
    match skill:
        "human_soul_charge":
            _start_static_pose("charge", 0.11, 0.03, 0.02, 0.85)
        "human_soul_hit":
            _start_static_pose("strike", -0.32, 0.02, -0.34, 0.5)
        "naraka_charge":
            _start_static_pose("charge", 0.16, 0.11, 0.06, 1.25)
        "naraka_hit":
            _start_static_pose("strike", -0.36, 0.02, -0.24, 0.58)
        "entourage":
            _start_static_pose("summon", -0.12, 0.16, 0.0, 0.55)
        "animal_summon":
            _start_static_pose("summon", -0.08, 0.13, 0.0, 0.42)
func _start_static_pose(kind:String, rx:float, py:float, pz:float, dur:float) -> void:
    _pain_pose_kind = kind
    _pain_pose_rx = rx
    _pain_pose_py = py
    _pain_pose_pz = pz
    _pain_pose_t = 0.0
    _pain_pose_dur = maxf(0.05, dur)
func set_empowered(on:bool) -> void:
    if _empowered == on:
        return
    _empowered = on
    if on:
        if _aura == null:
            _build_aura(Color("#ffb347"), 0.55)
        _aura_color_override = Color("#ffb347")
        if _aura != null:
            _aura_mat.albedo_color = Color(1.0, 0.7, 0.28, 0.62)
            _aura.visible = true
    else:
        _aura_color_override = Color(0.0, 0.0, 0.0, 0.0)
        if _aura != null and not is_boss:
            _aura.visible = false
func _prepare_materials() -> void:
    if _mats_ready:
        return
    _mats_ready = true
    _mat_entries.clear()
    var need_tint:= tint_strength > 0.0
    var need_alpha:= _is_chameleon
    if not need_tint and not need_alpha:
        return
    for m in meshes:
        var mi:= m as MeshInstance3D
        if mi.mesh == null:
            continue
        var sc:= mi.mesh.get_surface_count()
        for si in sc:
            var mat = mi.get_active_material(si)
            if mat == null:
                continue
            var dup = mat.duplicate()
            if dup is BaseMaterial3D:
                var bm:= dup as BaseMaterial3D
                var base_col:= bm.albedo_color
                if need_tint:
                    var mul:= Color(1, 1, 1, 1).lerp(tint_color, clampf(tint_strength, 0.0, 1.0))
                    bm.albedo_color = Color(base_col.r * mul.r, base_col.g * mul.g, base_col.b * mul.b, base_col.a)
                    if is_boss or is_minion:
                        bm.emission_enabled = true
                        bm.emission = Color(tint_color.r, tint_color.g, tint_color.b)
                        bm.emission_energy_multiplier =(0.22 * clampf(tint_strength / 0.62, 0.22, 1.0)) if is_boss else 0.35
                if need_alpha:
                    bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
                _mat_entries.append({"mat":bm, "base":bm.albedo_color})
                mi.set_surface_override_material(si, bm)
    _stealth_alpha = 1.0
    _apply_stealth_alpha(1.0)
func _apply_stealth_alpha(a:float) -> void:
    if not _is_chameleon:
        return
    for ent in _mat_entries:
        var bm:BaseMaterial3D = ent["mat"]
        var base:Color = ent["base"]
        bm.albedo_color = Color(base.r, base.g, base.b, base.a * a)
func _build_aura(color:Color, radius_m:float) -> void:
    var torus:= TorusMesh.new()
    torus.inner_radius = 0.82
    torus.outer_radius = 1.0
    torus.rings = 40
    torus.ring_segments = 6
    _aura_mat = StandardMaterial3D.new()
    _aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _aura_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    _aura_mat.albedo_color = Color(color.r, color.g, color.b, 0.55)
    _aura_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    _aura = MeshInstance3D.new()
    _aura.name = "BossAura"
    _aura.mesh = torus
    _aura.material_override = _aura_mat
    _aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _aura.position = Vector3(0.0, 0.07, 0.0)
    _aura_base_scale = maxf(1.1, radius_m * 2.0 + 0.25)
    _aura.scale = Vector3(_aura_base_scale, 1.0, _aura_base_scale)
    add_child(_aura)
func acquire(world_pos:Vector3, yaw:float) -> void:
    _active = true
    visible = true
    _dying_t = -1.0
    _spawn_t = 0.0
    _spawn_dur = 0.22
    _flash_t = 0.0
    _overlay_mode = -1
    _clear_overlay()
    _paralyzed = false
    _stealthed = false
    _stealth_alpha = 1.0
    _move_phase = randf() * TAU
    _time = randf() * 10.0
    _hit_wobble = 0.0
    _extra_y = 0.0
    size_scale = 1.0
    _empowered = false
    _aura_color_override = Color(0.0, 0.0, 0.0, 0.0)
    _pain_pose_kind = ""
    _pain_pose_t = 0.0
    _pain_pose_dur = 0.0
    _pain_anim_return = -1.0
    global_position = world_pos
    _yaw = yaw
    rotation = Vector3(0.0, yaw, 0.0)
    _apply_scale(1.0)
    _apply_stealth_alpha(1.0)
    _clear_overlay()
    if scene_root != null:
        scene_root.position = Vector3(0.0, _hover_base, 0.0)
        scene_root.rotation = Vector3.ZERO
    if _pain_model_root != null:
        _pain_model_root.position = Vector3.ZERO
        _pain_model_root.rotation = Vector3.ZERO
    if _pain_actor:
        _play_pain_anim("Idle", -1.0)
    if anim_player != null and anim_player.is_inside_tree():
        anim_player.play()
    if _aura != null:
        _aura.visible = is_boss
        _aura.rotation.y = randf() * TAU
func wake() -> void:
    visible = _active
func die_pop() -> void:
    if _dying_t < 0.0:
        _dying_t = 0.0
func is_dying() -> bool:
    return _dying_t >= 0.0
func release() -> void:
    _active = false
    visible = false
    _dying_t = -1.0
    _paralyzed = false
    _stealthed = false
    _clear_overlay()
    if anim_player != null:
        anim_player.stop()
    if _pain_anim != null:
        _pain_anim.stop()
    _pain_pose_kind = ""
    _pain_pose_t = 0.0
    _pain_pose_dur = 0.0
    _pain_anim_return = -1.0
    _empowered = false
    _aura_color_override = Color(0.0, 0.0, 0.0, 0.0)
    if _pain_model_root != null:
        _pain_model_root.position = Vector3.ZERO
        _pain_model_root.rotation = Vector3.ZERO
    if _aura != null:
        _aura.visible = false
    position = Vector3(0.0, -999.0, 0.0)
func flash(color:Color = Color(1, 1, 1), dur:float = 0.08) -> void:
    _flash_color = color
    _flash_t = maxf(_flash_t, dur)
    _flash_dur = maxf(0.01, dur)
    _hit_wobble = 0.18
func set_stealth(on:bool) -> void:
    _stealthed = on
func set_paralyzed(on:bool) -> void:
    _paralyzed = on
func _clear_overlay() -> void:
    if _overlay_mode == 0:
        return
    _overlay_mode = 0
    if DisplayServer.get_name() == "headless":
        return
    for m in meshes:
        m.material_overlay = null
func _apply_overlay(mode:int, color:Color) -> void:
    if _flash_mat != null:
        _flash_mat.albedo_color = color
    if _overlay_mode == mode:
        return
    _overlay_mode = mode
    if DisplayServer.get_name() == "headless":
        return
    for m in meshes:
        m.material_overlay = _flash_mat if mode != 0 else null
func _apply_scale(spawn_k:float) -> void:
    var s:= base_scale * size_scale * spawn_k
    if scene_root != null:
        scene_root.scale = Vector3(s, s, s)
func tick(dt:float, world_pos:Vector3, yaw:float, moving:bool, stealthed:bool, paralyzed:bool) -> bool:
    if not _active:
        return false
    _time += dt
    _stealthed = stealthed
    _paralyzed = paralyzed
    if _dying_t >= 0.0:
        _dying_t += dt
        var dtk:= clampf(_dying_t / _die_dur, 0.0, 1.0)
        _apply_scale(maxf(0.001, 1.0 - dtk))
        if scene_root != null:
            scene_root.rotation.y = dtk * 1.4
        _extra_y = dtk * 0.35
        global_position = Vector3(world_pos.x, world_pos.y + _extra_y, world_pos.z)
        if dtk >= 1.0:
            release()
            return false
        return true
    _spawn_t = minf(_spawn_dur, _spawn_t + dt)
    var st:= clampf(_spawn_t / _spawn_dur, 0.0, 1.0)
    var spawn_k:= 0.35 + 0.65 *(1.0 - pow(1.0 - st, 3.0))
    if moving:
        _yaw = lerp_angle(_yaw, yaw, 1.0 - exp(-11.0 * dt))
    else:
        _yaw = lerp_angle(_yaw, yaw, 1.0 - exp(-5.0 * dt))
    rotation = Vector3(0.0, _yaw, 0.0)
    _move_phase += dt *(8.5 if moving else 2.1)
    _moving = moving
    _apply_scale(spawn_k)
    var bob:= 0.0
    var tilt_x:= 0.0
    var tilt_z:= 0.0
    if scene_root != null:
        if _is_chameleon:
            bob = sin(_time * 1.9) * 0.07
            tilt_z = sin(_time * 1.3) * 0.06
            tilt_x = -0.06 if moving else 0.0
        elif moving:
            bob = absf(sin(_move_phase)) * 0.085
            tilt_x = -0.09 + sin(_move_phase * 2.0) * 0.03
            tilt_z = sin(_move_phase) * 0.055
        else:
            bob = sin(_time * 2.2) * 0.025
            tilt_x = sin(_time * 1.7) * 0.012
        if _paralyzed:
            tilt_z += sin(_time * 47.0) * 0.055
            tilt_x += 0.05
        if _hit_wobble > 0.0:
            _hit_wobble = maxf(0.0, _hit_wobble - dt)
            var hk:= sin((_hit_wobble / 0.18) * PI)
            tilt_x += 0.26 * hk
            bob += 0.05 * hk
        if _pain_static and _pain_anim == null and moving:
            _pain_walk_phase += dt * 6.2
            bob += absf(sin(_pain_walk_phase)) * 0.085
            tilt_x += -0.07
            tilt_z += sin(_pain_walk_phase) * 0.085
        var hover:= _hover_base if _is_chameleon else 0.0
        scene_root.position = Vector3(0.0, hover + bob, 0.0)
        scene_root.rotation = Vector3(tilt_x, 0.0, tilt_z)
    if _pain_actor and _pain_anim != null and _pain_anim_return > 0.0:
        _pain_anim_return -= dt
        if _pain_anim_return <= 0.0:
            _pain_anim_return = -1.0
            if _pain_anim.current_animation != "Idle":
                _pain_anim.play("Idle")
    if _pain_anim != null and _pain_anim_return <= 0.0 and _pain_pose_kind == "":
        var want_pain:= "Walk" if moving else "Idle"
        if _pain_anim.get_animation_list().has(want_pain):
            if _pain_anim.current_animation != want_pain:
                _pain_anim.play(want_pain, 0.18)
            _pain_anim.speed_scale = 0.95 if want_pain == "Walk" else 1.0
    if _pain_static and _pain_model_root != null:
        var pose_e:= 0.0
        if _pain_pose_kind != "" and _pain_pose_dur > 0.0:
            _pain_pose_t += dt
            var pk:= clampf(_pain_pose_t / _pain_pose_dur, 0.0, 1.0)
            if _pain_pose_kind == "charge":
                pose_e = minf(1.0, pk / 0.32) *(1.0 - smoothstep(0.82, 1.0, pk))
            else:
                pose_e = pow(sin(pk * PI), 0.72)
            if pk >= 1.0:
                _pain_pose_kind = ""
        _pain_model_root.rotation = Vector3(_pain_pose_rx * pose_e, 0.0, 0.0)
        _pain_model_root.position = Vector3(0.0, _pain_pose_py * pose_e, _pain_pose_pz * pose_e)
    global_position = Vector3(world_pos.x, world_pos.y, world_pos.z)
    var target_a:= 0.16 if stealthed else 1.0
    _stealth_alpha = move_toward(_stealth_alpha, target_a, dt * 3.2)
    if _is_chameleon:
        _apply_stealth_alpha(_stealth_alpha)
    if _flash_t > 0.0:
        _flash_t = maxf(0.0, _flash_t - dt)
        var fk:= clampf(_flash_t / _flash_dur, 0.0, 1.0)
        var fc:= _flash_color
        _apply_overlay(1, Color(fc.r, fc.g, fc.b, 0.25 + 0.6 * fk))
    elif paralyzed:
        var pk:= 0.25 + 0.15 *(0.5 + 0.5 * sin(_time * 26.0))
        _apply_overlay(2, Color(0.45, 0.72, 1.0, pk))
    else:
        _clear_overlay()
    if _aura != null and _aura.visible:
        _aura_phase += dt
        var pulse:= 1.0 + 0.08 * sin(_aura_phase * 3.0)
        _aura.scale = Vector3(_aura_base_scale * pulse, 1.0, _aura_base_scale * pulse)
        _aura.rotation.y += dt * 0.9
        if _aura_mat != null:
            var ac:= _aura_color_override if _aura_color_override.a > 0.0 else tint_color
            _aura_mat.albedo_color = Color(ac.r, ac.g, ac.b, 0.42 + 0.22 *(0.5 + 0.5 * sin(_aura_phase * 3.0)))
        _aura.position.y = 0.07
    return true
