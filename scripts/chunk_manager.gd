extends Node3D
signal active_changed(stats:Dictionary)
const WorldCollisionScript = preload("res://scripts/world_collision.gd")
const DEFAULT_CELL_SIZE:= 24.0
const MAX_PARALLEL_REQUESTS:= 4
var manifest:Dictionary ={}
var chunks:Dictionary ={}
var follow_target:Node3D
var detail_material:Material
var fast_material:Material
var world_root:Node3D
var collider_root:Node3D
var cell_size:= DEFAULT_CELL_SIZE
var visible_radius:= 2
var load_radius:= 4
var lod_near:= 34.0
var lod_far:= 60.0
var own_cell_lod0:= true
var detail_enabled:= true
var shadows_enabled:= true
var scene_budget_tris:= 0
var cache_limit:= 96
var base_tris:= 0
var collision_radius_extra:= 1
var _cache:Dictionary ={}
var _pending:Dictionary ={}
var _failed:Dictionary ={}
var _active:Dictionary ={}
var _colliders:Dictionary ={}
var _collider_done:Dictionary ={}
var _lru:Dictionary ={}
var _lru_tick:= 0
var _center:= Vector2i(99999, 99999)
var _refresh_timer:= 0.0
var _needs_refresh:= true
var _planned_lods:Dictionary ={}
var _prev_pos:= Vector2.ZERO
var _fallback_loads:= 0
var _sync_warm_loads:= 0
var total_requests_started:= 0
var total_chunks_instantiated:= 0
var total_chunks_removed:= 0
var total_cache_evictions:= 0
var total_collision_tris:= 0
var total_collisions_built:= 0
var _original_chunks:Dictionary ={}
var _destroyed_chunks:Dictionary ={}
var destroyed_mode:= false
var _prewarm_paths:Dictionary ={}
func _ready() -> void:
    name = "ChunkManager"
    world_root = Node3D.new()
    world_root.name = "Chunks"
    add_child(world_root)
    collider_root = Node3D.new()
    collider_root.name = "CellColliders"
    add_child(collider_root)
    set_process(true)
func setup(p_manifest:Dictionary, p_detail:Material, p_fast:Material, p_follow:Node3D) -> void:
    manifest = p_manifest
    cell_size = float(manifest.get("cell_size", DEFAULT_CELL_SIZE))
    detail_material = p_detail
    fast_material = p_fast
    follow_target = p_follow
    chunks.clear()
    _original_chunks.clear()
    for raw in manifest.get("chunks", []):
        if not raw is Dictionary:
            continue
        var cell:= Vector2i(int(raw.get("cx", 0)), int(raw.get("cy", 0)))
        var copy:Dictionary = raw.duplicate(true)
        chunks[cell] = copy
        _original_chunks[cell] = copy.duplicate(true)
    if follow_target != null:
        _prev_pos = Vector2(follow_target.global_position.x, follow_target.global_position.z)
    _fix_base_collision()
func set_base_triangles(tris:int) -> void:
    base_tris = maxi(0, tris)
func set_quality(preset:Dictionary) -> void:
    visible_radius = clampi(int(preset.get("visible_radius", 2)), 1, 4)
    load_radius = clampi(int(preset.get("load_radius", visible_radius + 2)), visible_radius, 6)
    lod_near = float(preset.get("lod_near", 34.0))
    lod_far = float(preset.get("lod_far", 60.0))
    own_cell_lod0 = bool(preset.get("own_cell_lod0", true))
    scene_budget_tris = int(preset.get("scene_budget_tris", 0))
    detail_enabled = bool(preset.get("detail", true))
    shadows_enabled = bool(preset.get("shadows", true))
    var ring:= load_radius * 2 + 1
    cache_limit = maxi(40, ring * ring + 16)
    _reapply_visual_quality()
    _needs_refresh = true
    if follow_target != null:
        _refresh_active()
        _queue_requests()
