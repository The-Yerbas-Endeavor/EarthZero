extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Mission = preload("res://frontier_recovery.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var identity: Dictionary = game.profile.data.duplicate(true)
	var ok: bool = game.mission_markers.get_child_count() == 0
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
	ok = game.travel(Catalog.EARTH) and game.mission_markers.get_child_count() == 0 and ok
	ok = game.travel(Catalog.FRONTIER) and game.mission_markers.get_child_count() == 3 and ok
	for id in ["east","anomaly"]:
		game.player.position = Mission.SAMPLES[id]
		ok = game.interact_mission() and ok
	ok = game.recovery.collected.size() == 3 and not game.recovery.completed and ok
	game.player.position = Mission.TERMINAL
	ok = game.interact_mission() and ok
	ok = game.recovery.completed and game.mission_markers.get_child_count() == 0 and ok
	ok = not game.interact_mission() and game.profile.data == identity and ok
	game.free()
	if ok:
		print("Frontier mission activation, collection, travel and completion passed")
	else:
		printerr("Frontier mission test failed")
	quit(0 if ok else 1)
