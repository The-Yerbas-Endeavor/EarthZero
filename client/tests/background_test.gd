extends SceneTree
const Catalog = preload("res://world_catalog.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var ok := true
	for id in [Catalog.EARTH, Catalog.FRONTIER, Catalog.EARTH]:
		ok = game.travel(id) and ok
		var backdrop: Node = game.world_root.get_node("WorldBackground")
		ok = backdrop.get_child_count() < 300 and backdrop.get_child_count() > 100 and ok
		for child in backdrop.get_children():
			ok = child is MeshInstance3D and ok
			ok = child.get_child_count() == 0 and ok
			ok = Vector2(child.position.x, child.position.z).length() >= 150.0 and ok
		ok = game.world_environment.environment.background_mode == Environment.BG_SKY and ok
		var previous: Environment = game.world_environment.environment
		ok = not game.travel("invalid") and game.world_environment.environment == previous and ok
	var scene: Dictionary = game.catalog.Loader.new().read_scene(Catalog.WORLDS[Catalog.EARTH]["path"])
	var imported: Dictionary = game.catalog.prepare_scene(scene, "Private test")
	ok = not imported["root"].has_node("WorldBackground") and ok
	game.activate_world(Catalog.SANDBOX, imported)
	ok = game.world_environment.environment.background_mode == Environment.BG_COLOR and ok
	ok = not game.world_environment.environment.fog_enabled and ok
	ok = game.world_sun.light_energy == 1.0 and ok
	game.free()
	if ok:
		print("Background isolation, travel, fallback and geometry budget passed")
	else:
		printerr("Background regression failed")
	quit(0 if ok else 1)