func _process(delta:float) -> void:
    if follow_target == null or chunks.is_empty():
        return
    _poll_requests()
    _hook_spawn_filter()
    var c:= _cell_of(follow_target.global_position)
    if c != _center:
        _center = c
        _refresh_active()
        _queue_requests()
    else:
        _refresh_timer -= delta
        if _refresh_timer <= 0.0:
            _refresh_timer = 0.2
            if _needs_refresh:
                _refresh_active()
            _queue_requests()
func warm_start() -> void:
    if follow_target == null or chunks.is_empty():
        return
    _center = _cell_of(follow_target.global_position)
    _sync_warm_loads = 0
    for cell in _visible_cells(_center):
        if not chunks.has(cell):
            continue
        var entry:Dictionary = chunks[cell]
        var lod:= _desired_lod(cell, entry)
        var path:= _path_for_lod(entry, lod)
        if path != "" and not _cache.has(path) and not _failed.has(path):
            _load_sync(path)
    var warm_r:= mini(load_radius, visible_radius + 1)
    for dy in range(- warm_r, warm_r + 1):
        for dx in range(- warm_r, warm_r + 1):
            if absi(dx) <= visible_radius and absi(dy) <= visible_radius:
                continue
            var cell2:= Vector2i(_center.x + dx, _center.y + dy)
            if not chunks.has(cell2):
                continue
            var e2:Dictionary = chunks[cell2]
            var lod2:= _desired_lod(cell2, e2)
            var p2:= _path_for_lod(e2, lod2)
            if p2 != "" and not _cache.has(p2) and not _failed.has(p2):
                _load_sync(p2)
    _refresh_active()
    _queue_requests()
    active_changed.emit(get_stats())
func _load_sync(path:String) -> bool:
    if _cache.has(path):
        return true
    if _failed.has(path) or not ResourceLoader.exists(path):
        _failed[path] = true
        return false
    var res:= ResourceLoader.load(path, "PackedScene")
    if res is PackedScene:
        _cache[path] = res
        _touch(path)
        total_requests_started += 1
        _sync_warm_loads += 1
        _evict_cache()
        return true
    _failed[path] = true
    push_warning("ChunkManager:failed to load %s" % path)
    return false
func refresh_now() -> void:
    _needs_refresh = true
    _refresh_active()
    _queue_requests()
func _cell_of(pos:Vector3) -> Vector2i:
    return Vector2i(int(floor(pos.x / cell_size)), int(floor(- pos.z / cell_size)))
func _entry_center(entry:Dictionary) -> Vector2:
    var cg = entry.get("center_godot", null)
    if cg is Array and cg.size() >= 3:
        return Vector2(float(cg[0]), float(cg[2]))
    return Vector2((float(entry.get("cx", 0)) + 0.5) * cell_size, -(float(entry.get("cy", 0)) + 0.5) * cell_size)
func _cell_center(cell:Vector2i) -> Vector2:
    var entry:Dictionary = chunks.get(cell, {})
    if not entry.is_empty():
        return _entry_center(entry)
    return Vector2((float(cell.x) + 0.5) * cell_size, -(float(cell.y) + 0.5) * cell_size)
func _center_distance(cell:Vector2i, entry:Dictionary, pos:Vector2) -> float:
    return _entry_center(entry).distance_to(pos)
func _visible_cells(center:Vector2i) -> Array:
    var out:Array =[]
    for dy in range(- visible_radius, visible_radius + 1):
        for dx in range(- visible_radius, visible_radius + 1):
            out.append(Vector2i(center.x + dx, center.y + dy))
    return out
func _has_lod(entry:Dictionary, lod:int) -> bool:
    if lod == 0:
        return str(entry.get("file", "")) != ""
    if lod == 1:
        return str(entry.get("lod1_file", "")) != ""
    if lod == 2:
        return str(entry.get("lod2_file", "")) != ""
    return false
