extends Node3D
const PAIN_KING_PATH:= "res://assets/actors/pain_king_hell.glb"
const KING_RISE_FALLBACK:= 0.95
var _to_world:Callable
var _king_scene:PackedScene = null
var _built_cache:bool = false
var _king:Node3D = null
var _king_jaw:Node3D = null
var _king_light:OmniLight3D = null
var _king_state:String = ""
var _king_t:float = 0.0
var _king_rise:float = KING_RISE_FALLBACK
var _king_hold:float = 0.0
var _king_base:Vector3 = Vector3.ZERO
var _king_scale:float = 0.92
var _rings:Array[Dictionary] =[]
var _flashes:Array[Dictionary] =[]
var _orbs:Array[Dictionary] =[]
var _preta:Node3D = null
var _preta_rings:Array[MeshInstance3D] =[]
var _preta_orbs:Array[MeshInstance3D] =[]
var _preta_orb:MeshInstance3D = null
var _preta_t:float = 0.0
var _preta_left:float = 0.0
var _preta_active:bool = false
var _preta_radius:float = 4.0
var _mat_cache:Dictionary ={}
var _torus_cache:Dictionary ={}
func setup(to_world:Callable) -> void:
    _to_world = to_world
func handle_event(skill:String, data:Dictionary) -> void:
    match skill:
        "naraka_charge":
            var center:Vector2 = data.get("center", Vector2.ZERO)
            var w:= _world(center)
            _spawn_king(w, float(data.get("duration", KING_RISE_FALLBACK)))
        "naraka_hit":
            _trigger_king_bite()
            var hc:Vector2 = data.get("center", Vector2.ZERO)
            var hw:= _world(hc)
            _spawn_ring(hw, 1.0, 4.2, 0.75, Color("#ff5130"), 0.95, 0.08)
            _spawn_flash(hw + Vector3(0, 1.2, 0), Color("#ff7a3a"), 2.6, 0.28)
        "shinra_release":
            var sp:Vector2 = data.get("pos", Vector2.ZERO)
            var sw:= _world(sp)
            var sr:= clampf(float(data.get("radius", 330.0)) * 0.025, 2.0, 12.0)
            _spawn_ring(sw, 0.8, sr, 0.62, Color("#b58cff"), 0.95, 0.1)
            _spawn_ring(sw, 0.3, sr * 0.62, 0.46, Color("#e9dcff"), 0.8, 0.05)
            _spawn_flash(sw + Vector3(0, 1.4, 0), Color("#c8b2ff"), 4.6, 0.34)
        "preta_charge":
            var pp:Vector2 = data.get("pos", Vector2.ZERO)
            _spawn_ring(_world(pp), 0.5, 2.2, 0.55, Color("#6ee7b7"), 0.65, 0.04)
        "preta_absorb_start":
            var ap:Vector2 = data.get("pos", Vector2.ZERO)
            _start_preta(_world(ap), float(data.get("duration", 3.0)), float(data.get("radius", 270.0)) * 0.025)
        "preta_pulse", "preta_drain":
            if _preta_active:
                var bp:Vector2 = data.get("pos", Vector2.ZERO)
                _preta.position = Vector3(_world(bp).x, _world(bp).y, _world(bp).z)
            if skill == "preta_drain" and _preta_active:
                var tgt:Vector2 = data.get("target", Vector2.ZERO)
                _spawn_chakra_orb(_world(tgt) + Vector3(0, 1.2, 0), _preta.position + Vector3(0, 1.35, 0), 0.42)
        "preta_absorb_ninjutsu":
            var at:Vector2 = data.get("at", data.get("pos", Vector2.ZERO))
            var bp2:Vector2 = data.get("pos", Vector2.ZERO)
            var from_w:= _world(at) + Vector3(0, 1.05, 0)
            var to_w:= _world(bp2) + Vector3(0, 1.35, 0)
            _spawn_ring(_world(at), 0.25, 1.15, 0.38, Color("#9affd0"), 0.9, 0.02)
            _spawn_chakra_orb(from_w, to_w, 0.3)
        "preta_absorb_end":
            _stop_preta()
        "entourage":
            var ep:Vector2 = data.get("pos", Vector2.ZERO)
            var ew:= _world(ep)
            _spawn_ring(ew, 1.2, 5.2, 0.95, Color("#ffb04a"), 0.9, 0.06)
            _spawn_flash(ew + Vector3(0, 0.7, 0), Color("#ffd08a"), 2.0, 0.35)
        "animal_summon":
            var at2:Vector2 = data.get("target", data.get("pos", Vector2.ZERO))
            var aw:= _world(at2)
            _spawn_ring(aw, 0.15, 1.5, 0.55, Color("#ff8a4a"), 0.8, 0.03)
            _spawn_flash(aw + Vector3(0, 0.45, 0), Color("#ffd0a0"), 0.9, 0.28)
        "human_soul_hit":
            if bool(data.get("hit", false)):
                var hp:Vector2 = data.get("target", data.get("pos", Vector2.ZERO))
                _spawn_ring(_world(hp), 0.2, 1.5, 0.45, Color("#9bd6ff"), 0.8, 0.02)
        "asura_barrage":
            var ap2:Vector2 = data.get("pos", Vector2.ZERO)
            _spawn_flash(_world(ap2) + Vector3(0, 1.4, 0), Color("#c39bff"), 1.2, 0.2)
        "asura_missile_boom":
            var mp:Vector2 = data.get("pos", Vector2.ZERO)
            _spawn_ring(_world(mp), 0.15, 1.0, 0.32, Color("#c39bff"), 0.7, 0.02)
