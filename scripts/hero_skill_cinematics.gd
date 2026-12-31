extends Node3D
const MAX_FX_CHILDREN:= 280
const OVERLAY_LAYER:= 24
const PX2M:= 0.025
const TAU_F:= TAU
const ALPHA_STEPS:= 8.0
var _to_world:Callable
var _player:Node3D
var _camera_rig:Node3D
var _built:= false
var _clock:= 0.0
var _rng:= RandomNumberGenerator.new()
var _fx_root:Node3D
var _overlay_layer:CanvasLayer
var _overlay:Overlay
var _mesh_cache:Dictionary ={}
var _mat_cache:Dictionary ={}
var _tex_cache:Dictionary ={}
var _rings:Array =[]
var _flashes:Array =[]
var _sprites:Array =[]
var _orbs:Array =[]
var _beams:Array =[]
var _decals:Array =[]
var _arcs:Array =[]
var _lines:Array =[]
var _rasengan:Dictionary ={}
var _fireball:Dictionary ={}
var _fireball_done_until:= -1.0
var _kirin:Dictionary ={}
var _sakura:Dictionary ={}
var _slam:Dictionary ={}
var _meteor:Dictionary ={}
var _dash:Dictionary ={}
const HALF_SUSANOO_PATH:= "res://assets/actors/perfect_susanoo.glb"
const HALF_SUSANOO_SINK:= 3.38
const HALF_SUSANOO_YAW_OFFSET:= -26.0
const HALF_SUSANOO_SCALE:= 1.5
const HALF_SUSANOO_BACK:= 0.3
const METEOR_IMPACT_FWD:= 16.0
const METEOR_IMPACT_RIGHT:= 0.0
var _half_scene:PackedScene = null
var _half_scene_checked:= false
var _half_scene_ok:= false
var _half_anims:Array[String] =[]
var _half_model_mat:StandardMaterial3D = null
var _half_model_glow_mat:StandardMaterial3D = null
var _debris:Array =[]
var _last_hit_fx:= -10.0
var _cam_pos_now:= Vector3(0.0, 11.0, 11.0)
var _cam_active:= false
var _cam_base:Dictionary ={}
var _cam_t:= 0.0
var _cam_end_left:= 0.0
var _cam_push:= 1.0
var _cam_shake:= 0.0
var _cam_fov:= 0.0
var _cam_pitch:= 0.0
func _ready() -> void:
    _ensure_built()
func setup(to_world:Callable, player:Node3D, camera_rig:Node3D) -> void:
    _to_world = to_world
    _player = player
    _camera_rig = camera_rig
    _ensure_built()
func has_half_susanoo_model_active() -> bool:
    if not _slam.is_empty():
        var hs = _slam.get("half", {})
        if hs is Dictionary and not(hs as Dictionary).is_empty():
            var hr =(hs as Dictionary).get("root")
            if hr != null and is_instance_valid(hr) and(hr as Node3D).visible:
                return true
    if not _meteor.is_empty():
        var hm = _meteor.get("half", {})
        if hm is Dictionary and not(hm as Dictionary).is_empty():
            var hr2 =(hm as Dictionary).get("root")
            if hr2 != null and is_instance_valid(hr2) and(hr2 as Node3D).visible:
                return true
    return false
func handle_event(kind:String, data:Dictionary) -> void:
    _ensure_built()
    match kind:
        "attack":
            _on_attack(data)
        "skill":
            _on_skill(data)
        "ult":
            _on_ult(data)
        "dash_hit":
            _on_dash_hit(data)
        "sakura_ult_hit":
            _on_sakura_ult_hit(data)
        "revive":
            _on_revive(data)
        "hit":
            _on_hit(data)
        "player_hurt":
            _on_player_hurt(data)
        "explosion":
            _on_explosion(data)
        "clone_spawn":
            _on_clone_spawn(data)
        "meteor_crack":
            _on_meteor_crack(data)
        "meteor_end":
            _end_meteor()
        _:
            pass
func tick(dt:float) -> void:
    _ensure_built()
    dt = clampf(dt, 0.0, 0.1)
    if dt <= 0.0:
        return
    _clock += dt
    _cam_pos_now = _refresh_cam_pos()
    _update_camera(dt)
    _update_sequences(dt)
    _update_rings(dt)
    _update_flashes(dt)
    _update_sprites(dt)
    _update_beams(dt)
    _update_decals(dt)
    _update_arcs(dt)
    _update_lines(dt)
    _update_orbs(dt)
    _update_debris(dt)
    if _overlay != null:
        _overlay.tick(dt)
func clear_all() -> void:
    _ensure_built()
    _cleanup_rasengan()
    _cleanup_fireball()
    _cleanup_kirin()
    _cleanup_sakura()
    _cleanup_slam()
    _cleanup_meteor()
    _cleanup_dash()
    _free_debris()
    for node in _fx_root.get_children():
        node.queue_free()
    for key in["_rings", "_flashes", "_sprites", "_orbs", "_beams", "_decals", "_arcs", "_lines"]:
        pass
    _rings.clear()
    _flashes.clear()
    _sprites.clear()
    _orbs.clear()
    _beams.clear()
    _decals.clear()
    _arcs.clear()
    _lines.clear()
    _last_hit_fx = -10.0
    _cam_pos_now = Vector3(0.0, 11.0, 11.0)
    _restore_camera()
    if _overlay != null:
        _overlay.reset_all()
func _exit_tree() -> void:
    _restore_camera()
func _on_attack(data:Dictionary) -> void:
    var style:= str(data.get("style", ""))
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var fv = data.get("facing", Vector2(1.0, 0.0))
    var facing:= Vector2(1.0, 0.0)
    if fv is Vector2 and(fv as Vector2).length() > 0.001:
        facing =(fv as Vector2).normalized()
    var targets:Array =[]
    if data.get("targets", []) is Array:
        targets = data.get("targets", [])
    match style:
        "rasengan":
            _fx_rasengan_attack(data, pos_px, facing, targets)
        "chidori":
            _fx_chidori_attack(data, pos_px, facing, targets)
        "punch":
            _fx_sakura_punch(data, pos_px, facing, targets)
        "madara_arm_sweep":
            _fx_arm_sweep(data, pos_px, facing)
        "madara_blade_fan":
            _fx_blade_fan(data, pos_px, facing, targets)
        "swing":
            _fx_swing(pos_px, facing)
        "sakura_throw":
            _fx_throw(pos_px, facing)
        _:
            pass
func _on_skill(data:Dictionary) -> void:
    match str(data.get("skill", "")):
        "shadow_clones":
            _fx_shadow_clones(data)
        "fireball":
            _fx_fireball(data)
        "sakura_dash":
            _fx_sakura_dash(data)
        "half_slam":
            _fx_half_slam(data)
        "susanoo_slash":
            _fx_susanoo_slash(data)
        _:
            pass
func _on_ult(data:Dictionary) -> void:
    match str(data.get("skill", "")):
        "big_rasengan":
            _fx_big_rasengan(data)
        "kirin":
            _fx_kirin(data)
        "serious_punch":
            _fx_sakura_ult(data)
        "susanoo":
            _fx_susanoo_activation(data)
        "meteor":
            _fx_meteor(data)
        _:
            pass
func _on_dash_hit(data:Dictionary) -> void:
    var w:= _world(_v2(data, "pos", Vector2.ZERO))
    _spawn_flash(w + Vector3(0.0, 0.95, 0.0), Color("#ffd0e0"), 2.2, 0.26, 0.72)
    _spawn_flash(w + Vector3(0.0, 0.9, 0.0), Color(1, 1, 1), 0.8, 0.16, 0.9)
    _spawn_ring(w + Vector3(0.0, 0.08, 0.0), 0.4, 2.6, 0.34, Color("#ff9ec4"), 0.88, 0.0, Vector3.UP, "med")
    _spawn_ring(w + Vector3(0.0, 0.08, 0.0), 0.2, 1.6, 0.26, Color("#fff0f6"), 0.8, 0.0, Vector3.UP, "thin")
    _spawn_cracks(w, 1.9, 5, Color("#ff8fb8"), Color("#fff0f6"), 0.14, 0.9, 0.0, 0.0, TAU_F)
    _petals(w + Vector3(0.0, 0.9, 0.0), 16, 3.8, 2.8)
    _dust(w, 6, 0.6, Color("#efe3e8"), 0.7, 0.8, 0.0, 2.2)
    _camera_push(0.93, 0.1, 0.7, -1.5, -1.0)
func _on_sakura_ult_hit(data:Dictionary) -> void:
    if _sakura.is_empty():
        var origin_px:= _v2(data, "origin", _v2(data, "pos", Vector2.ZERO))
        _sakura ={
            "t":0.0, "charge":0.05, "release":0.3, "origin":_world(origin_px), "origin_px":origin_px,
            "dir":_v2(data, "dir", Vector2(1.0, 0.0)), "range":_fl(data, "range", 780.0),
            "half":_fl(data, "half_width", 84.0), "released":false, "post":0.0,
            "spark_acc":0.0, "ring_acc":0.0, "seed":0.0,
        }
    if bool(_sakura.get("released", false)):
        return
    _sakura_release(data)
func _on_revive(data:Dictionary) -> void:
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    if _overlay != null:
        _overlay.set_hurt(0.0)
        _overlay.flash(0.42, Color(0.94, 0.89, 0.78))
        _overlay.speed_lines(0.35, Color(0.94, 0.86, 0.66), 0.5)
        _show_title("秽土转生", "宇 智 波 斑 · 禁 术", Color("#d9c48f"), "revive", 1.0)
    _camera_push(0.86, 0.28, 1.0, -3.0, -2.0)
    _spawn_beam(c, Color("#d9c48f"), 0.5, 2.0, 8.5, 0.85, 0.34)
    _spawn_beam(c, Color("#fff0d0"), 0.2, 0.9, 9.0, 0.6, 0.32, 0.05)
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.5, 5.8, 0.72, Color("#d9c48f"), 0.88, 0.0, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.3, 7.6, 0.98, Color("#8c8474"), 0.55, 0.06, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 1.15, 0.0), 0.6, 2.4, 0.55, Color("#fff0d0"), 0.8, 0.0, _cam_right_axis(), "thin")
    _spawn_ring(c + Vector3(0.0, 1.15, 0.0), 0.4, 1.9, 0.5, Color("#d9c48f"), 0.7, 0.08, _cam_right_axis(), "thin")
    _spawn_flash(c + Vector3(0.0, 1.25, 0.0), Color("#fff6e0"), 2.8, 0.34, 0.9)
    _spawn_flash(c + Vector3(0.0, 1.0, 0.0), Color("#d9c48f"), 4.2, 0.6, 0.5, 0.05)
    _spawn_cracks(c, 4.6, 7, Color("#d9c48f"), Color("#fff0d0"), 0.16, 1.5, 0.0, 0.0, TAU_F)
    _spawn_decal(c + Vector3(0.0, 0.045, 0.0), 3.2, Color("#2a2620"), 0.35, 2.4)
    for i in 28:
        if not _has_budget():
            break
        var a:= _rng.randf() * TAU_F
        var rr:= _rng.randf_range(0.4, 2.4)
        var p:= c + Vector3(cos(a) * rr, _rng.randf_range(0.05, 0.5), sin(a) * rr)
        var col:= Color("#b8ad98") if i % 3 != 0 else Color("#f0e2bd")
        _spawn_sprite(p, Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf_range(2.2, 4.8), _rng.randf_range(-0.5, 0.5)), col, _rng.randf_range(0.28, 0.55), _rng.randf_range(0.16, 0.34), _rng.randf_range(1.0, 1.9), 0.86, false, "soft", -0.4, 0.9)
    _burst(c + Vector3(0.0, 1.2, 0.0), 18, Color("#ffe9b8"), 3.2, 3.4, 0.36, 0.07, 0.95, true, "soft", 0.8, 0.9)
    _spawn_flash(c + Vector3(0.0, 1.0, 0.0), Color("#d9c48f"), 3.0, 0.7, 0.3, 0.12)
func _on_hit(data:Dictionary) -> void:
    if _clock - _last_hit_fx < 0.045:
        return
    _last_hit_fx = _clock
    var src:= str(data.get("source", ""))
    var w:= _world(_v2(data, "pos", Vector2.ZERO)) + Vector3(0.0, 0.95, 0.0)
    var col:= Color("#fff2d8")
    match src:
        "kirin":
            col = Color("#9fd0ff")
        "madara_slam", "madara_normal_attack":
            col = Color("#ffb38a")
        "madara_slash", "madara_full_attack":
            col = Color("#9fc4ff")
        "sakura_punch", "sakura_burst", "sakura_ult", "sakura_dash", "sakura_kunai":
            col = Color("#ffa8c8")
        "fireball":
            col = Color("#ff9a4a")
        "big_rasengan":
            col = Color("#8fd8ff")
        _:
            col = Color("#fff2d8")
    _spawn_flash(w, col, 1.1, 0.22, 0.72)
    _spawn_flash(w, Color(1, 1, 1), 0.45, 0.12, 0.9)
    _burst(w, 4, col, 2.8, 1.8, 0.24, 0.05, 0.3, true, "soft", 1.5, 0.85)
    if bool(data.get("killed", false)):
        _spawn_ring(Vector3(w.x, w.y - 0.88, w.z), 0.3, 1.9, 0.34, col, 0.8, 0.0, Vector3.UP, "thin")
func _on_player_hurt(data:Dictionary) -> void:
    var w:= _world(_v2(data, "pos", Vector2.ZERO)) + Vector3(0.0, 1.05, 0.0)
    var lethal:= bool(data.get("lethal", false))
    if _overlay != null:
        _overlay.set_hurt(0.9 if lethal else 0.5)
    _spawn_flash(w, Color("#ff4a3a"), 1.8 if lethal else 1.1, 0.24, 0.6)
    _spawn_ring(Vector3(w.x, w.y - 1.0, w.z), 0.3, 1.5, 0.28, Color("#ff5a4a"), 0.6, 0.0, Vector3.UP, "thin")
    _camera_push(1.0, 0.08, 0.65 if lethal else 0.4, 0.0, 0.0)
func _on_clone_spawn(data:Dictionary) -> void:
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    _dust(c, 5, 0.35, Color("#e9e6f2"), 0.75, 0.65, 0.0, 1.6)
    _spawn_flash(c + Vector3(0.0, 0.95, 0.0), Color("#fff2d8"), 1.3, 0.22, 0.55)
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.25, 1.2, 0.3, Color("#ffd28a"), 0.7, 0.0, Vector3.UP, "thin")
func _on_explosion(data:Dictionary) -> void:
    var src:= str(data.get("source", ""))
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var w:= _world(pos_px)
    match src:
        "big_rasengan":
            if not _rasengan.is_empty() and not bool(_rasengan.get("exploded", false)):
                var br:= clampf(_fl(data, "radius", 350.0) * PX2M, 3.5, 14.0)
                _rasengan_explode(w + Vector3(0.0, 1.0, 0.0), w, br, float(_rasengan.get("base_r", 2.0)))
        "fireball":
            var rr:= clampf(_fl(data, "radius", 150.0) * PX2M, 2.0, 8.0)
            if _fireball.is_empty() and _clock < _fireball_done_until:
                return
            _fireball_explode(w, rr, true)
        "sakura_burst":
            _sakura_burst_fx(w, clampf(_fl(data, "radius", 220.0) * PX2M, 3.0, 8.0))
        "madara_half_impact":
            var r4:= clampf(_fl(data, "radius", 245.0) * PX2M, 2.2, 9.0)
            if not _slam.is_empty():
                if not bool(_slam.get("impact_done", false)):
                    if not bool(_slam.get("model_mode", false)):
                        _slam["center"] = w
                    _slam["radius"] = r4
                    _slam_impact()
            else:
                _slam_visuals(w, r4)
        "madara_meteor_impact":
            var idx:= int(_fl(data, "index", 1.0))
            var r5:= _fl(data, "radius", 520.0)
            if not _meteor.is_empty():
                var iw:Vector3 = _meteor.get("impact", w)
                var fired:Dictionary = _meteor.get("fired", {})
                if not bool(fired.get(idx, false)):
                    fired[idx] = true
                    _meteor["fired"] = fired
                    if idx == 2:
                        _meteor["small_gone"] = true
                    _meteor_impact(idx, iw, r5)
            else:
                _meteor_impact(idx, w, r5)
        _:
            pass
func _fx_rasengan_attack(data:Dictionary, pos_px:Vector2, facing:Vector2, targets:Array) -> void:
    var color:= Color("#8fd8ff")
    if data.has("color"):
        var cval = data.get("color")
        if cval is Color:
            color = cval
        elif cval is String and str(cval) != "":
            color = Color(str(cval))
    var is_clone:= str(data.get("source", "")) == "clone"
    var from_ground:= _world(pos_px)
    var dirv:= Vector3(facing.x, 0.0, facing.y)
    var hand:= from_ground + Vector3(0.0, 1.05, 0.0) + dirv * 0.45
    _spawn_flash(hand, color, 1.5, 0.22, 0.6)
    _spawn_flash(hand, Color(1, 1, 1), 0.7, 0.14, 0.9)
    _spawn_ring(hand, 0.35, 1.0, 0.28, color, 0.75, 0.0, dirv, "thin")
    if is_clone:
        _spawn_ring(from_ground + Vector3(0.0, 0.07, 0.0), 0.3, 1.4, 0.32, color, 0.6, 0.0, Vector3.UP, "thin")
    var count:= 0
    for t in targets:
        if count >= 3:
            break
        if not(t is Dictionary):
            continue
        var td:Dictionary = t
        var tp:= _v2(td, "pos", pos_px + facing * 140.0)
        var to_ground:= _world(tp)
        var to_w:= to_ground + Vector3(0.0, 0.95, 0.0)
        _spawn_quick_orb(hand, to_w, color, 0.17, 0.62, 0.16)
        var axis:=(to_w - hand)
        if axis.length() > 0.01:
            axis = axis.normalized()
        for f in[0.28, 0.58, 0.9]:
            var rp:= hand.lerp(to_w, float(f))
            _spawn_ring(rp, 0.22, 0.95, 0.38, color, 0.78, 0.17 * float(f), axis, "thin")
        _small_impact(to_ground, color, 1.35, 0.17)
        count += 1
func _fx_chidori_attack(data:Dictionary, pos_px:Vector2, facing:Vector2, targets:Array) -> void:
    var blue:= Color("#5fb6ff")
    var white:= Color("#f2fbff")
    var from_ground:= _world(pos_px)
    var dirv:= Vector3(facing.x, 0.0, facing.y)
    var hand:= from_ground + Vector3(0.0, 1.18, 0.0) + dirv * 0.5
    for i in 4:
        var a:= Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.6, 1.0), _rng.randf_range(-1.0, 1.0))
        var b:= Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.6, 1.0), _rng.randf_range(-1.0, 1.0))
        _spawn_lightning(hand + a * 0.9, hand + b * 1.1, blue, white, 0.085, 0.16, float(i) * 0.015, 1.3, 6, 0)
    _spawn_flash(hand, blue, 2.1, 0.24, 0.7)
    _spawn_flash(hand, Color(1, 1, 1), 0.9, 0.14, 0.95)
    _spawn_ring(hand, 0.3, 1.3, 0.3, blue, 0.8, 0.0, dirv, "thin")
    _spawn_ring(from_ground + Vector3(0.0, 0.07, 0.0), 0.5, 2.0, 0.34, blue, 0.55, 0.0, Vector3.UP, "thin")
    var count:= 0
    for t in targets:
        if count >= 3:
            break
        if not(t is Dictionary):
            continue
        var td:Dictionary = t
        var tp:= _v2(td, "pos", pos_px + facing * 150.0)
        var to_ground:= _world(tp)
        var to_w:= to_ground + Vector3(0.0, 0.95, 0.0)
        var d0:= float(count) * 0.03
        _spawn_lightning(hand, to_w, blue, white, 0.18, 0.22, d0, 0.95, 9, 2)
        _spawn_lightning(hand + Vector3(0.0, 0.28, 0.0), to_w, Color("#9fdcff"), Color(1, 1, 1), 0.08, 0.17, d0 + 0.02, 1.4, 7, 0)
        _small_impact(to_ground, blue, 1.7, d0)
        _spawn_ring(to_ground + Vector3(0.0, 0.08, 0.0), 0.3, 2.2, 0.34, blue, 0.8, d0, Vector3.UP, "thin")
        _burst(to_w, 8, blue, 3.6, 2.4, 0.3, 0.05, 0.4, true, "soft", 2.5, 0.9, d0)
        count += 1
    _camera_push(0.96, 0.08, 0.55, -1.5, -1.0)
func _fx_sakura_punch(data:Dictionary, pos_px:Vector2, facing:Vector2, targets:Array) -> void:
    var hero:= _world(pos_px)
    var impact_px:= pos_px + facing * 150.0
    if targets.size() > 0 and targets[0] is Dictionary:
        impact_px = _v2(targets[0] as Dictionary, "pos", impact_px)
    var impact:= _world(impact_px)
    var full:= bool(data.get("full", false))
    var charge:= clampf(_fl(data, "charge", 0.0), 0.0, 4.0)
    var power:= clampf(charge / 4.0, 0.0, 1.0)
    var pink:= Color("#ff8fb8") if not full else Color("#ffd0e0")
    var ang:= atan2(facing.y, facing.x)
    var dist:= clampf((impact - hero).length(), 1.4, 6.0)
    _spawn_arc("vside", hero + Vector3(0.0, 0.25, 0.0), ang, PI * 0.62, dist * 0.55, dist * 0.95, 0.34 + 0.16 * power, pink, Color("#fff0f6"), 0.24 + 0.06 * power)
    _spawn_flash(impact + Vector3(0.0, 0.95, 0.0), pink, 1.6 + 0.8 * power, 0.28, 0.7)
    _spawn_flash(impact + Vector3(0.0, 0.9, 0.0), Color(1, 1, 1), 0.8 + 0.4 * power, 0.16, 0.92)
    _spawn_ring(impact + Vector3(0.0, 0.08, 0.0), 0.35, 2.0 + 0.9 * power, 0.34, pink, 0.88, 0.0, Vector3.UP, "med")
    _spawn_ring(impact + Vector3(0.0, 0.08, 0.0), 0.2, 1.3 + 0.5 * power, 0.26, Color("#fff0f6"), 0.8, 0.0, Vector3.UP, "thin")
    if full:
        _spawn_ring(impact + Vector3(0.0, 0.08, 0.0), 0.3, 3.4, 0.5, Color("#ffc0d8"), 0.6, 0.04, Vector3.UP, "thin")
        _spawn_cracks(impact, 2.4, 6, Color("#ff8fb8"), Color("#fff0f6"), 0.14, 0.9, 0.0, 0.0, TAU_F)
        _petals(impact + Vector3(0.0, 0.9, 0.0), 20, 4.2, 3.0)
    else:
        _petals(impact + Vector3(0.0, 0.9, 0.0), 9, 3.2, 2.4)
    _dust(impact, 5 + int(power * 4.0), 0.5, Color("#efe3e8"), 0.7, 0.85, 0.0, 2.0)
    _camera_push(0.93, 0.1, 0.55 + 0.5 * power, -2.0 - 2.0 * power, -1.0 - 1.0 * power)
func _fx_arm_sweep(data:Dictionary, pos_px:Vector2, facing:Vector2) -> void:
    var hero:= _world(pos_px)
    var ang:= atan2(facing.y, facing.x)
    var fwd:= Vector3(cos(ang), 0.0, sin(ang))
    var center:= hero + Vector3(0.0, 0.12, 0.0)
    var crimson:= Color("#e02a1f")
    var hot:= Color("#ffe0c0")
    _spawn_arc("ground", center, ang - 0.8, 2.0, 2.0, 5.0, 1.0, crimson, hot, 0.28, 1.7, Vector3.ZERO, 0.0, 1.0)
    _spawn_arc("ground", center + Vector3(0.0, 0.05, 0.0), ang - 0.55, 1.5, 1.3, 4.1, 0.6, Color("#ff7a3a"), Color("#fff2e0"), 0.24, 1.2, Vector3.ZERO, 0.04, 0.9)
    _spawn_arc("vwall", hero + fwd * 1.3 + Vector3(0.0, 0.08, 0.0), ang, PI * 0.7, 1.5, 3.6, 0.6, Color("#ff5a3a"), Color("#fff0e0"), 0.26, 0.35, Vector3.ZERO, 0.0, 0.85)
    _spawn_flash(hero + Vector3(0.0, 1.2, 0.0) + fwd * 0.6, crimson, 1.8, 0.2, 0.6)
    _spawn_ring(hero + Vector3(0.0, 0.08, 0.0), 1.0, 5.4, 0.36, Color("#ff5a3a"), 0.62, 0.04, Vector3.UP, "thin")
    _spawn_ring(hero + Vector3(0.0, 0.08, 0.0), 0.5, 3.2, 0.26, Color("#ffe0c0"), 0.7, 0.0, Vector3.UP, "thin")
    for i in 12:
        if not _has_budget():
            break
        var a:= ang - 0.8 + 1.6 * float(i) / 11.0
        var p:= hero + Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(2.4, 4.6) + Vector3(0.0, _rng.randf_range(0.25, 1.1), 0.0)
        _spawn_sprite(p, Vector3(cos(a), 0.0, sin(a)) * 3.2 + Vector3(0.0, 1.0, 0.0), hot if i % 2 == 0 else crimson, 0.5, 0.07, 0.32, 0.9, true, "soft", 1.0, 2.0)
    _dust(hero + fwd * 2.2, 6, 1.3, Color("#d8c8b8"), 0.75, 0.9, 0.04, 2.4)
    _camera_push(0.95, 0.1, 0.45, -1.5, -1.0)
