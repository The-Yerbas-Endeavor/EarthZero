extends SceneTree
const Brief = preload("res://creation_brief.gd")
const Catalog = preload("res://world_catalog.gd")
const State = preload("res://community_state_store.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var directory := "user://community-state-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var scene: Dictionary = Brief.new().make("Two lamps")["example"]
	var identity: Dictionary = game.profile.data.duplicate(true)
	var id: String = game.library.save_world("A",scene,identity)
	var other: String = game.library.save_world("B",scene,identity)
	var ok: bool = not id.is_empty() and not other.is_empty() and id != other
	ok = game.reopen_creation(id) and ok
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and game.community_switches[1].active and ok
	var path: String = game.community_state.path
	ok = game.reopen_creation(other) and not game.community_switches[1].active and ok
	ok = game.preview_scene(scene) and game.community_state == null and not game.community_switches[1].active and ok
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and game.community_switches[1].active and ok
	ok = game.travel(Catalog.EARTH) and game.community_state == null and ok
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	ok = restarted.reopen_creation(id) and restarted.community_switches[1].active and ok
	ok = not restarted.community_state.save_switch(99,true) and ok
	var record: Dictionary = restarted.library.read_world(id)
	var reader = State.new()
	ok = reader.load_for(identity,id,record["record"]["scene_sha256"],scene["interactions"],directory) and reader.current(1) and ok
	ok = not reader.valid({"version":1,"player_id":identity["player_id"],"world_id":other,"scene_sha256":reader.revision,"states":{"switch.1":true}}) and ok
	ok = not reader.valid({"version":1,"player_id":identity["player_id"],"world_id":id,"scene_sha256":reader.revision,"states":{"switch.99":true}}) and ok
	restarted.free()
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file == null:
		ok = false
	else:
		file.store_string("corrupt")
		file.close()
		var broken = load("res://main.tscn").instantiate()
		broken.progress_directory = directory
		broken.library.directory = directory.path_join("library")
		root.add_child(broken)
		ok = broken.reopen_creation(id) and not broken.community_state.writable and ok
		broken.player.position = Vector3(4,1,4)
		ok = broken.interact_community_switch() and not broken.community_switches[1].active and broken.message.text.contains("unchanged") and ok
		ok = FileAccess.get_file_as_string(path) == "corrupt" and ok
		broken.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for world in [id,other]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(world + ".json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Community state persistence, world isolation, preview and corruption passed")
	else:
		printerr("Community state regression failed")
	quit(0 if ok else 1)
