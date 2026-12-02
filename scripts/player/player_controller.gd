extends CharacterBody3D
class_name PlayerController

## Mobile-first first-person controller and the original TOY-LINK tool.
@export var move_speed: float = 4.2
@export var sprint_multiplier: float = 1.55
@export var jump_velocity: float = 4.0
@export var mouse_sensitivity: float = 0.002
@export var touch_look_sensitivity: float = 0.003
@export var joystick_radius: float = 72.0
@export var tool_range: float = 13.0
@onready var camera: Camera3D = $Head/Camera3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_touch_index: int = -1
var move_touch_index: int = -1
var sprint_touch_index: int = -1
var move_touch_vector: Vector2 = Vector2.ZERO
var jump_requested: bool = false
var footstep_player: AudioStreamPlayer3D
var footstep_clock: float = 0.0
var tool_audio: AudioStreamPlayer3D
var tether_mesh: MeshInstance3D
var tether_timer: float = 0.0

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    add_to_group("player")
    footstep_player = AudioStreamPlayer3D.new()
    footstep_player.name = "Footsteps"
    footstep_player.max_distance = 22.0
    footstep_player.volume_db = -5.0
    footstep_player.stream = _make_footstep_stream()
    add_child(footstep_player)
    tool_audio = AudioStreamPlayer3D.new()
    tool_audio.name = "ToyLinkAudio"
    tool_audio.max_distance = 24.0
    tool_audio.volume_db = -7.0
    tool_audio.stream = _make_tool_sound()
    add_child(tool_audio)
    tether_mesh = MeshInstance3D.new()
    tether_mesh.name = "ToyLinkCable"
    tether_mesh.visible = false
    var cable_material := StandardMaterial3D.new()
    cable_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    cable_material.albedo_color = Color(0.12, 0.85, 1.0)
    cable_material.emission_enabled = true
    cable_material.emission = Color(0.08, 0.65, 1.0)
    cable_material.emission_energy_multiplier = 2.0
    var cable := ImmediateMesh.new()
    tether_mesh.mesh = cable
    tether_mesh.material_override = cable_material
    add_child(tether_mesh)

func _make_footstep_stream() -> AudioStreamWAV:
    var rate := 22050
    var frames := int(rate * 0.19)
    var data := PackedByteArray()
    data.resize(frames * 2)
    for i in range(frames):
        var t := float(i) / float(rate)
        var envelope := pow(1.0 - float(i) / float(frames), 3.0)
        var thump := sin(TAU * 72.0 * t) * 0.48
        var grit := sin(TAU * 173.0 * t + 0.7) * 0.20
        var tap := sin(TAU * 410.0 * t) * 0.08
        data.encode_s16(i * 2, int((thump + grit + tap) * envelope * 10500.0))
    var audio := AudioStreamWAV.new()
    audio.mix_rate = rate
    audio.format = AudioStreamWAV.FORMAT_16_BITS
    audio.stereo = false
    audio.data = data
    return audio

func _make_tool_sound() -> AudioStreamWAV:
    var rate := 22050
    var frames := int(rate * 0.28)
    var data := PackedByteArray()
    data.resize(frames * 2)
    for i in range(frames):
        var t := float(i) / float(rate)
        var envelope := pow(1.0 - float(i) / float(frames), 2.0)
        var chirp := sin(TAU * (420.0 + 900.0 * t) * t) * 0.42
        var click := sin(TAU * 95.0 * t) * 0.18
        data.encode_s16(i * 2, int((chirp + click) * envelope * 9000.0))
    var audio := AudioStreamWAV.new()
    audio.mix_rate = rate
    audio.format = AudioStreamWAV.FORMAT_16_BITS
    audio.stereo = false
    audio.data = data
    return audio