func _path_for_lod(entry:Dictionary, lod:int) -> String:
    if lod >= 2 and _has_lod(entry, 2):
        return str(entry.get("lod2_file", ""))
    if lod >= 1 and _has_lod(entry, 1):
        return str(entry.get("lod1_file", ""))
    return str(entry.get("file", ""))
func _tris_for_lod(entry:Dictionary, lod:int) -> int:
    if lod >= 2 and _has_lod(entry, 2):
        return int(entry.get("lod2_tris", entry.get("tris", 0)))
    if lod >= 1 and _has_lod(entry, 1):
        return int(entry.get("lod1_tris", entry.get("tris", 0)))
    return int(entry.get("tris", 0))
func _desired_lod(cell:Vector2i, entry:Dictionary) -> int:
    var ppos:= Vector2(follow_target.global_position.x, follow_target.global_position.z)
    var own:= _cell_of(follow_target.global_position)
    if cell == own and own_cell_lod0:
        return 0
    var dist:= _center_distance(cell, entry, ppos)
    if lod_far < 9000.0 and dist >= lod_far and _has_lod(entry, 2):
        return 2
    if lod_near < 9000.0 and dist >= lod_near and _has_lod(entry, 1):
        return 1
    return 0
func _chunk_tri_budget() -> int:
    if scene_budget_tris <= 0:
        return 0
    return maxi(0, scene_budget_tris - base_tris)
func _plan_visible_lods(center_cell:Vector2i) -> Dictionary:
    var plan:Dictionary ={}
    var cells:Array =[]
    var ppos:= Vector2(follow_target.global_position.x, follow_target.global_position.z)
    for cell in _visible_cells(center_cell):
        if not chunks.has(cell):
            continue
        var entry:Dictionary = chunks[cell]
        plan[cell] = _desired_lod(cell, entry)
        cells.append({"cell":cell, "dist":_center_distance(cell, entry, ppos)})
    var budget:= _chunk_tri_budget()
    if budget <= 0:
        return plan
    var total:= 0
    for cell in plan.keys():
        total += _tris_for_lod(chunks[cell], int(plan[cell]))
    if total <= budget:
        return plan
    cells.sort_custom(func(a, b):return float(a["dist"]) > float(b["dist"]))
    var guard:= 0
    while total > budget and guard < 256:
        guard += 1
        var changed:= false
        for rec in cells:
            if total <= budget:
                break
            var cell2:Vector2i = rec["cell"]
            if cell2 == center_cell and own_cell_lod0:
                continue
            var lod2:= int(plan[cell2])
            var e2:Dictionary = chunks[cell2]
            var next_lod:= _lower_lod(e2, lod2)
            if next_lod < 0:
                continue
            total -= _tris_for_lod(e2, lod2) - _tris_for_lod(e2, next_lod)
            plan[cell2] = next_lod
            changed = true
        if not changed:
            break
    return plan
func _lower_lod(entry:Dictionary, cur:int) -> int:
    if cur == 0:
        if _has_lod(entry, 1):
            return 1
        if _has_lod(entry, 2):
            return 2
        return -1
    if cur == 1 and _has_lod(entry, 2):
        return 2
    return -1
