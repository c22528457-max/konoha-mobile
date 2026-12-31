class_name GameRules
extends RefCounted
signal event(kind:String, data:Dictionary)
const W:= 720.0
const H:= 1280.0
const HUD_H:= 172.0
const VIEW_H:= 1108.0
const MAP_TILE:= 1024.0
const MAP_CHUNKS:= 8
const MAP_SCALE:= 1.35
const PLAYER_SPEED:= 142.3
const PLAYER_RADIUS:= 22.0
const ENEMY_RADIUS:= 20.0
const HP_MAX:= 100.0
const MAX_ENEMIES:= 55
const SPAWN_START:= 2.5
const SPAWN_INTERVAL_START:= 2.4
const SPAWN_INTERVAL_MIN:= 0.55
const SPAWN_RAMP_PER_MIN:= 0.22
const SPAWN_BURST_STEP:= 75.0
const SPAWN_BURST_MAX:= 3
const BOSS_FIRST:= 60.0
const BOSS_INTERVAL:= 60.0
const FINAL_BOSS_DELAY:= 60.0
const INTERMISSION:= 4.0
const BOSS_COUNT:= 6
const ATTACK_RANGE:= 130.0
const ATTACK_CD:= 0.55
const ATTACK_DMG_BASE:= 30.0
const ATTACK_AUTO:= true
const MADARA_ATTACK_CD_MULT:= 64.0 / 27.0
const MADARA_NORMAL_RANGE:= 190.0
const MADARA_FULL_RANGE:= 285.0
const MADARA_NORMAL_DMG_MULT:= 1.6
const MADARA_FULL_DMG:= 999999.0
const MADARA_FULL_ATTACK_CD:= 1.5
const MADARA_FULL_CONE_DOT:= 0.342
const MADARA_FULL_MOVE_MULT:= 0.5
const ENEMY_BASE_HP:= 36.0
const NORMAL_HP_MULT:= 2.0
const BOSS_HP_MULT:= 2.75
const ENEMY_ATTACK_INTERVAL:= 1.0
const RHINO_DAMAGE_TAKEN:= 0.7
const PANDA_DAMAGE_TAKEN:= 0.7
const CHAMELEON_STEALTH_VISIBLE_MIN:= 2.5
const CHAMELEON_STEALTH_VISIBLE_MAX:= 4.5
const CHAMELEON_STEALTH_INVISIBLE_MIN:= 1.2
const CHAMELEON_STEALTH_INVISIBLE_MAX:= 2.2
const PANDA_SUMMON_INTERVAL:= 30.0
const PANDA_SUMMON_RING_MIN:= 55.0
const PANDA_SUMMON_RING_MAX:= 85.0
const RHINO_LOCK_TIME:= 2.0
const RHINO_WAIT_TIME:= 0.75
const RHINO_CHARGE_SPEED:= 900.0
const RHINO_CHARGE_PERCENT:= 0.5
const RHINO_OFFSCREEN_MARGIN:= 180.0
const RHINO_CHARGE_HIT_CLONE_PCT:= 0.5
const CRAB_SHOT_CD:= 2.5
const CRAB_SHOT_SPEED:= 260.0
const CRAB_SHOT_RANGE:= 420.0
const CRAB_SHOT_RADIUS:= 9.0
const CRAB_SHOT_DAMAGE_MULT:= 1.0
const CRAB_SHOT_FIRST_CD_MIN:= 1.2
const CRAB_SHOT_FIRST_CD_MAX:= 2.0
const ENEMY_CONTACT_CLONE_EXTRA:= 26.0
const CLONE_HIT_CLONE_EXTRA:= 26.0
const MINION_MAX:= 22
const MINION_RADIUS:= 16.0
const MINION_SPEED:= 110.0
const MINION_ATTACK_CD:= 1.0
const MINION_CONTACT_DMG:= 2.0
const MINION_RING_MIN:= 45.0
const MINION_RING_MAX:= 75.0
const MINION_FIRST_DELAY:= 6.0
const MINION_CD:= 6.0
const SKILL_CD_NARUTO:= 8.0
const BIG_RASENGAN_SPEED:= 620.0
const BIG_RASENGAN_SPIN_TIME:= 0.6
const BIG_RASENGAN_BASE_RADIUS_SCALE:= 0.3
const BIG_RASENGAN_BLAST_RADIUS_SCALE:= 0.45
const BIG_RASENGAN_GROW:= 0.5
const BIG_RASENGAN_EXPLOSION_MULT:= 1.6
const SHADOW_CLONE_BASE_COUNT:= 2
const SHADOW_CLONE_COUNT_PER_LV:= 1
const SHADOW_CLONE_MAX_COUNT:= 5
const SHADOW_CLONE_BASE_INHERIT:= 0.5
const SHADOW_CLONE_INHERIT_PER_LV:= 0.1
const SHADOW_CLONE_MAX_INHERIT:= 1.0
const SHADOW_CLONE_CD:= 12.0
const SHADOW_CLONE_HP_RATIO:= 0.5
const SHADOW_CLONE_SPEED:= 135.0
const SHADOW_CLONE_FOLLOW_DIST:= 90.0
const SHADOW_CLONE_ATTACK_CD:= 0.7
const SHADOW_CLONE_ATTACK_RANGE:= 150.0
const SHADOW_CLONE_LIFE:= 5.0
const SHADOW_CLONE_SPAWN_RADIUS:= 46.0
const SHADOW_CLONE_ATTACK_GAP:= 26.0
const FIREBALL_CD:= 6.0
const FIREBALL_RADIUS:= 34.0
const FIREBALL_SPEED:= 620.0
const FIREBALL_RANGE:= 560.0
const FIREBALL_EXPLOSION_RADIUS:= 150.0
const FIREBALL_DAMAGE:= 100.0
const FIREBALL_SPAWN_OFFSET:= 30.0
const KIRIN_CD:= 20.0
const KIRIN_FALL:= 0.8
const KIRIN_TICK_INTERVAL:= 0.4
const KIRIN_TICKS:= 5
const KIRIN_PARALYZE:= 2.0
const KIRIN_LINGER:= 0.6
const KIRIN_CAST_RANGE:= 600.0
const KIRIN_DRAG_GAIN:= 2.4
const KIRIN_BOLTS_PER_TICK:= 6
const KIRIN_BOLT_SPREAD_RATIO:= 0.92
const KIRIN_DRAG_AUTO_FORWARD:= 300.0
const SAKURA_ULT_CD:= 9.5
const SAKURA_JUMP_CD:= 6.0
const SAKURA_JUMP_DIST:= 300.0
const SAKURA_JUMP_SPEED:= 950.0
const SAKURA_JUMP_DAMAGE:= 150.0
const SAKURA_JUMP_EXTRA:= 100.0
const SAKURA_JUMP_INVULN:= true
const SAKURA_KUNAI_RANGE:= 97.5
const SAKURA_KUNAI_SPEED:= 760.0
const SAKURA_KUNAI_HIT_RADIUS:= 9.0
const SAKURA_KUNAI_RANGE_EXTRA:= 30.0
const SAKURA_PUNCH_RANGE:= 92.0
const SAKURA_CHARGE_MAX:= 4.0
const SAKURA_CHARGE_PER_SEC:= 0.25
const SAKURA_CHARGE_EPS:= 0.0001
const SAKURA_AOE_RADIUS:= 220.0
const SAKURA_AOE_MIN:= 0.5
const SAKURA_LARGE_RADIUS:= 24.0
const SAKURA_ULT_CHARGE:= 0.65
const SAKURA_ULT_RELEASE:= 0.3
const SAKURA_ULT_RANGE:= 780.0
const SAKURA_ULT_HALF_WIDTH:= 84.0
const SAKURA_ULT_DAMAGE:= 520.0
const SAKURA_ULT_SPLASH:= 0.8
const SAKURA_ULT_FALLBACK_HIT_DIST:= 260.0
const MADARA_ULT_CD:= 30.0
const MADARA_MINI_CD:= 9.0
const MADARA_SUSANOO_DURATION:= 10.0
const MADARA_ULT_HOLD_TIME:= 0.5
const MADARA_METEOR_DURATION:= 5.0
const MADARA_METEOR_TICK_INTERVAL:= 1.0
const MADARA_METEOR_DMG:= 100.0
const MADARA_METEOR_RADIUS:= 2600.0
const MADARA_METEOR_IMPACT1_T:= 1.0
const MADARA_METEOR_IMPACT2_T:= 2.65
const MADARA_METEOR_CRACK_T:= 2.95
const MADARA_METEOR_EXPLODE_T:= 3.65
const MADARA_METEOR_IMPACT1_RADIUS:= 520.0
const MADARA_METEOR_IMPACT2_RADIUS:= 2600.0
const MADARA_METEOR_EXPLODE_RADIUS:= 2600.0
const MADARA_METEOR_TICK_TIMES:=[1.0, 2.65, 2.95, 3.65, 4.65]
const MADARA_SLAM_RADIUS:= 245.0
const MADARA_SLAM_RADIUS_MULT:= 1.0
const MADARA_SLAM_DMG_MULT:= 0.72
const MADARA_SLAM_IMPACT_DELAY:= 0.82
const MADARA_SLAM_LOCK_TIME:= 1.0
const MADARA_SLASH_LEN:= 690.0
const MADARA_SLASH_HALF_WIDTH:= 58.0
const MADARA_SLASH_DMG_MULT:= 1.65
const MADARA_SLASH_LOCK_TIME:= 0.72
const MADARA_REBORN_HP_RATIO:= 0.65
const XP_NEXT_START:= 12.0
const XP_NEXT_MULT:= 1.35
const XP_NEXT_ADD:= 6.0
const PICK_RANGE_BASE:= 70.0
const ORB_PICK_RADIUS:= 22.0
const ORB_PULL_BASE:= 260.0
const ORB_PULL_FACTOR:= 4.0
const ORB_RECYCLE_TIME:= 25.0
const ORB_RECYCLE_FACTOR:= 1.6
const ORB_DROP_RADIUS:= 14.0
const ORB_DROP_SPLIT_CHANCE:= 0.5
const ORB_KILL_XP_BASE:= 3.0
const ORB_KILL_XP_BONUS:= 2.0
const ORB_KILL_XP_BONUS_CHANCE:= 0.4
const ORB_BOSS_XP:= 14.0
const ORB_RADIUS:= 6.0
const BLOOD_PACK_TIMER_MIN:= 8.0
const BLOOD_PACK_TIMER_MAX:= 14.0
const BLOOD_PACK_EMERGENCY_THRESHOLD:= 0.2
const BLOOD_PACK_NORMAL_ACTIVE_LIMIT:= 5
const BLOOD_PACK_SPAWN_CHANCE:= 0.12
const BLOOD_PACK_PICK_RADIUS:= 34.0
const BLOOD_PACK_HEAL_RATIO:= 0.1
const BLOOD_PACK_MAX_ACTIVE:= 8
const BLOOD_PACK_LIFETIME:= 90.0
const BLOOD_PACK_DIST_MIN:= 180.0
const BLOOD_PACK_DIST_MAX:= 360.0
const BLOOD_PACK_EMERGENCY_MARGIN:= 36.0
const BLOOD_PACK_RADIUS:= 18.0
const MADARA_REBORN_MIN_HP:= 1.0
const RANDOM_POS:= Vector2(-999999.0, -999999.0)
const SUMMONS:=[
    {"id":0, "name":"地狱犬", "sprite":"hellhound", "color":"#9a4c3c", "r":22.0, "spd":1.25, "hp":1.1, "dmg":8.0},
    {"id":1, "name":"变色龙", "sprite":"chameleon", "color":"#6aa84f", "r":18.0, "spd":1.0, "hp":0.75, "dmg":3.0},
    {"id":2, "name":"八咫鸟", "sprite":"yatagarasu", "color":"#52606d", "r":17.0, "spd":2.1, "hp":0.5, "dmg":4.0},
    {"id":3, "name":"蜈蚣", "sprite":"centipede", "color":"#d9862e", "r":22.0, "spd":0.82, "hp":1.25, "dmg":3.0},
    {"id":4, "name":"熊猫", "sprite":"panda", "color":"#e8e3d8", "r":27.0, "spd":0.4, "hp":3.2, "dmg":10.0},
    {"id":5, "name":"犀牛", "sprite":"rhino", "color":"#6b625d", "r":28.0, "spd":0.5, "hp":2.2, "dmg":7.0},
    {"id":6, "name":"龙虾", "sprite":"lobster", "color":"#c84e42", "r":20.0, "spd":0.9, "hp":1.2, "dmg":5.0},
    {"id":7, "name":"山椒鱼", "sprite":"salamander", "color":"#a76a43", "r":24.0, "spd":0.7, "hp":1.5, "dmg":5.0},
    {"id":8, "name":"螃蟹", "sprite":"crab", "color":"#9b6b52", "r":21.0, "spd":0.85, "hp":0.8, "dmg":4.0},
]
const SPAWN_WEIGHTS:=[1.0, 1.0, 1.0, 0.35, 1.0, 0.25, 1.0, 1.0, 1.0]
const ENEMY_TYPE_ORDER:=["chameleon", "panda", "rhino", "crab"]
const ENEMY_TYPE_WEIGHTS:={"chameleon":1.0, "panda":1.0, "rhino":0.25, "crab":1.0}
const ENEMY_TYPE_TO_SUMMON:={"chameleon":1, "panda":4, "rhino":5, "crab":8}
const HEROES:={
    "naruto":{
        "name":"漩涡鸣人", "color":"#f0a34b", "ult_id":"big_rasengan", "mini_id":"shadow_clones",
        "skill_name":"螺旋丸", "skill_desc":"大螺旋丸 · 范围 160 伤害",
        "mini_name":"影分身之术", "mini_desc":"2 个分身（升级 +数量/属性）· 只放普攻 · 优先被锁定",
        "ult_cd":8.0, "skill_radius":310.0, "skill_damage":160.0,
    },
    "sasuke":{
        "name":"宇智波佐助", "color":"#6c7fd8", "ult_id":"kirin", "mini_id":"fireball",
        "skill_name":"千鸟·麒麟", "skill_desc":"拖动选点 · 麒麟头雷电 · 5段 + 2秒麻痹",
        "mini_name":"火遁·豪火球", "mini_desc":"向指定方向发射大火球 · 爆炸圆形范围 100 伤害",
        "ult_cd":20.0, "skill_radius":330.0, "skill_damage":200.0,
    },
    "sakura":{
        "name":"春野樱", "color":"#e271a4", "ult_id":"serious_punch", "mini_id":"sakura_dash",
        "skill_name":"怪力·认真一拳", "skill_desc":"蓄力冲击波 · 首个命中巨额伤害 · 身后 80% 溅射",
        "mini_name":"樱花跃", "mini_desc":"拖动冲刺 · 冲刺全程无敌",
        "ult_cd":9.5, "skill_radius":780.0, "skill_damage":520.0,
    },
    "madara":{
        "name":"宇智波斑", "color":"#9a4a4a", "ult_id":"meteor", "mini_id":"madara_mini",
        "skill_name":"须佐能乎", "skill_desc":"短按天碍震星 · 长按完全体须佐能乎 10 秒",
        "mini_name":"双面须佐能乎", "mini_desc":"蓝色双面须佐 · 自身周围中范围斩击",
        "ult_cd":30.0, "skill_radius":99999.0, "skill_damage":99999.0,
    },
}
const UPGRADES:=[
    {"id":"atk", "name":"攻击强化", "desc":"普通攻击伤害 +25%", "max":10},
    {"id":"spd", "name":"攻击速度", "desc":"攻击间隔 -15%", "max":8},
    {"id":"rng", "name":"攻击范围", "desc":"攻击范围 +25%", "max":6},
    {"id":"multi", "name":"多重攻击", "desc":"每次多打 1 个敌人", "max":5},
    {"id":"skdmg", "name":"奥义强化", "desc":"奥义伤害 +30%", "max":8},
    {"id":"skrad", "name":"奥义范围", "desc":"奥义范围 +20%", "max":6},
    {"id":"skcd", "name":"奥义冷却", "desc":"奥义冷却 -18%", "max":6},
    {"id":"hp", "name":"生命强化", "desc":"最大生命 +20 并回满", "max":8},
    {"id":"heal", "name":"回复", "desc":"立即恢复 35 点生命", "max":20},
    {"id":"pick", "name":"吸取范围", "desc":"经验拾取范围 +40%", "max":6},
    {"id":"xp", "name":"经验增幅", "desc":"获得经验 +20%", "max":6},
    {"id":"spd2", "name":"移动速度", "desc":"移动速度 +5%", "max":12},
]
const SHADOW_UPGRADE:={
    "id":"shadow", "name":"影分身之术", "hero":"naruto", "max":4,
    "desc":"分身 +1 个、继承属性 +10%（初始 2 个 / 50%）",
}
const BOSS_CONFIGS:=[
    {
        "id":"pain_human", "name":"人间道", "replaces":"人间道",
        "model":"rhino", "model_scale":1.55, "tint":"#d9a066", "color":"#c79a6b",
        "actor":"pain_human", "actor_scale":1.15, "actor_tint":"#a9c8ff", "actor_tint_strength":0.16,
        "pain_skill":{"type":"human_soul", "cd":10.0, "first_delay":4.2, "range":360.0, "telegraph":0.55, "damage":14.0},
        "hp":247.5, "speed":70.0, "radius":26.0, "damage":9.0,
        "charge":{}, "barrage":{}, "stealth":{}, "summon_adds":{}, "summon_entourage":false, "summon_minions":{},
    },
    {
        "id":"pain_asura", "name":"修罗道", "replaces":"修罗道",
        "model":"crab", "model_scale":1.55, "tint":"#e0a070", "color":"#c9835c",
        "actor":"pain_asura", "actor_scale":1.35, "actor_tint":"#ff7a4a", "actor_tint_strength":0.14,
        "pain_skill":{"type":"asura_barrage", "cd":9.0, "first_delay":3.8, "telegraph":0.65,
            "count":5, "spread_deg":46.0, "speed":390.0, "range":600.0, "radius":9.0, "damage":6.0},
        "hp":288.75, "speed":72.0, "radius":26.0, "damage":10.0,
        "charge":{}, "barrage":{}, "stealth":{}, "summon_adds":{}, "summon_entourage":false, "summon_minions":{},
    },
    {
        "id":"pain_naraka", "name":"地狱道", "replaces":"地狱道",
        "model":"chameleon", "model_scale":1.65, "tint":"#7fd36a", "color":"#5f9e4a",
        "actor":"pain_hell", "actor_scale":1.15, "actor_tint":"#ff9a6a", "actor_tint_strength":0.12,
        "pain_skill":{"type":"naraka_judgment", "cd":12.0, "first_delay":4.6, "telegraph":0.95, "radius":190.0, "damage":18.0,
            "summon":"king_of_hell", "king_rise":0.95},
        "hp":330.0, "speed":75.0, "radius":28.0, "damage":10.0,
        "charge":{}, "barrage":{}, "stealth":{}, "summon_adds":{}, "summon_entourage":false, "summon_minions":{},
    },
    {
        "id":"pain_preta", "name":"饿鬼道", "replaces":"饿鬼道",
        "model":"panda", "model_scale":1.6, "tint":"#f0e6d2", "color":"#e8e3d8",
        "actor":"pain_preta", "actor_scale":1.35, "actor_tint":"#8fe0c8", "actor_tint_strength":0.18,
        "pain_skill":{"type":"preta_absorb", "cd":12.5, "first_delay":4.0, "telegraph":0.6, "duration":3.0,
            "radius":270.0, "drain":3.0, "tick":0.5, "damage_taken":0.35, "heal":4.0},
        "hp":371.25, "speed":78.0, "radius":28.0, "damage":11.0,
        "charge":{}, "barrage":{}, "stealth":{}, "summon_adds":{}, "summon_entourage":false, "summon_minions":{},
    },
    {
        "id":"pain_animal", "name":"畜生道", "replaces":"畜生道",
        "model":"panda", "model_scale":1.85, "tint":"#f6d7b0", "color":"#e6c9a8",
        "actor":"pain_animal", "actor_scale":1.1, "actor_tint":"#ffc27a", "actor_tint_strength":0.14,
        "pain_skill":{},
        "hp":412.5, "speed":80.0, "radius":30.0, "damage":11.0,
        "charge":{}, "barrage":{}, "stealth":{}, "summon_adds":{},
        "summon_entourage":true,
        "summon_minions":{"first_delay":6.0, "cd":6.0, "max":22},
    },
    {
        "id":"pain_deva", "name":"天道·佩恩", "replaces":"天道·佩恩",
        "model":"rhino", "model_scale":2.25, "tint":"#b23a3a", "color":"#a83b3b",
        "actor":"pain_deva", "actor_scale":1.6, "actor_tint":"#ff6a5a", "actor_tint_strength":0.05,
        "pain_skill":{"type":"shinra_tensei", "cd":10.0, "first_delay":3.5, "telegraph":0.85,
            "radius":330.0, "damage":20.0, "stun":0.7, "clear_radius":420.0},
        "hp":2475.0, "speed":55.0, "radius":46.0, "damage":16.0,
        "charge":{}, "barrage":{}, "stealth":{}, "summon_adds":{}, "summon_entourage":false, "summon_minions":{},
    },
]
const PAIN_NAMES:=["人间道", "修罗道", "地狱道", "饿鬼道", "畜生道", "天道·佩恩"]
const PAIN_HP:=[90.0, 105.0, 120.0, 135.0, 150.0, 900.0]
const PAIN_SPEED:=[70.0, 72.0, 75.0, 78.0, 80.0, 55.0]
const PAIN_RADIUS:=[26.0, 26.0, 28.0, 28.0, 30.0, 46.0]
const PAIN_DMG:=[9.0, 10.0, 10.0, 11.0, 11.0, 16.0]
const ENTOURAGE_STAT_MULT:= 2.0
const PRETA_ABSORB_HEAL:= 4.0
const PRETA_ABSORB_KINDS:=["fireball", "big_rasengan", "sakura_kunai"]
var hero_id:String = "naruto"
var hero_name:String = ""
var hero_color:String = ""
var mode:String = "play"
var time:float = 0.0
var kills:int = 0
var player_hp:float = HP_MAX
var player_max_hp:float = HP_MAX
var player_level:int = 1
var player_xp:float = 0.0
var player_xp_next:float = XP_NEXT_START
var player_pos:Vector2 = Vector2(360.0, 700.0)
var player_facing:Vector2 = Vector2(1.0, 0.0)
var spawn_offset_loaded:Callable = Callable()
var enemies:Array[Dictionary] =[]
var minions:Array[Dictionary] =[]
var projectiles:Array[Dictionary] =[]
var xp_orbs:Array[Dictionary] =[]
var blood_packs:Array[Dictionary] =[]
var clones:Array[Dictionary] =[]
var upgrades:Dictionary ={}
var choices:Array[Dictionary] =[]
var pending_levels:int = 0
var shadow_level:int = 0
var upgrades_chosen:int = 0
var killer_name:String = ""
var death_message:String = ""
var victory:bool = false
var bosses_defeated:int = 0
var banner_text:String = ""
var banner_t:float = 0.0
var banner_kind:String = "info"
var atk_mult:float = 1.0
var atk_cd_mult:float = 1.0
var range_mult:float = 1.0
var attack_multi:int = 1
var skill_dmg_mult:float = 1.0
var skill_rad_mult:float = 1.0
var skill_cd_mult:float = 1.0
var pick_mult:float = 1.0
var xp_mult:float = 1.0
var move_mult:float = 1.0
var _attack_dmg:float = ATTACK_DMG_BASE
var _attack_range:float = ATTACK_RANGE
var _attack_cd_max:float = ATTACK_CD
var _skill_radius:float = 310.0
var _skill_damage:float = 160.0
var _ult_cd_max:float = 8.0
var _attack_cd:float = 0.0
var _ult_cd:float = 0.0
var _fireball_cd:float = 0.0
var _shadow_clone_cd:float = 0.0
var _madara_mini_cd:float = 0.0
var _sakura_jump_cd:float = 0.0
var _sakura_charge:float = 0.0
var _spawn_timer:float = SPAWN_START
var _spawn_interval:float = SPAWN_INTERVAL_START
var _blood_pack_timer:float = 8.0
var _blood_pack_emergency_used:bool = false
var _intermission:float = 0.0
var _next_boss_at:float = BOSS_FIRST
var _boss_slot:int = 0
var _animal_defeated:bool = false
var _deva_countdown:float = -1.0
var _deva_spawned:bool = false
var _player_stun_t:float = 0.0
var _pending_boss_strikes:Array[Dictionary] =[]
var _king_of_hell_active:bool = false
var _king_of_hell_until:float = 0.0
var _king_summons:int = 0
var _preta_absorbed:int = 0
var _dash_active:bool = false
var _dash_dir:Vector2 = Vector2.ZERO
var _dash_remaining:float = 0.0
var _dash_speed:float = SAKURA_JUMP_SPEED
var _dash_start_pos:Vector2 = Vector2.ZERO
var _dash_prev_pos:Vector2 = Vector2.ZERO
var _dash_started_at:float = 0.0
var _dash_hit_ids:Dictionary ={}
var _dash_external_sync:bool = false
var _kirin_active:bool = false
var _kirin_pos:Vector2 = Vector2.ZERO
var _kirin_radius:float = 0.0
var _kirin_age:float = 0.0
var _kirin_ticks_done:int = 0
var _kirin_next_tick:float = 0.0
var _kirin_per_tick:float = 0.0
var _kirin_tick_interval:float = KIRIN_TICK_INTERVAL
var _kirin_ticks_total:int = KIRIN_TICKS
var _kirin_end_age:float = 0.0
var _sakura_ult_active:bool = false
var _sakura_ult_phase:String = ""
var _sakura_ult_t:float = 0.0
var _sakura_ult_dir:Vector2 = Vector2.ZERO
var _sakura_ult_damage:float = 0.0
var _sakura_ult_range:float = 0.0
var _sakura_ult_half_width:float = 0.0
var _sakura_ult_hit:bool = false
var _last_sakura_ult:Dictionary ={}
var _madara_susanoo_t:float = 0.0
var _madara_mini_impact:float = 0.0
var _madara_skill_lock:float = 0.0
var _madara_mini_lock:float = 0.0
var _madara_reborn_used:bool = false
var _madara_attack_anim:float = 0.0
var _madara_normal_attack_anim:float = 0.0
var _madara_cinematic_active:bool = false
var _madara_cin_t:float = 0.0
var _madara_cin_next_tick:float = 1.0
var _madara_cin_ticks:int = 0
var _madara_cin_first_impact:bool = false
var _madara_cin_second_impact:bool = false
var _madara_cin_cracked:bool = false
var _madara_cin_exploded:bool = false
var _last_fireball:Dictionary ={}
var _rng:= RandomNumberGenerator.new()
var _next_id:int = 1
var _next_orb_id:int = 1
var _next_blood_id:int = 1
var _next_clone_id:int = 1
var _next_minion_id:int = 1
var skill_cd:float:
    get:
        return _mini_cd()
