extends Node3D
const SPHERE_SEGMENTS:= 14
const MAX_RULE_ORBS:= 40
const MAX_QUICK_ORBS:= 10
const METEOR_FALL_TIME:= 3.65
const METEOR_SMALL_START_T:= 0.15
const METEOR_SMALL_HIT_T:= 1.0
const METEOR_BIG_START_T:= 1.42
const METEOR_BIG_HIT_T:= 2.65
const METEOR_BIG_BREAK_T:= 3.65
const METEOR_BIG_HIDE_T:= 2.72
const METEOR_SEQ_END_T:= 5.0
const METEOR_FWD:= 16.0
const METEOR_RIGHT:= 0.0
var _orb_mesh:SphereMesh
var _rule_orbs:Array[MeshInstance3D] =[]
var _quick_orbs:Array[MeshInstance3D] =[]
var _quick_data:Array[Dictionary] =[]
var _mat_cache:Dictionary ={}
var _meteor_root:Node3D
var _meteor_rock:MeshInstance3D
var _meteor_glow:MeshInstance3D
var _meteor_small_root:Node3D
var _meteor_big_root:Node3D
var _meteor_big_rock:MeshInstance3D
var _meteor_big_glow:MeshInstance3D
var _meteor_fwd:= Vector3(0.0, 0.0, -1.0)
var _meteor_impact:= Vector3.ZERO
var _meteor_active:= false
var _meteor_t:= 0.0
var _meteor_target:= Vector3.ZERO
var _susanoo_root:Node3D
var _susanoo_shell:MeshInstance3D
var _susanoo_inner:MeshInstance3D
var _susanoo_ring:MeshInstance3D
var _susanoo_arm_l:MeshInstance3D
var _susanoo_arm_r:MeshInstance3D
var _susanoo_mat:StandardMaterial3D
var _susanoo_mat_inner:StandardMaterial3D
var _susanoo_mat_ring:StandardMaterial3D
var _susanoo_active:= false
var _susanoo_t:= 0.0
var _susanoo_pos:= Vector3.ZERO
var _susanoo_model:Node3D = null
var _susanoo_model_ap:AnimationPlayer = null
var _susanoo_model_anims:Array[String] =[]
var _susanoo_model_anim:= ""
var _susanoo_model_loaded:= false
var _susanoo_model_source:= ""
var _susanoo_model_mat:StandardMaterial3D = null
var _susanoo_model_glow_mat:StandardMaterial3D = null
var _susanoo_light:OmniLight3D = null
var _susanoo_moving:= false
var _susanoo_yaw:= 0.0
var _susanoo_full_body:= false
var _susanoo_action:= ""
var _susanoo_action_left:= 0.0
var _susanoo_yaw_offset:= 0.0
var _built:= false
func _ready() -> void:
    _ensure_built()
func _ensure_built() -> void:
    if _built:
        return
    _built = true
    _orb_mesh = SphereMesh.new()
    _orb_mesh.radius = 0.5
    _orb_mesh.height = 1.0
    _orb_mesh.radial_segments = SPHERE_SEGMENTS
    _orb_mesh.rings = 7
    for i in MAX_RULE_ORBS:
        var mi:= _make_orb("RuleOrb%d" % i)
        _rule_orbs.append(mi)
    for i in MAX_QUICK_ORBS:
        var mi:= _make_orb("QuickOrb%d" % i)
        _quick_orbs.append(mi)
        _quick_data.append({"active":false, "from":Vector3.ZERO, "to":Vector3.ZERO, "t":0.0, "dur":0.2, "color":Color.WHITE})
    _build_meteor()
    _build_susanoo()
func _make_orb(nm:String) -> MeshInstance3D:
    var mi:= MeshInstance3D.new()
    mi.name = nm
    mi.mesh = _orb_mesh
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    mi.visible = false
    add_child(mi)
    return mi
func _mat(color:Color, additive:bool = false, alpha:float = 1.0) -> StandardMaterial3D:
    var key:= color.to_html(true) +("_a" if additive else "_o") + str(alpha)
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m:= StandardMaterial3D.new()
    if additive:
        m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        m.albedo_color = Color(color.r, color.g, color.b, alpha)
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        m.cull_mode = BaseMaterial3D.CULL_DISABLED
        m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
    else:
        m.albedo_color = Color(color.r * 0.74, color.g * 0.74, color.b * 0.74, 1.0)
        m.roughness = 0.32
        m.metallic = 0.0
        m.emission_enabled = true
        m.emission = Color(color.r, color.g, color.b)
        m.emission_energy_multiplier = 0.95
    _mat_cache[key] = m
    return m
