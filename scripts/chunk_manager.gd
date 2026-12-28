extends Node3D
var cell_size:= 48.0
var visible_radius:= 2
var load_radius:= 2
var max_parallel_requests:= 4
var manifest:Dictionary ={}
var chunks:Dictionary ={}
var colliders:Dictionary ={}
var paper_material:Material
var follow_target:Node3D
var lod_policy:= 1
const LOD_DIST_LOW:= 62.0
const LOD_DIST_BALANCED:= 80.0
const BASE_VISIBLE_RADIUS:= 1
const MAX_VISIBLE_RADIUS:= 2
const RENDER_BUDGET_GROWTH:= 4.0 / 3.0
const HOUSE_LOCAL_OBJECT_THRESHOLD:= 10
const HOUSE_PRIORITY_PER_OBJECT:= 0.04
var world_root:Node3D
var collider_root:Node3D
var base_node:Node3D
var base_tris:= 0
var resource_cache:Dictionary ={}
var active_nodes:Dictionary ={}
var active_lod:Dictionary ={}
var collider_bodies:Dictionary ={}
var tree_bodies:Dictionary ={}
var base_collider:StaticBody3D
var active_tree_shapes:= 0
var pending:Dictionary ={}
var failed:Dictionary ={}
var _timer:= 0.0
var _last_center:= Vector2i(99999, 99999)
var _visible_cells:Dictionary ={}
var _render_budget:= 0
var loose_cleanup:Dictionary ={}
var _cleanup_cache:Dictionary ={}
var _cleanup_failed:Dictionary ={}
var total_requests_started:= 0
var total_chunks_instantiated:= 0
func _ready() -> void:
    name = "ChunkManager"
    world_root = Node3D.new()
    world_root.name = "Chunks"
    add_child(world_root)
    collider_root = Node3D.new()
    collider_root.name = "ChunkColliders"
    add_child(collider_root)
    set_process(true)
func setup(p_manifest:Dictionary, p_colliders, mat:Material) -> void:
    manifest = p_manifest
    colliders = _normalize_colliders(p_colliders)
    paper_material = mat
    cell_size = float(manifest.get("cell_size", 48.0))
    _load_loose_cleanup()
    chunks.clear()
    for c in manifest.get("chunks", []):
        var cell:= Vector2i(int(c.cx), int(c.cy))
        chunks[cell] = c
func _normalize_colliders(src) -> Dictionary:
    if src is Resource:
        var out:={"cells":{}, "base":{"walls":src.get("base_walls") if src.get("base_walls") != null else PackedFloat32Array() }, "stats":src.get("stats") if src.get("stats") != null else{} }
        var cw:Dictionary = src.get("cell_walls") if src.get("cell_walls") != null else{}
        var ct:Dictionary = src.get("cell_trees") if src.get("cell_trees") != null else{}
        for key in cw.keys():
            var flat:PackedFloat32Array = ct.get(key, PackedFloat32Array())
            var trees:Array =[]
            var n:int = int(flat.size() / 5)
            for i in range(n):
                trees.append([flat[i * 5], flat[i * 5 + 1], flat[i * 5 + 2], flat[i * 5 + 3], flat[i * 5 + 4]])
            out["cells"][key] ={"walls":cw[key], "trees":trees }
        return out
    if src is Dictionary:
        var d:Dictionary = src
        var cells_in:Dictionary = d.get("cells", {})
        for key in cells_in.keys():
            var c = cells_in[key]
            if c is Dictionary:
                var w = c.get("walls", [])
                if not(w is PackedFloat32Array):
                    c["walls"] = PackedFloat32Array(w)
        var base_in:Dictionary = d.get("base", {})
        if not(base_in.get("walls", PackedFloat32Array()) is PackedFloat32Array):
            base_in["walls"] = PackedFloat32Array(base_in.get("walls", []))
        return d
    return{"cells":{}, "base":{"walls":PackedFloat32Array() } }
func load_base_sync() -> bool:
    if manifest.get("base") == null:
        return false
    var path:= "res://assets/" + str(manifest.base.file)
    if not ResourceLoader.exists(path):
        push_error("ChunkManager:base 资源不存在 " + path)
        return false
    var scene = load(path)
    if scene == null or not(scene is PackedScene):
        push_error("ChunkManager:无法读取 base " + path)
        return false
    base_node = scene.instantiate()
    base_node.name = "BaseAlwaysLoaded"
    world_root.add_child(base_node)
    _apply_material(base_node)
    base_tris = int(manifest.base.get("tris", 0))
    _add_base_colliders()
    return true
