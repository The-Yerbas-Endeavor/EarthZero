extends Node3D
## Trusted static character representation; no creator-supplied code or assets.
func build(entry: Dictionary) -> void:
	position = Vector3(entry["position"][0],entry["position"][1],entry["position"][2])
	var suit := StandardMaterial3D.new()
	suit.albedo_color = Color("427f91")
	var face := StandardMaterial3D.new()
	face.albedo_color = Color("d6bd99")
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("273d49")
	var torso := CapsuleMesh.new()
	torso.radius = 0.32
	torso.height = 0.95
	part(torso,Vector3(0,0.15,0),suit)
	var head := SphereMesh.new()
	head.radius = 0.23
	head.height = 0.46
	part(head,Vector3(0,0.88,0),face)
	for side in [-1,1]:
		var leg := BoxMesh.new()
		leg.size = Vector3(0.22,0.65,0.24)
		part(leg,Vector3(side * 0.16,-0.65,0),dark)
		var arm := CapsuleMesh.new()
		arm.radius = 0.11
		arm.height = 0.65
		part(arm,Vector3(side * 0.43,0.08,0),suit)
	var sign := Label3D.new()
	sign.text = entry["name"]
	sign.position = Vector3(0,1.45,0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 48
	sign.pixel_size = 0.012
	add_child(sign)

func part(mesh: Mesh, offset: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = offset
	node.material_override = material
	add_child(node)
