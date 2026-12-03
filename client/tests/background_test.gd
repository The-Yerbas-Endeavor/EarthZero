extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Background = preload("res://world_background.gd")

func _initialize() -> void:
	call_deferred("run")

func collisions(node: Node) -> Array:
	var result: Array = []
	for child in node.get_children():
		if child is StaticBody3D:
			for part in child.get_children():
				if part is CollisionShape3D:
					result.append([child.transform, child.collision_layer, child.collision_mask, part.transform, part.shape.size])
	return result

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var ok := true
	var identity: Dictionary = game.profile.data.duplicate(true)
	var player: CharacterBody3D = game.player
	for id in [Catalog.EARTH, Catalog.FRONTIER, Catalog.EARTH]:
		var scene: Dictionary = Catalog.Loader.new().read_scene(Catalog.WORLDS[id]["path"])
		var plain: Dictionary = game.catalog.prepare_scene(scene, "Baseline")
		ok = game.travel(id) and ok
		ok = collisions(game.world_root) == collisions(plain["root"]) and ok
		ok = game.interactions == plain["interactions"] and game.spawn == plain["spawn"] and ok
		ok = game.profile.data == identity and game.player == player and ok
		var backdrop: Node = game.world_root.get_node("WorldBackground")
		ok = backdrop.get_child_count() > 0 and backdrop.get_child_count() <= 64 and ok
		for child in backdrop.get_children():
			ok = child is MeshInstance3D and child.get_child_count() == 0 and ok
			ok = child.position.is_finite() and child.mesh.get_aabb().size.is_finite() and ok
		var env: Environment = game.world_environment.environment
		ok = env.background_mode == Environment.BG_SKY and env.sky.sky_material is PanoramaSkyMaterial and ok
		ok = env.sky.sky_material.panorama.get_width() == 2048 and ok
		var ground: StandardMaterial3D = game.world_root.get_child(0).get_child(0).material_override
		ok = ground.albedo_texture != null and ground.normal_texture != null and ground.roughness_texture != null and ok
		ok = ground.uv1_world_triplanar and ground.normal_enabled and ok
		ok = not game.travel("invalid") and game.world_environment.environment == env and ok
		plain["root"].free()
	# Chamfered mesh stays inside the original box and retains its outer extents.
	var builder := Background.new()
	var bevel: ArrayMesh = builder.beveled_box(Vector3(3, 4, 5), 0.045)
	ok = bevel.get_aabb().size.is_equal_approx(Vector3(3, 4, 5)) and ok
	ok = bevel.surface_get_array_len(0) <= 150 and ok
	builder.free()
	var private_scene: Dictionary = Catalog.Loader.new().read_scene(Catalog.WORLDS[Catalog.EARTH]["path"])
	var imported: Dictionary = game.catalog.prepare_scene(private_scene, "Private test")
	ok = not imported["root"].has_node("WorldBackground") and ok
	var original_material: StandardMaterial3D = imported["root"].get_child(0).get_child(0).material_override
	ok = original_material.albedo_texture == null and ok
	game.activate_world(Catalog.SANDBOX, imported)
	ok = game.world_environment.environment.background_mode == Environment.BG_COLOR and ok
	ok = not game.world_environment.environment.fog_enabled and ok
	ok = game.world_sun.light_energy == 1.0 and game.world_sun.light_color == Color.WHITE and ok
	ok = game.world_sun.rotation_degrees.is_equal_approx(Vector3(-55, -30, 0)) and ok
	game.free()
	if ok:
		print("Arrival materials, collision equivalence, travel, bevel bounds and private fallback passed")
	else:
		printerr("Background regression failed")
	quit(0 if ok else 1)
