extends CharacterBody3D
signal footstep(surface:String, sprinting:bool)
signal jumped
signal landed(surface:String)
const WALK_SPEED:= 5.4
const SPRINT_SPEED:= 9.2
const ACCEL:= 34.0
const DECEL:= 42.0
const TURN_SPEED:= 13.0
const CAPSULE_RADIUS:= 0.34
const CAPSULE_HEIGHT:= 1.7
const STEP_CLEARANCE:= 0.55
const SUSANOO_COLLISION_RADIUS:= 2.4
const COLLISION_RADIUS_MAX:= 2.72
const COLLISION_BIG_EXTRA_HEIGHT:= 0.8
const JUMP_SPEED:= 6.2
const GRAVITY:= 16.5
var terrain:KonohaTerrain
var input_enabled:= true
var move_dir:= Vector3.ZERO
var sprinting:= false
var yaw_target:= 0.0
var current_yaw:= 0.0
var bounds_min:= Vector2(-99999, -99999)
var bounds_max:= Vector2(99999, 99999)
var has_bounds:= false
var _visual:Node3D
var external_visual:Node3D = null
var _collision_shape:CollisionShape3D
var _collision_radius:= CAPSULE_RADIUS
var move_speed_override:= -1.0
var dash_active:= false
var _dash_dir:= Vector3.ZERO
var _dash_speed:= 0.0
var _dash_remaining:= 0.0
var _body_pivot:Node3D
var _head_pivot:Node3D
var _leg_l:Node3D
var _leg_r:Node3D
var _arm_l:Node3D
var _arm_r:Node3D
var _scarf_l:Node3D
var _scarf_r:Node3D
var _band_l:Node3D
var _band_r:Node3D
var _phase:= 0.0
var _move_blend:= 0.0
var _run_blend:= 0.0
var _step_accum:= 0.0
var _last_pos:= Vector3.ZERO
var _vy:= 0.0
var _airborne:= false
var _air_blend:= 0.0
var _land_timer:= 0.0
var _mat_cache:Dictionary ={}
var _mesh_batches:Dictionary ={}
var _player_material:ShaderMaterial
var max_vertical_step:= 0.0
var total_distance:= 0.0
func _ready() -> void:
    name = "Player"
    collision_layer = 1
    collision_mask = 2
    motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
    floor_stop_on_slope = false
    floor_max_angle = deg_to_rad(55.0)
    safe_margin = 0.035
    wall_min_slide_angle = deg_to_rad(12.0)
    _ensure_collision_shape()
func setup(p_terrain:KonohaTerrain) -> void:
    terrain = p_terrain
    _ensure_collision_shape()
    _build_visual()
    _last_pos = global_position
    if terrain != null:
        global_position.y = terrain.height_at_godot(global_position.x, global_position.z)
func _ensure_collision_shape() -> void:
    if _collision_shape != null and is_instance_valid(_collision_shape):
        return
    var cs:= get_node_or_null("CollisionShape3D") as CollisionShape3D
    if cs == null:
        cs = CollisionShape3D.new()
        cs.name = "CollisionShape3D"
        cs.shape = CapsuleShape3D.new()
        add_child(cs)
    _collision_shape = cs
    _apply_collision_shape()
func _apply_collision_shape() -> void:
    if _collision_shape == null or not is_instance_valid(_collision_shape):
        return
    var r:float = _collision_radius
    if r > CAPSULE_RADIUS + 0.001:
        var cyl:= _collision_shape.shape as CylinderShape3D
        if cyl == null:
            cyl = CylinderShape3D.new()
            _collision_shape.shape = cyl
        var h:float = 2.0 * r + COLLISION_BIG_EXTRA_HEIGHT
        cyl.radius = r
        cyl.height = h
        _collision_shape.position = Vector3(0.0, STEP_CLEARANCE + h * 0.5, 0.0)
    else:
        var cap:= _collision_shape.shape as CapsuleShape3D
        if cap == null:
            cap = CapsuleShape3D.new()
            _collision_shape.shape = cap
        cap.radius = CAPSULE_RADIUS
        cap.height = CAPSULE_HEIGHT
        _collision_shape.position = Vector3(0.0, STEP_CLEARANCE + CAPSULE_HEIGHT * 0.5, 0.0)
