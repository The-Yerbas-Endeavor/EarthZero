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
	ok = linked_test(directory) and ok
	ok = puzzle_test(directory) and ok
	ok = mission_test(directory) and ok
	ok = npc_test(directory) and ok
	ok = npc_mission_test(directory) and ok
	ok = npc_interface_test(directory) and ok
	ok = story_choice_test(directory) and ok
	ok = decision_mission_test(directory) and ok
	ok = branching_mission_test(directory) and ok
	ok = exported_story_test(directory) and ok
	ok = collectible_definition_test() and ok
	ok = collectible_representation_test() and ok
	ok = collectible_lifecycle_test(directory) and ok
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Community door validation, collision, obstruction, persistence passed")
	else:
		printerr("Community door regression failed")
	quit(0 if ok else 1)

func linked_test(directory: String) -> bool:
	var brief := Brief.new().make("Linked door test")
	var scene: Dictionary = brief["example"]
	scene["scene_version"] = 4
	scene["interactions"][1]["object_id"] = "control"
	scene["interactions"][1]["target_id"] = "access"
	scene["interactions"][1]["position"] = [6.5,1,4]
	var door: Dictionary = brief["door_example"]
	door["object_id"] = "access"
	scene["interactions"].append(door)
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	for invalid in ["missing","control"]:
		var bad := scene.duplicate(true)
		bad["interactions"][1]["target_id"] = invalid
		if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
			return false
	var bad := scene.duplicate(true)
	bad["interactions"][2]["object_id"] = "control"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var id: String = game.library.save_world("Linked test",scene,game.profile.data)
	if id.is_empty() or not game.reopen_creation(id):
		game.free()
		return false
	game.player.position = Vector3(6.5,1,4)
	var ok: bool = game.interact_community_switch() and not game.community_switches[1].active and not game.community_switches[2].active
	game.player.position = Vector3(5.5,1,4)
	ok = game.interact_community_switch() and game.community_switches[1].active and game.community_switches[2].active and ok
	var path: String = game.community_state.path
	var previous := FileAccess.get_file_as_string(path)
	ok = not game.community_state.save_switch(1,false) and game.community_state.current(1) and game.community_state.current(2) and ok
	ok = FileAccess.get_file_as_string(path) == previous and ok
	var inconsistent: Dictionary = JSON.parse_string(previous)
	inconsistent["states"]["switch.2"] = false
	ok = not game.community_state.valid(inconsistent) and ok
	ok = not game.community_state.save_devices({1:false,99:true}) and game.community_state.current(1) and game.community_state.current(2) and ok
	game.player.position = Vector3(8,1,6)
	ok = game.interact_community_switch() and game.community_switches[2].active and ok
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	ok = restarted.reopen_creation(id) and restarted.community_switches[1].active and restarted.community_switches[2].active and ok
	restarted.player.position = Vector3(5.5,1,4)
	ok = restarted.interact_community_switch() and not restarted.community_switches[1].active and not restarted.community_switches[2].active and ok
	restarted.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func puzzle_test(directory: String) -> bool:
	var brief := Brief.new().make("Multi-switch puzzle")
	var scene: Dictionary = brief["example"]
	scene["scene_version"] = 5
	scene["interactions"][1]["object_id"] = "control_a"
	scene["interactions"][1]["target_id"] = "access"
	var door: Dictionary = brief["door_example"]
	door["object_id"] = "access"
	scene["interactions"].append(door)
	scene["interactions"].append({"capability":"interaction.switch","version":1,"position":[6.5,1,4],"name":"Control B","object_id":"control_b","target_id":"access","initial_on":false})
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	var bad := scene.duplicate(true)
	bad["scene_version"] = 4
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["interactions"][2]["initial_on"] = true
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	for i in range(7):
		var extra: Dictionary = bad["interactions"][3].duplicate(true)
		extra["object_id"] = "extra_" + str(i)
		bad["interactions"].append(extra)
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var id: String = game.library.save_world("Puzzle test",scene,game.profile.data)
	if id.is_empty() or not game.reopen_creation(id):
		game.free()
		return false
	game.player.position = Vector3(4,1,4)
	var ok: bool = game.interact_community_switch() and game.community_switches[1].active and not game.community_switches[2].active and not game.community_switches[3].active
	var path: String = game.community_state.path
	var partial := FileAccess.get_file_as_string(path)
	ok = not game.community_state.save_switch(2,true) and FileAccess.get_file_as_string(path) == partial and ok
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	if not restarted.reopen_creation(id):
		restarted.free()
		return false
	ok = restarted.community_switches[1].active and not restarted.community_switches[2].active and not restarted.community_switches[3].active and ok
	restarted.player.position = Vector3(6.5,1,4)
	ok = restarted.interact_community_switch() and not restarted.community_switches[2].active and not restarted.community_switches[3].active and restarted.message.text.contains("occupied") and ok
	ok = FileAccess.get_file_as_string(path) == partial and ok
	restarted.player.position = Vector3(6.5,1,2.5)
	ok = restarted.interact_community_switch() and restarted.community_switches[1].active and restarted.community_switches[2].active and restarted.community_switches[3].active and ok
	ok = restarted.travel(Catalog.EARTH) and restarted.reopen_creation(id) and restarted.community_switches[2].active and ok
	restarted.player.position = Vector3(4,1,4)
	ok = restarted.interact_community_switch() and not restarted.community_switches[1].active and not restarted.community_switches[2].active and restarted.community_switches[3].active and ok
	restarted.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func mission_test(directory: String) -> bool:
	var scene: Dictionary = Brief.new().make("Research mission")["mission_example"]
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	var bad := scene.duplicate(true)
	bad["mission"]["objectives"][0]["object_id"] = "missing"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["mission"]["objectives"][1]["objective_id"] = "power_a"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["mission"]["objectives"][0]["required_on"] = 1
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["mission"]["reward"] = "trusted_badge"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var id: String = game.library.save_world("Research mission",scene,game.profile.data)
	if id.is_empty() or not game.reopen_creation(id):
		game.free()
		return false
	var inventory: Dictionary = game.inventory_items().duplicate(true)
	var achievements: Array = game.achievement_entries().duplicate(true)
	var ok: bool = game.community_mission_progress()["completed"] == 0 and game.journal_entries().size() == 5
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and game.community_mission_progress()["completed"] == 1 and ok
	var path: String = game.community_state.path
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	if not restarted.reopen_creation(id):
		restarted.free()
		return false
	ok = restarted.community_mission_progress()["completed"] == 1 and ok
	restarted.player.position = Vector3(4,1,-4)
	var before := FileAccess.get_file_as_string(path)
	restarted.community_state.writable = false
	ok = restarted.interact_community_switch() and not restarted.community_mission_progress()["ever_completed"] and not restarted.community_mission_progress()["complete"] and FileAccess.get_file_as_string(path) == before and ok
	restarted.community_state.writable = true
	ok = restarted.interact_community_switch() and restarted.community_mission_progress()["complete"] and ok
	var journal: Array = restarted.journal_entries()
	ok = journal.size() == 5 and journal[-1]["status"] == "Completed" and restarted.community_mission_progress()["ever_completed"] and ok
	ok = restarted.inventory_items() == inventory and restarted.achievement_entries() == achievements and ok
	ok = restarted.travel(Catalog.EARTH) and restarted.community_mission_progress().is_empty() and restarted.journal_entries().size() == 4 and ok
	ok = restarted.reopen_creation(id) and restarted.community_mission_progress()["complete"] and ok
	restarted.player.position = Vector3(4,1,4)
	ok = restarted.interact_community_switch() and not restarted.community_mission_progress()["complete"] and restarted.community_mission_progress()["ever_completed"] and ok
	restarted.free()
	restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	if not restarted.reopen_creation(id):
		restarted.free()
		return false
	ok = not restarted.community_mission_progress()["complete"] and restarted.community_mission_progress()["ever_completed"] and ok
	ok = restarted.preview_scene(scene) and restarted.community_mission_progress()["completed"] == 0 and restarted.community_state == null and not restarted.community_mission_progress()["ever_completed"] and ok
	restarted.player.position = Vector3(4,1,4)
	ok = restarted.interact_community_switch() and ok
	restarted.player.position = Vector3(4,1,-4)
	ok = restarted.interact_community_switch() and restarted.community_mission_progress()["complete"] and not restarted.community_mission_progress()["ever_completed"] and ok
	restarted.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func npc_test(directory: String) -> bool:
	var scene: Dictionary = Brief.new().make("NPC test")["mission_example"]
	scene["scene_version"] = 7
	scene["interactions"].append({"capability":"interaction.npc","version":1,"position":[-4,1,4],"name":"Research guide","dialogue":["Welcome, traveler.","Restore the two relays."]})
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	for invalid in [[],[""],["   "],[1],["a".repeat(241)],["1","2","3","4","5","6","7","8","9"]]:
		var bad := scene.duplicate(true)
		bad["interactions"][-1]["dialogue"] = invalid
		if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
			return false
	var bad := scene.duplicate(true)
	bad["scene_version"] = 6
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	if not game.preview_scene(scene):
		game.free()
		return false
	var npc_count := 0
	for child in game.world_root.get_children():
		if child.get_script() == preload("res://community_npc.gd"):
			npc_count += 1
	var ok: bool = npc_count == 1 and game.npc_dialogue_offsets.is_empty()
	game.player.position = Vector3(-4,1,-4)
	ok = not game.interact_community_npc() and ok
	game.player.position = Vector3(-4,1,4)
	ok = game.interact_community_npc() and game.message.text.contains("Welcome, traveler.") and ok
	ok = game.interact_community_npc() and game.message.text.contains("Restore the two relays.") and ok
	ok = game.interact_community_npc() and game.message.text.contains("Welcome, traveler.") and ok
	ok = game.community_mission_progress()["completed"] == 0 and ok
	ok = game.travel(Catalog.EARTH) and game.npc_dialogue_offsets.is_empty() and ok
	ok = game.preview_scene(scene) and game.npc_dialogue_offsets.is_empty() and ok
	game.player.position = Vector3(-4,1,4)
	ok = game.interact_community_npc() and game.message.text.contains("Welcome, traveler.") and ok
	game.free()
	return ok

