extends Node3D
const GRID_CELL:= 24.0
const ACTIVE_RADIUS:= 56.0
const MAX_ACTIVE_SHAPES:= 352
const REBUILD_MOVE_DISTANCE:= 2.0
const REBUILD_INTERVAL:= 0.35
const TRUNK_RADIUS_MIN:= 0.14
const TRUNK_RADIUS_MAX:= 1.6
const TRUNK_RADIUS_PER_SCALE:= 0.24
const TRUNK_HEIGHT:= 3.4
const TRUNK_BOTTOM_SINK:= 0.5
const GROUND_MIN_OFFSET:= -2.5
const GROUND_MAX_OFFSET:= 3.0
const VISUAL_TRUNK_LOCAL_RADIUS:=[
    0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1,
    0.586, 0.484, 0.474, 0.474, 0.53, 0.431, 0.46, 0.481, 0.57, 0.492, 0.668, 0.513,
    0.191, 0.182, 0.193, 0.192, 0.192, 0.198, 0.19, 0.189, 0.194, 0.191, 0.185, 0.19, 0.179, 0.197, 0.178,
    0.397, 0.371, 0.352, 0.386, 0.435, 0.369, 0.423, 0.335, 0.33, 0.397, 0.37, 0.4,
    0.397, 0.371, 0.352, 0.386, 0.435, 0.369, 0.423, 0.335, 0.33, 0.397, 0.37, 0.4,
]
static func visual_trunk_radius(tid:int, horizontal_scale:float) -> float:
    var local:= 0.19
    if tid >= 0 and tid < VISUAL_TRUNK_LOCAL_RADIUS.size():
        local = float(VISUAL_TRUNK_LOCAL_RADIUS[tid])
    return clampf(local * horizontal_scale, TRUNK_RADIUS_MIN, TRUNK_RADIUS_MAX)
var player:Node3D
var terrain:KonohaTerrain
var active_radius:= ACTIVE_RADIUS
var max_shapes:= MAX_ACTIVE_SHAPES
var _body:StaticBody3D
var _shapes:Array[CollisionShape3D] =[]
var _shape_resources:Array[CylinderShape3D] =[]
var _origins:= PackedVector3Array()
var _radii:= PackedFloat32Array()
var _grid:Dictionary ={}
var _setup_done:= false
var _active_count:= 0
var _active_indices:= PackedInt32Array()
var _total_trees:= 0
var _eligible_trees:= 0
var _rebuilds:= 0
var _last_rebuild_usec:= 0
var _last_pos:= Vector3(99999.0, 0.0, 99999.0)
var _timer:= 0.0
func _ready() -> void:
    name = "TreeCollision"
    set_process(true)
func setup(trees:Node, p_player:Node3D, p_terrain:KonohaTerrain) -> bool:
    if trees == null or not trees.has_method("get_tree_count"):
        return false
    var n:int = trees.get_tree_count()
    if n <= 0:
        return false
    var origins:= PackedVector3Array()
    var scales:= PackedFloat32Array()
    var tids:= PackedInt32Array()
    origins.resize(n)
    scales.resize(n)
    tids.resize(n)
    for i in n:
        origins[i] = trees.get_tree_origin(i)
        scales[i] = trees.get_tree_horizontal_scale(i)
        tids[i] = int(trees.get_tree_id(i)) if trees.has_method("get_tree_id") else -1
    return setup_arrays(origins, scales, p_player, p_terrain, tids)
func setup_arrays(origins:PackedVector3Array, horizontal_scales:PackedFloat32Array, p_player:Node3D, p_terrain:KonohaTerrain, tree_ids:PackedInt32Array = PackedInt32Array()) -> bool:
    player = p_player
    terrain = p_terrain
    _ensure_body()
    _origins = origins
    _total_trees = origins.size()
    _radii.resize(_total_trees)
    _grid.clear()
    _eligible_trees = 0
    _setup_done = false
    _active_count = 0
    _active_indices = PackedInt32Array()
    for i in _total_trees:
        var s:float = horizontal_scales[i] if i < horizontal_scales.size() else 1.0
        if tree_ids.size() == _total_trees:
            _radii[i] = visual_trunk_radius(tree_ids[i], s)
        else:
            _radii[i] = clampf(TRUNK_RADIUS_PER_SCALE * s, TRUNK_RADIUS_MIN, TRUNK_RADIUS_MAX)
        var o:Vector3 = _origins[i]
        if terrain != null and terrain.loaded:
            var dy:float = o.y - terrain.height_at_godot(o.x, o.z)
            if dy < GROUND_MIN_OFFSET or dy > GROUND_MAX_OFFSET:
                continue
        _eligible_trees += 1
        var cell:= Vector2i(int(floor(o.x / GRID_CELL)), int(floor(o.z / GRID_CELL)))
        var bucket:PackedInt32Array = _grid.get(cell, PackedInt32Array())
        bucket.append(i)
        _grid[cell] = bucket
    _setup_done = _total_trees > 0
    _disable_all_shapes()
    _last_pos = Vector3(99999.0, 0.0, 99999.0)
    _timer = 0.0
    if _setup_done and player != null:
        refresh(true)
    return _setup_done