func sync_projectiles(projectiles:Array, world_of_px:Callable) -> void:
    _ensure_built()
    var used:= 0
    for p in projectiles:
        if used >= _rule_orbs.size():
            break
        var kind:= str(p.get("kind", ""))
        var px:Vector2 = p.get("pos", Vector2.ZERO)
        var w:Vector3 = world_of_px.call(px)
        var radius_px:= float(p.get("radius", 8.0))
        var height:= 1.0
        var color:= Color("#ffd27a")
        var scale_m:= clampf(radius_px * 0.025 * 1.9, 0.36, 5.0)
        var spin:= 0.0
        match kind:
            "big_rasengan":
                height = 1.15
                color = Color("#8fd8ff")
                scale_m = maxf(0.8, radius_px * 0.025 * 1.9)
                spin = float(p.get("spin", 0.0))
                scale_m *= 1.0 + 0.1 * sin(spin * 22.0)
            "fireball":
                height = 1.05
                color = Color("#ff8a2a")
                scale_m = maxf(0.8, radius_px * 0.025 * 2.0)
            "crab_shot":
                height = 0.85
                color = Color(str(p.get("color", "#ffb060")))
                if color.v < 0.25:
                    color = Color("#ffb060")
                scale_m = maxf(0.34, radius_px * 0.025 * 2.2)
            "asura_missile":
                height = 1.15
                color = Color("#c39bff")
                scale_m = maxf(0.4, radius_px * 0.025 * 2.2)
                spin = float(p.get("t", 0.0)) * 9.0
            "kunai":
                height = 0.95
                color = Color("#eaf6ff")
                scale_m = 0.34
            _:
                height = 1.0
        var orb:= _rule_orbs[used]
        orb.visible = true
        orb.material_override = _mat(color)
        orb.position = Vector3(w.x, w.y + height, w.z)
        orb.scale = Vector3(scale_m, scale_m, scale_m)
        orb.rotation = Vector3(spin * 3.0, spin * 5.0, 0.0)
        used += 1
    for i in range(used, _rule_orbs.size()):
        if _rule_orbs[i].visible:
            _rule_orbs[i].visible = false
func spawn_quick_orb(from_world:Vector3, to_world:Vector3, color:Color, duration:float = 0.16) -> void:
    _ensure_built()
    for i in _quick_orbs.size():
        var d:Dictionary = _quick_data[i]
        if not bool(d.get("active", false)):
            d["active"] = true
            d["from"] = from_world + Vector3(0, 1.05, 0)
            d["to"] = to_world + Vector3(0, 0.95, 0)
            d["t"] = 0.0
            d["dur"] = maxf(0.05, duration)
            d["color"] = color
            var orb:= _quick_orbs[i]
            orb.visible = true
            orb.material_override = _mat(color)
            orb.position = d["from"]
            orb.scale = Vector3(0.55, 0.55, 0.55)
            return
func _sync_quick_orbs(dt:float) -> void:
    for i in _quick_orbs.size():
        var d:Dictionary = _quick_data[i]
        if not bool(d.get("active", false)):
            continue
        d["t"] = float(d["t"]) + dt
        var k:= clampf(float(d["t"]) / float(d["dur"]), 0.0, 1.0)
        var orb:= _quick_orbs[i]
        orb.position =(d["from"] as Vector3).lerp(d["to"] as Vector3, k) + Vector3(0, sin(k * PI) * 0.22, 0)
        var s:= 0.62 + 0.35 * sin(k * PI)
        orb.scale = Vector3(s, s, s)
        if k >= 1.0:
            d["active"] = false
            orb.visible = false