func cell_for_position(pos:Vector3) -> Vector2i:
    return Vector2i(floori(pos.x / cell_size), floori(- pos.z / cell_size))
func _path_for(cell:Vector2i, lod:int) -> String:
    if not chunks.has(cell):
        return ""
    var c:Dictionary = chunks[cell]
    if lod >= 1 and c.has("lod1_file") and str(c.get("lod1_file", "")) != "":
        return "res://assets/" + str(c["lod1_file"])
    return "res://assets/" + str(c["file"])
func _has_lod1(cell:Vector2i) -> bool:
    return chunks.has(cell) and chunks[cell].has("lod1_file") and str(chunks[cell].get("lod1_file", "")) != ""
func _tris_for(cell:Vector2i, lod:int) -> int:
    if not chunks.has(cell):
        return 0
    var c:Dictionary = chunks[cell]
    if lod >= 1 and c.has("lod1_tris"):
        return int(c.get("lod1_tris", 0))
    return int(c.get("tris", 0))
func _desired_lod(cell:Vector2i, center:Vector2i) -> int:
    if lod_policy <= 0 or not _has_lod1(cell):
        return 0
    if cell == center:
        return 0
    if follow_target == null:
        return 0
    var pos:Vector3 = follow_target.global_position
    var c:Dictionary = chunks[cell]
    # 房屋所在区块（本地物件较多）始终使用高模，避免远景 LOD1 把房子削掉。
    if int(c.get("objects_local", 0)) >= HOUSE_LOCAL_OBJECT_THRESHOLD:
        return 0
    var dist:= 1000000000.0
    var cg = c.get("center_godot", null)
    if cg is Array and cg.size() >= 3:
        dist = Vector2(float(cg[0]) - pos.x, float(cg[2]) - pos.z).length()
    else:
        dist = Vector2((cell.x - center.x) * cell_size, (cell.y - center.y) * cell_size).length()
    var threshold:= LOD_DIST_LOW if lod_policy >= 2 else LOD_DIST_BALANCED
    return 1 if dist >= threshold else 0
func _cell_priority(cell:Vector2i, center:Vector2i) -> float:
    var c:Dictionary = chunks[cell]
    var tris:= float(c.get("tris", 0))
    var local_objects:= float(c.get("objects_local", 0))
    var dist:= Vector2(float(cell.x - center.x), float(cell.y - center.y)).length()
    # 大区块和带房屋的区块优先；越远略微降权，避免总选到视野边缘。
    var score:= tris * (1.0 + minf(local_objects, 64.0) * HOUSE_PRIORITY_PER_OBJECT)
    return score / (1.0 + maxf(0.0, dist - 1.0) * 0.12)
func _compute_visible_cells(center:Vector2i) -> void:
    # 保证原来的 3x3 视野不缩水；额外一圈按“面数预算增加三分之一”填入，
    # 优先选房屋/大地块，用来补齐此前看不到的房屋。
    var selected:Dictionary ={}
    var baseline_tris:= base_tris
    for dx in range(- BASE_VISIBLE_RADIUS, BASE_VISIBLE_RADIUS + 1):
        for dy in range(- BASE_VISIBLE_RADIUS, BASE_VISIBLE_RADIUS + 1):
            var cell:= center + Vector2i(dx, dy)
            if not chunks.has(cell):
                continue
            selected[cell] = true
            baseline_tris += _tris_for(cell, 0)
    var extra_budget:= int(floor(float(baseline_tris) * (RENDER_BUDGET_GROWTH - 1.0)))
    var candidates:Array =[]
    for dx in range(- MAX_VISIBLE_RADIUS, MAX_VISIBLE_RADIUS + 1):
        for dy in range(- MAX_VISIBLE_RADIUS, MAX_VISIBLE_RADIUS + 1):
            if absi(dx) <= BASE_VISIBLE_RADIUS and absi(dy) <= BASE_VISIBLE_RADIUS:
                continue
            var cell2:= center + Vector2i(dx, dy)
            if not chunks.has(cell2):
                continue
            candidates.append([_cell_priority(cell2, center), cell2])
    candidates.sort_custom(func(a, b):return a[0] > b[0])
    var spent:= 0
    for item in candidates:
        var cell3:Vector2i = item[1]
        var cost:= _tris_for(cell3, _desired_lod(cell3, center))
        if cost <= 0:
            cost = 1
        if spent + cost <= extra_budget:
            selected[cell3] = true
            spent += cost
    _visible_cells = selected
    _render_budget = baseline_tris + extra_budget