var skill_cd_max:float:
    get:
        return _mini_cd_max()
var dash_cd:float:
    get:
        return _sakura_jump_cd if hero_id == "sakura" else 0.0
var dash_cd_max:float:
    get:
        return SAKURA_JUMP_CD if hero_id == "sakura" else 0.0
var ult_cd:float:
    get:
        return _ult_cd
var ult_cd_max:float:
    get:
        return _ult_cd_max
var boss_alive:bool:
    get:
        return not _current_boss().is_empty()
var boss_name:String:
    get:
        var b:= _current_boss()
        return "" if b.is_empty() else str(b.get("name", ""))
var boss_hp:float:
    get:
        var b:= _current_boss()
        return 0.0 if b.is_empty() else float(b.get("hp", 0.0))
var boss_max_hp:float:
    get:
        var b:= _current_boss()
        return 0.0 if b.is_empty() else float(b.get("max_hp", 0.0))
var boss_index:int:
    get:
        var b:= _current_boss()
        return -1 if b.is_empty() else int(b.get("kind", -1))
var boss_total:int:
    get:
        return BOSS_COUNT
var next_boss_in:float:
    get:
        if boss_alive:
            return 0.0
        if mode == "over" or mode == "win":
            return -1.0
        if _boss_slot < 5:
            return maxf(0.0, _next_boss_at - time)
        if _boss_slot == 5 and _animal_defeated and not _deva_spawned:
            return maxf(0.0, _deva_countdown)
        return -1.0
var next_boss_name:String:
    get:
        if boss_alive:
            return ""
        if mode == "over" or mode == "win":
            return ""
        if _boss_slot < 5:
            return str(BOSS_CONFIGS[_boss_slot]["name"])
        if _boss_slot == 5 and _animal_defeated and not _deva_spawned:
            return str(BOSS_CONFIGS[5]["name"])
        return ""
func _init() -> void:
    start("naruto", 0)
func start(hero_id:String, seed:int = 0) -> void:
    var id:= hero_id
    if not HEROES.has(id):
        id = "naruto"
    self.hero_id = id
    var h:Dictionary = HEROES[id]
    hero_name = str(h["name"])
    hero_color = str(h["color"])
    if seed == 0:
        _rng.randomize()
    else:
        _rng.seed = seed
    mode = "play"
    time = 0.0
    kills = 0
    victory = false
    bosses_defeated = 0
    killer_name = ""
    death_message = ""
    player_hp = HP_MAX
    player_max_hp = HP_MAX
    player_level = 1
    player_xp = 0.0
    player_xp_next = XP_NEXT_START
    player_pos = Vector2(W * 0.5, 700.0)
    player_facing = Vector2(1.0, 0.0)
    enemies.clear()
    minions.clear()
    projectiles.clear()
    xp_orbs.clear()
    blood_packs.clear()
    clones.clear()
    upgrades.clear()
    pending_levels = 0
    upgrades_chosen = 0
    shadow_level = 0
    atk_mult = 1.0
    atk_cd_mult = 1.0
    range_mult = 1.0
    attack_multi = 1
    skill_dmg_mult = 1.0
    skill_rad_mult = 1.0
    skill_cd_mult = 1.0
    pick_mult = 1.0
    xp_mult = 1.0
    move_mult = 1.0
    _attack_cd = 0.0
    _ult_cd = 0.0
    _fireball_cd = 0.0
    _shadow_clone_cd = 0.0
    _madara_mini_cd = 0.0
    _sakura_jump_cd = 0.0
    _sakura_charge = 0.0
    _dash_active = false
    _dash_dir = Vector2.ZERO
    _dash_remaining = 0.0
    _dash_speed = SAKURA_JUMP_SPEED
    _dash_start_pos = player_pos
    _dash_prev_pos = player_pos
    _dash_started_at = 0.0
    _dash_hit_ids.clear()
    _dash_external_sync = false
    _kirin_active = false
    _kirin_pos = Vector2.ZERO
    _kirin_radius = 0.0
    _kirin_age = 0.0
    _kirin_ticks_done = 0
    _kirin_next_tick = 0.0
    _kirin_per_tick = 0.0
    _kirin_tick_interval = KIRIN_TICK_INTERVAL
    _kirin_ticks_total = KIRIN_TICKS
    _kirin_end_age = 0.0
    _sakura_ult_active = false
    _sakura_ult_phase = ""
    _sakura_ult_t = 0.0
    _sakura_ult_dir = Vector2.ZERO
    _sakura_ult_damage = 0.0
    _sakura_ult_range = 0.0
    _sakura_ult_half_width = 0.0
    _sakura_ult_hit = false
    _last_sakura_ult ={}
    _madara_susanoo_t = 0.0
    _madara_mini_impact = 0.0
    _madara_skill_lock = 0.0
    _madara_mini_lock = 0.0
    _madara_reborn_used = false
    _madara_attack_anim = 0.0
    _madara_normal_attack_anim = 0.0
    _madara_cinematic_active = false
    _madara_cin_t = 0.0
    _madara_cin_next_tick = MADARA_METEOR_TICK_INTERVAL
    _madara_cin_ticks = 0
    _madara_cin_first_impact = false
    _madara_cin_second_impact = false
    _madara_cin_cracked = false
    _madara_cin_exploded = false
    _last_fireball ={}
    _spawn_timer = SPAWN_START
    _spawn_interval = SPAWN_INTERVAL_START
    _blood_pack_timer = _rand_range(BLOOD_PACK_TIMER_MIN, BLOOD_PACK_TIMER_MAX)
    _blood_pack_emergency_used = false
    _boss_slot = 0
    _next_boss_at = BOSS_FIRST
    _animal_defeated = false
    _deva_countdown = -1.0
    _deva_spawned = false
    _intermission = 0.0
    _player_stun_t = 0.0
    _pending_boss_strikes.clear()
    _king_of_hell_active = false
    _king_of_hell_until = 0.0
    _king_summons = 0
    _preta_absorbed = 0
    _next_id = 1
    _next_orb_id = 1
    _next_blood_id = 1
    _next_clone_id = 1
    _next_minion_id = 1
    _refresh_derived()
    _emit("run_start", {"hero_id":self.hero_id, "hero_name":hero_name})
    _set_banner("生存开始！每分钟迎战一名佩恩", 3.5, "info")
func set_player_pos(pos:Vector2) -> void:
    if is_nan(pos.x) or is_nan(pos.y) or is_inf(pos.x) or is_inf(pos.y):
        return
    if _dash_active and mode == "play" and pos != player_pos:
        _dash_external_sync = true
    player_pos = pos
func set_player_facing(dir:Vector2) -> void:
    if dir.length() > 0.001 and is_finite(dir.x) and is_finite(dir.y):
        player_facing = dir.normalized()
func update(dt:float) -> void:
    if dt <= 0.0 or is_nan(dt) or is_inf(dt):
        return
    dt = minf(dt, 0.1)
    if mode == "levelup":
        return
    if mode != "play":
        _decay(dt)
        return
    time += dt
    _attack_cd = maxf(0.0, _attack_cd - dt)
    _ult_cd = maxf(0.0, _ult_cd - dt)
    _sakura_jump_cd = maxf(0.0, _sakura_jump_cd - dt)
    _fireball_cd = maxf(0.0, _fireball_cd - dt)
    _shadow_clone_cd = maxf(0.0, _shadow_clone_cd - dt)
    _madara_mini_cd = maxf(0.0, _madara_mini_cd - dt)
    _madara_skill_lock = maxf(0.0, _madara_skill_lock - dt)
    if _madara_susanoo_t > 0.0:
        _madara_susanoo_t = maxf(0.0, _madara_susanoo_t - dt)
    _madara_attack_anim = maxf(0.0, _madara_attack_anim - dt)
    _madara_normal_attack_anim = maxf(0.0, _madara_normal_attack_anim - dt)
    _intermission = maxf(0.0, _intermission - dt)
    _player_stun_t = maxf(0.0, _player_stun_t - dt)
    if banner_t > 0.0:
        banner_t = maxf(0.0, banner_t - dt)
    _update_player(dt)
    if mode != "play":
        return
    _update_blood_packs(dt)
    _update_madara_mini(dt)
    _update_madara_meteor(dt)
    if mode != "play":
        return
    if _madara_cinematic_active:
        return
    _update_auto_attack(dt)
    if mode != "play":
        return
    _update_projectiles(dt)
    if mode != "play":
        return
    _update_kirin(dt)
    if mode != "play":
        return
    _update_shadow_clones(dt)
    if mode != "play":
        return
    _update_orbs(dt)
    if mode != "play":
        return
    _update_spawning(dt)
    _update_boss_schedule(dt)
    _update_pending_boss_strikes(dt)
    if mode != "play":
        return
    _update_enemies(dt)
    if mode != "play":
        return
    _update_rhinos(dt)
    if mode != "play":
        return
    _update_minions(dt)
    if mode != "play":
        return
func debug_set_player_hp(hp:float) -> void:
    player_hp = clampf(hp, 0.0, player_max_hp)
func debug_set_time(t:float) -> void:
    time = maxf(0.0, t)
func get_move_speed_px() -> float:
    if mode != "play":
        return 0.0
    if is_player_move_locked():
        return 0.0
    var spd:= PLAYER_SPEED * move_mult
    if hero_id == "madara" and _madara_susanoo_t > 0.0:
        spd *= MADARA_FULL_MOVE_MULT
    return spd
func is_player_move_locked() -> bool:
    if mode != "play":
        return true
    if _sakura_ult_active or _dash_active:
        return true
    if _player_stun_t > 0.0:
        return true
    if hero_id == "madara" and _madara_mini_lock > 0.0:
        return true
    return false
func is_player_invulnerable() -> bool:
    if mode != "play":
        return false
    if hero_id == "sakura":
        if _dash_active:
            return SAKURA_JUMP_INVULN
        return _sakura_ult_active and _sakura_ult_phase == "charge"
    if hero_id == "madara":
        return _madara_susanoo_t > 0.0 or _madara_mini_lock > 0.0
    return false
func get_dash_state() -> Dictionary:
    if not _dash_active or mode != "play":
        return{"active":false}
    return{
        "active":true,
        "dir":_dash_dir,
        "speed_px":_dash_speed,
        "distance_px":SAKURA_JUMP_DIST,
        "remaining_px":_dash_remaining,
        "remaining_s":_dash_remaining / maxf(_dash_speed, 0.001),
        "invulnerable":SAKURA_JUMP_INVULN,
        "start_pos":_dash_start_pos,
        "pos":player_pos,
        "elapsed_s":time - _dash_started_at,
        "hit_ids":_dash_hit_ids.duplicate(),
    }
func is_charging() -> bool:
    return hero_id == "sakura" and mode == "play" and not _dash_active and not _sakura_ult_active and _sakura_charge > 0.0
func get_charge_time() -> float:
    return _sakura_charge
func cast_skill(aim:Vector2 = Vector2.ZERO) -> bool:
    if mode != "play":
        return false
    match hero_id:
        "naruto":
            return _cast_shadow_clones()
        "sasuke":
            return _cast_fireball(aim)
        "sakura":
            return _cast_sakura_dash(aim)
        "madara":
            return _cast_madara_mini(aim)
    return false
func cast_ult(aim:Vector2 = Vector2.ZERO) -> bool:
    if mode != "play":
        return false
    match hero_id:
        "naruto":
            return _cast_naruto_ult(aim)
        "sasuke":
            return _cast_kirin(aim)
        "sakura":
            return _cast_sakura_ult(aim)
        "madara":
            return _cast_madara_meteor()
    return false
func cast_ult_hold(_aim:Vector2 = Vector2.ZERO) -> bool:
    if mode != "play" or hero_id != "madara":
        return false
    return _activate_madara_susanoo()
func player_attack() -> bool:
    if _attack_cd > 0.0 or mode != "play":
        return false
    if hero_id == "madara" and _madara_skill_lock > 0.0:
        return false
    if hero_id == "madara":
        return _madara_attack()
    if hero_id == "sakura":
        return _sakura_attack_now()
    _attack_cd = _attack_cd_max
    var style:= "rasengan"
    var mult:= 1.0
    if hero_id == "sasuke":
        style = "chidori"
        mult = 1.1
    var cand:Array[Dictionary] =[]
    for e in enemies:
        if not is_enemy_targetable(e):
            continue
        var d:float =(e.pos as Vector2).distance_to(player_pos) - float(e.radius)
        if d < _attack_range:
            cand.append({"id":int(e.id), "d":d, "pos":e.pos, "type":e.type, "name":e.name, "radius":float(e.radius)})
    cand.sort_custom(func(a:Dictionary, b:Dictionary) -> bool:return float(a.d) < float(b.d))
    if cand.is_empty():
        _emit("attack", {"style":"swing", "hero":hero_id, "pos":player_pos, "facing":player_facing, "targets":[], "dmg":_attack_dmg})
        return true
    var hits:Array[Dictionary] = cand.slice(0, maxi(1, attack_multi))
    player_facing =((hits[0].pos as Vector2) - player_pos).normalized() if(hits[0].pos as Vector2).distance_to(player_pos) > 0.001 else player_facing
    _emit("attack", {"style":style, "hero":hero_id, "pos":player_pos, "facing":player_facing, "targets":hits, "dmg":_attack_dmg * mult, "multi":maxi(1, attack_multi)})
    for k in range(hits.size() - 1, -1, -1):
        var idx:= _enemy_index_by_id(int(hits[k].id))
        if idx >= 0:
            _damage_enemy_at(idx, _attack_dmg * mult, false, "attack")
        if mode != "play":
            break
    _clear_minions_near(_attack_range, maxi(1, attack_multi))
    return true