func npc_mission_test(directory: String) -> bool:
	var scene: Dictionary = Brief.new().make("NPC mission")["mission_example"]
	scene["scene_version"] = 7
	scene["interactions"].append({"capability":"interaction.npc","version":1,"position":[-4,1,4],"name":"Research guide","dialogue":["Welcome.","Find the relays."],"mission_dialogue":{"active":["One relay online.","Keep going."],"completed":["Station restored.","Thank you."]}})
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	for invalid in [{},{"unknown":["Invalid"]},{"active":[]},{"completed":[1]}]:
		var bad := scene.duplicate(true)
		bad["interactions"][-1]["mission_dialogue"] = invalid
		if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
			return false
	var bad := scene.duplicate(true)
	bad.erase("mission")
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var id: String = game.library.save_world("NPC mission",scene,game.profile.data)
	if id.is_empty() or not game.reopen_creation(id):
		game.free()
		return false
	game.player.position = Vector3(-4,1,4)
	var ok: bool = game.interact_community_npc() and game.message.text.contains("Welcome.")
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and ok
	game.player.position = Vector3(-4,1,4)
	ok = game.interact_community_npc() and game.message.text.contains("One relay online.") and ok
	ok = game.interact_community_npc() and game.message.text.contains("Keep going.") and ok
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and ok
	game.player.position = Vector3(-4,1,4)
	ok = game.interact_community_npc() and game.message.text.contains("Find the relays.") and ok
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and ok
	game.player.position = Vector3(4,1,-4)
	ok = game.interact_community_switch() and game.community_mission_progress()["ever_completed"] and ok
	game.player.position = Vector3(-4,1,4)
	ok = game.interact_community_npc() and game.message.text.contains("Station restored.") and ok
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and not game.community_mission_progress()["complete"] and ok
	game.player.position = Vector3(-4,1,4)
	ok = game.interact_community_npc() and game.message.text.contains("Thank you.") and ok
	var path: String = game.community_state.path
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	if not restarted.reopen_creation(id):
		restarted.free()
		return false
	restarted.player.position = Vector3(-4,1,4)
	ok = restarted.interact_community_npc() and restarted.message.text.contains("Station restored.") and ok
	restarted.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func npc_interface_test(directory: String) -> bool:
	var brief := Brief.new().make("NPC interface")
	var scene: Dictionary = brief["mission_example"]
	scene["scene_version"] = 7
	scene["interactions"].append(brief["npc_example"])
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	if not game.preview_scene(scene):
		game.free()
		return false
	game.player.position = Vector3(-4,1,4)
	var ok: bool = game.open_npc_conversation() and game.npc_panel.visible and game.npc_panel.title == "Research guide"
	ok = game.npc_panel_line.text.contains("Welcome, traveler.") and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and ok
	game.advance_npc_conversation(&"next")
	ok = game.npc_panel_line.text.contains("Restore the two relays.") and ok
	game.npc_panel.hide()
	game.close_npc_conversation()
	ok = game.npc_panel_index == -1 and not game.npc_panel.visible and ok
	ok = game.open_npc_conversation() and ok
	ok = game.travel(Catalog.EARTH) and not game.npc_panel.visible and game.npc_panel_index == -1 and ok
	game.free()
	return ok