func _build_meteor() -> void:
    _meteor_root = Node3D.new()
    _meteor_root.name = "Meteor"
    _meteor_root.visible = false
    add_child(_meteor_root)
    var rock_mesh:= SphereMesh.new()
    rock_mesh.radius = 1.0
    rock_mesh.height = 2.0
    rock_mesh.radial_segments = 28
    rock_mesh.rings = 16
    var rock_mat:= StandardMaterial3D.new()
    rock_mat.albedo_color = Color("#2e1c14")
    rock_mat.roughness = 0.9
    rock_mat.emission_enabled = true
    rock_mat.emission = Color("#ff5a1a")
    rock_mat.emission_energy_multiplier = 0.35
    var glow_mesh:= SphereMesh.new()
    glow_mesh.radius = 0.5
    glow_mesh.height = 1.0
    glow_mesh.radial_segments = 16
    glow_mesh.rings = 8
    _meteor_small_root = Node3D.new()
    _meteor_small_root.name = "SmallMeteor"
    _meteor_root.add_child(_meteor_small_root)
    _meteor_rock = MeshInstance3D.new()
    _meteor_rock.name = "Rock"
    _meteor_rock.mesh = rock_mesh
    _meteor_rock.material_override = rock_mat
    _meteor_rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _meteor_small_root.add_child(_meteor_rock)
    _meteor_glow = MeshInstance3D.new()
    _meteor_glow.name = "Glow"
    _meteor_glow.mesh = glow_mesh
    _meteor_glow.material_override = _mat(Color("#ff7a2a"), true, 0.28)
    _meteor_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _meteor_small_root.add_child(_meteor_glow)
    _meteor_small_root.add_child(_make_trail_ring(Color("#ff9a4a")))
    _meteor_big_root = Node3D.new()
    _meteor_big_root.name = "BigMeteor"
    _meteor_root.add_child(_meteor_big_root)
    _meteor_big_rock = MeshInstance3D.new()
    _meteor_big_rock.name = "BigRock"
    _meteor_big_rock.mesh = rock_mesh
    _meteor_big_rock.material_override = rock_mat
    _meteor_big_rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _meteor_big_root.add_child(_meteor_big_rock)
    _meteor_big_glow = MeshInstance3D.new()
    _meteor_big_glow.name = "BigGlow"
    _meteor_big_glow.mesh = glow_mesh
    _meteor_big_glow.material_override = _mat(Color("#ff5a1a"), true, 0.15)
    _meteor_big_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _meteor_big_root.add_child(_meteor_big_glow)
    _meteor_big_root.add_child(_make_trail_ring(Color("#ff8a3a")))
func _make_trail_ring(color:Color) -> MeshInstance3D:
    var tm:= TorusMesh.new()
    tm.inner_radius = 0.72
    tm.outer_radius = 1.0
    tm.rings = 28
    tm.ring_segments = 5
    var mi:= MeshInstance3D.new()
    mi.name = "GlowRing"
    mi.mesh = tm
    mi.material_override = _mat(color, true, 0.55)
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return mi
func start_meteor(target_world:Vector3, facing:Vector3 = Vector3(0.0, 0.0, -1.0)) -> void:
    _ensure_built()
    _meteor_active = true
    _meteor_t = 0.0
    _meteor_target = target_world
    var f:= Vector3(facing.x, 0.0, facing.z)
    if f.length() < 0.001:
        f = Vector3(0.0, 0.0, -1.0)
    _meteor_fwd = f.normalized()
    _meteor_impact = target_world + _meteor_fwd * METEOR_FWD + Vector3(- _meteor_fwd.z, 0.0, _meteor_fwd.x) * METEOR_RIGHT
    _meteor_root.visible = true
    if _meteor_small_root != null:
        _meteor_small_root.visible = false
    if _meteor_big_root != null:
        _meteor_big_root.visible = false
func stop_meteor() -> void:
    _meteor_active = false
    _meteor_t = 0.0
    if _meteor_root != null:
        _meteor_root.visible = false
