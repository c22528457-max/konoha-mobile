extends Node
signal state_changed(state:String)
signal hero_loaded(hero_id:String, has_anim:bool)
const HERO_IDS:=["naruto", "sasuke", "sakura", "madara"]
const HERO_NAMES:={
    "naruto":"漩涡鸣人", "sasuke":"宇智波佐助", "sakura":"春野樱", "madara":"宇智波斑",
}
const MODEL_CANDIDATES:=[
    "res://assets/actors/hero_%s.glb",
    "res://assets/actors/rigged/hero_%s.glb",
    "res://assets/actors/hero_%s_rigged.glb",
]
const STATE_TOKENS:={
    "idle":["idle", "stand", "breath"],
    "walk":["walk", "walking"],
    "jog":["jog", "jogging", "walkrun", "walk_run"],
    "run":["run", "running", "sprint"],
    "jump":["jump", "air", "fall", "jump_start"],
    "attack":["attack", "punch", "strike"],
    "cast":["cast", "skill", "jutsu"],
    "ult":["ult", "ultimate", "special"],
}
const LOOP_STATES:=["idle", "walk", "jog", "run"]
const ACTION_STATES:=["attack", "cast", "ult"]
const EXPLORE_WALK_SPEED:= 5.4
const EXPLORE_SPRINT_SPEED:= 9.2
var player:Node3D = null
var hero_id:= ""
var loaded:= false
var fallback:= "paper"
var source_path:= ""
var rig:Node3D = null
var model:Node3D = null
var anim:AnimationPlayer = null
var anim_names:Array[String] =[]
var has_anim:= false
var state:= "idle"
var active_anim:= ""
var hidden_nodes:Array[String] =[]
var _lookup:Dictionary ={}
var _action_kind:= ""
var _action_left:= 0.0
var _model_tris:= 0
var _model_height:= 0.0
var _was_airborne:= false
var _jump_started_ms:= 0
var _proc_time:= 0.0
var _loco_time:= 0.0
func _ready() -> void:
    name = "ExploreHeroVisual"
    set_process(true)
func setup(p_player:Node3D) -> void:
    player = p_player
func set_hero(id:String) -> bool:
    var hid:= id if HERO_IDS.has(id) else "naruto"
    hero_id = hid
    _clear_rig()
    _action_left = 0.0
    _action_kind = ""
    state = "idle"
    _loco_time = 0.0
    active_anim = ""
    var path:= _find_model_path(hid)
    if path == "":
        fallback = "paper"
        loaded = false
        has_anim = false
        _restore_paper()
        push_warning("ExploreHero:no hero GLB for '%s' — using paper shinobi fallback" % hid)
        hero_loaded.emit(hid, false)
        return false
    var scene_res = _load_scene(path)
    if scene_res == null:
        fallback = "paper"
        loaded = false
        has_anim = false
        _restore_paper()
        push_warning("ExploreHero:failed to load %s — using paper shinobi fallback" % path)
        hero_loaded.emit(hid, false)
        return false
    source_path = path
    rig = Node3D.new()
    rig.name = "ExploreHeroRig"
    model = scene_res.instantiate() as Node3D
    if model == null:
        rig.queue_free()
        rig = null
        fallback = "paper"
        loaded = false
        _restore_paper()
        hero_loaded.emit(hid, false)
        return false
    model.name = "HeroModel"
    rig.add_child(model)
    _prepare_model(model)
    _bind_animation(model)
    if player != null and player.has_method("set_external_visual"):
        player.set_external_visual(rig)
    else:
        if player != null:
            player.add_child(rig)
            var paper = player.get("_visual")
            if paper is Node3D:
                (paper as Node3D).visible = false
    loaded = true
    has_anim = anim != null and anim_names.size() > 0
    fallback = "animated_model" if has_anim else "static_model"
    _play_state("idle", 0.0, true)
    hero_loaded.emit(hid, has_anim)
    return true