func _refresh_active() -> void:
    if follow_target == null:
        return
    var center_cell:= _cell_of(follow_target.global_position)
    _center = center_cell
    var vis_r:= visible_radius + collision_radius_extra
    for cell in _colliders.keys():
        if absi(cell.x - center_cell.x) > vis_r or absi(cell.y - center_cell.y) > vis_r:
            _remove_collider(cell)
    for dy in range(- vis_r, vis_r + 1):
        for dx in range(- vis_r, vis_r + 1):
            _ensure_collider(Vector2i(center_cell.x + dx, center_cell.y + dy))
    var visible:Dictionary ={}
    for cell in _visible_cells(center_cell):
        if chunks.has(cell):
            visible[cell] = true
    for cell in _active.keys():
        if not visible.has(cell):
            _remove_visual(cell)
    _planned_lods = _plan_visible_lods(center_cell)
    for cell in visible.keys():
        var entry:Dictionary = chunks[cell]
        var lod:= int(_planned_lods.get(cell, _desired_lod(cell, entry)))
        var path:= _path_for_lod(entry, lod)
        if path == "" or _failed.has(path):
            continue
        if not _cache.has(path):
            if not _load_sync(path):
                for alt in[0, 1, 2]:
                    var ap:= _path_for_lod(entry, alt)
                    if ap != "" and _cache.has(ap):
                        lod = alt
                        path = ap
                        break
                if not _cache.has(path):
                    continue
            _fallback_loads += 1
        var cur = _active.get(cell, null)
        if cur != null and int(cur.get("lod", -1)) == lod:
            continue
        _install_visual(cell, entry, lod, path)
    _needs_refresh = false
    active_changed.emit(get_stats())
func _install_visual(cell:Vector2i, entry:Dictionary, lod:int, path:String) -> void:
    if _active.has(cell):
        var old:Dictionary = _active[cell]
        var old_node:Node = old.get("node", null)
        if old_node != null and is_instance_valid(old_node):
            old_node.queue_free()
        _active.erase(cell)
        total_chunks_removed += 1
    var scene = _cache.get(path, null)
    if not(scene is PackedScene):
        return
    var node:Node =(scene as PackedScene).instantiate()
    node.position = Vector3.ZERO
    node.name = "Chunk_%d_%d_L%d" %[cell.x, cell.y, lod]
    _apply_visual_quality(node, lod)
    world_root.add_child(node)
    _active[cell] ={"node":node, "lod":lod, "path":path, "tris":_tris_for_lod(entry, lod)}
    _touch(path)
    total_chunks_instantiated += 1
func _remove_visual(cell:Vector2i) -> void:
    if not _active.has(cell):
        return
    var rec:Dictionary = _active[cell]
    var node:Node = rec.get("node", null)
    if node != null and is_instance_valid(node):
        node.queue_free()
    _active.erase(cell)
    total_chunks_removed += 1
func _collect_meshes(root:Node) -> Array:
    var out:Array =[]
    if root is MeshInstance3D:
        out.append(root)
    for child in root.get_children():
        out.append_array(_collect_meshes(child))
    return out
func _apply_visual_quality(node:Node, lod:int) -> void:
    var use_detail:= lod <= 1 and detail_enabled
    var mat:Material = detail_material if use_detail else fast_material
    var cast_shadow:= shadows_enabled and lod <= 1
    for m in _collect_meshes(node):
        if mat != null:
            m.material_override = mat
        m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        m.extra_cull_margin = 2.5
        m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
func _reapply_visual_quality() -> void:
    for cell in _active.keys():
        var rec:Dictionary = _active[cell]
        var node = rec.get("node", null)
        if node != null and is_instance_valid(node):
            _apply_visual_quality(node, int(rec.get("lod", 0)))
func _ensure_collider(cell:Vector2i) -> void:
    if _collider_done.has(cell):
        return
    _collider_done[cell] = true
    var cpath:= "res://assets/collision/chunk_%d_%d.bin" %[cell.x, cell.y]
    if not FileAccess.file_exists(cpath):
        return
    var origin:= Vector3(cell.x * cell_size, 0.0, - cell.y * cell_size)
    var faces:= WorldCollisionScript.read_faces(cpath)
    if faces.is_empty():
        return
    var shape:= ConcavePolygonShape3D.new()
    shape.backface_collision = true
    shape.set_faces(faces)
    var body:= StaticBody3D.new()
    body.name = "CellCollider_%d_%d" %[cell.x, cell.y]
    body.collision_layer = 2
    body.collision_mask = 0
    body.position = origin
    var cs:= CollisionShape3D.new()
    cs.shape = shape
    body.add_child(cs)
    collider_root.add_child(body)
    _colliders[cell] = body
    total_collisions_built += 1
    total_collision_tris += faces.size() / 3