func story_choice_test(directory: String) -> bool:
	var brief := Brief.new().make("Story choice")
	var scene: Dictionary = brief["mission_example"]
	scene["scene_version"] = 8
	var npc: Dictionary = brief["npc_example"]
	npc["choice"] = {"choice_id":"priority","prompt":"Which facility should receive priority?","options":[{"option_id":"medical","label":"Medical facility","response":"We will restore medical services."},{"option_id":"radio","label":"Communications","response":"We will restore communications."}]}
	scene["interactions"].append(npc)
	var witness := {"capability":"interaction.npc","version":1,"position":[-8,1,-4],"name":"Station doctor","dialogue":["Awaiting your decision."],"mission_dialogue":{"active":["Mission underway."]},"decision_dialogue":{"choice_id":"priority","options":{"medical":["Medical priority confirmed."],"radio":["Communications priority confirmed."]}}}
	scene["interactions"].append(witness)
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	var bad := scene.duplicate(true)
	bad["scene_version"] = 7
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["interactions"].append(npc.duplicate(true))
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["interactions"][-2]["choice"]["options"][1]["option_id"] = "medical"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["interactions"][-1]["decision_dialogue"]["choice_id"] = "missing"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["interactions"][-1]["decision_dialogue"]["options"]["unknown"] = ["Invalid option."]
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["interactions"][2]["initial_on"] = true
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["mission"]["objectives"][0]["object_id"] = "missing"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var id: String = game.library.save_world("Story choice",scene,game.profile.data)
	if id.is_empty() or not game.reopen_creation(id):
		game.free()
		return false
	game.player.position = Vector3(-8,1,-4)
	var ok: bool = game.interact_community_npc() and game.message.text.contains("Awaiting your decision.")
	game.player.position = Vector3(-4,1,4)
	ok = game.open_npc_conversation() and game.npc_choice_buttons[0].visible and game.npc_choice_buttons[1].visible and not game.npc_next_button.visible and ok
	var path: String = game.community_state.path
	game.community_state.writable = false
	game.advance_npc_conversation(&"choice_0")
	ok = game.story_decision("priority").is_empty() and not FileAccess.file_exists(path) and ok
	game.community_state.writable = true
	game.advance_npc_conversation(&"choice_0")
	ok = game.story_decision("priority") == "medical" and game.npc_panel_line.text.contains("restore medical services") and not game.npc_choice_buttons[0].visible and ok
	ok = not game.community_state.save_decision("priority","radio") and not game.community_state.save_decision("unknown","radio") and ok
	game.npc_panel.hide()
	game.close_npc_conversation()
	game.player.position = Vector3(4,1,4)
	ok = game.interact_community_switch() and game.story_decision("priority") == "medical" and ok
	game.player.position = Vector3(-8,1,-4)
	ok = game.interact_community_npc() and game.message.text.contains("Medical priority confirmed.") and ok
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	restarted.library.directory = directory.path_join("library")
	root.add_child(restarted)
	if not restarted.reopen_creation(id):
		restarted.free()
		return false
	restarted.player.position = Vector3(-8,1,-4)
	ok = restarted.interact_community_npc() and restarted.message.text.contains("Medical priority confirmed.") and ok
	restarted.player.position = Vector3(-4,1,4)
	ok = restarted.story_decision("priority") == "medical" and restarted.open_npc_conversation() and restarted.npc_panel_line.text.contains("Your decision: Medical facility") and not restarted.npc_choice_buttons[0].visible and ok
	ok = restarted.travel(Catalog.EARTH) and restarted.story_decision("priority").is_empty() and ok
	ok = restarted.preview_scene(scene) and restarted.story_decision("priority").is_empty() and ok
	restarted.player.position = Vector3(-4,1,4)
	ok = restarted.open_npc_conversation() and ok
	restarted.advance_npc_conversation(&"choice_1")
	ok = restarted.story_decision("priority") == "radio" and restarted.community_state == null and ok
	restarted.npc_panel.hide()
	restarted.close_npc_conversation()
	restarted.player.position = Vector3(-8,1,-4)
	ok = restarted.interact_community_npc() and restarted.message.text.contains("Communications priority confirmed.") and ok
	ok = restarted.reopen_creation(id) and restarted.story_decision("priority") == "medical" and ok
	restarted.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func decision_mission_test(directory: String) -> bool:
	var brief := Brief.new().make("Decision mission")
	var scene: Dictionary = brief["mission_example"]
	scene["scene_version"] = 8
	var npc: Dictionary = brief["npc_example"]
	npc["choice"] = {"choice_id":"priority","prompt":"Choose a facility.","options":[{"option_id":"medical","label":"Medical","response":"Medical selected."},{"option_id":"radio","label":"Radio","response":"Radio selected."},{"option_id":"decline","label":"Decline","response":"No priority selected."}]}
	scene["interactions"].append(npc)
	scene["mission"]["objectives"].append({"objective_id":"priority","name":"Choose a facility","choice_id":"priority","option_ids":["medical","radio"]})
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	for invalid in [[],["medical"],["medical","medical"],["medical","unknown"],["medical",1]]:
		var bad := scene.duplicate(true)
		bad["mission"]["objectives"][-1]["option_ids"] = invalid
		if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
			return false
	var ok := true
	for option_id in ["medical","radio","decline"]:
		var game = load("res://main.tscn").instantiate()
		game.progress_directory = directory
		game.library.directory = directory.path_join("library")
		root.add_child(game)
		var id: String = game.library.save_world("Decision mission " + option_id,scene,game.profile.data)
		if id.is_empty() or not game.reopen_creation(id):
			game.free()
			return false
		var path: String = game.community_state.path
		var accepted: bool = option_id != "decline"
		game.player.position = Vector3(4,1,4)
		ok = game.interact_community_switch() and ok
		game.player.position = Vector3(4,1,-4)
		ok = game.interact_community_switch() and game.community_mission_progress()["completed"] == 3 and not game.community_mission_progress()["ever_completed"] and ok
		game.player.position = Vector3(-4,1,4)
		ok = game.open_npc_conversation() and ok
		game.community_state.writable = false
		game.advance_npc_conversation(StringName("choice_" + str(["medical","radio","decline"].find(option_id))))
		ok = game.story_decision("priority").is_empty() and not game.community_mission_progress()["ever_completed"] and ok
		game.community_state.writable = true
		game.advance_npc_conversation(StringName("choice_" + str(["medical","radio","decline"].find(option_id))))
		ok = game.story_decision("priority") == option_id and game.community_mission_progress()["complete"] == accepted and game.community_mission_progress()["ever_completed"] == accepted and ok
		game.free()
		var restarted = load("res://main.tscn").instantiate()
		restarted.progress_directory = directory
		restarted.library.directory = directory.path_join("library")
		root.add_child(restarted)
		if not restarted.reopen_creation(id):
			restarted.free()
			return false
		ok = restarted.story_decision("priority") == option_id and restarted.community_mission_progress()["ever_completed"] == accepted and ok
		restarted.free()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func branching_mission_test(directory: String) -> bool:
	var brief := Brief.new().make("Branching mission")
	var scene: Dictionary = brief["mission_example"]
	scene["scene_version"] = 8
	var npc: Dictionary = brief["npc_example"]
	npc["choice"] = {"choice_id":"priority","prompt":"Choose a facility.","options":[{"option_id":"medical","label":"Medical","response":"Restore medical power."},{"option_id":"radio","label":"Radio","response":"Restore radio power."}]}
	scene["interactions"].append(npc)
	# Independent devices are required only by their corresponding branch.
	scene["interactions"][0].erase("target_id")
	scene["interactions"][1].erase("target_id")
	scene["mission"]["objectives"] = [
		{"objective_id":"priority","name":"Choose a facility","choice_id":"priority","option_ids":["medical","radio"]},
		{"objective_id":"medical_power","name":"Restore medical power","object_id":scene["interactions"][0]["object_id"],"required_on":true,"when":{"choice_id":"priority","option_id":"medical"}},
		{"objective_id":"radio_power","name":"Restore radio power","object_id":scene["interactions"][1]["object_id"],"required_on":true,"when":{"choice_id":"priority","option_id":"radio"}}
	]
	var importer = Importer.new()
	if importer.parse_bytes(JSON.stringify(scene).to_utf8_buffer()).is_empty():
		return false
	var bad := scene.duplicate(true)
	bad["mission"]["objectives"][1]["when"]["option_id"] = "missing"
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	bad = scene.duplicate(true)
	bad["mission"]["objectives"].remove_at(0)
	if not importer.parse_bytes(JSON.stringify(bad).to_utf8_buffer()).is_empty():
		return false
	var ok := true
	for branch_index in range(2):
		var option_id: String = ["medical","radio"][branch_index]
		var game = load("res://main.tscn").instantiate()
		game.progress_directory = directory
		game.library.directory = directory.path_join("library")
		root.add_child(game)
		var id: String = game.library.save_world("Branching mission " + option_id,scene,game.profile.data)
		if id.is_empty() or not game.reopen_creation(id):
			game.free()
			return false
		var path: String = game.community_state.path
		ok = game.community_mission_progress()["total"] == 1 and not game.community_mission_progress()["complete"] and ok
		game.player.position = Vector3(-4,1,4)
		ok = game.open_npc_conversation() and ok
		game.advance_npc_conversation(StringName("choice_" + str(branch_index)))
		ok = game.story_decision("priority") == option_id and game.community_mission_progress()["total"] == 2 and game.community_mission_progress()["completed"] == 1 and not game.community_mission_progress()["ever_completed"] and ok
		game.npc_panel.hide()
		game.close_npc_conversation()
		game.player.position = Vector3(4,1,4 if branch_index == 0 else -4)
		ok = game.interact_community_switch() and game.community_mission_progress()["complete"] and game.community_mission_progress()["ever_completed"] and not game.community_switches[1-branch_index].active and ok
		game.free()
		var restored = load("res://main.tscn").instantiate()
		restored.progress_directory = directory
		restored.library.directory = directory.path_join("library")
		root.add_child(restored)
		if not restored.reopen_creation(id):
			restored.free()
			return false
		ok = restored.story_decision("priority") == option_id and restored.community_mission_progress()["complete"] and restored.community_mission_progress()["ever_completed"] and ok
		var before := FileAccess.get_file_as_string(path)
		ok = restored.preview_scene(scene) and restored.story_decision("priority").is_empty() and restored.community_mission_progress()["total"] == 1 and ok
		restored.player.position = Vector3(-4,1,4)
		ok = restored.open_npc_conversation() and ok
		restored.advance_npc_conversation(StringName("choice_" + str(1-branch_index)))
		ok = restored.story_decision("priority") != option_id and restored.community_mission_progress()["total"] == 2 and FileAccess.get_file_as_string(path) == before and ok
		restored.free()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	return ok

