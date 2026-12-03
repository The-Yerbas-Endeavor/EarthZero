extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Shelter = preload("res://frontier_shelter.gd")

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
	game.player.position = Vector3(-10,1,-21)
	ok = game.interact_shelter() and not game.shelter.door.opened and ok
	ok = game.shelter.door.panel.position == game.shelter.door.closed_position and ok
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Shelter door, collision, interaction range, obstruction and travel passed")
	else:
		printerr("Shelter regression failed")
	quit(0 if ok else 1)
