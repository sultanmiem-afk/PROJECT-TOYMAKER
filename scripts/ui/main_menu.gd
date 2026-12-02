extends Control

const FACTORY_SCENE := "res://scenes/main.tscn"

var audio_muted := false

func _ready() -> void:
    _build_menu()

func _build_menu() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var background := ColorRect.new()
    background.color = Color(0.012, 0.018, 0.027, 1.0)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var glow := ColorRect.new()
    glow.color = Color(0.12, 0.035, 0.025, 0.22)
    glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    glow.anchor_left = 0.58
    glow.anchor_top = 0.0
    glow.anchor_right = 1.0
    glow.anchor_bottom = 1.0
    add_child(glow)

    var stripe := ColorRect.new()
    stripe.color = Color(0.72, 0.16, 0.07, 0.9)
    stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
    stripe.anchor_left = 0.075
    stripe.anchor_top = 0.19
    stripe.anchor_right = 0.079
    stripe.anchor_bottom = 0.79
    add_child(stripe)

    var layout := VBoxContainer.new()
    layout.anchor_left = 0.12
    layout.anchor_top = 0.19
    layout.anchor_right = 0.67
    layout.anchor_bottom = 0.82
    layout.add_theme_constant_override("separation", 18)
    add_child(layout)

    var eyebrow := Label.new()
    eyebrow.text = "ABANDONED TOY INDUSTRIES  /  EST. 1987"
    eyebrow.add_theme_font_size_override("font_size", 15)
    eyebrow.add_theme_color_override("font_color", Color(0.78, 0.37, 0.24, 1))
    layout.add_child(eyebrow)

    var title := Label.new()
    title.text = "PROJECT:\nTOYMAKER"
    title.add_theme_font_size_override("font_size", 64)
    title.add_theme_color_override("font_color", Color(0.91, 0.94, 0.96, 1))
    title.add_theme_constant_override("line_spacing", -5)
    layout.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "THE FACTORY NEVER FORGOT."
    subtitle.add_theme_font_size_override("font_size", 17)
    subtitle.add_theme_color_override("font_color", Color(0.68, 0.73, 0.78, 1))
    layout.add_child(subtitle)

    var spacer := Control.new()
    spacer.custom_minimum_size.y = 16
    layout.add_child(spacer)

    var play_button := _make_button("ENTER THE FACTORY")
    play_button.pressed.connect(_on_play_pressed)
    layout.add_child(play_button)

    var sound_button := _make_button("AUDIO: ON")
    sound_button.pressed.connect(_on_audio_pressed.bind(sound_button))
    layout.add_child(sound_button)

    var exit_button := _make_button("EXIT")
    exit_button.pressed.connect(func(): get_tree().quit())
    layout.add_child(exit_button)

    var footer := Label.new()
    footer.text = "CHAPTER 01  •  THE FIRST SHIFT"
    footer.anchor_left = 0.075
    footer.anchor_top = 0.91
    footer.anchor_right = 0.8
    footer.anchor_bottom = 0.97
    footer.add_theme_font_size_override("font_size", 13)
    footer.add_theme_color_override("font_color", Color(0.48, 0.55, 0.61, 1))
    add_child(footer)

    var ambience := AudioStreamPlayer.new()
    ambience.name = "MenuAmbience"
    ambience.set_script(load("res://scripts/audio/factory_ambience.gd"))
    add_child(ambience)

func _make_button(caption: String) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(300, 58)
    button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
    button.add_theme_font_size_override("font_size", 18)
    button.add_theme_color_override("font_color", Color(0.91, 0.94, 0.96, 1))
    button.add_theme_color_override("font_hover_color", Color(1, 1, 1, 1))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.07, 0.095, 0.12, 0.94)
    normal.border_color = Color(0.34, 0.18, 0.15, 1)
    normal.set_border_width_all(1)
    normal.content_margin_left = 20
    normal.content_margin_right = 20
    normal.corner_radius_top_left = 4
    normal.corner_radius_top_right = 4
    normal.corner_radius_bottom_left = 4
    normal.corner_radius_bottom_right = 4
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color(0.22, 0.075, 0.055, 1)
    hover.border_color = Color(0.9, 0.28, 0.12, 1)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", hover)
    return button

func _on_play_pressed() -> void:
    get_tree().change_scene_to_file(FACTORY_SCENE)

func _on_audio_pressed(button: Button) -> void:
    audio_muted = not audio_muted
    AudioServer.set_bus_mute(0, audio_muted)
    button.text = "AUDIO: OFF" if audio_muted else "AUDIO: ON"