func _is_visible_cell(cell:Vector2i, center:Vector2i) -> bool:
    if _visible_cells.is_empty():
        return absi(cell.x - center.x) <= BASE_VISIBLE_RADIUS and absi(cell.y - center.y) <= BASE_VISIBLE_RADIUS
    return _visible_cells.has(cell)
func _inside_load_ring(cell:Vector2i, center:Vector2i, extra:= 0) -> bool:
    var r:= load_radius + extra
    return absi(cell.x - center.x) <= r and absi(cell.y - center.y) <= r
func _ensure_loaded_sync(cell:Vector2i, lod:int) -> void:
    var path:= _path_for(cell, lod)
    if path == "" or resource_cache.has(path) or failed.has(path):
        return
    if not ResourceLoader.exists(path):
        failed[path] = true
        return
    var res = load(path)
    if res != null and res is PackedScene:
        resource_cache[path] = res
    else:
        failed[path] = true
        push_warning("ChunkManager:同步加载失败 " + path)
func _already_pending(path:String) -> bool:
    return pending.has(path)
func _start_threaded(cell:Vector2i, lod:int) -> bool:
    var path:= _path_for(cell, lod)
    if path == "" or resource_cache.has(path) or failed.has(path) or pending.has(path):
        return false
    if not ResourceLoader.exists(path):
        failed[path] = true
        return false
    var err:= ResourceLoader.load_threaded_request(path, "PackedScene")
    if err != OK:
        _ensure_loaded_sync(cell, lod)
        return resource_cache.has(path)
    pending[path] ={"cell":cell, "lod":lod }
    total_requests_started += 1
    return true
func _poll_pending() -> void:
    if pending.is_empty():
        return
    for path in pending.keys():
        var status:= ResourceLoader.load_threaded_get_status(path)
        if status == ResourceLoader.THREAD_LOAD_LOADED:
            var info:Dictionary = pending[path]
            pending.erase(path)
            var res = ResourceLoader.load_threaded_get(path)
            if res != null and res is PackedScene:
                resource_cache[path] = res
                var cell:Vector2i = info.cell
                var lod:int = info.lod
                if _is_visible_cell(cell, _last_center) and _desired_lod(cell, _last_center) == lod and not active_nodes.has(cell):
                    _activate_cell(cell, lod)
            else:
                failed[path] = true
        elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
            var info2:Dictionary = pending[path]
            pending.erase(path)
            failed[path] = true
            push_warning("ChunkManager:后台加载失败 " + path)
func _apply_material(root:Node) -> void:
    var stack:Array[Node] =[root]
    while not stack.is_empty():
        var n:Node = stack.pop_back()
        for ch in n.get_children():
            stack.append(ch)
        if n is MeshInstance3D:
            n.material_override = paper_material
            n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
func _activate_cell(cell:Vector2i, lod:int) -> void:
    if active_nodes.has(cell):
        if active_lod.get(cell, 0) == lod:
            return
        _deactivate_cell(cell)
    var path:= _path_for(cell, lod)
    if path == "" or not resource_cache.has(path):
        return
    var packed:PackedScene = resource_cache[path]
    var node:= packed.instantiate()
    node.name = "Chunk_%d_%d%s" %[cell.x, cell.y, "_L1" if lod == 1 else ""]
    world_root.add_child(node)
    _apply_material(node)
    _apply_loose_cleanup(node, cell, lod)
    _add_cell_colliders(cell)
    active_nodes[cell] = node
    active_lod[cell] = lod
    total_chunks_instantiated += 1
func _deactivate_cell(cell:Vector2i) -> void:
    if active_nodes.has(cell):
        var node:Node3D = active_nodes[cell]
        active_nodes.erase(cell)
        active_lod.erase(cell)
        node.queue_free()
func _remove_cell_colliders(cell:Vector2i) -> void:
    if collider_bodies.has(cell):
        var body:Node = collider_bodies[cell]
        collider_bodies.erase(cell)
        body.queue_free()
    if tree_bodies.has(cell):
        var tree_body:Node = tree_bodies[cell]
        tree_bodies.erase(cell)
        active_tree_shapes -= int(tree_body.get_meta("tree_count", 0))
        tree_body.queue_free()
