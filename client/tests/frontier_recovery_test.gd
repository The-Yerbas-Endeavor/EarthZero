extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Mission = preload("res://frontier_recovery.gd")
const Inventory = preload("res://player_inventory.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	var directory := "user://mission-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	game.progress_directory = directory
	root.add_child(game)
	var identity: Dictionary = game.profile.data.duplicate(true)
	var ok: bool = game.mission_markers.get_child_count() == 0 and game.inventory_items().is_empty()
	game.player.position = Mission.TERMINAL
	ok = not game.interact_mission() and ok
	ok = game.travel(Catalog.FRONTIER) and ok
	ok = game.mission_markers.get_child_count() == 1 and ok
	game.player.position = Mission.SAMPLES["west"]
	ok = not game.interact_mission() and ok
	game.player.position = Mission.TERMINAL
	ok = game.interact_mission() and ok
	ok = game.recovery.started and game.mission_markers.get_child_count() == 4 and ok
	ok = game.interact_mission() and not game.recovery.completed and ok
	game.player.position = Mission.SAMPLES["west"]
	ok = game.interact_mission() and ok
	ok = not game.interact_mission() and game.recovery.collected.size() == 1 and ok
	ok = game.inventory_items().get(Inventory.CORE,0) == 1 and ok
	var partial = Mission.new()
	var reader = preload("res://mission_progress.gd").new()
	ok = reader.configure(identity,directory) and reader.restore(partial) and ok
	ok = Inventory.from_mission(partial).get(Inventory.CORE,0) == 1 and ok
	game.open_inventory()
	ok = game.inventory_panel.dialog_text.contains("Signal core") and ok
	game.inventory_panel.hide()
	game.resume_play()
	ok = game.travel(Catalog.EARTH) and game.mission_markers.get_child_count() == 0 and ok
	ok = game.travel(Catalog.FRONTIER) and game.mission_markers.get_child_count() == 3 and ok
	for id in ["east","anomaly"]:
		game.player.position = Mission.SAMPLES[id]
		ok = game.interact_mission() and ok
	ok = game.recovery.collected.size() == 3 and not game.recovery.completed and ok
	ok = game.inventory_items().get(Inventory.CORE,0) == 3 and ok
	game.player.position = Mission.TERMINAL
	ok = game.interact_mission() and ok
	ok = game.inventory_items().get(Inventory.BADGE,0) == 1 and not game.inventory_items().has(Inventory.CORE) and ok
	ok = game.recovery.completed and game.mission_markers.get_child_count() == 0 and ok
	ok = not game.interact_mission() and game.profile.data == identity and ok
	var save_path: String = game.progression.path
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	root.add_child(restarted)
	ok = restarted.recovery.completed and restarted.recovery.collected.size() == 3 and restarted.profile.data == identity and ok
	ok = restarted.inventory_items().get(Inventory.BADGE,0) == 1 and restarted.inventory_items().size() == 1 and ok
	ok = restarted.travel(Catalog.FRONTIER) and restarted.mission_markers.get_child_count() == 0 and ok
	restarted.free()
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		ok = false
	else:
		file.store_string("invalid save")
		file.close()
		var broken = load("res://main.tscn").instantiate()
		broken.progress_directory = directory
		root.add_child(broken)
		ok = not broken.recovery.started and not broken.progression.writable and ok
		ok = broken.travel(Catalog.FRONTIER) and ok
		broken.player.position = Mission.TERMINAL
		ok = broken.interact_mission() and ok
		ok = FileAccess.get_file_as_string(save_path) == "invalid save" and ok
		broken.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Frontier mission, inventory, restart and corruption tests passed")
	else:
		printerr("Frontier mission test failed")
	quit(0 if ok else 1)