func set_collision_radius_scale(scale:float) -> void:
    var max_scale:float = COLLISION_RADIUS_MAX / CAPSULE_RADIUS
    set_body_radius(CAPSULE_RADIUS * clampf(scale, 1.0, max_scale))
func set_body_radius(radius_m:float) -> void:
    _ensure_collision_shape()
    _collision_radius = clampf(radius_m, CAPSULE_RADIUS, COLLISION_RADIUS_MAX)
    _apply_collision_shape()
func reset_collision_radius() -> void:
    set_body_radius(CAPSULE_RADIUS)
func get_collision_radius() -> float:
    return _collision_radius
func get_collision_radius_scale() -> float:
    return _collision_radius / CAPSULE_RADIUS
func is_collision_radius_scaled() -> bool:
    return _collision_radius > CAPSULE_RADIUS + 0.0001
func get_collision_shape() -> CollisionShape3D:
    _ensure_collision_shape()
    return _collision_shape
func set_bounds(min_x:float, min_z:float, max_x:float, max_z:float) -> void:
    bounds_min = Vector2(min_x, min_z)
    bounds_max = Vector2(max_x, max_z)
    has_bounds = true
func set_input_enabled(enabled:bool) -> void:
    input_enabled = enabled
    if not enabled:
        move_dir = Vector3.ZERO
        sprinting = false
func set_move_input(world_dir:Vector3, want_sprint:bool) -> void:
    if not input_enabled:
        move_dir = Vector3.ZERO
        sprinting = false
        return
    move_dir = Vector3(world_dir.x, 0.0, world_dir.z)
    if move_dir.length() > 1.0:
        move_dir = move_dir.normalized()
    sprinting = want_sprint
func teleport_blender(bx:float, by:float, face_yaw_deg:float = 0.0) -> void:
    var gx:= bx
    var gz:= - by
    var gy:= terrain.height_at_godot(gx, gz) if terrain != null else -20.0
    global_position = Vector3(gx, gy, gz)
    velocity = Vector3.ZERO
    yaw_target = face_yaw_deg
    current_yaw = face_yaw_deg
    if _visual != null:
        _visual.rotation.y = deg_to_rad(current_yaw)
    if external_visual != null and is_instance_valid(external_visual):
        external_visual.rotation.y = deg_to_rad(current_yaw)
    _last_pos = global_position
    _step_accum = 0.0
    _vy = 0.0
    _airborne = false
    _land_timer = 0.0
    _air_blend = 0.0
func set_external_visual(node:Node3D) -> void:
    clear_external_visual()
    if node == null:
        return
    if _visual != null:
        _visual.visible = false
    external_visual = node
    external_visual.name = "ExternalHeroVisual"
    add_child(external_visual)
    external_visual.position = Vector3(0.0, 0.0, 0.0)
    external_visual.rotation = Vector3(0.0, deg_to_rad(current_yaw), 0.0)
func clear_external_visual() -> void:
    if external_visual != null and is_instance_valid(external_visual):
        external_visual.queue_free()
    external_visual = null
    if _visual != null:
        _visual.visible = true
func set_move_speed_override(mps:float) -> void:
    move_speed_override = mps
func start_dash(world_dir:Vector3, speed_mps:float, duration:float) -> void:
    var flat:= Vector3(world_dir.x, 0.0, world_dir.z)
    if flat.length() < 0.001 or duration <= 0.0:
        return
    _dash_dir = flat.normalized()
    _dash_speed = maxf(0.0, speed_mps)
    _dash_remaining = maxf(0.0, duration)
    dash_active = true
    velocity.x = _dash_dir.x * _dash_speed
    velocity.z = _dash_dir.z * _dash_speed