func _remove_collider(cell:Vector2i) -> void:
    var body = _colliders.get(cell, null)
    if body != null and is_instance_valid(body):
        body.queue_free()
    _colliders.erase(cell)
    _collider_done.erase(cell)
func _queue_requests() -> void:
    if follow_target == null or chunks.is_empty():
        return
    if _pending.size() >= MAX_PARALLEL_REQUESTS:
        return
    var ppos:= Vector2(follow_target.global_position.x, follow_target.global_position.z)
    var center_cell:= _cell_of(follow_target.global_position)
    var vel:= Vector2.ZERO
    if follow_target is CharacterBody3D:
        vel = Vector2((follow_target as CharacterBody3D).velocity.x, (follow_target as CharacterBody3D).velocity.z)
    var predicted:= ppos + vel * 1.4
    var wanted:Array =[]
    for cell in _visible_cells(center_cell):
        if not chunks.has(cell):
            continue
        var entry:Dictionary = chunks[cell]
        var lod:= int(_planned_lods.get(cell, _desired_lod(cell, entry)))
        var path:= _path_for_lod(entry, lod)
        if path != "" and not _cache.has(path) and not _pending.has(path) and not _failed.has(path):
            wanted.append({"path":path, "dist":0.0})
    for dy in range(- load_radius, load_radius + 1):
        for dx in range(- load_radius, load_radius + 1):
            if absi(dx) <= visible_radius and absi(dy) <= visible_radius:
                continue
            var cell:= Vector2i(center_cell.x + dx, center_cell.y + dy)
            if not chunks.has(cell):
                continue
            var entry:Dictionary = chunks[cell]
            var lod:= _desired_lod(cell, entry)
            var path:= _path_for_lod(entry, lod)
            if path != "" and not _cache.has(path) and not _pending.has(path) and not _failed.has(path):
                wanted.append({"path":path, "dist":_center_distance(cell, entry, predicted)})
    wanted.sort_custom(func(a, b):return float(a["dist"]) < float(b["dist"]))
    for item in wanted:
        if _pending.size() >= MAX_PARALLEL_REQUESTS:
            break
        var path2:String = item["path"]
        if _cache.has(path2) or _pending.has(path2) or _failed.has(path2):
            continue
        if not ResourceLoader.exists(path2):
            _failed[path2] = true
            continue
        var err:= ResourceLoader.load_threaded_request(path2, "PackedScene", true)
        if err == OK:
            _pending[path2] = true
            total_requests_started += 1
        else:
            _failed[path2] = true
func _poll_requests() -> void:
    if _pending.is_empty():
        return
    var finished:Array =[]
    for path in _pending.keys():
        var status:= ResourceLoader.load_threaded_get_status(path)
        if status == ResourceLoader.THREAD_LOAD_LOADED:
            var res:= ResourceLoader.load_threaded_get(path)
            if res is PackedScene:
                _cache[path] = res
                _touch(path)
                _evict_cache()
            else:
                _failed[path] = true
            finished.append(path)
        elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
            _failed[path] = true
            finished.append(path)
    if not finished.is_empty():
        for path in finished:
            _pending.erase(path)
        if follow_target != null:
            _refresh_active()
        _queue_requests()
func _touch(path:String) -> void:
    _lru_tick += 1
    _lru[path] = _lru_tick