func _fx_blade_fan(data:Dictionary, pos_px:Vector2, facing:Vector2, _targets:Array) -> void:
    var hero:= _world(pos_px)
    var ang:= atan2(facing.y, facing.x)
    var fwd:= Vector3(cos(ang), 0.0, sin(ang))
    var perp:= Vector3(- sin(ang), 0.0, cos(ang))
    var blue:= Color("#1f7bff")
    var blue_hot:= Color("#eaf7ff")
    var crimson:= Color("#e8203a")
    var red_hot:= Color("#fff0e0")
    var base:= hero + Vector3(0.0, 0.1, 0.0)
    _spawn_arc("vwall", base + fwd * 1.5 - perp * 1.15, ang, PI * 0.86, 2.3, 4.6, 0.85, blue, blue_hot, 0.42, 0.22, Vector3.ZERO, 0.0, 1.0)
    _spawn_arc("vwall", base + fwd * 1.5 + perp * 1.15, ang, PI * 0.86, 2.3, 4.6, 0.85, crimson, red_hot, 0.42, -0.22, Vector3.ZERO, 0.035, 1.0)
    _spawn_arc("vwall", base + fwd * 2.6, ang, PI * 0.72, 1.6, 3.3, 0.45, Color("#bfe4ff"), Color(1, 1, 1), 0.34, 0.0, Vector3.ZERO, 0.06, 0.9)
    _spawn_arc("ground", base + Vector3(0.0, 0.05, 0.0), ang - 0.62, 1.0, 2.2, 5.6, 0.8, blue, blue_hot, 0.34, 0.3, Vector3.ZERO, 0.0, 0.95)
    _spawn_arc("ground", base + Vector3(0.0, 0.05, 0.0), ang + 0.62, 1.0, 2.2, 5.6, 0.8, crimson, red_hot, 0.34, -0.3, Vector3.ZERO, 0.03, 0.95)
    _spawn_ring(hero + Vector3(0.0, 0.08, 0.0), 0.8, 7.0, 0.46, blue, 0.6, 0.02, Vector3.UP, "med")
    _spawn_ring(hero + Vector3(0.0, 0.08, 0.0), 0.5, 6.0, 0.42, crimson, 0.56, 0.05, Vector3.UP, "med")
    _spawn_ring(hero + Vector3(0.0, 0.08, 0.0), 0.3, 4.2, 0.34, Color("#ffffff"), 0.5, 0.0, Vector3.UP, "thin")
    _spawn_flash(hero + Vector3(0.0, 1.1, 0.0) + fwd * 1.0, blue, 2.0, 0.24, 0.55)
    _spawn_flash(hero + Vector3(0.0, 1.0, 0.0) + fwd * 1.2, crimson, 1.8, 0.24, 0.42, 0.04)
    _spawn_flash(hero + Vector3(0.0, 1.0, 0.0) + fwd * 1.1, Color(1, 1, 1), 0.9, 0.14, 0.85)
    for i in 18:
        if not _has_budget():
            break
        var a:= ang + _rng.randf_range(-0.9, 0.9)
        var p:= hero + Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(2.0, 5.2) + Vector3(0.0, _rng.randf_range(0.2, 1.8), 0.0)
        _spawn_sprite(p, Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(2.5, 5.0) + Vector3(0.0, _rng.randf_range(0.5, 2.0), 0.0), blue if i % 2 == 0 else crimson, 0.55, 0.07, 0.4, 0.9, true, "soft", 1.5, 2.0)
    _dust(hero + fwd * 2.5, 14, 2.0, Color("#d8c8b8"), 0.9, 1.1, 0.03, 3.0)
    _camera_push(0.9, 0.16, 0.9, -3.0, -1.5)
func _fx_swing(pos_px:Vector2, facing:Vector2) -> void:
    var hero:= _world(pos_px)
    var ang:= atan2(facing.y, facing.x)
    _spawn_arc("vside", hero + Vector3(0.0, 0.55, 0.0), ang, PI * 0.6, 1.1, 2.4, 0.4, Color("#ffe8c8"), Color(1, 1, 1), 0.2)
    _spawn_flash(hero + Vector3(0.0, 1.05, 0.0) + Vector3(facing.x, 0.0, facing.y) * 0.9, Color("#fff2e0"), 1.1, 0.16, 0.5)
func _fx_throw(pos_px:Vector2, facing:Vector2) -> void:
    var hero:= _world(pos_px)
    var hand:= hero + Vector3(0.0, 1.15, 0.0) + Vector3(facing.x, 0.0, facing.y) * 0.5
    _spawn_flash(hand, Color("#ffe1a8"), 0.9, 0.14, 0.55)
func _fx_shadow_clones(data:Dictionary) -> void:
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    var count:= int(_fl(data, "count", 2.0))
    for i in 16:
        if not _has_budget():
            break
        var a:= _rng.randf() * TAU_F
        var rr:= _rng.randf_range(0.2, 1.3)
        var p:= c + Vector3(cos(a) * rr, _rng.randf_range(0.15, 1.3), sin(a) * rr)
        var col:= Color("#f2eff8") if i % 3 != 0 else Color("#cfc9dd")
        _spawn_sprite(p, Vector3(cos(a) * _rng.randf_range(0.6, 2.2), _rng.randf_range(0.6, 2.0), sin(a) * _rng.randf_range(0.6, 2.2)), col, _rng.randf_range(0.55, 0.95), _rng.randf_range(1.9, 3.0), _rng.randf_range(0.65, 1.05), 0.5, false, "soft", 0.0, 2.0)
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.5, 2.8, 0.5, Color("#ffb347"), 0.9, 0.0, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.4, 2.1, 0.42, Color("#8fd8ff"), 0.8, 0.05, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 1.15, 0.0), 0.55, 1.8, 0.45, Color("#ffd28a"), 0.85, 0.0, _cam_right_axis(), "thin")
    _spawn_ring(c + Vector3(0.0, 1.15, 0.0), 0.45, 1.5, 0.42, Color("#bfe9ff"), 0.8, 0.07, _cam_right_axis(), "thin")
    _spawn_beam(c, Color("#ffd28a"), 0.45, 1.7, 5.0, 0.42, 0.26)
    _spawn_flash(c + Vector3(0.0, 1.2, 0.0), Color("#ffe6b0"), 2.4, 0.32, 0.65)
    _spawn_flash(c + Vector3(0.0, 1.2, 0.0), Color(1, 1, 1), 1.0, 0.18, 0.85)
    _burst(c + Vector3(0.0, 0.9, 0.0), 16, Color("#ffd28a"), 2.6, 2.8, 0.32, 0.06, 0.65, true, "soft", 0.5, 0.9)
    _burst(c + Vector3(0.0, 0.9, 0.0), 10, Color("#bfe9ff"), 2.0, 2.2, 0.28, 0.05, 0.6, true, "soft", 0.5, 0.9)
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.9, 3.4, 0.7, Color("#fff0d0"), 0.4, 0.04, Vector3.UP, "thin")
    _camera_push(0.94, 0.12, 0.45, -1.5, -1.0)
    _show_title("影分身之术", "漩 涡 鸣 人 · 忍 法", Color("#ffb347"), "skill", 0.95)
func _fx_fireball(data:Dictionary) -> void:
    _cleanup_fireball()
    _fireball_done_until = -1.0
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var dir:= _v2(data, "dir", Vector2(1.0, 0.0))
    if dir.length() < 0.001:
        dir = Vector2(1.0, 0.0)
    dir = dir.normalized()
    var speed:= clampf(_fl(data, "speed", 620.0), 100.0, 2000.0)
    var rng_px:= clampf(_fl(data, "range", 560.0), 80.0, 1400.0)
    var explode_r:= clampf(_fl(data, "explosion_radius", 150.0) * PX2M, 2.2, 8.0)
    var start_px:= pos_px + dir * 30.0
    var start_w:= _world(start_px) + Vector3(0.0, 1.05, 0.0)
    var dir_w:= Vector3(dir.x, 0.0, dir.y)
    var flight:= clampf(rng_px / speed, 0.08, 2.2)
    var root:= _make_orb_cluster(Color("#ff6a1a"), 1.0, 2, true)
    root.name = "FireballOrb"
    _fx_root.add_child(root)
    root.position = start_w
    _fireball ={
        "t":0.0, "flight":flight, "from":start_w, "dir":dir_w, "speed":speed,
        "radius_w":explode_r, "root":root, "trail_t":0.0, "smoke_t":0.0, "seed":_rng.randf() * 8.0,
    }
    _spawn_flash(start_w, Color("#ff8a2a"), 1.7, 0.22, 0.6)
    _spawn_flash(start_w, Color(1, 1, 1), 0.7, 0.14, 0.88)
    _spawn_ring(start_w, 0.3, 1.3, 0.3, Color("#ff8a2a"), 0.75, 0.0, dir_w, "thin")
    _spawn_ring(Vector3(start_w.x, start_w.y - 0.98, start_w.z), 0.4, 2.0, 0.36, Color("#ff6a1a"), 0.6, 0.0, Vector3.UP, "thin")
    _camera_push(0.95, 0.14, 0.45, -1.5, -0.8)
    _show_title("豪火球之术", "宇 智 波 佐 助 · 火 遁", Color("#ff7a1a"), "skill", 0.9)
func _fx_sakura_dash(data:Dictionary) -> void:
    _cleanup_dash()
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var dir:= _v2(data, "dir", Vector2(1.0, 0.0))
    if dir.length() < 0.001:
        dir = Vector2(1.0, 0.0)
    dir = dir.normalized()
    var dist_px:= clampf(_fl(data, "distance_px", 300.0), 40.0, 800.0)
    var speed_px:= clampf(_fl(data, "speed_px", 950.0), 100.0, 3000.0)
    var dur:= clampf(dist_px / speed_px, 0.1, 0.9)
    var from_w:= _world(pos_px)
    var to_w:= _world(pos_px + dir * dist_px)
    _dash ={"t":0.0, "dur":dur, "from":from_w, "to":to_w, "spawn_acc":0.0, "ring_acc":0.0, "seed":_rng.randf() * 8.0}
    _spawn_flash(from_w + Vector3(0.0, 1.0, 0.0), Color("#ff9ec4"), 1.9, 0.24, 0.6)
    _spawn_ring(from_w + Vector3(0.0, 0.07, 0.0), 0.4, 2.0, 0.32, Color("#ff9ec4"), 0.8, 0.0, Vector3.UP, "med")
    _petals(from_w + Vector3(0.0, 0.9, 0.0), 8, 2.6, 2.2)
    _camera_push(0.96, 0.08, 0.4, -1.0, -0.5)
func _fx_half_slam(data:Dictionary) -> void:
    _cleanup_slam()
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    var facing:= _v2(data, "facing", Vector2(0.0, -1.0))
    if facing.length() < 0.001:
        facing = Vector2(0.0, -1.0)
    facing = facing.normalized()
    var radius_w:= clampf(_fl(data, "radius", 245.0) * PX2M, 2.2, 9.0)
    var delay:= clampf(_fl(data, "delay", 0.82), 0.25, 2.0)
    var fwd:= Vector3(facing.x, 0.0, facing.y)
    if fwd.length() < 0.001:
        fwd = Vector3(0.0, 0.0, -1.0)
    fwd = fwd.normalized()
    var half:= _spawn_half_susanoo(c - fwd * HALF_SUSANOO_BACK, facing, "HalfSlam")
    var root:Node3D = null
    var model_mode:= false
    var impact_c:= c
    if not half.is_empty():
        root = half["root"] as Node3D
        model_mode = true
        impact_c = root.transform * Vector3(0.0, 0.0, -3.2 * HALF_SUSANOO_SCALE)
        root.scale = Vector3.ONE *(HALF_SUSANOO_SCALE * 0.42)
    else:
        root = _make_phantom(c)
        root.name = "SusanooPhantom"
        _fx_root.add_child(root)
        root.scale = Vector3.ONE * 0.35
    _slam ={
        "t":0.0, "delay":delay, "center":impact_c, "radius":radius_w, "root":root,
        "half":half, "model_mode":model_mode,
        "impact_done":false, "post":0.0, "spark_acc":0.0, "seed":_rng.randf() * 8.0,
    }
    var blue:= Color("#3b6cff")
    var ice:= Color("#9cc8ff")
    _camera_push(0.78, 0.9, 0.7, -5.0, 8.0)
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.7, 4.2, 0.55, blue, 0.82, 0.0, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.4, 2.8, 0.45, ice, 0.72, 0.06, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 0.9, 0.0), 0.6, 2.6, 0.55, Color("#bcd8ff"), 0.55, 0.0, _cam_right_axis(), "thin")
    _spawn_beam(c, blue, 0.5, 1.9, 6.0, 0.5, 0.3)
    _spawn_flash(c + Vector3(0.0, 1.8, 0.0), ice, 2.6, 0.32, 0.5)
    _burst(c + Vector3(0.0, 0.5, 0.0), 16, Color("#a9c8ff"), 2.8, 3.4, 0.34, 0.06, 0.65, true, "soft", 0.6, 0.85)
func _fx_susanoo_slash(data:Dictionary) -> void:
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var dir:= _v2(data, "dir", Vector2(1.0, 0.0))
    if dir.length() < 0.001:
        dir = Vector2(1.0, 0.0)
    dir = dir.normalized()
    var center:= _world(pos_px)
    var fwd:= Vector3(dir.x, 0.0, dir.y)
    var perp:= Vector3(- fwd.z, 0.0, fwd.x)
    var ang:= atan2(fwd.z, fwd.x)
    var length_w:= clampf(_fl(data, "length", 690.0) * PX2M, 5.0, 24.0)
    var half_w:= clampf(_fl(data, "half_width", 58.0) * PX2M, 0.7, 3.0)
    var blue:= Color("#3aa0ff")
    var blue_hot:= Color("#eaf7ff")
    var crimson:= Color("#ff3b4a")
    var red_hot:= Color("#fff0e0")
    var violet:= Color("#8a6cff")
    var travel:= fwd *(length_w * 0.84)
    _spawn_arc("vwall", center - perp * half_w * 0.9 + fwd * 1.0 + Vector3(0.0, 0.06, 0.0), ang, PI * 0.9, 1.7, 3.1, 0.85, blue, blue_hot, 0.4, 0.12, travel, 0.0, 1.0)
    _spawn_arc("vwall", center + perp * half_w * 0.9 + fwd * 1.0 + Vector3(0.0, 0.06, 0.0), ang, PI * 0.9, 1.7, 3.1, 0.85, crimson, red_hot, 0.4, -0.12, travel, 0.035, 1.0)
    _spawn_arc("ground", center - perp * half_w * 0.7 + Vector3(0.0, 0.15, 0.0), ang, 2.0, 1.4, 3.5, 0.8, blue, blue_hot, 0.42, 0.0, travel, 0.0, 0.95)
    _spawn_arc("ground", center + perp * half_w * 0.7 + Vector3(0.0, 0.15, 0.0), ang, 2.0, 1.4, 3.5, 0.8, crimson, red_hot, 0.42, 0.0, travel, 0.03, 0.95)
    var lines:Array =[]
    var cols_core:=[Color("#eaf7ff"), Color("#fff0e6"), Color("#f6f0ff")]
    var cols_glow:=[blue, crimson, violet]
    for li in 3:
        var pts:= PackedVector3Array()
        var lat0:= perp *((float(li) - 1.0) * half_w * 0.55)
        var sgn:= 1.0 if li % 2 == 0 else -1.0
        for s in 9:
            var u:= float(s) / 8.0
            var p:= center + Vector3(0.0, 0.07, 0.0) + fwd *(length_w * 0.94 * u) + lat0 *(0.6 + 0.25 * u) + perp * sgn *(half_w * 0.3 * sin(u * 9.0 + float(li) * 2.1)) * u
            pts.append(p)
        lines.append({"pts":pts, "w":0.32, "color":cols_core[li], "a":0.9, "taper":2})
        lines.append({"pts":pts, "w":1.15, "color":cols_glow[li], "a":0.32, "taper":2})
    _add_lines(lines, "ground", 1.1, 1.0, 0.05, 1.25, false, 0.0)
    for f in[0.16, 0.42, 0.68, 0.9]:
        var p2:= center + fwd *(length_w * 0.9 * float(f))
        var dl:= 0.05 + 0.16 * float(f)
        _spawn_ring(Vector3(p2.x, p2.y + 0.08, p2.z), 0.6, 3.0, 0.44, blue if int(float(f) * 100.0) % 2 == 0 else crimson, 0.62, dl, Vector3.UP, "thin")
        _spawn_ring(Vector3(p2.x, p2.y + 0.08, p2.z), 0.3, 1.8, 0.32, Color("#fff0e6"), 0.7, dl, Vector3.UP, "thin")
        _dust(p2, 4, 0.9, Color("#d8c8b8"), 0.75, 0.9, dl, 2.4)
    _spawn_cracks(center, 3.0, 6, Color("#b07cff"), Color("#fff0e6"), 0.16, 1.4, 0.0, ang, 2.4)
    _spawn_flash(center + Vector3(0.0, 1.1, 0.0) + fwd * 0.8, Color("#cfe6ff"), 2.6, 0.28, 0.7)
    _spawn_flash(center + Vector3(0.0, 1.1, 0.0) + fwd * 0.8, Color(1, 1, 1), 1.0, 0.16, 0.9)
    _spawn_ring(center + Vector3(0.0, 0.08, 0.0), 0.6, 4.6, 0.4, Color("#9fc4ff"), 0.8, 0.0, Vector3.UP, "med")
    _burst(center + Vector3(0.0, 0.9, 0.0) + fwd * 1.2, 16, blue, 5.2, 1.8, 0.4, 0.06, 0.5, true, "soft", 1.0, 0.9)
    _burst(center + Vector3(0.0, 0.9, 0.0) + fwd * 1.2, 10, crimson, 4.6, 1.6, 0.36, 0.06, 0.5, true, "soft", 1.0, 0.9)
    _camera_push(0.88, 0.2, 1.0, -3.0, -1.5)
    if _overlay != null:
        _overlay.flash(0.22, Color(0.86, 0.92, 1.0))
        _overlay.speed_lines(0.4, Color(0.78, 0.88, 1.0), 0.36)
    _show_title("须佐双刀·地裂斩", "宇 智 波 斑 · 完 全 体 须 佐 能 乎", Color("#6aa8ff"), "skill", 0.95)
func _fx_big_rasengan(data:Dictionary) -> void:
    _cleanup_rasengan()
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var skill_r:= _fl(data, "radius", 310.0)
    var tgt_px:= _v2(data, "target", pos_px + Vector2(1.0, 0.0) * skill_r)
    var blast_px:= _fl(data, "explosion_radius", skill_r * 1.08)
    var spin_time:= clampf(_fl(data, "spin_time", 0.6), 0.1, 2.0)
    var from_ground:= _world(pos_px)
    var from_w:= from_ground + Vector3(0.0, 1.15, 0.0)
    var tgt_ground:= _world(tgt_px)
    var target_w:= tgt_ground + Vector3(0.0, 1.05, 0.0)
    var base_r:= clampf(skill_r * 0.3 * PX2M, 1.4, 3.4)
    var flight:= clampf((tgt_px - pos_px).length() / 620.0, 0.08, 1.8)
    var dirv:= target_w - from_w
    if dirv.length() < 0.01:
        dirv = Vector3(0, 0, -1)
    dirv = dirv.normalized()
    var cyan:= Color("#2fa8ff")
    var cyan_light:= Color("#dff6ff")
    var root:= _make_orb_cluster(cyan, base_r, 4, false)
    root.name = "BigRasengan"
    _fx_root.add_child(root)
    root.position = from_w
    _rasengan ={
        "t":0.0, "flight":flight, "spin":spin_time, "from":from_w, "target":target_w,
        "tgt_ground":tgt_ground, "base_r":base_r, "blast_r":clampf(blast_px * PX2M, 4.0, 14.0),
        "root":root, "exploded":false, "post":0.0, "trail_acc":0.0, "ring_acc":0.0,
        "seed":_rng.randf() * 8.0, "dir":dirv, "spin_t":0.0,
    }
    _spawn_flash(from_w, cyan, 2.2, 0.28, 0.6)
    _spawn_flash(from_w, Color(1, 1, 1), 1.0, 0.16, 0.88)
    for i in 3:
        _spawn_ring(from_w, 0.6, 2.3 + 0.5 * float(i), 0.46, cyan if i % 2 == 0 else cyan_light, 0.62, 0.04 * float(i), dirv, "thin")
    _spawn_ring(from_ground + Vector3(0.0, 0.08, 0.0), 0.8, 4.6, 0.56, cyan, 0.72, 0.0, Vector3.UP, "med")
    _spawn_ring(from_ground + Vector3(0.0, 0.08, 0.0), 0.4, 2.8, 0.42, cyan_light, 0.6, 0.04, Vector3.UP, "thin")
    _spawn_beam(from_ground, cyan, 0.5, 2.1, 6.4, 0.44, 0.22)
    _burst(from_w, 22, Color("#7fd0ff"), 4.2, 3.0, 0.42, 0.06, 0.55, true, "soft", 0.8, 0.9)
    _burst(from_w, 8, Color(1, 1, 1), 3.0, 2.2, 0.3, 0.05, 0.4, true, "soft", 0.5, 0.9)
    _dust(from_ground, 8, 1.2, Color("#dfe8ee"), 0.9, 1.0, 0.0, 3.2)
    _camera_push(0.72, 0.6, 1.5, -6.0, -4.5)
    if _overlay != null:
        _overlay.flash(0.32, Color(0.82, 0.95, 1.0))
        _overlay.speed_lines(0.55, Color(0.62, 0.84, 1.0), 0.42)
    _show_title("大螺旋丸", "漩 涡 鸣 人 · 奥 义", Color("#2fa8ff"), "ult", 1.12)
func _fx_kirin(data:Dictionary) -> void:
    _cleanup_kirin()
    var origin_px:= _v2(data, "origin", _v2(data, "pos", Vector2.ZERO))
    var target_px:= _v2(data, "pos", origin_px)
    var fall:= clampf(_fl(data, "fall_duration", 0.8), 0.1, 3.0)
    var interval:= clampf(_fl(data, "tick_interval", 0.4), 0.05, 2.0)
    var ticks:= maxi(1, int(_fl(data, "ticks", 5.0)))
    var end_age:= clampf(_fl(data, "end_age", fall + interval * float(ticks - 1) + 0.6), fall + 0.2, 8.0)
    var radius_px:= _fl(data, "radius", 330.0)
    var radius_w:= clampf(radius_px * PX2M, 3.0, 12.0)
    var origin_w:= _world(origin_px)
    var target_w:= _world(target_px)
    var seed_v:= _rng.randf() * 8.0
    var cloud:Node3D = null
    if _has_budget():
        cloud = _make_cloud_root(target_w, radius_w * 0.72, 5.6, 9, 3.6, 6.2, Color("#04060c"), Color("#111828"), Color("#3f5fd0"), 0.8, seed_v)
        _fx_root.add_child(cloud)
        _set_cloud_alpha(cloud, 0.0)
    var fired:={}
    for k in range(1, ticks + 1):
        fired[k] = false
    _kirin ={
        "t":0.0, "fall":fall, "interval":interval, "ticks":ticks, "end_age":end_age,
        "target":target_w, "origin":origin_w, "target_px":target_px, "origin_px":origin_px,
        "radius":radius_w, "radius_px":radius_px, "root":cloud, "fired":fired,
        "storm_done":false, "charge_acc":0.0, "spark_acc":0.0, "seed":seed_v,
    }
    if _overlay != null:
        _overlay.set_veil(0.66, Color(0.03, 0.04, 0.09))
        _overlay.flash(0.12, Color(0.76, 0.86, 1.0))
    _camera_push(0.88, 0.36, 0.75, -3.0, -2.0)
    _spawn_ring(target_w + Vector3(0.0, 0.08, 0.0), 1.0, radius_w * 1.02, 0.78, Color("#4f8cff"), 0.72, 0.0, Vector3.UP, "thin")
    _spawn_ring(target_w + Vector3(0.0, 0.08, 0.0), 0.5, radius_w * 0.6, 0.6, Color("#bfe0ff"), 0.55, 0.08, Vector3.UP, "thin")
    _spawn_beam(target_w, Color("#4f8cff"), 0.25, 1.0, 7.0, 0.76, 0.22)
    for i in 3:
        var a:= Vector3(_rng.randf_range(-1.6, 1.6), _rng.randf_range(0.2, 2.2), _rng.randf_range(-1.2, 1.2))
        _spawn_lightning(origin_w + Vector3(0.0, 1.2, 0.0) + a * 0.6, origin_w + Vector3(0.0, 1.2, 0.0) - a * 0.5, Color("#5f8cff"), Color("#f2f8ff"), 0.075, 0.18, 0.0, 1.2, 6, 0)
