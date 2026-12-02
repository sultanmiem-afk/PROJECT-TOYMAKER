extends AudioStreamPlayer

## Low industrial room tone with occasional distant metallic knocks.
var clank_player: AudioStreamPlayer
var clank_timer: Timer

func _ready() -> void:
    stream = _make_hum()
    volume_db = -15.0
    autoplay = true
    play()
    clank_player = AudioStreamPlayer.new()
    clank_player.name = "DistantMetalClanks"
    clank_player.volume_db = -20.0
    clank_player.stream = _make_clank()
    add_child(clank_player)
    clank_timer = Timer.new()
    clank_timer.one_shot = true
    add_child(clank_timer)
    clank_timer.timeout.connect(_play_distant_clank)
    _schedule_clank()

func _make_hum() -> AudioStreamWAV:
    var rate := 22050
    var frames := rate * 4
    var data := PackedByteArray()
    data.resize(frames * 2)
    for i in range(frames):
        var t := float(i) / float(rate)
        var fade := minf(1.0, minf(float(i) / 500.0, float(frames - i) / 500.0))
        var hum := sin(TAU * 54.0 * t) * 0.075
        var motor := sin(TAU * 81.0 * t + 0.4) * 0.025
        var pulse := sin(TAU * 0.22 * t) * 0.012
        data.encode_s16(i * 2, int((hum + motor + pulse) * fade * 32767.0))
    var audio := AudioStreamWAV.new()
    audio.mix_rate = rate
    audio.format = AudioStreamWAV.FORMAT_16_BITS
    audio.stereo = false
    audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
    audio.loop_begin = 0
    audio.loop_end = frames
    audio.data = data
    return audio

func _make_clank() -> AudioStreamWAV:
    var rate := 22050
    var frames := int(rate * 0.72)
    var data := PackedByteArray()
    data.resize(frames * 2)
    for i in range(frames):
        var t := float(i) / float(rate)
        var decay := exp(-t * 7.0)
        var metallic := sin(TAU * 690.0 * t) * 0.45 + sin(TAU * 1030.0 * t + 0.5) * 0.25
        var low_hit := sin(TAU * 92.0 * t) * 0.3
        data.encode_s16(i * 2, int((metallic + low_hit) * decay * 7800.0))
    var audio := AudioStreamWAV.new()
    audio.mix_rate = rate
    audio.format = AudioStreamWAV.FORMAT_16_BITS
    audio.stereo = false
    audio.data = data
    return audio

func _schedule_clank() -> void:
    clank_timer.start(randf_range(8.0, 15.0))

func _play_distant_clank() -> void:
    clank_player.pitch_scale = randf_range(0.88, 1.12)
    clank_player.play()
    _schedule_clank()
