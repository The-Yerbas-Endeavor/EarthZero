extends SceneTree
const Inventory = preload("res://player_inventory.gd")
const Store = preload("res://inventory_store.gd")
const Collectible = preload("res://genesis_collectible.gd")
const Catalog = preload("res://world_catalog.gd")
const Vault = preload("res://genesis_vault.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var directory := "user://inventory-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	root.add_child(game)
	var identity: Dictionary = game.profile.data.duplicate(true)
	var ok: bool = game.inventory_items().is_empty() and game.collectible_root.get_child_count() == 2
	game.player.position = Vault.POSITION
	ok = game.interact_vault() and game.message.text.contains("locked") and game.inventory_items().is_empty() and ok
	game.player.position = Vector3(0,1,-10)
	ok = not game.interact_collectible() and ok
	game.player.position = Collectible.POSITION
	ok = game.interact_collectible() and ok
	ok = game.journal_entries()[3]["status"] == "Active" and ok
	ok = game.achievement_entries()[0]["earned"] and not game.achievement_entries()[1]["earned"] and ok
	ok = game.inventory_items().get(Inventory.TOKEN,0) == 1 and game.collectible_root.get_child_count() == 0 and ok
	ok = not game.interact_collectible() and not game.item_store.grant(Inventory.TOKEN) and not game.item_store.grant(Inventory.BADGE) and ok
	ok = game.travel(Catalog.FRONTIER) and game.inventory_items().get(Inventory.TOKEN,0) == 1 and ok
	ok = game.travel(Catalog.EARTH) and game.collectible_root.get_child_count() == 0 and ok
	var path: String = game.item_store.path
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	root.add_child(restarted)
	ok = restarted.inventory_items().get(Inventory.TOKEN,0) == 1 and restarted.collectible_root.get_child_count() == 0 and ok
	ok = restarted.profile.data == identity and ok
	ok = restarted.travel(Catalog.FRONTIER) and ok
	restarted.player.position = Vault.POSITION
	ok = not restarted.interact_vault() and restarted.inventory_items().has(Inventory.TOKEN) and ok
	ok = restarted.travel(Catalog.EARTH) and ok
	restarted.player.position = Vault.POSITION
	ok = restarted.interact_vault() and restarted.inventory_items().get(Inventory.VAULT_PASS,0) == 1 and not restarted.inventory_items().has(Inventory.TOKEN) and ok
	ok = restarted.interact_vault() and restarted.message.text == Vault.ARCHIVE and ok
	ok = restarted.journal_entries()[3]["status"] == "Completed" and ok
	ok = restarted.achievement_entries()[0]["earned"] and restarted.achievement_entries()[1]["earned"] and ok
	ok = not restarted.item_store.redeem_vault_token() and not restarted.item_store.grant(Inventory.TOKEN) and restarted.collectible_root.get_child_count() == 0 and ok
	restarted.free()
	var store = Store.new()
	ok = store.load_for(identity,directory) and store.items.get(Inventory.VAULT_PASS,0) == 1 and ok
	ok = not store.valid({"version":1,"player_id":identity["player_id"],"items":{Inventory.TOKEN:1,Inventory.VAULT_PASS:1}}) and ok
	ok = not store.grant(Inventory.VAULT_PASS) and ok
	ok = not store.valid({"version":1,"player_id":identity["player_id"],"items":{Inventory.TOKEN:2}}) and ok
	ok = not store.valid({"version":1,"player_id":"other","items":{Inventory.TOKEN:1}}) and ok
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file == null:
		ok = false
	else:
		file.store_string("corrupt")
		file.close()
		ok = not store.load_for(identity,directory) and not store.grant(Inventory.TOKEN) and ok
		ok = FileAccess.get_file_as_string(path) == "corrupt" and ok
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Independent inventory, collection, travel, restart and rejection passed")
	else:
		printerr("Independent inventory regression failed")
	quit(0 if ok else 1)