func _fx_sakura_ult(data:Dictionary) -> void:
    _cleanup_sakura()
    var pos_px:= _v2(data, "pos", Vector2.ZERO)
    var dir:= _v2(data, "dir", Vector2(1.0, 0.0))
    if dir.length() < 0.001:
        dir = Vector2(1.0, 0.0)
    dir = dir.normalized()
    var c:= _world(pos_px)
    _sakura ={
        "t":0.0, "charge":clampf(_fl(data, "charge_duration", 0.65), 0.1, 2.0),
        "release":clampf(_fl(data, "release_duration", 0.3), 0.05, 1.0),
        "origin":c, "origin_px":pos_px, "dir":dir, "range":_fl(data, "range", 780.0),
        "half":_fl(data, "half_width", 84.0), "released":false, "post":0.0,
        "spark_acc":0.0, "ring_acc":0.0, "seed":_rng.randf() * 8.0,
    }
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.5, 2.0, 0.45, Color("#ff8fb8"), 0.8, 0.0, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 1.1, 0.0), 1.3, 0.45, 0.4, Color("#ffc6dc"), 0.7, 0.0, _cam_right_axis(), "thin")
    _spawn_beam(c, Color("#ff8fb8"), 0.35, 1.1, 4.4, 0.5, 0.22)
    _spawn_flash(c + Vector3(0.0, 1.15, 0.0), Color("#ffc6dc"), 1.6, 0.3, 0.5)
    _camera_push(0.92, 0.55, 0.55, -2.5, -1.8)
func _fx_susanoo_activation(data:Dictionary) -> void:
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    var violet:= Color("#8f6bff")
    var blue:= Color("#4aa8ff")
    var hot:= Color("#f0e8ff")
    if _overlay != null:
        _overlay.flash(0.46, Color(0.86, 0.8, 1.0))
        _overlay.speed_lines(0.78, Color(0.74, 0.62, 1.0), 0.58)
    _show_title("完全体须佐能乎", "宇 智 波 斑 · 奥 义", Color("#8a5cff"), "ult", 1.2)
    _camera_push(0.68, 0.72, 1.7, -6.5, -4.0)
    _spawn_beam(c, Color("#6a3cff"), 0.6, 2.7, 10.5, 0.72, 0.42)
    _spawn_beam(c, blue, 0.3, 1.25, 11.0, 0.58, 0.36, 0.04)
    _spawn_beam(c, hot, 0.15, 0.55, 9.0, 0.4, 0.34, 0.08)
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.5, 7.0, 0.5, violet, 0.92, 0.0, Vector3.UP, "thick")
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.8, 11.5, 0.9, violet, 0.9, 0.03, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.3, 15.0, 1.25, blue, 0.55, 0.08, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.2, 8.5, 0.72, Color("#e8dcff"), 0.6, 0.16, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 1.2, 0.0), 1.0, 5.8, 0.72, hot, 0.72, 0.05, _cam_right_axis(), "thin")
    _spawn_ring(c + Vector3(0.0, 1.2, 0.0), 0.6, 3.6, 0.6, violet, 0.8, 0.12, Vector3(0.0, 0.0, 1.0), "thin")
    _spawn_flash(c + Vector3(0.0, 1.3, 0.0), Color(1, 1, 1), 2.4, 0.2, 0.9)
    _spawn_flash(c + Vector3(0.0, 1.2, 0.0), Color("#9a80ff"), 5.2, 0.42, 0.64)
    _spawn_flash(c + Vector3(0.0, 1.0, 0.0), violet, 8.2, 0.7, 0.38, 0.04)
    for i in 3:
        var a:= float(i) * TAU_F / 3.0 + 0.4
        _spawn_arc("vwall", c + Vector3(cos(a), 0.0, sin(a)) * 1.2 + Vector3(0.0, 0.1, 0.0), a + PI * 0.5, PI * 0.9, 2.6, 5.6, 0.7, violet if i % 2 == 0 else blue, hot, 0.66, 0.5, Vector3.ZERO, 0.04 * float(i), 0.9)
    _spawn_arc("ground", c + Vector3(0.0, 0.14, 0.0), 0.0, 5.4, 3.2, 7.6, 1.1, violet, hot, 0.62, 2.4, Vector3.ZERO, 0.06, 0.95)
    for i in 5:
        var a2:= _rng.randf() * TAU_F
        var rr:= _rng.randf_range(2.4, 4.8)
        var base:= c + Vector3(cos(a2) * rr, 0.0, sin(a2) * rr)
        _spawn_lightning(base, base + Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf_range(4.0, 7.0), _rng.randf_range(-0.8, 0.8)), violet, hot, 0.13, 0.38, 0.05 * float(i), 1.2, 8, 2)
    _spawn_lightning(c + Vector3(2.5, 15.0, -3.0), c + Vector3(0.3, 0.3, 0.2), blue, hot, 0.3, 0.32, 0.12, 1.1, 11, 2)
    _spawn_lightning(c + Vector3(-4.0, 13.0, 2.0), c + Vector3(-0.6, 0.2, 0.3), violet, hot, 0.22, 0.28, 0.2, 1.2, 10, 1)
    _spawn_cracks(c, 8.0, 12, Color("#6a3cff"), hot, 0.28, 2.2, 0.02, 0.0, TAU_F)
    _spawn_decal(c + Vector3(0.0, 0.045, 0.0), 5.2, Color("#160e2c"), 0.5, 3.0)
    for i in 38:
        if not _has_budget():
            break
        var a3:= _rng.randf() * TAU_F
        var rr2:= _rng.randf_range(0.8, 4.2)
        var p:= c + Vector3(cos(a3) * rr2, _rng.randf_range(0.05, 0.9), sin(a3) * rr2)
        var col:= violet if i % 3 != 0 else blue
        if i % 7 == 0:
            col = hot
        _spawn_sprite(p, Vector3(- cos(a3) * _rng.randf_range(0.2, 1.4), _rng.randf_range(3.0, 7.0), - sin(a3) * _rng.randf_range(0.2, 1.4)), col, _rng.randf_range(0.32, 0.62), _rng.randf_range(0.08, 0.2), _rng.randf_range(0.7, 1.6), 0.92, true, "soft", -0.6, 0.7)
    _burst(c + Vector3(0.0, 1.2, 0.0), 26, violet, 6.0, 3.6, 0.44, 0.06, 0.7, true, "soft", 1.2, 0.9)
    _dust(c, 14, 2.4, Color("#d8d0e0"), 1.0, 1.2, 0.04, 3.4)
func _fx_meteor(data:Dictionary) -> void:
    _cleanup_meteor()
    _cleanup_slam()
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    var facing:= _v2(data, "facing", Vector2(0.0, -1.0))
    if facing.length() < 0.001:
        facing = Vector2(0.0, -1.0)
    facing = facing.normalized()
    var fwd:= Vector3(facing.x, 0.0, facing.y)
    var right:= Vector3(- fwd.z, 0.0, fwd.x)
    var hit_c:= c + fwd * METEOR_IMPACT_FWD + right * METEOR_IMPACT_RIGHT
    var hpos:= c - fwd * HALF_SUSANOO_BACK
    var dur:= clampf(_fl(data, "duration", 5.0), 1.0, 12.0)
    var seed_v:= _rng.randf() * 8.0
    var half:= _spawn_half_susanoo(hpos, facing, "Summon")
    if not half.is_empty():
        var hroot = half.get("root")
        if hroot != null and is_instance_valid(hroot):
            hroot.scale = Vector3.ONE *(HALF_SUSANOO_SCALE * 0.55)
    var cloud:Node3D = null
    if _has_budget():
        cloud = _make_cloud_root(hit_c, 18.0, 12.0, 10, 8.0, 13.0, Color("#120b12"), Color("#2a1a22"), Color("#d96a2a"), 0.5, seed_v)
        _fx_root.add_child(cloud)
        _set_cloud_alpha(cloud, 0.0)
    var fired:={}
    for k in[1, 2, 3]:
        fired[k] = false
    _meteor ={
        "t":0.0, "dur":dur, "center":hit_c, "impact":hit_c, "player":c, "root":cloud, "fired":fired,
        "small_gone":false, "cracked":false, "spark_acc":0.0, "blue_acc":0.0,
        "seed":seed_v, "ended":false, "half":half,
    }
    _show_title("天碍震星", "宇 智 波 斑 · 奥 义", Color("#ff6a2a"), "ult", 0.82)
    if _overlay != null:
        _overlay.flash(0.16, Color(1.0, 0.9, 0.78))
        _overlay.speed_lines(0.4, Color(1.0, 0.66, 0.42), 0.36)
        _overlay.set_veil(0.3, Color(0.05, 0.03, 0.05))
    _camera_push(0.95, 4.3, 1.0, -6.0, -42.0)
    _spawn_ring(hpos + Vector3(0.0, 0.07, 0.0), 0.8, 4.6, 0.6, Color("#3b6cff"), 0.82, 0.0, Vector3.UP, "med")
    _spawn_ring(hpos + Vector3(0.0, 0.07, 0.0), 0.4, 2.9, 0.5, Color("#9cc8ff"), 0.7, 0.06, Vector3.UP, "thin")
    _spawn_beam(hpos, Color("#3b6cff"), 0.5, 1.9, 6.5, 0.55, 0.32)
    _spawn_flash(hpos + Vector3(0.0, 1.8, 0.0), Color("#9cc8ff"), 2.8, 0.34, 0.5)
    _spawn_ring(hit_c + Vector3(0.0, 0.08, 0.0), 2.0, 32.0, 1.0, Color("#ff5a1a"), 0.55, 0.0, Vector3.UP, "med")
    _spawn_ring(hit_c + Vector3(0.0, 0.08, 0.0), 1.2, 22.0, 0.9, Color("#ffb24a"), 0.42, 0.1, Vector3.UP, "thin")
func _update_sequences(dt:float) -> void:
    _update_dash(dt)
    _update_fireball(dt)
    _update_rasengan(dt)
    _update_kirin(dt)
    _update_sakura(dt)
    _update_slam(dt)
    _update_meteor(dt)
func _update_dash(dt:float) -> void:
    if _dash.is_empty():
        return
    var d:Dictionary = _dash
    d["t"] = float(d["t"]) + dt
    var t:= float(d["t"])
    var dur:= float(d["dur"])
    var k:= clampf(t / dur, 0.0, 1.0)
    var cur:=(d["from"] as Vector3).lerp(d["to"] as Vector3, _ease_out(k))
    var fwd:=(d["to"] as Vector3) -(d["from"] as Vector3)
    if fwd.length() > 0.01:
        fwd = fwd.normalized()
    var acc:= float(d["spawn_acc"]) + dt
    while acc > 0.012:
        acc -= 0.012
        if not _has_budget():
            break
        if _rng.randf() < 0.65:
            _spawn_sprite(cur + Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf_range(0.5, 1.7), _rng.randf_range(-0.6, 0.6)), Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(0.4, 1.8), _rng.randf_range(-1.2, 1.2)), Color("#ffb7d2") if _rng.randf() < 0.65 else Color("#fff2f7"), 0.34, 0.2, _rng.randf_range(0.8, 1.4), 0.95, false, "petal", 3.0, 2.0)
        else:
            _spawn_sprite(cur + Vector3(0.0, _rng.randf_range(0.5, 1.3), 0.0), - fwd * _rng.randf_range(1.0, 2.5) + Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf_range(0.0, 0.6), _rng.randf_range(-0.4, 0.4)), Color("#ffd6e4"), 0.9, 0.15, 0.28, 0.7, true, "soft", 0.0, 2.0)
    d["spawn_acc"] = acc
    var ra:= float(d["ring_acc"]) + dt
    while ra > 0.055:
        ra -= 0.055
        _spawn_ring(Vector3(cur.x, cur.y + 0.07, cur.z), 0.35, 1.5, 0.32, Color("#ff9ec4"), 0.68, 0.0, Vector3.UP, "thin")
        _dust(Vector3(cur.x, cur.y, cur.z), 1, 0.35, Color("#efe3e8"), 0.65, 0.7, 0.0, 1.4)
    d["ring_acc"] = ra
    if t >= dur:
        _cleanup_dash()
func _update_fireball(dt:float) -> void:
    if _fireball.is_empty():
        return
    var f:Dictionary = _fireball
    f["t"] = float(f["t"]) + dt
    var t:= float(f["t"])
    var flight:= float(f["flight"])
    var root:Node3D = f["root"]
    if root == null or not is_instance_valid(root):
        _fireball ={}
        return
    var fwd:Vector3 = f["dir"]
    var pos:=(f["from"] as Vector3) + fwd *(float(f["speed"]) * minf(t, flight))
    root.position = pos
    var rings:Array = root.get_meta("rings", [])
    for ri in rings.size():
        var rn:Node3D = rings[ri]
        if rn != null and is_instance_valid(rn):
            rn.rotation = rn.rotation + Vector3(dt *(6.5 + 2.4 * ri), dt *(10.0 + 3.2 * ri), dt *(4.0 + 1.8 * ri))
    var core:MeshInstance3D = root.get_meta("core", null)
    if core != null and is_instance_valid(core):
        core.scale = Vector3.ONE *(0.85 *(0.95 + 0.14 * sin(t * 44.0)))
    f["trail_t"] = float(f["trail_t"]) + dt
    while float(f["trail_t"]) > 0.022:
        f["trail_t"] = float(f["trail_t"]) - 0.022
        if not _has_budget():
            break
        var off:= Vector3(_rng.randf_range(-0.35, 0.35), _rng.randf_range(-0.3, 0.4), _rng.randf_range(-0.35, 0.35))
        _spawn_sprite(pos + off, - fwd * _rng.randf_range(1.5, 3.5) + Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(0.2, 1.6), _rng.randf_range(-1.0, 1.0)), Color("#ffb347") if _rng.randf() < 0.6 else Color("#ffe6a0"), _rng.randf_range(0.28, 0.48), 0.05, _rng.randf_range(0.3, 0.55), 0.92, true, "soft", -0.6, 1.4)
    f["smoke_t"] = float(f["smoke_t"]) + dt
    while float(f["smoke_t"]) > 0.075:
        f["smoke_t"] = float(f["smoke_t"]) - 0.075
        if not _has_budget():
            break
        _spawn_sprite(pos - fwd * 0.5 + Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(-0.1, 0.4), _rng.randf_range(-0.3, 0.3)), - fwd * 1.2 + Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf_range(0.4, 1.0), _rng.randf_range(-0.4, 0.4)), Color("#6a5a52"), 0.45, 1.4, 0.7, 0.34, false, "soft", 0.0, 1.8)
    if t >= flight:
        _fireball_explode(pos, float(f["radius_w"]), false)
func _fireball_explode(pos_w:Vector3, radius_w:float, from_event:bool) -> void:
    if _fireball.is_empty() and from_event and _clock < _fireball_done_until:
        return
    if not from_event:
        _fireball_done_until = _clock + 0.25
    if not _fireball.is_empty():
        var root = _fireball.get("root")
        if root != null and is_instance_valid(root):
            root.queue_free()
        _fireball ={}
    var c:= pos_w + Vector3(0.0, 0.9, 0.0)
    _spawn_flash(c, Color(1.0, 0.95, 0.8), radius_w * 0.34, 0.2, 0.92)
    _spawn_flash(c, Color("#ff7a1a"), radius_w * 0.78, 0.38, 0.72)
    _spawn_flash(c + Vector3(0.0, 0.3, 0.0), Color("#ff4a1a"), radius_w * 1.05, 0.56, 0.4)
    _spawn_ring(pos_w + Vector3(0.0, 0.08, 0.0), 0.4, radius_w * 1.25, 0.42, Color("#ffb347"), 0.86, 0.0, Vector3.UP, "med")
    _spawn_ring(pos_w + Vector3(0.0, 0.08, 0.0), 0.3, radius_w * 1.7, 0.64, Color("#ff6a1a"), 0.62, 0.03, Vector3.UP, "thin")
    _spawn_ring(pos_w + Vector3(0.0, 0.95, 0.0), 0.5, radius_w * 0.95, 0.5, Color("#ffd27a"), 0.66, 0.02, _cam_right_axis(), "thin")
    _spawn_decal(pos_w + Vector3(0.0, 0.045, 0.0), radius_w * 0.95, Color("#1c1210"), 0.42, 2.6)
    _spawn_cracks(pos_w, radius_w * 1.05, 7, Color("#ff9a3a"), Color("#fff0c0"), 0.18, 1.3)
    _burst(c, 26, Color("#ffb347"), 5.2, 3.6, 0.42, 0.06, 0.6, true, "soft", 1.4, 0.92)
    _burst(c, 12, Color("#ffe6a0"), 3.4, 2.4, 0.3, 0.05, 0.45, true, "soft", 1.0, 0.92)
    _dust(pos_w, 12 + int(radius_w * 2.0), radius_w * 0.55, Color("#5a4a44"), 1.0, 1.1, 0.02, 3.0)
    _camera_push(0.9, 0.16, 0.95, -2.5, -1.0)
    if _overlay != null:
        _overlay.flash(0.22, Color(1.0, 0.86, 0.66))
func _update_rasengan(dt:float) -> void:
    if _rasengan.is_empty():
        return
    var s:Dictionary = _rasengan
    s["t"] = float(s["t"]) + dt
    var t:= float(s["t"])
    if bool(s.get("exploded", false)):
        s["post"] = float(s.get("post", 0.0)) + dt
        if float(s["post"]) > 0.3:
            _cleanup_rasengan()
        return
    var root:Node3D = s["root"]
    if root == null or not is_instance_valid(root):
        _cleanup_rasengan()
        return
    var flight:= float(s["flight"])
    var spin_time:= float(s["spin"])
    var base_r:= float(s["base_r"])
    var target:Vector3 = s["target"]
    var dirv:Vector3 = s["dir"]
    var seed_v:= float(s["seed"])
    if t < flight:
        var k:= t / flight
        var e:= _ease_out(k)
        var pos:=(s["from"] as Vector3).lerp(target, e) + Vector3(0.0, sin(k * PI) * 0.65, 0.0)
        root.position = pos
        var rs:= 0.82 + 0.32 * e
        root.scale = Vector3.ONE *(rs + 0.035 * sin(t * 36.0 + seed_v))
        root.rotation.y += dt * 7.5
        _rasengan_spin_children(root, dt, t, 1.0)
        _rasengan_trail(s, pos, dirv, dt, false)
    else:
        var k2:= clampf((t - flight) / spin_time, 0.0, 1.0)
        var grow:= 1.0 + 0.52 * _ease_out(k2)
        root.position = target
        root.scale = Vector3.ONE *(grow + 0.05 * sin(t * 44.0 + seed_v))
        root.rotation.y += dt *(8.0 + 10.0 * k2)
        _rasengan_spin_children(root, dt, t, 1.5 + k2)
        s["spin_t"] = float(s.get("spin_t", 0.0)) + dt
        _rasengan_trail(s, target, dirv, dt, true)
        if k2 >= 1.0:
            _rasengan_explode(target, s["tgt_ground"], float(s["blast_r"]), base_r)
func _rasengan_spin_children(root:Node3D, dt:float, t:float, speed_mul:float) -> void:
    var rings:Array = root.get_meta("rings", [])
    for ri in rings.size():
        var rn:Node3D = rings[ri]
        if rn != null and is_instance_valid(rn):
            rn.rotation = rn.rotation + Vector3(dt *(6.0 + 2.0 * ri) * speed_mul, dt *(9.5 + 2.6 * ri) * speed_mul, dt *(4.0 + 1.6 * ri) * speed_mul)
    var core:MeshInstance3D = root.get_meta("core", null)
    if core != null and is_instance_valid(core):
        core.scale = Vector3.ONE *(0.95 + 0.16 * sin(t * 42.0))
func _rasengan_trail(s:Dictionary, pos:Vector3, dirv:Vector3, dt:float, spinning:bool) -> void:
    var seed_v:= float(s["seed"])
    s["trail_acc"] = float(s.get("trail_acc", 0.0)) + dt
    while float(s["trail_acc"]) > 0.026:
        s["trail_acc"] = float(s["trail_acc"]) - 0.026
        if not _has_budget():
            break
        var a:= _rng.randf() * TAU_F
        var el:= _rng.randf_range(-1.0, 1.0)
        var rr:= _rng.randf_range(0.5, 1.3) * float(s["base_r"])
        var off:= Vector3(cos(a) * rr, el * rr * 0.6, sin(a) * rr)
        var col:= Color("#9fe0ff") if _rng.randf() < 0.65 else Color("#f2fbff")
        if spinning:
            var p_in:= pos + Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(3.8, 6.0) * float(s["base_r"]) * 0.6 + Vector3(0.0, _rng.randf_range(-0.6, 1.8), 0.0)
            _spawn_sprite(p_in, (pos + off - p_in) / 0.24, col, _rng.randf_range(0.36, 0.62), 0.08, 0.24, 0.88, true, "soft", 0.0, 0.6)
        else:
            _spawn_sprite(pos - dirv * 0.5 + off * 0.7, - dirv * _rng.randf_range(1.5, 3.5) + off * 1.8 + Vector3(0.0, _rng.randf_range(0.2, 1.4), 0.0), col, _rng.randf_range(0.36, 0.66), 0.07, _rng.randf_range(0.28, 0.5), 0.9, true, "soft", 0.0, 1.4)
    s["ring_acc"] = float(s.get("ring_acc", 0.0)) + dt
    while float(s["ring_acc"]) > 0.075:
        s["ring_acc"] = float(s["ring_acc"]) - 0.075
        var r0:= 0.5 * float(s["base_r"])
        var r1:=(1.7 + 0.6 * sin(seed_v + _clock * 2.0)) * float(s["base_r"]) *(1.25 if spinning else 1.0)
        _spawn_ring(pos, r0, maxf(r1, r0 + 0.5), 0.42, Color("#2fa8ff") if _rng.randf() < 0.7 else Color("#dff6ff"), 0.58, 0.0, dirv, "thin")
