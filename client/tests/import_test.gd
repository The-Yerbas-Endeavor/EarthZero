extends SceneTree
const Importer = preload("res://scene_importer.gd")
const Brief = preload("res://creation_brief.gd")
const Catalog = preload("res://world_catalog.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var scene: Dictionary = Brief.new().make("Test garden")["example"]
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		quit(1)
		return
	var original = game.world_root
	var identity: Dictionary = game.profile.data.duplicate(true)
	var bad := scene.duplicate(true)
	bad["spawn"] = [0,0,0]
	if game.preview_scene(bad) or game.world_root != original:
		quit(1)
		return
	bad = scene.duplicate(true)
	bad["scene_version"] = 3
	if game.preview_scene(bad):
		quit(1)
		return
	bad = scene.duplicate(true)
	bad["blocks"][0]["script"] = "unsafe"
	if game.preview_scene(bad):
		quit(1)
		return
	if not importer.parse_bytes("x".repeat(131073).to_utf8_buffer()).is_empty():
		quit(1)
		return
	if not game.preview_scene(scene) or game.world_id != Catalog.SANDBOX or game.profile.data != identity:
		quit(1)
		return
	var bad_switch := scene.duplicate(true)
	bad_switch["interactions"][1]["initial_on"] = 1
	if not importer.parse_bytes(JSON.stringify(bad_switch).to_utf8_buffer()).is_empty():
		quit(1)
		return
	bad_switch = scene.duplicate(true)
	bad_switch["interactions"][1]["target"] = "frontier.station"
	if not importer.parse_bytes(JSON.stringify(bad_switch).to_utf8_buffer()).is_empty():
		quit(1)
		return
	if game.community_switches.size() != 1 or game.interact_community_switch():
		quit(1)
		return
	game.player.position = Vector3(4,1,4)
	if not game.interact_community_switch() or not game.community_switches[1].active:
		quit(1)
		return
	if not game.interact_community_switch() or game.community_switches[1].active:
		quit(1)
		return
	if not game.interact_community_switch() or not game.preview_scene(scene) or game.community_switches[1].active:
		quit(1)
		return
	if not game.travel(Catalog.EARTH) or not game.community_switches.is_empty() or game.profile.data != identity:
		quit(1)
		return
	print("Sandbox preview and rejection tests passed")
	quit(0)