func hurt_player(dmg:float, source:String = "环境") -> bool:
    if mode != "play":
        return false
    if dmg <= 0.0 or is_nan(dmg) or is_inf(dmg):
        return false
    if is_player_invulnerable():
        return false
    var amount:= dmg
    player_hp -= amount
    var lethal:= player_hp <= 0.0
    var can_reborn:= lethal and hero_id == "madara" and not _madara_reborn_used
    _emit("damage_number", {"pos":player_pos, "value":amount, "kind":"player", "source":source})
    _emit("player_hurt", {"value":amount, "hp_after":maxf(0.0, player_hp), "source":source, "pos":player_pos, "lethal":lethal, "revived":can_reborn})
    if can_reborn:
        _madara_reborn_used = true
        player_hp = maxf(MADARA_REBORN_MIN_HP, ceilf(player_max_hp * MADARA_REBORN_HP_RATIO))
        _set_banner("秽土转生！斑复活了", 2.6, "skill")
        _emit("revive", {"hp":player_hp, "pos":player_pos, "source":source})
        _emit("player_heal", {"value":player_hp, "hp_after":player_hp, "source":"edo_tensei", "pos":player_pos})
        return true
    if lethal:
        player_hp = 0.0
        mode = "over"
        killer_name = source if source != "" else "未知敌人"
        if not killer_name.begins_with("通灵兽"):
            for sp in SUMMONS:
                if str(sp["name"]) == killer_name:
                    killer_name = "通灵兽" + killer_name
                    break
        death_message = "你被" + killer_name + "击杀"
        _set_banner(death_message, 3.5, "bad")
        _clear_active_states_on_end()
        _emit("lose", {"time":time, "kills":kills, "level":player_level, "killer":killer_name, "message":death_message, "hp":0.0, "pos":player_pos})
        return true
    return true
func is_enemy_targetable(e:Dictionary) -> bool:
    if e.is_empty():
        return false
    if bool(e.get("stealthed", false)):
        return false
    return true
func get_boss_schedule() -> Array[Dictionary]:
    var out:Array[Dictionary] =[]
    for i in BOSS_COUNT:
        var cfg:Dictionary = BOSS_CONFIGS[i]
        out.append({
            "index":i,
            "name":cfg["name"],
            "replaces":cfg["replaces"],
            "model":cfg["model"],
            "unlock_at":(BOSS_FIRST + BOSS_INTERVAL * float(i)) if i < 5 else -1.0,
            "delay_after_prev":FINAL_BOSS_DELAY if i == 5 else 0.0,
            "final":i == 5,
        })
    return out
func add_xp(v:float) -> void:
    if mode == "over" or mode == "win":
        return
    if v <= 0.0 or is_nan(v) or is_inf(v):
        return
    player_xp += v
    var ups:= 0
    while player_xp >= player_xp_next:
        player_xp -= player_xp_next
        player_level += 1
        player_xp_next = float(roundi(player_xp_next * XP_NEXT_MULT + XP_NEXT_ADD))
        ups += 1
    if ups > 0:
        pending_levels += ups
        for k in ups:
            _emit("level_up", {"level":player_level - ups + 1 + k, "xp_next":player_xp_next, "pending_levels":pending_levels})
        if mode == "play":
            _open_choices()
func get_choices() -> Array[Dictionary]:
    return choices
func choose_upgrade(index:int) -> bool:
    if mode != "levelup":
        return false
    if index < 0 or index >= choices.size():
        return false
    var id:= str(choices[index]["id"])
    return _commit_choice(id)
func choose_upgrade_by_id(id:String) -> bool:
    if mode != "levelup":
        return false
    for c in choices:
        if str(c["id"]) == id:
            return _commit_choice(id)
    return false
func get_upgrade_pool_ids() -> Array[String]:
    var out:Array[String] =[]
    for u in _upgrade_pool():
        out.append(str(u["id"]))
    return out
func debug_grant_upgrade(id:String) -> bool:
    if not _grant_upgrade(id):
        return false
    upgrades_chosen += 1
    var def:= _find_upgrade_def(id)
    _emit("upgrade_chosen", {"id":id, "name":str(def.get("name", id)), "level":int(upgrades[id]), "source":"debug", "pending_levels":pending_levels})
    return true
func _commit_choice(id:String) -> bool:
    if mode != "levelup":
        return false
    if not _grant_upgrade(id):
        return false
    upgrades_chosen += 1
    var level:= int(upgrades[id])
    pending_levels = maxi(0, pending_levels - 1)
    var def:= _find_upgrade_def(id)
    _emit("upgrade_chosen", {"id":id, "name":str(def.get("name", id)), "level":level, "source":"choice", "pending_levels":pending_levels})
    if pending_levels > 0:
        _open_choices()
    else:
        choices.clear()
        if mode == "levelup":
            mode = "play"
    return true
func _grant_upgrade(id:String) -> bool:
    var def:= _find_upgrade_def(id)
    if def.is_empty():
        return false
    var cur:= int(upgrades.get(id, 0))
    if cur >= int(def["max"]):
        return false
    upgrades[id] = cur + 1
    _apply_upgrade_effect(id)
    _refresh_derived()
    if id == "shadow":
        _refresh_shadow_clones()
    return true
func _find_upgrade_def(id:String) -> Dictionary:
    for u in UPGRADES:
        if str(u["id"]) == id:
            return u
    if id == "shadow" and hero_id == "naruto":
        return SHADOW_UPGRADE
    return{}
func _apply_upgrade_effect(id:String) -> void:
    match id:
        "atk":
            atk_mult *= 1.25
        "spd":
            atk_cd_mult *= 0.85
        "rng":
            range_mult *= 1.25
        "multi":
            attack_multi += 1
        "skdmg":
            skill_dmg_mult *= 1.3
        "skrad":
            skill_rad_mult *= 1.2
        "skcd":
            skill_cd_mult *= 0.82
        "hp":
            var old:= player_hp
            player_max_hp += 20.0
            player_hp = player_max_hp
            _emit("player_heal", {"value":player_hp - old, "hp_after":player_hp, "source":"upgrade_hp", "pos":player_pos})
        "heal":
            var old2:= player_hp
            player_hp = minf(player_max_hp, player_hp + 35.0)
            if player_hp - old2 > 0.0:
                _emit("player_heal", {"value":player_hp - old2, "hp_after":player_hp, "source":"upgrade_heal", "pos":player_pos})
        "pick":
            pick_mult *= 1.4
        "xp":
            xp_mult *= 1.2
        "spd2":
            move_mult *= 1.05
        "shadow":
            shadow_level = mini(4, shadow_level + 1)
func _upgrade_pool() -> Array[Dictionary]:
    var pool:Array[Dictionary] =[]
    for u in UPGRADES:
        var id:= str(u["id"])
        if hero_id == "madara" and(id == "skrad" or id == "multi"):
            continue
        if id == "multi" and hero_id != "naruto" and hero_id != "sasuke":
            continue
        if int(upgrades.get(id, 0)) < int(u["max"]):
            pool.append(u)
    if hero_id == "naruto" and int(upgrades.get("shadow", 0)) < int(SHADOW_UPGRADE["max"]):
        pool.append(SHADOW_UPGRADE)
    return pool
func _roll_choices() -> Array[Dictionary]:
    var pool:= _upgrade_pool()
    for k in range(pool.size() - 1, 0, -1):
        var j:= _rng.randi_range(0, k)
        var tmp:Dictionary = pool[k]
        pool[k] = pool[j]
        pool[j] = tmp
    var out:Array[Dictionary] =[]
    var n:= mini(3, pool.size())
    for i in n:
        var u:Dictionary = pool[i]
        var id:= str(u["id"])
        var lv:= int(upgrades.get(id, 0))
        out.append({
            "id":id,
            "name":str(u["name"]),
            "desc":str(u["desc"]),
            "level":lv,
            "max":int(u["max"]),
            "next_level":lv + 1,
            "is_shadow":id == "shadow",
        })
    return out
func _open_choices() -> void:
    choices = _roll_choices()
    if choices.is_empty():
        pending_levels = 0
        if mode == "levelup":
            mode = "play"
        return
    mode = "levelup"
    _emit("levelup_open", {"choices":choices.duplicate(true), "pending_levels":pending_levels, "level":player_level})
func get_snapshot() -> Dictionary:
    var hero:Dictionary = HEROES.get(hero_id, HEROES["naruto"])
    var mini_cd:= _mini_cd()
    var mini_max:= _mini_cd_max()
    var b:= _current_boss()
    return{
        "hero_id":hero_id,
        "hero_name":hero_name,
        "hero_color":hero_color,
        "skill_name":str(hero.get("skill_name", "")),
        "mini_name":str(hero.get("mini_name", "")),
        "skill_desc":str(hero.get("skill_desc", "")),
        "mini_desc":str(hero.get("mini_desc", "")),
        "mode":mode,
        "time":time,
        "kills":kills,
        "player_hp":player_hp,
        "player_max_hp":player_max_hp,
        "player_hp_ceil":ceili(player_hp),
        "player_level":player_level,
        "player_xp":player_xp,
        "player_xp_next":player_xp_next,
        "player_pos":player_pos,
        "player_facing":player_facing,
        "move_speed_px":get_move_speed_px(),
        "move_locked":is_player_move_locked(),
        "invulnerable":is_player_invulnerable(),
        "attack_dmg":_attack_dmg,
        "attack_range":_attack_range,
        "skill_damage":_skill_damage,
        "skill_radius":_skill_radius,
        "attack_cd":_attack_cd,
        "attack_cd_max":_attack_cd_max,
        "attack_multi":attack_multi,
        "skill_cd":mini_cd,
        "skill_cd_max":mini_max,
        "ult_cd":_ult_cd,
        "ult_cd_max":_ult_cd_max,
        "dash_cd":dash_cd,
        "dash_cd_max":dash_cd_max,
        "fireball_cd":_fireball_cd,
        "shadow_clone_cd":_shadow_clone_cd,
        "madara_mini_cd":_madara_mini_cd,
        "sakura_jump_cd":_sakura_jump_cd,
        "is_charging":is_charging(),
        "charge_time":_sakura_charge,
        "charge_max":SAKURA_CHARGE_MAX,
        "sakura_charge":_sakura_charge,
        "sakura_ult_active":_sakura_ult_active and mode == "play",
        "sakura_ult_phase":_sakura_ult_phase if mode == "play" else "",
        "last_sakura_ult":_last_sakura_ult,
        "dash_state":get_dash_state(),
        "shadow_level":shadow_level,
        "shadow_clone_count":_shadow_clone_count(),
        "shadow_clone_inherit":_shadow_clone_inherit(),
        "kirin_active":_kirin_active and mode == "play",
        "kirin_pos":_kirin_pos,
        "kirin_radius":_kirin_radius,
        "kirin_age":_kirin_age,
        "kirin_ticks_done":_kirin_ticks_done,
        "last_fireball":_last_fireball,
        "susanoo_time":_madara_susanoo_t,
        "madara_skill_lock":_madara_skill_lock,
        "madara_mini_lock":_madara_mini_lock,
        "madara_mini_impact":_madara_mini_impact,
        "madara_reborn_used":_madara_reborn_used,
        "madara_reborn_available":hero_id == "madara" and not _madara_reborn_used,
        "madara_meteor_active":_madara_cinematic_active and mode == "play",
        "madara_meteor_ticks":_madara_cin_ticks,
        "madara_attack_anim":_madara_attack_anim,
        "madara_normal_attack_anim":_madara_normal_attack_anim,
        "enemies":enemies,
        "minions":minions,
        "projectiles":projectiles,
        "xp_orbs":xp_orbs,
        "blood_packs":blood_packs,
        "clones":clones,
        "boss_alive":not b.is_empty(),
        "boss_name":"" if b.is_empty() else str(b.get("name", "")),
        "boss_hp":0.0 if b.is_empty() else float(b.get("hp", 0.0)),
        "boss_max_hp":0.0 if b.is_empty() else float(b.get("max_hp", 0.0)),
        "boss_index":-1 if b.is_empty() else int(b["kind"]),
        "boss_total":BOSS_COUNT,
        "bosses_defeated":bosses_defeated,
        "next_boss_in":next_boss_in,
        "next_boss_name":next_boss_name,
        "upgrades":upgrades.duplicate(),
        "upgrades_chosen":upgrades_chosen,
        "pending_levels":pending_levels,
        "choices":choices,
        "pick_range":_eff_pick_range(),
        "xp_mult":xp_mult,
        "move_mult":move_mult,
        "range_mult":range_mult,
        "atk_mult":atk_mult,
        "atk_cd_mult":atk_cd_mult,
        "skill_dmg_mult":skill_dmg_mult,
        "skill_rad_mult":skill_rad_mult,
        "skill_cd_mult":skill_cd_mult,
        "banner":{"text":banner_text, "t":banner_t, "kind":banner_kind},
        "banner_text":banner_text,
        "banner_t":banner_t,
        "banner_kind":banner_kind,
        "victory":victory,
        "killer_name":killer_name,
        "death_message":death_message,
        "intermission":_intermission,
        "deva_countdown":_deva_countdown,
        "animal_defeated":_animal_defeated,
        "boss_slot":_boss_slot,
        "player_stun_t":_player_stun_t,
        "pending_boss_strikes":_pending_boss_strikes.size(),
        "king_of_hell_active":_king_of_hell_active,
        "king_summons":_king_summons,
        "preta_absorbed":_preta_absorbed,
    }
func debug_spawn_enemy(type:String, pos:Vector2 = RANDOM_POS, overrides:Dictionary ={}) -> int:
    if not ENEMY_TYPE_TO_SUMMON.has(type):
        return -1
    var e:= _spawn_normal_enemy(type, pos, overrides)
    return int(e.get("id", -1))
func debug_spawn_boss(index:int, pos:Vector2 = RANDOM_POS, overrides:Dictionary ={}) -> int:
    if index < 0 or index >= BOSS_COUNT:
        return -1
    var e:= _spawn_boss(index, pos, overrides)
    return int(e.get("id", -1))
func debug_kill_enemy(id:int) -> bool:
    for i in range(enemies.size() - 1, -1, -1):
        if int(enemies[i]["id"]) == id:
            _damage_enemy_at(i, 1000000000000.0, true, "debug")
            return true
    return false
func debug_spawn_xp_orb(pos:Vector2, value:float = 3.0) -> int:
    var o:= _make_orb(pos, value)
    xp_orbs.append(o)
    return int(o["id"])
func debug_spawn_blood_pack(pos:Vector2, emergency:bool = false) -> int:
    var b:={"id":_next_blood_id, "pos":pos, "t":0.0, "emergency":emergency}
    _next_blood_id += 1
    blood_packs.append(b)
    if blood_packs.size() > BLOOD_PACK_MAX_ACTIVE:
        blood_packs.pop_front()
    return int(b["id"])
func _emit(kind:String, data:Dictionary ={}) -> void:
    event.emit(kind, data)
func _set_banner(text:String, t:float, kind:String) -> void:
    banner_text = text
    banner_t = maxf(0.0, t)
    banner_kind = kind
    _emit("banner", {"text":banner_text, "t":banner_t, "kind":banner_kind})
func _randf() -> float:
    return _rng.randf()
func _rand_range(a:float, b:float) -> float:
    return _rng.randf_range(a, b)
func _camera_pos() -> Vector2:
    return player_pos - Vector2((W / MAP_SCALE) * 0.5, (VIEW_H / MAP_SCALE) * 0.5)
func _random_edge_point() -> Vector2:
    var tries:= 0
    var fallback:= player_pos
    while tries < 12:
        tries += 1
        var angle:= _randf() * TAU
        var radius_px:= _rand_range(200.0, 300.0)
        var offset:= Vector2(cos(angle), sin(angle)) * radius_px
        var p:= player_pos + offset
        fallback = p
        if spawn_offset_loaded.is_valid():
            if bool(spawn_offset_loaded.call(offset)):
                return p
        else:
            return p
    return fallback
func _random_offscreen_point() -> Vector2:
    var tries:= 0
    var fallback:= player_pos
    while tries < 12:
        tries += 1
        var angle:= _randf() * TAU
        var radius_px:= _rand_range(240.0, 340.0)
        var offset:= Vector2(cos(angle), sin(angle)) * radius_px
        var p:= player_pos + offset
        fallback = p
        if spawn_offset_loaded.is_valid():
            if bool(spawn_offset_loaded.call(offset)):
                return p
        else:
            return p
    return fallback
func _current_boss() -> Dictionary:
    for e in enemies:
        if bool(e.get("boss", false)):
            return e
    return{}
func _alive_boss_count() -> int:
    var n:= 0
    for e in enemies:
        if bool(e.get("boss", false)):
            n += 1
    return n
func _enemy_index_by_id(id:int) -> int:
    for i in enemies.size():
        if int(enemies[i]["id"]) == id:
            return i
    return -1
func _enemy_by_id(id:int) -> Dictionary:
    var idx:= _enemy_index_by_id(id)
    return{} if idx < 0 else enemies[idx]
func _clone_index_by_id(id:int) -> int:
    for i in clones.size():
        if int(clones[i]["id"]) == id:
            return i
    return -1
func _nearest_targetable_enemy(from:Vector2) -> Dictionary:
    var found:Dictionary ={}
    var best:= INF
    for e in enemies:
        if not is_enemy_targetable(e):
            continue
        var d:float =(e.pos as Vector2).distance_to(from)
        if d < best:
            best = d
            found = e
    return found
func _nearest_clone(from:Vector2) -> Dictionary:
    var found:Dictionary ={}
    var best:= INF
    for c in clones:
        var d:float =(c.pos as Vector2).distance_to(from)
        if d < best:
            best = d
            found = c
    return found
func _facing_or_default(fallback:Vector2) -> Vector2:
    if player_facing.length() > 0.001:
        return player_facing.normalized()
    return fallback.normalized() if fallback.length() > 0.001 else Vector2(1.0, 0.0)
func _resolve_dir(aim:Vector2, fallback:Vector2) -> Vector2:
    if aim.length() > 0.001:
        return aim.normalized()
    var tgt:= _nearest_targetable_enemy(player_pos)
    if not tgt.is_empty():
        var rel:Vector2 =(tgt.pos as Vector2) - player_pos
        if rel.length() > 0.001:
            return rel.normalized()
    return _facing_or_default(fallback)
func _is_large_enemy(e:Dictionary) -> bool:
    return bool(e.get("boss", false)) or float(e.get("radius", 0.0)) >= SAKURA_LARGE_RADIUS
func _eff_pick_range() -> float:
    return PICK_RANGE_BASE * pick_mult
func _shadow_clone_count() -> int:
    return mini(SHADOW_CLONE_MAX_COUNT, SHADOW_CLONE_BASE_COUNT + SHADOW_CLONE_COUNT_PER_LV * shadow_level)
func _shadow_clone_inherit() -> float:
    return minf(SHADOW_CLONE_MAX_INHERIT, SHADOW_CLONE_BASE_INHERIT + SHADOW_CLONE_INHERIT_PER_LV * float(shadow_level))
func _sakura_kunai_range() -> float:
    return SAKURA_KUNAI_RANGE * range_mult
func _sakura_punch_range() -> float:
    return SAKURA_PUNCH_RANGE * range_mult
func _kirin_cast_range() -> float:
    return KIRIN_CAST_RANGE * skill_rad_mult
func _mini_cd() -> float:
    match hero_id:
        "naruto":
            return _shadow_clone_cd
        "sasuke":
            return _fireball_cd
        "sakura":
            return _sakura_jump_cd
        "madara":
            return _madara_mini_cd
    return 0.0
func _mini_cd_max() -> float:
    match hero_id:
        "naruto":
            return SHADOW_CLONE_CD * skill_cd_mult
        "sasuke":
            return FIREBALL_CD * skill_cd_mult
        "sakura":
            return SAKURA_JUMP_CD
        "madara":
            return MADARA_MINI_CD
    return 0.0
func _refresh_derived() -> void:
    var h:Dictionary = HEROES.get(hero_id, HEROES["naruto"])
    _attack_dmg = ATTACK_DMG_BASE * atk_mult
    _attack_range = ATTACK_RANGE * range_mult
    _attack_cd_max = ATTACK_CD *(MADARA_ATTACK_CD_MULT if hero_id == "madara" else 1.0) * atk_cd_mult
    _skill_radius = float(h["skill_radius"]) * skill_rad_mult
    _skill_damage = float(h["skill_damage"]) * skill_dmg_mult
    _ult_cd_max = float(h["ult_cd"]) * skill_cd_mult
func _clear_active_states_on_end() -> void:
    _kirin_active = false
    _sakura_ult_active = false
    _sakura_ult_phase = ""
    _dash_active = false
    _madara_cinematic_active = false
    _player_stun_t = 0.0
    _pending_boss_strikes.clear()
    clones.clear()