func _rasengan_explode(target:Vector3, ground:Vector3, blast_r:float, base_r:float) -> void:
    if _rasengan.is_empty() or bool(_rasengan.get("exploded", false)):
        return
    _rasengan["exploded"] = true
    _rasengan["post"] = 0.0
    var root = _rasengan.get("root")
    if root != null and is_instance_valid(root):
        root.queue_free()
    _rasengan["root"] = null
    _spawn_ring(target, base_r * 2.6, 0.35, 0.13, Color("#eaffff"), 0.92, 0.0, Vector3.UP, "thin")
    _spawn_flash(target, Color("#bfeaff"), base_r * 2.0, 0.12, 0.8)
    _spawn_flash(target, Color(1, 1, 1), blast_r * 0.38, 0.2, 0.94, 0.09)
    _spawn_flash(target, Color("#6fc8ff"), blast_r * 0.68, 0.36, 0.68, 0.09)
    _spawn_flash(target + Vector3(0.0, 0.4, 0.0), Color("#2f7dff"), blast_r * 1.0, 0.58, 0.38, 0.11)
    _spawn_ring(ground + Vector3(0.0, 0.08, 0.0), blast_r * 0.25, blast_r * 1.05, 0.44, Color("#eaf7ff"), 0.88, 0.09, Vector3.UP, "thin")
    _spawn_ring(ground + Vector3(0.0, 0.08, 0.0), blast_r * 0.2, blast_r * 1.32, 0.66, Color("#2fa8ff"), 0.82, 0.12, Vector3.UP, "med")
    _spawn_ring(ground + Vector3(0.0, 0.08, 0.0), blast_r * 0.15, blast_r * 1.62, 0.9, Color("#2f7dff"), 0.5, 0.15, Vector3.UP, "thin")
    _spawn_ring(target, blast_r * 0.3, blast_r * 0.95, 0.5, Color("#7fd4ff"), 0.62, 0.1, _cam_right_axis(), "thin")
    _spawn_cracks(ground, blast_r * 0.95, 11, Color("#2f8cff"), Color("#f2fbff"), 0.3, 2.2, 0.12)
    _spawn_decal(ground + Vector3(0.0, 0.045, 0.0), blast_r * 0.8, Color("#0a1a26"), 0.42, 3.0)
    _burst(target, 36, Color("#9fe0ff"), 9.0, 4.6, 0.5, 0.06, 0.75, true, "soft", 1.5, 0.92, 0.08)
    _burst(target, 16, Color(1, 1, 1), 6.5, 3.0, 0.38, 0.05, 0.5, true, "soft", 1.2, 0.95, 0.08)
    _dust(ground, 22, blast_r * 0.6, Color("#dfe8ee"), 1.25, 1.35, 0.1, 4.2)
    _camera_push(0.8, 0.34, 2.0, -5.0, -3.0)
    if _overlay != null:
        _overlay.flash(0.62, Color(0.92, 0.97, 1.0))
        _overlay.speed_lines(0.82, Color(0.62, 0.84, 1.0), 0.56)
func _update_kirin(dt:float) -> void:
    if _kirin.is_empty():
        return
    var s:Dictionary = _kirin
    s["t"] = float(s["t"]) + dt
    var t:= float(s["t"])
    var fall:= float(s["fall"])
    var interval:= float(s["interval"])
    var ticks:= int(s["ticks"])
    var end_age:= float(s["end_age"])
    var target:Vector3 = s["target"]
    var origin:Vector3 = s["origin"]
    var radius_w:= float(s["radius"])
    var root = s.get("root")
    var cloud_on:= t < end_age - 0.35
    var fade:= clampf(t / 0.4, 0.0, 1.0) *(1.0 if cloud_on else clampf(1.0 -(t -(end_age - 0.35)) / 0.45, 0.0, 1.0))
    if root != null and is_instance_valid(root):
        _update_cloud_root(root, dt, fade)
    var fired:Dictionary = s["fired"]
    if _overlay != null:
        if t < end_age - 0.35:
            _overlay.set_veil(0.54, Color(0.03, 0.04, 0.09))
        else:
            _overlay.set_veil(0.0, Color(0.03, 0.04, 0.09))
    if t < fall:
        var ca:= float(s["charge_acc"]) + dt
        while ca > 0.07:
            ca -= 0.07
            var a:= Vector3(_rng.randf_range(-1.8, 1.8), _rng.randf_range(0.2, 2.6), _rng.randf_range(-1.4, 1.4))
            var b:= Vector3(_rng.randf_range(-1.8, 1.8), _rng.randf_range(0.2, 2.6), _rng.randf_range(-1.4, 1.4))
            _spawn_lightning(origin + Vector3(0.0, 1.2, 0.0) + a, origin + Vector3(0.0, 1.2, 0.0) + b, Color("#5f8cff"), Color("#f2f8ff"), 0.07, 0.15, 0.0, 1.3, 6, 0)
        s["charge_acc"] = ca
        var sa:= float(s["spark_acc"]) + dt
        while sa > 0.045:
            sa -= 0.045
            if _has_budget():
                var ang:= _rng.randf() * TAU_F
                var rr:= radius_w * _rng.randf_range(0.2, 0.9)
                _spawn_sprite(target + Vector3(cos(ang) * rr, _rng.randf_range(0.1, 0.5), sin(ang) * rr), Vector3(0.0, _rng.randf_range(1.8, 4.0), 0.0), Color("#8fb8ff") if _rng.randf() < 0.7 else Color("#eaf4ff"), _rng.randf_range(0.26, 0.46), 0.05, _rng.randf_range(0.35, 0.6), 0.85, true, "soft", 0.0, 1.0)
        s["spark_acc"] = sa
    if t >= fall and not bool(fired.get(1, false)):
        fired[1] = true
        s["fired"] = fired
        _kirin_main_strike()
        s["charge_acc"] = 0.0
        s["spark_acc"] = 0.0
    for k in range(2, ticks + 1):
        if bool(fired.get(k, false)):
            continue
        var sched:= fall + float(k - 1) * interval
        if t >= sched + 0.07:
            fired[k] = true
            s["fired"] = fired
            _kirin_volley(k, [])
    if t >= end_age + 0.4:
        _cleanup_kirin()
func _kirin_main_strike() -> void:
    if _kirin.is_empty():
        return
    var target:Vector3 = _kirin["target"]
    var radius_w:= float(_kirin["radius"])
    var blue:= Color("#3f7dff")
    var white:= Color("#ffffff")
    var hot:= Color("#eaf4ff")
    _spawn_lightning(target + Vector3(2.2, 29.0, -4.5), target + Vector3(0.0, 0.15, 0.0), blue, white, 0.72, 0.44, 0.0, 1.05, 15, 4)
    _spawn_lightning(target + Vector3(-4.5, 25.0, 2.5), target + Vector3(-0.6, 0.1, 0.2), Color("#7fb4ff"), hot, 0.34, 0.36, 0.025, 1.15, 12, 2)
    _spawn_lightning(target + Vector3(4.5, 23.0, 3.0), target + Vector3(0.8, 0.1, -0.3), Color("#4f8cff"), hot, 0.24, 0.32, 0.05, 1.25, 11, 1)
    _spawn_lightning(target + Vector3(0.0, 27.0, -1.5), target + Vector3(0.1, 0.2, 0.05), white, white, 0.26, 0.38, 0.0, 0.9, 15, 0)
    _spawn_flash(target + Vector3(0.0, 0.9, 0.0), Color(1, 1, 1), radius_w * 0.34, 0.2, 0.95)
    _spawn_flash(target + Vector3(0.0, 1.1, 0.0), Color("#7fbaff"), radius_w * 0.62, 0.36, 0.72)
    _spawn_flash(target + Vector3(0.0, 1.2, 0.0), Color("#3f6cff"), radius_w * 0.98, 0.6, 0.4)
    _spawn_flash(target + Vector3(0.0, 0.4, 0.0), Color("#9fd0ff"), radius_w * 0.82, 0.38, 0.48)
    _spawn_ring(target + Vector3(0.0, 0.08, 0.0), radius_w * 0.25, radius_w * 1.04, 0.46, hot, 0.9, 0.0, Vector3.UP, "thin")
    _spawn_ring(target + Vector3(0.0, 0.08, 0.0), radius_w * 0.2, radius_w * 1.28, 0.66, blue, 0.86, 0.03, Vector3.UP, "med")
    _spawn_ring(target + Vector3(0.0, 0.08, 0.0), radius_w * 0.15, radius_w * 1.6, 0.92, Color("#6f5cff"), 0.55, 0.07, Vector3.UP, "thin")
    _spawn_ring(target + Vector3(0.0, 1.0, 0.0), radius_w * 0.3, radius_w * 0.9, 0.5, hot, 0.62, 0.02, _cam_right_axis(), "thin")
    _spawn_cracks(target, clampf(radius_w * 0.95, 3.5, 9.5), 11, blue, hot, 0.3, 2.6, 0.02)
    _spawn_decal(target + Vector3(0.0, 0.045, 0.0), radius_w * 0.8, Color("#0c1220"), 0.55, 3.2)
    _burst(target + Vector3(0.0, 1.0, 0.0), 38, blue, 8.0, 4.4, 0.48, 0.06, 0.65, true, "soft", 1.4, 0.92, 0.02)
    _burst(target + Vector3(0.0, 1.0, 0.0), 18, Color(1, 1, 1), 5.6, 3.2, 0.36, 0.05, 0.45, true, "soft", 1.0, 0.95, 0.02)
    _dust(target, 20, radius_w * 0.55, Color("#d8dce6"), 1.3, 1.4, 0.05, 4.4)
    _camera_push(0.76, 0.3, 2.2, -5.0, -3.0)
    if _overlay != null:
        _overlay.flash(0.62, Color(0.88, 0.94, 1.0))
        _overlay.speed_lines(0.84, Color(0.72, 0.86, 1.0), 0.56)
    _show_title("麒麟", "宇 智 波 佐 助 · 奥 义", Color("#6aa8ff"), "ult", 1.12)
func _kirin_volley(tick_idx:int, event_bolts:Array) -> void:
    if _kirin.is_empty():
        return
    var target:Vector3 = _kirin["target"]
    var target_px:Vector2 = _kirin["target_px"]
    var radius_px:= float(_kirin["radius_px"])
    var blue:= Color("#3f7dff")
    var hot:= Color("#eaf4ff")
    var spots:Array =[]
    if not event_bolts.is_empty():
        for b in event_bolts:
            if b is Dictionary and(b as Dictionary).has("to"):
                spots.append((b as Dictionary).get("to"))
    if spots.is_empty():
        for i in 6:
            var a:= _rng.randf() * TAU_F
            var rr:= sqrt(_rng.randf()) * radius_px * 0.9
            spots.append(target_px + Vector2(cos(a), sin(a)) * rr)
    for i in spots.size():
        if not _has_budget():
            break
        var to_px_v = spots[i]
        if not(to_px_v is Vector2):
            continue
        var to_px:Vector2 = to_px_v
        var g:= _world(to_px)
        var to_w:= g + Vector3(0.0, 0.22, 0.0)
        var from_w:= to_w + Vector3(_rng.randf_range(-2.2, 2.2), _rng.randf_range(8.0, 12.5), _rng.randf_range(-1.8, 0.8))
        var dl:= float(i) * 0.018 + 0.01
        _spawn_lightning(from_w, to_w, blue if i % 2 == 0 else Color("#7fb4ff"), hot, _rng.randf_range(0.14, 0.26), 0.3, dl, 1.15, 9, 1)
        _spawn_flash(to_w + Vector3(0.0, 0.5, 0.0), Color(1, 1, 1), 0.8, 0.13, 0.9, dl)
        _spawn_flash(to_w + Vector3(0.0, 0.6, 0.0), blue, 1.7, 0.26, 0.56, dl)
        _spawn_ring(g + Vector3(0.0, 0.07, 0.0), 0.35, 2.3, 0.36, hot, 0.8, dl, Vector3.UP, "thin")
        _spawn_ring(g + Vector3(0.0, 0.07, 0.0), 0.2, 1.6, 0.3, blue, 0.72, dl, Vector3.UP, "thin")
        _burst(to_w, 5, blue, 3.4, 2.4, 0.3, 0.05, 0.36, true, "soft", 2.2, 0.9, dl)
        if i < 3:
            _spawn_lightning(g + Vector3(_rng.randf_range(-1.0, 1.0), 0.05, _rng.randf_range(-1.0, 1.0)), g + Vector3(_rng.randf_range(-2.4, 2.4), 0.05, _rng.randf_range(-2.4, 2.4)), blue, hot, 0.09, 0.4, dl, 1.4, 7, 1)
    _camera_push(0.94, 0.08, 0.55, -1.5, -0.8)
    if _overlay != null:
        _overlay.flash(0.12, Color(0.82, 0.9, 1.0))
func _update_sakura(dt:float) -> void:
    if _sakura.is_empty():
        return
    var s:Dictionary = _sakura
    s["t"] = float(s["t"]) + dt
    var t:= float(s["t"])
    var c:Vector3 = s["origin"]
    if not bool(s.get("released", false)):
        var charge:= float(s["charge"])
        if t >= charge + 0.05:
            _sakura_release({})
            return
        var hand:= c + Vector3(0.0, 1.15, 0.0)
        var acc:= float(s["spark_acc"]) + dt
        while acc > 0.018:
            acc -= 0.018
            if _has_budget():
                var a:= _rng.randf() * TAU_F
                var rr:= _rng.randf_range(1.8, 3.8)
                var from:= hand + Vector3(cos(a) * rr, _rng.randf_range(-0.4, 1.8), sin(a) * rr)
                var to:= hand + Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(-0.2, 0.4), _rng.randf_range(-0.3, 0.3))
                var col:= Color("#ff9ec4") if _rng.randf() < 0.65 else Color("#fff0f6")
                _spawn_sprite(from, (to - from) / 0.2, col, _rng.randf_range(0.36, 0.56), 0.08, 0.2, 0.92, true, "soft", 0.0, 0.0)
        s["spark_acc"] = acc
        var ra:= float(s["ring_acc"]) + dt
        while ra > 0.085:
            ra -= 0.085
            var frac:= clampf(t / maxf(0.05, charge), 0.0, 1.0)
            _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.9 - 0.35 * frac, 2.6 + 1.0 * frac, 0.36, Color("#ff8fb8"), 0.55 + 0.35 * frac, 0.0, Vector3.UP, "thin")
            _spawn_ring(hand, 1.9 - 0.5 * frac, 0.5, 0.24, Color("#fff0f6"), 0.72, 0.0, _cam_right_axis(), "thin")
            if frac > 0.55 and _has_budget():
                _spawn_flash(hand, Color("#ffc6dc"), 1.3 + 1.2 * frac, 0.2, 0.55)
        s["ring_acc"] = ra
        return
    s["post"] = float(s.get("post", 0.0)) + dt
    var fist = s.get("fist")
    if fist != null and is_instance_valid(fist):
        s["fist_t"] = float(s.get("fist_t", 0.0)) + dt
        var fk:= clampf(float(s["fist_t"]) / maxf(0.04, float(s["fist_dur"])), 0.0, 1.0)
        var fe:= 1.0 - pow(1.0 - fk, 2.2)
        var from_w:Vector3 = s["fist_from"]
        var to_w:Vector3 = s["fist_to"]
        var fdir:Vector3 = s["fist_dir"]
        fist.position = from_w.lerp(to_w, fe) + Vector3(0.0, sin(fk * PI) * 0.4, 0.0)
        var pulse:= 1.0 + 0.08 * sin(float(s["fist_t"]) * 48.0)
        fist.scale = Vector3.ONE *(0.82 + 0.36 * fe) * pulse
        if _has_budget():
            var col:= Color("#ffc6dc") if _rng.randf() < 0.6 else Color("#fff0f6")
            _spawn_sprite(fist.position + Vector3(_rng.randf_range(-0.9, 0.9), _rng.randf_range(-0.6, 0.7), _rng.randf_range(-0.9, 0.9)), - fdir * _rng.randf_range(2.0, 4.0) + Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(0.2, 1.2), _rng.randf_range(-1.0, 1.0)), col, _rng.randf_range(0.6, 1.0), 0.1, 0.32, 0.85, true, "soft", 0.0, 2.0)
            if _rng.randf() < 0.7:
                _spawn_sprite(fist.position + Vector3(_rng.randf_range(-1.3, 1.3), _rng.randf_range(-0.4, 1.0), _rng.randf_range(-1.3, 1.3)), Vector3(_rng.randf_range(-2.2, 2.2), _rng.randf_range(0.8, 2.8), _rng.randf_range(-2.2, 2.2)), Color("#ffb7d2") if _rng.randf() < 0.6 else Color("#fff2f7"), 0.36, 0.2, _rng.randf_range(1.0, 1.6), 0.95, false, "petal", 3.2, 2.0)
        if fk >= 1.0:
            fist.queue_free()
            s["fist"] = null
    if s.get("fist", null) == null and float(s.get("post", 0.0)) > maxf(1.4, float(s.get("fist_dur", 0.3)) + 0.9):
        _sakura ={}
func _sakura_release(ev:Dictionary) -> void:
    if _sakura.is_empty() or bool(_sakura.get("released", false)):
        return
    var s:Dictionary = _sakura
    s["released"] = true
    s["post"] = 0.0
    var origin_px:Vector2 = s["origin_px"]
    var dir:Vector2 = s["dir"]
    var range_px:= float(s["range"])
    var half_px:= float(s["half"])
    if dir.length() < 0.001:
        dir = Vector2(1.0, 0.0)
    dir = dir.normalized()
    if not ev.is_empty():
        origin_px = _v2(ev, "origin", origin_px)
        var dv:= _v2(ev, "dir", dir)
        if dv.length() > 0.001:
            dir = dv.normalized()
        range_px = _fl(ev, "range", range_px)
        half_px = _fl(ev, "half_width", half_px)
    var focal_px:= origin_px + dir * minf(260.0, range_px)
    if not ev.is_empty():
        focal_px = _v2(ev, "primary_pos", focal_px)
    s["origin_px"] = origin_px
    s["dir"] = dir
    s["range"] = range_px
    s["half"] = half_px
    var origin_w:= _world(origin_px)
    var fwd:= Vector3(dir.x, 0.0, dir.y)
    var perp:= Vector3(- fwd.z, 0.0, fwd.x)
    var range_w:= clampf(range_px * PX2M, 5.0, 26.0)
    var half_w:= clampf(half_px * PX2M, 0.9, 4.0)
    var focal_w:= _world(focal_px)
    var focal_dist:= clampf((focal_w - origin_w).length(), 1.2, range_w)
    var fist_dur:= clampf(focal_dist / 62.0, 0.1, 0.34)
    var ang:= atan2(fwd.z, fwd.x)
    var fist:= Node3D.new()
    fist.name = "SakuraFist"
    var add_mesh:= func(mesh:Mesh, mat:Material, scl:Vector3, off:Vector3) -> MeshInstance3D:
        var mi:= MeshInstance3D.new()
        mi.mesh = mesh
        mi.material_override = mat
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        mi.scale = scl
        mi.position = off
        fist.add_child(mi)
        return mi
    add_mesh.call(_mesh_sphere(), _add_mat(Color("#ff4f9a"), 0.3), Vector3(5.4, 5.4, 5.4), Vector3.ZERO)
    add_mesh.call(_mesh_sphere(), _mix_mat(Color("#ff4f9a"), 0.9), Vector3(2.9, 2.9, 2.9), Vector3.ZERO)
    add_mesh.call(_mesh_sphere(), _lit_mat(Color("#fff0f6"), 1.3), Vector3(1.6, 1.6, 1.6), Vector3.ZERO)
    for ki in 4:
        var kx:=(float(ki) - 1.5) * 0.62
        var kz:= 0.95 if ki < 2 else -0.3
        add_mesh.call(_mesh_sphere(), _mix_mat(Color("#ffd6e4"), 0.96), Vector3(1.05, 1.05, 1.05), fwd *(1.15 + 0.2 * float(ki % 2)) + perp * kx + Vector3(0.0, 0.35 - 0.4 * float(ki / 2), 0.0) + fwd * kz * 0.25)
    add_mesh.call(_mesh_sphere(), _add_mat(Color("#ff4f9a"), 0.5), Vector3(1.7, 1.8, 2.8), - fwd * 2.2)
    _fx_root.add_child(fist)
    var fist_from:= origin_w + Vector3(0.0, 1.05, 0.0) + fwd * 1.0
    fist.position = fist_from
    s["fist"] = fist
    s["fist_from"] = fist_from
    s["fist_to"] = focal_w + Vector3(0.0, 1.05, 0.0) + fwd * 1.0
    s["fist_t"] = 0.0
    s["fist_dur"] = fist_dur
    s["fist_dir"] = fwd
    var lane_pts:= PackedVector3Array()
    for j in 8:
        lane_pts.append(origin_w + Vector3(0.0, 0.06, 0.0) + fwd *(range_w * float(j) / 7.0))
    var lane_lines:Array =[
        {"pts":lane_pts, "w":half_w * 2.0, "color":Color("#ff4f94"), "a":0.32, "taper":2},
        {"pts":lane_pts, "w":half_w * 0.55, "color":Color("#fff0f6"), "a":0.7, "taper":2},
    ]
    _add_lines(lane_lines, "ground", 0.85, 1.0, fist_dur, 1.25, false, 0.0)
    var crack_lines:Array =[]
    for li in 4:
        var pts:= PackedVector3Array()
        var lat0:= perp *((float(li) - 1.5) * half_w * 0.42)
        for j in 9:
            var u:= float(j) / 8.0
            var p:= origin_w + Vector3(0.0, 0.075, 0.0) + fwd *(range_w * 0.96 * u) + lat0 + perp *(half_w * 0.45 * sin(u * 8.0 + float(li) * 2.3) * u)
            pts.append(p)
        crack_lines.append({"pts":pts, "w":0.34, "color":Color("#fff0f6"), "a":0.9, "taper":2})
        crack_lines.append({"pts":pts, "w":1.25, "color":Color("#ff4f94") if li % 2 == 0 else Color("#ff9a3a"), "a":0.42, "taper":2})
    _add_lines(crack_lines, "ground", 1.5, 1.0, fist_dur + 0.02, 1.3, false, 0.0)
    var burst_r:= clampf(3.4 + half_w * 2.2 + focal_dist * 0.3, 4.0, 9.5)
    var fg:= focal_w
    _spawn_flash(fg + Vector3(0.0, 1.0, 0.0), Color(1, 1, 1), burst_r * 0.36, 0.2, 0.95, fist_dur)
    _spawn_flash(fg + Vector3(0.0, 1.0, 0.0), Color("#ff9ec4"), burst_r * 0.68, 0.36, 0.74, fist_dur)
    _spawn_flash(fg + Vector3(0.0, 0.5, 0.0), Color("#ff4f94"), burst_r * 1.02, 0.58, 0.42, fist_dur + 0.02)
    _spawn_ring(fg + Vector3(0.0, 0.08, 0.0), 0.5, burst_r * 1.02, 0.44, Color("#ffe6f0"), 0.9, fist_dur, Vector3.UP, "thin")
    _spawn_ring(fg + Vector3(0.0, 0.08, 0.0), 0.35, burst_r * 1.32, 0.66, Color("#ff5fa2"), 0.88, fist_dur + 0.03, Vector3.UP, "med")
    _spawn_ring(fg + Vector3(0.0, 0.08, 0.0), 0.25, burst_r * 1.62, 0.92, Color("#ff9a3a"), 0.5, fist_dur + 0.06, Vector3.UP, "thin")
    _spawn_ring(fg + Vector3(0.0, 1.0, 0.0), 0.4, burst_r * 0.9, 0.5, Color("#ffc6dc"), 0.68, fist_dur + 0.02, _cam_right_axis(), "thin")
    _spawn_cracks(fg, burst_r * 0.95, 10, Color("#ff4f94"), Color("#fff0f6"), 0.28, 2.0, fist_dur + 0.02)
    _spawn_decal(fg + Vector3(0.0, 0.045, 0.0), burst_r * 0.8, Color("#2a1620"), 0.42, 2.8, fist_dur)
    _petals(fg + Vector3(0.0, 1.0, 0.0), 30, 7.0, 4.2, fist_dur, 0.38)
    _petals(fg + Vector3(0.0, 0.8, 0.0), 14, 3.4, 2.6, fist_dur + 0.06, 0.32)
    _dust(fg, 20, burst_r * 0.5, Color("#efe3e8"), 1.2, 1.3, fist_dur + 0.02, 4.0)
    _burst(fg + Vector3(0.0, 1.0, 0.0), 22, Color("#ffc6dc"), 7.5, 4.2, 0.44, 0.06, 0.6, true, "soft", 1.4, 0.92, fist_dur)
    var remain:= maxf(0.0, range_w - focal_dist)
    for f in[0.25, 0.5, 0.75, 0.98]:
        var p:= fg + fwd *(remain * float(f))
        var dl:= fist_dur + 0.06 + 0.085 * float(f)
        _spawn_ring(p + Vector3(0.0, 0.08, 0.0), 0.7, half_w * 2.0 + 1.4, 0.42, Color("#ffd6e4") if int(float(f) * 100.0) % 2 == 0 else Color("#ff5fa2"), 0.78, dl, Vector3.UP, "med")
        _spawn_ring(p + Vector3(0.0, 0.08, 0.0), 0.4, half_w * 1.4 + 0.8, 0.32, Color("#fff0f6"), 0.68, dl, Vector3.UP, "thin")
        _spawn_ring(p + Vector3(0.0, 0.9, 0.0), 0.5, half_w + 1.6, 0.36, Color("#ffc6dc"), 0.62, dl, fwd, "thin")
        _dust(p, 6, half_w * 0.8 + 0.5, Color("#efe3e8"), 0.95, 1.0, dl, 3.2)
        if _has_budget():
            _spawn_cracks(p, half_w * 1.3 + 1.2, 4, Color("#ff9a3a"), Color("#fff0f6"), 0.16, 1.2, dl, ang, 2.0)
    _spawn_ring(origin_w + Vector3(0.0, 0.07, 0.0), 1.6, 4.8, 0.42, Color("#ff8fbe"), 0.82, 0.0, Vector3.UP, "med")
    _spawn_flash(origin_w + Vector3(0.0, 1.05, 0.0), Color("#ffc6dc"), 2.2, 0.24, 0.66)
    _spawn_flash(origin_w + Vector3(0.0, 1.05, 0.0), Color(1, 1, 1), 0.8, 0.14, 0.88)
    _camera_push(0.72, 0.34, 2.0, -5.5, -3.2)
    if _overlay != null:
        _overlay.flash(0.46, Color(1.0, 0.93, 0.96))
        _overlay.speed_lines(0.78, Color(1.0, 0.72, 0.84), 0.56)
    _show_title("认真一拳", "春 野 樱 · 奥 义", Color("#ff4f94"), "ult", 1.12)
