class_name KonohaConfig
extends RefCounted
const VERSION:= "0.8.1"
const QUALITY_ORDER:=["low", "balanced", "high", "extreme"]
const QUALITY_LABELS:={
    "low":"省电",
    "balanced":"均衡",
    "high":"高",
    "extreme":"极致",
}
const FPS_OPTIONS:=[30, 60]
const SCALE_OPTIONS:=[0.5, 0.65, 0.75, 0.85, 1.0]
const PRESETS:={
    "low":{
        "label":"省电", "subtitle":"30 帧优先 · 轻量着色",
        "scale":0.65, "msaa":0,
        "shadows":false, "shadow_size":1024, "shadow_distance":42.0,
        "detail":false, "visible_radius":1, "load_radius":3,
        "own_cell_lod0":false,
        "lod_near":22.0, "lod_far":42.0,
        "tree_lod0":8.0, "tree_lod1":17.0, "tree_view":36.0,
        "fog_begin":54.0, "fog_end":92.0,
        "sun_energy":1.15, "ambient_energy":0.72, "exposure":1.02,
        "scene_budget_tris":1500000, "actor_reserve_ratio":0.22,
        "note":"适合入门机与长续航：24 m 区块 3×3 可见 + 邻接预加载，原版建筑自动降 LOD，关闭实时阴影，优先帧率。",
    },
    "balanced":{
        "label":"均衡", "subtitle":"骁龙 7 Gen 1 推荐",
        "scale":0.85, "msaa":0,
        "shadows":true, "shadow_size":1024, "shadow_distance":58.0,
        "detail":true, "visible_radius":2, "load_radius":4,
        "own_cell_lod0":true,
        "lod_near":34.0, "lod_far":60.0,
        "tree_lod0":10.0, "tree_lod1":22.0, "tree_view":43.0,
        "fog_begin":66.0, "fog_end":112.0,
        "sun_energy":1.32, "ambient_energy":0.78, "exposure":1.04,
        "scene_budget_tris":2400000, "actor_reserve_ratio":0.22,
        "note":"中高端手机默认档：24 m 区块 5×5 可见、外圈 2 格预加载；原版建筑近 LOD0/远 LOD1，原版树近景原模 + 中景 LOD，实时阴影。",
    },
    "high":{
        "label":"高", "subtitle":"原版近景 · 2K 阴影",
        "scale":1.0, "msaa":2,
        "shadows":true, "shadow_size":2048, "shadow_distance":74.0,
        "detail":true, "visible_radius":2, "load_radius":4,
        "own_cell_lod0":true,
        "lod_near":48.0, "lod_far":82.0,
        "tree_lod0":15.0, "tree_lod1":29.0, "tree_view":51.0,
        "fog_begin":76.0, "fog_end":130.0,
        "sun_energy":1.4, "ambient_energy":0.8, "exposure":1.04,
        "scene_budget_tris":3800000, "actor_reserve_ratio":0.22,
        "note":"旗舰手机/桌面：近处原版建筑 LOD0 + 原版树近景，中景 LOD1、远景 LOD2；2K 阴影、MSAA、全细节材质。",
    },
    "extreme":{
        "label":"极致", "subtitle":"7×7 街区 · 全景沉浸",
        "scale":1.0, "msaa":2,
        "shadows":true, "shadow_size":4096, "shadow_distance":110.0,
        "detail":true, "visible_radius":3, "load_radius":5,
        "own_cell_lod0":true,
        "lod_near":62.0, "lod_far":105.0,
        "tree_lod0":21.0, "tree_lod1":39.0, "tree_view":60.0,
        "fog_begin":96.0, "fog_end":178.0,
        "sun_energy":1.46, "ambient_energy":0.82, "exposure":1.05,
        "scene_budget_tris":5400000, "actor_reserve_ratio":0.22,
        "note":"仅桌面/旗舰：视野扩展到 7×7 个 24 m 区块，原版树近景范围更大；中端手机慎用。",
    },
}
static func default_quality() -> String:
    return "balanced" if OS.has_feature("mobile") else "high"
