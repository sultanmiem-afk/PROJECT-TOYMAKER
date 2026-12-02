extends CharacterBody3D
class_name PlayerController

## First-person controller foundation for PROJECT: TOYMAKER.
## Keyboard movement is available for editor testing.
## Touch movement controls will be added in the next milestone.

@export var move_speed: float = 4.2
@export var jump_velocity: float = 4.0
@export var mouse_sensitivity: float = 0.002
@export var touch_look_sensitivity: float = 0.003

@onready var camera: Camera3D = $Head/Camera3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_touch_index: int = -1

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_look(event.relative, mouse_sensitivity)

    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
            look_touch_index = event.index
        elif not event.pressed and event.index == look_touch_index:
            look_touch_index = -1

    elif event is InputEventScreenDrag and event.index == look_touch_index:
        _rotate_look(event.relative, touch_look_sensitivity)

    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_look(delta: Vector2, sensitivity: float) -> void:
    rotate_y(-delta.x * sensitivity)
    camera.rotate_x(-delta.y * sensitivity)
    camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_action_just_pressed("ui_accept") and is_on_floor():
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()

    if direction:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)

    move_and_slide()