func _sakura_burst_fx(c:Vector3, radius_w:float) -> void:
    _spawn_flash(c + Vector3(0.0, 0.9, 0.0), Color("#ffd0e0"), radius_w * 0.8, 0.36, 0.72)
    _spawn_flash(c + Vector3(0.0, 0.7, 0.0), Color("#ff8fb8"), radius_w * 1.05, 0.5, 0.46)
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.4, radius_w * 1.15, 0.44, Color("#ffd0e0"), 0.9, 0.0, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 0.07, 0.0), 0.3, radius_w * 1.5, 0.62, Color("#ff8fb8"), 0.62, 0.04, Vector3.UP, "thin")
    _spawn_cracks(c, radius_w * 0.95, 7, Color("#ff8fb8"), Color("#fff0f6"), 0.2, 1.3)
    _petals(c + Vector3(0.0, 0.8, 0.0), 22, 5.0, 3.4)
    _dust(c, 8, radius_w * 0.5, Color("#efe3e8"), 0.9, 1.0, 0.0, 2.8)
    _camera_push(0.9, 0.16, 0.8, -2.0, -1.0)
func _ensure_half_scene() -> bool:
    if _half_scene_checked:
        return _half_scene_ok
    _half_scene_checked = true
    _half_scene_ok = false
    if not ResourceLoader.exists(HALF_SUSANOO_PATH):
        return false
    var res = load(HALF_SUSANOO_PATH)
    if not(res is PackedScene):
        return false
    _half_scene = res as PackedScene
    var probe = _half_scene.instantiate()
    if probe != null:
        var aps:= probe.find_children("*", "AnimationPlayer", true, false)
        if not aps.is_empty():
            for nm in(aps[0] as AnimationPlayer).get_animation_list():
                _half_anims.append(str(nm))
        probe.free()
    _half_scene_ok = true
    return true
func _has_half_action(action:String) -> bool:
    return _ensure_half_scene() and _half_anims.has(action)
func _collect_susanoo_meshes(node:Node, out:Array) -> void:
    if node is MeshInstance3D:
        out.append(node)
    for ch in node.get_children():
        _collect_susanoo_meshes(ch, out)
func _half_model_material() -> StandardMaterial3D:
    if _half_model_mat == null:
        var m:= StandardMaterial3D.new()
        m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
        m.albedo_color = Color(0.22, 0.38, 0.98, 0.93)
        m.metallic = 0.05
        m.roughness = 0.34
        m.emission_enabled = true
        m.emission = Color(0.16, 0.36, 1.0)
        m.emission_energy_multiplier = 0.55
        m.rim_enabled = true
        m.rim = 0.9
        m.rim_tint = 0.75
        m.cull_mode = BaseMaterial3D.CULL_DISABLED
        _half_model_mat = m
    return _half_model_mat
func _half_glow_material() -> StandardMaterial3D:
    if _half_model_glow_mat == null:
        var m:= StandardMaterial3D.new()
        m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        m.albedo_color = Color(0.62, 0.84, 1.0, 0.55)
        m.cull_mode = BaseMaterial3D.CULL_DISABLED
        _half_model_glow_mat = m
    return _half_model_glow_mat
func _spawn_half_susanoo(pos:Vector3, facing:Vector2, action:String) -> Dictionary:
    if not _has_half_action(action):
        return{}
    var fwd:= Vector3(facing.x, 0.0, facing.y)
    if fwd.length() < 0.001:
        fwd = Vector3(0.0, 0.0, -1.0)
    fwd = fwd.normalized()
    var root:= Node3D.new()
    root.name = "HalfSusanoo_" + action
    root.position = pos
    root.rotation.y = atan2(- fwd.x, - fwd.z) + deg_to_rad(HALF_SUSANOO_YAW_OFFSET)
    var model:= _half_scene.instantiate() as Node3D
    if model == null:
        root.free()
        return{}
    model.name = "HalfSusanooBody"
    model.position = Vector3(0.0, - HALF_SUSANOO_SINK, 0.0)
    root.add_child(model)
    var meshes:Array =[]
    _collect_susanoo_meshes(model, meshes)
    var body_mat:= _half_model_material()
    var glow_mat:= _half_glow_material()
    for m in meshes:
        var mi:= m as MeshInstance3D
        if mi == null:
            continue
        if mi.name.to_lower().contains("blade"):
            mi.visible = false
            continue
        if mi.mesh != null:
            for si in mi.mesh.get_surface_count():
                var orig_mat:= mi.mesh.surface_get_material(si)
                var use_mat:Material = glow_mat
                if orig_mat == null or not orig_mat.resource_name.to_lower().contains("glow"):
                    use_mat = body_mat
                mi.set_surface_override_material(si, use_mat)
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    var ap:AnimationPlayer = null
    var aps:= root.find_children("*", "AnimationPlayer", true, false)
    if not aps.is_empty():
        ap = aps[0] as AnimationPlayer
        for nm in ap.get_animation_list():
            var a:= ap.get_animation(nm)
            if a != null:
                a.loop_mode = Animation.LOOP_NONE
        ap.speed_scale = 1.0
        ap.play(action, 0.0)
    var light:= OmniLight3D.new()
    light.light_color = Color("#7f9dff")
    light.light_energy = 2.3
    light.omni_range = 20.0
    light.position = Vector3(0.0, 2.8, 0.0)
    root.add_child(light)
    _fx_root.add_child(root)
    return{"root":root, "model":model, "ap":ap, "action":action}
func _rock_mesh() -> SphereMesh:
    if not _mesh_cache.has("rock"):
        var m:= SphereMesh.new()
        m.radius = 1.0
        m.height = 2.0
        m.radial_segments = 10
        m.rings = 6
        _mesh_cache["rock"] = m
    return _mesh_cache["rock"] as SphereMesh
func _rock_mat() -> StandardMaterial3D:
    if not _mat_cache.has("rock"):
        var m:= StandardMaterial3D.new()
        m.albedo_color = Color("#2e1e16")
        m.roughness = 0.9
        m.emission_enabled = true
        m.emission = Color("#ff5a1a")
        m.emission_energy_multiplier = 0.35
        _mat_cache["rock"] = m
    return _mat_cache["rock"] as StandardMaterial3D
func _spawn_rock_burst(pos:Vector3, count:int, s_min:float, s_max:float, speed:float, up:float, ground_y:float) -> void:
    var mesh:= _rock_mesh()
    var mat:= _rock_mat()
    for i in count:
        if not _has_budget():
            break
        var mi:= MeshInstance3D.new()
        mi.mesh = mesh
        mi.material_override = mat
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        var sc:= _rng.randf_range(s_min, s_max)
        mi.scale = Vector3(sc, sc * _rng.randf_range(0.6, 0.95), sc * _rng.randf_range(0.7, 1.05))
        var a:= _rng.randf() * TAU_F
        var r0:= _rng.randf_range(0.2, 2.4)
        mi.position = pos + Vector3(cos(a) * r0, _rng.randf_range(0.1, 1.8), sin(a) * r0)
        mi.rotation = Vector3(_rng.randf() * TAU_F, _rng.randf() * TAU_F, _rng.randf() * TAU_F)
        var sp:= _rng.randf_range(0.35, 1.0) * speed
        var vel:= Vector3(cos(a) * sp, _rng.randf_range(0.45, 1.0) * up, sin(a) * sp)
        _fx_root.add_child(mi)
        _debris.append({
            "node":mi, "vel":vel, "scale":mi.scale,
            "spin":Vector3(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-7.0, 7.0), _rng.randf_range(-7.0, 7.0)),
            "life":_rng.randf_range(0.75, 1.4), "size":sc, "ground_y":ground_y,
        })
func _update_debris(dt:float) -> void:
    if _debris.is_empty():
        return
    for i in range(_debris.size() - 1, -1, -1):
        var d:Dictionary = _debris[i]
        var node = d.get("node")
        if node == null or not is_instance_valid(node):
            _debris.remove_at(i)
            continue
        var n:= node as MeshInstance3D
        d["life"] = float(d["life"]) - dt
        if float(d["life"]) <= 0.0:
            n.queue_free()
            _debris.remove_at(i)
            continue
        var vel:Vector3 = d["vel"]
        vel.y -= 24.0 * dt
        vel.x *= 1.0 - 0.45 * dt
        vel.z *= 1.0 - 0.45 * dt
        var p:Vector3 = n.position + vel * dt
        var floor_y:= float(d.get("ground_y", 0.0)) + float(d.get("size", 0.5)) * 0.42
        if p.y < floor_y:
            p.y = floor_y
            if absf(vel.y) > 1.2:
                vel.y = absf(vel.y) * 0.32
                vel.x *= 0.62
                vel.z *= 0.62
                d["spin"] =(d["spin"] as Vector3) * 0.55
            else:
                vel = Vector3.ZERO
                d["spin"] = Vector3.ZERO
        d["vel"] = vel
        n.position = p
        n.rotation +=(d["spin"] as Vector3) * dt
        var life_frac:= clampf(float(d["life"]) / 0.4, 0.0, 1.0)
        n.scale =(d["scale"] as Vector3) *(0.35 + 0.65 * life_frac)
func _free_debris() -> void:
    for d in _debris:
        var n = d.get("node")
        if n != null and is_instance_valid(n):
            (n as Node).queue_free()
    _debris.clear()
func _make_phantom(center:Vector3) -> Node3D:
    var root:= Node3D.new()
    root.position = center
    var ribs:= Node3D.new()
    ribs.name = "Ribs"
    root.add_child(ribs)
    var rib_mesh_t:= _mesh_torus("thick")
    var rib_mesh_thin:= _mesh_torus("thin")
    var rib_mat:= _mix_mat(Color("#2a49c8"), 0.58)
    var edge_mat:= _add_mat(Color("#a9c8ff"), 0.85)
    var hoop_w:=[1.25, 1.62, 1.62, 1.25]
    var hoop_h:=[1.15, 1.48, 1.48, 1.15]
    var hoop_z:=[-0.8, -0.28, 0.24, 0.76]
    for i in 4:
        var rib:= MeshInstance3D.new()
        rib.mesh = rib_mesh_t
        rib.material_override = rib_mat
        rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        rib.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        rib.position = Vector3(0.0, 1.55, float(hoop_z[i]))
        rib.rotation = Vector3(PI * 0.5, 0.0, 0.0)
        rib.scale = Vector3(float(hoop_w[i]), 1.0, float(hoop_h[i]))
        ribs.add_child(rib)
        var edge:= MeshInstance3D.new()
        edge.mesh = rib_mesh_thin
        edge.material_override = edge_mat
        edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        edge.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        edge.position = rib.position + Vector3(0.0, 0.0, -0.02)
        edge.rotation = rib.rotation
        edge.scale = Vector3(float(hoop_w[i]) + 0.1, 1.0, float(hoop_h[i]) + 0.1)
        ribs.add_child(edge)
    var spine:= MeshInstance3D.new()
    spine.mesh = _mesh_sphere()
    spine.material_override = _mix_mat(Color("#2f50d8"), 0.72)
    spine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    spine.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    spine.position = Vector3(0.0, 1.7, -0.95)
    spine.scale = Vector3(0.36, 3.0, 0.36)
    ribs.add_child(spine)
    for side_i in 2:
        var sx:= -1.35 if side_i == 0 else 1.35
        var arm:= MeshInstance3D.new()
        arm.mesh = _mesh_sphere()
        arm.material_override = _mix_mat(Color("#3b6cff"), 0.82)
        arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        arm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        root.add_child(arm)
        var fist_root:= Node3D.new()
        fist_root.name = "SpectralFistL" if side_i == 0 else "SpectralFistR"
        fist_root.position = Vector3(sx, 5.6, 0.6)
        root.add_child(fist_root)
        _mesh_child(fist_root, _mesh_sphere(), _add_mat(Color("#7fb0ff"), 0.24), Vector3(4.4, 4.4, 4.4), Vector3.ZERO)
        _mesh_child(fist_root, _mesh_sphere(), _mix_mat(Color("#3b6cff"), 0.92), Vector3(2.3, 2.3, 2.3), Vector3.ZERO)
        for off in[Vector3(-0.66, 0.46, 0.66), Vector3(-0.22, 0.68, 0.76), Vector3(0.22, 0.68, 0.76), Vector3(0.66, 0.46, 0.66), Vector3(0.0, 0.05, 0.94)]:
            _mesh_child(fist_root, _mesh_sphere(), _mix_mat(Color("#9cc8ff"), 0.95), Vector3(0.9, 0.9, 0.9), off)
        _mesh_child(fist_root, _mesh_sphere(), _add_mat(Color("#f2f8ff"), 0.92), Vector3(1.08, 1.08, 1.08), Vector3(0.0, 0.25, 0.52))
        root.set_meta("arm" if side_i == 0 else "arm2", arm)
        root.set_meta("fist_root" if side_i == 0 else "fist_root2", fist_root)
    root.set_meta("ribs", ribs)
    return root
func _update_slam(dt:float) -> void:
    if _slam.is_empty():
        return
    var s:Dictionary = _slam
    s["t"] = float(s["t"]) + dt
    var t:= float(s["t"])
    var delay:= float(s["delay"])
    var root = s.get("root")
    var model_mode:= bool(s.get("model_mode", false))
    if not bool(s.get("impact_done", false)):
        if root != null and is_instance_valid(root):
            var appear:= clampf(t / 0.22, 0.0, 1.0)
            if model_mode:
                root.scale = Vector3.ONE *(HALF_SUSANOO_SCALE *(0.42 + 0.58 * _ease_out(appear)))
            else:
                root.scale = Vector3.ONE *(0.35 + 0.65 * _ease_out(appear))
                var windup:= clampf(t / 0.34, 0.0, 1.0)
                var slam_k:= clampf((t -(delay - 0.11)) / 0.11, 0.0, 1.0)
                var slam_e:= slam_k * slam_k
                var hover_y:= 5.4 + 0.18 * sin(t * 9.0)
                var fy:= lerpf(lerpf(6.8, hover_y, _ease_out(windup)), 0.5, slam_e)
                var fz:= lerpf(lerpf(-1.4, 1.05, _ease_out(windup)), 2.3, slam_e)
                var pulse:= 1.0 + 0.06 * sin(t * 14.0)
                for pair in[["arm", "fist_root", -1.35], ["arm2", "fist_root2", 1.35]]:
                    var sx:= float(pair[2])
                    var fpos:= Vector3(sx, fy, fz)
                    var fist_root:Node3D = root.get_meta(pair[1], null)
                    if fist_root != null and is_instance_valid(fist_root):
                        fist_root.position = fpos
                        fist_root.scale = Vector3(1.0 + 0.25 * slam_e, 1.0 - 0.22 * slam_e, 1.0 + 0.25 * slam_e) * pulse
                    var arm:MeshInstance3D = root.get_meta(pair[0], null)
                    if arm != null and is_instance_valid(arm):
                        _orient_between(arm, Vector3(sx * 0.72, 4.7, -0.95), fpos + Vector3(0.0, 0.35, 0.0), 0.62)
                var ribs = root.get_meta("ribs", null)
                if ribs != null and is_instance_valid(ribs):
                    ribs.rotation.y = sin(t * 3.4) * 0.05
            var acc:= float(s.get("spark_acc", 0.0)) + dt
            while acc > 0.03:
                acc -= 0.03
                if _has_budget():
                    var a:= _rng.randf() * TAU_F
                    var rr:= _rng.randf_range(1.0, 2.4)
                    _spawn_sprite(root.position + Vector3(cos(a) * rr, _rng.randf_range(0.1, 0.8), sin(a) * rr), Vector3(0.0, _rng.randf_range(1.5, 3.5), 0.0), Color("#9cc8ff") if _rng.randf() < 0.7 else Color("#d6e8ff"), 0.34, 0.08, 0.45, 0.85, true, "soft", 0.0, 1.0)
            s["spark_acc"] = acc
        if t >= delay:
            _slam_impact()
        return
    s["post"] = float(s.get("post", 0.0)) + dt
    var post:= float(s["post"])
    if root != null and is_instance_valid(root):
        if model_mode:
            root.scale = Vector3.ONE *(HALF_SUSANOO_SCALE *(1.0 - 0.32 * clampf((post - 0.12) / 0.22, 0.0, 1.0)))
            if post > 0.3:
                root.visible = false
        else:
            root.scale = Vector3.ONE *(1.0 + 0.35 * post)
            if post > 0.14:
                root.visible = false
        if post > 0.38:
            root.queue_free()
            s["root"] = null
    if post > 0.42:
        _slam ={}
func _slam_impact() -> void:
    if _slam.is_empty() or bool(_slam.get("impact_done", false)):
        return
    _slam["impact_done"] = true
    _slam["post"] = 0.0
    var root = _slam.get("root")
    if root != null and is_instance_valid(root):
        for k in["arm", "fist_root", "arm2", "fist_root2"]:
            var n = root.get_meta(k) if root.has_meta(k) else null
            if n != null and is_instance_valid(n):
                (n as Node3D).visible = false
    _slam_visuals(_slam["center"], float(_slam["radius"]))
func _slam_visuals(c:Vector3, rw:float) -> void:
    var blue:= Color("#3b6cff")
    var ice:= Color("#bcd8ff")
    var hot:= Color("#fff6e8")
    _spawn_flash(c + Vector3(0.0, 0.8, 0.0), Color("#dfeaff"), rw * 0.58, 0.28, 0.86)
    _spawn_flash(c + Vector3(0.0, 0.7, 0.0), blue, rw * 0.95, 0.46, 0.58)
    _spawn_flash(c + Vector3(0.0, 1.0, 0.0), Color(1, 1, 1), rw * 0.28, 0.18, 0.95)
    _spawn_flash(c + Vector3(0.0, 0.5, 0.0), Color("#ff8a4a"), rw * 0.8, 0.4, 0.3, 0.04)
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), rw * 0.22, rw * 1.05, 0.44, hot, 0.9, 0.0, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), rw * 0.3, rw * 1.35, 0.64, blue, 0.86, 0.03, Vector3.UP, "med")
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), rw * 0.16, rw * 1.68, 0.88, ice, 0.6, 0.06, Vector3.UP, "thin")
    _spawn_ring(c + Vector3(0.0, 0.75, 0.0), rw * 0.3, rw * 0.9, 0.46, Color("#dbe9ff"), 0.68, 0.02, _cam_right_axis(), "thin")
    _spawn_ring(c + Vector3(0.0, 0.7, 0.0), rw * 0.2, rw * 0.7, 0.4, Color("#8fb8ff"), 0.62, 0.05, _cam_right_axis(), "thin")
    _spawn_cracks(c, rw * 1.15, 11, Color("#4a7dff"), hot, 0.28, 1.9, 0.02)
    _spawn_cracks(c, rw * 0.7, 6, Color("#ff8a4a"), hot, 0.2, 1.5, 0.04)
    _spawn_decal(c + Vector3(0.0, 0.045, 0.0), rw * 0.85, Color("#101526"), 0.5, 2.8)
    _burst(c + Vector3(0.0, 0.7, 0.0), 24, Color("#ffc49a"), 6.2, 4.0, 0.44, 0.06, 0.65, true, "soft", 1.6, 0.9, 0.02)
    _burst(c + Vector3(0.0, 0.8, 0.0), 18, Color("#bcd8ff"), 5.2, 4.6, 0.4, 0.06, 0.6, true, "soft", 1.0, 0.9, 0.03)
    _dust(c, 20, rw * 0.55, Color("#d8c8b8"), 1.2, 1.35, 0.02, 4.0)
    _camera_push(0.72, 0.46, 1.7, -7.0, 8.0)
    if _overlay != null:
        _overlay.flash(0.28, Color(0.92, 0.95, 1.0))
        _overlay.speed_lines(0.32, Color(0.72, 0.82, 1.0), 0.38)
    _show_title("半身须佐·双拳砸地", "宇 智 波 斑 · 半 身 须 佐", Color("#5f8cff"), "skill", 0.95)
func _update_meteor(dt:float) -> void:
    if _meteor.is_empty():
        return
    var s:Dictionary = _meteor
    s["t"] = float(s["t"]) + dt
    var t:= float(s["t"])
    var dur:= float(s["dur"])
    var c:Vector3 = s["center"]
    var root = s.get("root")
    var half:Dictionary = s.get("half", {})
    var hroot = half.get("root") if half is Dictionary else null
    if hroot != null and is_instance_valid(hroot):
        var appear:= clampf(t / 0.24, 0.0, 1.0)
        var hfade:= 1.0 - clampf((t - 3.05) / 0.4, 0.0, 1.0)
        hroot.scale = Vector3.ONE *(HALF_SUSANOO_SCALE *(0.55 + 0.45 * _ease_out(appear)) *(0.55 + 0.45 * _ease_out(hfade)))
        hroot.visible = hfade > 0.02
    if t < 2.65 and hroot != null and is_instance_valid(hroot):
        var ba:= float(s.get("blue_acc", 0.0)) + dt
        while ba > 0.5:
            ba -= 0.5
            if _has_budget():
                _spawn_ring(hroot.position + Vector3(0.0, 0.07, 0.0), 1.2, 5.0, 0.75, Color("#3b6cff"), 0.5, 0.0, Vector3.UP, "thin")
                for i in 3:
                    if not _has_budget():
                        break
                    var a:= _rng.randf() * TAU_F
                    _spawn_sprite(hroot.position + Vector3(cos(a) * _rng.randf_range(1.0, 2.8), _rng.randf_range(0.4, 1.2), sin(a) * _rng.randf_range(1.0, 2.8)), Vector3(0.0, _rng.randf_range(2.0, 4.0), 0.0), Color("#bcd8ff") if _rng.randf() < 0.6 else Color("#7fb0ff"), 0.34, 0.06, 0.8, 0.8, true, "soft", 0.0, 1.0)
        s["blue_acc"] = ba
    var fade_in:= clampf(t / 0.5, 0.0, 1.0)
    var fade_out:= clampf((dur - t) / 1.0, 0.0, 1.0)
    var fade:= fade_in * fade_out
    if root != null and is_instance_valid(root):
        _update_cloud_root(root, dt, fade)
    if _overlay != null:
        _overlay.set_veil(0.3 * fade_out, Color(0.05, 0.03, 0.05))
    var sa:= float(s["spark_acc"]) + dt
    while sa > 0.085 and t < dur - 0.5:
        sa -= 0.085
        if not _has_budget():
            break
        var a:= _rng.randf() * TAU_F
        var rr:= _rng.randf_range(2.0, 18.0)
        var p:= c + Vector3(cos(a) * rr, _rng.randf_range(9.0, 16.0), sin(a) * rr * 0.7)
        _spawn_sprite(p, Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(-6.0, -3.2), _rng.randf_range(-1.2, 1.2)), Color("#ff8a4a") if _rng.randf() < 0.65 else Color("#ffd27a"), _rng.randf_range(0.34, 0.6), 0.06, _rng.randf_range(0.9, 1.5), 0.9, true, "soft", 1.5, 0.6)
    s["spark_acc"] = sa
    var fired:Dictionary = s["fired"]
    var schedule:={1:1.0, 2:2.65, 3:3.65}
    var radius_by_idx:={1:520.0, 2:2600.0, 3:2600.0}
    for idx in[1, 2, 3]:
        if bool(fired.get(idx, false)):
            continue
        if t >= float(schedule[idx]):
            fired[idx] = true
            s["fired"] = fired
            if idx == 2:
                s["small_gone"] = true
            _meteor_impact(idx, c, float(radius_by_idx[idx]))
    if not bool(s.get("cracked", false)) and t >= 2.95:
        s["cracked"] = true
        _meteor_shatter(c, true)
    if t >= dur:
        _end_meteor()