func _sync_meteor(dt:float) -> void:
    if not _meteor_active:
        return
    _meteor_t += dt
    var t:= _meteor_t
    var hit:= _meteor_impact
    var small_on:= t >= METEOR_SMALL_START_T and t < METEOR_BIG_HIT_T
    if _meteor_small_root != null:
        _meteor_small_root.visible = small_on
    if small_on:
        var k:= clampf((t - METEOR_SMALL_START_T) /(METEOR_SMALL_HIT_T - METEOR_SMALL_START_T), 0.0, 1.0)
        var kk:= k * k
        var s_start:= hit + Vector3(1.2, 20.0, -2.0)
        var s_end:= hit + Vector3(0.0, 11.4, 0.0)
        _meteor_small_root.position = s_start.lerp(s_end, kk)
        var ss:= lerpf(6.0, 12.0, kk)
        _meteor_rock.scale = Vector3(ss, ss * 0.92, ss)
        if k >= 1.0:
            _meteor_rock.rotation = Vector3(0.4, 0.9, 0.25)
            _meteor_small_root.position.y = s_end.y + 0.05 * sin(t * 26.0) * maxf(0.0, 1.0 -(t - METEOR_SMALL_HIT_T) * 2.0)
        else:
            _meteor_rock.rotation = Vector3(t * 2.2, t * 2.9, t * 1.3)
        _meteor_glow.scale = Vector3(ss * 1.25, ss * 1.25, ss * 1.25)
        var sring:= _meteor_small_root.get_child(2) as MeshInstance3D
        if sring != null:
            sring.scale = Vector3(ss * 1.12, ss * 1.12, ss * 1.12) *(1.0 + 0.12 * sin(t * 20.0))
            sring.rotation = Vector3(PI * 0.5, t * 1.5, 0.0)
    var big_on:= t >= METEOR_BIG_START_T and t < METEOR_BIG_HIDE_T
    if _meteor_big_root != null:
        _meteor_big_root.visible = big_on
    if big_on:
        var bk:= clampf((t - METEOR_BIG_START_T) /(METEOR_BIG_HIT_T - METEOR_BIG_START_T), 0.0, 1.0)
        var bkk:= pow(bk, 1.2)
        var b_start:= hit + Vector3(-2.5, 72.0, -4.0)
        var b_end:= hit + Vector3(0.0, 56.4, 0.0)
        _meteor_big_root.position = b_start.lerp(b_end, bkk)
        var bs:= 60.0
        _meteor_big_rock.scale = Vector3(bs, bs * 0.94, bs)
        if bk >= 1.0:
            _meteor_big_rock.rotation = Vector3(0.25, 0.6, 0.12)
            _meteor_big_root.position.y = b_end.y
        else:
            _meteor_big_rock.rotation = Vector3(t * 1.4, t * 2.0, t * 0.8)
        _meteor_big_glow.scale = Vector3(bs * 0.82, bs * 0.82, bs * 0.82) *(1.0 + 0.06 * sin(t * 17.0))
        var bring:= _meteor_big_root.get_child(2) as MeshInstance3D
        if bring != null:
            bring.scale = Vector3(bs * 0.78, bs * 0.78, bs * 0.78) *(1.0 + 0.08 * sin(t * 15.0))
            bring.rotation = Vector3(PI * 0.5, t * 1.2, 0.0)
    if t >= METEOR_SEQ_END_T:
        stop_meteor()