func is_dashing() -> bool:
    return dash_active
func request_jump() -> void:
    if not input_enabled or _airborne:
        return
    _vy = JUMP_SPEED
    _airborne = true
    velocity.y = _vy
    _step_accum = 0.0
    jumped.emit()
func _physics_process(delta:float) -> void:
    var dir:= move_dir
    var moving:= dir.length() > 0.06
    if dash_active:
        _dash_remaining -= delta
        velocity.x = _dash_dir.x * _dash_speed
        velocity.z = _dash_dir.z * _dash_speed
        yaw_target = rad_to_deg(atan2(- _dash_dir.x, - _dash_dir.z))
        if _dash_remaining <= 0.0:
            dash_active = false
            velocity.x = 0.0
            velocity.z = 0.0
    else:
        var max_speed:= SPRINT_SPEED if(moving and sprinting) else WALK_SPEED
        if move_speed_override >= 0.0:
            max_speed = move_speed_override
        var target_vel:= dir * max_speed
        var accel:= ACCEL if moving else DECEL
        velocity.x = move_toward(velocity.x, target_vel.x, accel * delta)
        velocity.z = move_toward(velocity.z, target_vel.z, accel * delta)
    if _airborne:
        _vy -= GRAVITY * delta
        velocity.y = _vy
    else:
        velocity.y = 0.0
    if moving and not dash_active:
        yaw_target = rad_to_deg(atan2(- dir.x, - dir.z))
    move_and_slide()
    if has_bounds:
        global_position.x = clampf(global_position.x, bounds_min.x, bounds_max.x)
        global_position.z = clampf(global_position.z, bounds_min.y, bounds_max.y)
    if terrain != null:
        var ground_y:= terrain.height_at_godot(global_position.x, global_position.z)
        var prev_y:= global_position.y
        if _airborne:
            if global_position.y <= ground_y and _vy <= 0.0:
                global_position.y = ground_y
                _vy = 0.0
                velocity.y = 0.0
                _airborne = false
                _land_timer = 0.2
                landed.emit(terrain.surface_at_godot(global_position.x, global_position.z))
            elif global_position.y < ground_y:
                global_position.y = ground_y
        else:
            if absf(ground_y - prev_y) > 0.75:
                ground_y = prev_y + clampf(ground_y - prev_y, -0.75, 0.75)
            var dy:= absf(ground_y - prev_y)
            max_vertical_step = maxf(max_vertical_step, dy)
            global_position.y = ground_y
    if _land_timer > 0.0:
        _land_timer = maxf(0.0, _land_timer - delta)
    var moved:= Vector2(global_position.x - _last_pos.x, global_position.z - _last_pos.z).length()
    total_distance += moved
    var speed:= Vector2(velocity.x, velocity.z).length()
    _move_blend = lerpf(_move_blend, 1.0 if(moving and speed > 0.6) else 0.0, 1.0 - exp(-12.0 * delta))
    _run_blend = lerpf(_run_blend, 1.0 if(moving and sprinting and speed > 6.2) else 0.0, 1.0 - exp(-8.0 * delta))
    if moved > 0.0005 and moving and not _airborne:
        _step_accum += moved
        var stride:= lerpf(1.48, 2.12, _run_blend)
        if _step_accum >= stride:
            _step_accum -= stride
            var surface:= "stone"
            if terrain != null:
                surface = terrain.surface_at_godot(global_position.x, global_position.z)
            footstep.emit(surface, _run_blend > 0.55)
    _last_pos = global_position
    _animate(delta)
