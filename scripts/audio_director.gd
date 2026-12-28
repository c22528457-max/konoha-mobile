extends Node
const AUDIO_DIR:= "res://assets/audio/"
const BGM_CANDIDATES:=["bgm_qingniao_low.ogg", "bgm_qingniao_low.mp3", "bgm_qingniao_low.wav", "bgm_village_theme.wav"]
const SURFACES:=["stone", "gravel", "grass"]
const STEP_POOL_SIZE:= 4
var music_player:AudioStreamPlayer
var step_pool:Array[AudioStreamPlayer] =[]
var step_streams:Dictionary ={}
var bgm_file:= ""
var bgm_is_placeholder:= true
var _next_step_player:= 0
var _rng:= RandomNumberGenerator.new()
var footstep_counts:={"stone":0, "gravel":0, "grass":0 }
var footstep_playback_enabled:= true
var _last_variant:={"stone":-1, "gravel":-1, "grass":-1 }
func _ready() -> void:
    name = "AudioDirector"
    _rng.seed = 20261228
    music_player = AudioStreamPlayer.new()
    music_player.name = "BgmLoop"
    music_player.volume_db = -15.0
    add_child(music_player)
    for i in range(STEP_POOL_SIZE):
        var p:= AudioStreamPlayer.new()
        p.name = "StepPlayer%d" % i
        p.volume_db = -8.0
        add_child(p)
        step_pool.append(p)
    _load_bgm()
    _load_steps()
func _load_bgm() -> void:
    for fn in BGM_CANDIDATES:
        var path:String = AUDIO_DIR + fn
        if not ResourceLoader.exists(path):
            continue
        var stream = load(path)
        if stream == null:
            continue
        _make_stream_loop(stream)
        music_player.stream = stream
        bgm_file = fn
        bgm_is_placeholder = fn != "bgm_qingniao_low.ogg" and fn != "bgm_qingniao_low.mp3" and fn != "bgm_qingniao_low.wav"
        print("[AUDIO] BGM ", fn, " placeholder=", bgm_is_placeholder)
        return
    push_warning("[AUDIO] 没有可用的 BGM 文件")
func _make_stream_loop(stream:AudioStream) -> void:
    if stream is AudioStreamWAV:
        var w:= stream as AudioStreamWAV
        w.loop_mode = AudioStreamWAV.LOOP_FORWARD
        w.loop_begin = 0
        w.loop_end = int(round(w.get_length() * float(w.mix_rate)))
    elif stream is AudioStreamOggVorbis:
        (stream as AudioStreamOggVorbis).loop = true
    elif stream is AudioStreamMP3:
        (stream as AudioStreamMP3).loop = true
func _load_steps() -> void:
    for surface in SURFACES:
        var arr:Array =[]
        for v in range(1, 5):
            var path:= "%sstep_%s_%02d.wav" %[AUDIO_DIR, surface, v]
            if ResourceLoader.exists(path):
                var s = load(path)
                if s != null:
                    arr.append(s)
        step_streams[surface] = arr
        if arr.is_empty():
            push_warning("[AUDIO] 缺少脚步音效组 " + str(surface))
func start_music() -> void:
    if music_player == null or music_player.stream == null:
        return
    if not music_player.playing:
        music_player.play()
func stop_music() -> void:
    if music_player != null:
        music_player.stop()
func play_footstep(surface:String) -> void:
    var key:= surface if step_streams.has(surface) else "stone"
    footstep_counts[key] = int(footstep_counts.get(key, 0)) + 1
    if not footstep_playback_enabled:
        return
    var arr:Array = step_streams.get(key, [])
    if arr.is_empty() or step_pool.is_empty():
        return
    var pick:= _rng.randi_range(0, arr.size() - 1)
    if arr.size() > 1 and pick == int(_last_variant.get(key, -1)):
        pick =(pick + 1) % arr.size()
    _last_variant[key] = pick
    var player:= step_pool[_next_step_player % step_pool.size()]
    _next_step_player =(_next_step_player + 1) % step_pool.size()
    player.stream = arr[pick]
    player.pitch_scale = _rng.randf_range(0.93, 1.07)
    player.volume_db = _rng.randf_range(-10.0, -6.0)
    player.play()
func is_music_playing() -> bool:
    return music_player != null and music_player.playing
func get_bgm_info() -> Dictionary:
    return{
        "file":bgm_file, "placeholder":bgm_is_placeholder, "playing":is_music_playing(),
        "length":music_player.stream.get_length() if music_player != null and music_player.stream != null else 0.0,
        "preferred_drop_in":"res://assets/audio/bgm_qingniao_low.ogg",
    }
