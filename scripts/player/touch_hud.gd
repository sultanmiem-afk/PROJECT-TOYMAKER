extends Control

## Touch-control guide for movement, jump, sprint and TOY-LINK.

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    queue_redraw()

func _draw() -> void:
    var size: Vector2 = get_viewport_rect().size
    var joystick_center: Vector2 = Vector2(112.0, size.y - 126.0)
    var jump_center: Vector2 = Vector2(size.x - 82.0, size.y - 92.0)
    var sprint_center: Vector2 = Vector2(size.x - 232.0, size.y - 92.0)
    var tool_center: Vector2 = Vector2(size.x - 88.0, size.y - 222.0)

    draw_circle(joystick_center, 76.0, Color(0.08, 0.12, 0.16, 0.38))
    draw_arc(joystick_center, 76.0, 0.0, TAU, 48, Color(0.65, 0.78, 0.86, 0.75), 3.0)
    draw_circle(joystick_center, 29.0, Color(0.55, 0.68, 0.76, 0.38))
    draw_arc(joystick_center, 29.0, 0.0, TAU, 32, Color(0.82, 0.9, 0.95, 0.8), 2.0)

    draw_circle(sprint_center, 43.0, Color(0.12, 0.22, 0.28, 0.62))
    draw_arc(sprint_center, 43.0, 0.0, TAU, 40, Color(0.55, 0.78, 0.88, 0.9), 3.0)
    draw_circle(jump_center, 48.0, Color(0.35, 0.12, 0.1, 0.68))
    draw_arc(jump_center, 48.0, 0.0, TAU, 40, Color(1.0, 0.48, 0.34, 0.95), 3.0)
    draw_circle(tool_center, 43.0, Color(0.04, 0.28, 0.36, 0.78))
    draw_arc(tool_center, 43.0, 0.0, TAU, 40, Color(0.12, 0.85, 1.0, 0.98), 3.0)

    var font: Font = get_theme_default_font()
    draw_string(font, Vector2(joystick_center.x - 30.0, joystick_center.y + 112.0), "MOVE", HORIZONTAL_ALIGNMENT_CENTER, 60.0, 15, Color(0.9, 0.94, 0.97, 0.9))
    draw_string(font, Vector2(sprint_center.x - 40.0, sprint_center.y + 6.0), "RUN", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 16, Color.WHITE)
    draw_string(font, Vector2(jump_center.x - 40.0, jump_center.y + 6.0), "JUMP", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 16, Color.WHITE)
    draw_string(font, Vector2(tool_center.x - 40.0, tool_center.y + 6.0), "LINK", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 15, Color(0.72, 0.96, 1.0))
