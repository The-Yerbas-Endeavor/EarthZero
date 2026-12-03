extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Shelter = preload("res://frontier_shelter.gd")
const State = preload("res://world_state_store.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	var directory := "user://shelter-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	game.progress_directory = directory
	root.add_child(game)
	var ok: bool = not is_instance_valid(game.shelter) and not game.interact_shelter()
	ok = game.travel(Catalog.FRONTIER) and ok
	var door = game.shelter.door
	ok = not door.opened and door.panel.position == door.closed_position and ok
	ok = door.panel.get_child(1) is CollisionShape3D and ok
	game.player.position = Vector3(0,1,0)
	ok = not game.interact_shelter() and ok
	game.player.position = Shelter.SWITCH
	ok = game.interact_shelter() and door.opened and door.panel.position.y > 4.0 and ok
	game.player.position = Vector3(-10,1,-19)
	ok = game.interact_shelter() and door.opened and game.message.text.contains("occupied") and ok
	ok = game.travel(Catalog.EARTH) and not is_instance_valid(game.shelter) and ok
	ok = game.travel(Catalog.FRONTIER) and game.shelter.door.opened and ok
	var path: String = game.environmental_state.path
	var identity: Dictionary = game.profile.data.duplicate(true)
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	root.add_child(restarted)
	ok = restarted.travel(Catalog.FRONTIER) and restarted.shelter.door.opened and ok
	restarted.player.position = Vector3(-10,1,-21)
	ok = restarted.interact_shelter() and not restarted.shelter.door.opened and ok
	ok = restarted.shelter.door.panel.position == restarted.shelter.door.closed_position and ok
	restarted.free()
	var state = State.new()
	ok = state.load_for(identity,directory) and not state.door_open() and state.states.has(State.DOOR) and ok
	ok = not state.valid({"version":1,"player_id":identity["player_id"],"world_id":Catalog.EARTH,"states":{State.DOOR:true}}) and ok
	ok = not state.valid({"version":1,"player_id":identity["player_id"],"world_id":Catalog.FRONTIER,"states":{State.DOOR:1}}) and ok
	ok = not state.valid({"version":1,"player_id":identity["player_id"],"world_id":Catalog.FRONTIER,"states":{"unknown":true}}) and ok
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file == null:
		ok = false
	else:
		file.store_string("corrupt")
		file.close()
		var broken = load("res://main.tscn").instantiate()
		broken.progress_directory = directory
		root.add_child(broken)
		ok = broken.travel(Catalog.FRONTIER) and not broken.environmental_state.writable and ok
		broken.player.position = Shelter.SWITCH
		ok = broken.interact_shelter() and not broken.shelter.door.opened and broken.message.text.contains("unchanged") and ok
		ok = FileAccess.get_file_as_string(path) == "corrupt" and ok
		broken.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Shelter door, collision, obstruction, travel, restart and corruption passed")
	else:
		printerr("Shelter regression failed")
	quit(0 if ok else 1)