func exported_story_test(directory: String) -> bool:
	var path := directory.path_join("story-brief.json")
	if not Brief.new().export_brief("Restore a facility",path):
		return false
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not data is Dictionary or not data.has("story_example") or not data.has("story_scene_instructions"):
		return false
	var scene := Importer.new().parse_bytes(JSON.stringify(data["story_example"]).to_utf8_buffer())
	if scene.is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var ok := true
	for branch in range(2):
		ok = game.preview_scene(scene) and ok
		game.player.position = Vector3(-4,1,4)
		ok = game.open_npc_conversation() and ok
		game.advance_npc_conversation(StringName("choice_" + str(branch)))
		ok = game.story_decision("priority") == ["medical","radio"][branch] and ok
		game.npc_panel.hide()
		game.close_npc_conversation()
		game.player.position = Vector3(-8,1,-4)
		ok = game.interact_community_npc() and game.message.text.contains(["medical relay","radio relay"][branch]) and ok
		game.player.position = Vector3(4,1,4 if branch == 0 else -4)
		ok = game.interact_community_switch() and game.community_mission_progress()["complete"] and game.community_state == null and ok
	game.free()
	return ok

func collectible_definition_test() -> bool:
	var loader = preload("res://world_loader.gd").new()
	var collectible = preload("res://community_collectible.gd").new()
	var scene: Dictionary = Brief.new().make("Collectible validation")["story_example"]
	scene["scene_version"] = 9
	var item := {"capability":"interaction.collectible","version":1,"object_id":"access_key","name":"Access key","description":"A local station key.","position":[2,1,0]}
	scene["interactions"].append(item)
	if not loader.validate(scene):
		return false
	var bad := scene.duplicate(true)
	bad["scene_version"] = 8
	if loader.validate(bad):
		return false
	bad = scene.duplicate(true)
	bad["interactions"].append(item.duplicate(true))
	if loader.validate(bad):
		return false
	bad = scene.duplicate(true)
	bad["interactions"][-1]["object_id"] = "medical_relay"
	if loader.validate(bad):
		return false
	for field in ["description","name","object_id","position","version"]:
		bad = scene.duplicate(true)
		bad["interactions"][-1].erase(field)
		if loader.validate(bad):
			return false
	bad = scene.duplicate(true)
	bad["interactions"][-1]["global_reward"] = true
	if loader.validate(bad):
		return false
	bad = scene.duplicate(true)
	for index in range(32):
		var extra := item.duplicate(true)
		extra["object_id"] = "item_" + str(index)
		bad["interactions"].append(extra)
	if loader.validate(bad):
		return false
	var allowed: Dictionary = collectible.definitions(scene["interactions"])
	if allowed.size() != 1 or not collectible.valid_inventory([],allowed):
		return false
	var result: Dictionary = collectible.collect([],allowed,"access_key")
	if not result["ok"] or result["items"] != ["access_key"]:
		return false
	return not collectible.collect(result["items"],allowed,"access_key")["ok"] and not collectible.collect([],allowed,"unknown")["ok"] and not collectible.valid_inventory(["access_key","access_key"],allowed) and not collectible.valid_inventory(["unknown"],allowed)

