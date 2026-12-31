extends Node3D
const TreeCollisionScript = preload("res://scripts/tree_collision.gd")
var player:Node3D
var terrain:KonohaTerrain
var detail_material:Material
var fast_material:Material
var tree_lod0:= 10.0
var tree_lod1:= 22.0
var tree_view:= 43.0
var shadows_enabled:= true
var detail_enabled:= true
var _nodes:Array[MeshInstance3D] =[]
var _origins:= PackedVector3Array()
var _scales:= PackedFloat32Array()
var _tree_ids:= PackedInt32Array()
var _lods:= PackedByteArray()
var _collision
var _mesh_lods:Array =[]
var _mesh_tris:Array =[]
var _mesh_count:= 0
var _ready_loaded:= false
var _timer:= 0.0
var _last_pos:= Vector3(99999, 0, 99999)
var _stats:={"visible":0, "lod0":0, "lod1":0, "lod2":0, "tris":0, "total":0, "loaded":false}
var _update_count:= 0
func setup(p_player:Node3D, p_terrain:KonohaTerrain, p_detail:Material, p_fast:Material, trees_manifest_path:String) -> bool:
    player = p_player
    terrain = p_terrain
    detail_material = p_detail
    fast_material = p_fast
    name = "OriginalTrees"
    if not FileAccess.file_exists(trees_manifest_path):
        push_warning("OriginalTrees:missing %s" % trees_manifest_path)
        return false
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(trees_manifest_path))
    if not(parsed is Dictionary):
        push_warning("OriginalTrees:invalid trees.json")
        return false
    var data:Dictionary = parsed
    var meshes:Array = data.get("meshes", [])
    _mesh_lods.clear()
    _mesh_tris.clear()
    _mesh_count = meshes.size()
    for mi in meshes:
        var lod_meshes:Array =[]
        var lod_tris:Array =[]
        var files:Array = mi.get("files", [])
        var tris:Array = mi.get("tris", [])
        for lod in 3:
            var mesh:Mesh = null
            if lod < files.size():
                var path:= str(files[lod])
                if ResourceLoader.exists(path):
                    var res = load(path)
                    if res is PackedScene:
                        var inst:Node =(res as PackedScene).instantiate()
                        var found:= _find_first_mesh(inst)
                        if found != null:
                            mesh = found.mesh
                        inst.free()
            lod_meshes.append(mesh)
            lod_tris.append(int(tris[lod]) if lod < tris.size() else 0)
        _mesh_lods.append(lod_meshes)
        _mesh_tris.append(lod_tris)
    var trees:Array = data.get("trees", [])
    _nodes.clear()
    _origins.clear()
    _scales.clear()
    _tree_ids.clear()
    _lods.clear()
    for idx in trees.size():
        var t:Dictionary = trees[idx]
        var m:Array = t.get("m", [])
        if m.size() < 12:
            continue
        var tid:= int(t.get("t", 0))
        if tid < 0 or tid >= _mesh_lods.size():
            continue
        var mats:Array = _mesh_lods[tid]
        if mats.size() == 0 or mats[0] == null:
            continue
        var node:= MeshInstance3D.new()
        node.name = "T_%d" % idx
        node.mesh = mats[0]
        node.material_override = detail_material
        node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows_enabled else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
        node.extra_cull_margin = 0.8
        var basis:= Basis(
            Vector3(float(m[0]), float(m[1]), float(m[2])),
            Vector3(float(m[3]), float(m[4]), float(m[5])),
            Vector3(float(m[6]), float(m[7]), float(m[8])))
        var origin:= Vector3(float(m[9]), float(m[10]), float(m[11]))
        node.transform = Transform3D(basis, origin)
        node.visible = false
        add_child(node)
        _nodes.append(node)
        _origins.append(origin)
        var sx:= Vector3(float(m[0]), float(m[1]), float(m[2])).length()
        var sz:= Vector3(float(m[6]), float(m[7]), float(m[8])).length()
        _scales.append((sx + sz) * 0.5)
        _tree_ids.append(tid)
        _lods.append(0)
    _ready_loaded = true
    _stats["total"] = _nodes.size()
    _stats["loaded"] = true
    _timer = 0.0
    _last_pos = Vector3(99999, 0, 99999)
    _update_visible(true)
    if _collision == null or not is_instance_valid(_collision):
        _collision = TreeCollisionScript.new()
        _collision.name = "TreeCollision"
        add_child(_collision)
    _collision.setup(self, player, terrain)
    print("OriginalTrees:trunk collision " + _collision.get_debug_line())
    return true
