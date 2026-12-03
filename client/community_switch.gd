extends Node3D
## Bounded reviewed capability: one local lamp, no external targets or privileges.
var active := false
var lamp: MeshInstance3D
var sign: Label3D
var title := ""

func build(entry: Dictionary) -> void:
	title = entry["name"]
	active = entry["initial_on"]
	var p: Array = entry["position"]
	position = Vector3(p[0],p[1],p[2])
	lamp = MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.18
	mesh.height = 0.36
	lamp.mesh = mesh
	lamp.material_override = StandardMaterial3D.new()
	add_child(lamp)
	sign = Label3D.new()
	sign.position.y = 0.5
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.pixel_size = 0.005
	add_child(sign)
	refresh()

func refresh() -> void:
	var mat: StandardMaterial3D = lamp.material_override
	mat.albedo_color = Color("45bd86") if active else Color("c76b45")
	mat.emission_enabled = active
	mat.emission = mat.albedo_color
	sign.text = title + (" — ON" if active else " — OFF")

func toggle() -> String:
	active = not active
	refresh()
	return title + (" switched on." if active else " switched off.")