func _make_wall_shape(flat:Array) -> ConcavePolygonShape3D:
    var count:int = int(flat.size() / 3)
    var pts:= PackedVector3Array()
    pts.resize(count)
    for i in range(count):
        pts[i] = Vector3(float(flat[i * 3]), float(flat[i * 3 + 2]), - float(flat[i * 3 + 1]))
    var shape:= ConcavePolygonShape3D.new()
    shape.backface_collision = true
    shape.set_faces(pts)
    return shape
func _add_base_colliders() -> void:
    if base_collider != null:
        return
    var base_data:Dictionary = colliders.get("base", {})
    var walls = base_data.get("walls", PackedFloat32Array())
    if walls.size() < 9:
        return
    var body:= StaticBody3D.new()
    body.name = "BaseWalls"
    body.collision_layer = 2
    body.collision_mask = 0
    collider_root.add_child(body)
    var cs:= CollisionShape3D.new()
    cs.name = "BaseWallTriangles"
    cs.shape = _make_wall_shape(walls)
    body.add_child(cs)
    base_collider = body
func _load_loose_cleanup() -> void:
    loose_cleanup.clear()
    _cleanup_cache.clear()
    _cleanup_failed.clear()
    var path:= "res://assets/loose_cleanup.json"
    if not FileAccess.file_exists(path):
        return
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    if not(parsed is Dictionary):
        return
    var entries = parsed.get("cells", [])
    if not(entries is Array):
        return
    for e in entries:
        if not(e is Dictionary):
            continue
        var lod:= int(e.get("lod", 0))
        var key:= "%d,%d,%d" %[int(e.get("cx", 0)), int(e.get("cy", 0)), lod]
        var raw_remove = e.get("remove", [])
        if not(raw_remove is Array):
            continue
        var remove:= PackedInt32Array()
        remove.resize(raw_remove.size())
        for i in range(raw_remove.size()):
            remove[i] = int(raw_remove[i])
        remove.sort()
        loose_cleanup[key] ={
            "vertex_count": int(e.get("vertex_count", 0)),
            "index_count": int(e.get("index_count", 0)),
            "index_probe": e.get("index_probe", []),
            "remove": remove
        }
func _apply_loose_cleanup(root:Node, cell:Vector2i, lod:int) -> void:
    var key:= "%d,%d,%d" %[cell.x, cell.y, lod]
    if not loose_cleanup.has(key):
        return
    var stack:Array[Node] =[root]
    while not stack.is_empty():
        var n:Node = stack.pop_back()
        for ch in n.get_children():
            stack.append(ch)
        if not(n is MeshInstance3D):
            continue
        var mi:= n as MeshInstance3D
        if not(mi.mesh is ArrayMesh):
            continue
        var cleaned = _cleaned_mesh(mi.mesh as ArrayMesh, loose_cleanup[key], key)
        if cleaned != null:
            mi.mesh = cleaned
func _cleaned_mesh(mesh:ArrayMesh, entry:Dictionary, key:String) -> Mesh:
    if _cleanup_cache.has(key):
        return _cleanup_cache[key]
    if _cleanup_failed.has(key):
        return null
    if mesh.get_surface_count() != 1:
        _cleanup_failed[key] = true
        return null
    var arrays:= mesh.surface_get_arrays(0)
    var src = arrays[Mesh.ARRAY_INDEX]
    if not(src is PackedInt32Array):
        _cleanup_failed[key] = true
        return null
    var src_idx:= src as PackedInt32Array
    var vertices = arrays[Mesh.ARRAY_VERTEX]
    if not(vertices is PackedVector3Array):
        _cleanup_failed[key] = true
        return null
    var remove:PackedInt32Array = entry.get("remove", PackedInt32Array())
    var tri_count:= int(src.size() / 3)
    if src.size() != int(entry.get("index_count", 0)) or vertices.size() != int(entry.get("vertex_count", 0)):
        push_warning("ChunkManager:loose_cleanup 网格数量不匹配，跳过 " + key)
        _cleanup_failed[key] = true
        return null
    if not remove.is_empty() and int(remove[remove.size() - 1]) >= tri_count:
        _cleanup_failed[key] = true
        return null
    var probe = entry.get("index_probe", [])
    if not(probe is Array):
        _cleanup_failed[key] = true
        return null
    for sample in probe:
        if not(sample is Array) or sample.size() < 2:
            _cleanup_failed[key] = true
            return null
        var probe_pos:= int(sample[0])
        if probe_pos < 0 or probe_pos >= src_idx.size() or int(src_idx[probe_pos]) != int(sample[1]):
            _cleanup_failed[key] = true
            return null
    var kept:= PackedInt32Array()
    var cursor:= 0
    var ri:= 0
    while ri < remove.size():
        var rstart:= int(remove[ri])
        var rend:= rstart
        while ri + 1 < remove.size() and int(remove[ri + 1]) == rend + 1:
            ri += 1
            rend += 1
        var start:= rstart * 3
        if start > cursor:
            kept.append_array(src_idx.slice(cursor, start))
        cursor = (rend + 1) * 3
        ri += 1
    if cursor < src_idx.size():
        kept.append_array(src_idx.slice(cursor))
    arrays[Mesh.ARRAY_INDEX] = kept
    var cleaned:= ArrayMesh.new()
    cleaned.add_surface_from_arrays(mesh.surface_get_primitive_type(0), arrays)
    var mat:= mesh.surface_get_material(0)
    if mat != null:
        cleaned.surface_set_material(0, mat)
    _cleanup_cache[key] = cleaned
    return cleaned