func _ensure_body() -> void:
    if _body != null and is_instance_valid(_body):
        return
    _body = StaticBody3D.new()
    _body.name = "TreeColliders"
    _body.collision_layer = 2
    _body.collision_mask = 0
    add_child(_body)
func _process(delta:float) -> void:
    if not _setup_done or player == null:
        return
    _timer -= delta
    var p:= player.global_position
    var moved:= Vector2(p.x - _last_pos.x, p.z - _last_pos.z).length()
    if _timer > 0.0 and moved < REBUILD_MOVE_DISTANCE:
        return
    _timer = REBUILD_INTERVAL
    refresh(false)
func refresh(force:bool = false) -> int:
    if not _setup_done or player == null:
        return _active_count
    var p:= player.global_position
    if not force and p.distance_squared_to(_last_pos) < 0.0001:
        return _active_count
    var t0:= Time.get_ticks_usec()
    var r2:= active_radius * active_radius
    var cell_r:= int(ceil(active_radius / GRID_CELL))
    var cx:= int(floor(p.x / GRID_CELL))
    var cz:= int(floor(p.z / GRID_CELL))
    var cands:Array =[]
    for dz in range(- cell_r, cell_r + 1):
        for dx in range(- cell_r, cell_r + 1):
            var bucket:PackedInt32Array = _grid.get(Vector2i(cx + dx, cz + dz), PackedInt32Array())
            for i in bucket:
                var o:= _origins[i]
                var ddx:= o.x - p.x
                var ddz:= o.z - p.z
                var d2:= ddx * ddx + ddz * ddz
                if d2 <= r2:
                    cands.append({"d2":d2, "i":i})
    cands.sort_custom(func(a, b):
        if a["d2"] == b["d2"]:
            return int(a["i"]) < int(b["i"])
        return float(a["d2"]) < float(b["d2"]))
    var count:= mini(cands.size(), max_shapes)
    var idxs:= PackedInt32Array()
    for k in count:
        var i:int = int(cands[k]["i"])
        _place_shape(k, _origins[i], _radii[i])
        idxs.append(i)
    for k in range(count, _shapes.size()):
        _shapes[k].disabled = true
    _active_indices = idxs
    _active_count = count
    _last_pos = p
    _rebuilds += 1
    _last_rebuild_usec = Time.get_ticks_usec() - t0
    return _active_count
func _place_shape(k:int, origin:Vector3, radius:float) -> void:
    if k >= _shapes.size():
        var shape:= CylinderShape3D.new()
        shape.radius = radius
        shape.height = TRUNK_HEIGHT
        var cs:= CollisionShape3D.new()
        cs.name = "Trunk_%d" % k
        cs.shape = shape
        cs.disabled = true
        _body.add_child(cs)
        _shapes.append(cs)
        _shape_resources.append(shape)
    var s:= _shapes[k]
    var cshape:= _shape_resources[k]
    cshape.radius = radius
    cshape.height = TRUNK_HEIGHT
    s.position = Vector3(origin.x, origin.y - TRUNK_BOTTOM_SINK + TRUNK_HEIGHT * 0.5, origin.z)
    s.disabled = false
func _disable_all_shapes() -> void:
    for s in _shapes:
        s.disabled = true
func set_active_radius(r:float) -> void:
    active_radius = maxf(8.0, r)
    refresh(true)
func get_total_trees() -> int:
    return _total_trees
func get_eligible_trees() -> int:
    return _eligible_trees
func get_active_count() -> int:
    return _active_count
func get_pool_size() -> int:
    return _shapes.size()
func get_max_shapes() -> int:
    return max_shapes
func get_active_tree_indices() -> PackedInt32Array:
    return _active_indices
func get_tree_origin(i:int) -> Vector3:
    return _origins[i]
func get_tree_radius(i:int) -> float:
    return _radii[i]
func get_body() -> StaticBody3D:
    return _body
func get_rebuilds() -> int:
    return _rebuilds
func get_active_radius() -> float:
    return active_radius
func get_stats() -> Dictionary:
    return{
        "total_trees":_total_trees,
        "eligible_trees":_eligible_trees,
        "active_colliders":_active_count,
        "pool_size":_shapes.size(),
        "pool_capacity":max_shapes,
        "active_radius":active_radius,
        "rebuilds":_rebuilds,
        "last_rebuild_usec":_last_rebuild_usec,
        "bodies":1 if _body != null and is_instance_valid(_body) else 0,
        "layer":_body.collision_layer if _body != null and is_instance_valid(_body) else 0,
    }
func get_debug_line() -> String:
    return "tree colliders:active=%d / ground_trunks=%d / total=%d(1 body, radius=%.0fm, pool=%d/%d, last rebuild %.2f ms)" %[
        _active_count, _eligible_trees, _total_trees, active_radius, _shapes.size(), max_shapes, float(_last_rebuild_usec) / 1000.0
    ]
