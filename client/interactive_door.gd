extends Node3D
## Trusted physical door module. No imported scripts or capability registration.
var opened := false
var panel: StaticBody3D
var closed_position := Vector3.ZERO
var panel_size := Vector3(2.4,2.6,0.25)

func build(at: Vector3) -> void:
	position = at
	closed_position = Vector3(0,1.3,0)
	panel = StaticBody3D.new()
	panel.name = "DoorPanel"
	add_child(panel)
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = panel_size
	mesh.mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("626f74")
	material.metallic = 0.55
	material.roughness = 0.45
	mesh.material_override = material
	panel.add_child(mesh)
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = panel_size
	collider.shape = box
	panel.add_child(collider)
	set_open(false)

func set_open(value: bool) -> void:
	opened = value
	# Panel and its collider move together; no collision layer bypass.
	panel.position = closed_position + (Vector3(0,2.8,0) if opened else Vector3.ZERO)

func can_close(player_position: Vector3) -> bool:
	# Conservative swept-volume exclusion around the doorway.
	var relative := to_local(player_position)
	return absf(relative.x) > 2.0 or absf(relative.z) > 1.0 or relative.y < -1.0 or relative.y > 6.0
