extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Brief = preload("res://creation_brief.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.library.directory = "user://gateway-test-" + Crypto.new().generate_random_bytes(16).hex_encode()
	var identity: Dictionary = game.profile.data.duplicate(true)
	var scene: Dictionary = Brief.new().make("Garden")["example"]
	var id: String = game.library.save_world("Garden", scene, identity)
	var destinations: Array = game.gateway_destinations()
	var ids: Array = []
	for record in destinations:
		ids.append(record["world_id"])
	var original = game.world_root
	var ok: bool = not id.is_empty() and ids.has(id) and ids.has(Catalog.FRONTIER) and not ids.has(Catalog.EARTH)
	ok = ok and not game.select_destination("../bad") and game.world_root == original
	ok = ok and game.select_destination(id) and game.world_id == id and game.profile.data == identity
	ok = ok and game.select_destination(Catalog.EARTH) and game.profile.data == identity
	if not id.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.library.directory.path_join(id + ".json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.library.directory))
	if ok:
		print("Unified gateway discovery and travel passed")
	quit(0 if ok else 1)