func collectible_representation_test() -> bool:
	var scene: Dictionary = Brief.new().make("Pickup representation")["story_example"]
	scene["scene_version"] = 9
	scene["interactions"].append({"capability":"interaction.collectible","version":1,"object_id":"access_key","name":"Access key","description":"A local key.","position":[2,1,0]})
	var first: Dictionary = Catalog.new().prepare_scene(scene,"First world")
	var second: Dictionary = Catalog.new().prepare_scene(scene,"Second world")
	if first.is_empty() or second.is_empty():
		if not first.is_empty():
			first["root"].free()
		if not second.is_empty():
			second["root"].free()
		return false
	var ok: bool = first["collectibles"].size() == 1 and second["collectibles"].size() == 1 and first["switches"].size() == 2
	if ok:
		var pickup = first["collectibles"]["access_key"]
		var other = second["collectibles"]["access_key"]
		ok = pickup != other and pickup.position == Vector3(2,1,0) and pickup.object_id == "access_key" and pickup.visible and not pickup.collected and pickup.get_parent() == first["root"]
		ok = pickup.get_child_count() == 2 and pickup.get_child(0) is MeshInstance3D and pickup.get_child(1) is Label3D and ok
		ok = pickup.get_child(1).text == "Access key" and ok
		pickup.set_collected(true)
		ok = pickup.collected and not pickup.visible and not other.collected and other.visible and ok
		pickup.set_collected(false)
		ok = not pickup.collected and pickup.visible and ok
	first["root"].free()
	second["root"].free()
	return ok