func _decay(dt:float) -> void:
    if banner_t > 0.0:
        banner_t = maxf(0.0, banner_t - dt)
    _madara_attack_anim = maxf(0.0, _madara_attack_anim - dt)
    _madara_normal_attack_anim = maxf(0.0, _madara_normal_attack_anim - dt)
    _kirin_active = false
    _sakura_ult_active = false
    _sakura_ult_phase = ""
    _dash_active = false
    clones.clear()
func _update_player(dt:float) -> void:
    if hero_id == "sakura" and _sakura_ult_active:
        _update_sakura_ult(dt)
        return
    if hero_id == "sakura" and _dash_active:
        _update_sakura_dash(dt)
        return
    if hero_id == "madara" and _madara_mini_lock > 0.0:
        _madara_mini_lock = maxf(0.0, _madara_mini_lock - dt)
        return
    if hero_id == "sakura":
        _update_sakura_charge_and_attack(dt)
func _sakura_find_targets(count:int) -> Array[Dictionary]:
    var n:= maxi(1, count)
    var cand:Array[Dictionary] =[]
    var rng_px:= _sakura_kunai_range()
    for e in enemies:
        if not is_enemy_targetable(e):
            continue
        var d:float =(e.pos as Vector2).distance_to(player_pos) - float(e.radius)
        if d <= rng_px:
            cand.append({"e":e, "d":d})
    cand.sort_custom(func(a:Dictionary, b:Dictionary) -> bool:return float(a.d) < float(b.d))
    var out:Array[Dictionary] =[]
    for k in mini(n, cand.size()):
        out.append(cand[k]["e"])
    return out
func _update_sakura_charge_and_attack(dt:float) -> void:
    var targets:= _sakura_find_targets(maxi(1, attack_multi))
    if targets.is_empty():
        _sakura_charge = minf(SAKURA_CHARGE_MAX, _sakura_charge + dt)
        return
    if _attack_cd > 0.0:
        return
    _sakura_attack(targets[0], targets)
func _sakura_attack_now() -> bool:
    if _attack_cd > 0.0 or mode != "play":
        return false
    var targets:= _sakura_find_targets(1)
    if targets.is_empty():
        return false
    return _sakura_attack(targets[0], targets)
func _sakura_attack(tgt:Dictionary, targets:Array[Dictionary]) -> bool:
    var base_dmg:= _attack_dmg
    if targets.is_empty():
        targets =[tgt]
    _attack_cd = _attack_cd_max
    var tgt_pos:Vector2 = tgt["pos"]
    var rel_t:Vector2 = tgt_pos - player_pos
    if rel_t.length() > 0.001:
        player_facing = rel_t.normalized()
    if tgt_pos.distance_to(player_pos) - float(tgt["radius"]) <= _sakura_punch_range():
        var charge:= clampf(_sakura_charge, 0.0, SAKURA_CHARGE_MAX)
        var full:= charge >= SAKURA_CHARGE_MAX - SAKURA_CHARGE_EPS
        var mult:= 1.0 + charge * SAKURA_CHARGE_PER_SEC
        var punch_dmg:= base_dmg * mult * 1.25
        _sakura_charge = 0.0
        var punch_list:Array[Dictionary] =[]
        var direct_ids:Dictionary ={}
        for e in enemies:
            if not is_enemy_targetable(e):
                continue
            if(e.pos as Vector2).distance_to(player_pos) - float(e.radius) <= _sakura_punch_range():
                punch_list.append({"id":int(e.id), "pos":e.pos, "type":e.type, "name":e.name})
                direct_ids[int(e.id)] = true
        if punch_list.is_empty():
            punch_list.append({"id":int(tgt["id"]), "pos":tgt_pos, "type":tgt["type"], "name":tgt["name"]})
            direct_ids[int(tgt["id"])] = true
        _emit("attack", {"style":"punch", "hero":"sakura", "pos":player_pos, "facing":player_facing,
            "targets":punch_list, "dmg":punch_dmg, "charge":charge, "full":full, "multi":maxi(1, attack_multi)})
        for pd in punch_list:
            var idx:= _enemy_index_by_id(int(pd["id"]))
            if idx >= 0:
                _damage_enemy_at(idx, punch_dmg, false, "sakura_punch")
            if mode != "play":
                break
        if full and mode == "play":
            _sakura_burst(tgt_pos, punch_dmg, int(tgt["id"]), direct_ids)
        return true
    var ke:Dictionary = targets[0]
    var rel:Vector2 =(ke["pos"] as Vector2) - player_pos
    var dirlen:= rel.length()
    if dirlen <= 0.001:
        dirlen = 1.0
    var dir:= rel / dirlen
    var assign_targets:= targets.size() > 1
    projectiles.append({
        "kind":"sakura_kunai", "pos":player_pos, "vel":dir * SAKURA_KUNAI_SPEED, "traveled":0.0,
        "range":_sakura_kunai_range() + SAKURA_KUNAI_RANGE_EXTRA, "damage":base_dmg,
        "target_id":(int(ke["id"]) if assign_targets else -1), "radius":SAKURA_KUNAI_HIT_RADIUS,
        "t":0.0, "color":"#ff9ec4",
    })
    _emit("attack", {"style":"sakura_throw", "hero":"sakura", "pos":player_pos, "facing":dir,
        "targets":[{"id":int(ke["id"]), "pos":ke["pos"], "type":ke["type"], "name":ke["name"]}],
        "dmg":base_dmg, "charge":clampf(_sakura_charge, 0.0, SAKURA_CHARGE_MAX)})
    return true
func _sakura_burst(center:Vector2, damage:float, primary_id:int, direct_ids:Dictionary) -> void:
    var radius:= SAKURA_AOE_RADIUS
    for i in range(enemies.size() - 1, -1, -1):
        if i >= enemies.size():
            continue
        var e:Dictionary = enemies[i]
        if int(e.id) == primary_id or direct_ids.has(int(e.id)):
            continue
        var d:float =(e.pos as Vector2).distance_to(center)
        if d <= radius + float(e.radius):
            var t:= minf(1.0, d / radius)
            var factor:= 1.0 -(1.0 - SAKURA_AOE_MIN) * t
            _damage_enemy_at(i, damage * factor, false, "sakura_burst")
        if mode != "play":
            break
    for m in range(minions.size() - 1, -1, -1):
        if(minions[m]["pos"] as Vector2).distance_to(center) <= radius:
            minions.remove_at(m)
    _emit("explosion", {"source":"sakura_burst", "pos":center, "radius":radius, "color":"#ff9ec4", "damage":damage})
func _cast_sakura_dash(aim:Vector2) -> bool:
    if _sakura_jump_cd > 0.0 or _dash_active or _sakura_ult_active:
        return false
    var dir:= _resolve_dir(aim, Vector2(1.0, 0.0))
    if dir.length() <= 0.001:
        return false
    _sakura_jump_cd = SAKURA_JUMP_CD
    _sakura_charge = 0.0
    _dash_active = true
    _dash_dir = dir
    _dash_remaining = SAKURA_JUMP_DIST
    _dash_speed = SAKURA_JUMP_SPEED
    _dash_start_pos = player_pos
    _dash_prev_pos = player_pos
    _dash_started_at = time
    _dash_hit_ids.clear()
    _dash_external_sync = false
    player_facing = dir
    var total_s:= SAKURA_JUMP_DIST / SAKURA_JUMP_SPEED
    _emit("skill", {"hero":"sakura", "skill":"sakura_dash", "pos":player_pos, "dir":dir,
        "distance_px":SAKURA_JUMP_DIST, "speed_px":SAKURA_JUMP_SPEED, "invulnerable":SAKURA_JUMP_INVULN})
    _emit("dash", {"active":true, "dir":dir, "speed_px":SAKURA_JUMP_SPEED, "distance_px":SAKURA_JUMP_DIST,
        "remaining_px":SAKURA_JUMP_DIST, "remaining_s":total_s, "invulnerable":SAKURA_JUMP_INVULN,
        "start_pos":player_pos, "pos":player_pos, "reason":""})
    return true
func _update_sakura_dash(dt:float) -> void:
    if not _dash_active:
        return
    var start_pos:= _dash_prev_pos
    var moved:= 0.0
    if _dash_external_sync:
        var delta:= player_pos - start_pos
        moved = clampf(delta.dot(_dash_dir), 0.0, _dash_remaining)
        _dash_external_sync = false
    if moved <= 0.0001:
        moved = minf(_dash_speed * dt, _dash_remaining)
    if moved <= 0.0:
        if _dash_remaining <= 0.001:
            _end_dash("complete")
        return
    var end_pos:= start_pos + _dash_dir * moved
    var seg:= end_pos - start_pos
    var l2:= seg.length_squared()
    var cand:Array[Dictionary] =[]
    if l2 > 0.0:
        for e in enemies:
            if _dash_hit_ids.has(int(e.id)):
                continue
            var rel:Vector2 =(e.pos as Vector2) - start_pos
            var t_unclamped:= rel.dot(seg) / l2
            if t_unclamped < 0.0 or t_unclamped > 1.0:
                continue
            var q:= start_pos + seg * t_unclamped
            if(e.pos as Vector2).distance_to(q) <= float(e.radius) + PLAYER_RADIUS:
                cand.append({"id":int(e.id), "t":t_unclamped})
    cand.sort_custom(func(a:Dictionary, b:Dictionary) -> bool:return float(a.t) < float(b.t))
    var stop_t:= 1.0
    var stopped:= false
    var hit_any:= false
    var hit_names:Array[String] =[]
    for c in cand:
        var idx:= _enemy_index_by_id(int(c["id"]))
        if idx < 0:
            continue
        var e:Dictionary = enemies[idx]
        _dash_hit_ids[int(e.id)] = true
        hit_any = true
        hit_names.append(str(e.name))
        _damage_enemy_at(idx, SAKURA_JUMP_DAMAGE, false, "sakura_dash")
        if float(e.hp) > 0.0 and _is_large_enemy(e):
            var idx2:= _enemy_index_by_id(int(e.id))
            if idx2 >= 0:
                _damage_enemy_at(idx2, SAKURA_JUMP_EXTRA, false, "sakura_dash")
        if _is_large_enemy(e):
            stop_t = minf(stop_t, float(c["t"]))
            stopped = true
            break
        if mode != "play":
            break
    var move_t:= stop_t if stopped else 1.0
    player_pos = start_pos + _dash_dir * moved * move_t
    _dash_prev_pos = player_pos
    var consumed:= moved * move_t
    _dash_remaining = maxf(0.0, _dash_remaining - consumed)
    if hit_any:
        _emit("dash_hit", {"pos":player_pos, "dir":_dash_dir, "targets":hit_names, "stopped":stopped,
            "damage":SAKURA_JUMP_DAMAGE, "extra_damage":SAKURA_JUMP_EXTRA})
    if stopped:
        _end_dash("hit_large")
    elif mode != "play":
        _end_dash("mode_" + mode)
    elif _dash_remaining <= 0.001:
        _end_dash("complete")
func _end_dash(reason:String) -> void:
    var was:= _dash_active
    _dash_active = false
    _dash_remaining = 0.0
    _dash_external_sync = false
    if was:
        _emit("dash", {"active":false, "reason":reason, "pos":player_pos, "dir":_dash_dir,
            "hit_ids":_dash_hit_ids.keys(), "remaining_px":0.0})
func _cast_sakura_ult(aim:Vector2) -> bool:
    if _ult_cd > 0.0 or _sakura_ult_active or _dash_active:
        return false
    var dir:= _resolve_dir(aim, Vector2(1.0, 0.0))
    if dir.length() <= 0.001:
        return false
    _ult_cd = _ult_cd_max
    _sakura_ult_active = true
    _sakura_ult_phase = "charge"
    _sakura_ult_t = 0.0
    _sakura_ult_dir = dir
    _sakura_ult_damage = _skill_damage
    _sakura_ult_range = _skill_radius
    _sakura_ult_half_width = SAKURA_ULT_HALF_WIDTH * skill_rad_mult
    _sakura_ult_hit = false
    _sakura_charge = 0.0
    player_facing = dir
    _emit("ult", {"hero":"sakura", "skill":"serious_punch", "pos":player_pos, "dir":dir,
        "range":_sakura_ult_range, "half_width":_sakura_ult_half_width, "damage":_sakura_ult_damage,
        "charge_duration":SAKURA_ULT_CHARGE, "release_duration":SAKURA_ULT_RELEASE,
        "invulnerable_during_charge":true})
    _set_banner("认真一拳 · 蓄力中…", 0.8, "skill")
    return true
func _update_sakura_ult(dt:float) -> void:
    if not _sakura_ult_active:
        return
    _sakura_ult_t += dt
    if _sakura_ult_phase == "charge":
        if _sakura_ult_t >= SAKURA_ULT_CHARGE:
            _sakura_ult_phase = "release"
            _sakura_ult_t = 0.0
            _sakura_ult_hit = true
            _execute_sakura_ult()
    elif _sakura_ult_phase == "release" and _sakura_ult_t >= SAKURA_ULT_RELEASE:
        _sakura_ult_active = false
        _sakura_ult_phase = ""
func _execute_sakura_ult() -> void:
    var origin:= player_pos
    var dir:= _sakura_ult_dir
    var hw:= _sakura_ult_half_width
    var rng_len:= _sakura_ult_range
    var candidates:Array[Dictionary] =[]
    var primary:Dictionary ={}
    for e in enemies:
        var rel:Vector2 =(e.pos as Vector2) - origin
        var along:= rel.dot(dir)
        if along < - float(e.radius) or along > rng_len + float(e.radius):
            continue
        var at:= clampf(along, 0.0, rng_len)
        var lateral:=(rel - dir * at).length()
        if lateral > hw + float(e.radius):
            continue
        var c:={"id":int(e.id), "along":along, "pos":e.pos}
        candidates.append(c)
        if primary.is_empty() or along < float(primary["along"]):
            primary = c
    var splash:Array[Dictionary] =[]
    if not primary.is_empty():
        for c in candidates:
            if int(c["id"]) != int(primary["id"]) and float(c["along"]) > float(primary["along"]) + 0.001:
                splash.append(c)
    var splash_dmg:= _sakura_ult_damage * SAKURA_ULT_SPLASH
    var primary_hit:= false
    var primary_pos:= origin + dir * minf(SAKURA_ULT_FALLBACK_HIT_DIST, rng_len)
    if not primary.is_empty():
        primary_pos = primary["pos"]
        var p_idx:= _enemy_index_by_id(int(primary["id"]))
        if p_idx >= 0:
            primary_hit = _damage_enemy_at(p_idx, _sakura_ult_damage, false, "sakura_ult")
    if mode == "play":
        for c in splash:
            var s_idx:= _enemy_index_by_id(int(c["id"]))
            if s_idx >= 0:
                _damage_enemy_at(s_idx, splash_dmg, false, "sakura_ult")
            if mode != "play":
                break
    for m in range(minions.size() - 1, -1, -1):
        var mm:Dictionary = minions[m]
        var mx:Vector2 =(mm["pos"] as Vector2) - origin
        var mal:= mx.dot(dir)
        if mal < - float(mm["radius"]) or mal > rng_len + float(mm["radius"]):
            continue
        var mat:= clampf(mal, 0.0, rng_len)
        var mlat:=(mx - dir * mat).length()
        if mlat <= hw + float(mm["radius"]):
            minions.remove_at(m)
    var splash_ids:Array[int] =[]
    for c in splash:
        splash_ids.append(int(c["id"]))
    var primary_id:= -1 if primary.is_empty() else int(primary["id"])
    _last_sakura_ult ={
        "origin":origin, "dir":dir, "range":rng_len, "half_width":hw,
        "primary_id":primary_id, "primary_hit":primary_hit,
        "primary_damage":_sakura_ult_damage, "splash_damage":splash_dmg,
        "splash_ids":splash_ids, "hit_pos":primary_pos,
    }
    _emit("sakura_ult_hit", {
        "origin":origin, "dir":dir, "range":rng_len, "half_width":hw,
        "primary_id":primary_id, "primary_hit":primary_hit, "primary_pos":primary_pos,
        "primary_damage":_sakura_ult_damage, "splash_ids":splash_ids, "splash_damage":splash_dmg,
        "hit_pos":primary_pos,
    })
    _emit("screen_shake", {"duration":0.42, "strength":1.15, "pos":primary_pos})
    _emit("screen_flash", {"duration":0.24, "strength":0.9, "pos":primary_pos})
    _set_banner("怪力·认真一拳！", 1.6, "skill")
    if mode != "play":
        _sakura_ult_active = false
        _sakura_ult_phase = ""
func _cast_madara_mini(aim:Vector2) -> bool:
    if _madara_mini_cd > 0.0:
        return false
    if _madara_cinematic_active:
        return false
    _madara_mini_cd = MADARA_MINI_CD
    _madara_skill_lock = maxf(_madara_skill_lock, MADARA_SLASH_LOCK_TIME)
    if _madara_susanoo_t > 0.0:
        var dir:= _facing_or_default(Vector2(1.0, 0.0))
        if aim.length() > 0.001:
            dir = aim.normalized()
        player_facing = dir
        var slash_dmg:= _skill_damage * MADARA_SLASH_DMG_MULT
        var victims:Array[int] =[]
        for e in enemies:
            var rel:Vector2 =(e.pos as Vector2) - player_pos
            var along:= rel.dot(dir)
            var side:= absf(rel.x *(- dir.y) + rel.y * dir.x)
            if along >= 0.0 and along <= MADARA_SLASH_LEN + float(e.radius) and side <= MADARA_SLASH_HALF_WIDTH + float(e.radius):
                victims.append(int(e.id))
        _emit("skill", {"hero":"madara", "skill":"susanoo_slash", "pos":player_pos, "dir":dir,
            "length":MADARA_SLASH_LEN, "half_width":MADARA_SLASH_HALF_WIDTH, "damage":slash_dmg})
        for vid in victims:
            var idx:= _enemy_index_by_id(vid)
            if idx >= 0:
                _damage_enemy_at(idx, slash_dmg, false, "madara_slash")
            if mode != "play":
                break
        _set_banner("须佐双刀·地裂斩！", 1.4, "skill")
        return true
    var radius:= MADARA_SLAM_RADIUS * skill_rad_mult
    _madara_skill_lock = maxf(_madara_skill_lock, MADARA_SLAM_LOCK_TIME)
    _madara_mini_lock = MADARA_SLAM_LOCK_TIME
    _madara_mini_impact = MADARA_SLAM_IMPACT_DELAY
    _emit("skill", {"hero":"madara", "skill":"half_slam", "pos":player_pos, "facing":player_facing, "radius":radius,
        "damage":_skill_damage * MADARA_SLAM_DMG_MULT, "delay":MADARA_SLAM_IMPACT_DELAY,
        "lock":MADARA_SLAM_LOCK_TIME, "invulnerable":true})
    _set_banner("半身须佐·双拳砸地！", 1.2, "skill")
    return true
func _update_madara_mini(dt:float) -> void:
    if hero_id != "madara" or _madara_mini_impact <= 0.0:
        return
    _madara_mini_impact = maxf(0.0, _madara_mini_impact - dt)
    if _madara_mini_impact <= 0.0:
        var radius:= MADARA_SLAM_RADIUS * skill_rad_mult
        var dmg:= _skill_damage * MADARA_SLAM_DMG_MULT
        for i in range(enemies.size() - 1, -1, -1):
            if i >= enemies.size():
                continue
            var e:Dictionary = enemies[i]
            if(e.pos as Vector2).distance_to(player_pos) <= radius + float(e.radius):
                _damage_enemy_at(i, dmg, false, "madara_slam")
            if mode != "play":
                break
        for m in range(minions.size() - 1, -1, -1):
            if(minions[m]["pos"] as Vector2).distance_to(player_pos) <= radius:
                minions.remove_at(m)
        _emit("explosion", {"source":"madara_half_impact", "pos":player_pos, "radius":radius, "color":"#9a4a4a", "damage":dmg})
        _emit("screen_shake", {"duration":0.38, "strength":1.0, "pos":player_pos})