func _meteor_impact(idx:int, c:Vector3, radius_px:float) -> void:
    var warm:= Color("#ff8a3a")
    var hot:= Color("#fff0d0")
    if idx == 1:
        var rad_w:= clampf(radius_px * PX2M, 6.0, 22.0)
        _spawn_flash(c + Vector3(0.0, 2.0, 0.0), Color(1, 1, 1), 6.0, 0.22, 0.85)
        _spawn_flash(c + Vector3(0.0, 2.0, 0.0), warm, 9.0, 0.4, 0.55)
        _spawn_flash(c + Vector3(0.0, 1.2, 0.0), Color("#ff4a1a"), 12.0, 0.6, 0.24, 0.04)
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.5, rad_w * 0.85, 0.64, hot, 0.8, 0.0, Vector3.UP, "thin")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.2, rad_w * 1.05, 0.82, warm, 0.66, 0.04, Vector3.UP, "med")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.9, rad_w * 1.25, 1.0, Color("#ff8a3a"), 0.38, 0.08, Vector3.UP, "thin")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.6, rad_w * 1.5, 1.2, Color("#ffb24a"), 0.22, 0.12, Vector3.UP, "thin")
        _spawn_cracks(c, 10.0, 12, warm, hot, 0.42, 2.0, 0.04)
        _spawn_decal(c + Vector3(0.045, 0.0, 0.0), 8.0, Color("#1c1214"), 0.5, 3.2, 0.02)
        _spawn_rock_burst(c + Vector3(0.0, 1.8, 0.0), 14, 0.5, 1.25, 9.5, 7.5, c.y)
        _spawn_rock_burst(c + Vector3(0.0, 0.9, 0.0), 8, 0.25, 0.65, 6.5, 5.5, c.y)
        _burst(c + Vector3(0.0, 1.8, 0.0), 20, Color("#ffb060"), 8.5, 5.5, 0.5, 0.07, 0.7, true, "soft", 1.6, 0.86, 0.05)
        _dust(c, 10, 5.0, Color("#5a4a44"), 1.5, 1.4, 0.06, 4.2)
        if _overlay != null:
            _overlay.flash(0.12, Color(1.0, 0.88, 0.72))
        _camera_push(0.92, 0.3, 1.4, -4.0, -42.0)
    elif idx == 2:
        var rad_w:= clampf(radius_px * PX2M, 30.0, 70.0)
        _spawn_flash(c + Vector3(0.0, 4.0, 0.0), Color(1, 1, 1), 14.0, 0.26, 0.88)
        _spawn_flash(c + Vector3(0.0, 3.0, 0.0), warm, 20.0, 0.45, 0.52)
        _spawn_flash(c + Vector3(0.0, 1.6, 0.0), Color("#ff4a1a"), 27.0, 0.7, 0.22, 0.04)
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 2.0, rad_w * 0.72, 0.75, hot, 0.8, 0.0, Vector3.UP, "thin")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.6, rad_w * 1.0, 1.05, warm, 0.66, 0.04, Vector3.UP, "med")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.2, rad_w * 1.24, 1.35, Color("#ff8a3a"), 0.4, 0.08, Vector3.UP, "thin")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.8, rad_w * 1.44, 1.6, Color("#ffb24a"), 0.24, 0.12, Vector3.UP, "thin")
        _spawn_cracks(c, 40.0, 22, warm, hot, 0.56, 2.6, 0.06)
        _spawn_cracks(c, 22.0, 12, Color("#ff5a2a"), hot, 0.4, 2.0, 0.04, 0.0, TAU_F)
        _spawn_decal(c + Vector3(0.045, 0.0, 0.0), 32.0, Color("#1a1014"), 0.58, 4.0, 0.05)
        _spawn_rock_burst(c + Vector3(0.0, 5.0, 0.0), 20, 0.85, 2.6, 18.0, 14.0, c.y)
        _spawn_rock_burst(c + Vector3(0.0, 2.0, 0.0), 12, 0.45, 1.2, 12.0, 10.0, c.y)
        _burst(c + Vector3(0.0, 4.0, 0.0), 28, Color("#ffb060"), 16.0, 9.5, 0.6, 0.08, 0.9, true, "soft", 1.8, 0.92, 0.06)
        _burst(c + Vector3(0.0, 4.0, 0.0), 16, Color(1, 0.96, 0.86), 12.0, 6.5, 0.46, 0.07, 0.62, true, "soft", 1.4, 0.95, 0.08)
        _dust(c, 20, 12.0, Color("#5a4a44"), 2.2, 1.8, 0.08, 6.0)
        if _overlay != null:
            _overlay.flash(0.34, Color(1.0, 0.9, 0.78))
            _overlay.speed_lines(0.8, Color(1.0, 0.7, 0.42), 0.42)
        _camera_push(0.92, 0.85, 2.8, -8.0, -42.0)
    elif idx == 3:
        var rad_w:= clampf(radius_px * PX2M, 30.0, 70.0)
        _spawn_flash(c + Vector3(0.0, 4.0, 0.0), Color(1, 1, 1), 16.0, 0.3, 0.88)
        _spawn_flash(c + Vector3(0.0, 3.0, 0.0), warm, 22.0, 0.52, 0.52)
        _spawn_flash(c + Vector3(0.0, 1.6, 0.0), Color("#ff4a1a"), 30.0, 0.8, 0.22, 0.04)
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 2.0, rad_w * 0.82, 0.85, hot, 0.82, 0.0, Vector3.UP, "thin")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.6, rad_w * 1.06, 1.1, warm, 0.68, 0.04, Vector3.UP, "med")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.2, rad_w * 1.3, 1.4, Color("#ff8a3a"), 0.42, 0.08, Vector3.UP, "thin")
        _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 0.8, rad_w * 1.5, 1.65, Color("#ffd08a"), 0.24, 0.12, Vector3.UP, "thin")
        _spawn_cracks(c, 50.0, 24, warm, hot, 0.6, 2.8, 0.06)
        _spawn_decal(c + Vector3(0.045, 0.0, 0.0), 40.0, Color("#1a1014"), 0.62, 4.4, 0.05)
        _spawn_rock_burst(c + Vector3(0.0, 5.0, 0.0), 24, 0.9, 3.0, 19.0, 15.0, c.y)
        _spawn_rock_burst(c + Vector3(0.0, 2.0, 0.0), 14, 0.45, 1.3, 13.0, 11.0, c.y)
        _burst(c + Vector3(0.0, 4.0, 0.0), 32, Color("#ffb060"), 17.0, 10.5, 0.62, 0.08, 0.92, true, "soft", 1.8, 0.92, 0.06)
        _burst(c + Vector3(0.0, 4.0, 0.0), 18, Color(1, 0.96, 0.86), 13.0, 7.5, 0.48, 0.07, 0.64, true, "soft", 1.4, 0.95, 0.08)
        _dust(c, 26, 14.0, Color("#5a4a44"), 2.5, 1.9, 0.08, 6.4)
        if _overlay != null:
            _overlay.flash(0.42, Color(1.0, 0.92, 0.82))
            _overlay.speed_lines(0.9, Color(1.0, 0.7, 0.42), 0.48)
        _camera_push(0.9, 0.8, 3.4, -9.0, -42.0)
func _meteor_shatter(c:Vector3, second_wave:bool = true) -> void:
    if not second_wave:
        return
    _spawn_cracks(c, 26.0, 16, Color("#ff9a3a"), Color("#fff0d0"), 0.46, 1.2, 0.0, 0.0, TAU_F)
    _spawn_ring(c + Vector3(0.0, 0.08, 0.0), 1.5, 32.0, 1.0, Color("#ffb24a"), 0.55, 0.0, Vector3.UP, "thin")
    _spawn_decal(c + Vector3(0.0, 0.045, 0.0), 18.0, Color("#1c1214"), 0.45, 3.2)
    _spawn_rock_burst(c + Vector3(0.0, 1.6, 0.0), 8, 0.5, 1.5, 10.0, 8.5, c.y)
    _spawn_rock_burst(c + Vector3(0.0, 0.8, 0.0), 5, 0.3, 0.8, 6.5, 5.5, c.y)
    _dust(c, 10, 8.0, Color("#6a5a50"), 1.6, 1.3, 0.0, 3.6)
func _end_meteor() -> void:
    if _meteor.is_empty():
        return
    _cleanup_meteor()
func _on_meteor_crack(data:Dictionary) -> void:
    var c:= _world(_v2(data, "pos", Vector2.ZERO))
    if not _meteor.is_empty():
        c = _meteor.get("impact", _meteor.get("center", c))
        if bool(_meteor.get("cracked", false)):
            return
        _meteor["cracked"] = true
    _meteor_shatter(c, true)
func _free_root(d:Dictionary, key:String = "root") -> void:
    var r = d.get(key)
    if r != null and is_instance_valid(r):
        (r as Node).queue_free()
func _cleanup_rasengan() -> void:
    if _rasengan.is_empty():
        return
    _free_root(_rasengan)
    _rasengan ={}
func _cleanup_fireball() -> void:
    if _fireball.is_empty():
        return
    _free_root(_fireball)
    _fireball ={}
func _cleanup_kirin() -> void:
    if _kirin.is_empty():
        return
    _free_root(_kirin)
    _kirin ={}
    if _overlay != null:
        _overlay.set_veil(0.0)
func _cleanup_sakura() -> void:
    if _sakura.is_empty():
        return
    var fist = _sakura.get("fist")
    if fist != null and is_instance_valid(fist):
        (fist as Node).queue_free()
    _sakura ={}
func _cleanup_slam() -> void:
    if _slam.is_empty():
        return
    _free_root(_slam)
    var half = _slam.get("half", {})
    if half is Dictionary and not(half as Dictionary).is_empty():
        var hr = half.get("root")
        if hr != null and is_instance_valid(hr) and hr != _slam.get("root"):
            (hr as Node).queue_free()
    _slam ={}
func _cleanup_meteor() -> void:
    if _meteor.is_empty():
        return
    _free_root(_meteor)
    var half = _meteor.get("half", {})
    if half is Dictionary and not(half as Dictionary).is_empty():
        var hr = half.get("root")
        if hr != null and is_instance_valid(hr):
            (hr as Node).queue_free()
    _free_debris()
    _meteor ={}
    if _overlay != null:
        _overlay.set_veil(0.0)
func _cleanup_dash() -> void:
    _dash ={}
func _show_title(text:String, sub:String, accent:Color, style:String = "ult", dur:float = 1.1) -> void:
    if _overlay != null:
        _overlay.show_title(text, sub, accent, style, dur)
func _camera_push(push:float, hold:float, shake:float = 0.0, fov_add:float = 0.0, pitch_add:float = 0.0) -> void:
    if _camera_rig == null or not is_instance_valid(_camera_rig):
        return
    if not _cam_active:
        var base:={}
        for k in["yaw_deg", "pitch_deg", "fov", "distance_target"]:
            var v = _camera_rig.get(k)
            if v == null:
                return
            base[k] = float(v)
        _cam_base = base
        _cam_active = true
        _cam_t = 0.0
        _cam_end_left = 0.0
        _cam_push = 1.0
        _cam_shake = 0.0
        _cam_fov = 0.0
        _cam_pitch = 0.0
    _cam_push = minf(_cam_push, clampf(push, 0.4, 1.0))
    _cam_fov = minf(_cam_fov, fov_add)
    _cam_pitch = minf(_cam_pitch, pitch_add)
    _cam_shake = maxf(_cam_shake, maxf(0.0, shake))
    _cam_end_left = maxf(_cam_end_left, maxf(0.05, hold) + 0.28)
func _update_camera(dt:float) -> void:
    if not _cam_active:
        return
    if _camera_rig == null or not is_instance_valid(_camera_rig):
        _cam_active = false
        return
    _cam_t += dt
    _cam_end_left -= dt
    if _cam_end_left <= 0.0:
        _restore_camera()
        return
    var attack:= clampf(_cam_t / 0.12, 0.0, 1.0)
    attack = attack * attack *(3.0 - 2.0 * attack)
    var release:= clampf(_cam_end_left / 0.28, 0.0, 1.0)
    release = release * release *(3.0 - 2.0 * release)
    var w:= attack * release
    var base_dist:= float(_cam_base.get("distance_target", 17.0))
    var base_yaw:= float(_cam_base.get("yaw_deg", 0.0))
    var base_pitch:= float(_cam_base.get("pitch_deg", 50.0))
    var base_fov:= float(_cam_base.get("fov", 50.0))
    var osc_yaw:= sin(_cam_t * 71.0) * 0.6 + sin(_cam_t * 113.0) * 0.35
    var osc_pitch:= cos(_cam_t * 83.0) * 0.55 + sin(_cam_t * 127.0) * 0.25
    var osc_fov:= sin(_cam_t * 59.0) * 0.35
    _camera_rig.set("distance_target", base_dist * lerpf(1.0, _cam_push, w))
    _camera_rig.set("yaw_deg", base_yaw + osc_yaw * _cam_shake * w)
    _camera_rig.set("pitch_deg", base_pitch + _cam_pitch * w + osc_pitch * _cam_shake * w)
    _camera_rig.set("fov", base_fov + _cam_fov * w + osc_fov * _cam_shake * w)
func _restore_camera() -> void:
    if _cam_active and _camera_rig != null and is_instance_valid(_camera_rig):
        for k in["yaw_deg", "pitch_deg", "fov", "distance_target"]:
            if _cam_base.has(k):
                _camera_rig.set(k, float(_cam_base[k]))
    _cam_active = false
    _cam_base ={}
func _ensure_built() -> void:
    if _built:
        return
    _built = true
    _rng.seed = 20261229
    _fx_root = Node3D.new()
    _fx_root.name = "HeroCinematicFx"
    _fx_root.top_level = true
    add_child(_fx_root)
    _overlay_layer = CanvasLayer.new()
    _overlay_layer.name = "HeroCinematicOverlayLayer"
    _overlay_layer.layer = OVERLAY_LAYER
    add_child(_overlay_layer)
    _overlay = Overlay.new()
    _overlay.name = "HeroCinematicOverlay"
    _overlay_layer.add_child(_overlay)
func _has_budget() -> bool:
    return _fx_root != null and _fx_root.get_child_count() < MAX_FX_CHILDREN
func _refresh_cam_pos() -> Vector3:
    if _camera_rig != null and is_instance_valid(_camera_rig):
        if _camera_rig.has_method("get_camera"):
            var c = _camera_rig.get_camera()
            if c != null and c is Camera3D and(c as Camera3D).is_inside_tree():
                return(c as Camera3D).global_position
    if is_inside_tree():
        var vc:= get_viewport().get_camera_3d()
        if vc != null:
            return vc.global_position
    return Vector3(0.0, 11.0, 11.0)
func _cam_right_axis() -> Vector3:
    if _camera_rig != null and is_instance_valid(_camera_rig) and _camera_rig.has_method("get_right_ground"):
        var r = _camera_rig.get_right_ground()
        if r is Vector3 and(r as Vector3).length() > 0.01:
            return(r as Vector3).normalized()
    return Vector3(1.0, 0.0, 0.0)
func _add_mi(mesh:Mesh, mat:Material, pos:Vector3, nm:String = "fx") -> MeshInstance3D:
    var mi:= MeshInstance3D.new()
    mi.name = nm
    mi.mesh = mesh
    mi.material_override = mat
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    mi.position = pos
    _fx_root.add_child(mi)
    return mi
func _orb_child(mesh:Mesh, mat:Material, s:float) -> MeshInstance3D:
    var mi:= MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = mat
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    mi.scale = Vector3(s, s, s)
    return mi
func _mesh_child(parent:Node3D, mesh:Mesh, mat:Material, scl:Vector3, off:Vector3) -> MeshInstance3D:
    var mi:= MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = mat
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    mi.scale = scl
    mi.position = off
    parent.add_child(mi)
    return mi
func _mesh_sphere() -> SphereMesh:
    var m:SphereMesh = _mesh_cache.get("sphere")
    if m != null:
        return m
    m = SphereMesh.new()
    m.radius = 0.5
    m.height = 1.0
    m.radial_segments = 14
    m.rings = 8
    _mesh_cache["sphere"] = m
    return m
func _mesh_quad() -> QuadMesh:
    var m:QuadMesh = _mesh_cache.get("quad")
    if m != null:
        return m
    m = QuadMesh.new()
    m.size = Vector2(1.0, 1.0)
    _mesh_cache["quad"] = m
    return m
func _mesh_torus(thick:String = "med") -> TorusMesh:
    var key:= "torus_" + thick
    var m:TorusMesh = _mesh_cache.get(key)
    if m != null:
        return m
    m = TorusMesh.new()
    m.outer_radius = 1.0
    m.inner_radius = 0.88
    m.rings = 30
    m.ring_segments = 6
    if thick == "thin":
        m.inner_radius = 0.93
        m.rings = 36
    elif thick == "thick":
        m.inner_radius = 0.62
        m.rings = 28
    _mesh_cache[key] = m
    return m
func _mesh_cylinder() -> CylinderMesh:
    var m:CylinderMesh = _mesh_cache.get("cylinder")
    if m != null:
        return m
    m = CylinderMesh.new()
    m.top_radius = 0.5
    m.bottom_radius = 0.62
    m.height = 1.0
    m.radial_segments = 20
    m.rings = 2
    m.cap_top = false
    m.cap_bottom = false
    _mesh_cache["cylinder"] = m
    return m
func _tex(kind:String) -> ImageTexture:
    var cached:ImageTexture = _tex_cache.get(kind)
    if cached != null:
        return cached
    var n:= 48 if kind == "petal" else 64
    var img:= Image.create(n, n, false, Image.FORMAT_RGBA8)
    for y in n:
        for x in n:
            var u:=(float(x) + 0.5) / float(n) * 2.0 - 1.0
            var v:=(float(y) + 0.5) / float(n) * 2.0 - 1.0
            var a:= 0.0
            if kind == "petal":
                var taper:= 1.0 - 0.55 * smoothstep(0.2, 1.0, absf(v))
                var d:= sqrt(pow(u /(0.6 * taper), 2.0) + pow((v + 0.05) / 0.95, 2.0))
                a = clampf((1.0 - d) / 0.22, 0.0, 1.0)
                a = a * a *(3.0 - 2.0 * a)
                var notch:= sqrt(pow(u / 0.28, 2.0) + pow((v + 0.9) / 0.3, 2.0))
                a *= clampf((notch - 0.55) / 0.35, 0.0, 1.0)
            else:
                var rr:= sqrt(u * u + v * v)
                a = clampf(1.0 - rr, 0.0, 1.0)
                a = a * a *(3.0 - 2.0 * a)
                a = pow(a, 1.5)
            img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
    var t:= ImageTexture.create_from_image(img)
    _tex_cache[kind] = t
    return t
func _alpha_q(a:float) -> int:
    return int(round(clampf(a, 0.0, 1.0) * ALPHA_STEPS))
func _add_mat(color:Color, alpha:float = 1.0) -> StandardMaterial3D:
    var q:= _alpha_q(alpha)
    var key:= "add_" + color.to_html(false) + "_" + str(q)
    var m:StandardMaterial3D = _mat_cache.get(key)
    if m != null:
        return m
    m = StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    m.albedo_color = Color(color.r, color.g, color.b, float(q) / ALPHA_STEPS)
    m.disable_fog = true
    _mat_cache[key] = m
    return m
func _mix_mat(color:Color, alpha:float = 1.0) -> StandardMaterial3D:
    var q:= _alpha_q(alpha)
    var key:= "mix_" + color.to_html(false) + "_" + str(q)
    var m:StandardMaterial3D = _mat_cache.get(key)
    if m != null:
        return m
    m = StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.albedo_color = Color(color.r, color.g, color.b, float(q) / ALPHA_STEPS)
    m.disable_fog = true
    _mat_cache[key] = m
    return m
func _sprite_mat(color:Color, alpha:float, additive:bool, tex:String) -> StandardMaterial3D:
    var q:= _alpha_q(alpha)
    var key:=("spa_" if additive else "spm_") + tex + "_" + color.to_html(false) + "_" + str(q)
    var m:StandardMaterial3D = _mat_cache.get(key)
    if m != null:
        return m
    m = StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
    m.billboard_keep_scale = true
    m.albedo_color = Color(color.r, color.g, color.b, float(q) / ALPHA_STEPS)
    m.albedo_texture = _tex(tex)
    m.disable_fog = true
    _mat_cache[key] = m
    return m
func _vc_mat(mix_blend:bool = false) -> StandardMaterial3D:
    var key:= "vc_mix" if mix_blend else "vc_add"
    var m:StandardMaterial3D = _mat_cache.get(key)
    if m != null:
        return m
    m = StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX if mix_blend else BaseMaterial3D.BLEND_MODE_ADD
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    m.vertex_color_use_as_albedo = true
    m.albedo_color = Color(1, 1, 1, 1)
    m.disable_fog = true
    _mat_cache[key] = m
    return m
func _lit_mat(color:Color, energy:float = 1.15) -> StandardMaterial3D:
    var key:= "lit_" + color.to_html(false) + "_" + str(energy)
    var m:StandardMaterial3D = _mat_cache.get(key)
    if m != null:
        return m
    m = StandardMaterial3D.new()
    m.albedo_color = Color(color.r * 0.8, color.g * 0.8, color.b * 0.8, 1.0)
    m.roughness = 0.34
    m.metallic = 0.0
    m.emission_enabled = true
    m.emission = color
    m.emission_energy_multiplier = energy
    m.disable_fog = true
    _mat_cache[key] = m
    return m
func _custom_billboard_mat(color:Color, alpha:float, additive:bool, tex:String = "soft") -> StandardMaterial3D:
    var m:= StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
    m.billboard_keep_scale = true
    m.albedo_color = Color(color.r, color.g, color.b, alpha)
    m.albedo_texture = _tex(tex)
    m.disable_fog = true
    return m
func _custom_add_mat(color:Color, alpha:float) -> StandardMaterial3D:
    var m:= StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    m.albedo_color = Color(color.r, color.g, color.b, alpha)
    m.disable_fog = true
    return m
func _make_orb_cluster(color:Color, r:float, ring_count:int = 2, warm_core:bool = false) -> Node3D:
    var root:= Node3D.new()
    root.name = "ChakraOrb"
    var light:= Color("#fff6e0") if warm_core else Color("#f2fbff")
    var glow:= _orb_child(_mesh_sphere(), _add_mat(color, 0.22), r * 3.1)
    root.add_child(glow)
    var body:= _orb_child(_mesh_sphere(), _lit_mat(color, 1.15), r * 1.9)
    root.add_child(body)
    var core:= _orb_child(_mesh_sphere(), _lit_mat(light, 1.4), r * 0.9)
    root.add_child(core)
    var rings:Array =[]
    var ring_mesh:= _mesh_torus("thin")
    for i in ring_count:
        var mat:= _add_mat(light if i % 2 == 0 else color, 0.62)
        var ring:= _orb_child(ring_mesh, mat, r *(1.95 + 0.26 * float(i)))
        ring.rotation = Vector3(0.6 * float(i) + 0.35, 0.9 * float(i), 0.5 * float(i + 1))
        root.add_child(ring)
        rings.append(ring)
    root.set_meta("rings", rings)
    root.set_meta("core", core)
    root.set_meta("glow", glow)
    root.set_meta("body", body)
    return root