func tick(dt:float) -> void:
    _update_king(dt)
    _update_rings(dt)
    _update_flashes(dt)
    _update_orbs(dt)
    _update_preta(dt)
func clear_all() -> void:
    if _king != null and is_instance_valid(_king):
        _king.queue_free()
    _king = null
    _king_jaw = null
    _king_light = null
    _king_state = ""
    for r in _rings:
        var n = r.get("node")
        if n != null and is_instance_valid(n):
            n.queue_free()
    _rings.clear()
    for f in _flashes:
        var fn = f.get("node")
        if fn != null and is_instance_valid(fn):
            fn.queue_free()
    _flashes.clear()
    for o in _orbs:
        var on = o.get("node")
        if on != null and is_instance_valid(on):
            on.queue_free()
    _orbs.clear()
    if _preta != null and is_instance_valid(_preta):
        _preta.queue_free()
    _preta = null
    _preta_rings.clear()
    _preta_orbs.clear()
    _preta_orb = null
    _preta_active = false
    _preta_left = 0.0
func is_king_active() -> bool:
    return _king != null and is_instance_valid(_king)
func is_preta_active() -> bool:
    return _preta_active
func king_state_name() -> String:
    return _king_state
func _spawn_king(world_pos:Vector3, rise_dur:float) -> void:
    if _king != null and is_instance_valid(_king):
        _king.queue_free()
    _king = null
    _king_jaw = null
    _king_light = null
    var scene:= _king_scene
    if scene == null:
        scene = _load_scene(PAIN_KING_PATH)
        _king_scene = scene
    if scene == null:
        _king_state = ""
        return
    var node:= scene.instantiate() as Node3D
    if node == null:
        return
    add_child(node)
    node.name = "KingOfHell"
    node.rotation = Vector3(0.0, PI, 0.0)
    node.scale = Vector3(_king_scale, _king_scale, _king_scale)
    _king_base = world_pos + Vector3(0.0, 0.03, 0.35)
    node.position = _king_base + Vector3(0.0, -4.2, 0.0)
    _king = node
    var jaws:= node.find_children("Jaw", "Node3D", true, false)
    if not jaws.is_empty():
        _king_jaw = jaws[0] as Node3D
        _king_jaw.rotation = Vector3(-0.08, 0.0, 0.0)
    _king_light = OmniLight3D.new()
    _king_light.light_color = Color("#ff4a2a")
    _king_light.light_energy = 0.0
    _king_light.omni_range = 11.0
    _king_light.position = Vector3(0.0, 1.6, 1.6)
    node.add_child(_king_light)
    _king_rise = maxf(0.35, rise_dur)
    _king_hold = 0.0
    _king_t = 0.0
    _king_state = "rise"
func _trigger_king_bite() -> void:
    if _king == null or not is_instance_valid(_king):
        return
    if _king_state == "sink" or _king_state == "":
        return
    _king_state = "bite"
    _king_t = 0.0
