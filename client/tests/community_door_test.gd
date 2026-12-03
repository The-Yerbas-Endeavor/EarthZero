extends SceneTree
const Brief = preload("res://creation_brief.gd")
const Catalog = preload("res://world_catalog.gd")
const Importer = preload("res://scene_importer.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var directory := "user://community-door-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var brief := Brief.new().make("Door test")
	var scene: Dictionary = brief["example"]
	scene["interactions"].append(brief["door_example"])
	var bad := scene.duplicate(true)
	bad["interactions"][2]["initial_on"] = "false"
	var ok: bool = Importer.new().parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty()
	bad = scene.duplicate(true)
	bad["spawn"] = [8,2,4]
	ok = Importer.new().parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty() and ok
	var id: String = game.library.save_world("Door test",scene,game.profile.data)
	ok = not id.is_empty() and game.reopen_creation(id) and ok
	var device = game.community_switches[2]
	ok = not device.active and device.mechanism.panel.get_child(1) is CollisionShape3D and ok
	game.player.position = Vector3(8,1,4)
	ok = game.interact_community_switch() and not device.active and game.message.text.contains("occupied") and ok
	game.player.position = Vector3(8,1,6)
	ok = game.interact_community_switch() and device.active and device.mechanism.panel.position.y > 4.0 and ok
	var path: String = game.community_state.path
	ok = game.travel(Catalog.EARTH) and game.reopen_creation(id) and game.community_switches[2].active and ok
	game.free()
	var restored = load("res://main.tscn").instantiate()
	restored.progress_directory = directory
	restored.library.directory = directory.path_join("library")
	root.add_child(restored)
	ok = restored.reopen_creation(id) and restored.community_switches[2].active and ok
	restored.player.position = Vector3(8,1,4)
	ok = restored.interact_community_switch() and restored.community_switches[2].active and ok
	restored.player.position = Vector3(8,1,2)
	ok = restored.interact_community_switch() and not restored.community_switches[2].active and ok
	ok = restored.community_switches[2].mechanism.panel.position == restored.community_switches[2].mechanism.closed_position and ok
	restored.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Community door validation, collision, obstruction, persistence passed")
	else:
		printerr("Community door regression failed")
	quit(0 if ok else 1)