func _make_cloud_root(center:Vector3, ring_r:float, base_h:float, count:int, s_min:float, s_max:float, c_dark:Color, c_mid:Color, c_rim:Color, spin:float, seed_v:float) -> Node3D:
    var root:= Node3D.new()
    root.name = "CloudSwirl"
    root.position = center + Vector3(0.0, base_h, 0.0)
    var m_dark:= _custom_billboard_mat(c_dark, 0.92, false, "soft")
    var m_mid:= _custom_billboard_mat(c_mid, 0.78, false, "soft")
    var m_rim:= _custom_billboard_mat(c_rim, 0.06, true, "soft")
    var m_ring:= _custom_add_mat(c_rim, 0.24)
    var quad:= _mesh_quad()
    for i in count:
        var ang:= TAU_F * float(i) / float(count) + 0.37 * float(i) + seed_v
        var rr:= ring_r *(0.35 + 0.65 * absf(sin(seed_v * 1.7 + float(i) * 2.3)))
        var yy:= sin(float(i) * 2.1 + seed_v) * 1.5
        var pos:= Vector3(cos(ang) * rr, yy, sin(ang) * rr * 0.72)
        var size:= lerpf(s_min, s_max, absf(sin(seed_v * 3.1 + float(i) * 1.9)))
        var q:= MeshInstance3D.new()
        q.mesh = quad
        q.material_override = m_mid if i % 3 == 0 else m_dark
        q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        q.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        q.position = pos
        q.scale = Vector3(size * 1.35, size * 0.82, 1.0)
        root.add_child(q)
        var q2:= MeshInstance3D.new()
        q2.mesh = quad
        q2.material_override = m_mid if i % 2 == 0 else m_rim
        q2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        q2.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        q2.position = pos + Vector3(size * 0.18, size * 0.16, 0.4)
        q2.scale = Vector3(size * 0.52, size * 0.42, 1.0)
        root.add_child(q2)
    var ring_mesh:= _mesh_torus("thick")
    for i in 2:
        var rn:= MeshInstance3D.new()
        rn.mesh = ring_mesh
        rn.material_override = m_ring
        rn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        rn.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        rn.position = Vector3(0.0, -0.8 - 0.6 * float(i), 0.2)
        var rr2:= ring_r *(0.85 + 0.35 * float(i))
        rn.scale = Vector3(rr2, 1.0, rr2 * 0.72)
        rn.rotation = Vector3(0.16 * float(i + 1), 0.0, 0.1 * float(i + 1))
        root.add_child(rn)
    root.set_meta("mats", [[m_dark, 0.92], [m_mid, 0.78], [m_rim, 0.06], [m_ring, 0.24]])
    root.set_meta("spin", spin)
    root.set_meta("seed", seed_v)
    return root
func _set_cloud_alpha(root:Node3D, factor:float) -> void:
    if root == null or not is_instance_valid(root):
        return
    var f:= clampf(factor, 0.0, 1.0)
    var mats:Array = root.get_meta("mats", [])
    for entry in mats:
        var m:StandardMaterial3D = entry[0]
        var base_a:= float(entry[1])
        if m != null:
            m.albedo_color = Color(m.albedo_color.r, m.albedo_color.g, m.albedo_color.b, base_a * f)
func _update_cloud_root(root:Node3D, dt:float, fade:float) -> void:
    if root == null or not is_instance_valid(root):
        return
    var spin:= float(root.get_meta("spin", 0.8))
    root.rotation.y += dt * spin
    _set_cloud_alpha(root, fade)
    root.visible = fade > 0.02
func _basis_with_y(axis:Vector3) -> Basis:
    var yy:= axis.normalized() if axis.length() > 0.0001 else Vector3.UP
    var ref:= Vector3.RIGHT if absf(yy.dot(Vector3.UP)) > 0.92 else Vector3.UP
    var xx:= ref.cross(yy)
    if xx.length() < 0.001:
        xx = Vector3.RIGHT
    xx = xx.normalized()
    var zz:= xx.cross(yy)
    return Basis(xx, yy, zz)
func _spawn_ring(pos:Vector3, r0:float, r1:float, dur:float, color:Color, alpha:float = 0.9, delay:float = 0.0, axis:Vector3 = Vector3.UP, thick:String = "med", squash:float = 1.0, ease:float = 2.4) -> void:
    if not _has_budget():
        return
    var mi:= _add_mi(_mesh_torus(thick), _add_mat(color, 0.0), pos, "Ring")
    mi.transform = Transform3D(_basis_with_y(axis), pos)
    mi.visible = delay <= 0.0
    _rings.append({"node":mi, "t":- delay, "dur":maxf(0.05, dur), "r0":maxf(0.02, r0), "r1":maxf(0.05, r1), "color":color, "alpha":alpha, "squash":squash, "ease":ease})
func _spawn_flash(pos:Vector3, color:Color, radius:float, dur:float = 0.3, alpha:float = 0.8, delay:float = 0.0, stretch:float = 1.0) -> void:
    if not _has_budget():
        return
    var mi:= _add_mi(_mesh_sphere(), _add_mat(color, 0.0), pos, "Flash")
    mi.visible = delay <= 0.0
    _flashes.append({"node":mi, "t":- delay, "dur":maxf(0.05, dur), "color":color, "alpha":alpha, "r":maxf(0.05, radius), "stretch":stretch})
func _spawn_sprite(pos:Vector3, vel:Vector3, color:Color, s0:float, s1:float, life:float, alpha:float = 0.85, additive:bool = true, tex:String = "soft", gravity:float = 0.0, drag:float = 1.6, delay:float = 0.0) -> void:
    if not _has_budget():
        return
    var mi:= _add_mi(_mesh_quad(), _sprite_mat(color, 0.0, additive, tex), pos, "Sprite")
    mi.visible = delay <= 0.0
    _sprites.append({"node":mi, "t":- delay, "life":maxf(0.05, life), "pos":pos, "vel":vel, "color":color, "s0":s0, "s1":s1, "alpha":alpha, "add":additive, "tex":tex, "grav":gravity, "drag":drag, "seed":_rng.randf() * 9.0})
func _spawn_beam(ground_pos:Vector3, color:Color, r0:float, r1:float, height:float, dur:float, alpha:float = 0.4, delay:float = 0.0) -> void:
    if not _has_budget():
        return
    var mi:= _add_mi(_mesh_cylinder(), _add_mat(color, 0.0), ground_pos, "Beam")
    mi.visible = delay <= 0.0
    _beams.append({"node":mi, "t":- delay, "dur":maxf(0.08, dur), "ground":ground_pos, "r0":r0, "r1":r1, "h":height, "alpha":alpha, "color":color})
func _spawn_decal(ground_pos:Vector3, radius:float, color:Color, alpha:float, dur:float, delay:float = 0.0) -> void:
    if not _has_budget():
        return
    var mi:= _add_mi(_mesh_sphere(), _mix_mat(color, 0.0), ground_pos, "Decal")
    mi.visible = delay <= 0.0
    _decals.append({"node":mi, "t":- delay, "dur":maxf(0.1, dur), "r":radius, "color":color, "alpha":alpha})
func _spawn_quick_orb(from_w:Vector3, to_w:Vector3, color:Color, dur:float, radius:float, arc:float) -> void:
    if not _has_budget():
        return
    var root:= _make_orb_cluster(color, radius, 2, false)
    _fx_root.add_child(root)
    root.position = from_w
    _orbs.append({"node":root, "t":0.0, "dur":maxf(0.05, dur), "from":from_w, "to":to_w, "arc":arc, "r":radius, "color":color, "seed":_rng.randf() * 8.0})
func _spawn_lightning(a:Vector3, b:Vector3, color:Color, core_color:Color, width:float, dur:float = 0.3, delay:float = 0.0, jag:float = 1.0, segs:int = 10, branches:int = 2, seed_v:float = -1.0, glow:bool = true, flicker:bool = true) -> void:
    if not _has_budget():
        return
    var d:= b - a
    if d.length() < 0.05:
        return
    var sd:= _rng.randf() * 13.0 if seed_v < 0.0 else seed_v
    var main:= _bolt_line(a, b, jag, segs, sd)
    var lines:Array =[]
    lines.append({"pts":main, "w":width, "color":core_color, "a":1.0, "taper":1})
    if glow:
        lines.append({"pts":main, "w":width * 3.2, "color":color, "a":0.34, "taper":1})
        lines.append({"pts":main, "w":width * 6.2, "color":color, "a":0.13, "taper":1})
    var seg_count:= main.size()
    for bi in branches:
        if seg_count < 5:
            break
        var idx:= 2 + int(absf(sin(sd * 5.1 + float(bi) * 2.7)) * float(seg_count - 4))
        idx = clampi(idx, 1, seg_count - 2)
        var start_p:Vector3 = main[idx]
        var side:= Vector3(- d.z, 0.0, d.x)
        if side.length_squared() < 0.01:
            side = Vector3(1.0, 0.0, 0.0)
        side = side.normalized() *(1.0 if sin(sd * 2.3 + float(bi) * 3.1) > 0.0 else -1.0)
        var blen:= d.length() *(0.14 + 0.1 * absf(sin(sd + float(bi) * 1.3)))
        var end_p:= start_p + side * blen + Vector3(0.0, - blen * 0.62, 0.0)
        var bp:= _bolt_line(start_p, end_p, jag * 1.1, 5, sd + float(bi) * 3.3)
        lines.append({"pts":bp, "w":width * 0.55, "color":core_color, "a":0.9, "taper":1})
        if glow:
            lines.append({"pts":bp, "w":width * 1.8, "color":color, "a":0.26, "taper":1})
    _add_lines(lines, "cam", dur, 1.0, delay, 1.15, flicker, sd, false)
func _spawn_cracks(center:Vector3, radius:float, count:int, color:Color, core_color:Color, width:float, dur:float = 1.6, delay:float = 0.0, base_angle:float = 0.0, spread:float = TAU_F, seed_v:float = -1.0) -> void:
    if not _has_budget():
        return
    var sd:= _rng.randf() * 10.0 if seed_v < 0.0 else seed_v
    var lines:Array =[]
    for i in count:
        var ang:= base_angle +(float(i) - float(count - 1) * 0.5) *(spread / float(maxi(1, count)))
        ang += sin(sd * 3.7 + float(i) * 2.3) *(0.28 if spread > 4.0 else 0.08)
        var dirv:= Vector3(cos(ang), 0.0, sin(ang))
        var side:= Vector3(- dirv.z, 0.0, dirv.x)
        var pts:= PackedVector3Array()
        var segs:= 5
        var r_len:= radius *(0.72 + 0.28 * absf(sin(sd + float(i) * 1.7)))
        for si in segs + 1:
            var u:= float(si) / float(segs)
            var lateral:= sin(sd * 1.9 + float(i) * 4.1 + u * 7.3) * radius * 0.075 * sin(PI * u)
            var p:= center + dirv *(r_len * u) + side * lateral
            p.y = center.y + 0.055 + 0.012 * u
            pts.append(p)
        lines.append({"pts":pts, "w":width, "color":color, "a":1.0, "taper":2})
        lines.append({"pts":pts, "w":width * 0.36, "color":core_color, "a":0.95, "taper":2})
    for bi in maxi(2, count / 2):
        var ang2:= base_angle + spread * _rng.randf()
        var dirv2:= Vector3(cos(ang2), 0.0, sin(ang2))
        var start:= center + dirv2 * radius *(0.25 + 0.3 * _rng.randf())
        var pts2:= PackedVector3Array()
        for si in 4:
            var u2:= float(si) / 3.0
            pts2.append(Vector3(start.x, center.y + 0.06, start.z) + dirv2 * radius * 0.36 * u2 + Vector3(- dirv2.z, 0.0, dirv2.x) * radius * 0.1 * sin(u2 * 5.0 + sd) * u2)
        lines.append({"pts":pts2, "w":width * 0.55, "color":color, "a":0.85, "taper":2})
    _add_lines(lines, "ground", dur, 1.0, delay, 1.5, false, 0.0)
func _bolt_line(a:Vector3, b:Vector3, jag:float, segs:int, sd:float) -> PackedVector3Array:
    var pts:= PackedVector3Array()
    var d:= b - a
    var ln:= d.length()
    if ln < 0.001:
        pts.append(a)
        pts.append(b)
        return pts
    var dirv:= d / ln
    var ref:= Vector3.UP if absf(dirv.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
    var sx:= dirv.cross(ref).normalized()
    var sy:= dirv.cross(sx).normalized()
    for i in segs + 1:
        var u:= float(i) / float(segs)
        var env:= sin(PI * u)
        var off:= Vector3.ZERO
        if i > 0 and i < segs:
            off = sx * sin(sd * 7.7 + float(i) * 4.3) * jag * ln * 0.055 + sy * cos(sd * 3.9 + float(i) * 5.1) * jag * ln * 0.035
        pts.append(a + d * u + off * env)
    return pts
func _add_lines(lines:Array, mode:String, dur:float, alpha:float = 1.0, delay:float = 0.0, fade_pow:float = 1.2, flicker:bool = false, seed_v:float = 0.0, mix_blend:bool = true) -> void:
    if not _has_budget() or lines.is_empty():
        return
    var im:= ImmediateMesh.new()
    var mi:= MeshInstance3D.new()
    mi.name = "Lines"
    mi.mesh = im
    mi.material_override = _vc_mat(mix_blend)
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    _fx_root.add_child(mi)
    mi.position = Vector3.ZERO
    mi.visible = delay <= 0.0
    _lines.append({"node":mi, "im":im, "lines":lines, "mode":mode, "t":- delay, "dur":maxf(0.05, dur), "alpha":alpha, "fade_pow":fade_pow, "flicker":flicker, "seed":seed_v})
func _write_line_strip(im:ImmediateMesh, pts:PackedVector3Array, w:float, color:Color, alpha:float, mode:String, taper:int, cam_pos:Vector3) -> void:
    var n:= pts.size()
    if n < 2 or alpha <= 0.002:
        return
    im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
    for i in n:
        var u:= float(i) / float(n - 1)
        var p:= pts[i]
        var tangent:Vector3 = pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]
        if tangent.length_squared() < 1e-07:
            tangent = Vector3.UP
        tangent = tangent.normalized()
        var side:Vector3
        if mode == "ground":
            side = Vector3(- tangent.z, 0.0, tangent.x)
        else:
            side = tangent.cross(cam_pos - p)
        if side.length_squared() < 1e-06:
            side = Vector3(1.0, 0.0, 0.0)
        side = side.normalized()
        var env:= 1.0
        if taper == 1:
            env = 0.1 + 0.9 * pow(maxf(sin(PI * u), 0.0001), 0.65)
        elif taper == 2:
            env = lerpf(1.0, 0.1, u)
        var hw:= w * 0.5 * env
        var ca:= Color(color.r, color.g, color.b, clampf(alpha, 0.0, 1.0))
        im.surface_set_color(ca)
        im.surface_add_vertex(p - side * hw)
        im.surface_set_color(ca)
        im.surface_add_vertex(p + side * hw)
    im.surface_end()
func _write_lines(im:ImmediateMesh, lines:Array, mode:String, alpha_global:float, cam_pos:Vector3) -> void:
    for l in lines:
        var col:Color = l["color"]
        var a:= alpha_global * float(l.get("a", 1.0))
        _write_line_strip(im, l["pts"], float(l["w"]), col, a, mode, int(l.get("taper", 0)), cam_pos)
func _write_arc(im:ImmediateMesh, mode:String, center:Vector3, angle:float, span:float, radius:float, width:float, color:Color, core_color:Color, alpha:float) -> void:
    var segs:= 18
    var strips:=[
        {"w":width * 2.4, "color":color, "a":0.3},
        {"w":width, "color":color, "a":0.92},
        {"w":width * 0.36, "color":core_color, "a":1.0},
    ]
    for st in strips:
        im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
        for j in segs + 1:
            var u:= float(j) / float(segs)
            var env:= pow(maxf(sin(PI * u), 0.0001), 0.5)
            var wv:= float(st["w"]) *(0.22 + 0.78 * env)
            var col:Color = st["color"]
            var ca:= Color(col.r, col.g, col.b, alpha * float(st["a"]) *(0.55 + 0.45 * env))
            var p_a:Vector3
            var p_b:Vector3
            if mode == "ground":
                var a:= angle +(u - 0.5) * span
                var rad:= Vector3(cos(a), 0.0, sin(a))
                p_a = center + rad *(radius - wv * 0.5)
                p_b = center + rad *(radius + wv * 0.5)
            elif mode == "vwall":
                var a2:= PI * u
                var fwd:= Vector3(cos(angle), 0.0, sin(angle))
                var right:= Vector3(- sin(angle), 0.0, cos(angle))
                var base:= center + right *(cos(a2) * radius) + Vector3.UP *(sin(a2) * radius * 0.92)
                p_a = base - fwd *(wv * 0.5)
                p_b = base + fwd *(wv * 0.5)
            else:
                var a3:= PI * u
                var fwd2:= Vector3(cos(angle), 0.0, sin(angle))
                var right2:= Vector3(- sin(angle), 0.0, cos(angle))
                var base2:= center + fwd2 *(cos(a3) * radius) + Vector3.UP *(sin(a3) * radius * 0.92)
                p_a = base2 - right2 *(wv * 0.5)
                p_b = base2 + right2 *(wv * 0.5)
            im.surface_set_color(ca)
            im.surface_add_vertex(p_a)
            im.surface_set_color(ca)
            im.surface_add_vertex(p_b)
        im.surface_end()
func _spawn_arc(mode:String, center:Vector3, angle:float, span:float, radius:float, radius_end:float, width:float, color:Color, core_color:Color, dur:float = 0.32, sweep:float = 0.0, move:Vector3 = Vector3.ZERO, delay:float = 0.0, alpha:float = 1.0, mix_blend:bool = true) -> void:
    if not _has_budget():
        return
    var im:= ImmediateMesh.new()
    var mi:= MeshInstance3D.new()
    mi.name = "Arc"
    mi.mesh = im
    mi.material_override = _vc_mat(mix_blend)
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    _fx_root.add_child(mi)
    mi.position = Vector3.ZERO
    mi.visible = delay <= 0.0
    _arcs.append({"node":mi, "im":im, "mode":mode, "center":center, "angle":angle, "span":span, "r0":radius, "r1":radius_end, "width":width, "color":color, "core":core_color, "t":- delay, "dur":maxf(0.05, dur), "sweep":sweep, "move":move, "alpha":alpha})
func _small_impact(ground_w:Vector3, color:Color, size:float = 1.2, delay:float = 0.0) -> void:
    var c:= ground_w + Vector3(0.0, 0.95, 0.0)
    _spawn_flash(c, Color(1, 1, 1), size * 0.4, 0.16, 0.95, delay)
    _spawn_flash(c, color, size, 0.28, 0.68, delay)
    _spawn_ring(ground_w + Vector3(0.0, 0.07, 0.0), 0.25, size * 1.5, 0.34, color, 0.86, delay, Vector3.UP, "thin")
    _burst(c, 5, color, 2.7, 2.0, 0.26, 0.05, 0.35, true, "soft", 2.0, 0.85, delay)
func _burst(pos:Vector3, count:int, color:Color, speed:float, up:float, s0:float, s1:float, life:float, additive:bool = true, tex:String = "soft", gravity:float = 0.0, alpha:float = 0.85, delay:float = 0.0) -> void:
    for i in count:
        if not _has_budget():
            return
        var a:= _rng.randf() * TAU_F
        var sp:= speed *(0.3 + 0.7 * _rng.randf())
        var v:= Vector3(cos(a) * sp, up *(0.35 + 0.65 * _rng.randf()), sin(a) * sp)
        var off:= Vector3(_rng.randf_range(-0.25, 0.25), _rng.randf_range(-0.1, 0.3), _rng.randf_range(-0.25, 0.25))
        _spawn_sprite(pos + off, v, color, s0 * _rng.randf_range(0.75, 1.25), s1, life * _rng.randf_range(0.7, 1.25), alpha, additive, tex, gravity, 1.7, delay)
func _petals(pos:Vector3, count:int, speed:float, up:float, delay:float = 0.0, size:float = 0.34) -> void:
    for i in count:
        if not _has_budget():
            return
        var a:= _rng.randf() * TAU_F
        var sp:= speed *(0.25 + 0.75 * _rng.randf())
        var v:= Vector3(cos(a) * sp, up *(0.35 + 0.65 * _rng.randf()), sin(a) * sp)
        var col:= Color("#ffb7d2") if _rng.randf() < 0.6 else Color("#fff2f7")
        var s:= size * _rng.randf_range(0.7, 1.35)
        _spawn_sprite(pos + Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(0.0, 0.4), _rng.randf_range(-0.3, 0.3)), v, col, s, s * 0.55, _rng.randf_range(1.1, 1.9), 0.95, false, "petal", 3.2, 2.2, delay)
func _dust(pos:Vector3, count:int, spread:float, color:Color, size:float, life:float, delay:float = 0.0, speed:float = 2.2) -> void:
    for i in count:
        if not _has_budget():
            return
        var a:= _rng.randf() * TAU_F
        var rr:= spread * sqrt(_rng.randf())
        var p:= pos + Vector3(cos(a) * rr, 0.15 + _rng.randf() * 0.35, sin(a) * rr)
        var v:= Vector3(cos(a) * speed * _rng.randf_range(0.3, 1.0), _rng.randf_range(0.5, 1.8), sin(a) * speed * _rng.randf_range(0.3, 1.0))
        _spawn_sprite(p, v, color, size * _rng.randf_range(0.55, 0.9), size * _rng.randf_range(1.7, 2.6), life * _rng.randf_range(0.75, 1.25), 0.42, false, "soft", 0.0, 1.8, delay)
func _update_rings(dt:float) -> void:
    for i in range(_rings.size() - 1, -1, -1):
        var r:Dictionary = _rings[i]
        var n:MeshInstance3D = r["node"]
        if n == null or not is_instance_valid(n):
            _rings.remove_at(i)
            continue
        r["t"] = float(r["t"]) + dt
        if float(r["t"]) < 0.0:
            continue
        n.visible = true
        var k:= clampf(float(r["t"]) / float(r["dur"]), 0.0, 1.0)
        var e:= 1.0 - pow(1.0 - k, float(r["ease"]))
        var rad:= lerpf(float(r["r0"]), float(r["r1"]), e)
        n.scale = Vector3(rad, 1.0, rad * float(r["squash"]))
        n.material_override = _add_mat(r["color"], float(r["alpha"]) * pow(1.0 - k, 1.35))
        if k >= 1.0:
            n.queue_free()
            _rings.remove_at(i)
func _update_flashes(dt:float) -> void:
    for i in range(_flashes.size() - 1, -1, -1):
        var f:Dictionary = _flashes[i]
        var n:MeshInstance3D = f["node"]
        if n == null or not is_instance_valid(n):
            _flashes.remove_at(i)
            continue
        f["t"] = float(f["t"]) + dt
        if float(f["t"]) < 0.0:
            continue
        n.visible = true
        var k:= clampf(float(f["t"]) / float(f["dur"]), 0.0, 1.0)
        var rad:= float(f["r"]) *(0.28 + 0.72 *(1.0 - pow(1.0 - k, 2.0)))
        n.scale = Vector3(rad, rad * float(f["stretch"]), rad)
        n.material_override = _add_mat(f["color"], float(f["alpha"]) * pow(1.0 - k, 2.0))
        if k >= 1.0:
            n.queue_free()
            _flashes.remove_at(i)
func _update_sprites(dt:float) -> void:
    for i in range(_sprites.size() - 1, -1, -1):
        var s:Dictionary = _sprites[i]
        var n:MeshInstance3D = s["node"]
        if n == null or not is_instance_valid(n):
            _sprites.remove_at(i)
            continue
        s["t"] = float(s["t"]) + dt
        if float(s["t"]) < 0.0:
            continue
        n.visible = true
        var life:= float(s["life"])
        var k:= clampf(float(s["t"]) / life, 0.0, 1.0)
        var pos:Vector3 = s["pos"]
        var vel:Vector3 = s["vel"]
        pos += vel * dt
        vel.y -= float(s["grav"]) * dt
        var drag:= clampf(1.0 - float(s["drag"]) * dt, 0.0, 1.0)
        vel *= drag
        s["pos"] = pos
        s["vel"] = vel
        n.position = pos
        var size:= lerpf(float(s["s0"]), float(s["s1"]), _ease_out(k))
        if str(s["tex"]) == "petal":
            var flut:= 0.72 + 0.4 * absf(sin(float(s["t"]) * 9.0 + float(s["seed"])))
            n.scale = Vector3(size * flut, size, size)
        else:
            n.scale = Vector3(size, size, size)
        var fade:= clampf((1.0 - k) / 0.38, 0.0, 1.0) * clampf(float(s["t"]) / 0.035, 0.0, 1.0)
        n.material_override = _sprite_mat(s["color"], float(s["alpha"]) * fade, bool(s["add"]), str(s["tex"]))
        if k >= 1.0:
            n.queue_free()
            _sprites.remove_at(i)
func _update_beams(dt:float) -> void:
    for i in range(_beams.size() - 1, -1, -1):
        var b:Dictionary = _beams[i]
        var n:MeshInstance3D = b["node"]
        if n == null or not is_instance_valid(n):
            _beams.remove_at(i)
            continue
        b["t"] = float(b["t"]) + dt
        if float(b["t"]) < 0.0:
            continue
        n.visible = true
        var k:= clampf(float(b["t"]) / float(b["dur"]), 0.0, 1.0)
        var e:= _ease_out(k)
        var rad:= lerpf(float(b["r0"]), float(b["r1"]), e)
        var h:= float(b["h"]) *(0.55 + 0.45 * e)
        var g:Vector3 = b["ground"]
        n.position = Vector3(g.x, g.y + h * 0.5, g.z)
        n.scale = Vector3(rad * 2.0, h, rad * 2.0)
        n.material_override = _add_mat(b["color"], float(b["alpha"]) * pow(1.0 - k, 1.6) * clampf(float(b["t"]) / 0.05, 0.0, 1.0))
        if k >= 1.0:
            n.queue_free()
            _beams.remove_at(i)