func _animate(delta:float) -> void:
    if _visual == null:
        return
    var target_yaw:= deg_to_rad(yaw_target)
    current_yaw = rad_to_deg(lerp_angle(deg_to_rad(current_yaw), target_yaw, 1.0 - exp(- TURN_SPEED * delta)))
    _visual.rotation.y = deg_to_rad(current_yaw)
    if external_visual != null and is_instance_valid(external_visual):
        _animate_external_visual(delta)
        return
    var speed_norm:= clampf(Vector2(velocity.x, velocity.z).length() / SPRINT_SPEED, 0.0, 1.0)
    var cadence:= lerpf(9.6, 13.8, _run_blend)
    _phase += delta * lerpf(2.2, cadence, _move_blend)
    if _body_pivot == null:
        return
    _air_blend = lerpf(_air_blend, 1.0 if _airborne else 0.0, 1.0 - exp(-15.0 * delta))
    var s:= sin(_phase)
    var c:= cos(_phase)
    var swing:= lerpf(0.7, 1.0, _run_blend) * _move_blend
    _leg_l.rotation.x = lerpf(s * 0.62 * swing, -0.58, _air_blend)
    _leg_r.rotation.x = lerpf(- s * 0.62 * swing, 0.34, _air_blend)
    _leg_l.rotation.z = 0.02
    _leg_r.rotation.z = -0.02
    _arm_l.rotation.x = lerpf(- s * 0.52 * swing, -0.78, _air_blend)
    _arm_r.rotation.x = lerpf(s * 0.52 * swing, -0.78, _air_blend)
    _arm_l.rotation.z = lerpf(lerpf(-0.1, -0.16, _run_blend), -0.5, _air_blend)
    _arm_r.rotation.z = lerpf(lerpf(0.1, 0.16, _run_blend), 0.5, _air_blend)
    var bob:= absf(c) * 0.042 * _move_blend + sin(_phase * 0.9) * 0.008 *(1.0 - _move_blend)
    var land_dip:= -0.085 * sin(clampf(_land_timer / 0.2, 0.0, 1.0) * PI)
    _body_pivot.position.y = 0.68 + bob + land_dip
    _body_pivot.rotation.x = -0.1 * _run_blend - 0.025 * _move_blend - 0.1 * _air_blend
    _body_pivot.rotation.z = s * 0.028 * _move_blend
    _head_pivot.rotation.x = 0.06 * _run_blend + 0.02 * sin(_phase * 2.0) * _move_blend
    _head_pivot.rotation.y = sin(_phase) * 0.035 * _move_blend
    var flutter:= sin(_phase * 1.0 + 0.7) * 0.12 * _move_blend
    _scarf_l.rotation.x = 0.3 + 0.3 * _move_blend + 0.2 * _run_blend + flutter
    _scarf_r.rotation.x = 0.36 + 0.34 * _move_blend + 0.22 * _run_blend - flutter * 0.8
    _scarf_l.rotation.z = 0.1 + 0.08 * _run_blend + sin(_phase * 1.3) * 0.05
    _scarf_r.rotation.z = -0.12 - 0.07 * _run_blend - sin(_phase * 1.3 + 0.5) * 0.05
    if _band_l != null:
        _band_l.rotation.x = 0.15 + 0.25 * _move_blend + flutter * 0.6
        _band_r.rotation.x = 0.15 + 0.25 * _move_blend - flutter * 0.4
        _band_l.rotation.z = 0.16 + 0.05 * _run_blend
        _band_r.rotation.z = -0.16 - 0.05 * _run_blend
func _animate_external_visual(delta:float) -> void:
    var speed_norm:= clampf(Vector2(velocity.x, velocity.z).length() / maxf(1.0, SPRINT_SPEED), 0.0, 1.0)
    var cadence:= lerpf(9.6, 14.0, _run_blend)
    _phase += delta * lerpf(2.0, cadence, _move_blend)
    var s:= sin(_phase)
    var bob:= absf(cos(_phase)) * 0.055 * _move_blend
    var air_lift:= 0.05 * _air_blend
    external_visual.position = Vector3(s * 0.035 * _move_blend, bob + air_lift, 0.0)
    external_visual.rotation.y = deg_to_rad(current_yaw)
    external_visual.rotation.x = -0.07 * _move_blend - 0.1 * _run_blend - 0.12 * _air_blend
    external_visual.rotation.z = s * 0.035 * _move_blend +(0.2 if dash_active else 0.0)
    external_visual.scale = Vector3.ONE