func _update_king(dt:float) -> void:
    if _king == null or not is_instance_valid(_king):
        return
    _king_t += dt
    var base_y:= _king_base.y
    match _king_state:
        "rise":
            var k:= clampf(_king_t / maxf(0.05, _king_rise), 0.0, 1.0)
            var e:= 1.0 - pow(1.0 - k, 3.0)
            _king.position = _king_base + Vector3(0.0, -4.2 *(1.0 - e), 0.0)
            _king.rotation.x = 0.0
            _king.rotation.z = sin(_king_t * 7.0) * 0.035 *(1.0 - k)
            if _king_jaw != null:
                _king_jaw.rotation.x = -0.1 - 0.24 * k
            if _king_light != null:
                _king_light.light_energy = 2.8 * k
            if k >= 1.0:
                _king_state = "open"
                _king_t = 0.0
        "open":
            _king.position = _king_base + Vector3(sin(_king_t * 2.3) * 0.12, sin(_king_t * 3.1) * 0.05, 0.0)
            _king.rotation.x = 0.035 * sin(_king_t * 2.0)
            _king.rotation.z = sin(_king_t * 1.7) * 0.025
            if _king_jaw != null:
                _king_jaw.rotation.x = -0.32 - 0.05 * sin(_king_t * 5.0)
            if _king_light != null:
                _king_light.light_energy = 3.2 + 0.7 * sin(_king_t * 9.0)
            if _king_t > 2.6:
                _king_state = "sink"
                _king_t = 0.0
        "bite":
            var bk:= clampf(_king_t / 0.11, 0.0, 1.0)
            _king.position = _king_base + Vector3(0.0, 0.1 * bk, 0.34 * bk)
            _king.rotation.x = 0.16 * bk
            _king.rotation.z = 0.0
            if _king_jaw != null:
                _king_jaw.rotation.x = -0.02
            if _king_light != null:
                _king_light.light_energy = 5.5
            if _king_t > 0.38:
                _king_state = "sink"
                _king_t = 0.0
        "sink":
            var sk:= clampf(_king_t / 0.72, 0.0, 1.0)
            var ss:= sk * sk
            _king.position = _king_base + Vector3(0.0, -4.4 * ss, 0.15 *(1.0 - sk))
            _king.rotation.x = 0.1 *(1.0 - sk)
            _king.rotation.z = 0.02 * sin(_king_t * 9.0) *(1.0 - sk)
            if _king_jaw != null:
                _king_jaw.rotation.x = -0.05 - 0.2 * sk
            if _king_light != null:
                _king_light.light_energy = 3.0 *(1.0 - sk)
            if sk >= 1.0:
                _king.queue_free()
                _king = null
                _king_jaw = null
                _king_light = null
                _king_state = ""
func _start_preta(world_pos:Vector3, duration:float, radius_m:float) -> void:
    _stop_preta()
    _preta = Node3D.new()
    _preta.name = "PretaAbsorbField"
    add_child(_preta)
    _preta.position = world_pos
    _preta_radius = clampf(radius_m, 2.2, 9.0)
    _preta_t = 0.0
    _preta_left = duration
    _preta_active = true
    var heights:=[0.55, 1.15, 1.75]
    var radii:=[0.92, 0.74, 0.56]
    for i in 3:
        var mi:= _make_torus_ring(Color("#6ee7b7"), 0.72 - 0.07 * i, 1.0, 18.0)
        mi.position = Vector3(0.0, heights[i], 0.0)
        mi.scale = Vector3(radii[i] * 1.9, 1.0, radii[i] * 1.9)
        _preta.add_child(mi)
        _preta_rings.append(mi)
    for i in 2:
        var halo:= _make_torus_ring(Color("#b8ffe2"), 0.86, 1.0, 26.0)
        halo.position = Vector3(0.0, 1.15, 0.0)
        halo.rotation = Vector3(PI * 0.5, 0.0, 0.5 * PI * i)
        halo.scale = Vector3(1.5, 1.0, 1.5)
        _preta.add_child(halo)
        _preta_rings.append(halo)
    var orb:= MeshInstance3D.new()
    var sm:= SphereMesh.new()
    sm.radius = 0.5
    sm.height = 1.0
    sm.radial_segments = 16
    sm.rings = 8
    orb.mesh = sm
    orb.material_override = _mat(Color("#a9ffdd"), true, 0.55)
    orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    orb.position = Vector3(0.0, 1.18, 0.0)
    orb.scale = Vector3(0.62, 0.62, 0.62)
    _preta.add_child(orb)
    _preta_orb = orb
    for i in 6:
        var m:= MeshInstance3D.new()
        var s2:= SphereMesh.new()
        s2.radius = 0.5
        s2.height = 1.0
        s2.radial_segments = 8
        s2.rings = 5
        m.mesh = s2
        m.material_override = _mat(Color("#d6ffee"), true, 0.9)
        m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        m.scale = Vector3(0.16, 0.16, 0.16)
        _preta.add_child(m)
        _preta_orbs.append(m)
