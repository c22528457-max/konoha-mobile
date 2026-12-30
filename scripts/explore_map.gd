extends Node3D
signal zone_changed(zone_id:String)
const META_PATH:= "res://assets/maps/hokage_rock/meta.json"
const DEFAULT_OFFSET:= Vector3(2000.0, 0.0, 0.0)
const HOKAGE_CAM_MIN:= 4.5
const HOKAGE_CAM_MAX:= 24.0
var player:Node3D
var camera_rig
var chunk_manager
var trees
var village_terrain:KonohaTerrain
var zone_root:Node3D
var zone_terrain:KonohaTerrain
var meta:Dictionary ={}
var loaded:= false
var active:= false
var missing_reason:= ""
var offset:= DEFAULT_OFFSET
var visual_meshes:Array[MeshInstance3D] =[]
var visual_root:Node3D
var rock_body:StaticBody3D
var ground_body:StaticBody3D
var total_tris:= 0
var collision_tris:= 0
var glb_bytes:= 0
var material:StandardMaterial3D
var _v_pos:= Vector3.ZERO
var _v_yaw:= 0.0
var _v_bounds_min:= Vector2.ZERO
var _v_bounds_max:= Vector2.ZERO
var _v_has_bounds:= false
var _v_terrain:KonohaTerrain
var _v_cam_yaw:= 0.0
var _v_cam_pitch:= 45.0
var _v_cam_dist:= 15.0
var _v_cam_home_yaw:= 0.0
var _v_cam_home_pitch:= 45.0
var _v_cam_home_dist:= 15.0
var _v_cam_min:= 5.5
var _v_cam_max:= 28.0
var _v_chunk_processing:= true
var _v_trees_processing:= true
func _ready() -> void:
    name = "ExploreMapZone"
    zone_root = Node3D.new()
    zone_root.name = "HokageZone"
    zone_root.visible = false
    add_child(zone_root)
func setup(p_player:Node3D, p_camera, p_chunk_manager, p_trees, p_village_terrain:KonohaTerrain) -> void:
    player = p_player
    camera_rig = p_camera
    chunk_manager = p_chunk_manager
    trees = p_trees
    village_terrain = p_village_terrain
func is_in_hokage() -> bool:
    return active
func ensure_loaded() -> bool:
    if loaded:
        return true
    if missing_reason != "":
        return false
    if zone_root == null:
        zone_root = Node3D.new()
        zone_root.name = "HokageZone"
        zone_root.visible = false
        add_child(zone_root)
    meta = _read_json(META_PATH)
    if meta.is_empty():
        missing_reason = "meta.json missing"
        return false
    var off:Array = meta.get("zone_offset", [DEFAULT_OFFSET.x, DEFAULT_OFFSET.y, DEFAULT_OFFSET.z])
    if off.size() >= 3:
        offset = Vector3(float(off[0]), float(off[1]), float(off[2]))
    zone_root.position = offset
    var glb_path:= str(meta.get("glb", "res://assets/maps/hokage_rock/hokage_rock.glb"))
    if not ResourceLoader.exists(glb_path):
        missing_reason = "GLB missing:" + glb_path
        return false
    var glb_bytes_now:= FileAccess.get_file_as_bytes(glb_path).size() if FileAccess.file_exists(glb_path) else 0
    glb_bytes = glb_bytes_now
    var res = load(glb_path)
    if not(res is PackedScene):
        missing_reason = "GLB is not a PackedScene:" + glb_path
        return false
    visual_root =(res as PackedScene).instantiate() as Node3D
    if visual_root == null:
        missing_reason = "GLB root is not Node3D"
        return false
    visual_root.name = "HokageRockVisual"
    zone_root.add_child(visual_root)
    _prepare_visual(visual_root)
    for extra_path in meta.get("extra_glbs", []):
        var ep:= str(extra_path)
        if not ResourceLoader.exists(ep):
            push_warning("[ExploreMap] extra GLB missing:%s" % ep)
            continue
        var eres = load(ep)
        if not(eres is PackedScene):
            continue
        var enode:=(eres as PackedScene).instantiate() as Node3D
        if enode == null:
            continue
        enode.name = "HokageExtra_" + ep.get_file().get_basename()
        zone_root.add_child(enode)
        _prepare_visual(enode, false)
    var hf_path:= str(meta.get("heightfield", "res://assets/maps/hokage_rock/heightfield.json"))
    var hf:= _read_json(hf_path)
    if hf.is_empty():
        missing_reason = "heightfield missing:" + hf_path
        zone_root.remove_child(visual_root)
        visual_root.queue_free()
        return false
    zone_terrain = _build_terrain(hf)
    if zone_terrain == null or not zone_terrain.loaded:
        missing_reason = "heightfield invalid"
        zone_root.remove_child(visual_root)
        visual_root.queue_free()
        return false
    _build_ground_collider(hf)
    _build_rock_collider(str(meta.get("collision_glb", "")))
    loaded = true
    print("[ExploreMap] loaded hokage zone:tris=%d collision_tris=%d glb=%.2fMB meshes=%d" %[total_tris, collision_tris, float(glb_bytes) / 1048576.0, visual_meshes.size()])
    return true