func _keep_paths() -> Dictionary:
    var keep:Dictionary ={}
    for p in _prewarm_paths.keys():
        keep[str(p)] = true
    for rec in _active.values():
        keep[str(rec.get("path", ""))] = true
    for p in _pending.keys():
        keep[p] = true
    var center_cell:= _cell_of(follow_target.global_position) if follow_target != null else _center
    var warm_r:= mini(load_radius, visible_radius + 1)
    for dy in range(- warm_r, warm_r + 1):
        for dx in range(- warm_r, warm_r + 1):
            var cell:= Vector2i(center_cell.x + dx, center_cell.y + dy)
            if not chunks.has(cell):
                continue
            var e:Dictionary = chunks[cell]
            var lod:= int(_planned_lods.get(cell, _desired_lod(cell, e)))
            keep[_path_for_lod(e, lod)] = true
            keep[str(e.get("file", ""))] = true
    return keep
func load_destroyed_manifest(res_path:String = "res://assets/chunks_destroyed/manifest.json") -> bool:
    _destroyed_chunks.clear()
    if not FileAccess.file_exists(res_path):
        push_warning("ChunkManager:destroyed manifest missing:" + res_path)
        return false
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(res_path))
    if not(parsed is Dictionary):
        push_warning("ChunkManager:destroyed manifest invalid")
        return false
    for raw in(parsed as Dictionary).get("chunks", []):
        if raw is Dictionary:
            var cell:= Vector2i(int(raw.get("cx", 0)), int(raw.get("cy", 0)))
            _destroyed_chunks[cell] = raw
    return not _destroyed_chunks.is_empty()
func has_destroyed_variant() -> bool:
    return not _destroyed_chunks.is_empty()
func _destroyed_path_for_lod(entry:Dictionary, lod:int) -> String:
    if lod >= 2 and str(entry.get("lod2_file", "")) != "":
        return str(entry.get("lod2_file", ""))
    if lod >= 1 and str(entry.get("lod1_file", "")) != "":
        return str(entry.get("lod1_file", ""))
    return str(entry.get("file", ""))
func _destroyed_tris_for_lod(entry:Dictionary, lod:int) -> int:
    if lod >= 2 and str(entry.get("lod2_file", "")) != "":
        return int(entry.get("lod2_tris", entry.get("tris", 0)))
    if lod >= 1 and str(entry.get("lod1_file", "")) != "":
        return int(entry.get("lod1_tris", entry.get("tris", 0)))
    return int(entry.get("tris", 0))
func prewarm_destroyed() -> int:
    if _destroyed_chunks.is_empty() or follow_target == null:
        return 0
    var center:= _cell_of(follow_target.global_position)
    var loaded:= 0
    for dy in range(- visible_radius, visible_radius + 1):
        for dx in range(- visible_radius, visible_radius + 1):
            var cell:= Vector2i(center.x + dx, center.y + dy)
            if not _destroyed_chunks.has(cell) or not chunks.has(cell):
                continue
            var de:Dictionary = _destroyed_chunks[cell]
            var lod:= _desired_lod(cell, chunks[cell])
            var paths:Array[String] =[]
            var desired:= _destroyed_path_for_lod(de, lod)
            if desired != "":
                paths.append(desired)
            var base_p:= str(de.get("file", ""))
            if base_p != "" and not paths.has(base_p):
                paths.append(base_p)
            for p in paths:
                _prewarm_paths[p] = true
                if not _cache.has(p) and not _failed.has(p):
                    if _load_sync(p):
                        loaded += 1
    return loaded
func swap_to_destroyed() -> bool:
    if destroyed_mode or _destroyed_chunks.is_empty():
        return false
    for cell in _active.keys():
        _remove_visual(cell)
    _active.clear()
    _pending.clear()
    _failed.clear()
    for cell in chunks.keys():
        var de = _destroyed_chunks.get(cell, null)
        if de == null:
            continue
        var ce:Dictionary = chunks[cell]
        ce["file"] = str(de.get("file", ce.get("file", "")))
        ce["tris"] = int(de.get("tris", ce.get("tris", 0)))
        for key in["lod1_file", "lod1_tris", "lod2_file", "lod2_tris"]:
            if de.has(key):
                ce[key] = de[key]
            else:
                ce.erase(key)
    var keep_paths:Dictionary ={}
    for cell in _destroyed_chunks.keys():
        var de2:Dictionary = _destroyed_chunks[cell]
        for key in["file", "lod1_file", "lod2_file"]:
            var p:= str(de2.get(key, ""))
            if p != "":
                keep_paths[p] = true
    for p in _cache.keys():
        if not keep_paths.has(p):
            _cache.erase(p)
    _prewarm_paths.clear()
    _planned_lods.clear()
    destroyed_mode = true
    _needs_refresh = true
    refresh_now()
    active_changed.emit(get_stats())
    return true