func _update_decals(dt:float) -> void:
    for i in range(_decals.size() - 1, -1, -1):
        var d:Dictionary = _decals[i]
        var n:MeshInstance3D = d["node"]
        if n == null or not is_instance_valid(n):
            _decals.remove_at(i)
            continue
        d["t"] = float(d["t"]) + dt
        if float(d["t"]) < 0.0:
            continue
        n.visible = true
        var k:= clampf(float(d["t"]) / float(d["dur"]), 0.0, 1.0)
        var e:= _ease_out(k)
        n.scale = Vector3(float(d["r"]) *(0.55 + 0.45 * e), 0.03, float(d["r"]) * 0.78 *(0.55 + 0.45 * e))
        n.material_override = _mix_mat(d["color"], float(d["alpha"]) * pow(1.0 - k, 1.4) * clampf(float(d["t"]) / 0.06, 0.0, 1.0))
        if k >= 1.0:
            n.queue_free()
            _decals.remove_at(i)
func _update_arcs(dt:float) -> void:
    for i in range(_arcs.size() - 1, -1, -1):
        var e:Dictionary = _arcs[i]
        var node:MeshInstance3D = e["node"]
        if node == null or not is_instance_valid(node):
            _arcs.remove_at(i)
            continue
        e["t"] = float(e["t"]) + dt
        if float(e["t"]) < 0.0:
            continue
        node.visible = true
        var k:= clampf(float(e["t"]) / float(e["dur"]), 0.0, 1.0)
        var ease_k:= 1.0 - pow(1.0 - k, 2.6)
        var alpha:= float(e["alpha"]) * pow(1.0 - k, 1.25) * clampf(float(e["t"]) / 0.035, 0.0, 1.0)
        var im:ImmediateMesh = e["im"]
        im.clear_surfaces()
        if alpha > 0.004:
            _write_arc(im, str(e["mode"]), (e["center"] as Vector3) +(e["move"] as Vector3) * ease_k, float(e["angle"]) + float(e["sweep"]) * ease_k, float(e["span"]), lerpf(float(e["r0"]), float(e["r1"]), ease_k), float(e["width"]), e["color"], e["core"], alpha)
        if k >= 1.0:
            node.queue_free()
            _arcs.remove_at(i)
func _update_lines(dt:float) -> void:
    for i in range(_lines.size() - 1, -1, -1):
        var e:Dictionary = _lines[i]
        var node:MeshInstance3D = e["node"]
        if node == null or not is_instance_valid(node):
            _lines.remove_at(i)
            continue
        e["t"] = float(e["t"]) + dt
        if float(e["t"]) < 0.0:
            continue
        node.visible = true
        var k:= clampf(float(e["t"]) / float(e["dur"]), 0.0, 1.0)
        var fade:= pow(1.0 - k, float(e["fade_pow"])) * clampf(float(e["t"]) / 0.025, 0.0, 1.0)
        if bool(e["flicker"]):
            fade *= 0.72 + 0.28 * sin(float(e["t"]) * 96.0 + float(e["seed"]) * 9.0)
        var im:ImmediateMesh = e["im"]
        im.clear_surfaces()
        if fade * float(e["alpha"]) > 0.004:
            _write_lines(im, e["lines"], str(e["mode"]), fade * float(e["alpha"]), _cam_pos_now)
        if k >= 1.0:
            node.queue_free()
            _lines.remove_at(i)
func _update_orbs(dt:float) -> void:
    for i in range(_orbs.size() - 1, -1, -1):
        var o:Dictionary = _orbs[i]
        var node:Node3D = o["node"]
        if node == null or not is_instance_valid(node):
            _orbs.remove_at(i)
            continue
        o["t"] = float(o["t"]) + dt
        var k:= clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0)
        var e:= _ease_out(k)
        var pos:=(o["from"] as Vector3).lerp(o["to"] as Vector3, e) + Vector3(0.0, sin(k * PI) * float(o["arc"]), 0.0)
        node.position = pos
        var seed_v:= float(o["seed"])
        var rings:Array = node.get_meta("rings", [])
        for ri in rings.size():
            var rn:Node3D = rings[ri]
            if rn != null and is_instance_valid(rn):
                rn.rotation = rn.rotation + Vector3(dt *(7.0 + 3.0 * ri), dt *(11.0 + 3.5 * ri), dt *(5.0 + 2.0 * ri))
        var core:MeshInstance3D = node.get_meta("core", null)
        if core != null and is_instance_valid(core):
            core.scale = Vector3.ONE *(float(o["r"]) *(0.95 + 0.14 * sin(float(o["t"]) * 40.0 + seed_v)))
        if _rng.randf() < 0.5 and _has_budget():
            var col:Color = o["color"]
            _spawn_sprite(pos + Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(-0.2, 0.2), _rng.randf_range(-0.2, 0.2)), Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf_range(-0.2, 0.5), _rng.randf_range(-0.5, 0.5)), col, float(o["r"]) * 0.9, 0.05, 0.28, 0.8, true, "soft", 0.0, 1.5)
        if k >= 1.0:
            node.queue_free()
            _orbs.remove_at(i)
func _world(px:Vector2) -> Vector3:
    if _to_world.is_valid():
        var w = _to_world.call(px)
        if w is Vector3:
            return w
    return Vector3(px.x * PX2M, 0.0, px.y * PX2M)
func _v2(data:Dictionary, key:String, def:Vector2) -> Vector2:
    var v = data.get(key, def)
    if v is Vector2:
        return v
    return def
func _fl(data:Dictionary, key:String, def:float) -> float:
    var v = data.get(key, def)
    if v is float or v is int:
        return float(v)
    return def
func _ease_out(t:float) -> float:
    var k:= clampf(t, 0.0, 1.0)
    return 1.0 - pow(1.0 - k, 3.0)
func _orient_between(mi:MeshInstance3D, a:Vector3, b:Vector3, thick:float) -> void:
    var d:= b - a
    var ln:= maxf(0.05, d.length())
    var y:= d / ln
    var ref:= Vector3.RIGHT if absf(y.dot(Vector3.UP)) > 0.92 else Vector3.UP
    var x:= ref.cross(y)
    if x.length() < 0.001:
        x = Vector3.RIGHT
    x = x.normalized()
    var z:= x.cross(y)
    mi.transform = Transform3D(Basis(x, y, z), (a + b) * 0.5)
    mi.scale = Vector3(thick, ln, thick)
class Overlay extends Control:
    const TITLE_MAX:= 1.2
    var font_title:SystemFont
    var font_sans:SystemFont
    var _title:= ""
    var _sub:= ""
    var _accent:= Color(1, 1, 1)
    var _style:= "ult"
    var _title_t:= 0.0
    var _title_dur:= 0.0
    var _title_prio:= 0
    var _title_seed:= 0.0
    var _flash_t:= 0.0
    var _flash_dur:= 0.0
    var _flash_a:= 0.0
    var _flash_col:= Color(1, 1, 1)
    var _speed_t:= 0.0
    var _speed_dur:= 0.0
    var _speed_a:= 0.0
    var _speed_col:= Color(1, 1, 1)
    var _hurt:= 0.0
    var _veil_cur:= 0.0
    var _veil_target:= 0.0
    var _veil_col:= Color(0.04, 0.03, 0.07)
    var _clock:= 0.0
    func _ready() -> void:
        set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        process_mode = Node.PROCESS_MODE_ALWAYS
        _ensure_fonts()
    func _ensure_fonts() -> void:
        if font_title != null:
            return
        font_sans = SystemFont.new()
        font_sans.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "Source Han Sans SC", "SimHei", "Arial Unicode MS"])
        font_sans.font_weight = 700
        font_sans.allow_system_fallback = true
        font_title = SystemFont.new()
        font_title.font_names = PackedStringArray(["STZhongsong", "Songti SC", "SimSun", "Noto Serif CJK SC", "Source Han Serif SC", "STSong", "KaiTi", "STKaiti", "Microsoft YaHei"])
        font_title.font_weight = 900
        font_title.allow_system_fallback = true
    func tick(dt:float) -> void:
        _clock += dt
        var vr:= get_viewport_rect()
        if vr.size.x > 8.0 and(absf(size.x - vr.size.x) > 0.5 or absf(size.y - vr.size.y) > 0.5):
            size = vr.size
            position = Vector2.ZERO
        if _title_dur > 0.0:
            _title_t += dt
            if _title_t >= _title_dur:
                _title_dur = 0.0
                _title = ""
        if _flash_a > 0.0:
            _flash_t += dt
            if _flash_t >= _flash_dur:
                _flash_a = 0.0
        if _speed_a > 0.0:
            _speed_t += dt
            if _speed_t >= _speed_dur:
                _speed_a = 0.0
        if _hurt > 0.0:
            _hurt = maxf(0.0, _hurt - dt * 2.0)
        _veil_cur = move_toward(_veil_cur, _veil_target, dt * 1.25)
        queue_redraw()
    func show_title(text:String, sub:String, accent:Color, style:String = "ult", dur:float = 1.1) -> void:
        _ensure_fonts()
        var prio:= 2
        if style == "ult":
            prio = 3
        if _title_dur > 0.0 and _title_prio > prio and(_title_dur - _title_t) > 0.3:
            return
        _title = text
        _sub = sub
        _accent = accent
        _style = style
        _title_t = 0.0
        _title_dur = clampf(dur, 0.35, TITLE_MAX)
        _title_prio = prio
        _title_seed = float(text.length()) * 1.37 + float(_clock) * 0.11
        queue_redraw()
    func flash(strength:float, col:Color = Color(1, 1, 1)) -> void:
        _flash_a = clampf(maxf(_flash_a, strength), 0.0, 1.0)
        _flash_dur = 0.36
        _flash_t = 0.0
        _flash_col = col
    func speed_lines(strength:float, col:Color = Color(1, 1, 1), dur:float = 0.5) -> void:
        if _speed_a > 0.0 and _speed_t < _speed_dur * 0.3 and strength < _speed_a * 0.6:
            return
        _speed_a = clampf(strength, 0.0, 1.0)
        _speed_col = col
        _speed_dur = clampf(dur, 0.15, 1.2)
        _speed_t = 0.0
    func set_hurt(a:float) -> void:
        _hurt = maxf(_hurt, clampf(a, 0.0, 1.0))
    func set_veil(strength:float, col:Color = Color(0.04, 0.03, 0.07)) -> void:
        _veil_target = clampf(strength, 0.0, 0.8)
        _veil_col = col
    func reset_all() -> void:
        _title = ""
        _sub = ""
        _title_t = 0.0
        _title_dur = 0.0
        _title_prio = 0
        _flash_a = 0.0
        _flash_t = 0.0
        _flash_dur = 0.0
        _speed_a = 0.0
        _speed_t = 0.0
        _speed_dur = 0.0
        _hurt = 0.0
        _veil_cur = 0.0
        _veil_target = 0.0
        queue_redraw()
    func _draw() -> void:
        _ensure_fonts()
        var W:= size.x
        var H:= size.y
        if W < 8.0 or H < 8.0:
            return
        if _veil_cur > 0.004:
            draw_rect(Rect2(0.0, 0.0, W, H), Color(_veil_col.r, _veil_col.g, _veil_col.b, _veil_cur * 0.62))
            for i in 7:
                var f:= float(i + 1) / 7.0
                draw_rect(Rect2(0.0, 0.0, W, H * 0.52 *(1.0 - f) + 1.0), Color(_veil_col.r * 0.62, _veil_col.g * 0.62, _veil_col.b * 0.62, _veil_cur * 0.16))
        var title_env:= 0.0
        if _title_dur > 0.0:
            var appear:= clampf(_title_t / 0.11, 0.0, 1.0)
            var fade:= clampf((_title_dur - _title_t) / 0.24, 0.0, 1.0)
            title_env = minf(appear, fade)
        var speed_env:= 0.0
        if _speed_a > 0.0:
            var sk:= clampf(_speed_t / maxf(0.01, _speed_dur), 0.0, 1.0)
            speed_env = _speed_a * pow(1.0 - sk, 1.5) * clampf(_speed_t / 0.03, 0.0, 1.0)
        var vig:= clampf(title_env * 0.62 + speed_env * 0.55 + _veil_cur * 0.5 + _hurt * 0.5, 0.0, 0.9)
        if vig > 0.01:
            _draw_vignette(W, H, Color(0.0, 0.0, 0.015, 0.78 * vig))
        if speed_env > 0.01:
            _draw_speed_lines(W, H, speed_env, _speed_col)
        if _hurt > 0.01:
            _draw_hurt(W, H, _hurt)
        if title_env > 0.004:
            _draw_title(W, H, title_env)
        if _flash_a > 0.0 and _flash_dur > 0.0:
            var fk:= clampf(_flash_t / _flash_dur, 0.0, 1.0)
            var fa:= _flash_a * pow(1.0 - fk, 1.9)
            if fa > 0.004:
                draw_rect(Rect2(0.0, 0.0, W, H), Color(_flash_col.r, _flash_col.g, _flash_col.b, fa))
    func _draw_vignette(W:float, H:float, col:Color) -> void:
        var bands:= 9
        for i in bands:
            var f:= float(i + 1) / float(bands)
            var a:= col.a * f * f
            var c:= Color(col.r, col.g, col.b, a)
            var dx:= W * 0.055 * f
            draw_rect(Rect2(0.0, H * 0.16 *(1.0 - f), W, H * 0.16 * f + 1.0), c)
            draw_rect(Rect2(0.0, H - H * 0.19 *(1.0 - f), W, H * 0.19 * f + 1.0), c)
            draw_rect(Rect2(0.0, 0.0, dx, H), c)
            draw_rect(Rect2(W - dx, 0.0, dx, H), c)
    func _draw_hurt(W:float, H:float, amount:float) -> void:
        for i in 7:
            var f:= float(i + 1) / 7.0
            var a:= 0.34 * amount * f
            var c:= Color(0.86, 0.06, 0.08, a)
            draw_rect(Rect2(0.0, 0.0, W, H * 0.1 * f + 1.0), c)
            draw_rect(Rect2(0.0, H - H * 0.13 * f - 1.0, W, H * 0.13 * f + 1.0), c)
            draw_rect(Rect2(0.0, 0.0, W * 0.07 * f, H), c)
            draw_rect(Rect2(W - W * 0.07 * f, 0.0, W * 0.07 * f, H), c)
    func _draw_speed_lines(W:float, H:float, strength:float, col:Color) -> void:
        var c:= Vector2(W * 0.5, H * 0.46)
        var R:= sqrt(W * W + H * H) * 0.5
        for i in 46:
            var sd:= float(i) * 12.9898 + 0.77
            var ang:= fmod(sd * 1.0, TAU)
            var ph:= fmod(sd * 0.37, 1.0)
            var dirv:= Vector2(cos(ang), sin(ang))
            var perp:= Vector2(- dirv.y, dirv.x)
            var r0:= R *(0.44 + 0.2 * ph)
            var ln:= R *(0.22 + 0.3 * fmod(ph + 0.31, 1.0))
            var a:= strength *(0.35 + 0.55 * ph)
            var w0:= 1.0 + 2.0 * ph
            var w1:= 6.0 + 11.0 * ph
            var p0:= c + dirv * r0
            var p1:= c + dirv *(r0 + ln)
            var quad:= PackedVector2Array([p0 + perp * w0, p1 + perp * w1, p1 - perp * w1, p0 - perp * w0])
            draw_colored_polygon(quad, Color(col.r, col.g, col.b, 0.42 * a))
            draw_line(p0, p1, Color(1.0, 0.98, 0.95, 0.55 * a), 1.5 + 1.5 * ph, true)
    func _ease_out(t:float) -> float:
        var k:= clampf(t, 0.0, 1.0)
        return 1.0 - pow(1.0 - k, 3.0)
    func _draw_title(W:float, H:float, env:float) -> void:
        var style:= _style
        var accent:= _accent
        var n:= _title.length()
        if n <= 0:
            return
        var appear:= clampf(_title_t / 0.11, 0.0, 1.0)
        var cy:= H * 0.5
        var bar_h:= minf(H * 0.1, 80.0)
        if style == "skill":
            cy = H * 0.725
            bar_h = minf(H * 0.058, 46.0)
        elif style == "revive":
            cy = H * 0.5
            bar_h = minf(H * 0.078, 60.0)
        var bar:= env
        draw_rect(Rect2(0.0, 0.0, W, bar_h * bar), Color(0.006, 0.006, 0.012, 0.93))
        draw_rect(Rect2(0.0, H - bar_h * bar, W, bar_h * bar), Color(0.006, 0.006, 0.012, 0.93))
        if bar > 0.02:
            draw_rect(Rect2(0.0, bar_h * bar - 2.0, W, 2.0), Color(accent.r, accent.g, accent.b, 0.55 * bar))
            draw_rect(Rect2(0.0, H - bar_h * bar, W, 2.0), Color(accent.r, accent.g, accent.b, 0.55 * bar))
        var fs:= 96.0
        if style == "skill":
            fs = clampf(W * 0.052, 32.0, 70.0)
            if n >= 7:
                fs *= 0.78
            elif n >= 5:
                fs *= 0.9
        elif style == "revive":
            fs = clampf(W * 0.075, 44.0, 92.0)
            if n >= 5:
                fs *= 0.84
        else:
            if n <= 2:
                fs = clampf(W * 0.14, 76.0, 180.0)
            elif n == 3:
                fs = clampf(W * 0.11, 64.0, 150.0)
            elif n == 4:
                fs = clampf(W * 0.1, 58.0, 136.0)
            else:
                fs = clampf(W * 0.078, 48.0, 110.0)
        fs *= 0.86 + 0.14 * _ease_out(appear)
        var chars:Array =[]
        for i in n:
            chars.append(_title.substr(i, 1))
        var spacing:= fs * 0.085
        var widths:Array =[]
        var total:= 0.0
        for i in n:
            var w:= font_title.get_string_size(str(chars[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(fs))).x
            widths.append(w)
            total += w
        total += spacing * float(maxi(0, n - 1))
        var x:=(W - total) * 0.5
        var base_y:= cy + fs * 0.34
        var sd:= _title_seed
        if style == "ult":
            _brush_stroke(Vector2(W * 0.5 - total * 0.5 - fs * 0.55, cy + fs * 0.02), Vector2(W * 0.5 + total * 0.5 + fs * 0.55, cy - fs * 0.04), fs * 0.5, accent, 0.82 * env, sd)
            _brush_stroke(Vector2(W * 0.5 - total * 0.5 - fs * 0.25, cy + fs * 0.3), Vector2(W * 0.5 + total * 0.42, cy + fs * 0.34), fs * 0.14, accent, 0.55 * env, sd + 3.0)
        elif style == "revive":
            _brush_stroke(Vector2(W * 0.5 - total * 0.5 - fs * 0.4, cy + fs * 0.04), Vector2(W * 0.5 + total * 0.5 + fs * 0.4, cy - fs * 0.02), fs * 0.42, accent, 0.62 * env, sd)
        else:
            _brush_stroke(Vector2(W * 0.5 - total * 0.5 - fs * 0.45, cy + fs * 0.1), Vector2(W * 0.5 + total * 0.5 + fs * 0.45, cy + fs * 0.04), fs * 0.36, accent, 0.68 * env, sd)
        var slide:=(1.0 - _ease_out(appear)) * fs * 0.28
        for i in n:
            var ch:= str(chars[i])
            var w_i:= float(widths[i])
            var jy:= sin(sd * 1.7 + float(i) * 2.15) * fs * 0.045
            var fsc:= 1.0 + 0.045 * sin(sd * 2.3 + float(i) * 2.7)
            var fs_i:= int(round(fs * fsc))
            var glyph_w:= font_title.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_i).x
            var px:= x +(w_i - glyph_w) * 0.5
            var py:= base_y + jy + slide
            var fill:= Color(1.0, 0.985, 0.955, env)
            if style == "revive":
                fill = Color(0.98, 0.95, 0.88, env)
            var glow:= Color(accent.r, accent.g, accent.b, 0.55 * env)
            var dark:= Color(0.035, 0.025, 0.045, 0.95 * env)
            draw_string_outline(font_title, Vector2(px, py), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_i, maxi(6, int(fs_i * 0.16)), glow)
            draw_string_outline(font_title, Vector2(px + fs_i * 0.02, py + fs_i * 0.035), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_i, maxi(4, int(fs_i * 0.1)), Color(0.02, 0.015, 0.03, 0.6 * env))
            draw_string_outline(font_title, Vector2(px, py), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_i, maxi(4, int(fs_i * 0.095)), dark)
            draw_string(font_title, Vector2(px, py), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_i, fill)
            x += w_i + spacing
        if _sub != "":
            var sub_fs:= int(clampf(fs * 0.21, 15.0, 27.0))
            if style == "skill":
                sub_fs = int(clampf(fs * 0.34, 15.0, 24.0))
            var sw:= font_sans.get_string_size(_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs).x
            var sx:=(W - sw) * 0.5
            var sy:= cy + fs * 0.34 + fs * 0.52 + float(sub_fs) * 0.35
            draw_string_outline(font_sans, Vector2(sx, sy), _sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs, 5, Color(0.0, 0.0, 0.0, 0.8 * env))
            draw_string(font_sans, Vector2(sx, sy), _sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fs, Color(0.98, 0.93, 0.86, 0.96 * env))
            var tick_w:= clampf(W * 0.045, 26.0, 70.0)
            var ty:= sy - float(sub_fs) * 0.32
            draw_line(Vector2(sx - tick_w - 14.0, ty), Vector2(sx - 14.0, ty), Color(accent.r, accent.g, accent.b, 0.8 * env), 2.0, true)
            draw_line(Vector2(sx + sw + 14.0, ty), Vector2(sx + sw + tick_w + 14.0, ty), Color(accent.r, accent.g, accent.b, 0.8 * env), 2.0, true)
    func _brush_stroke(a:Vector2, b:Vector2, thick:float, color:Color, alpha:float, sd:float) -> void:
        var d:= b - a
        var ln:= d.length()
        if ln < 1.0 or thick < 1.0:
            return
        var nrm:= Vector2(- d.y, d.x) / ln
        var steps:= 12
        var body:= PackedVector2Array()
        for i in steps + 1:
            var u:= float(i) / float(steps)
            var env:= sin(PI * u)
            var wob:= sin(u * 9.7 + sd * 2.1) * thick * 0.1 + sin(u * 21.0 + sd) * thick * 0.04
            var hw:= thick *(0.18 + 0.82 * pow(env, 0.7)) *(0.82 + 0.18 * sin(u * 5.0 + sd * 1.3))
            body.append(a + d * u + nrm *(hw + wob))
        for i in range(steps, -1, -1):
            var u2:= float(i) / float(steps)
            var env2:= sin(PI * u2)
            var wob2:= sin(u2 * 8.3 + sd * 1.4) * thick * 0.08
            var hw2:= thick *(0.14 + 0.7 * pow(env2, 0.8)) *(0.78 + 0.22 * sin(u2 * 6.0 + sd))
            body.append(a + d * u2 - nrm *(hw2 + wob2))
        draw_colored_polygon(body, Color(color.r * 0.62, color.g * 0.62, color.b * 0.62, alpha))
        var hot_line:= PackedVector2Array()
        for i in steps + 1:
            var u3:= float(i) / float(steps)
            hot_line.append(a + d *(0.04 + 0.92 * u3) + nrm *(sin(u3 * 11.0 + sd) * thick * 0.06))
        draw_polyline(hot_line, Color(minf(1.0, color.r + 0.25), minf(1.0, color.g + 0.25), minf(1.0, color.b + 0.25), alpha * 0.62), maxf(1.0, thick * 0.2), true)
        for i in 7:
            var su:= 0.05 + 0.9 * absf(sin(sd * 3.1 + float(i) * 1.9))
            var off:= nrm *(sin(sd * 2.2 + float(i) * 2.7) * thick * 0.9)
            draw_circle(a + d * su + off, thick *(0.035 + 0.05 * absf(sin(float(i) * 3.3 + sd))), Color(color.r, color.g, color.b, alpha * 0.7))