func _stop_preta() -> void:
    if _preta != null and is_instance_valid(_preta):
        _preta.queue_free()
    _preta = null
    _preta_rings.clear()
    _preta_orbs.clear()
    _preta_orb = null
    _preta_active = false
    _preta_left = 0.0
func _update_preta(dt:float) -> void:
    if not _preta_active or _preta == null or not is_instance_valid(_preta):
        return
    _preta_t += dt
    _preta_left -= dt
    var pulse:= 0.5 + 0.5 * sin(_preta_t * 7.0)
    for i in _preta_rings.size():
        var mi:= _preta_rings[i]
        if i < 3:
            mi.rotation.y += dt *(1.8 + 0.5 * i)
            var base_r:float =[0.92, 0.74, 0.56][i]
            var k:= 1.0 + 0.08 * sin(_preta_t * 5.0 + i)
            mi.scale = Vector3(base_r * 1.9 * k, 1.0, base_r * 1.9 * k)
        else:
            mi.rotation.y += dt * 2.6
    if _preta_orb != null:
        var os:= 0.6 + 0.1 * pulse
        _preta_orb.scale = Vector3(os, os, os)
        if _preta_orb.material_override is StandardMaterial3D:
            (_preta_orb.material_override as StandardMaterial3D).albedo_color = Color(0.66, 1.0, 0.86, 0.38 + 0.26 * pulse)
    for i in _preta_orbs.size():
        var m:= _preta_orbs[i]
        var ang:= _preta_t *(2.2 + 0.25 * i) + float(i) * TAU / 6.0
        var rr:= 1.35 + 0.28 * sin(_preta_t * 3.0 + i)
        m.position = Vector3(cos(ang) * rr, 0.75 + 0.55 *(0.5 + 0.5 * sin(_preta_t * 2.0 + i * 1.3)), sin(ang) * rr)
    if _preta_left <= 0.0:
        _stop_preta()
func _spawn_ring(world_pos:Vector3, r0:float, r1:float, dur:float, color:Color, alpha:float, delay:float = 0.0) -> void:
    var mi:= _make_torus_ring(color, 0.86, 1.0, 10.0)
    add_child(mi)
    mi.position = world_pos + Vector3(0.0, 0.07, 0.0)
    mi.scale = Vector3(maxf(0.05, r0), 1.0, maxf(0.05, r0))
    mi.visible = delay <= 0.0
    _rings.append({"node":mi, "t":- delay, "dur":maxf(0.08, dur), "r0":r0, "r1":r1, "alpha":alpha, "color":color})
func _update_rings(dt:float) -> void:
    for i in range(_rings.size() - 1, -1, -1):
        var r:Dictionary = _rings[i]
        var n:MeshInstance3D = r["node"]
        if n == null or not is_instance_valid(n):
            _rings.remove_at(i)
            continue
        r["t"] = float(r["t"]) + dt
        if float(r["t"]) < 0.0:
            continue
        n.visible = true
        var k:float = clampf(float(r["t"]) / float(r["dur"]), 0.0, 1.0)
        var e:float = 1.0 - pow(1.0 - k, 2.4)
        var rad:float = lerpf(float(r["r0"]), float(r["r1"]), e)
        n.scale = Vector3(rad, 1.0, rad)
        if n.material_override is StandardMaterial3D:
            var c:Color = r["color"]
            var a:float = float(r["alpha"]) *(1.0 - k) *(1.0 - k * 0.35)
            (n.material_override as StandardMaterial3D).albedo_color = Color(c.r, c.g, c.b, a)
        if k >= 1.0:
            n.queue_free()
            _rings.remove_at(i)
func _spawn_flash(world_pos:Vector3, color:Color, radius:float, dur:float) -> void:
    var mi:= MeshInstance3D.new()
    var sm:= SphereMesh.new()
    sm.radius = 0.5
    sm.height = 1.0
    sm.radial_segments = 16
    sm.rings = 8
    mi.mesh = sm
    mi.material_override = _mat(color, true, 0.5)
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mi)
    mi.position = world_pos
    mi.scale = Vector3(0.4, 0.4, 0.4)
    _flashes.append({"node":mi, "t":0.0, "dur":maxf(0.05, dur), "r":radius, "color":color})
