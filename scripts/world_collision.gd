extends RefCounted
static func read_faces(path:String, origin_godot:Vector3 = Vector3.ZERO) -> PackedVector3Array:
    var out:= PackedVector3Array()
    if path == "" or not FileAccess.file_exists(path):
        return out
    var bytes:= FileAccess.get_file_as_bytes(path)
    if bytes.size() < 8:
        return out
    var nfloats:= int(bytes.decode_u32(0))
    var arr:= bytes.slice(4).to_float32_array()
    nfloats = mini(nfloats, arr.size())
    var nverts:= nfloats / 3
    var ntri:= nverts / 3
    out.resize(ntri * 3)
    for i in ntri * 3:
        var bx:= arr[i * 3]
        var by:= arr[i * 3 + 1]
        var bz:= arr[i * 3 + 2]
        out[i] = Vector3(origin_godot.x + bx, origin_godot.y + bz, origin_godot.z - by)
    return out
static func faces_aabb(faces:PackedVector3Array) -> AABB:
    if faces.is_empty():
        return AABB()
    var mn:= faces[0]
    var mx:= faces[0]
    for i in range(1, faces.size()):
        var v:= faces[i]
        mn.x = minf(mn.x, v.x)
        mn.y = minf(mn.y, v.y)
        mn.z = minf(mn.z, v.z)
        mx.x = maxf(mx.x, v.x)
        mx.y = maxf(mx.y, v.y)
        mx.z = maxf(mx.z, v.z)
    return AABB(mn, mx - mn)