func _material(key:String, color:Color, rough:float = 0.84, metal:float = 0.0) -> StandardMaterial3D:
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m:= StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = rough
    m.metallic = metal
    m.metallic_specular = 0.28
    m.rim_enabled = false
    _mat_cache[key] = m
    return m
func _add_mesh(parent:Node3D, mesh:Mesh, mat:Material, pos:Vector3, rot_deg:Vector3 = Vector3.ZERO, scl:Vector3 = Vector3.ONE, shadow:bool = true) -> void:
    if not _mesh_batches.has(parent):
        _mesh_batches[parent] =[]
    _mesh_batches[parent].append({"mesh":mesh, "mat":mat, "pos":pos, "rot":rot_deg, "scl":scl, "shadow":shadow})
func _bake_mesh_batches() -> void:
    _player_material = ShaderMaterial.new()
    _player_material.shader = load("res://shaders/paper_fast.gdshader")
    _player_material.set_shader_parameter("tint", Color(1, 1, 1, 1))
    for parent in _mesh_batches.keys():
        var verts:= PackedVector3Array()
        var norms:= PackedVector3Array()
        var cols:= PackedColorArray()
        var idx:= PackedInt32Array()
        var cast:= false
        for part in _mesh_batches[parent]:
            var mesh:Mesh = part["mesh"]
            var smat:StandardMaterial3D = part["mat"]
            var arrays:= mesh.surface_get_arrays(0)
            var mv:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
            var mn:PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
            var midx = arrays[Mesh.ARRAY_INDEX]
            var rot:Vector3 = part["rot"]
            var xf:= Transform3D(Basis.from_euler(Vector3(deg_to_rad(rot.x), deg_to_rad(rot.y), deg_to_rad(rot.z))) * Basis.from_scale(part["scl"]), part["pos"])
            var base_col:= smat.albedo_color.srgb_to_linear()
            var alpha:= clampf(smat.roughness, 0.05, 1.0)
            var vcol:= Color(base_col.r, base_col.g, base_col.b, alpha)
            var off:= verts.size()
            for i in mv.size():
                verts.append(xf * mv[i])
                norms.append((xf.basis * mn[i]).normalized())
                cols.append(vcol)
            if midx != null:
                for j in midx:
                    idx.append(off + int(j))
            else:
                for j in mv.size():
                    idx.append(off + j)
            if bool(part["shadow"]):
                cast = true
        if verts.is_empty():
            continue
        var out:Array =[]
        out.resize(Mesh.ARRAY_MAX)
        out[Mesh.ARRAY_VERTEX] = verts
        out[Mesh.ARRAY_NORMAL] = norms
        out[Mesh.ARRAY_COLOR] = cols
        out[Mesh.ARRAY_INDEX] = idx
        var am:= ArrayMesh.new()
        am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
        var node:= MeshInstance3D.new()
        node.name = "Batch_" + str(parent.name)
        node.mesh = am
        node.material_override = _player_material
        node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        node.extra_cull_margin = 1.5
        var tiny:bool = parent == _band_l or parent == _band_r
        node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if(cast and not tiny) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        parent.add_child(node)
func _pivot(parent:Node3D, pos:Vector3, nm:String) -> Node3D:
    var n:= Node3D.new()
    n.name = nm
    n.position = pos
    parent.add_child(n)
    return n
