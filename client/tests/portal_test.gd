extends SceneTree
const Catalog = preload("res://world_catalog.gd")
func _initialize() -> void:
	call_deferred("run")
func check(condition: bool, label: String) -> bool:
	if not condition: printerr("Portal: " + label)
	return condition
func run() -> void:
	var catalog := Catalog.new()
	var ok := true
	for id in [Catalog.EARTH, Catalog.FRONTIER]:
		var prepared := catalog.prepare(id)
		var world: Node3D = prepared["root"]
		root.add_child(world)
		var portal := world.get_node("LandingPortal")
		var mesh_count := 0
		var triangles := 0
		for child in portal.get_children():
			if child is MeshInstance3D:
				mesh_count += 1
				var arrays: Array = child.mesh.surface_get_arrays(0)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				ok = check(not indices.is_empty(), "uniform indexed batching") and ok
				var used := {}
				for index in indices: used[index] = true
				ok = check(used.size() == vertices.size(), "every batched vertex referenced") and ok
				triangles += (indices.size() if not indices.is_empty() else vertices.size()) / 3
				for vertex in vertices:
					ok = check(vertex.is_finite(), "finite geometry") and ok
					# Nothing spans the walk-through space below the header.
					if vertex.y > 0.6 and vertex.y < portal.portal_height - 0.6:
						ok = check(absf(vertex.x) > portal.aperture_width * 0.5 - 0.15, "clear aperture") and ok
		ok = check(mesh_count == 5 and triangles < 12000, "bounded five material batches") and ok
		ok = check(portal.find_children("*", "CollisionObject3D", true, false).is_empty(), "no new collision authority") and ok
		var light: SpotLight3D = portal.get_node("PortalDownlight")
		ok = check(light.shadow_enabled and light.spot_range <= 9 and light.light_energy <= 1.2, "bounded practical light") and ok
		ok = check(not portal.get_node("PortalIdentification").no_depth_test, "sign respects occlusion") and ok
		var ground := world.get_node("ArrivalGround")
		var gravel: MultiMesh = ground.get_node("GravelMargin").multimesh
		ok = check(gravel.instance_count == 96, "bounded gravel count") and ok
		ok = check(gravel.mesh.surface_get_array_index_len(0) / 3 * gravel.instance_count < 20000, "gravel triangle budget") and ok
		ok = check(ground.find_children("*", "CollisionObject3D", true, false).is_empty(), "decorative ground only") and ok
		var duplicate = load("res://arrival_ground.gd").new()
		duplicate.build(id == Catalog.FRONTIER)
		var repeated: MultiMesh = duplicate.get_node("GravelMargin").multimesh
		for i in range(gravel.instance_count):
			var placement := gravel.get_instance_transform(i)
			ok = check(placement.is_equal_approx(repeated.get_instance_transform(i)), "deterministic gravel") and ok
			ok = check(placement.origin.is_finite() and absf(placement.origin.x) < 6.0, "finite bounded margins") and ok
		duplicate.free()
		world.free()
	var source := Catalog.Loader.new().read_scene(Catalog.WORLDS[Catalog.EARTH]["path"])
	var private_world := catalog.prepare_scene(source, "Private")
	ok = check(not private_world["root"].has_node("LandingPortal") and not private_world["root"].has_node("ArrivalGround"), "bundled only") and ok
	private_world["root"].free()
	if ok: print("Portal mesh budget, clear aperture, light, occlusion and private isolation passed")
	quit(0 if ok else 1)
