extends CharacterBody3D
const WALK_SPEED:= 5.6
const SPRINT_SPEED:= 8.6
const ACCEL:= 34.0
const DECEL:= 42.0
const GRAVITY:= 24.0
const JUMP_VELOCITY:= 7.4
const COYOTE_TIME:= 0.12
const JUMP_BUFFER_TIME:= 0.14
const MAX_TERRAIN_SLOPE:= 1.05
const MAX_SNAP_DOWN:= 0.55
const CHARACTER_SCENE:= "res://assets/characters/paper_ninja.glb"
const LOOP_ANIMS:=["Idle", "Walk", "Sprint", "Fall"]
signal jumped
signal footstep(surface:String)
var terrain = null
var move_world:= Vector3.ZERO
var sprint_requested:= false
var move_locked:= false
var _model:Node3D
var _torso:Node3D
var _head:Node3D
var _leg_l:Node3D
var _leg_r:Node3D
var _arm_l:Node3D
var _arm_r:Node3D
var _scarf:Node3D
var _phase:= 0.0
var _yaw_target:= 0.0
var _display_speed:= 0.0
var _materials:={}
var _jump_buffer:= 0.0
var _coyote:= 0.0
var _last_jump_frame:= -1
var grounded_on_terrain:= false
var _anim_player:AnimationPlayer
var _anim_names:Dictionary ={}
var _using_gltf_rig:= false
var _jump_anim_timer:= 0.0
var _land_anim_timer:= 0.0
var _was_grounded_anim:= true
var _air_anim_time:= 0.0
var _step_accum:= 0.0
var _air_phys_time:= 0.0
var last_surface:= "stone"
func _ready() -> void:
    name = "Player"
    collision_layer = 1
    collision_mask = 6
    motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
    floor_snap_length = 0.22
    floor_max_angle = deg_to_rad(48.0)
    floor_constant_speed = true
    up_direction = Vector3.UP
    var shape:= CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.7
    var cs:= CollisionShape3D.new()
    cs.shape = shape
    cs.position = Vector3(0.0, 0.86, 0.0)
    add_child(cs)
    _build_visual()
func _mat(color:Color) -> StandardMaterial3D:
    if _materials.has(color):
        return _materials[color]
    var m:= StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.95
    m.metallic = 0.0
    m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
    _materials[color] = m
    return m
func _add_mesh(parent:Node3D, mesh:Mesh, color:Color, pos:Vector3, rot_deg:= Vector3.ZERO) -> MeshInstance3D:
    var mi:= MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = _mat(color)
    mi.position = pos
    mi.rotation_degrees = rot_deg
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(mi)
    return mi
func _build_visual() -> void:
    if _try_build_gltf_visual():
        return
    _build_procedural_visual()