func _update_flashes(dt:float) -> void:
    for i in range(_flashes.size() - 1, -1, -1):
        var f:Dictionary = _flashes[i]
        var n:MeshInstance3D = f["node"]
        if n == null or not is_instance_valid(n):
            _flashes.remove_at(i)
            continue
        f["t"] = float(f["t"]) + dt
        var k:float = clampf(float(f["t"]) / float(f["dur"]), 0.0, 1.0)
        var rad:float = float(f["r"]) *(0.35 + 0.65 *(1.0 - pow(1.0 - k, 2.0)))
        n.scale = Vector3(rad, rad * 0.72, rad)
        if n.material_override is StandardMaterial3D:
            var c:Color = f["color"]
            (n.material_override as StandardMaterial3D).albedo_color = Color(c.r, c.g, c.b, 0.55 *(1.0 - k) *(1.0 - k))
        if k >= 1.0:
            n.queue_free()
            _flashes.remove_at(i)
func _spawn_chakra_orb(from_w:Vector3, to_w:Vector3, dur:float) -> void:
    var mi:= MeshInstance3D.new()
    var sm:= SphereMesh.new()
    sm.radius = 0.5
    sm.height = 1.0
    sm.radial_segments = 10
    sm.rings = 6
    mi.mesh = sm
    mi.material_override = _mat(Color("#b8ffe2"), true, 0.9)
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mi)
    mi.position = from_w
    mi.scale = Vector3(0.42, 0.42, 0.42)
    _orbs.append({"node":mi, "from":from_w, "to":to_w, "t":0.0, "dur":maxf(0.08, dur)})
func _update_orbs(dt:float) -> void:
    for i in range(_orbs.size() - 1, -1, -1):
        var o:Dictionary = _orbs[i]
        var n:MeshInstance3D = o["node"]
        if n == null or not is_instance_valid(n):
            _orbs.remove_at(i)
            continue
        o["t"] = float(o["t"]) + dt
        var k:float = clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0)
        var e:float = k * k
        var a:Vector3 = o["from"]
        var b:Vector3 = o["to"]
        var mid:= a.lerp(b, 0.5) + Vector3(sin(k * 7.0) * 0.35, 0.35, 0.0)
        n.position = a.lerp(b, e).lerp(mid, 0.35 *(1.0 - k))
        var sc:= 0.46 *(0.7 + 0.5 *(1.0 - k))
        n.scale = Vector3(sc, sc, sc)
        if k >= 1.0:
            n.queue_free()
            _orbs.remove_at(i)
func _world(px:Vector2) -> Vector3:
    if _to_world.is_valid():
        var w = _to_world.call(px)
        if w is Vector3:
            return w
    return Vector3(px.x * 0.025, 0.0, px.y * 0.025)
func _mat(color:Color, additive:bool = false, alpha:float = 1.0) -> StandardMaterial3D:
    var key:= color.to_html(true) +("_a" if additive else "_o") + str(alpha)
    if _mat_cache.has(key):
        return _mat_cache[key]
    var m:= StandardMaterial3D.new()
    m.albedo_color = Color(color.r, color.g, color.b, alpha)
    m.roughness = 0.4
    if additive:
        m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
        m.cull_mode = BaseMaterial3D.CULL_DISABLED
        m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
        m.no_depth_test = false
    else:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = 1.2
    _mat_cache[key] = m
    return m
func _make_torus_ring(color:Color, inner:float, outer:float, segs:float) -> MeshInstance3D:
    var key:= color.to_html(true) + "_%s_%s_%s" %[str(inner), str(outer), str(segs)]
    var mesh:TorusMesh = _torus_cache.get(key)
    if mesh == null:
        mesh = TorusMesh.new()
        mesh.inner_radius = inner
        mesh.outer_radius = outer
        mesh.rings = maxi(12, int(segs))
        mesh.ring_segments = 6
        _torus_cache[key] = mesh
    var mi:= MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = _mat(color, true, 0.9)
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
    return mi
func _load_scene(path:String) -> PackedScene:
    if ResourceLoader.exists(path):
        var res = load(path)
        if res is PackedScene:
            return res
    if not FileAccess.file_exists(path):
        return null
    if not ClassDB.class_exists("GLTFDocument"):
        return null
    var doc:= GLTFDocument.new()
    var state:= GLTFState.new()
    if doc.append_from_file(path, state) != OK:
        return null
    var node:= doc.generate_scene(state)
    if node == null:
        return null
    var ps:= PackedScene.new()
    if ps.pack(node) != OK:
        node.free()
        return null
    node.free()
    return ps