func _cast_madara_meteor() -> bool:
    if _ult_cd > 0.0:
        return false
    _ult_cd = MADARA_ULT_CD
    _ult_cd_max = MADARA_ULT_CD
    _madara_skill_lock = MADARA_METEOR_DURATION
    _madara_mini_lock = MADARA_METEOR_DURATION
    _madara_cinematic_active = true
    _madara_cin_t = 0.0
    _madara_cin_next_tick = MADARA_METEOR_TICK_INTERVAL
    _madara_cin_ticks = 0
    _madara_cin_first_impact = false
    _madara_cin_second_impact = false
    _madara_cin_cracked = false
    _madara_cin_exploded = false
    _emit("ult", {"hero":"madara", "skill":"meteor", "pos":player_pos, "facing":player_facing, "duration":MADARA_METEOR_DURATION,
        "ticks":5, "tick_interval":MADARA_METEOR_TICK_INTERVAL, "tick_damage":MADARA_METEOR_DMG,
        "tick_times":MADARA_METEOR_TICK_TIMES,
        "radius":MADARA_METEOR_RADIUS, "bypass_reduction":true, "held":false})
    _emit("screen_shake", {"duration":0.22, "strength":0.5, "pos":player_pos})
    _set_banner("", 0.0, "skill")
    return true
func _update_madara_meteor(dt:float) -> void:
    if not _madara_cinematic_active:
        return
    _madara_cin_t = minf(MADARA_METEOR_DURATION, _madara_cin_t + dt)
    if not _madara_cin_first_impact and _madara_cin_t >= MADARA_METEOR_IMPACT1_T:
        _madara_cin_first_impact = true
        _emit("screen_shake", {"duration":0.42, "strength":0.9, "pos":player_pos})
        _emit("explosion", {"source":"madara_meteor_impact", "pos":player_pos, "radius":MADARA_METEOR_IMPACT1_RADIUS, "color":"#c98a5a", "index":1})
    if not _madara_cin_second_impact and _madara_cin_t >= MADARA_METEOR_IMPACT2_T:
        _madara_cin_second_impact = true
        _emit("screen_shake", {"duration":0.86, "strength":1.45, "pos":player_pos})
        _emit("explosion", {"source":"madara_meteor_impact", "pos":player_pos, "radius":MADARA_METEOR_IMPACT2_RADIUS, "color":"#c98a5a", "index":2})
    if not _madara_cin_cracked and _madara_cin_t >= MADARA_METEOR_CRACK_T:
        _madara_cin_cracked = true
        _emit("meteor_crack", {"pos":player_pos, "facing":player_facing, "duration":0.85, "radius":MADARA_METEOR_IMPACT1_RADIUS})
    if not _madara_cin_exploded and _madara_cin_t >= MADARA_METEOR_EXPLODE_T:
        _madara_cin_exploded = true
        _emit("screen_flash", {"duration":0.42, "strength":1.0, "pos":player_pos})
        _emit("screen_shake", {"duration":1.0, "strength":1.8, "pos":player_pos})
        _emit("explosion", {"source":"madara_meteor_impact", "pos":player_pos, "radius":MADARA_METEOR_EXPLODE_RADIUS, "color":"#d9a066", "index":3})
    while _madara_cin_ticks < MADARA_METEOR_TICK_TIMES.size() and _madara_cin_t + 1e-08 >= float(MADARA_METEOR_TICK_TIMES[_madara_cin_ticks]) and _madara_cin_t <= MADARA_METEOR_DURATION + 1e-08:
        var tick_time:= float(MADARA_METEOR_TICK_TIMES[_madara_cin_ticks])
        _madara_cin_ticks += 1
        _madara_cin_next_tick = tick_time + MADARA_METEOR_TICK_INTERVAL
        for i in range(enemies.size() - 1, -1, -1):
            if i >= enemies.size():
                continue
            if(enemies[i]["pos"] as Vector2).distance_to(player_pos) <= MADARA_METEOR_RADIUS:
                _damage_enemy_at(i, MADARA_METEOR_DMG, true, "madara_meteor")
            if mode != "play":
                break
        for j in range(minions.size() - 1, -1, -1):
            if(minions[j]["pos"] as Vector2).distance_to(player_pos) <= MADARA_METEOR_RADIUS:
                minions[j]["hp"] = float(minions[j].get("hp", 100.0)) - MADARA_METEOR_DMG
                if float(minions[j]["hp"]) <= 0.0:
                    minions.remove_at(j)
        _emit("meteor_tick", {"pos":player_pos, "tick":_madara_cin_ticks, "ticks":5,
            "time":tick_time, "radius":MADARA_METEOR_RADIUS, "damage":MADARA_METEOR_DMG, "bypass_reduction":true})
    if _madara_cin_t >= MADARA_METEOR_DURATION - 1e-06:
        _madara_cin_t = MADARA_METEOR_DURATION
        _madara_cinematic_active = false
        _madara_mini_lock = 0.0
        _madara_skill_lock = 0.0
        _emit("meteor_end", {"ticks":_madara_cin_ticks, "pos":player_pos})
func _activate_madara_susanoo() -> bool:
    if _ult_cd > 0.0:
        return false
    _ult_cd = MADARA_ULT_CD
    _ult_cd_max = MADARA_ULT_CD
    _madara_susanoo_t = MADARA_SUSANOO_DURATION
    _madara_mini_lock = 0.0
    _madara_mini_impact = 0.0
    _emit("ult", {"hero":"madara", "skill":"susanoo", "pos":player_pos, "duration":MADARA_SUSANOO_DURATION,
        "move_mult":MADARA_FULL_MOVE_MULT, "invulnerable":true, "held":true})
    _set_banner("完全体须佐能乎！无敌 10 秒", 2.0, "skill")
    _emit("screen_shake", {"duration":0.45, "strength":0.9, "pos":player_pos})
    return true
func _madara_attack() -> bool:
    var full:= _madara_susanoo_t > 0.0
    _attack_cd = MADARA_FULL_ATTACK_CD if full else _attack_cd_max
    if full:
        _madara_attack_anim = 0.72
    else:
        _madara_normal_attack_anim = 0.62
    var dir:= _facing_or_default(Vector2(1.0, 0.0))
    var mr:= MADARA_FULL_RANGE if full else MADARA_NORMAL_RANGE
    var hits:Array[Dictionary] =[]
    for e in enemies:
        if not is_enemy_targetable(e):
            continue
        var rel:Vector2 =(e.pos as Vector2) - player_pos
        var dd:= rel.length()
        if dd > mr + float(e.radius) or dd < 0.001:
            continue
        hits.append({"id":int(e.id), "d":dd, "pos":e.pos, "type":e.type, "name":e.name, "radius":float(e.radius)})
    hits.sort_custom(func(a:Dictionary, b:Dictionary) -> bool:return float(a.d) < float(b.d))
    if not full and not hits.is_empty():
        var aim:= _enemy_by_id(int(hits[0]["id"]))
        if not aim.is_empty():
            var ax:Vector2 =(aim["pos"] as Vector2) - player_pos
            if ax.length() > 0.001:
                player_facing = ax.normalized()
                dir = player_facing
    if full:
        _emit("attack", {"style":"madara_blade_fan", "hero":"madara", "pos":player_pos, "facing":dir,
            "targets":hits, "dmg":MADARA_FULL_DMG, "full":true})
        for k in range(hits.size() - 1, -1, -1):
            var idx:= _enemy_index_by_id(int(hits[k]["id"]))
            if idx >= 0:
                _damage_enemy_at(idx, MADARA_FULL_DMG, true, "madara_full_attack")
            if mode != "play":
                break
    else:
        var dmg:= _attack_dmg * MADARA_NORMAL_DMG_MULT
        _emit("attack", {"style":"madara_arm_sweep", "hero":"madara", "pos":player_pos, "facing":dir,
            "targets":hits, "dmg":dmg, "full":false})
        for k in range(hits.size() - 1, -1, -1):
            var idx2:= _enemy_index_by_id(int(hits[k]["id"]))
            if idx2 >= 0:
                _damage_enemy_at(idx2, dmg, false, "madara_normal_attack")
            if mode != "play":
                break
    return true
func _update_auto_attack(_dt:float) -> void:
    if not ATTACK_AUTO:
        return
    if hero_id == "sakura":
        return
    if hero_id == "madara" and _madara_skill_lock > 0.0:
        return
    if _attack_cd > 0.0:
        return
    var full:= hero_id == "madara" and _madara_susanoo_t > 0.0
    var reach:= _attack_range
    if hero_id == "madara":
        reach = MADARA_FULL_RANGE if full else MADARA_NORMAL_RANGE
    var dir:= _facing_or_default(Vector2(1.0, 0.0))
    var has:= false
    for target in enemies:
        if not is_enemy_targetable(target):
            continue
        var rel:Vector2 =(target["pos"] as Vector2) - player_pos
        var td:= rel.length()
        if td - float(target["radius"]) > reach:
            continue
        if full and td > 0.001 and rel.dot(dir) / td < MADARA_FULL_CONE_DOT:
            continue
        has = true
        break
    if not has:
        return
    player_attack()
func _clear_minions_near(range_px:float, count:int) -> void:
    var removed:= 0
    for m in range(minions.size() - 1, -1, -1):
        if removed >= count:
            break
        if(minions[m]["pos"] as Vector2).distance_to(player_pos) < range_px + 20.0:
            minions.remove_at(m)
            removed += 1
func _cast_fireball(aim:Vector2) -> bool:
    if hero_id != "sasuke" or _fireball_cd > 0.0:
        return false
    var dir:= _resolve_dir(aim, Vector2(0.0, 1.0))
    _fireball_cd = FIREBALL_CD * skill_cd_mult
    var start_pos:= player_pos + dir * FIREBALL_SPAWN_OFFSET
    projectiles.append({
        "kind":"fireball", "pos":start_pos, "vel":dir * FIREBALL_SPEED, "radius":FIREBALL_RADIUS,
        "traveled":0.0, "range":FIREBALL_RANGE * skill_rad_mult,
        "explosion_radius":FIREBALL_EXPLOSION_RADIUS * skill_rad_mult, "damage":FIREBALL_DAMAGE,
        "t":0.0, "spin":_randf() * TAU, "color":"#ff9a3c", "dir":dir,
    })
    _emit("skill", {"hero":"sasuke", "skill":"fireball", "pos":player_pos, "dir":dir,
        "speed":FIREBALL_SPEED, "range":FIREBALL_RANGE * skill_rad_mult,
        "explosion_radius":FIREBALL_EXPLOSION_RADIUS * skill_rad_mult, "damage":FIREBALL_DAMAGE})
    return true
func _update_projectiles(dt:float) -> void:
    for i in range(projectiles.size() - 1, -1, -1):
        if i >= projectiles.size():
            continue
        var p:Dictionary = projectiles[i]
        p["t"] = float(p.get("t", 0.0)) + dt
        var kind:= str(p.get("kind", ""))
        match kind:
            "fireball":
                _update_fireball(p, dt, i)
            "big_rasengan":
                _update_big_rasengan(p, dt, i)
            "sakura_kunai":
                _update_kunai(p, dt, i)
            "crab_shot":
                _update_crab_shot(p, dt, i)
            "asura_missile":
                _update_asura_missile(p, dt, i)
func _update_fireball(p:Dictionary, dt:float, index:int) -> void:
    var old_pos:Vector2 = p["pos"]
    var vel:Vector2 = p["vel"]
    var new_pos:= old_pos + vel * dt
    var seg:= new_pos - old_pos
    var l2:= seg.length_squared()
    var hit_id:= -1
    var hit_t:= 2.0
    if l2 > 0.0:
        for e in enemies:
            if not is_enemy_targetable(e):
                continue
            var rel:Vector2 =(e["pos"] as Vector2) - old_pos
            var t:= rel.dot(seg) / l2
            if t < 0.0 or t > 1.0 or t >= hit_t:
                continue
            var q:= old_pos + seg * t
            if(e["pos"] as Vector2).distance_to(q) <= float(e["radius"]) + float(p["radius"]):
                hit_id = int(e["id"])
                hit_t = t
    if hit_id >= 0:
        var hit_pos:= old_pos + seg * hit_t
        projectiles.remove_at(index)
        _fireball_explode(hit_pos, float(p["explosion_radius"]), float(p["damage"]))
        return
    p["pos"] = new_pos
    p["traveled"] = float(p["traveled"]) + vel.length() * dt
    if float(p["traveled"]) >= float(p["range"]):
        var end_pos:Vector2 = p["pos"]
        projectiles.remove_at(index)
        _fireball_explode(end_pos, float(p["explosion_radius"]), float(p["damage"]))
func _fireball_explode(center:Vector2, radius:float, damage:float) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        if i >= enemies.size():
            continue
        var e:Dictionary = enemies[i]
        if(e["pos"] as Vector2).distance_to(center) <= radius + float(e["radius"]):
            _damage_enemy_at(i, damage, false, "fireball")
        if mode != "play":
            break
    for m in range(minions.size() - 1, -1, -1):
        if(minions[m]["pos"] as Vector2).distance_to(center) <= radius:
            minions.remove_at(m)
    _last_fireball ={"pos":center, "radius":radius, "damage":damage}
    _emit("explosion", {"source":"fireball", "pos":center, "radius":radius, "color":"#ff8a2a", "damage":damage})
func _update_big_rasengan(p:Dictionary, dt:float, index:int) -> void:
    if str(p["phase"]) == "fly":
        var rel:Vector2 =(p["target"] as Vector2) -(p["pos"] as Vector2)
        var d:= rel.length()
        if d <= float(p["speed"]) * dt or d < 1.0:
            p["pos"] = p["target"]
            p["phase"] = "spin"
            p["t"] = 0.0
        else:
            p["pos"] =(p["pos"] as Vector2) + rel / d * float(p["speed"]) * dt
    elif str(p["phase"]) == "spin":
        p["spin"] = float(p["spin"]) + dt
    if str(p["phase"]) == "spin":
        var k:= minf(1.0, float(p["t"]) / BIG_RASENGAN_SPIN_TIME)
        p["radius"] = float(p["base_radius"]) *(1.0 + BIG_RASENGAN_GROW * k)
    if str(p["phase"]) == "spin" and float(p["t"]) >= BIG_RASENGAN_SPIN_TIME:
        var blast:float = float(p["blast_radius"]) *(1.0 + BIG_RASENGAN_GROW * minf(1.0, float(p["t"]) / BIG_RASENGAN_SPIN_TIME)) * BIG_RASENGAN_EXPLOSION_MULT
        var boom_pos:Vector2 = p["pos"]
        var boom_dmg:= float(p["damage"])
        projectiles.remove_at(index)
        _big_rasengan_explode(boom_pos, blast, boom_dmg)
func _big_rasengan_explode(center:Vector2, radius:float, damage:float) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        if i >= enemies.size():
            continue
        var e:Dictionary = enemies[i]
        if(e["pos"] as Vector2).distance_to(center) < radius + float(e["radius"]):
            _damage_enemy_at(i, damage, false, "big_rasengan")
        if mode != "play":
            break
    for m in range(minions.size() - 1, -1, -1):
        if(minions[m]["pos"] as Vector2).distance_to(center) < radius:
            minions.remove_at(m)
    _emit("explosion", {"source":"big_rasengan", "pos":center, "radius":radius, "color":"#8fd8ff", "damage":damage})
func _update_kunai(p:Dictionary, dt:float, index:int) -> void:
    var old_pos:Vector2 = p["pos"]
    var vel:Vector2 = p["vel"]
    var new_pos:= old_pos + vel * dt
    var seg:= new_pos - old_pos
    var l2:= seg.length_squared()
    var target_id:= int(p.get("target_id", -1))
    var hit_id:= -1
    var hit_t:= 2.0
    if l2 > 0.0:
        for e in enemies:
            if not is_enemy_targetable(e):
                continue
            if target_id >= 0 and int(e["id"]) != target_id:
                continue
            var rel:Vector2 =(e["pos"] as Vector2) - old_pos
            var t:= rel.dot(seg) / l2
            if t < 0.0 or t > 1.0 or t >= hit_t:
                continue
            var q:= old_pos + seg * t
            if(e["pos"] as Vector2).distance_to(q) <= float(e["radius"]) + SAKURA_KUNAI_HIT_RADIUS:
                hit_id = int(e["id"])
                hit_t = t
    if hit_id >= 0:
        var idx:= _enemy_index_by_id(hit_id)
        if idx >= 0:
            _damage_enemy_at(idx, float(p["damage"]), false, "sakura_kunai")
        projectiles.remove_at(index)
        return
    p["pos"] = new_pos
    p["traveled"] = float(p["traveled"]) + vel.length() * dt
    if float(p["traveled"]) >= float(p["range"]):
        projectiles.remove_at(index)
func _update_crab_shot(p:Dictionary, dt:float, index:int) -> void:
    var pos:Vector2 = p["pos"]
    var vel:Vector2 = p["vel"]
    pos += vel * dt
    p["pos"] = pos
    p["traveled"] = float(p["traveled"]) + vel.length() * dt
    var clone:= _nearest_clone(pos)
    if not clone.is_empty() and pos.distance_to(clone["pos"] as Vector2) <= float(p["radius"]) + CLONE_HIT_CLONE_EXTRA:
        _hurt_clone(clone, float(p["damage"]))
        projectiles.remove_at(index)
        return
    if clone.is_empty() and pos.distance_to(player_pos) <= float(p["radius"]) + PLAYER_RADIUS:
        hurt_player(float(p["damage"]), str(p.get("owner_name", "敌方远程攻击")))
        projectiles.remove_at(index)
        return
    if float(p["traveled"]) >= float(p["range"]):
        projectiles.remove_at(index)
func _cast_naruto_ult(aim:Vector2) -> bool:
    if _ult_cd > 0.0:
        return false
    var radius:= _skill_radius
    var dmg:= _skill_damage
    var target:= Vector2.ZERO
    var auto_target_id:= -1
    if aim.length() > 0.001:
        target = player_pos + aim.normalized() * radius
    else:
        var tgt:= _nearest_targetable_enemy(player_pos)
        if tgt.is_empty():
            target = player_pos + _facing_or_default(Vector2(1.0, 0.0)) * radius
        else:
            target = tgt["pos"]
            auto_target_id = int(tgt["id"])
    _ult_cd = _ult_cd_max
    var blast:= radius * BIG_RASENGAN_BLAST_RADIUS_SCALE *(1.0 + BIG_RASENGAN_GROW) * BIG_RASENGAN_EXPLOSION_MULT
    projectiles.append({
        "kind":"big_rasengan", "pos":player_pos, "target":target, "phase":"fly", "t":0.0, "spin":0.0,
        "speed":BIG_RASENGAN_SPEED,
        "base_radius":radius * BIG_RASENGAN_BASE_RADIUS_SCALE,
        "radius":radius * BIG_RASENGAN_BASE_RADIUS_SCALE,
        "blast_radius":radius * BIG_RASENGAN_BLAST_RADIUS_SCALE,
        "damage":dmg, "color":"#8fd8ff", "hit_list":{}, "target_id":auto_target_id,
    })
    _emit("ult", {"hero":"naruto", "skill":"big_rasengan", "pos":player_pos, "target":target,
        "radius":radius, "explosion_radius":blast, "damage":dmg, "spin_time":BIG_RASENGAN_SPIN_TIME,
        "auto_target_id":auto_target_id})
    _set_banner("大螺旋丸！", 1.4, "skill")
    return true
func _cast_shadow_clones() -> bool:
    if hero_id != "naruto" or _shadow_clone_cd > 0.0:
        return false
    _shadow_clone_cd = SHADOW_CLONE_CD * skill_cd_mult
    _spawn_shadow_clones()
    var ids:Array[int] =[]
    for c in clones:
        ids.append(int(c["id"]))
    _emit("skill", {"hero":"naruto", "skill":"shadow_clones", "pos":player_pos, "count":clones.size(),
        "inherit":_shadow_clone_inherit(), "clone_ids":ids})
    _set_banner("影分身之术！", 1.2, "skill")
    return true
func _make_clone_entry(idx:int, count:int, inherit:float, attack_cd:float) -> Dictionary:
    var a:= float(idx) / float(maxi(1, count)) * TAU + 0.4
    var hp:= player_max_hp * SHADOW_CLONE_HP_RATIO * inherit
    var c:={
        "id":_next_clone_id, "pos":player_pos + Vector2(cos(a), sin(a)) * SHADOW_CLONE_SPAWN_RADIUS,
        "hp":hp, "max_hp":hp, "dmg":_attack_dmg * inherit, "speed":SHADOW_CLONE_SPEED * inherit,
        "range":SHADOW_CLONE_ATTACK_RANGE * inherit, "attack_cd":attack_cd,
        "t":_randf() * TAU, "inherit":inherit, "life_t":SHADOW_CLONE_LIFE, "moving":false,
        "facing":Vector2(1.0, 0.0), "rhino_hit":false, "radius":20.0,
    }
    _next_clone_id += 1
    return c
