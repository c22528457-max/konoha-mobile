class_name KonohaTerrain
extends RefCounted
var nx:= 0
var ny:= 0
var min_x:= 0.0
var min_y:= 0.0
var max_x:= 0.0
var max_y:= 0.0
var step:= 2.0
var fallback:= -20.0
var heights:= PackedFloat32Array()
var surface_types:= PackedByteArray()
var has_surface:= false
var min_height:= 0.0
var max_height:= 0.0
var loaded:= false
var surface_names:=["stone", "gravel", "grass", "wood"]
func load_from_manifest(manifest:Dictionary) -> bool:
    var t:Dictionary = manifest.get("terrain", {})
    if t.is_empty():
        push_error("Terrain:manifest has no terrain block")
        return false
    nx = int(t.get("nx", 0))
    ny = int(t.get("ny", 0))
    min_x = float(t.get("min_x", 0.0))
    min_y = float(t.get("min_y", 0.0))
    step = float(t.get("step", 2.0))
    fallback = float(t.get("fallback", -20.0))
    max_x = min_x + float(nx - 1) * step
    max_y = min_y + float(ny - 1) * step
    var path:= str(t.get("file", "res://assets/terrain/ground_height.json"))
    var p:= _read_json(path)
    if p.is_empty():
        push_error("Terrain:failed to read %s" % path)
        return false
    nx = int(p.get("nx", nx))
    ny = int(p.get("ny", ny))
    min_x = float(p.get("min_x", min_x))
    min_y = float(p.get("min_y", min_y))
    step = float(p.get("step", step))
    fallback = float(p.get("fallback", fallback))
    max_x = min_x + float(nx - 1) * step
    max_y = min_y + float(ny - 1) * step
    var vals:Array = p.get("values", [])
    heights.resize(nx * ny)
    min_height = 1000000000.0
    max_height = -1000000000.0
    for i in range(mini(vals.size(), heights.size())):
        var h:= float(vals[i])
        heights[i] = h
        min_height = minf(min_height, h)
        max_height = maxf(max_height, h)
    if heights.size() > 0 and min_height > max_height:
        min_height = fallback
        max_height = fallback
    has_surface = false
    var sp:= str(t.get("surface_file", ""))
    if sp != "":
        var s:= _read_json(sp)
        var sv:Array = s.get("values", [])
        if sv.size() == nx * ny:
            surface_types.resize(sv.size())
            for i in sv.size():
                surface_types[i] = clampi(int(sv[i]), 0, 255)
            has_surface = true
    loaded = heights.size() == nx * ny and nx > 1 and ny > 1
    return loaded
func _read_json(path:String) -> Dictionary:
    if not FileAccess.file_exists(path):
        push_warning("Terrain:missing %s" % path)
        return{}
    var txt:= FileAccess.get_file_as_string(path)
    if txt.is_empty():
        return{}
    var parsed = JSON.parse_string(txt)
    if parsed is Dictionary:
        return parsed
    push_warning("Terrain:invalid JSON %s" % path)
    return{}
func _grid_coords(gx:float, gz:float) -> Vector2:
    var bx:= gx
    var by:= - gz
    return Vector2((bx - min_x) / step, (by - min_y) / step)
func height_at_godot(gx:float, gz:float) -> float:
    if not loaded:
        return fallback
    var g:= _grid_coords(gx, gz)
    var fx:= clampf(g.x, 0.0, float(nx - 1))
    var fy:= clampf(g.y, 0.0, float(ny - 1))
    var ix:= mini(int(floor(fx)), nx - 2)
    var iy:= mini(int(floor(fy)), ny - 2)
    var tx:= fx - float(ix)
    var ty:= fy - float(iy)
    var i00:= iy * nx + ix
    var h00:= heights[i00]
    var h10:= heights[i00 + 1]
    var h01:= heights[i00 + nx]
    var h11:= heights[i00 + nx + 1]
    var h0:= lerpf(h00, h10, tx)
    var h1:= lerpf(h01, h11, tx)
    return lerpf(h0, h1, ty)
func height_at_blender(bx:float, by:float) -> float:
    return height_at_godot(bx, - by)
func height_at_v3(pos:Vector3) -> float:
    return height_at_godot(pos.x, pos.z)
func is_inside(gx:float, gz:float) -> bool:
    return gx >= min_x and gx <= max_x and gz >= - max_y and gz <= - min_y
func surface_at_godot(gx:float, gz:float) -> String:
    if not has_surface:
        var h:= height_at_godot(gx, gz)
        return "grass" if h > -17.0 else "stone"
    var g:= _grid_coords(gx, gz)
    var ix:= clampi(int(round(g.x)), 0, nx - 1)
    var iy:= clampi(int(round(g.y)), 0, ny - 1)
    var idx:= iy * nx + ix
    if idx < 0 or idx >= surface_types.size():
        return "stone"
    var t:= surface_types[idx]
    return surface_names[t] if t < surface_names.size() else "stone"
func slope_at_godot(gx:float, gz:float) -> float:
    if not loaded:
        return 0.0
    var e:= return_step()
    var hx:= height_at_godot(gx + e, gz) - height_at_godot(gx - e, gz)
    var hz:= height_at_godot(gx, gz + e) - height_at_godot(gx, gz - e)
    return Vector2(hx, hz).length() /(2.0 * e)
func return_step() -> float:
    return 0.75 if step > 1.0 else step