static func normalize_fps(cap:int) -> int:
    return 60 if cap >= 45 else 30
static func normalize_scale(scale:float) -> float:
    return clampf(scale, 0.5, 1.0)
static func load_settings() -> Dictionary:
    var cfg:= ConfigFile.new()
    var err:= cfg.load("user://settings.cfg")
    var q:= default_quality()
    var out:={
        "quality":q,
        "fps_cap":60,
        "render_scale":float(PRESETS[q]["scale"]),
        "adaptive":true,
        "bgm_volume":0.65,
        "sfx_volume":0.85,
        "joystick_side":0,
        "show_stats":true,
    }
    if err == OK:
        var saved_q:String = str(cfg.get_value("video", "quality", q))
        if PRESETS.has(saved_q):
            out["quality"] = saved_q
        out["fps_cap"] = normalize_fps(int(cfg.get_value("video", "fps_cap", 60)))
        out["render_scale"] = clampf(float(cfg.get_value("video", "render_scale", float(PRESETS[out["quality"]]["scale"]))), 0.5, 1.0)
        out["adaptive"] = bool(cfg.get_value("video", "adaptive", true))
        out["bgm_volume"] = clampf(float(cfg.get_value("audio", "bgm_volume", 0.65)), 0.0, 1.0)
        out["sfx_volume"] = clampf(float(cfg.get_value("audio", "sfx_volume", 0.85)), 0.0, 1.0)
        out["joystick_side"] = clampi(int(cfg.get_value("input", "joystick_side", 0)), 0, 1)
        out["show_stats"] = bool(cfg.get_value("video", "show_stats", true))
    return out
static func save_settings(settings:Dictionary) -> void:
    var cfg:= ConfigFile.new()
    cfg.set_value("video", "quality", settings.get("quality", default_quality()))
    cfg.set_value("video", "fps_cap", normalize_fps(int(settings.get("fps_cap", 60))))
    cfg.set_value("video", "render_scale", normalize_scale(float(settings.get("render_scale", 1.0))))
    cfg.set_value("video", "adaptive", bool(settings.get("adaptive", true)))
    cfg.set_value("video", "show_stats", bool(settings.get("show_stats", true)))
    cfg.set_value("audio", "bgm_volume", float(settings.get("bgm_volume", 0.65)))
    cfg.set_value("audio", "sfx_volume", float(settings.get("sfx_volume", 0.85)))
    cfg.set_value("input", "joystick_side", int(settings.get("joystick_side", 0)))
    cfg.save("user://settings.cfg")
static func preset(quality:String) -> Dictionary:
    return PRESETS.get(quality, PRESETS["balanced"])
static func label(quality:String) -> String:
    return str(QUALITY_LABELS.get(quality, quality))
static func scale_label(scale:float) -> String:
    return "%d%%" % int(round(scale * 100.0))
static func actor_capacity(quality:String, budget:Dictionary ={}) -> Dictionary:
    var p:= preset(quality)
    var scene_budget:= int(p.get("scene_budget_tris", 1000000))
    var reserve_ratio:= float(p.get("actor_reserve_ratio", 0.22))
    var total_budget:= int(round(float(scene_budget) /(1.0 - reserve_ratio)))
    var actor_budget:= maxi(0, total_budget - scene_budget)
    var chars_per:= int(budget.get("character_tris_lod0", 18000))
    var monsters_per:= int(budget.get("monster_tris_lod0", 28000))
    var active_chars:= int(budget.get("active_characters", 6))
    var active_monsters:= int(budget.get("active_monsters", 3))
    var cast_tris:= active_chars * chars_per + active_monsters * monsters_per
    return{
        "quality":quality,
        "scene_budget_tris":scene_budget,
        "actor_budget_tris":actor_budget,
        "total_budget_tris":total_budget,
        "reserve_ratio":reserve_ratio,
        "active_characters":active_chars,
        "active_monsters":active_monsters,
        "character_tris_lod0":chars_per,
        "monster_tris_lod0":monsters_per,
        "planned_cast_tris":cast_tris,
        "headroom_tris":actor_budget - cast_tris,
    }
