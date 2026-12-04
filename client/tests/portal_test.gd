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
		var ring := portal.get_node("Ring")
		ok = check(ring.aperture_radius >= 2.0 and not ring.destination.is_empty(), "assigned circular aperture") and ok
		var torus_count := 0
		for child in ring.get_children():
			if child is MeshInstance3D and child.mesh is TorusMesh:
				torus_count += 1
				ok = check(child.mesh.inner_radius >= ring.aperture_radius-0.02, "ring clear aperture") and ok
		ok = check(torus_count == 3, "three bounded ring layers") and ok
		ok = check(ring.get_node("RingCollision").get_child_count() == 32, "annular collision segments") and ok
		ok = check(ring.aperture.material_override is ShaderMaterial, "cosmic surface shader") and ok
		ok = check(not ring.identification.no_depth_test, "sign respects occlusion") and ok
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
