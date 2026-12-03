extends SceneTree
const Catalog = preload("res://world_catalog.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if game.world_id != Catalog.EARTH or game.player == null:
		quit(1)
		return
	var before = game.world_root
	var player = game.player
	var identity: Dictionary = game.profile.data.duplicate(true)
	if identity.is_empty() or game.travel("../invalid") or game.world_root != before:
		quit(1)
		return
	if not game.travel(Catalog.FRONTIER) or game.world_id != Catalog.FRONTIER or game.player != player or game.world_root == before or game.profile.data != identity:
		quit(1)
		return
	if not game.travel(Catalog.EARTH) or game.world_id != Catalog.EARTH or game.profile.data != identity:
		quit(1)
		return
	print("Gateway round trip and failure tests passed")
	quit(0)
