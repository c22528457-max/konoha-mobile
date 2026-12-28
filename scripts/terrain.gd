extends RefCounted
var x_min:= 0.0
var y_min:= 0.0
var cell:= 2.0
var width:= 0
var height:= 0
var heights:= PackedFloat32Array()
var fallback:= -20.0
var loaded:= false
func load_from_manifest(t:Dictionary ) -> bool:
    if t == null or t.is_empty():
        push_error("Terrain:manifest 缺少 terrain 数据" )
        return false
    x_min = float(t.get("x_min", 0.0 ) )
    y_min = float(t.get("y_min", 0.0 ) )
    cell = float(t.get("cell", 2.0 ) )
    width = int(t.get("width", 0 ) )
    height = int(t.get("height", 0 ) )
    fallback = float(t.get("fallback", -20.0 ) )
    var path:= "res://assets/" + str(t.get("file", "terrain/ground_height.bin" ) )
    var json_path:= path.get_basename() + ".json"
    if FileAccess.file_exists(json_path ):
        var txt:= FileAccess.get_file_as_string(json_path )
        var parsed = JSON.parse_string(txt ) if txt != "" else null
        if parsed is Array:
            var arr:= PackedFloat32Array()
            arr.resize(parsed.size() )
            for i in range(parsed.size() ):
                arr[i ] = float(parsed[i ] )
            heights = arr
        else:
            push_error("Terrain:高度场 JSON 解析失败 " + json_path )
            return false
    else:
        var bytes:= FileAccess.get_file_as_bytes(path )
        if bytes.is_empty():
            push_error("Terrain:无法读取高度场 " + path )
            return false
        heights = bytes.to_float32_array()
    if heights.size() != width * height:
        push_error("Terrain:高度点数量不匹配 %d != %d*%d" %[heights.size(), width, height ] )
        return false
    loaded = true
    return true
func _height_index(ix:int, iy:int ) -> float:
    ix = clampi(ix, 0, width - 1 )
    iy = clampi(iy, 0, height - 1 )
    return heights[iy * width + ix ]
func height_at_godot(gx:float, gz:float ) -> float:
    if not loaded:
        return 0.0
    var by:= - gz
    var fx:=(gx - x_min ) / cell
    var fy:=(by - y_min ) / cell
    var x0:= clampi(int(floor(fx ) ), 0, width - 1 )
    var y0:= clampi(int(floor(fy ) ), 0, height - 1 )
    var x1:= mini(x0 + 1, width - 1 )
    var y1:= mini(y0 + 1, height - 1 )
    var tx:= clampf(fx - float(x0 ), 0.0, 1.0 )
    var ty:= clampf(fy - float(y0 ), 0.0, 1.0 )
    var h00:= _height_index(x0, y0 )
    var h10:= _height_index(x1, y0 )
    var h01:= _height_index(x0, y1 )
    var h11:= _height_index(x1, y1 )
    if h00 <= fallback + 0.01 or h10 <= fallback + 0.01 or h01 <= fallback + 0.01 or h11 <= fallback + 0.01:
        var vals:Array[float ] =[]
        for h in[h00, h10, h01, h11 ]:
            if h > fallback + 0.01:
                vals.append(h )
        if vals.is_empty():
            return fallback
        var s:= 0.0
        for v in vals:
            s += v
        return s / float(vals.size() )
    var a:= lerpf(h00, h10, tx )
    var b:= lerpf(h01, h11, tx )
    return lerpf(a, b, ty )
func blender_xy_to_godot(bx:float, by:float ) -> Vector3:
    return Vector3(bx, 0.0, - by )
