extends Node3D
## World-local pickup marker; collection is controlled by the trusted runtime.
var object_id := ""
var collected := false

func build(entry: Dictionary) -> void:
	object_id = entry["object_id"]
	position = Vector3(entry["position"][0],entry["position"][1],entry["position"][2])
	var gem := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(0.38,0.38,0.38)
	gem.mesh = shape
	gem.rotation_degrees = Vector3(25,45,35)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("57dcb2")
	material.emission_enabled = true
	material.emission = Color("239b77")
	material.emission_energy_multiplier = 0.65
	gem.material_override = material
	add_child(gem)
	var sign := Label3D.new()
	sign.text = entry["name"]
	sign.position = Vector3(0,0.65,0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 48
	sign.pixel_size = 0.01
	add_child(sign)

func set_collected(value: bool) -> void:
	collected = value
	visible = not value
