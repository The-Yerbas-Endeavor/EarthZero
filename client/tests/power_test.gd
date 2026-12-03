extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Puzzle = preload("res://frontier_power.gd")
const State = preload("res://world_state_store.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var directory := "user://power-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	root.add_child(game)
	var ok: bool = not game.interact_power()
	ok = game.travel(Catalog.FRONTIER) and ok
	ok = not game.environmental_state.power_online() and not game.power_puzzle.beacon.visible and ok
	game.player.position = Vector3(0,1,0)
	ok = not game.interact_power() and ok
	game.player.position = Puzzle.POSITIONS[0]
	ok = game.interact_power() and game.environmental_state.relay_on(0) and ok
	ok = game.interact_power() and not game.environmental_state.relay_on(0) and ok
	game.player.position = Puzzle.POSITIONS[2]
	ok = game.interact_power() and game.environmental_state.relay_on(1) and game.environmental_state.relay_on(2) and ok
	var path: String = game.environmental_state.path
	var identity: Dictionary = game.profile.data.duplicate(true)
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	root.add_child(restarted)
	ok = restarted.travel(Catalog.FRONTIER) and restarted.environmental_state.relay_on(2) and not restarted.environmental_state.power_online() and ok
	restarted.player.position = Puzzle.POSITIONS[0]
	ok = restarted.interact_power() and restarted.environmental_state.power_online() and restarted.power_puzzle.beacon.visible and ok
	ok = restarted.interact_power() and restarted.environmental_state.power_online() and ok
	ok = restarted.travel(Catalog.EARTH) and not restarted.interact_power() and ok
	ok = restarted.travel(Catalog.FRONTIER) and restarted.power_puzzle.beacon.visible and ok
	restarted.free()
	var state = State.new()
	ok = state.load_for(identity,directory) and state.power_online() and not state.toggle_relay(1) and ok
	ok = not state.valid({"version":1,"player_id":identity["player_id"],"world_id":Catalog.FRONTIER,"states":{"power.relay_a":1}}) and ok
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Power puzzle toggles, restart, completion, travel and validation passed")
	else:
		printerr("Power puzzle regression failed")
	quit(0 if ok else 1)