func _build_visual() -> void:
    if _visual != null:
        return
    _mesh_batches.clear()
    _visual = Node3D.new()
    _visual.name = "PaperShinobi"
    add_child(_visual)
    var orange:= _material("orange", Color("#e56b2f"), 0.82)
    var orange_dark:= _material("orange_dark", Color("#b64a22"), 0.86)
    var navy:= _material("navy", Color("#1d2b48"), 0.88)
    var navy_light:= _material("navy_light", Color("#2c416d"), 0.85)
    var cream:= _material("cream", Color("#eed9b2"), 0.88)
    var skin:= _material("skin", Color("#f0bf99"), 0.8)
    var hair:= _material("hair", Color("#2c2421"), 0.86)
    var band:= _material("band", Color("#27467b"), 0.82)
    var steel:= _material("steel", Color("#cbd4da"), 0.38, 0.65)
    var steel_dark:= _material("steel_dark", Color("#6d7b86"), 0.48, 0.55)
    var scarf:= _material("scarf", Color("#e7a23c"), 0.9)
    var scarf_dark:= _material("scarf_dark", Color("#c47d27"), 0.92)
    var rope:= _material("rope", Color("#d9c7a1"), 0.95)
    _leg_l = _pivot(_visual, Vector3(-0.135, 0.68, 0.0), "LegL")
    _leg_r = _pivot(_visual, Vector3(0.135, 0.68, 0.0), "LegR")
    for leg in[_leg_l, _leg_r]:
        var leg_mesh:= CylinderMesh.new()
        leg_mesh.top_radius = 0.098
        leg_mesh.bottom_radius = 0.078
        leg_mesh.height = 0.5
        leg_mesh.radial_segments = 10
        leg_mesh.rings = 2
        _add_mesh(leg, leg_mesh, navy, Vector3(0.0, -0.3, 0.0))
        var wrap:= CylinderMesh.new()
        wrap.top_radius = 0.086
        wrap.bottom_radius = 0.082
        wrap.height = 0.16
        wrap.radial_segments = 10
        _add_mesh(leg, wrap, cream, Vector3(0.0, -0.515, 0.0))
        var foot:= BoxMesh.new()
        foot.size = Vector3(0.17, 0.105, 0.31)
        _add_mesh(leg, foot, navy_light, Vector3(0.0, -0.625, -0.075))
        var strap:= BoxMesh.new()
        strap.size = Vector3(0.178, 0.045, 0.065)
        _add_mesh(leg, strap, cream, Vector3(0.0, -0.59, -0.14))
    _body_pivot = _pivot(_visual, Vector3(0.0, 0.68, 0.0), "BodyPivot")
    var hips:= CapsuleMesh.new()
    hips.radius = 0.205
    hips.height = 0.28
    hips.radial_segments = 12
    hips.rings = 3
    _add_mesh(_body_pivot, hips, navy, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, Vector3(1.0, 0.8, 0.86))
    var belt:= CylinderMesh.new()
    belt.top_radius = 0.215
    belt.bottom_radius = 0.215
    belt.height = 0.075
    belt.radial_segments = 14
    _add_mesh(_body_pivot, belt, navy_light, Vector3(0.0, 0.125, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.87))
    var buckle:= BoxMesh.new()
    buckle.size = Vector3(0.085, 0.075, 0.035)
    _add_mesh(_body_pivot, buckle, steel, Vector3(0.0, 0.125, -0.19))
    var torso:= CapsuleMesh.new()
    torso.radius = 0.215
    torso.height = 0.58
    torso.radial_segments = 14
    torso.rings = 4
    _add_mesh(_body_pivot, torso, orange, Vector3(0.0, 0.4, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.83))
    var zip:= BoxMesh.new()
    zip.size = Vector3(0.028, 0.41, 0.025)
    _add_mesh(_body_pivot, zip, orange_dark, Vector3(0.0, 0.4, -0.185))
    var collar:= CylinderMesh.new()
    collar.top_radius = 0.165
    collar.bottom_radius = 0.195
    collar.height = 0.11
    collar.radial_segments = 14
    _add_mesh(_body_pivot, collar, orange_dark, Vector3(0.0, 0.69, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.9))
    var pouch:= BoxMesh.new()
    pouch.size = Vector3(0.13, 0.17, 0.1)
    _add_mesh(_body_pivot, pouch, navy_light, Vector3(0.21, 0.1, 0.08), Vector3(0.0, 18.0, 0.0))
    var pouch_flap:= BoxMesh.new()
    pouch_flap.size = Vector3(0.14, 0.055, 0.11)
    _add_mesh(_body_pivot, pouch_flap, cream, Vector3(0.213, 0.175, 0.078), Vector3(0.0, 18.0, 0.0))
    var scroll:= CylinderMesh.new()
    scroll.top_radius = 0.055
    scroll.bottom_radius = 0.055
    scroll.height = 0.36
    scroll.radial_segments = 10
    _add_mesh(_body_pivot, scroll, rope, Vector3(-0.09, 0.4, 0.195), Vector3(0.0, 0.0, 14.0))
    _add_mesh(_body_pivot, _disc_mesh(0.06), orange_dark, Vector3(-0.135, 0.575, 0.195), Vector3(90.0, 0.0, 14.0))
    _add_mesh(_body_pivot, _disc_mesh(0.06), orange_dark, Vector3(-0.045, 0.225, 0.195), Vector3(90.0, 0.0, 14.0))
    _arm_l = _pivot(_body_pivot, Vector3(-0.265, 0.56, 0.0), "ArmL")
    _arm_r = _pivot(_body_pivot, Vector3(0.265, 0.56, 0.0), "ArmR")
    for arm in[_arm_l, _arm_r]:
        var shoulder:= SphereMesh.new()
        shoulder.radius = 0.11
        shoulder.height = 0.22
        shoulder.radial_segments = 12
        shoulder.rings = 5
        _add_mesh(arm, shoulder, orange, Vector3(0.0, -0.015, 0.0))
        var sleeve:= CylinderMesh.new()
        sleeve.top_radius = 0.098
        sleeve.bottom_radius = 0.085
        sleeve.height = 0.28
        sleeve.radial_segments = 10
        _add_mesh(arm, sleeve, orange, Vector3(0.0, -0.16, 0.0))
        var forearm:= CylinderMesh.new()
        forearm.top_radius = 0.074
        forearm.bottom_radius = 0.065
        forearm.height = 0.23
        forearm.radial_segments = 10
        _add_mesh(arm, forearm, cream, Vector3(0.0, -0.405, 0.0))
        var hand:= SphereMesh.new()
        hand.radius = 0.078
        hand.height = 0.15
        hand.radial_segments = 10
        hand.rings = 5
        _add_mesh(arm, hand, skin, Vector3(0.0, -0.55, -0.008))
    _head_pivot = _pivot(_body_pivot, Vector3(0.0, 0.77, 0.0), "HeadPivot")
    var neck:= CylinderMesh.new()
    neck.top_radius = 0.105
    neck.bottom_radius = 0.115
    neck.height = 0.14
    neck.radial_segments = 12
    _add_mesh(_head_pivot, neck, skin, Vector3(0.0, -0.06, 0.0))
    var head:= SphereMesh.new()
    head.radius = 0.235
    head.height = 0.46
    head.radial_segments = 18
    head.rings = 9
    _add_mesh(_head_pivot, head, skin, Vector3(0.0, 0.2, -0.01), Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
    var hair_cap:= SphereMesh.new()
    hair_cap.radius = 0.248
    hair_cap.height = 0.42
    hair_cap.radial_segments = 18
    hair_cap.rings = 8
    _add_mesh(_head_pivot, hair_cap, hair, Vector3(0.0, 0.27, 0.035), Vector3.ZERO, Vector3(1.02, 0.88, 1.0))
    for i in 4:
        var tuft:= CylinderMesh.new()
        tuft.top_radius = 0.0
        tuft.bottom_radius = 0.075 - i * 0.006
        tuft.height = 0.25 - i * 0.018
        tuft.radial_segments = 7
        var ang:= deg_to_rad(-38.0 + i * 26.0)
        _add_mesh(_head_pivot, tuft, hair, Vector3(sin(ang) * 0.15, 0.43, 0.08 + cos(ang) * 0.05), Vector3(-18.0 + i * 5.0, 0.0, - sin(ang) * 34.0))
    var mask:= SphereMesh.new()
    mask.radius = 0.238
    mask.height = 0.38
    mask.radial_segments = 16
    mask.rings = 8
    _add_mesh(_head_pivot, mask, band, Vector3(0.0, 0.1, -0.035), Vector3.ZERO, Vector3(0.97, 0.62, 0.86))
    var headband:= CylinderMesh.new()
    headband.top_radius = 0.246
    headband.bottom_radius = 0.246
    headband.height = 0.085
    headband.radial_segments = 22
    _add_mesh(_head_pivot, headband, band, Vector3(0.0, 0.285, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.97))
    var plate:= BoxMesh.new()
    plate.size = Vector3(0.18, 0.095, 0.032)
    _add_mesh(_head_pivot, plate, steel, Vector3(0.0, 0.283, -0.232), Vector3(-4.0, 0.0, 0.0))
    var emblem:= CylinderMesh.new()
    emblem.top_radius = 0.032
    emblem.bottom_radius = 0.032
    emblem.height = 0.012
    emblem.radial_segments = 12
    _add_mesh(_head_pivot, emblem, steel_dark, Vector3(0.0, 0.283, -0.252), Vector3(90.0, 0.0, 0.0))
    for sx in[-1.0, 1.0]:
        var eye:= SphereMesh.new()
        eye.radius = 0.028
        eye.height = 0.055
        eye.radial_segments = 8
        eye.rings = 4
        _add_mesh(_head_pivot, eye, hair, Vector3(sx * 0.082, 0.215, -0.218), Vector3.ZERO, Vector3(1.0, 1.25, 0.5), false)
        var glint:= SphereMesh.new()
        glint.radius = 0.009
        glint.height = 0.018
        glint.radial_segments = 6
        glint.rings = 3
        _add_mesh(_head_pivot, glint, cream, Vector3(sx * 0.082 - 0.008, 0.226, -0.233), Vector3.ZERO, Vector3.ONE, false)
    _band_l = _pivot(_head_pivot, Vector3(-0.12, 0.265, 0.225), "BandL")
    _band_r = _pivot(_head_pivot, Vector3(0.12, 0.265, 0.225), "BandR")
    for b in[_band_l, _band_r]:
        var tail:= BoxMesh.new()
        tail.size = Vector3(0.072, 0.3, 0.022)
        _add_mesh(b, tail, band, Vector3(0.0, -0.14, 0.02), Vector3(12.0, 0.0, 0.0))
    var scarf_wrap:= TorusMesh.new()
    scarf_wrap.inner_radius = 0.155
    scarf_wrap.outer_radius = 0.285
    scarf_wrap.rings = 18
    scarf_wrap.ring_segments = 8
    _add_mesh(_body_pivot, scarf_wrap, scarf, Vector3(0.0, 0.68, 0.0), Vector3(90.0, 0.0, 0.0), Vector3(1.0, 1.0, 0.75))
    _scarf_l = _pivot(_body_pivot, Vector3(-0.125, 0.65, 0.21), "ScarfL")
    _scarf_r = _pivot(_body_pivot, Vector3(0.115, 0.65, 0.22), "ScarfR")
    for sc in[_scarf_l, _scarf_r]:
        var tail:= BoxMesh.new()
        tail.size = Vector3(0.135, 0.62, 0.035)
        _add_mesh(sc, tail, scarf, Vector3(0.0, -0.31, 0.0))
        var tip:= BoxMesh.new()
        tip.size = Vector3(0.139, 0.1, 0.038)
        _add_mesh(sc, tip, scarf_dark, Vector3(0.0, -0.6, 0.0))
    _bake_mesh_batches()
func _disc_mesh(radius:float) -> CylinderMesh:
    var m:= CylinderMesh.new()
    m.top_radius = radius
    m.bottom_radius = radius
    m.height = 0.025
    m.radial_segments = 12
    return m