func set_hero_immediate(id:String) -> bool:
    return set_hero(id)
func trigger_action(kind:String) -> bool:
    if not loaded or not has_anim or anim == null:
        return false
    if not STATE_TOKENS.has(kind) or not ACTION_STATES.has(kind):
        return false
    var resolved:= _resolve_anim(kind)
    if resolved == "":
        return false
    if _is_airborne():
        return false
    _action_kind = kind
    _action_left = maxf(0.18, anim.get_animation(resolved).length)
    state = kind
    active_anim = ""
    _play_anim(resolved, 0.08, 1.0, true)
    state_changed.emit(state)
    return true
func get_fallback() -> String:
    return fallback
func is_animated() -> bool:
    return loaded and has_anim
func get_hero_name() -> String:
    return str(HERO_NAMES.get(hero_id, hero_id))
func get_debug_state() -> Dictionary:
    return{
        "hero_id":hero_id,
        "loaded":loaded,
        "fallback":fallback,
        "source_path":source_path,
        "has_anim":has_anim,
        "anim_player":str(anim.get_path()) if anim != null and anim.is_inside_tree() else(anim.name if anim != null else ""),
        "anim_names":anim_names.duplicate(),
        "state":state,
        "active_anim":active_anim,
        "hidden_nodes":hidden_nodes.duplicate(),
        "tris":_model_tris,
        "height_m":_model_height,
        "action_left":_action_left,
    }
func _find_model_path(hid:String) -> String:
    for pattern in MODEL_CANDIDATES:
        var p:String = pattern % hid
        if ResourceLoader.exists(p):
            return p
    return ""
func _load_scene(path:String):
    var res = load(path)
    if res is PackedScene:
        return res
    return null