func _clone_event_data(c:Dictionary) -> Dictionary:
    return{"id":int(c["id"]), "pos":c["pos"], "hp":float(c["hp"]), "max_hp":float(c["max_hp"]),
        "dmg":float(c["dmg"]), "speed":float(c["speed"]), "range":float(c["range"]),
        "inherit":float(c["inherit"]), "life_t":float(c["life_t"])}
func _spawn_shadow_clones() -> void:
    clones.clear()
    var inherit:= _shadow_clone_inherit()
    var count:= _shadow_clone_count()
    for i in count:
        var c:= _make_clone_entry(i, count, inherit, 0.3 + float(i) * 0.15)
        clones.append(c)
        _emit("clone_spawn", _clone_event_data(c))
func _refresh_shadow_clones() -> void:
    if hero_id != "naruto" or clones.is_empty():
        return
    var inherit:= _shadow_clone_inherit()
    var want:= _shadow_clone_count()
    while clones.size() < want:
        var idx:= clones.size()
        var c:= _make_clone_entry(idx, want, inherit, 0.0)
        clones.append(c)
        _emit("clone_spawn", _clone_event_data(c))
    for c in clones:
        c["inherit"] = inherit
        c["max_hp"] = player_max_hp * SHADOW_CLONE_HP_RATIO * inherit
        c["hp"] = minf(float(c["hp"]), float(c["max_hp"]))
        c["dmg"] = _attack_dmg * inherit
        c["speed"] = SHADOW_CLONE_SPEED * inherit
        c["range"] = SHADOW_CLONE_ATTACK_RANGE * inherit
func _update_shadow_clones(dt:float) -> void:
    for i in range(clones.size() - 1, -1, -1):
        if i >= clones.size():
            continue
        var c:Dictionary = clones[i]
        c["life_t"] = float(c.get("life_t", SHADOW_CLONE_LIFE)) - dt
        if float(c["life_t"]) <= 0.0:
            _emit("clone_died", {"id":int(c["id"]), "pos":c["pos"], "reason":"expired"})
            clones.remove_at(i)
            continue
        var old_pos:Vector2 = c["pos"]
        c["t"] = float(c["t"]) + dt
        c["attack_cd"] = maxf(0.0, float(c["attack_cd"]) - dt)
        var tgt:= _nearest_targetable_enemy(c["pos"] as Vector2)
        if not tgt.is_empty():
            var best:float =(tgt["pos"] as Vector2).distance_to(c["pos"] as Vector2)
            var gap:= best - float(tgt["radius"]) - SHADOW_CLONE_ATTACK_GAP
            if gap > 4.0 and best > 0.001:
                var dir:Vector2 =((tgt["pos"] as Vector2) -(c["pos"] as Vector2)) / best
                c["pos"] =(c["pos"] as Vector2) + dir * float(c["speed"]) * dt
            if best - float(tgt["radius"]) <= float(c["range"]) and float(c["attack_cd"]) <= 0.0:
                c["attack_cd"] = SHADOW_CLONE_ATTACK_CD
                _emit("attack", {"style":"rasengan", "hero":"naruto", "source":"clone", "clone_id":int(c["id"]),
                    "pos":c["pos"], "targets":[{"id":int(tgt["id"]), "pos":tgt["pos"], "type":tgt["type"], "name":tgt["name"]}],
                    "dmg":float(c["dmg"]), "color":"#f7b267"})
                var idx:= _enemy_index_by_id(int(tgt["id"]))
                if idx >= 0:
                    _damage_enemy_at(idx, float(c["dmg"]), false, "clone")
                if mode != "play":
                    return
        else:
            var fdx:Vector2 = player_pos -(c["pos"] as Vector2)
            var fd:= fdx.length()
            if fd > SHADOW_CLONE_FOLLOW_DIST:
                c["pos"] =(c["pos"] as Vector2) + fdx / fd * float(c["speed"]) * dt
        var moved:Vector2 =(c["pos"] as Vector2) - old_pos
        c["moving"] = moved.length_squared() > 0.04
        if bool(c["moving"]):
            c["facing"] = moved.normalized()
func _hurt_clone(c:Dictionary, dmg:float) -> void:
    c["hp"] = float(c["hp"]) - dmg
    _emit("clone_hurt", {"id":int(c["id"]), "pos":c["pos"], "value":dmg, "hp_after":maxf(0.0, float(c["hp"]))})
    if float(c["hp"]) <= 0.0:
        var idx:= _clone_index_by_id(int(c["id"]))
        if idx >= 0:
            clones.remove_at(idx)
            _emit("clone_died", {"id":int(c["id"]), "pos":c["pos"], "reason":"killed"})
func _cast_kirin(aim:Vector2) -> bool:
    if _ult_cd > 0.0:
        return false
    var radius:= _skill_radius
    var dmg:= _skill_damage
    var cast_range:= _kirin_cast_range()
    var target:= Vector2.ZERO
    var auto_target:= false
    if aim.length() > 0.001:
        var rel:= aim - player_pos
        var d:= rel.length()
        if d > cast_range and d > 0.001:
            rel = rel / d * cast_range
        target = player_pos + rel
    else:
        var tgt:= _nearest_targetable_enemy(player_pos)
        if tgt.is_empty():
            target = player_pos + _facing_or_default(Vector2(1.0, 0.0)) * minf(KIRIN_DRAG_AUTO_FORWARD, cast_range)
        else:
            var rel2:Vector2 =(tgt["pos"] as Vector2) - player_pos
            var d2:= rel2.length()
            if d2 > cast_range and d2 > 0.001:
                rel2 = rel2 / d2 * cast_range
            target = player_pos + rel2
            auto_target = true
    _ult_cd = _ult_cd_max
    var total:= KIRIN_FALL + float(KIRIN_TICKS - 1) * KIRIN_TICK_INTERVAL + KIRIN_LINGER
    _kirin_active = true
    _kirin_pos = target
    _kirin_radius = radius
    _kirin_age = 0.0
    _kirin_ticks_done = 0
    _kirin_next_tick = KIRIN_FALL
    _kirin_per_tick = dmg / float(KIRIN_TICKS)
    _kirin_tick_interval = KIRIN_TICK_INTERVAL
    _kirin_ticks_total = KIRIN_TICKS
    _kirin_end_age = total
    _emit("ult", {"hero":"sasuke", "skill":"kirin", "pos":target, "origin":player_pos, "radius":radius,
        "damage":dmg, "per_tick":_kirin_per_tick, "ticks":KIRIN_TICKS, "fall_duration":KIRIN_FALL,
        "tick_interval":KIRIN_TICK_INTERVAL, "end_age":total, "paralyze":KIRIN_PARALYZE,
        "auto_target":auto_target})
    _emit("screen_shake", {"duration":0.12, "strength":0.85, "pos":target})
    _set_banner("千鸟·麒麟！", 1.4, "skill")
    return true
func _update_kirin(dt:float) -> void:
    if not _kirin_active:
        return
    _kirin_age += dt
    while mode == "play" and _kirin_ticks_done < _kirin_ticks_total and _kirin_age >= _kirin_next_tick:
        _kirin_ticks_done += 1
        _kirin_next_tick += _kirin_tick_interval
        _kirin_tick()
    if mode != "play" or _kirin_age >= _kirin_end_age:
        _kirin_active = false
func _kirin_tick() -> void:
    var bolts:Array[Dictionary] =[]
    for b in KIRIN_BOLTS_PER_TICK:
        var a:= _randf() * TAU
        var rr:= sqrt(_randf()) * _kirin_radius * KIRIN_BOLT_SPREAD_RATIO
        var tx:= _kirin_pos.x + cos(a) * rr
        var ty:= _kirin_pos.y + sin(a) * rr
        var from:= Vector2(tx +(_randf() - 0.5) * 120.0, ty - 260.0 - _randf() * 200.0)
        bolts.append({"from":from, "to":Vector2(tx, ty)})
    _emit("kirin_tick", {"pos":_kirin_pos, "radius":_kirin_radius, "tick":_kirin_ticks_done,
        "ticks":_kirin_ticks_total, "per_tick":_kirin_per_tick, "bolts":bolts, "paralyze":KIRIN_PARALYZE})
    _emit("screen_shake", {"duration":0.16, "strength":0.85, "pos":_kirin_pos})
    for i in range(enemies.size() - 1, -1, -1):
        if i >= enemies.size():
            continue
        var e:Dictionary = enemies[i]
        if(e["pos"] as Vector2).distance_to(_kirin_pos) < _kirin_radius + float(e["radius"]):
            _damage_enemy_at(i, _kirin_per_tick, false, "kirin")
            if float(e["hp"]) > 0.0 and _enemy_index_by_id(int(e["id"])) >= 0:
                if not(str(e["type"]) == "panda" and not bool(e["boss"])):
                    e["paralyze_t"] = KIRIN_PARALYZE
        if mode != "play":
            break
    for m in range(minions.size() - 1, -1, -1):
        if(minions[m]["pos"] as Vector2).distance_to(_kirin_pos) < _kirin_radius:
            minions.remove_at(m)
func _make_orb(pos:Vector2, value:float) -> Dictionary:
    var o:={"id":_next_orb_id, "pos":pos, "v":value, "t":0.0, "bob":_randf() * TAU, "radius":ORB_RADIUS}
    _next_orb_id += 1
    return o
func _drop_orbs(pos:Vector2, amount:float) -> void:
    var n:= 1 +(1 if _randf() < ORB_DROP_SPLIT_CHANCE else 0)
    var v:= maxf(1.0, float(roundi(amount / float(n))))
    for i in n:
        var a:= _randf() * TAU
        var r:= _randf() * ORB_DROP_RADIUS
        xp_orbs.append(_make_orb(pos + Vector2(cos(a), sin(a)) * r, v))
func _update_orbs(dt:float) -> void:
    var pick_range:= _eff_pick_range()
    for i in range(xp_orbs.size() - 1, -1, -1):
        if i >= xp_orbs.size():
            continue
        var o:Dictionary = xp_orbs[i]
        o["t"] = float(o["t"]) + dt
        var rel:Vector2 = player_pos -(o["pos"] as Vector2)
        var d:= rel.length()
        if d < pick_range:
            var pull:= ORB_PULL_BASE +(pick_range - d) * ORB_PULL_FACTOR
            if d > 1.0:
                o["pos"] =(o["pos"] as Vector2) + rel / d * pull * dt
            if d < ORB_PICK_RADIUS:
                var base_v:= float(o["v"])
                xp_orbs.remove_at(i)
                var gained:= base_v * xp_mult
                add_xp(gained)
                _emit("pickup_xp", {"id":int(o["id"]), "pos":o["pos"], "value":gained, "orb_value":base_v,
                    "xp":player_xp, "xp_next":player_xp_next, "level":player_level})
                continue
        if float(o["t"]) > ORB_RECYCLE_TIME and d > pick_range * ORB_RECYCLE_FACTOR:
            xp_orbs.remove_at(i)
func _spawn_blood_pack(emergency:bool) -> Dictionary:
    var pos:= Vector2.ZERO
    if emergency:
        var cam:= _camera_pos()
        var vw:= W / MAP_SCALE
        var vh:= VIEW_H / MAP_SCALE
        pos = Vector2(cam.x + _rand_range(BLOOD_PACK_EMERGENCY_MARGIN, vw - BLOOD_PACK_EMERGENCY_MARGIN),
            cam.y + _rand_range(BLOOD_PACK_EMERGENCY_MARGIN, vh - BLOOD_PACK_EMERGENCY_MARGIN))
    else:
        var a:= _randf() * TAU
        var d:= _rand_range(BLOOD_PACK_DIST_MIN, BLOOD_PACK_DIST_MAX)
        pos = player_pos + Vector2(cos(a), sin(a)) * d
    var b:={"id":_next_blood_id, "pos":pos, "t":0.0, "emergency":emergency, "radius":BLOOD_PACK_RADIUS}
    _next_blood_id += 1
    blood_packs.append(b)
    if blood_packs.size() > BLOOD_PACK_MAX_ACTIVE:
        blood_packs.pop_front()
    if emergency:
        _set_banner("附近出现紧急血包！", 1.5, "info")
    return b
func _update_blood_packs(dt:float) -> void:
    if player_hp < player_max_hp * BLOOD_PACK_EMERGENCY_THRESHOLD and not _blood_pack_emergency_used:
        _blood_pack_emergency_used = true
        _spawn_blood_pack(true)
    _blood_pack_timer -= dt
    if _blood_pack_timer <= 0.0:
        _blood_pack_timer = _rand_range(BLOOD_PACK_TIMER_MIN, BLOOD_PACK_TIMER_MAX)
        if blood_packs.size() < BLOOD_PACK_NORMAL_ACTIVE_LIMIT and _randf() < BLOOD_PACK_SPAWN_CHANCE:
            _spawn_blood_pack(false)
    for i in range(blood_packs.size() - 1, -1, -1):
        if i >= blood_packs.size():
            continue
        var b:Dictionary = blood_packs[i]
        b["t"] = float(b["t"]) + dt
        var rel:Vector2 = player_pos -(b["pos"] as Vector2)
        if rel.length_squared() <= BLOOD_PACK_PICK_RADIUS * BLOOD_PACK_PICK_RADIUS and player_hp < player_max_hp:
            var old_hp:= player_hp
            player_hp = minf(player_max_hp, player_hp + player_max_hp * BLOOD_PACK_HEAL_RATIO)
            var gain:= player_hp - old_hp
            blood_packs.remove_at(i)
            _emit("pickup_blood", {"id":int(b["id"]), "pos":b["pos"], "value":gain, "hp_after":player_hp,
                "emergency":bool(b["emergency"])})
            _emit("player_heal", {"value":gain, "hp_after":player_hp, "source":"blood_pack", "pos":player_pos})
            _set_banner("血包恢复 10% 生命值", 1.2, "good")
        elif float(b["t"]) > BLOOD_PACK_LIFETIME:
            blood_packs.remove_at(i)
func _spawn_interval_at(t:float) -> float:
    return maxf(SPAWN_INTERVAL_MIN, SPAWN_INTERVAL_START - SPAWN_RAMP_PER_MIN *(t / 60.0))
func _pick_spawn_type() -> String:
    var total:= 0.0
    for t in ENEMY_TYPE_ORDER:
        total += float(ENEMY_TYPE_WEIGHTS[t])
    var r:= _randf() * total
    var acc:= 0.0
    for t in ENEMY_TYPE_ORDER:
        acc += float(ENEMY_TYPE_WEIGHTS[t])
        if r < acc:
            return t
    return str(ENEMY_TYPE_ORDER[ENEMY_TYPE_ORDER.size() - 1])
func _spawn_enemy() -> void:
    var t:= _pick_spawn_type()
    var p:= _random_offscreen_point() if t == "rhino" else _random_edge_point()
    _spawn_normal_enemy(t, p)
func _spawn_normal_enemy(type:String, pos:Vector2, overrides:Dictionary ={}) -> Dictionary:
    var p:= pos
    if p == RANDOM_POS:
        p = _random_offscreen_point() if type == "rhino" else _random_edge_point()
    var e:= _make_normal_enemy(type, p, overrides)
    enemies.append(e)
    _emit("spawn", _spawn_event_data(e))
    return e
func _make_normal_enemy(type:String, pos:Vector2, overrides:Dictionary ={}) -> Dictionary:
    var sid:= int(ENEMY_TYPE_TO_SUMMON[type])
    var sp:Dictionary = SUMMONS[sid]
    var base_hp:= float(sp["hp"]) * ENEMY_BASE_HP * NORMAL_HP_MULT
    var e:={
        "id":_next_id, "type":type, "summon":sid, "name":str(sp["name"]), "boss":false, "kind":-1,
        "boss_id":"", "model":type, "model_scale":1.0, "tint":"", "color":str(sp["color"]), "add":false,
        "replaces":"", "pos":pos, "radius":float(sp["r"]), "hp":base_hp, "max_hp":base_hp,
        "speed":_rand_range(62.0, 102.0) * float(sp["spd"]), "dmg":float(sp["dmg"]),
        "attack_cd":_rand_range(0.4, 0.9), "attack_cd_max":ENEMY_ATTACK_INTERVAL, "paralyze_t":0.0,
        "stealthed":false, "stealth_enabled":false, "stealth_t":0.0,
        "rhino_state":"spent", "rhino_t":0.0, "rhino_dir":Vector2.ZERO, "rhino_remaining":0.0,
        "rhino_lock_distance":0.0, "rhino_charge_hit":{}, "rhino_hit_player":false,
        "panda_summon_cd":0.0, "crab_shot_cd":0.0, "facing":Vector2.ZERO,
        "charge_cd":0.0, "barrage_cd":0.0, "summon_adds_cd":0.0, "summon_cd":0.0,
        "stat_mult":1.0,
    }
    _next_id += 1
    match type:
        "chameleon":
            e["stealth_enabled"] = true
            e["stealthed"] = false
            e["stealth_t"] = _rand_range(CHAMELEON_STEALTH_VISIBLE_MIN, CHAMELEON_STEALTH_VISIBLE_MAX)
        "panda":
            e["panda_summon_cd"] = PANDA_SUMMON_INTERVAL
        "rhino":
            e["rhino_state"] = "lock"
            e["rhino_t"] = RHINO_LOCK_TIME
        "crab":
            e["crab_shot_cd"] = _rand_range(CRAB_SHOT_FIRST_CD_MIN, CRAB_SHOT_FIRST_CD_MAX)
        _:
            pass
    for k in overrides:
        e[k] = overrides[k]
    var sm:= float(e.get("stat_mult", 1.0))
    if sm > 1.0 and not bool(e.get("boss", false)):
        e["hp"] = float(e["hp"]) * sm
        e["max_hp"] = float(e["max_hp"]) * sm
        e["dmg"] = float(e["dmg"]) * sm
        e["speed"] = float(e["speed"]) * sm
    return e
func _spawn_event_data(e:Dictionary) -> Dictionary:
    return{
        "id":int(e["id"]), "type":e["type"], "name":e["name"], "pos":e["pos"], "radius":float(e["radius"]),
        "hp":float(e["hp"]), "max_hp":float(e["max_hp"]), "boss":bool(e["boss"]), "kind":int(e["kind"]),
        "model":e["model"], "model_scale":float(e["model_scale"]), "tint":e["tint"], "color":e["color"],
        "add":bool(e["add"]), "speed":float(e["speed"]), "dmg":float(e["dmg"]),
        "stat_mult":float(e.get("stat_mult", 1.0)),
    }
