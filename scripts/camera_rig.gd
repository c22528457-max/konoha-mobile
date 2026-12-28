extends Node3D
var target:Node3D
var cam:Camera3D
var yaw:= 0.0
var distance:= 15.0
var min_distance:= 5.5
var max_distance:= 18.0
var focus_height:= 1.25
var collision_mask:= 2
var _focus_ready:= false
var _focus_pos:= Vector3.ZERO
var _current_len:= 0.0
func _ready() -> void:
    cam = Camera3D.new()
    cam.name = "Camera"
    cam.current = true
    cam.fov = 48.0
    cam.near = 0.08
    cam.far = 170.0
    add_child(cam )
func snap() -> void:
    _focus_ready = false
    _current_len = 0.0
func set_yaw_degrees(deg:float ) -> void:
    yaw = deg_to_rad(deg )
func add_yaw(delta:float ) -> void:
    yaw += delta
func set_distance(d:float ) -> void:
    distance = clampf(d, min_distance, max_distance )
func zoom_by(factor:float ) -> void:
    distance = clampf(distance * factor, min_distance, max_distance )
func reset_view() -> void:
    yaw = 0.0
    distance = 15.0
func get_forward_ground() -> Vector3:
    return Vector3(- sin(yaw ), 0.0, - cos(yaw ) )
func get_right_ground() -> Vector3:
    return Vector3(cos(yaw ), 0.0, - sin(yaw ) )
func _process(delta:float ) -> void:
    if target == null or cam == null:
        return
    var focus:= target.global_position + Vector3(0.0, focus_height, 0.0 )
    if not _focus_ready:
        _focus_pos = focus
        _focus_ready = true
    else:
        _focus_pos = _focus_pos.lerp(focus, 1.0 - exp(-12.0 * delta ) )
    var desired_len:= distance * sqrt(2.0 )
    var dir:= Vector3(sin(yaw ), 1.0, cos(yaw ) ).normalized()
    var from:= _focus_pos
    var to:= from + dir * desired_len
    var allowed:= desired_len
    var space:= get_world_3d().direct_space_state
    if space != null:
        var q:= PhysicsRayQueryParameters3D.create(from, to, collision_mask )
        q.collide_with_areas = false
        q.collide_with_bodies = true
        q.hit_from_inside = false
        var hit:= space.intersect_ray(q )
        if not hit.is_empty():
            var hit_dist:= from.distance_to(hit.position )
            allowed = clampf(hit_dist - 0.45, 0.8, desired_len )
    if _current_len <= 0.0:
        _current_len = allowed
    else:
        var speed:= 16.0 if allowed < _current_len else 5.0
        _current_len = lerpf(_current_len, allowed, 1.0 - exp(- speed * delta ) )
    cam.global_position = from + dir * _current_len
    cam.look_at(from + Vector3(0.0, 0.15, 0.0 ), Vector3.UP )