func _read_json(path:String) -> Dictionary:
    if path == "" or not FileAccess.file_exists(path):
        return{}
    var txt:= FileAccess.get_file_as_string(path)
    if txt.is_empty():
        return{}
    var parsed = JSON.parse_string(txt)
    return parsed if parsed is Dictionary else{}
func _prepare_visual(root:Node3D, reset:bool = true) -> void:
    if reset:
        visual_meshes.clear()
        total_tris = 0
    if material == null:
        material = StandardMaterial3D.new()
        material.resource_name = "RoamVertexColor"
        material.vertex_color_use_as_albedo = true
        material.vertex_color_is_srgb = false
        material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
        material.roughness = 0.94
        material.metallic = 0.0
        material.metallic_specular = 0.18
        material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
        material.cull_mode = BaseMaterial3D.CULL_BACK
    for node in root.find_children("*", "MeshInstance3D", true, false):
        var mi:= node as MeshInstance3D
        if mi.mesh == null:
            continue
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
        mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        mi.extra_cull_margin = 8.0
        var has_color:= false
        for s in mi.mesh.get_surface_count():
            var arrays:= mi.mesh.surface_get_arrays(s)
            if arrays.size() > Mesh.ARRAY_COLOR and arrays[Mesh.ARRAY_COLOR] != null:
                has_color = true
            if arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null:
                total_tris +=(arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
            elif arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] != null:
                total_tris +=(arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
        mi.material_override = material if has_color else null
        if has_color:
            visual_meshes.append(mi)
        elif mi.mesh.surface_get_material(0) is BaseMaterial3D:
            for s in mi.mesh.get_surface_count():
                var m = mi.mesh.surface_get_material(s)
                if m is BaseMaterial3D:
                    var d:=(m as BaseMaterial3D).duplicate() as BaseMaterial3D
                    d.roughness = 0.92
                    d.metallic = 0.0
                    mi.set_surface_override_material(s, d)
            visual_meshes.append(mi)
func _build_terrain(hf:Dictionary) -> KonohaTerrain:
    var t:= KonohaTerrain.new()
    t.nx = int(hf.get("nx", 0))
    t.ny = int(hf.get("ny", 0))
    if t.nx < 2 or t.ny < 2:
        return null
    t.min_x = offset.x + float(hf.get("min_x", 0.0))
    t.min_y = float(hf.get("min_y", 0.0))
    t.step = float(hf.get("step", 2.0))
    t.fallback = float(hf.get("fallback", -20.0))
    t.max_x = t.min_x + float(t.nx - 1) * t.step
    t.max_y = t.min_y + float(t.ny - 1) * t.step
    var vals:Array = hf.get("values", [])
    t.heights.resize(t.nx * t.ny)
    t.min_height = 1000000000.0
    t.max_height = -1000000000.0
    for i in range(mini(vals.size(), t.heights.size())):
        var h:= float(vals[i])
        t.heights[i] = h
        t.min_height = minf(t.min_height, h)
        t.max_height = maxf(t.max_height, h)
    if t.min_height > t.max_height:
        t.min_height = t.fallback
        t.max_height = t.fallback
    t.has_surface = false
    t.loaded = vals.size() >= t.nx * t.ny
    return t
func _build_ground_collider(hf:Dictionary) -> void:
    if zone_terrain == null or not zone_terrain.loaded:
        return
    var nx:= zone_terrain.nx
    var ny:= zone_terrain.ny
    var shape:= HeightMapShape3D.new()
    shape.map_width = nx
    shape.map_depth = ny
    var data:= PackedFloat32Array()
    data.resize(nx * ny)
    for r in ny:
        var src_row:= ny - 1 - r
        for ix in nx:
            data[r * nx + ix] = zone_terrain.heights[src_row * nx + ix]
    shape.map_data = data
    var center_x:= offset.x + float(hf.get("min_x", 0.0)) + float(nx - 1) * zone_terrain.step * 0.5
    var center_z:= -(float(hf.get("min_y", 0.0)) + float(ny - 1) * zone_terrain.step * 0.5)
    ground_body = StaticBody3D.new()
    ground_body.name = "HokageGroundCollider"
    ground_body.collision_layer = 2
    ground_body.collision_mask = 0
    var cs:= CollisionShape3D.new()
    cs.name = "GroundHeightMap"
    cs.shape = shape
    cs.position = Vector3(center_x - offset.x, -0.15, center_z)
    cs.scale = Vector3(zone_terrain.step, 1.0, zone_terrain.step)
    ground_body.add_child(cs)
    zone_root.add_child(ground_body)
func _build_rock_collider(path:String) -> void:
    if path == "" or not ResourceLoader.exists(path):
        push_warning("[ExploreMap] rock collision GLB missing:%s(ground collision still active)" % path)
        return
    var res = load(path)
    if not(res is PackedScene):
        return
    var inst:=(res as PackedScene).instantiate() as Node3D
    if inst == null:
        return
    inst.name = "HokageCollisionSource"
    zone_root.add_child(inst)
    inst.visible = false
    var inv:= zone_root.global_transform.affine_inverse() if zone_root.is_inside_tree() else zone_root.transform.affine_inverse()
    var faces:= PackedVector3Array()
    var tris:= 0
    var mesh_nodes:Array = inst.find_children("*", "MeshInstance3D", true, false)
    if inst is MeshInstance3D:
        mesh_nodes.append(inst)
    for node in mesh_nodes:
        var mi:= node as MeshInstance3D
        if mi.mesh == null:
            continue
        var xf:Transform3D = inv * mi.global_transform if mi.is_inside_tree() else inv * mi.transform
        for s in mi.mesh.get_surface_count():
            var arrays:= mi.mesh.surface_get_arrays(s)
            if arrays.size() <= Mesh.ARRAY_VERTEX or arrays[Mesh.ARRAY_VERTEX] == null:
                continue
            var verts:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
            var idx = arrays[Mesh.ARRAY_INDEX] if arrays.size() > Mesh.ARRAY_INDEX else null
            if idx != null and idx.size() >= 3:
                for i in range(0, idx.size(), 3):
                    faces.append(xf * verts[idx[i]])
                    faces.append(xf * verts[idx[i + 1]])
                    faces.append(xf * verts[idx[i + 2]])
                tris += idx.size() / 3
            else:
                for i in range(0, verts.size() - 2, 3):
                    faces.append(xf * verts[i])
                    faces.append(xf * verts[i + 1])
                    faces.append(xf * verts[i + 2])
                tris +=(verts.size() / 3) as int
    zone_root.remove_child(inst)
    inst.queue_free()
    if faces.size() < 3:
        return
    var shape:= ConcavePolygonShape3D.new()
    shape.backface_collision = true
    shape.set_faces(faces)
    rock_body = StaticBody3D.new()
    rock_body.name = "HokageRockCollider"
    rock_body.collision_layer = 2
    rock_body.collision_mask = 0
    var cs:= CollisionShape3D.new()
    cs.name = "RockConcave"
    cs.shape = shape
    rock_body.add_child(cs)
    zone_root.add_child(rock_body)
    collision_tris = tris
func enter() -> bool:
    if active:
        return true
    if player == null or not is_instance_valid(player):
        return false
    if not ensure_loaded():
        return false
    _v_pos = player.global_position
    var cy = player.get("current_yaw")
    _v_yaw = float(cy) if cy != null else 0.0
    if player is CharacterBody3D:
        (player as CharacterBody3D).velocity = Vector3.ZERO
    var bmin = player.get("bounds_min")
    var bmax = player.get("bounds_max")
    var hb = player.get("has_bounds")
    _v_bounds_min = bmin if bmin is Vector2 else Vector2.ZERO
    _v_bounds_max = bmax if bmax is Vector2 else Vector2.ZERO
    _v_has_bounds = bool(hb) if hb != null else false
    _v_terrain = village_terrain
    if camera_rig != null:
        _v_cam_yaw = camera_rig.yaw_deg
        _v_cam_pitch = camera_rig.pitch_deg
        _v_cam_dist = camera_rig.distance_target
        _v_cam_home_yaw = camera_rig.home_yaw_deg
        _v_cam_home_pitch = camera_rig.home_pitch_deg
        _v_cam_home_dist = camera_rig.home_distance
        _v_cam_min = camera_rig.min_distance
        _v_cam_max = camera_rig.max_distance
    if chunk_manager != null:
        _v_chunk_processing = chunk_manager.is_processing()
        chunk_manager.set_process(false)
    if trees != null and trees.is_inside_tree():
        _v_trees_processing = trees.is_processing()
        trees.set_process(false)
    zone_root.visible = true
    zone_root.position = offset
    if player is CharacterBody3D:
        player.terrain = zone_terrain
    if camera_rig != null:
        camera_rig.terrain = zone_terrain
    var bounds:Dictionary = meta.get("bounds_local_godot", {})
    var bl:= Vector3(float(bounds.get("min_x", -288.0)), 0.0, float(bounds.get("min_z", -58.0)))
    var br:= Vector3(float(bounds.get("max_x", 288.0)), 0.0, float(bounds.get("max_z", 62.0)))
    if player.has_method("set_bounds"):
        player.set_bounds(offset.x + bl.x, offset.z + bl.z, offset.x + br.x, offset.z + br.z)
    var spawn:Array = meta.get("spawn_local_godot", [0.0, 46.0])
    var sx:= offset.x + float(spawn[0])
    var sz:= offset.z + float(spawn[1])
    var face_yaw:= float(meta.get("face_yaw_deg", 0.0))
    if player.has_method("teleport_blender"):
        player.teleport_blender(sx, - sz, face_yaw)
    else:
        player.global_position = Vector3(sx, zone_terrain.height_at_godot(sx, sz), sz)
    if camera_rig != null:
        var cam:Dictionary = meta.get("camera", {})
        camera_rig.set_distance_limits(HOKAGE_CAM_MIN, HOKAGE_CAM_MAX)
        var cyaw:= float(cam.get("yaw_deg", 0.0))
        var cpitch:= float(cam.get("pitch_deg", 12.0))
        var cdist:= float(cam.get("distance", 11.5))
        camera_rig.set_home_view(cyaw, cpitch, cdist)
        camera_rig.set_yaw_degrees(cyaw)
        camera_rig.set_pitch_degrees(cpitch)
        camera_rig.set_distance(cdist)
        camera_rig.snap()
    active = true
    zone_changed.emit("hokage")
    print("[ExploreMap] entered hokage zone:spawn=(%.1f, %.2f, %.1f) tris=%d" %[sx, player.global_position.y, sz, total_tris])
    return true
func leave() -> void:
    if not active:
        return
    active = false
    zone_root.visible = false
    if player != null and is_instance_valid(player):
        if player is CharacterBody3D:
            (player as CharacterBody3D).velocity = Vector3.ZERO
        player.terrain = _v_terrain if _v_terrain != null else village_terrain
        if _v_has_bounds and player.has_method("set_bounds"):
            player.set_bounds(_v_bounds_min.x, _v_bounds_min.y, _v_bounds_max.x, _v_bounds_max.y)
        if player.has_method("teleport_blender"):
            player.teleport_blender(_v_pos.x, - _v_pos.z, _v_yaw)
        else:
            player.global_position = _v_pos
    if camera_rig != null:
        camera_rig.terrain = player.terrain if player != null and is_instance_valid(player) else village_terrain
        camera_rig.set_distance_limits(_v_cam_min, _v_cam_max)
        camera_rig.set_home_view(_v_cam_home_yaw, _v_cam_home_pitch, _v_cam_home_dist)
        camera_rig.set_yaw_degrees(_v_cam_yaw)
        camera_rig.set_pitch_degrees(_v_cam_pitch)
        camera_rig.set_distance(_v_cam_dist)
        camera_rig.snap()
    if chunk_manager != null:
        chunk_manager.set_process(_v_chunk_processing)
    if trees != null and is_instance_valid(trees) and trees.is_inside_tree():
        trees.set_process(_v_trees_processing)
    zone_changed.emit("village")
    print("[ExploreMap] left hokage zone -> village pos=(%.1f, %.2f, %.1f)" %[_v_pos.x, _v_pos.y, _v_pos.z])
func get_status() -> Dictionary:
    var spawn_local:Array = meta.get("spawn_local_godot", [0.0, 46.0])
    var sx:= offset.x + float(spawn_local[0])
    var sz:= offset.z + float(spawn_local[1])
    return{
        "loaded":loaded,
        "active":active,
        "missing_reason":missing_reason,
        "tris":total_tris,
        "collision_tris":collision_tris,
        "meshes":visual_meshes.size(),
        "glb_bytes":glb_bytes,
        "offset":[offset.x, offset.y, offset.z],
        "spawn_world":[sx, zone_terrain.height_at_godot(sx, sz) if zone_terrain != null else 0.0, sz],
        "height_range":[zone_terrain.min_height, zone_terrain.max_height] if zone_terrain != null else[],
        "has_rock_collider":rock_body != null,
        "has_ground_collider":ground_body != null,
    }
