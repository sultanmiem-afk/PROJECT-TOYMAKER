extends AudioStreamPlayer

## Generates a quiet, looping industrial room tone without external audio files.

func _ready() -> void:
    var sample_rate := 22050
    var seconds := 4
    var frame_count := sample_rate * seconds
    var samples := PackedByteArray()
    samples.resize(frame_count * 2)

    for frame in range(frame_count):
        var time := float(frame) / float(sample_rate)
        var fade := minf(1.0, minf(float(frame) / 500.0, float(frame_count - frame) / 500.0))
        var low_hum := sin(TAU * 54.0 * time) * 0.075
        var second_hum := sin(TAU * 81.0 * time + 0.4) * 0.025
        var slow_pulse := sin(TAU * 0.22 * time) * 0.012
        var sample := (low_hum + second_hum + slow_pulse) * fade
        samples.encode_s16(frame * 2, int(sample * 32767.0))

    var generated_audio := AudioStreamWAV.new()
    generated_audio.mix_rate = sample_rate
    generated_audio.format = AudioStreamWAV.FORMAT_16_BITS
    generated_audio.stereo = false
    generated_audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
    generated_audio.loop_begin = 0
    generated_audio.loop_end = frame_count
    generated_audio.data = samples

    stream = generated_audio
    volume_db = -13.0
    autoplay = true
    play()
