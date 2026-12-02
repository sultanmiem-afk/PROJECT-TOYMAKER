extends CharacterBody3D
class_name PlayerController

## Mobile-first first-person controller for PROJECT: TOYMAKER.

@export var move_speed: float = 4.2
@export var sprint_multiplier: float = 1.55
@export var jump_velocity: float = 4.0
@export var mouse_sensitivity: float = 0.002
@export var touch_look_sensitivity: float = 0.003
@export var joystick_radius: float = 72.0

@onready var camera: Camera3D = $Head/Camera3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_touch_index: int = -1
var move_touch_index: int = -1
var sprint_touch_index: int = -1
var move_touch_vector: Vector2 = Vector2.ZERO
var jump_requested: bool = false

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_look(event.relative, mouse_sensitivity)

    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < viewport_size.x * 0.45 and event.position.y > viewport_size.y * 0.42:
                move_touch_index = event.index
                _update_move_touch(event.position, viewport_size)
            elif event.position.x > viewport_size.x - 150.0 and event.position.y > viewport_size.y - 160.0:
                jump_requested = true
            elif event.position.x > viewport_size.x - 310.0 and event.position.y > viewport_size.y - 160.0:
                sprint_touch_index = event.index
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

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    if (jump_requested or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
        velocity.y = jump_velocity
    jump_requested = false

    var keyboard_vector: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var input_vector: Vector2 = move_touch_vector if move_touch_index != -1 else keyboard_vector
    var direction: Vector3 = (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var current_speed: float = move_speed * (sprint_multiplier if sprint_touch_index != -1 else 1.0)

    if direction.length() > 0.01:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)

    move_and_slide()