func _prepare_model(root:Node3D) -> void:
    _model_tris = 0
    _model_height = 0.0
    hidden_nodes.clear()
    var aabb:= AABB()
    var have_aabb:= false
    for node in _collect_meshes(root):
        var mi:= node as MeshInstance3D
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        mi.extra_cull_margin = 2.0
        if mi.mesh != null:
            for s in mi.mesh.get_surface_count():
                var arrays:= mi.mesh.surface_get_arrays(s)
                if arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null:
                    _model_tris +=(arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
                elif arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] != null:
                    _model_tris +=(arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
    var root_xf:= root.global_transform if root.is_inside_tree() else root.transform
    for node in root.find_children("*", "MeshInstance3D", true, false):
        var mi2:= node as MeshInstance3D
        var nm:= String(mi2.name)
        if nm.to_lower().contains("susanooarms"):
            mi2.visible = false
            hidden_nodes.append(nm)
            continue
        if mi2.mesh != null and hidden_nodes.find(nm) < 0:
            var a:AABB = mi2.get_aabb()
            if a.size.length() > 0.001:
                aabb = a if not have_aabb else aabb.merge(a)
                have_aabb = true
    if have_aabb:
        _model_height = aabb.size.y
func _collect_meshes(root:Node) -> Array:
    var out:Array =[]
    if root is MeshInstance3D:
        out.append(root)
    for child in root.get_children():
        out.append_array(_collect_meshes(child))
    return out
func _bind_animation(root:Node3D) -> void:
    anim = null
    anim_names.clear()
    _lookup.clear()
    var players:Array =[]
    for node in root.find_children("*", "AnimationPlayer", true, false):
        if node is AnimationPlayer:
            players.append(node)
    for p in players:
        var ap:= p as AnimationPlayer
        var names:Array[String] =[]
        for n in ap.get_animation_list():
            var s:= String(n)
            if s == "" or s.to_upper() == "RESET":
                continue
            names.append(s)
        if names.size() > 0:
            anim = ap
            anim_names = names
            break
    if anim == null:
        return
    for n in anim_names:
        var key:= n.to_lower()
        _lookup[key] = n
        var base:= key.get_slice("|", key.get_slice_count("|") - 1).strip_edges()
        if not _lookup.has(base):
            _lookup[base] = n
    for st in LOOP_STATES:
        var resolved:= _resolve_anim(st)
        if resolved != "":
            var a:= anim.get_animation(resolved)
            if a != null:
                a.loop_mode = Animation.LOOP_LINEAR
    for st in["jump", "attack", "cast", "ult"]:
        var resolved2:= _resolve_anim(st)
        if resolved2 != "":
            var a2:= anim.get_animation(resolved2)
            if a2 != null:
                a2.loop_mode = Animation.LOOP_NONE
func _resolve_anim(state_name:String) -> String:
    if anim == null or _lookup.is_empty():
        return ""
    var tokens:Array = STATE_TOKENS.get(state_name, [])
    for token in tokens:
        var t:= String(token)
        if _lookup.has(t):
            return String(_lookup[t])
    for token in tokens:
        var t2:= String(token)
        for n in anim_names:
            var base:= n.to_lower().get_slice("|", n.get_slice_count("|") - 1).strip_edges()
            if base == t2:
                return n
    for token in tokens:
        var t3:= String(token)
        if t3.length() < 3:
            continue
        for n in anim_names:
            var low:= n.to_lower()
            var base2:= low.get_slice("|", low.get_slice_count("|") - 1)
            if base2.begins_with(t3 + "_") or base2.ends_with("_" + t3) or base2.find(t3) >= 0:
                return n
    return ""
func _restore_paper() -> void:
    if player != null and player.has_method("clear_external_visual"):
        player.clear_external_visual()
    elif rig != null and is_instance_valid(rig):
        rig.queue_free()
        var paper = player.get("_visual") if player != null else null
        if paper is Node3D:
            (paper as Node3D).visible = true
    rig = null
    model = null
    anim = null
    anim_names.clear()
    _lookup.clear()
func _clear_rig() -> void:
    if player != null and is_instance_valid(player) and player.has_method("clear_external_visual"):
        player.clear_external_visual()
    elif rig != null and is_instance_valid(rig):
        rig.queue_free()
    rig = null
    model = null
    anim = null
    anim_names.clear()
    _lookup.clear()
    loaded = false
    has_anim = false
    hidden_nodes.clear()
    source_path = ""
func clear() -> void:
    _clear_rig()
    fallback = "paper"
    state = "idle"
    _loco_time = 0.0
    active_anim = ""
    _action_left = 0.0
func _is_airborne() -> bool:
    if player == null or not is_instance_valid(player):
        return false
    var a = player.get("_airborne")
    return bool(a) if a != null else false
func _player_speed() -> float:
    if player is CharacterBody3D:
        var v:Vector3 =(player as CharacterBody3D).velocity
        return Vector2(v.x, v.z).length()
    return 0.0
func _player_max_speed() -> float:
    var sprinting:= false
    if player != null and is_instance_valid(player):
        var s = player.get("sprinting")
        if s != null:
            sprinting = bool(s)
    return EXPLORE_SPRINT_SPEED if sprinting else EXPLORE_WALK_SPEED
func _desired_state() -> String:
    if player == null or not is_instance_valid(player):
        return "idle"
    if _is_airborne():
        return "jump"
    var speed:= _player_speed()
    var move_blend:= 0.0
    var mb = player.get("_move_blend")
    if mb != null:
        move_blend = float(mb)
    if speed <= 0.65 or move_blend <= 0.25:
        return "idle"
    var ratio:= clampf(speed / _player_max_speed(), 0.0, 1.0)
    if _loco_time < 0.16:
        return "walk"
    if _loco_time < 0.34:
        return "jog" if(ratio >= 0.3 or speed > 1.6) else "walk"
    var run_thr:= 0.62 if state == "run" else 0.7
    var jog_thr:= 0.26 if state == "jog" else 0.34
    if ratio >= run_thr:
        return "run"
    if ratio >= jog_thr:
        return "jog"
    return "walk"
func _process(delta:float) -> void:
    _proc_time += delta
    if _action_left > 0.0:
        _action_left = maxf(0.0, _action_left - delta)
    if player == null or not is_instance_valid(player):
        return
    var airborne:= _is_airborne()
    if airborne and not _was_airborne:
        _action_left = 0.0
        _action_kind = ""
        _jump_started_ms = Time.get_ticks_msec()
    _was_airborne = airborne
    var spd_now:= _player_speed()
    var mb_now = player.get("_move_blend")
    var moving_now:= spd_now > 0.65 and(float(mb_now) > 0.25 if mb_now != null else true)
    if moving_now:
        _loco_time += delta
    else:
        _loco_time = 0.0
    var desired:= _desired_state()
    if _action_left > 0.0 and not airborne and _action_kind != "":
        desired = _action_kind
    if desired != state:
        var old_state:= state
        state = desired
        var loco_states:=["walk", "jog", "run"]
        var crossfade:= 0.2 if(loco_states.has(old_state) and loco_states.has(desired)) else 0.14
        _play_state(state, crossfade, false)
        state_changed.emit(state)
    elif loaded and has_anim:
        _update_speed_scale()
        if state == "jump" and active_anim == "":
            _play_state("jump", 0.1, false)
func _play_state(st:String, blend:float, force:bool) -> void:
    if not loaded or not has_anim or anim == null:
        return
    var resolved:= _resolve_anim(st)
    if resolved == "":
        if st == "jump":
            resolved = _resolve_anim("run")
            if resolved == "":
                resolved = _resolve_anim("jog")
            if resolved == "":
                resolved = _resolve_anim("walk")
            if resolved == "":
                resolved = _resolve_anim("idle")
        elif st == "jog":
            resolved = _resolve_anim("walk")
            if resolved == "":
                resolved = _resolve_anim("run")
        elif st == "idle":
            resolved = _resolve_anim("walk")
        if resolved == "":
            return
    _play_anim(resolved, blend, 1.0, force)
    _update_speed_scale()
func _run_blend_snapshot() -> float:
    if player == null or not is_instance_valid(player):
        return 0.0
    var rb = player.get("_run_blend")
    return float(rb) if rb != null else 0.0
func _play_anim(name_str:String, blend:float, speed:float, force:bool) -> void:
    if anim == null or name_str == "" or not anim.has_animation(name_str):
        return
    var cycles:=["Walk", "Jog", "Run"]
    var old_anim:= active_anim
    var phase_sync:bool =(not force) and cycles.has(old_anim) and cycles.has(name_str) and old_anim != name_str and anim.has_animation(old_anim) and anim.is_playing()
    var phase:= 0.0
    if phase_sync:
        var old_len:= anim.get_animation(old_anim).length
        if old_len > 0.01:
            phase = fposmod(anim.current_animation_position, old_len) / old_len
    var is_same:= active_anim == name_str and anim.is_playing()
    if force or not is_same:
        if force:
            anim.stop()
        anim.play(name_str, blend)
        if phase_sync:
            var new_len:= anim.get_animation(name_str).length
            if new_len > 0.01:
                anim.seek(phase * new_len, true)
        active_anim = name_str
    anim.speed_scale = speed
func _update_speed_scale() -> void:
    if anim == null or active_anim == "":
        return
    var speed:= _player_speed()
    match state:
        "walk":
            anim.speed_scale = clampf(speed / 1.6, 0.7, 1.35)
        "jog":
            anim.speed_scale = clampf(speed / 3.2, 0.72, 1.35)
        "run":
            anim.speed_scale = clampf(speed / 5.0, 0.8, 1.4)
        "jump":
            anim.speed_scale = 1.0
        _:
            anim.speed_scale = 1.0
