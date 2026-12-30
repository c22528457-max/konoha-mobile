extends Node3D
var target:Node3D
var terrain:KonohaTerrain
var camera:Camera3D
var yaw_deg:= 0.0
var pitch_deg:= 45.0
var distance:= 15.0
var distance_target:= 15.0
var min_distance:= 5.5
var max_distance:= 28.0
var min_pitch_deg:= -32.0
var max_pitch_deg:= 82.0
var focus_height:= 1.35
var fov:= 48.0
var home_yaw_deg:= 0.0
var home_pitch_deg:= 45.0
var home_distance:= 15.0
var _focus:= Vector3.ZERO
var _focus_initialized:= false
var _cam_distance:= 15.0
var _collision_distance:= 15.0
var _ray_exclude:Array[RID] =[]
const FOCUS_SMOOTH:= 11.0
const DISTANCE_SMOOTH:= 8.0
const COLLISION_MASK:= 2
func setup(p_target:Node3D, p_terrain:KonohaTerrain) -> void:
    target = p_target
    terrain = p_terrain
    if camera == null:
        camera = Camera3D.new()
        camera.name = "FollowCamera"
        camera.fov = fov
        camera.near = 0.09
        camera.far = 230.0
        camera.current = true
        add_child(camera)
    if target is CollisionObject3D:
        var rid:=(target as CollisionObject3D).get_rid()
        if not _ray_exclude.has(rid):
            _ray_exclude.append(rid)
    snap()
func snap() -> void:
    if target == null:
        return
    _focus = target.global_position + Vector3(0.0, focus_height, 0.0)
    _focus_initialized = true
    _cam_distance = distance_target
    _collision_distance = distance_target
    _update_camera(0.0, true)
func _process(delta:float) -> void:
    _update_camera(delta, false)
func _update_camera(delta:float, immediate:bool) -> void:
    if target == null:
        return
    var want_focus:Vector3 = target.global_position + Vector3(0.0, focus_height, 0.0)
    if immediate or not _focus_initialized:
        _focus = want_focus
        _focus_initialized = true
    else:
        var k:= 1.0 - exp(- FOCUS_SMOOTH * delta)
        _focus = _focus.lerp(want_focus, k)
    distance = clampf(distance, min_distance, max_distance)
    distance_target = clampf(distance_target, min_distance, max_distance)
    if immediate:
        _cam_distance = distance_target
    else:
        var kd:= 1.0 - exp(- DISTANCE_SMOOTH * delta)
        _cam_distance = lerpf(_cam_distance, distance_target, kd)
    var yr:= deg_to_rad(yaw_deg)
    pitch_deg = clampf(pitch_deg, min_pitch_deg, max_pitch_deg)
    var pr:= deg_to_rad(pitch_deg)
    var pos_pitch:= pr
    var look_lift:= 0.0
    if pr < 0.0:
        pos_pitch = deg_to_rad(-2.0)
        look_lift = - sin(pr) * _cam_distance * 0.85
    var horiz:= cos(pos_pitch) * _cam_distance
    var vert:= sin(pos_pitch) * _cam_distance
    var offset:= Vector3(sin(yr) * horiz, vert, cos(yr) * horiz)
    var desired:= _focus + offset
    var allowed:= _cam_distance
    var space:= get_world_3d().direct_space_state if is_inside_tree() else null
    if space != null:
        var q:= PhysicsRayQueryParameters3D.create(_focus, desired, COLLISION_MASK)
        q.exclude = _ray_exclude
        q.collide_with_bodies = true
        q.collide_with_areas = false
        var hit:= space.intersect_ray(q)
        if not hit.is_empty():
            var hit_pos:Vector3 = hit["position"]
            var d_hit:= _focus.distance_to(hit_pos) - 0.42
            allowed = minf(allowed, maxf(2.0, d_hit))
    var cam_pos:= _focus + offset.normalized() * allowed
    if terrain != null and terrain.loaded:
        var floor_h:= terrain.height_at_godot(cam_pos.x, cam_pos.z) + 0.75
        if cam_pos.y < floor_h:
            cam_pos.y = floor_h
        allowed = _focus.distance_to(cam_pos)
    _collision_distance = allowed
    if camera == null:
        camera = Camera3D.new()
        camera.name = "FollowCamera"
        camera.current = true
        add_child(camera)
    camera.position = cam_pos
    camera.look_at(_focus + Vector3(0.0, 0.15 + look_lift, 0.0), Vector3.UP)
    camera.fov = fov
func set_yaw_degrees(deg:float) -> void:
    yaw_deg = wrapf(deg, -180.0, 180.0)
func add_yaw(deg:float) -> void:
    yaw_deg = wrapf(yaw_deg + deg, -180.0, 180.0)
func set_distance(d:float) -> void:
    distance_target = clampf(d, min_distance, max_distance)
func zoom_by(factor:float) -> void:
    distance_target = clampf(distance_target * factor, min_distance, max_distance)
func set_pitch_degrees(deg:float) -> void:
    pitch_deg = clampf(deg, min_pitch_deg, max_pitch_deg)
func add_pitch(deg:float) -> void:
    pitch_deg = clampf(pitch_deg + deg, min_pitch_deg, max_pitch_deg)
func set_distance_limits(p_min:float, p_max:float) -> void:
    min_distance = maxf(0.5, p_min)
    max_distance = maxf(min_distance + 0.5, p_max)
    distance = clampf(distance, min_distance, max_distance)
    distance_target = clampf(distance_target, min_distance, max_distance)
func set_home_view(yaw:float, pitch:float, dist:float) -> void:
    home_yaw_deg = yaw
    home_pitch_deg = clampf(pitch, min_pitch_deg, max_pitch_deg)
    home_distance = clampf(dist, min_distance, max_distance)
func reset_view() -> void:
    yaw_deg = wrapf(home_yaw_deg, -180.0, 180.0)
    pitch_deg = home_pitch_deg
    distance_target = home_distance
func get_forward_ground() -> Vector3:
    var yr:= deg_to_rad(yaw_deg)
    return Vector3(- sin(yr), 0.0, - cos(yr)).normalized()
func get_right_ground() -> Vector3:
    var yr:= deg_to_rad(yaw_deg)
    return Vector3(cos(yr), 0.0, - sin(yr)).normalized()
func get_camera() -> Camera3D:
    return camera
func get_focus_point() -> Vector3:
    return _focus
func get_current_distance() -> float:
    return _collision_distance
