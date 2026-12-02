extends StaticBody3D
class_name ToyLinkSwitch

## A small factory relay that only responds to the TOY-LINK tether.
@export var light_path: NodePath
var activated := false

func toy_link_activate() -> void:
    activated = not activated
    var mesh := get_node_or_null("Mesh") as MeshInstance3D
    if mesh:
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.08, 0.72, 0.82) if activated else Color(0.28, 0.12, 0.08)
        material.emission_enabled = true
        material.emission = Color(0.04, 0.8, 1.0) if activated else Color(0.55, 0.04, 0.015)
        material.emission_energy_multiplier = 1.8 if activated else 0.35
        mesh.material_override = material
    var lamp: OmniLight3D = null
    if not light_path.is_empty():
        lamp = get_node_or_null(light_path) as OmniLight3D
    if lamp:
        lamp.light_energy = 1.2 if activated else 0.0
