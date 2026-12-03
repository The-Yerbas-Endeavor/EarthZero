extends RefCounted
## Trusted local discovery catalog. IDs resolve only to bundled paths.
const WORLDS = {
	"00000000-0000-4000-8000-000000000001": {"name": "Earth Zero", "path": "res://worlds/earth-zero/scene.json"},
	"00000000-0000-4000-8000-000000000003": {"name": "Frontier", "path": "res://worlds/frontier/scene.json"}
}
const EARTH = "00000000-0000-4000-8000-000000000001"
const SANDBOX = "00000000-0000-4000-8000-000000000002"
const FRONTIER = "00000000-0000-4000-8000-000000000003"
const Background = preload("res://world_background.gd")
const Loader = preload("res://world_loader.gd")

func prepare(id: String) -> Dictionary:
	if not WORLDS.has(id):
		return {}
	var loader = Loader.new()
	var scene := loader.read_scene(WORLDS[id]["path"])
	if scene.is_empty():
		return {}
	for entry in scene.get("interactions", []):
		if entry["capability"] == "gateway.travel" and not WORLDS.has(entry["destination"]):
			return {}
	var prepared := prepare_scene(scene, WORLDS[id]["name"])
	if not prepared.is_empty():
		var backdrop := Background.new()
		backdrop.build(id)
		backdrop.apply_to(prepared["root"], id)
		prepared["root"].add_child(backdrop)
		var portal = preload("res://landing_portal.gd").new()
		portal.build(id == FRONTIER)
		prepared["root"].add_child(portal)
		var ground = preload("res://arrival_ground.gd").new()
		ground.build(id == FRONTIER)
		prepared["root"].add_child(ground)
	return prepared

func prepare_scene(scene: Dictionary, title: String) -> Dictionary:
	var loader = Loader.new()
	var root := Node3D.new()
	if not loader.build(root, scene):
		root.free()
		return {}
	for entry in scene.get("interactions", []):
		var marker := Label3D.new()
		marker.text = "[E] " + entry["name"]
		marker.position = loader.vec(entry["position"]) + Vector3(0,1.5,0)
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.font_size = 48
		marker.pixel_size = 0.01
		root.add_child(marker)
	return {"root": root, "spawn": loader.vec(scene["spawn"]), "interactions": scene.get("interactions", []), "name": title}
