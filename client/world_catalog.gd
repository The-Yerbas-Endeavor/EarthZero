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
		for marker in prepared["root"].get_children():
			if marker is Label3D and marker.get_meta("capability","") == "gateway.travel": marker.visible = false
		prepared["root"].add_child(backdrop)
		var portal = preload("res://landing_portal.gd").new()
		portal.build(id == FRONTIER)
		prepared["root"].add_child(portal)
		var ground = preload("res://arrival_ground.gd").new()
		ground.build(id == FRONTIER)
		prepared["root"].add_child(ground)
		if id == EARTH:
			var station = preload("res://genesis_station.gd").new()
			station.build_station()
			prepared["root"].add_child(station)
	return prepared

func prepare_scene(scene: Dictionary, title: String) -> Dictionary:
	var loader = Loader.new()
	var root := Node3D.new()
	if not loader.build(root, scene):
		root.free()
		return {}
	var switches := {}
	var collectibles := {}
	var entries: Array = scene.get("interactions", [])
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		if entry["capability"] in ["interaction.switch","interaction.door"]:
			var device = preload("res://community_door.gd").new() if entry["capability"] == "interaction.door" else preload("res://community_switch.gd").new()
			root.add_child(device)
			device.build(entry)
			switches[i] = device
			continue
		if entry["capability"] == "interaction.collectible":
			var pickup = preload("res://community_pickup.gd").new()
			root.add_child(pickup)
			pickup.build(entry)
			collectibles[entry["object_id"]] = pickup
			continue
		if entry["capability"] == "interaction.npc":
			var npc = preload("res://community_npc.gd").new()
			root.add_child(npc)
			npc.build(entry)
			continue
		var marker := Label3D.new()
		marker.text = "[E] " + entry["name"]
		marker.set_meta("capability",entry["capability"])
		marker.position = loader.vec(entry["position"]) + Vector3(0,1.5,0)
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.font_size = 48
		marker.pixel_size = 0.01
		root.add_child(marker)
	return {"root": root, "spawn": loader.vec(scene["spawn"]), "interactions": entries, "switches": switches, "collectibles": collectibles, "name": title, "mission": scene.get("mission",{}).duplicate(true)}
