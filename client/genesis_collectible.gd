extends RefCounted
## Bundled collectible only. Imported worlds cannot grant inventory items.
const Inventory = preload("res://player_inventory.gd")
const EARTH = "00000000-0000-4000-8000-000000000001"
const POSITION = Vector3(5,1,2)

func nearby(world_id: String, position: Vector3, store: RefCounted) -> Dictionary:
	if world_id != EARTH or not store.writable or (store.items.has(Inventory.TOKEN) or store.items.has(Inventory.VAULT_PASS)) or position.distance_to(POSITION) > 3.0:
		return {}
	return {"name":"Collect Genesis discovery token"}

func build(parent: Node3D, world_id: String, store: RefCounted) -> void:
	if world_id != EARTH or not store.writable or (store.items.has(Inventory.TOKEN) or store.items.has(Inventory.VAULT_PASS)):
		return
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.22
	mesh.bottom_radius = 0.22
	mesh.height = 0.07
	marker.mesh = mesh
	marker.position = POSITION
	marker.rotation_degrees.x = 90
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("c7a45b")
	material.metallic = 0.7
	material.roughness = 0.3
	marker.material_override = material
	parent.add_child(marker)
	var label := Label3D.new()
	label.text = "Genesis discovery token"
	label.position = POSITION + Vector3(0,0.5,0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.005
	parent.add_child(label)