func _spawn_boss(index:int, pos:Vector2 = RANDOM_POS, overrides:Dictionary ={}) -> Dictionary:
    var cfg:Dictionary = BOSS_CONFIGS[index]
    var p:= pos
    if p == RANDOM_POS:
        var cam:= _camera_pos()
        var vw:= W / MAP_SCALE
        p = Vector2(cam.x + vw * 0.5, cam.y + 60.0)
        if p.distance_to(player_pos) < 110.0:
            p = Vector2(cam.x + vw * 0.5, cam.y + 160.0)
    var hp:= float(cfg["hp"])
    var model_type:= str(cfg["model"])
    var pskill:Dictionary = cfg.get("pain_skill", {})
    var e:={
        "id":_next_id, "type":model_type, "summon":int(ENEMY_TYPE_TO_SUMMON[model_type]),
        "name":str(cfg["name"]), "boss":true, "kind":index, "boss_id":str(cfg["id"]), "model":model_type,
        "model_scale":float(cfg["model_scale"]), "tint":str(cfg["tint"]), "color":str(cfg["color"]),
        "add":false, "replaces":str(cfg["replaces"]), "pos":p, "radius":float(cfg["radius"]),
        "actor":str(cfg.get("actor", "")), "actor_scale":float(cfg.get("actor_scale", 14.0)),
        "actor_tint":str(cfg.get("actor_tint", "")),
        "actor_tint_strength":float(cfg.get("actor_tint_strength", 0.62)),
        "hp":hp, "max_hp":hp, "speed":float(cfg["speed"]), "dmg":float(cfg["damage"]),
        "attack_cd":1.0, "attack_cd_max":ENEMY_ATTACK_INTERVAL, "paralyze_t":0.0,
        "stealthed":false, "stealth_enabled":false, "stealth_t":0.0,
        "rhino_state":"spent", "rhino_t":0.0, "rhino_dir":Vector2.ZERO, "rhino_remaining":0.0,
        "rhino_lock_distance":0.0, "rhino_charge_hit":{}, "rhino_hit_player":false,
        "panda_summon_cd":0.0, "crab_shot_cd":0.0, "facing":Vector2.ZERO,
        "charge_cd":0.0, "barrage_cd":0.0, "summon_adds_cd":0.0, "summon_cd":0.0,
        "pain_skill_type":str(pskill.get("type", "")),
        "pain_skill_cd":float(pskill.get("first_delay", 3.0)) if not pskill.is_empty() else 0.0,
        "pain_cast_kind":"", "pain_cast_t":0.0, "pain_cast_total":0.0, "pain_cast_data":{}, "pain_cast_cfg":pskill,
        "barrier_t":0.0, "barrier_factor":1.0, "barrier_tick":0.0,
        "barrier_radius":0.0, "barrier_drain":0.0, "barrier_tick_interval":0.5,
    }
    _next_id += 1
    var stealth:Dictionary = cfg["stealth"]
    if not stealth.is_empty():
        e["stealth_enabled"] = true
        e["stealth_t"] = float(stealth.get("initial_visible", 3.0))
    var charge:Dictionary = cfg["charge"]
    if not charge.is_empty():
        e["rhino_state"] = "none"
        e["charge_cd"] = float(charge.get("first_delay", 1.5))
    var barrage:Dictionary = cfg["barrage"]
    if not barrage.is_empty():
        e["barrage_cd"] = float(barrage.get("first_delay", 1.2))
    var adds:Dictionary = cfg["summon_adds"]
    if not adds.is_empty():
        e["summon_adds_cd"] = float(adds.get("first_delay", 3.0))
    var mins:Dictionary = cfg["summon_minions"]
    if not mins.is_empty():
        e["summon_cd"] = float(mins.get("first_delay", MINION_FIRST_DELAY))
    for k in overrides:
        e[k] = overrides[k]
    hp = float(e["hp"])
    enemies.append(e)
    _emit("spawn", _spawn_event_data(e))
    _emit("boss_spawn", {"index":index, "kind":index, "name":e["name"], "boss_id":e["boss_id"],
        "replaces":e["replaces"], "model":e["model"], "model_scale":e["model_scale"], "tint":e["tint"],
        "pos":p, "hp":hp, "max_hp":hp, "radius":e["radius"], "bosses_defeated":bosses_defeated})
    if bool(cfg["summon_entourage"]):
        _spawn_entourage(e)
    _set_banner("佩恩来袭：" + str(cfg["name"]), 3.5, "pain")
    return e
func _spawn_entourage(boss:Dictionary) -> void:
    var types:=["chameleon", "panda", "rhino", "crab"]
    var cam:= _camera_pos()
    var vw:= W / MAP_SCALE
    var vh:= VIEW_H / MAP_SCALE
    for k in types.size():
        var t:String = types[k]
        var p:= Vector2.ZERO
        if t == "rhino":
            p = _random_offscreen_point()
        else:
            var a:= - PI * 0.5 + float(k) / float(types.size()) * TAU
            var rr:= 105.0 + float(k % 3) * 24.0
            p =(boss["pos"] as Vector2) + Vector2(cos(a), sin(a)) * rr
            p.x = clampf(p.x, cam.x + 40.0, cam.x + vw - 40.0)
            p.y = clampf(p.y, cam.y + 40.0, cam.y + vh - 40.0)
        _spawn_normal_enemy(t, p, {"stat_mult":ENTOURAGE_STAT_MULT, "entourage":true})
    _emit("boss_skill", {"boss_id":boss["boss_id"], "kind":int(boss["kind"]), "skill":"entourage", "pos":boss["pos"],
        "count":types.size(), "doubled":true, "stat_mult":ENTOURAGE_STAT_MULT, "types":types})
func _spawn_crab_shot(e:Dictionary) -> void:
    var clone:= _nearest_clone(e["pos"] as Vector2)
    var aim:Vector2 =(clone["pos"] as Vector2) if not clone.is_empty() else player_pos
    var rel:Vector2 = aim -(e["pos"] as Vector2)
    var l:= rel.length()
    if l < 0.001:
        return
    projectiles.append({
        "kind":"crab_shot", "pos":e["pos"], "vel":rel / l * CRAB_SHOT_SPEED, "traveled":0.0,
        "range":CRAB_SHOT_RANGE, "radius":CRAB_SHOT_RADIUS,
        "damage":float(e["dmg"]) * CRAB_SHOT_DAMAGE_MULT, "owner_name":"通灵兽螃蟹",
        "owner_id":int(e["id"]), "color":str(e["color"]), "t":0.0,
    })
func _boss_barrage(e:Dictionary, kind:int, barrage:Dictionary) -> void:
    var clone:= _nearest_clone(e["pos"] as Vector2)
    var aim:Vector2 =(clone["pos"] as Vector2) if not clone.is_empty() else player_pos
    var base_dir:Vector2 = aim -(e["pos"] as Vector2)
    if base_dir.length() <= 0.001:
        base_dir = Vector2(0.0, 1.0)
    base_dir = base_dir.normalized()
    var count:= int(barrage["count"])
    var spread:= deg_to_rad(float(barrage["spread_deg"]))
    for k in count:
        var off:= 0.0 if count <= 1 else(- spread * 0.5 + spread * float(k) / float(count - 1))
        var dir:= base_dir.rotated(off)
        projectiles.append({
            "kind":"crab_shot", "pos":e["pos"], "vel":dir * float(barrage["speed"]), "traveled":0.0,
            "range":float(barrage["range"]), "radius":float(barrage["radius"]), "damage":float(barrage["damage"]),
            "owner_name":str(e["name"]), "owner_id":int(e["id"]), "color":str(barrage["color"]), "t":0.0,
        })
    _emit("boss_skill", {"boss_id":e["boss_id"], "kind":kind, "skill":"barrage", "pos":e["pos"], "count":count, "aim":base_dir})
func _boss_summon_adds(e:Dictionary, kind:int, adds:Dictionary) -> void:
    var spawned:= 0
    var total:= int(adds["count"])
    var base_hp:= 3.2 * ENEMY_BASE_HP * NORMAL_HP_MULT
    for k in total:
        if enemies.size() >= MAX_ENEMIES:
            break
        var a:= _randf() * TAU
        var rr:= _rand_range(PANDA_SUMMON_RING_MIN, PANDA_SUMMON_RING_MAX)
        var add_hp:= base_hp * float(adds["hp_factor"])
        var overrides:={
            "add":true, "name":str(adds["name"]),
            "hp":add_hp, "max_hp":add_hp,
            "radius":27.0 * float(adds["radius_factor"]),
            "speed":_rand_range(62.0, 102.0) * 0.4 * float(adds["speed_factor"]),
            "dmg":10.0 * float(adds["damage_factor"]),
            "panda_summon_cd":PANDA_SUMMON_INTERVAL,
            "attack_cd":_rand_range(0.4, 0.9),
        }
        _spawn_normal_enemy("panda", (e["pos"] as Vector2) + Vector2(cos(a), sin(a)) * rr, overrides)
        spawned += 1
    _emit("boss_skill", {"boss_id":e["boss_id"], "kind":kind, "skill":"summon_adds", "pos":e["pos"], "count":spawned, "name":str(adds["name"])})
func _drop_minion(boss:Dictionary) -> void:
    if minions.size() >= MINION_MAX:
        return
    var a:= _randf() * TAU
    var rr:= _rand_range(MINION_RING_MIN, MINION_RING_MAX)
    var m:={
        "id":_next_minion_id, "pos":(boss["pos"] as Vector2) + Vector2(cos(a), sin(a)) * rr,
        "radius":MINION_RADIUS, "speed":MINION_SPEED, "attack_cd":MINION_ATTACK_CD, "hp":1.0,
        "owner":str(boss["name"]),
    }
    _next_minion_id += 1
    minions.append(m)
    _emit("minion_spawn", {"id":int(m["id"]), "pos":m["pos"], "radius":MINION_RADIUS, "owner":m["owner"]})
    _emit("boss_skill", {"boss_id":str(boss.get("boss_id", "")), "kind":int(boss.get("kind", 4)), "skill":"animal_summon",
        "pos":boss["pos"], "target":m["pos"], "radius":70.0})
func _update_boss_skills(e:Dictionary, dt:float) -> bool:
    var kind:= int(e["kind"])
    var cfg:Dictionary = BOSS_CONFIGS[kind]
    var charge:Dictionary = cfg["charge"]
    if not charge.is_empty():
        e["charge_cd"] = maxf(0.0, float(e["charge_cd"]) - dt)
        var rs:= str(e["rhino_state"])
        if float(e["charge_cd"]) <= 0.0 and(rs == "none" or rs == "spent"):
            _begin_boss_charge(e, charge)
            return true
    var barrage:Dictionary = cfg["barrage"]
    if not barrage.is_empty():
        e["barrage_cd"] = float(e["barrage_cd"]) - dt
        if float(e["barrage_cd"]) <= 0.0:
            e["barrage_cd"] = float(barrage["cd"])
            _boss_barrage(e, kind, barrage)
    var adds:Dictionary = cfg["summon_adds"]
    if not adds.is_empty():
        e["summon_adds_cd"] = float(e["summon_adds_cd"]) - dt
        if float(e["summon_adds_cd"]) <= 0.0:
            e["summon_adds_cd"] = float(adds["cd"])
            _boss_summon_adds(e, kind, adds)
    var mins:Dictionary = cfg["summon_minions"]
    if not mins.is_empty():
        e["summon_cd"] = float(e["summon_cd"]) - dt
        if float(e["summon_cd"]) <= 0.0:
            e["summon_cd"] = float(mins["cd"])
            _drop_minion(e)
    _update_pain_boss_skill(e, dt)
    return false
func _update_pain_boss_skill(e:Dictionary, dt:float) -> void:
    if not bool(e.get("boss", false)):
        return
    var cfg:Dictionary = e.get("pain_cast_cfg", {})
    if float(e.get("barrier_t", 0.0)) > 0.0:
        e["barrier_t"] = maxf(0.0, float(e["barrier_t"]) - dt)
        e["barrier_tick"] = float(e["barrier_tick"]) - dt
        if not projectiles.is_empty():
            var abrad:= float(e.get("barrier_radius", 270.0))
            var epos:Vector2 = e["pos"]
            for pi in range(projectiles.size() - 1, -1, -1):
                var pr:Dictionary = projectiles[pi]
                if not PRETA_ABSORB_KINDS.has(str(pr.get("kind", ""))):
                    continue
                if(pr["pos"] as Vector2).distance_to(epos) <= abrad + float(pr.get("radius", 8.0)) + 14.0:
                    var at:Vector2 = pr["pos"]
                    var absorbed_kind:= str(pr.get("kind", ""))
                    projectiles.remove_at(pi)
                    var heal:= float(e.get("barrier_heal", PRETA_ABSORB_HEAL))
                    e["hp"] = minf(float(e["max_hp"]), float(e["hp"]) + heal)
                    _preta_absorbed += 1
                    _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"preta_absorb_ninjutsu",
                        "pos":epos, "at":at, "absorbed":absorbed_kind, "heal":heal,
                        "absorbed_total":_preta_absorbed})
        if float(e["barrier_tick"]) <= 0.0:
            e["barrier_tick"] = float(e.get("barrier_tick_interval", 0.5))
            var brad:= float(e.get("barrier_radius", 270.0))
            var drain:= float(e.get("barrier_drain", 3.0))
            if(e["pos"] as Vector2).distance_to(player_pos) <= brad + PLAYER_RADIUS:
                if hurt_player(drain, str(e["name"])):
                    var heal:= drain * 0.6
                    e["hp"] = minf(float(e["max_hp"]), float(e["hp"]) + heal)
                _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"preta_drain",
                    "pos":e["pos"], "target":player_pos, "radius":brad, "value":drain})
            else:
                _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"preta_pulse",
                    "pos":e["pos"], "radius":brad})
        if float(e["barrier_t"]) <= 0.0:
            e["barrier_factor"] = 1.0
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"preta_absorb_end", "pos":e["pos"]})
    if str(e.get("pain_cast_kind", "")) != "":
        e["pain_cast_t"] = float(e["pain_cast_t"]) - dt
        if float(e["pain_cast_t"]) <= 0.0:
            _resolve_pain_cast(e)
        return
    if cfg.is_empty():
        return
    var cd:= float(e.get("pain_skill_cd", 0.0))
    cd = maxf(0.0, cd - dt)
    e["pain_skill_cd"] = cd
    if cd > 0.0:
        return
    var sk:= str(cfg.get("type", ""))
    if sk == "":
        return
    var tele:= maxf(0.05, float(cfg.get("telegraph", 0.6)))
    e["pain_cast_kind"] = sk
    e["pain_cast_t"] = tele
    e["pain_cast_total"] = tele
    e["pain_skill_cd"] = float(cfg.get("cd", 10.0))
    var data:Dictionary ={}
    match sk:
        "human_soul":
            var cl:= _nearest_clone(e["pos"] as Vector2)
            var tgt:Vector2 =(cl["pos"] as Vector2) if not cl.is_empty() else player_pos
            data ={"target":tgt, "target_clone":not cl.is_empty(), "range":float(cfg.get("range", 360.0))}
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"human_soul_charge",
                "pos":e["pos"], "target":tgt, "duration":tele})
        "asura_barrage":
            var cl2:= _nearest_clone(e["pos"] as Vector2)
            var aim:Vector2 =((cl2["pos"] as Vector2) if not cl2.is_empty() else player_pos) -(e["pos"] as Vector2)
            if aim.length() < 0.001:
                aim = Vector2(0, 1)
            aim = aim.normalized()
            data ={"aim":aim}
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"asura_charge",
                "pos":e["pos"], "aim":aim, "duration":tele})
        "naraka_judgment":
            data ={"center":player_pos, "radius":float(cfg.get("radius", 190.0)), "damage":float(cfg.get("damage", 18.0))}
            _king_of_hell_active = true
            _king_of_hell_until = time + tele + 2.8
            _king_summons += 1
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"naraka_charge",
                "pos":e["pos"], "center":player_pos, "radius":float(cfg.get("radius", 190.0)),
                "damage":float(cfg.get("damage", 18.0)), "duration":tele, "boss_id_num":int(e["id"])})
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"king_of_hell_summon",
                "boss_id_num":int(e["id"]), "pos":e["pos"], "center":player_pos, "radius":float(cfg.get("radius", 190.0)),
                "damage":float(cfg.get("damage", 18.0)), "duration":tele, "summon":str(cfg.get("summon", "king_of_hell")),
                "index":_king_summons})
        "preta_absorb":
            data ={}
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"preta_charge",
                "pos":e["pos"], "duration":tele})
        "shinra_tensei":
            data ={}
            _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"shinra_charge",
                "pos":e["pos"], "radius":float(cfg.get("radius", 330.0)), "duration":tele})
    e["pain_cast_data"] = data
func _resolve_pain_cast(e:Dictionary) -> void:
    var sk:= str(e.get("pain_cast_kind", ""))
    var cfg:Dictionary = e.get("pain_cast_cfg", {})
    var data:Dictionary = e.get("pain_cast_data", {})
    e["pain_cast_kind"] = ""
    e["pain_cast_t"] = 0.0
    e["pain_cast_total"] = 0.0
    e["pain_cast_data"] ={}
    if _enemy_index_by_id(int(e.get("id", -1))) < 0:
        return
    var kind:= int(e.get("kind", -1))
    var bid:= str(e.get("boss_id", ""))
    var ename:= str(e["name"])
    match sk:
        "human_soul":
            var target:Vector2 = data.get("target", player_pos)
            var rng:= float(cfg.get("range", 360.0))
            var dmg:= float(cfg.get("damage", 14.0))
            var hit:= false
            if bool(data.get("target_clone", false)):
                var cl:= _nearest_clone(e["pos"] as Vector2)
                if not cl.is_empty() and(cl["pos"] as Vector2).distance_to(e["pos"] as Vector2) <= rng + 60.0:
                    _hurt_clone(cl, dmg)
                    hit = true
            elif target.distance_to(player_pos) <= rng + 60.0 and(e["pos"] as Vector2).distance_to(player_pos) <= rng + 180.0:
                hit = hurt_player(dmg, ename)
            _emit("boss_skill", {"boss_id":bid, "kind":kind, "skill":"human_soul_hit", "pos":e["pos"],
                "target":player_pos, "hit":hit, "damage":dmg})
        "asura_barrage":
            _spawn_asura_barrage(e, cfg, data.get("aim", Vector2(0, 1)))
        "naraka_judgment":
            var center:Vector2 = data.get("center", player_pos)
            var radius:= float(cfg.get("radius", 190.0))
            var dmg2:= float(cfg.get("damage", 18.0))
            _pending_boss_strikes.append({
                "boss_num":int(e["id"]), "delay":0.0, "center":center, "radius":radius, "damage":dmg2,
                "owner":ename, "kind":kind, "boss_id":bid,
                "king_of_hell":str(cfg.get("summon", "")) == "king_of_hell",
            })
        "preta_absorb":
            var dur:= float(cfg.get("duration", 3.0))
            e["barrier_t"] = dur
            e["barrier_factor"] = clampf(float(cfg.get("damage_taken", 0.35)), 0.05, 1.0)
            e["barrier_tick"] = float(cfg.get("tick", 0.5))
            e["barrier_radius"] = float(cfg.get("radius", 270.0))
            e["barrier_drain"] = float(cfg.get("drain", 3.0))
            e["barrier_tick_interval"] = float(cfg.get("tick", 0.5))
            e["barrier_heal"] = float(cfg.get("heal", PRETA_ABSORB_HEAL))
            _emit("boss_skill", {"boss_id":bid, "kind":kind, "skill":"preta_absorb_start", "pos":e["pos"],
                "duration":dur, "radius":float(cfg.get("radius", 270.0))})
        "shinra_tensei":
            _apply_shinra_tensei(e, cfg)
func _update_pending_boss_strikes(dt:float) -> void:
    if _king_of_hell_active and time > _king_of_hell_until:
        _king_of_hell_active = false
    if _pending_boss_strikes.is_empty():
        return
    for i in range(_pending_boss_strikes.size() - 1, -1, -1):
        var s:Dictionary = _pending_boss_strikes[i]
        s["delay"] = float(s.get("delay", 0.0)) - dt
        if float(s["delay"]) > 0.0:
            continue
        _pending_boss_strikes.remove_at(i)
        if _enemy_index_by_id(int(s.get("boss_num", -1))) < 0:
            continue
        var center:Vector2 = s["center"]
        var radius:= float(s["radius"])
        var dmg:= float(s["damage"])
        var owner_name:= str(s.get("owner", "地狱道"))
        for c in clones.duplicate():
            if(c["pos"] as Vector2).distance_to(center) <= radius + 20.0:
                _hurt_clone(c, dmg)
        if player_pos.distance_to(center) <= radius + PLAYER_RADIUS:
            hurt_player(dmg, owner_name)
        _emit("boss_skill", {"boss_id":s.get("boss_id", ""), "kind":int(s.get("kind", 2)), "skill":"naraka_hit",
            "pos":center, "radius":radius, "damage":dmg})
        if bool(s.get("king_of_hell", false)):
            _king_of_hell_active = true
            _king_of_hell_until = time + 1.15
            _emit("boss_skill", {"boss_id":s.get("boss_id", ""), "kind":int(s.get("kind", 2)), "skill":"king_of_hell_bite",
                "pos":center, "radius":radius, "damage":dmg, "source":"king_of_hell",
                "entities":_king_summons})
        if mode != "play":
            return
func _apply_shinra_tensei(e:Dictionary, cfg:Dictionary) -> void:
    var center:Vector2 = e["pos"]
    var radius:= float(cfg.get("radius", 330.0))
    var dmg:= float(cfg.get("damage", 20.0))
    var clear_r:= float(cfg.get("clear_radius", radius + 90.0))
    var ename:= str(e["name"])
    for i in range(projectiles.size() - 1, -1, -1):
        if i >= projectiles.size():
            continue
        var pr:Dictionary = projectiles[i]
        if(pr["pos"] as Vector2).distance_to(center) <= clear_r:
            projectiles.remove_at(i)
    for c in clones.duplicate():
        if(c["pos"] as Vector2).distance_to(center) <= radius:
            _hurt_clone(c, dmg)
    var hit:= false
    if player_pos.distance_to(center) <= radius + PLAYER_RADIUS:
        hit = hurt_player(dmg, ename)
        if hit and mode == "play":
            _player_stun_t = maxf(_player_stun_t, float(cfg.get("stun", 0.7)))
    _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"shinra_release",
        "pos":center, "radius":radius, "damage":dmg, "hit":hit})
    _emit("screen_shake", {"duration":0.55, "strength":1.25})
    _emit("screen_flash", {"duration":0.2})