func _add_cell_colliders(cell:Vector2i) -> void:
    if collider_bodies.has(cell) or tree_bodies.has(cell):
        return
    var debug_t0:= Time.get_ticks_usec()
    var key:= "%d, %d" %[cell.x, cell.y]
    var cells_data:Dictionary = colliders.get("cells", {})
    if not cells_data.has(key):
        return
    var cell_data = cells_data[key]
    if not(cell_data is Dictionary):
        return
    var walls = cell_data.get("walls", PackedFloat32Array())
    if walls.size() >= 9:
        var body:= StaticBody3D.new()
        body.name = "Walls_%d_%d" %[cell.x, cell.y]
        body.collision_layer = 2
        body.collision_mask = 0
        collider_root.add_child(body)
        var cs:= CollisionShape3D.new()
        cs.name = "WallAndFloorTriangles"
        cs.shape = _make_wall_shape(walls)
        body.add_child(cs)
        collider_bodies[cell] = body
    var trees:Array = cell_data.get("trees", [])
    if not trees.is_empty():
        var tree_body:= StaticBody3D.new()
        tree_body.name = "TreeTrunks_%d_%d" %[cell.x, cell.y]
        tree_body.collision_layer = 4
        tree_body.collision_mask = 0
        tree_body.set_meta("tree_count", trees.size())
        collider_root.add_child(tree_body)
        for t in trees:
            var height:= maxf(0.5, float(t[4]) - float(t[3]))
            var shape:= CylinderShape3D.new()
            shape.radius = maxf(0.08, float(t[2]))
            shape.height = height
            var cs2:= CollisionShape3D.new()
            cs2.shape = shape
            cs2.position = Vector3(float(t[0]), float(t[3]) + height * 0.5, - float(t[1]))
            tree_body.add_child(cs2)
        tree_bodies[cell] = tree_body
        active_tree_shapes += trees.size()
    if OS.get_environment("KONOHA_COLLIDER_DEBUG") != "":
        print("KONOHA_COLLIDER_BUILD cell=%d, %d walls=%d trees=%d ms=%.2f" %[
            cell.x, cell.y, int(walls.size() / 9), trees.size(), float(Time.get_ticks_usec() - debug_t0) / 1000.0])
func get_active_tree_collider_count() -> int:
    return active_tree_shapes
func get_active_wall_cell_count() -> int:
    return collider_bodies.size()
func set_lod_policy(policy:int, refresh:= true) -> void:
    var p:= clampi(policy, 0, 2)
    if p == lod_policy:
        return
    lod_policy = p
    if refresh and follow_target != null:
        _update_cells(true)
func refresh_now() -> void:
    _update_cells(true)
