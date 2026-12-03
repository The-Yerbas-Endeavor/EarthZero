extends RefCounted
## Follow-up mission derives prerequisites from existing durable gameplay records.
const WORLD = "00000000-0000-4000-8000-000000000003"
const TERMINAL = Vector3(5,1,-18)

func objective(recovery: RefCounted, state: RefCounted) -> String:
	if state.commissioned():
		return "Frontier Recommissioning — completed"
	if not recovery.completed:
		return "Frontier Recommissioning — complete Recovery"
	if not state.power_online():
		return "Frontier Recommissioning — restore auxiliary power"
	return "Frontier Recommissioning — activate commissioning terminal"

func nearby(world_id: String, position: Vector3) -> Dictionary:
	if world_id != WORLD or position.distance_to(TERMINAL) > 2.0:
		return {}
	return {"name":"Commissioning terminal"}

func interact(world_id: String, position: Vector3, recovery: RefCounted, progress: RefCounted, state: RefCounted) -> String:
	if nearby(world_id,position).is_empty():
		return ""
	if state.commissioned():
		return "Frontier station is commissioned."
	if not recovery.completed:
		return "Complete Frontier Recovery before commissioning."
	if not state.power_online():
		return "Restore auxiliary power before commissioning."
	# Retry a pending recovery save before committing a dependent accomplishment.
	if not progress.writable or not progress.save(recovery):
		return "Recovery progress is not saved. Commissioning unavailable."
	if not state.commission():
		return "Commissioning could not be saved."
	return "Frontier Recommissioning complete! Station authorization recorded."

func build(parent: Node3D) -> void:
	var terminal := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.65,0.8,0.4)
	terminal.mesh = box
	terminal.position = TERMINAL - Vector3(0,0.45,0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("45575f")
	material.metallic = 0.5
	terminal.material_override = material
	parent.add_child(terminal)
	var sign := Label3D.new()
	sign.text = "Commissioning terminal"
	sign.position = TERMINAL + Vector3(0,0.7,0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.pixel_size = 0.005
	parent.add_child(sign)