func _spawn_asura_barrage(e:Dictionary, cfg:Dictionary, aim:Vector2) -> void:
    var base_dir:= aim
    if base_dir.length() < 0.01:
        base_dir = Vector2(0, 1)
    base_dir = base_dir.normalized()
    var count:= int(cfg.get("count", 5))
    var spread:= deg_to_rad(float(cfg.get("spread_deg", 46.0)))
    for k in count:
        var off:= 0.0 if count <= 1 else(- spread * 0.5 + spread * float(k) / float(count - 1))
        var dir:= base_dir.rotated(off)
        projectiles.append({
            "kind":"asura_missile", "pos":e["pos"], "vel":dir * float(cfg.get("speed", 390.0)),
            "traveled":0.0, "range":float(cfg.get("range", 600.0)), "radius":float(cfg.get("radius", 9.0)),
            "damage":float(cfg.get("damage", 6.0)), "owner_name":str(e["name"]), "owner_id":int(e["id"]),
            "color":"#c39bff", "t":0.0, "boss_barrage":true,
        })
    _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"asura_barrage",
        "pos":e["pos"], "aim":base_dir, "count":count})
func _update_asura_missile(p:Dictionary, dt:float, index:int) -> void:
    var old_pos:Vector2 = p["pos"]
    var vel:Vector2 = p["vel"]
    var pos:= old_pos + vel * dt
    p["pos"] = pos
    p["traveled"] = float(p["traveled"]) + vel.length() * dt
    var boom:= false
    var clone:= _nearest_clone(pos)
    if not clone.is_empty() and pos.distance_to(clone["pos"] as Vector2) <= float(p["radius"]) + CLONE_HIT_CLONE_EXTRA:
        _hurt_clone(clone, float(p["damage"]))
        boom = true
    elif clone.is_empty() and pos.distance_to(player_pos) <= float(p["radius"]) + PLAYER_RADIUS:
        hurt_player(float(p["damage"]), str(p.get("owner_name", "修罗道")))
        boom = true
    elif float(p["traveled"]) >= float(p["range"]):
        boom = true
    if boom:
        projectiles.remove_at(index)
        _emit("explosion", {"source":"asura_missile", "pos":pos, "radius":58.0, "color":"#c39bff", "damage":float(p["damage"])})
        _emit("boss_skill", {"skill":"asura_missile_boom", "pos":pos, "radius":58.0})
func _begin_boss_charge(e:Dictionary, charge:Dictionary) -> void:
    e["rhino_state"] = "lock"
    e["rhino_t"] = float(charge["lock_s"])
    e["rhino_dir"] = Vector2.ZERO
    e["rhino_remaining"] = 0.0
    e["rhino_lock_distance"] = 0.0
    e["rhino_charge_hit"] ={}
    e["rhino_hit_player"] = false
    _reset_clones_rhino_hit()
    _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"charge_lock",
        "pos":e["pos"], "lock_s":float(charge["lock_s"])})
func _tick_boss_barrage_only(e:Dictionary, dt:float) -> void:
    var kind:= int(e["kind"])
    var barrage:Dictionary = BOSS_CONFIGS[kind]["barrage"]
    if barrage.is_empty():
        return
    e["barrage_cd"] = float(e["barrage_cd"]) - dt
    if float(e["barrage_cd"]) <= 0.0:
        e["barrage_cd"] = float(barrage["cd"])
        _boss_barrage(e, kind, barrage)
func _reset_clones_rhino_hit() -> void:
    for c in clones:
        c["rhino_hit"] = false
func _update_stealth(e:Dictionary, dt:float) -> void:
    e["stealth_t"] = float(e["stealth_t"]) - dt
    if float(e["stealth_t"]) > 0.0:
        return
    e["stealthed"] = not bool(e["stealthed"])
    if bool(e["boss"]):
        var s:Dictionary = BOSS_CONFIGS[int(e["kind"])]["stealth"]
        e["stealth_t"] = float(s["invisible"]) if bool(e["stealthed"]) else float(s["visible"])
        _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"stealth",
            "stealthed":bool(e["stealthed"]), "pos":e["pos"]})
    else:
        if bool(e["stealthed"]):
            e["stealth_t"] = _rand_range(CHAMELEON_STEALTH_INVISIBLE_MIN, CHAMELEON_STEALTH_INVISIBLE_MAX)
        else:
            e["stealth_t"] = _rand_range(CHAMELEON_STEALTH_VISIBLE_MIN, CHAMELEON_STEALTH_VISIBLE_MAX)
func _update_spawning(dt:float) -> void:
    _spawn_interval = _spawn_interval_at(time)
    _spawn_timer -= dt
    if _spawn_timer <= 0.0:
        _spawn_timer += _spawn_interval
        if _spawn_timer < 0.0:
            _spawn_timer = _spawn_interval
        var burst:= 1 + mini(2, floori(time / SPAWN_BURST_STEP))
        if _intermission <= 0.0 and _alive_boss_count() < 2:
            for i in burst:
                if enemies.size() >= MAX_ENEMIES:
                    break
                _spawn_enemy()
func _update_boss_schedule(dt:float) -> void:
    if _boss_slot < 5:
        if time >= _next_boss_at and _intermission <= 0.0 and _alive_boss_count() == 0:
            _spawn_boss(_boss_slot)
            _boss_slot += 1
            _next_boss_at = BOSS_FIRST + BOSS_INTERVAL * float(_boss_slot)
    elif _animal_defeated and not _deva_spawned:
        if _deva_countdown > 0.0:
            _deva_countdown = maxf(0.0, _deva_countdown - dt)
            if _deva_countdown <= 0.0:
                _deva_countdown = 0.0
                if _alive_boss_count() == 0 and _intermission <= 0.0:
                    _deva_spawned = true
                    _boss_slot = 6
                    _spawn_boss(5)
        elif _deva_countdown == 0.0 and not _deva_spawned:
            if _alive_boss_count() == 0 and _intermission <= 0.0:
                _deva_spawned = true
                _boss_slot = 6
                _spawn_boss(5)
func _update_enemies(dt:float) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        if i >= enemies.size():
            continue
        var e:Dictionary = enemies[i]
        if bool(e.get("stealth_enabled", false)):
            _update_stealth(e, dt)
        if str(e["type"]) == "rhino":
            var rs:= str(e.get("rhino_state", "spent"))
            if rs == "lock" or rs == "wait" or rs == "charge":
                if bool(e["boss"]) and float(e["paralyze_t"]) <= 0.0:
                    _tick_boss_barrage_only(e, dt)
                if float(e["paralyze_t"]) > 0.0:
                    e["paralyze_t"] = maxf(0.0, float(e["paralyze_t"]) - dt)
                    e["attack_cd"] = maxf(0.0, float(e["attack_cd"]) - dt)
                    if rs == "charge":
                        _finish_rhino_charge(e, true)
                continue
        if float(e["paralyze_t"]) > 0.0:
            e["paralyze_t"] = maxf(0.0, float(e["paralyze_t"]) - dt)
            e["attack_cd"] = maxf(0.0, float(e["attack_cd"]) - dt)
            continue
        var clone_ref:= _nearest_clone(e["pos"] as Vector2)
        var target_pos:= player_pos
        if not clone_ref.is_empty():
            target_pos = clone_ref["pos"]
        var rel:Vector2 = target_pos -(e["pos"] as Vector2)
        var d:= rel.length()
        var casting:= bool(e["boss"]) and str(e.get("pain_cast_kind", "")) != "" and float(e.get("pain_cast_t", 0.0)) > 0.0
        if d > 1.0 and not casting:
            e["pos"] =(e["pos"] as Vector2) + rel / d * float(e["speed"]) * dt
        e["attack_cd"] = maxf(0.0, float(e["attack_cd"]) - dt)
        if bool(e["boss"]):
            if _update_boss_skills(e, dt):
                continue
        else:
            var et:= str(e["type"])
            if et == "panda":
                e["panda_summon_cd"] = float(e["panda_summon_cd"]) - dt
                if float(e["panda_summon_cd"]) <= 0.0:
                    e["panda_summon_cd"] = PANDA_SUMMON_INTERVAL
                    if enemies.size() < MAX_ENEMIES:
                        var a:= _randf() * TAU
                        var rr:= _rand_range(PANDA_SUMMON_RING_MIN, PANDA_SUMMON_RING_MAX)
                        var spawned:= _spawn_normal_enemy("panda", (e["pos"] as Vector2) + Vector2(cos(a), sin(a)) * rr)
                        _emit("panda_summon", {"parent_id":int(e["id"]), "spawn_id":int(spawned["id"]), "pos":e["pos"]})
            elif et == "crab":
                e["crab_shot_cd"] = float(e["crab_shot_cd"]) - dt
                if float(e["crab_shot_cd"]) <= 0.0 and d <= CRAB_SHOT_RANGE:
                    e["crab_shot_cd"] = CRAB_SHOT_CD
                    _spawn_crab_shot(e)
        if not clone_ref.is_empty():
            if _clone_index_by_id(int(clone_ref["id"])) >= 0 and d < float(e["radius"]) + ENEMY_CONTACT_CLONE_EXTRA and float(e["attack_cd"]) <= 0.0:
                e["attack_cd"] = ENEMY_ATTACK_INTERVAL
                _hurt_clone(clone_ref, float(e["dmg"]))
                if mode != "play":
                    return
        elif d < float(e["radius"]) + PLAYER_RADIUS and float(e["attack_cd"]) <= 0.0:
            e["attack_cd"] = ENEMY_ATTACK_INTERVAL
            hurt_player(float(e["dmg"]), str(e["name"]))
            if mode != "play":
                return
func _update_rhinos(dt:float) -> void:
    var ids:Array[int] =[]
    for re in enemies:
        if str(re["type"]) != "rhino":
            continue
        var rs:= str(re.get("rhino_state", "spent"))
        if rs == "lock" or rs == "wait" or rs == "charge":
            ids.append(int(re["id"]))
    for id in ids:
        var idx:= _enemy_index_by_id(id)
        if idx < 0:
            continue
        var r:Dictionary = enemies[idx]
        if float(r["paralyze_t"]) > 0.0:
            continue
        _update_rhino(r, dt)
        if mode != "play":
            return
func _update_rhino(e:Dictionary, dt:float) -> void:
    var is_boss:= bool(e["boss"])
    var lock_time:= RHINO_LOCK_TIME
    var wait_time:= RHINO_WAIT_TIME
    var charge_speed:= RHINO_CHARGE_SPEED
    var pct_player:= RHINO_CHARGE_PERCENT
    var pct_enemy:= 0.5
    var pct_clone:= RHINO_CHARGE_HIT_CLONE_PCT
    var max_dist:= -1.0
    var shake:= 0.78
    if is_boss:
        var ch:Dictionary = BOSS_CONFIGS[int(e["kind"])]["charge"]
        lock_time = float(ch["lock_s"])
        wait_time = float(ch["wait_s"])
        charge_speed = float(ch["speed"])
        pct_player = float(ch["player_pct_max_hp"])
        pct_enemy = float(ch["enemy_pct_max_hp"])
        pct_clone = float(ch["clone_pct_max_hp"])
        max_dist = float(ch["max_dist"])
        shake = float(ch["shake"])
    var state:= str(e["rhino_state"])
    if state == "spent":
        return
    if state == "lock":
        e["rhino_t"] = float(e["rhino_t"]) - dt
        var tgt_pos:= player_pos
        var tc:= _nearest_clone(e["pos"] as Vector2)
        if not tc.is_empty():
            tgt_pos = tc["pos"]
        var lrel:Vector2 = tgt_pos -(e["pos"] as Vector2)
        var llen:= lrel.length()
        if llen > 0.001:
            e["rhino_dir"] = lrel / llen
        if float(e["rhino_t"]) <= 1e-06:
            e["rhino_state"] = "wait"
            e["rhino_t"] = wait_time
            var dist_now:=(e["pos"] as Vector2).distance_to(tgt_pos)
            e["rhino_lock_distance"] = dist_now if max_dist < 0.0 else minf(dist_now, max_dist)
        return
    if state == "wait":
        e["rhino_t"] = float(e["rhino_t"]) - dt
        if float(e["rhino_t"]) <= 1e-06:
            e["rhino_state"] = "charge"
            e["rhino_remaining"] = float(e["rhino_lock_distance"])
            e["rhino_charge_hit"] ={}
            e["rhino_hit_player"] = false
            _reset_clones_rhino_hit()
            _emit("screen_shake", {"duration":0.36, "strength":shake, "pos":e["pos"]})
            if is_boss:
                _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"charge_start",
                    "pos":e["pos"], "dir":e["rhino_dir"], "distance":e["rhino_remaining"]})
        return
    if state != "charge":
        e["rhino_state"] = "lock"
        e["rhino_t"] = lock_time
        return
    var step:= minf(charge_speed * dt, float(e["rhino_remaining"]))
    if step <= 0.0:
        _finish_rhino_charge(e, false)
        return
    var old_pos:Vector2 = e["pos"]
    var new_pos:= old_pos +(e["rhino_dir"] as Vector2) * step
    if not bool(e["rhino_hit_player"]) and _segment_circle_hit(old_pos, new_pos, player_pos, float(e["radius"]) + PLAYER_RADIUS):
        e["rhino_hit_player"] = true
        hurt_player(player_max_hp * pct_player, str(e["name"]))
        if mode != "play":
            e["pos"] = new_pos
            e["rhino_remaining"] = maxf(0.0, float(e["rhino_remaining"]) - step)
            return
    for c in clones.duplicate():
        if bool(c.get("rhino_hit", false)):
            continue
        if _segment_circle_hit(old_pos, new_pos, c["pos"] as Vector2, float(e["radius"]) + CLONE_HIT_CLONE_EXTRA):
            c["rhino_hit"] = true
            _hurt_clone(c, float(c["max_hp"]) * pct_clone)
    var victims:Array[Dictionary] =[]
    for t in enemies:
        if int(t["id"]) == int(e["id"]) or bool(t["boss"]):
            continue
        if(e["rhino_charge_hit"] as Dictionary).has(int(t["id"])):
            continue
        if _segment_circle_hit(old_pos, new_pos, t["pos"] as Vector2, float(e["radius"]) + float(t["radius"])):
            victims.append({"id":int(t["id"]), "max_hp":float(t["max_hp"])})
    for v in victims:
        if(e["rhino_charge_hit"] as Dictionary).has(int(v["id"])):
            continue
        (e["rhino_charge_hit"] as Dictionary)[int(v["id"])] = true
        var vi:= _enemy_index_by_id(int(v["id"]))
        if vi >= 0:
            _damage_enemy_at(vi, float(v["max_hp"]) * pct_enemy, true, "rhino_charge")
    if _enemy_index_by_id(int(e["id"])) < 0:
        return
    e["pos"] = new_pos
    e["rhino_remaining"] = maxf(0.0, float(e["rhino_remaining"]) - step)
    if float(e["rhino_remaining"]) <= 0.0001:
        _finish_rhino_charge(e, false)
func _finish_rhino_charge(e:Dictionary, interrupted:bool) -> void:
    e["rhino_state"] = "spent"
    e["rhino_remaining"] = 0.0
    e["rhino_charge_hit"] ={}
    e["rhino_hit_player"] = false
    e["attack_cd"] = ENEMY_ATTACK_INTERVAL
    _reset_clones_rhino_hit()
    if bool(e["boss"]):
        var ch:Dictionary = BOSS_CONFIGS[int(e["kind"])]["charge"]
        if not ch.is_empty():
            e["charge_cd"] = float(ch["cd"])
        _emit("boss_skill", {"boss_id":e["boss_id"], "kind":int(e["kind"]), "skill":"charge_end",
            "pos":e["pos"], "interrupted":interrupted})
func _update_minions(dt:float) -> void:
    for i in range(minions.size() - 1, -1, -1):
        if i >= minions.size():
            continue
        var m:Dictionary = minions[i]
        var rel:Vector2 = player_pos -(m["pos"] as Vector2)
        var d:= rel.length()
        if d > 1.0:
            m["pos"] =(m["pos"] as Vector2) + rel / d * float(m["speed"]) * dt
        m["attack_cd"] = maxf(0.0, float(m["attack_cd"]) - dt)
        if d < float(m["radius"]) + PLAYER_RADIUS and float(m["attack_cd"]) <= 0.0:
            m["attack_cd"] = MINION_ATTACK_CD
            hurt_player(MINION_CONTACT_DMG, str(m.get("owner", "畜生道")))
            if mode != "play":
                return
func _damage_enemy_at(i:int, dmg:float, bypass:bool, source:String) -> bool:
    if i < 0 or i >= enemies.size():
        return false
    var e:Dictionary = enemies[i]
    var amount:= float(dmg)
    if float(e.get("barrier_t", 0.0)) > 0.0 and not bypass:
        amount *= float(e.get("barrier_factor", 0.35))
    if not bypass and not bool(e["boss"]):
        var et:= str(e["type"])
        if et == "panda":
            amount *= PANDA_DAMAGE_TAKEN
        elif et == "rhino":
            amount *= RHINO_DAMAGE_TAKEN
    e["hp"] = float(e["hp"]) - amount
    var killed:= float(e["hp"]) <= 0.0
    _emit("hit", {"enemy_id":int(e["id"]), "type":e["type"], "name":e["name"], "pos":e["pos"],
        "value":amount, "hp_after":maxf(0.0, float(e["hp"])), "source":source, "boss":bool(e["boss"]),
        "bypass_reduction":bypass, "killed":killed})
    _emit("damage_number", {"pos":e["pos"], "value":amount, "kind":"enemy", "enemy_id":int(e["id"]),
        "source":source, "boss":bool(e["boss"]), "killed":killed})
    if not killed:
        return true
    _kill_enemy_at(i)
    return true
func _kill_enemy_at(i:int) -> void:
    var e:Dictionary = enemies[i]
    var was_boss:= bool(e["boss"])
    var kind:= int(e["kind"])
    var eid:= int(e["id"])
    var ename:= str(e["name"])
    var etype:= str(e["type"])
    var pos:Vector2 = e["pos"]
    enemies.remove_at(i)
    kills += 1
    var xp_amount:= ORB_BOSS_XP if was_boss else(ORB_KILL_XP_BASE +(ORB_KILL_XP_BONUS if _randf() < ORB_KILL_XP_BONUS_CHANCE else 0.0))
    _drop_orbs(pos, xp_amount)
    _emit("enemy_died", {"id":eid, "type":etype, "name":ename, "pos":pos, "boss":was_boss, "kind":kind, "xp":xp_amount})
    if not was_boss:
        return
    bosses_defeated += 1
    _intermission = INTERMISSION
    var text_local:= ""
    var t_local:= 0.0
    var banner_kind_local:= "good"
    if kind == 4:
        _animal_defeated = true
        _deva_countdown = FINAL_BOSS_DELAY
        text_local = "畜生道已击败！天道·佩恩将在 60 秒后登场"
        t_local = 4.0
    elif kind == 5:
        victory = true
        mode = "win"
        _deva_countdown = -1.0
        text_local = "天道·佩恩已被击败！木叶得救了"
        t_local = 3.5
    else:
        text_local = "击败 " + ename + "！"
        t_local = 2.5
    if kind != 5:
        _next_boss_at = maxf(_next_boss_at, time + INTERMISSION)
    _emit("boss_died", {"index":kind, "id":eid, "name":ename, "pos":pos,
        "replaces":str(BOSS_CONFIGS[kind]["replaces"]), "bosses_defeated":bosses_defeated, "mode":mode})
    if text_local != "":
        _set_banner(text_local, t_local, banner_kind_local)
    if kind == 5:
        _emit("win", {"time":time, "kills":kills, "level":player_level, "boss_name":ename, "pos":pos,
            "bosses_defeated":bosses_defeated})
func _segment_circle_hit(a:Vector2, b:Vector2, center:Vector2, radius:float) -> bool:
    var s:= b - a
    var l2:= s.length_squared()
    var t:= 0.0
    if l2 > 0.0:
        t = clampf((center - a).dot(s) / l2, 0.0, 1.0)
    var closest:= a + s * t
    return closest.distance_squared_to(center) <= radius * radius