func _build_susanoo() -> void:
    _susanoo_root = Node3D.new()
    _susanoo_root.name = "SusanooShell"
    _susanoo_root.visible = false
    add_child(_susanoo_root)
    _susanoo_mat = StandardMaterial3D.new()
    _susanoo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _susanoo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _susanoo_mat.albedo_color = Color(0.4, 0.18, 0.92, 0.3)
    _susanoo_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
    _susanoo_mat_inner = StandardMaterial3D.new()
    _susanoo_mat_inner.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _susanoo_mat_inner.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _susanoo_mat_inner.albedo_color = Color(0.58, 0.34, 1.0, 0.2)
    _susanoo_mat_inner.cull_mode = BaseMaterial3D.CULL_DISABLED
    _susanoo_mat_ring = StandardMaterial3D.new()
    _susanoo_mat_ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    _susanoo_mat_ring.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _susanoo_mat_ring.albedo_color = Color(0.62, 0.38, 1.0, 0.86)
    _susanoo_mat_ring.cull_mode = BaseMaterial3D.CULL_DISABLED
    var shell_mesh:= SphereMesh.new()
    shell_mesh.radius = 1.0
    shell_mesh.height = 2.0
    shell_mesh.radial_segments = 22
    shell_mesh.rings = 12
    _susanoo_shell = MeshInstance3D.new()
    _susanoo_shell.name = "Outer"
    _susanoo_shell.mesh = shell_mesh
    _susanoo_shell.material_override = _susanoo_mat
    _susanoo_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _susanoo_shell.position = Vector3(0.0, 2.15, 0.0)
    _susanoo_shell.scale = Vector3(2.15, 2.35, 2.15)
    _susanoo_root.add_child(_susanoo_shell)
    _susanoo_inner = MeshInstance3D.new()
    _susanoo_inner.name = "Inner"
    _susanoo_inner.mesh = shell_mesh
    _susanoo_inner.material_override = _susanoo_mat_inner
    _susanoo_inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _susanoo_inner.position = Vector3(0.0, 1.75, 0.0)
    _susanoo_inner.scale = Vector3(1.35, 1.75, 1.35)
    _susanoo_root.add_child(_susanoo_inner)
    var ring_mesh:= TorusMesh.new()
    ring_mesh.inner_radius = 0.84
    ring_mesh.outer_radius = 1.0
    ring_mesh.rings = 44
    ring_mesh.ring_segments = 6
    _susanoo_ring = MeshInstance3D.new()
    _susanoo_ring.name = "GroundRing"
    _susanoo_ring.mesh = ring_mesh
    _susanoo_ring.material_override = _susanoo_mat_ring
    _susanoo_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _susanoo_ring.position = Vector3(0.0, 0.1, 0.0)
    _susanoo_ring.scale = Vector3(2.0, 1.0, 2.0)
    _susanoo_root.add_child(_susanoo_ring)
    for side in[-1.0, 1.0]:
        var arm_mesh:= SphereMesh.new()
        arm_mesh.radius = 0.5
        arm_mesh.height = 1.0
        arm_mesh.radial_segments = 12
        arm_mesh.rings = 6
        var arm:= MeshInstance3D.new()
        arm.name = "BladeL" if side < 0.0 else "BladeR"
        arm.mesh = arm_mesh
        arm.material_override = _susanoo_mat_ring
        arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        arm.position = Vector3(side * 1.55, 2.35, -0.25)
        arm.rotation = Vector3(0.25, 0.0, side * 0.42)
        arm.scale = Vector3(0.42, 2.55, 0.42)
        _susanoo_root.add_child(arm)
        if side < 0.0:
            _susanoo_arm_l = arm
        else:
            _susanoo_arm_r = arm
    _build_susanoo_model()
func _collect_mi(node:Node, out:Array) -> void:
    if node is MeshInstance3D:
        out.append(node)
    for ch in node.get_children():
        _collect_mi(ch, out)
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
func _load_scene_any(path:String) -> PackedScene:
    if ResourceLoader.exists(path):
        var res = load(path)
        if res is PackedScene:
            return res
    if not FileAccess.file_exists(path) or not ClassDB.class_exists("GLTFDocument"):
        return null
    var doc:= GLTFDocument.new()
    var state:= GLTFState.new()
    if doc.append_from_file(path, state) != OK:
        return null
    var node:= doc.generate_scene(state)
    if node == null:
        return null
    var ps:= PackedScene.new()
    if ps.pack(node) != OK:
        node.free()
        return null
    node.free()
    return ps