func restore_original() -> bool:
    if not destroyed_mode:
        return false
    for cell in _active.keys():
        _remove_visual(cell)
    _active.clear()
    _pending.clear()
    _failed.clear()
    _cache.clear()
    _prewarm_paths.clear()
    _planned_lods.clear()
    for cell in chunks.keys():
        var oe = _original_chunks.get(cell, null)
        if oe == null:
            continue
        var ce:Dictionary = chunks[cell]
        ce["file"] = str(oe.get("file", ""))
        ce["tris"] = int(oe.get("tris", 0))
        for key in["lod1_file", "lod1_tris", "lod2_file", "lod2_tris"]:
            if oe.has(key):
                ce[key] = oe[key]
            else:
                ce.erase(key)
    destroyed_mode = false
    _needs_refresh = true
    refresh_now()
    active_changed.emit(get_stats())
    return true
func _evict_cache() -> void:
    if _cache.size() <= cache_limit:
        return
    var keep:= _keep_paths()
    var candidates:Array =[]
    for path in _cache.keys():
        if not keep.has(path):
            candidates.append(path)
    candidates.sort_custom(func(a, b):return int(_lru.get(a, 0)) < int(_lru.get(b, 0)))
    for path in candidates:
        if _cache.size() <= cache_limit:
            break
        _cache.erase(path)
        _lru.erase(path)
        total_cache_evictions += 1
func get_active_cell_count() -> int:
    return _active.size()
func get_active_lod_count(lod:int) -> int:
    var n:= 0
    for rec in _active.values():
        if int(rec.get("lod", 0)) == lod:
            n += 1
    return n
func get_active_lod0_count() -> int:
    return get_active_lod_count(0)
func get_active_lod1_count() -> int:
    return get_active_lod_count(1)
func get_active_lod2_count() -> int:
    return get_active_lod_count(2)
func get_active_chunk_tris() -> int:
    var total:= 0
    for rec in _active.values():
        total += int(rec.get("tris", 0))
    return total
func get_active_triangles() -> int:
    return base_tris + get_active_chunk_tris()
func get_base_triangles() -> int:
    return base_tris
func get_pending_count() -> int:
    return _pending.size()
func get_cached_resource_count() -> int:
    return _cache.size()
func get_loaded_cell_count() -> int:
    return _collider_done.size()
func get_collision_tris() -> int:
    return total_collision_tris
func get_collider_count() -> int:
    return _colliders.size()
func get_visible_radius() -> int:
    return visible_radius
func get_center_cell() -> Vector2i:
    return _center
func is_world_cell_loaded(world_pos:Vector3) -> bool:
    return _active.has(_cell_of(world_pos))
func is_world_in_collider_footprint(world_pos:Vector3) -> bool:
    return _colliders.has(_cell_of(world_pos))
func get_active_cells() -> Array:
    return _active.keys()
func get_collider_cells() -> Array:
    return _colliders.keys()
func is_spawn_offset_loaded(offset_px:Vector2) -> bool:
    if follow_target == null:
        return true
    var w:= follow_target.global_position + Vector3(offset_px.x * 0.025, 0.0, offset_px.y * 0.025)
    return _active.has(_cell_of(w))
