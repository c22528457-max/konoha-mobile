extends RefCounted
var x_min:= 0.0
var y_min:= 0.0
var cell:= 2.0
var width:= 0
var height:= 0
var heights:= PackedFloat32Array()
var surfaces:= PackedByteArray()
var surface_loaded:= false
var fallback:= -20.0
var loaded:= false
func load_from_manifest(t:Dictionary) -> bool:
    if t == null or t.is_empty():
        push_error("Terrain:manifest 缺少 terrain 数据")
        return false
    x_min = float(t.get("x_min", 0.0))
    y_min = float(t.get("y_min", 0.0))
    cell = float(t.get("cell", 2.0))
    width = int(t.get("width", 0))
    height = int(t.get("height", 0))
    fallback = float(t.get("fallback", -20.0))
    var path:= "res://assets/" + str(t.get("file", "terrain/ground_height.bin"))
    var json_path:= path.get_basename() + ".json"
    if FileAccess.file_exists(json_path):
        var txt:= FileAccess.get_file_as_string(json_path)
        var parsed = JSON.parse_string(txt) if txt != "" else null
        if parsed is Array:
            var arr:= PackedFloat32Array()
            arr.resize(parsed.size())
            for i in range(parsed.size()):
                arr[i] = float(parsed[i])
            heights = arr
        else:
            push_error("Terrain:高度场 JSON 解析失败 " + json_path)
            return false
    else:
        var bytes:= FileAccess.get_file_as_bytes(path)
        if bytes.is_empty():
            push_error("Terrain:无法读取高度场 " + path)
            return false
        heights = bytes.to_float32_array()
    if heights.size() != width * height:
        push_error("Terrain:高度点数量不匹配 %d != %d*%d" %[heights.size(), width, height])
        return false
    var surface_path:= "res://assets/" + str(t.get("surface_file", "terrain/ground_surface.json"))
    if FileAccess.file_exists(surface_path):
        var stxt2:= FileAccess.get_file_as_string(surface_path)
        var sparsed = JSON.parse_string(stxt2) if stxt2 != "" else null
        if sparsed is Array and sparsed.size() == width * height:
            var ba:= PackedByteArray()
            ba.resize(sparsed.size())
            for si in range(sparsed.size()):
                ba[si] = int(sparsed[si]) & 255
            surfaces = ba
            surface_loaded = true
    loaded = true
    return true
func _height_index(ix:int, iy:int) -> float:
    ix = clampi(ix, 0, width - 1)
    iy = clampi(iy, 0, height - 1)
    return heights[iy * width + ix]
func _terrain_height_only(gx:float, gz:float) -> float:
    var by:= - gz
    var fx:=(gx - x_min) / cell
    var fy:=(by - y_min) / cell
    var x0:= clampi(int(floor(fx)), 0, width - 1)
    var y0:= clampi(int(floor(fy)), 0, height - 1)
    var x1:= mini(x0 + 1, width - 1)
    var y1:= mini(y0 + 1, height - 1)
    var tx:= clampf(fx - float(x0), 0.0, 1.0)
    var ty:= clampf(fy - float(y0), 0.0, 1.0)
    var a:= lerpf(_height_index(x0, y0), _height_index(x1, y0), tx)
    var b:= lerpf(_height_index(x0, y1), _height_index(x1, y1), tx)
    return lerpf(a, b, ty)
func _bridge_height(gx:float, gz:float) -> float:
    # 桥面是额外的可行走平面；地形高度场在桥下仍保持原样（修好了两座桥头的衔接）。
    var decks:Array =[
        [-220.0, 143.0, -180.0, 155.0, -15.86],
        [-267.0, 253.0, -241.0, 281.0, -22.53],
    ]
    for d in decks:
        if gx >= float(d[0]) and gx <= float(d[2]) and gz >= float(d[1]) and gz <= float(d[3]):
            var edge:= minf(minf(gx - float(d[0]), float(d[2]) - gx), minf(gz - float(d[1]), float(d[3]) - gz))
            var base_h:= _terrain_height_only(gx, gz)
            if edge < 1.2:
                return lerpf(base_h, float(d[4]), clampf(edge / 1.2, 0.0, 1.0))
            return float(d[4])
    return -1.0e9
func height_at_godot(gx:float, gz:float) -> float:
    if not loaded:
        return 0.0
    var base_h:= _terrain_height_only(gx, gz)
    var deck_h:= _bridge_height(gx, gz)
    if deck_h > -1.0e8:
        return maxf(base_h, deck_h)
    return base_h
func gradient_at_godot(gx:float, gz:float) -> Vector2:
    var e:= 0.75
    var dx:=(height_at_godot(gx + e, gz) - height_at_godot(gx - e, gz)) /(2.0 * e)
    var dz:=(height_at_godot(gx, gz + e) - height_at_godot(gx, gz - e)) /(2.0 * e)
    return Vector2(dx, dz)
func surface_at_godot(gx:float, gz:float) -> String:
    if not surface_loaded:
        return "stone"
    var by:= - gz
    var ix:= clampi(int(floor((gx - x_min) / cell)), 0, width - 1)
    var iy:= clampi(int(floor((by - y_min) / cell)), 0, height - 1)
    var code:= int(surfaces[iy * width + ix])
    if code == 1:
        return "gravel"
    if code == 2:
        return "grass"
    return "stone"
func blender_xy_to_godot(bx:float, by:float) -> Vector3:
    return Vector3(bx, 0.0, - by)
