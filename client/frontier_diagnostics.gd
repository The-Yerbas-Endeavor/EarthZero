extends RefCounted
## Trusted optional operator diagnostics, not exposed to imported world scripts.
const WORLD = "00000000-0000-4000-8000-000000000003"
const POSITION = Vector3(5,1,-12)

func nearby(world: String, position: Vector3) -> Dictionary:
	if world != WORLD or position.distance_to(POSITION) > 2.0:
		return {}
	return {"name":"Station diagnostics"}

func interact(world: String, position: Vector3, authorized: bool, state: RefCounted) -> String:
	if nearby(world,position).is_empty():
		return ""
	if not authorized:
		return "Diagnostics locked — station operator qualification required."
	return "Station diagnostics: auxiliary power ONLINE; commissioning COMPLETE; shelter door %s." % ("OPEN" if state.door_open() else "CLOSED")

func build(parent: Node3D) -> void:
	var terminal := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.6,0.9,0.4)
	terminal.mesh = mesh
	terminal.position = POSITION - Vector3(0,0.5,0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("526369")
	material.metallic = 0.4
	terminal.material_override = material
	parent.add_child(terminal)
	var sign := Label3D.new()
	sign.position = POSITION + Vector3(0,0.7,0)
	sign.text = "Station diagnostics"
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.pixel_size = 0.005
	parent.add_child(sign)
