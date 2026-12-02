extends StaticBody3D

## Security shutter slides open when the player approaches.
@export var activation_distance: float = 4.2
@export var slide_distance: float = 5.8
var opened := false
var door_audio: AudioStreamPlayer3D
@onready var door_collision: CollisionShape3D = $Collision

func _ready() -> void:
    door_audio = AudioStreamPlayer3D.new()
    door_audio.name = "DoorMechanismAudio"
    door_audio.max_distance = 28.0
    door_audio.volume_db = -3.0
    door_audio.stream = _make_door_sound()
    add_child(door_audio)

func _process(_delta: float) -> void:
    if opened:
        return
    var player := get_tree().get_first_node_in_group("player") as Node3D
    if player == null:
        return
    var here := Vector2(global_position.x, global_position.z)
    var there := Vector2(player.global_position.x, player.global_position.z)
    if here.distance_to(there) <= activation_distance:
        _open_door()

func _open_door() -> void:
    opened = true
    door_audio.play()
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_CUBIC)
    tween.set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(self, "position:x", position.x + slide_distance, 2.4)
    tween.tween_callback(func() -> void: door_collision.set_deferred("disabled", true))

func _make_door_sound() -> AudioStreamWAV:
    var rate := 22050
    var frames := int(rate * 2.1)
    var data := PackedByteArray()
    data.resize(frames * 2)
    for i in range(frames):
        var t := float(i) / float(rate)
        var envelope := minf(1.0, t * 18.0) * minf(1.0, (2.1 - t) * 2.5)
        var scrape := sin(TAU * (118.0 + 22.0 * sin(TAU * 0.7 * t)) * t) * 0.42
        var rattle := sin(TAU * 370.0 * t + sin(TAU * 8.0 * t)) * 0.22
        var clunk := sin(TAU * 58.0 * t) * 0.26
        data.encode_s16(i * 2, int((scrape + rattle + clunk) * envelope * 11200.0))
    var audio := AudioStreamWAV.new()
    audio.mix_rate = rate
    audio.format = AudioStreamWAV.FORMAT_16_BITS
    audio.stereo = false
    audio.data = data
    return audio