func _try_build_gltf_visual() -> bool:
    if not ResourceLoader.exists(CHARACTER_SCENE):
        return false
    var packed = load(CHARACTER_SCENE)
    if packed == null or not(packed is PackedScene):
        return false
    var visual:Node3D = packed.instantiate()
    _model = Node3D.new()
    _model.name = "PaperNinja"
    _model.scale = Vector3(0.99, 0.99, 0.99)
    add_child(_model)
    _model.add_child(visual)
    _anim_player = visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
    if _anim_player == null:
        _model.queue_free()
        _model = null
        _anim_player = null
        return false
    for raw_name in _anim_player.get_animation_list():
        var s:= str(raw_name)
        var short:= s.get_slice("/", s.get_slice_count("/") - 1)
        _anim_names[short] = s
        var anim:Animation = _anim_player.get_animation(raw_name)
        if anim != null:
            anim.loop_mode = Animation.LOOP_LINEAR if short in LOOP_ANIMS else Animation.LOOP_NONE
    var stack:Array[Node] =[visual]
    while not stack.is_empty():
        var n:Node = stack.pop_back()
        for ch in n.get_children():
            stack.append(ch)
        if n is MeshInstance3D:
            (n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            (n as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    _using_gltf_rig = true
    _play_animation("Idle", 0.0, true)
    return true
func _build_procedural_visual() -> void:
    _model = Node3D.new()
    _model.name = "PaperNinja"
    _model.scale = Vector3(0.92, 0.92, 0.92)
    add_child(_model)
    var orange:= Color("#f27a2d")
    var orange_dark:= Color("#d65f1f")
    var navy:= Color("#27364f")
    var skin:= Color("#efc49c")
    var hair:= Color("#2a211d")
    var blue:= Color("#3166c9")
    var steel:= Color("#d7dbe0")
    _leg_l = Node3D.new()
    _leg_l.position = Vector3(-0.13, 0.62, 0.0)
    _model.add_child(_leg_l)
    _add_mesh(_leg_l, _capsule(0.095, 0.52), navy, Vector3(0.0, -0.26, 0.0))
    _add_mesh(_leg_l, _capsule(0.105, 0.18), orange_dark, Vector3(0.0, -0.5, -0.015))
    _leg_r = Node3D.new()
    _leg_r.position = Vector3(0.13, 0.62, 0.0)
    _model.add_child(_leg_r)
    _add_mesh(_leg_r, _capsule(0.095, 0.52), navy, Vector3(0.0, -0.26, 0.0))
    _add_mesh(_leg_r, _capsule(0.105, 0.18), orange_dark, Vector3(0.0, -0.5, -0.015))
    _torso = Node3D.new()
    _torso.position = Vector3(0.0, 0.62, 0.0)
    _model.add_child(_torso)
    _add_mesh(_torso, _capsule(0.265, 0.82), orange, Vector3(0.0, 0.41, 0.0))
    var zipper:= BoxMesh.new()
    zipper.size = Vector3(0.035, 0.48, 0.02)
    _add_mesh(_torso, zipper, navy, Vector3(0.0, 0.42, -0.255))
    var collar:= CylinderMesh.new()
    collar.top_radius = 0.19
    collar.bottom_radius = 0.24
    collar.height = 0.12
    collar.radial_segments = 12
    _add_mesh(_torso, collar, orange_dark, Vector3(0.0, 0.78, 0.0))
    _arm_l = Node3D.new()
    _arm_l.position = Vector3(-0.31, 0.72, 0.0)
    _torso.add_child(_arm_l)
    _add_mesh(_arm_l, _capsule(0.075, 0.5), orange, Vector3(0.0, -0.23, 0.0), Vector3(0, 0, -6))
    _add_mesh(_arm_l, _capsule(0.082, 0.16), skin, Vector3(0.0, -0.46, 0.0))
    _arm_r = Node3D.new()
    _arm_r.position = Vector3(0.31, 0.72, 0.0)
    _torso.add_child(_arm_r)
    _add_mesh(_arm_r, _capsule(0.075, 0.5), orange, Vector3(0.0, -0.23, 0.0), Vector3(0, 0, 6))
    _add_mesh(_arm_r, _capsule(0.082, 0.16), skin, Vector3(0.0, -0.46, 0.0))
    _head = Node3D.new()
    _head.position = Vector3(0.0, 0.88, 0.0)
    _torso.add_child(_head)
    _add_mesh(_head, _sphere(0.225), skin, Vector3(0.0, 0.18, 0.0))
    _add_mesh(_head, _sphere(0.228, 16, 8), hair, Vector3(0.0, 0.345, 0.06))
    var back_hair:= _sphere(0.18, 12, 6)
    _add_mesh(_head, back_hair, hair, Vector3(0.0, 0.25, 0.13))
    var eye:= _sphere(0.028, 8, 4)
    _add_mesh(_head, eye, navy, Vector3(-0.082, 0.19, -0.213))
    _add_mesh(_head, eye, navy, Vector3(0.082, 0.19, -0.213))
    var band:= TorusMesh.new()
    band.inner_radius = 0.205
    band.outer_radius = 0.275
    band.rings = 20
    band.ring_segments = 8
    _add_mesh(_head, band, blue, Vector3(0.0, 0.245, 0.0))
    var plate:= BoxMesh.new()
    plate.size = Vector3(0.19, 0.095, 0.035)
    _add_mesh(_head, plate, steel, Vector3(0.0, 0.245, -0.238))
    var mark:= BoxMesh.new()
    mark.size = Vector3(0.045, 0.03, 0.01)
    _add_mesh(_head, mark, navy, Vector3(0.0, 0.245, -0.26))
    _scarf = Node3D.new()
    _scarf.position = Vector3(0.0, 1.06, 0.16)
    _torso.add_child(_scarf)
    for i in 2:
        var tail:= BoxMesh.new()
        tail.size = Vector3(0.11, 0.36 - 0.08 * i, 0.06)
        _add_mesh(_scarf, tail, orange_dark if i == 0 else orange, Vector3(0.1 *(1 if i == 0 else -1), -0.15 - 0.05 * i, 0.02 + 0.025 * i), Vector3(24 - 10 * i, 0, 9 if i == 0 else -10))
func _capsule(radius:float, height:float) -> CapsuleMesh:
    var m:= CapsuleMesh.new()
    m.radius = radius
    m.height = height
    m.radial_segments = 10
    m.rings = 4
    return m
func _sphere(radius:float, segs:= 12, rings:= 6) -> SphereMesh:
    var m:= SphereMesh.new()
    m.radius = radius
    m.height = radius * 2.0
    m.radial_segments = segs
    m.rings = rings
    return m
func set_move_input(world_dir:Vector3, sprinting:bool) -> void:
    move_world = Vector3(world_dir.x, 0.0, world_dir.z)
    if move_world.length() > 1.0:
        move_world = move_world.normalized()
    sprint_requested = sprinting
func face_yaw(yaw_rad:float) -> void:
    if _model:
        _model.rotation.y = yaw_rad
func request_jump() -> void:
    _jump_buffer = JUMP_BUFFER_TIME
func _physics_process(delta:float) -> void:
    var dir:= Vector3.ZERO if move_locked else move_world
    var wants_move:= dir.length() > 0.05
    var max_speed:= SPRINT_SPEED if sprint_requested else WALK_SPEED
    var target_v:= dir * max_speed
    var has_terrain:bool = terrain != null and terrain.loaded
    var prev_pos:= global_position
    var terrain_before:float = terrain.height_at_godot(prev_pos.x, prev_pos.z) if has_terrain else prev_pos.y
    var gap_before:= prev_pos.y - terrain_before
    var on_terrain_before:= has_terrain and gap_before <= 0.12 and velocity.y <= 0.2
    var was_on_floor:= is_on_floor()
    var grounded_before:= was_on_floor or on_terrain_before
    grounded_on_terrain = on_terrain_before
    if grounded_before:
        _coyote = COYOTE_TIME
    else:
        _coyote = maxf(0.0, _coyote - delta)
    _jump_buffer = maxf(0.0, _jump_buffer - delta)
    if on_terrain_before and wants_move and has_terrain:
        var grad:Vector2 = terrain.gradient_at_godot(prev_pos.x, prev_pos.z)
        var glen:= grad.length()
        if glen > MAX_TERRAIN_SLOPE:
            var normal:= grad / glen
            var d2:= Vector2(dir.x, dir.z)
            var uphill:= d2.dot(normal)
            if uphill > 0.02:
                d2 -= normal * uphill
                target_v = Vector3(d2.x, 0.0, d2.y) * max_speed
    var rate:= ACCEL if wants_move else DECEL
    var horiz:= Vector3(velocity.x, 0.0, velocity.z).move_toward(target_v, rate * delta)
    var did_jump:= false
    if _jump_buffer > 0.0 and _coyote > 0.0 and velocity.y <= 0.2:
        velocity.y = JUMP_VELOCITY
        _jump_buffer = 0.0
        _coyote = 0.0
        did_jump = true
        _last_jump_frame = Engine.get_physics_frames()
        _jump_anim_timer = 0.24
        _land_anim_timer = 0.0
        grounded_on_terrain = false
        jumped.emit()
    elif did_jump == false:
        if grounded_before:
            velocity.y = 0.0
        else:
            velocity.y = maxf(velocity.y - GRAVITY * delta, -40.0)
    velocity.x = horiz.x
    velocity.z = horiz.z
    move_and_slide()
    if has_terrain and velocity.y <= 0.25:
        var after:= global_position
        var terrain_after:float = terrain.height_at_godot(after.x, after.z)
        if terrain_after > prev_pos.y + 0.3:
            global_position.x = prev_pos.x
            global_position.z = prev_pos.z
            velocity.x = 0.0
            velocity.z = 0.0
            terrain_after = terrain_before
            after = global_position
        var gap_after:= after.y - terrain_after
        if gap_after < 0.0:
            if on_terrain_before and not did_jump:
                var horizontal_step:= Vector2(after.x - prev_pos.x, after.z - prev_pos.z).length()
                var allowed_rise:= MAX_SNAP_DOWN * 0.35 + horizontal_step * MAX_TERRAIN_SLOPE
                if terrain_after - terrain_before > allowed_rise:
                    global_position.x = prev_pos.x
                    global_position.z = prev_pos.z
                    velocity.x = 0.0
                    velocity.z = 0.0
                else:
                    global_position.y = terrain_after
                    velocity.y = 0.0
            else:
                global_position.y = terrain_after
                velocity.y = 0.0
        elif on_terrain_before and not did_jump and gap_after <= MAX_SNAP_DOWN:
            global_position.y = terrain_after
            velocity.y = 0.0
    if wants_move:
        _yaw_target = atan2(- dir.x, - dir.z)
    _display_speed = Vector2(velocity.x, velocity.z).length()
    _update_footsteps(delta, prev_pos, grounded_before, did_jump, has_terrain)
    _animate(delta)
func _update_footsteps(delta:float, prev_pos:Vector3, grounded_before:bool, did_jump:bool, has_terrain:bool) -> void:
    var grounded_after:= is_on_floor()
    if has_terrain and global_position.y - terrain.height_at_godot(global_position.x, global_position.z) <= 0.1 and velocity.y <= 0.25:
        grounded_after = true
    var moved:= Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z).length()
    if grounded_after:
        if not grounded_before and not did_jump and _air_phys_time > 0.16 and moved < 2.0:
            _emit_footstep()
            _step_accum = 0.0
        elif grounded_before and not did_jump and moved > 0.001:
            _step_accum += moved
            var stride:= 1.55 + 0.095 * _display_speed
            if _step_accum >= stride:
                _step_accum = 0.0
                _emit_footstep()
        elif _display_speed < 0.4:
            _step_accum = 0.0
        _air_phys_time = 0.0
    else:
        _air_phys_time += delta
func _emit_footstep() -> void:
    var surface:= "stone"
    if terrain != null and terrain.loaded:
        surface = terrain.surface_at_godot(global_position.x, global_position.z)
    last_surface = surface
    footstep.emit(surface)
func _play_animation(short_name:String, blend:= 0.08, restart:= false) -> void:
    if _anim_player == null or not _anim_names.has(short_name):
        return
    var full:String = str(_anim_names[short_name])
    if not restart and _anim_player.current_animation == full and _anim_player.is_playing():
        return
    _anim_player.play(full, blend, 1.0)
func _update_rig_animation(delta:float) -> void:
    _jump_anim_timer = maxf(0.0, _jump_anim_timer - delta)
    _land_anim_timer = maxf(0.0, _land_anim_timer - delta)
    var grounded:= is_on_floor() or grounded_on_terrain
    if grounded:
        if not _was_grounded_anim and _air_anim_time > 0.14:
            _land_anim_timer = 0.3
        _air_anim_time = 0.0
    else:
        _air_anim_time += delta
    _was_grounded_anim = grounded
    if _land_anim_timer > 0.0:
        _play_animation("Land", 0.05)
    elif not grounded:
        if _jump_anim_timer > 0.0:
            _play_animation("Jump", 0.05)
        else:
            _play_animation("Fall", 0.08)
    elif _display_speed > 0.25:
        _play_animation("Sprint" if _display_speed > 7.0 else "Walk", 0.1)
    else:
        _play_animation("Idle", 0.12)
func _animate(delta:float) -> void:
    if _model == null:
        return
    var amount:= clampf(_display_speed / SPRINT_SPEED, 0.0, 1.0)
    if _display_speed > 0.15:
        _phase += delta *(7.5 + _display_speed * 1.15)
    _model.rotation.y = lerp_angle(_model.rotation.y, _yaw_target, 1.0 - exp(-14.0 * delta))
    if _using_gltf_rig:
        _update_rig_animation(delta)
        return
    var swing:= sin(_phase) *(0.25 + 0.55 * amount)
    _leg_l.rotation.x = swing
    _leg_r.rotation.x = - swing
    _arm_l.rotation.x = - swing * 0.9
    _arm_r.rotation.x = swing * 0.9
    _torso.position.y = 0.62 + absf(sin(_phase)) * 0.035 * amount
    _torso.rotation.x = -0.07 * amount
    _scarf.rotation.x = 0.12 + sin(_phase * 0.7) * 0.12 * amount
    if _display_speed <= 0.15:
        _leg_l.rotation.x = lerpf(_leg_l.rotation.x, 0.0, 1.0 - exp(-10.0 * delta))
        _leg_r.rotation.x = lerpf(_leg_r.rotation.x, 0.0, 1.0 - exp(-10.0 * delta))
        _arm_l.rotation.x = lerpf(_arm_l.rotation.x, 0.0, 1.0 - exp(-10.0 * delta))
        _arm_r.rotation.x = lerpf(_arm_r.rotation.x, 0.0, 1.0 - exp(-10.0 * delta))
