extends RefCounted
## Bundled mission only. Imported scenes cannot activate or define this mission.
const WORLD = "00000000-0000-4000-8000-000000000003"
const TERMINAL = Vector3(0,1,-18)
const SAMPLES = {
	"west": Vector3(-9,1,-8),
	"east": Vector3(11,1,-10),
	"anomaly": Vector3(18,1,6)
}
var started := false
var completed := false
var collected: Dictionary = {}

func objective(world_id: String) -> String:
	if completed:
		return "Frontier Recovery — completed"
	if world_id != WORLD:
		return "Frontier Recovery — travel to Frontier" if not started else "Frontier Recovery — return to Frontier (%d/3)" % collected.size()
	if not started:
		return "Frontier Recovery — investigate the research station"
	if collected.size() == SAMPLES.size():
		return "Frontier Recovery — return to research station"
	return "Frontier Recovery — recover signal cores (%d/3)" % collected.size()

func targets(world_id: String) -> Array:
	var result: Array = []
	if world_id != WORLD or completed:
		return result
	result.append({"id":"terminal","position":TERMINAL,"name":"Research terminal"})
	if started:
		for id in SAMPLES:
			if not collected.has(id):
				result.append({"id":id,"position":SAMPLES[id],"name":"Recover signal core"})
	return result

func nearby(world_id: String, position: Vector3) -> Dictionary:
	var best := {}
	var distance := 3.0
	for target in targets(world_id):
		var d: float = position.distance_to(target["position"])
		if d <= distance:
			best = target
			distance = d
	return best

func interact(world_id: String, position: Vector3) -> String:
	var target := nearby(world_id,position)
	if target.is_empty():
		return ""
	var id: String = target["id"]
	if id == "terminal":
		if not started:
			started = true
			return "Recovery initiated. Locate the three cyan signal cores."
		if collected.size() == SAMPLES.size():
			completed = true
			return "Mission complete! Frontier station restored."
		return "Recover the remaining signal cores before returning."
	collected[id] = true
	return "Signal core recovered (%d/3)." % collected.size()

func rebuild_markers(parent: Node3D, world_id: String) -> void:
	for target in targets(world_id):
		var marker := Node3D.new()
		parent.add_child(marker)
		marker.position = target["position"]
		var mesh := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(0.65,0.65,0.65)
		mesh.mesh = shape
		mesh.rotation_degrees = Vector3(25,45,25)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.12,0.85,0.95)
		mat.emission_enabled = true
		mat.emission = Color(0.12,0.85,0.95)
		mesh.material_override = mat
		marker.add_child(mesh)
		var label := Label3D.new()
		label.text = target["name"]
		label.position.y = 1.0
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 48
		label.pixel_size = 0.01
		marker.add_child(label)