func _update_cells(force_sync:= false) -> void:
    if follow_target == null:
        return
    var pos:= follow_target.global_position
    var center:= cell_for_position(pos)
    _last_center = center
    _compute_visible_cells(center)
    var lod_switch_budget:= 999 if force_sync else 1
    var visual_changed_this_update:= false
    for dx in range(- visible_radius, visible_radius + 1):
        for dy in range(- visible_radius, visible_radius + 1):
            var cell:= center + Vector2i(dx, dy)
            if not chunks.has(cell) or not _visible_cells.has(cell):
                continue
            var lod:= _desired_lod(cell, center)
            if active_nodes.has(cell) and int(active_lod.get(cell, 0)) == lod:
                continue
            if lod_switch_budget <= 0:
                continue
            if active_nodes.has(cell):
                _deactivate_cell(cell)
            var path:= _path_for(cell, lod)
            if not resource_cache.has(path):
                if force_sync:
                    _ensure_loaded_sync(cell, lod)
            if resource_cache.has(path):
                _activate_cell(cell, lod)
            lod_switch_budget -= 1
            visual_changed_this_update = true
    for cell in active_nodes.keys():
        if not _is_visible_cell(cell, center):
            _deactivate_cell(cell)
    var wanted:Array =[]
    for dx in range(- load_radius, load_radius + 1):
        for dy in range(- load_radius, load_radius + 1):
            var cell:= center + Vector2i(dx, dy)
            if not chunks.has(cell):
                continue
            var lods:Array =[0]
            if lod_policy > 0 and _has_lod1(cell):
                lods.append(1)
            for lod in lods:
                var path:= _path_for(cell, lod)
                if path == "" or resource_cache.has(path) or failed.has(path) or _already_pending(path):
                    continue
                var prio:= float(dx * dx + dy * dy) +(0.35 if lod == 1 else 0.0)
                wanted.append([cell, lod, prio])
    wanted.sort_custom(func(a, b):return a[2] < b[2])
    for item in wanted:
        if pending.size() >= max_parallel_requests:
            break
        _start_threaded(item[0], item[1])
    for cell in chunks.keys():
        if not _inside_load_ring(cell, center, 1):
            for lod in[0, 1]:
                var path:= _path_for(cell, lod)
                if path != "":
                    resource_cache.erase(path)
                    failed.erase(path)
                    _cleanup_cache.erase("%d,%d,%d" %[cell.x, cell.y, lod])
    for cell in collider_bodies.keys():
        if not _inside_load_ring(cell, center) or not chunks.has(cell):
            _remove_cell_colliders(cell)
    for cell in tree_bodies.keys():
        if not _inside_load_ring(cell, center) or not chunks.has(cell):
            _remove_cell_colliders(cell)
    var collision_budget:= 999 if force_sync else 1
    if visual_changed_this_update and not force_sync:
        collision_budget = 0
    for ddx in range(- load_radius, load_radius + 1):
        for ddy in range(- load_radius, load_radius + 1):
            if collision_budget <= 0:
                break
            var ccell:= center + Vector2i(ddx, ddy)
            if not chunks.has(ccell):
                continue
            if collider_bodies.has(ccell) or tree_bodies.has(ccell):
                continue
            _add_cell_colliders(ccell)
            collision_budget -= 1
func preload_initial(target:Node3D) -> void:
    follow_target = target
    _update_cells(true)
func _process(delta:float) -> void:
    if follow_target == null:
        return
    _poll_pending()
    _timer -= delta
    if _timer <= 0.0:
        _timer = 0.08
        _update_cells(false)
func get_active_cell_count() -> int:
    return active_nodes.size()
func get_loaded_cell_count() -> int:
    var cells:Dictionary ={}
    for cell in chunks.keys():
        for lod in[0, 1]:
            var path:= _path_for(cell, lod)
            if path != "" and resource_cache.has(path):
                cells[cell] = true
                break
    return cells.size()
func get_cached_cell_count() -> int:
    return get_loaded_cell_count()
func get_pending_count() -> int:
    return pending.size()
func get_render_budget() -> int:
    return _render_budget
func get_visible_cell_count() -> int:
    return _visible_cells.size()
func get_active_triangles() -> int:
    var total:= base_tris
    for cell in active_nodes.keys():
        total += _tris_for(cell, int(active_lod.get(cell, 0)))
    return total
func get_base_triangles() -> int:
    var total:= base_tris
    return total
func get_active_lod1_count() -> int:
    var n:= 0
    for cell in active_nodes.keys():
        if int(active_lod.get(cell, 0)) == 1:
            n += 1
    return n
func get_active_lod0_count() -> int:
    var n:= 0
    for cell in active_nodes.keys():
        if int(active_lod.get(cell, 0)) == 0:
            n += 1
    return n