func _build_susanoo_model() -> void:
    if _susanoo_model_loaded:
        return
    _susanoo_model_loaded = true
    for path in["res://assets/actors/perfect_susanoo.glb", "res://assets/actors/hero_madara.glb"]:
        var ps:= _load_scene_any(path)
        if ps == null:
            continue
        var node:= ps.instantiate() as Node3D
        if node == null:
            continue
        var from_hero_madara:bool = str(path).ends_with("hero_madara.glb")
        var from_perfect:bool = str(path).ends_with("perfect_susanoo.glb")
        var meshes:Array =[]
        _collect_mi(node, meshes)
        var kept:= 0
        for m in meshes:
            var mi:= m as MeshInstance3D
            if from_hero_madara:
                if _mi_is_susanoo(mi):
                    kept += 1
                else:
                    mi.visible = false
            else:
                kept += 1
        if kept == 0:
            node.queue_free()
            continue
        _susanoo_full_body = from_perfect
        _susanoo_yaw_offset = deg_to_rad(-26.0) if from_perfect else 0.0
        if _susanoo_model_mat == null:
            _susanoo_model_mat = StandardMaterial3D.new()
            if from_perfect:
                _susanoo_model_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
                _susanoo_model_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
                _susanoo_model_mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
                _susanoo_model_mat.albedo_color = Color(0.22, 0.38, 0.98, 0.93)
                _susanoo_model_mat.metallic = 0.05
                _susanoo_model_mat.roughness = 0.34
                _susanoo_model_mat.emission_enabled = true
                _susanoo_model_mat.emission = Color(0.16, 0.36, 1.0)
                _susanoo_model_mat.emission_energy_multiplier = 0.55
                _susanoo_model_mat.rim_enabled = true
                _susanoo_model_mat.rim = 0.9
                _susanoo_model_mat.rim_tint = 0.75
                _susanoo_model_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
                _susanoo_model_mat.no_depth_test = false
            else:
                _susanoo_model_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
                _susanoo_model_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
                _susanoo_model_mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
                _susanoo_model_mat.albedo_color = Color(0.46, 0.62, 1.0, 0.86)
                _susanoo_model_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
                _susanoo_model_mat.no_depth_test = false
        if _susanoo_model_glow_mat == null:
            _susanoo_model_glow_mat = StandardMaterial3D.new()
            _susanoo_model_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
            _susanoo_model_glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            _susanoo_model_glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
            _susanoo_model_glow_mat.albedo_color = Color(0.62, 0.84, 1.0, 0.55)
            _susanoo_model_glow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
            _susanoo_model_glow_mat.no_depth_test = false
        for m in meshes:
            var mi2:= m as MeshInstance3D
            if mi2.visible and mi2.mesh != null:
                for si in mi2.mesh.get_surface_count():
                    var surf_mat:Material = _susanoo_model_mat
                    var orig_mat:= mi2.mesh.surface_get_material(si)
                    if orig_mat != null and orig_mat.resource_name.to_lower().contains("glow"):
                        surf_mat = _susanoo_model_glow_mat
                    mi2.set_surface_override_material(si, surf_mat)
                mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                mi2.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        node.name = "SusanooAvatar"
        node.position = Vector3.ZERO
        node.rotation = Vector3.ZERO
        var sc:= 2.35 if from_hero_madara else 1.0
        node.scale = Vector3(sc, sc, sc)
        _susanoo_root.add_child(node)
        var aps:= node.find_children("*", "AnimationPlayer", true, false)
        if not aps.is_empty():
            _susanoo_model_ap = aps[0] as AnimationPlayer
            for nm in _susanoo_model_ap.get_animation_list():
                var nms:= str(nm)
                _susanoo_model_anims.append(nms)
                var a:= _susanoo_model_ap.get_animation(nm)
                if a != null:
                    a.loop_mode = Animation.LOOP_LINEAR if nms in["Idle", "Walk"] else Animation.LOOP_NONE
            if _susanoo_model_anims.has("Idle"):
                _susanoo_model_ap.play("Idle")
                _susanoo_model_anim = "Idle"
        if _susanoo_arm_l != null:
            _susanoo_arm_l.visible = false
        if _susanoo_arm_r != null:
            _susanoo_arm_r.visible = false
        if from_perfect:
            if _susanoo_shell != null:
                _susanoo_shell.visible = false
            if _susanoo_inner != null:
                _susanoo_inner.visible = false
            if _susanoo_mat_ring != null:
                _susanoo_mat_ring.albedo_color = Color(0.42, 0.66, 1.0, 0.34)
        _susanoo_light = OmniLight3D.new()
        _susanoo_light.light_color = Color("#7f9dff")
        _susanoo_light.light_energy = 2.6 if from_perfect else 2.0
        _susanoo_light.omni_range = 26.0 if from_perfect else 12.0
        _susanoo_light.position = Vector3(0.0, 4.6 if from_perfect else 3.0, -1.0)
        _susanoo_root.add_child(_susanoo_light)
        _susanoo_model = node
        _susanoo_model_source = path
        print("[BattleFx] Susanoo avatar source=", path, " kept_meshes=", kept, " anims=", _susanoo_model_anims, " scale=", sc, " full_body=", from_perfect)
        break
func susanoo_play_action(nm:String, dur:float) -> void:
    if _susanoo_model_ap == null or not _susanoo_model_anims.has(nm):
        return
    _susanoo_model_ap.speed_scale = 1.0
    _susanoo_model_ap.play(nm, 0.06)
    _susanoo_model_anim = nm
    _susanoo_action = nm
    _susanoo_action_left = maxf(0.12, dur)