func collectible_lifecycle_test(directory: String) -> bool:
	var scene: Dictionary = Brief.new().make("Local item lifecycle")["story_example"]
	scene["scene_version"] = 9
	scene.erase("mission")
	scene["interactions"] = [{"capability":"interaction.collectible","version":1,"object_id":"access_key","name":"Access key","description":"A local station key.","position":[6,1,0]}]
	var parsed := Importer.new().parse_bytes(JSON.stringify(scene).to_utf8_buffer())
	if parsed.is_empty():
		return false
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	game.library.directory = directory.path_join("library")
	root.add_child(game)
	var global_before: Dictionary = game.inventory_items()
	var id: String = game.library.save_world("Local item lifecycle",parsed,game.profile.data)
	if id.is_empty() or not game.reopen_creation(id) or game.community_state == null:
		game.free()
		return false
	var path: String = game.community_state.path
	var ok: bool = game.community_inventory().is_empty() and game.community_pickups["access_key"].visible
	game.player.position = Vector3(-10,1,0)
	ok = not game.interact_community_collectible() and ok
	game.player.position = Vector3(6,1,0)
	game.community_state.path = directory.path_join("missing-parent/state.json")
	ok = game.interact_community_collectible() and game.community_inventory().is_empty() and game.community_pickups["access_key"].visible and ok
	game.community_state.path = path
	ok = game.interact_community_collectible() and game.community_inventory() == ["access_key"] and not game.community_pickups["access_key"].visible and ok
	ok = not game.interact_community_collectible() and not game.community_state.save_collection("access_key") and not game.community_state.save_collection("unknown") and game.inventory_items() == global_before and ok
	game.open_inventory()
	ok = game.inventory_panel.dialog_text.contains("World-local inventory") and game.inventory_panel.dialog_text.contains("A local station key.") and ok
	game.inventory_panel.hide()
	var before := FileAccess.get_file_as_string(path)
	ok = not before.is_empty() and ok
	ok = game.travel(Catalog.EARTH) and game.community_inventory().is_empty() and game.inventory_items() == global_before and ok
	ok = game.reopen_creation(id) and game.community_inventory() == ["access_key"] and not game.community_pickups["access_key"].visible and ok
	game.free()
	var restored = load("res://main.tscn").instantiate()
	restored.progress_directory = directory
	restored.library.directory = directory.path_join("library")
	root.add_child(restored)
	if not restored.reopen_creation(id):
		restored.free()
		return false
	ok = restored.community_inventory() == ["access_key"] and not restored.community_pickups["access_key"].visible and restored.inventory_items() == global_before and ok
	ok = restored.preview_scene(parsed) and restored.community_inventory().is_empty() and restored.community_pickups["access_key"].visible and ok
	restored.player.position = Vector3(6,1,0)
	ok = restored.interact_community_collectible() and restored.community_inventory() == ["access_key"] and restored.community_state == null and ok
	restored.open_inventory()
	ok = restored.inventory_panel.dialog_text.contains("temporary preview") and ok
	restored.inventory_panel.hide()
	ok = FileAccess.get_file_as_string(path) == before and restored.preview_scene(parsed) and restored.community_inventory().is_empty() and restored.community_pickups["access_key"].visible and ok
	restored.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join("library").path_join(id + ".json")))
	if not ok:
		printerr("Scene v9 collectible lifecycle regression failed")
	return ok