func _input(event: InputEvent) -> void:
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_look(event.relative, mouse_sensitivity)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _fire_toy_link()
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < viewport_size.x * 0.45 and event.position.y > viewport_size.y * 0.42:
                move_touch_index = event.index
                _update_move_touch(event.position, viewport_size)
            elif event.position.x > viewport_size.x - 150.0 and event.position.y > viewport_size.y - 160.0:
                jump_requested = true
            elif event.position.x > viewport_size.x - 310.0 and event.position.y > viewport_size.y - 160.0:
                sprint_touch_index = event.index
            elif event.position.x > viewport_size.x - 170.0 and event.position.y > viewport_size.y - 285.0:
                _fire_toy_link()
            elif event.position.x > viewport_size.x * 0.45:
                look_touch_index = event.index
        else:
            if event.index == move_touch_index:
                move_touch_index = -1
                move_touch_vector = Vector2.ZERO
            if event.index == look_touch_index:
                look_touch_index = -1
            if event.index == sprint_touch_index:
                sprint_touch_index = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_index:
            _update_move_touch(event.position, viewport_size)
        elif event.index == look_touch_index:
            _rotate_look(event.relative, touch_look_sensitivity)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _update_move_touch(position: Vector2, viewport_size: Vector2) -> void:
    var base: Vector2 = Vector2(112.0, viewport_size.y - 126.0)
    var offset: Vector2 = position - base
    if offset.length() > joystick_radius:
        offset = offset.normalized() * joystick_radius
    move_touch_vector = Vector2(offset.x / joystick_radius, offset.y / joystick_radius)

func _rotate_look(delta: Vector2, sensitivity: float) -> void:
    rotate_y(-delta.x * sensitivity)
    camera.rotate_x(-delta.y * sensitivity)
    camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))

func _fire_toy_link() -> void:
    tool_audio.play()
    var origin: Vector3 = camera.global_position
    var destination: Vector3 = origin + (-camera.global_transform.basis.z * tool_range)
    var query := PhysicsRayQueryParameters3D.create(origin, destination)
    query.exclude = [get_rid()]
    var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        _show_tether(destination)
        return
    var target: Object = hit.get("collider")
    var hit_position: Vector3 = hit.get("position", destination)
    _show_tether(hit_position)
    if target is RigidBody3D and (target as RigidBody3D).is_in_group("toy_link_target"):
        var pull_direction: Vector3 = (global_position - (target as Node3D).global_position).normalized()
        (target as RigidBody3D).apply_central_impulse(pull_direction * 5.5 + Vector3.UP * 1.2)
    elif target is Node and (target as Node).is_in_group("toy_link_target") and (target as Node).has_method("toy_link_activate"):
        (target as Node).call("toy_link_activate")

func _show_tether(world_end: Vector3) -> void:
    var cable := tether_mesh.mesh as ImmediateMesh
    cable.clear_surfaces()
    cable.surface_begin(Mesh.PRIMITIVE_LINES)
    cable.surface_add_vertex(to_local(camera.global_position))
    cable.surface_add_vertex(to_local(world_end))
    cable.surface_end()
    tether_mesh.visible = true
    tether_timer = 0.12

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    if (jump_requested or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
        velocity.y = jump_velocity
    jump_requested = false
    var keyboard_vector: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var input_vector: Vector2 = move_touch_vector if move_touch_index != -1 else keyboard_vector
    var direction: Vector3 = (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var is_sprinting := sprint_touch_index != -1
    var current_speed: float = move_speed * (sprint_multiplier if is_sprinting else 1.0)
    if direction.length() > 0.01:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)
    move_and_slide()
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    if is_on_floor() and horizontal_speed > 0.65:
        footstep_clock -= delta
        if footstep_clock <= 0.0 and not footstep_player.playing:
            footstep_player.pitch_scale = randf_range(0.92, 1.06)
            footstep_player.play()
            footstep_clock = 0.36 if is_sprinting else 0.52
    else:
        footstep_clock = minf(footstep_clock, 0.08)
    if tether_timer > 0.0:
        tether_timer -= delta
        if tether_timer <= 0.0:
            tether_mesh.visible = false