func _hook_spawn_filter() -> void:
    var tree:= get_tree()
    if tree == null:
        return
    var scene:= tree.current_scene
    if scene == null or not scene.has_method("_ensure_battle"):
        return
    var battle = scene.get("battle")
    if battle == null:
        return
    var rules = battle.get("rules")
    if rules == null or rules.get("spawn_offset_loaded") == null:
        return
    var cur = rules.get("spawn_offset_loaded")
    if cur is Callable and(cur as Callable).is_valid():
        return
    rules.set("spawn_offset_loaded", Callable(self, "is_spawn_offset_loaded"))
    print("ChunkManager:spawn loaded-cell filter installed on GameRules(ring spawns stay in active chunks)")
func _fix_base_collision() -> void:
    var parent:= get_parent()
    if parent == null:
        return
    var body:= parent.get_node_or_null("BaseCollision") as StaticBody3D
    if body == null:
        return
    var cs:CollisionShape3D = null
    for child in body.get_children():
        if child is CollisionShape3D:
            cs = child
            break
    if cs == null or not(cs.shape is ConcavePolygonShape3D):
        return
    var shape:= cs.shape as ConcavePolygonShape3D
    var faces:= shape.get_faces()
    if faces.is_empty():
        return
    var aabb:= WorldCollisionScript.faces_aabb(faces)
    if aabb.position.y > -100.0:
        return
    var path:= str(manifest.get("base_collision", "res://assets/collision/base.bin"))
    var fixed:= WorldCollisionScript.read_faces(path)
    if fixed.is_empty():
        return
    var new_shape:= ConcavePolygonShape3D.new()
    new_shape.backface_collision = true
    new_shape.set_faces(fixed)
    cs.shape = new_shape
    body.set_meta("coords", "godot_world")
    print("ChunkManager:converted legacy Blender-space base collision(%d tris, y %.1f..%.1f -> %.1f..%.1f)" %[
        faces.size() / 3, aabb.position.y, aabb.end.y, WorldCollisionScript.faces_aabb(fixed).position.y, WorldCollisionScript.faces_aabb(fixed).end.y
    ])
func get_stats() -> Dictionary:
    var total:= chunks.size()
    var cached_chunks:= 0
    var center_cell:= _cell_of(follow_target.global_position) if follow_target != null else _center
    var need:= 0
    for dy in range(- load_radius, load_radius + 1):
        for dx in range(- load_radius, load_radius + 1):
            var cell:= Vector2i(center_cell.x + dx, center_cell.y + dy)
            if not chunks.has(cell):
                continue
            need += 1
            var e:Dictionary = chunks[cell]
            if _cache.has(_path_for_lod(e, int(_planned_lods.get(cell, _desired_lod(cell, e))))):
                cached_chunks += 1
    return{
        "active_cells":_active.size(),
        "lod0":get_active_lod0_count(),
        "lod1":get_active_lod1_count(),
        "lod2":get_active_lod2_count(),
        "chunk_tris":get_active_chunk_tris(),
        "base_tris":base_tris,
        "active_tris":get_active_triangles(),
        "pending":_pending.size(),
        "cached":_cache.size(),
        "colliders":_colliders.size(),
        "collision_tris":total_collision_tris,
        "visible_radius":visible_radius,
        "load_radius":load_radius,
        "center_cell":[center_cell.x, center_cell.y],
        "preload_ready":cached_chunks,
        "preload_need":need,
        "total_cells":total,
        "fallback_loads":_fallback_loads,
        "sync_warm_loads":_sync_warm_loads,
        "evictions":total_cache_evictions,
    }
func get_debug_line() -> String:
    var s:= get_stats()
    return "24m chunks:active=%d(L0 %d / L1 %d / L2 %d) tris=%d base=%d pending=%d cached=%d preload=%d/%d colliders=%d" %[
        s["active_cells"], s["lod0"], s["lod1"], s["lod2"], s["active_tris"], s["base_tris"], s["pending"], s["cached"],
        s["preload_ready"], s["preload_need"], s["colliders"]
    ]