func _find_first_mesh(root:Node) -> MeshInstance3D:
    if root is MeshInstance3D and(root as MeshInstance3D).mesh != null:
        return root
    for c in root.get_children():
        var r:= _find_first_mesh(c)
        if r != null:
            return r
    return null
func set_quality(preset:Dictionary) -> void:
    tree_lod0 = float(preset.get("tree_lod0", 10.0))
    tree_lod1 = float(preset.get("tree_lod1", 22.0))
    tree_view = float(preset.get("tree_view", 43.0))
    shadows_enabled = bool(preset.get("shadows", true))
    detail_enabled = bool(preset.get("detail", true))
    _last_pos = Vector3(99999, 0, 99999)
    _timer = 0.0
    if _ready_loaded:
        _update_visible(true)
func _process(delta:float) -> void:
    if not _ready_loaded or player == null:
        return
    _timer -= delta
    var p:= player.global_position
    var moved:= Vector2(p.x - _last_pos.x, p.z - _last_pos.z).length()
    if _timer > 0.0 and moved < 1.2:
        return
    _timer = 0.12
    _last_pos = p
    _update_visible(false)
func _update_visible(force:bool) -> void:
    if player == null:
        return
    var p:= player.global_position
    var view2:= tree_view * tree_view
    var lod0_2:= tree_lod0 * tree_lod0
    var lod1_2:= tree_lod1 * tree_lod1
    var visible:= 0
    var n0:= 0
    var n1:= 0
    var n2:= 0
    var tris:= 0
    for i in _nodes.size():
        var node:= _nodes[i]
        var o:= _origins[i]
        var dx:= o.x - p.x
        var dz:= o.z - p.z
        var d2:= dx * dx + dz * dz
        if d2 > view2:
            if node.visible:
                node.visible = false
            continue
        var want_lod:= 0
        if d2 > lod1_2:
            want_lod = 2
        elif d2 > lod0_2:
            want_lod = 1
        var cur_lod:= int(_lods[i])
        var tid:= _tree_ids[i]
        var mats:Array = _mesh_lods[tid]
        if want_lod >= mats.size() or mats[want_lod] == null:
            want_lod = 0
        if force or cur_lod != want_lod:
            node.mesh = mats[want_lod]
            _lods[i] = want_lod
            var want_mat:Material = detail_material if want_lod <= 1 and detail_enabled else fast_material
            if want_mat != null:
                node.material_override = want_mat
        if not node.visible:
            node.visible = true
        node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if(shadows_enabled and want_lod <= 1) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        visible += 1
        if want_lod == 0:
            n0 += 1
        elif want_lod == 1:
            n1 += 1
        else:
            n2 += 1
        var lt:Array = _mesh_tris[tid]
        if want_lod < lt.size():
            tris += int(lt[want_lod])
    _stats ={"visible":visible, "lod0":n0, "lod1":n1, "lod2":n2, "tris":tris, "total":_nodes.size(), "loaded":true}
    _update_count += 1
func get_visible_tris() -> int:
    return int(_stats["tris"])
func get_tree_count() -> int:
    return _origins.size()
func get_tree_origin(i:int) -> Vector3:
    return _origins[i]
func get_tree_horizontal_scale(i:int) -> float:
    return _scales[i] if i < _scales.size() else 1.0
func get_tree_id(i:int) -> int:
    return _tree_ids[i] if i < _tree_ids.size() else -1
func get_tree_collision():
    return _collision
func get_stats() -> Dictionary:
    return _stats.duplicate()
func get_debug_line() -> String:
    return "trees:visible=%d(L0 %d / L1 %d / L2 %d) tris=%d total=%d" %[
        _stats["visible"], _stats["lod0"], _stats["lod1"], _stats["lod2"], _stats["tris"], _stats["total"]
    ]
