extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Brief = preload("res://creation_brief.gd")
func _initialize() -> void: call_deferred("run")
func check(value: bool,label: String) -> bool:
	if not value: printerr("Station: "+label)
	return value
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = "user://station-progress-"+Crypto.new().generate_random_bytes(8).hex_encode()+"/"
	root.add_child(game)
	game.library.directory = "user://station-worlds-"+Crypto.new().generate_random_bytes(8).hex_encode()
	game.refresh_station()
	var identity: Dictionary = game.profile.data.duplicate(true)
	var station = game.world_root.get_node("GenesisStation")
	var ok := check(station.bay_labels.size() == 4 and game.station_interactions.is_empty(),"four honest unassigned bays")
	var triangles := 0
	var meshes := 0
	for child in station.get_children():
		if child is MeshInstance3D:
			meshes += 1
			triangles += child.mesh.surface_get_array_index_len(0)/3
			ok = check(child.mesh.get_aabb().size.is_finite(),"finite geometry") and ok
	ok = check(meshes <= 12 and triangles < 70000,"batched geometry budget") and ok
	await physics_frame
	for route in [[Vector3(0,1.5,4),Vector3(0,1.5,-19)], [Vector3(0,1.5,-4),Vector3(-22,1.5,-4)], [Vector3(0,1.5,-4),Vector3(22,1.5,-4)]]:
		for margin in [-0.45,0.0,0.45]:
			var offset := Vector3(margin,0,0) if route[0].x == route[1].x else Vector3(0,0,margin)
			var query := PhysicsRayQueryParameters3D.create(route[0]+offset,route[1]+offset,1,[game.player.get_rid()])
			ok = check(game.player.get_world_3d().direct_space_state.intersect_ray(query).is_empty(),"clear concourse and service routes") and ok
	var ids: Array[String] = []
	for i in range(5):
		ids.append(game.library.save_world("Station world "+str(i),Brief.new().make("Garden")["example"],identity))
	game.refresh_station()
	await process_frame
	ok = check(game.station_interactions.size() == 4,"bounded library assignment") and ok
	for i in range(4):
		ok = check(not station.bay_portals[i].destination.is_empty() and station.bay_portals[i].inactive_blocker.disabled,"assigned bay open") and ok
		var entry: Dictionary = game.station_interactions[i]
		ok = check(ids.has(entry["destination"]),"only actual library worlds") and ok
		var at := Vector3(entry["position"][0],entry["position"][1],entry["position"][2])
		ok = check(game.registry.nearest(game.interactions+game.station_interactions,at).get("destination") == entry["destination"],"proximity selects correct gate") and ok
	ok = check(game.gateway_destinations().size() == 6,"overflow remains in directory") and ok
	var selected: String = game.station_interactions[0]["destination"]
	ok = check(game.select_destination(selected) and game.world_id == selected and game.station_interactions.is_empty(),"private gate travel and isolation") and ok
	ok = check(not game.world_root.has_node("GenesisStation"),"no station injected into private world") and ok
	ok = check(game.select_destination(Catalog.EARTH) and game.station_interactions.size() == 4,"return rebuilds bays") and ok
	ok = check(game.select_destination(Catalog.FRONTIER) and not game.world_root.has_node("GenesisStation"),"Frontier unchanged") and ok
	ok = check(game.profile.data == identity,"identity preserved") and ok
	for id in ids: DirAccess.remove_absolute(ProjectSettings.globalize_path(game.library.directory.path_join(id+".json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.library.directory))
	ok = check(game.select_destination(Catalog.EARTH) and game.station_interactions.is_empty(),"removed worlds clear bays") and ok
	game.free()
	if ok: print("Station geometry, private portal assignment, overflow, travel and identity passed")
	quit(0 if ok else 1)