func set_susanoo(active:bool, player_world:Vector3, dt:float = 0.016, moving:bool = false, yaw:float = 0.0) -> void:
    _ensure_built()
    var was_active:= _susanoo_active
    _susanoo_active = active
    _susanoo_moving = moving
    _susanoo_yaw = yaw
    if not active:
        if _susanoo_root.visible:
            _susanoo_root.visible = false
        _susanoo_t = 0.0
        _susanoo_action = ""
        _susanoo_action_left = 0.0
        return
    _susanoo_t += dt
    if not _susanoo_root.visible:
        _susanoo_root.visible = true
        _susanoo_pos = player_world
    if not was_active and _susanoo_model_ap != null and _susanoo_action_left <= 0.0 and _susanoo_model_anims.has("Ult"):
        _susanoo_model_ap.speed_scale = 1.0
        _susanoo_model_ap.play("Ult", 0.05)
        _susanoo_model_anim = "Ult"
        _susanoo_action = "Ult"
        _susanoo_action_left = 0.9
    _susanoo_pos = _susanoo_pos.lerp(player_world, 1.0 - exp(-16.0 * dt))
    _susanoo_root.position = _susanoo_pos
    if _susanoo_model != null:
        _susanoo_root.rotation.y = yaw + _susanoo_yaw_offset
        if _susanoo_action_left > 0.0:
            _susanoo_action_left = maxf(0.0, _susanoo_action_left - dt)
            if _susanoo_action_left <= 0.0:
                _susanoo_action = ""
        if _susanoo_model_ap != null:
            var want:= ""
            if _susanoo_action_left > 0.0 and _susanoo_action != "" and _susanoo_model_anims.has(_susanoo_action):
                want = _susanoo_action
            elif moving:
                want = "Walk"
            else:
                want = "Idle"
            if not _susanoo_model_anims.has(want):
                want = "Idle" if _susanoo_model_anims.has("Idle") else ""
            if want != "":
                if _susanoo_model_ap.current_animation != want or not _susanoo_model_ap.is_playing():
                    _susanoo_model_ap.play(want, 0.1 if want in["Attack", "Skill", "Ult"] else 0.18)
                    _susanoo_model_anim = want
                if want == "Walk":
                    _susanoo_model_ap.speed_scale = 0.92
                else:
                    _susanoo_model_ap.speed_scale = 1.0
        if _susanoo_light != null:
            _susanoo_light.light_energy =(2.6 if _susanoo_full_body else 2.0) + 0.6 * sin(_susanoo_t * 5.0)
        if _susanoo_full_body:
            var msc:= 1.0 + 0.012 * sin(_susanoo_t * 3.2)
            _susanoo_model.scale = Vector3(msc, msc, msc)
    var pulse:= 1.0 + 0.045 * sin(_susanoo_t * 4.6)
    if not _susanoo_full_body:
        _susanoo_shell.scale = Vector3(2.15, 2.35, 2.15) * pulse
        _susanoo_mat.albedo_color = Color(0.4, 0.18, 0.92, 0.26 + 0.08 *(0.5 + 0.5 * sin(_susanoo_t * 5.2)))
        if _susanoo_arm_l != null:
            _susanoo_arm_l.rotation.x = 0.25 + 0.1 * sin(_susanoo_t * 3.4)
        if _susanoo_arm_r != null:
            _susanoo_arm_r.rotation.x = 0.25 - 0.1 * sin(_susanoo_t * 3.4)
    var ring_scale:= Vector3(2.45, 1.0, 2.45) if _susanoo_full_body else Vector3(2.0, 1.0, 2.0)
    _susanoo_ring.scale = ring_scale *(1.0 + 0.07 * sin(_susanoo_t * 3.1))
    _susanoo_ring.rotation.y += dt * 1.6
func tick(dt:float, projectiles:Array, world_of_px:Callable) -> void:
    if not _built:
        _ensure_built()
    sync_projectiles(projectiles, world_of_px)
    _sync_quick_orbs(dt)
    _sync_meteor(dt)
func clear_all() -> void:
    _ensure_built()
    for o in _rule_orbs:
        o.visible = false
    for i in _quick_orbs.size():
        _quick_data[i]["active"] = false
        _quick_orbs[i].visible = false
    stop_meteor()
    _susanoo_active = false
    _susanoo_t = 0.0
    _susanoo_action = ""
    _susanoo_action_left = 0.0
    if _susanoo_root != null:
        _susanoo_root.visible = false
