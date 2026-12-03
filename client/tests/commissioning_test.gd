extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Mission = preload("res://frontier_recovery.gd")
const Commission = preload("res://frontier_commissioning.gd")
const Puzzle = preload("res://frontier_power.gd")
const Inventory = preload("res://player_inventory.gd")
const State = preload("res://world_state_store.gd")
const Loadout = preload("res://player_loadout.gd")
const Skills = preload("res://world_skills.gd")
const Diagnostics = preload("res://frontier_diagnostics.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var directory := "user://commission-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = directory
	root.add_child(game)
	var ok: bool = not game.interact_commissioning()
	var initial: Array = game.journal_entries()
	ok = game.skill_entries().is_empty() and not game.has_world_skill(Skills.OPERATOR) and ok
	ok = not game.loadout.select(Inventory.BADGE,Catalog.EARTH,game.equipment_owned()) and ok
	ok = game.effective_insignia().is_empty() and ok
	var awards: Array = game.achievement_entries()
	ok = awards.size() == 5 and not awards[2]["earned"] and not awards[4]["earned"] and ok
	game.open_achievements()
	ok = game.achievement_panel.dialog_text.contains("0/5 accomplishments") and ok
	game.achievement_panel.hide()
	game.resume_play()
	ok = initial.size() == 4 and initial[0]["status"] == "Available" and initial[2]["status"] == "Locked" and ok
	game.open_journal()
	ok = game.journal_panel.dialog_text.contains("Genesis Vault Discovery") and ok
	game.journal_panel.hide()
	game.resume_play()
	ok = game.travel(Catalog.FRONTIER) and ok
	ok = game.skill_entries().size() == 3 and not game.has_world_skill(Skills.OPERATOR) and ok
	game.player.position = Diagnostics.POSITION
	ok = game.interact_diagnostics() and game.message.text.contains("locked") and ok
	game.player.position = Commission.TERMINAL
	ok = game.interact_commissioning() and game.message.text.contains("Recovery") and not game.environmental_state.commissioned() and ok
	game.player.position = Mission.TERMINAL
	ok = game.interact_mission() and ok
	ok = game.journal_entries()[0]["status"] == "Active" and ok
	for id in Mission.SAMPLES:
		game.player.position = Mission.SAMPLES[id]
		ok = game.interact_mission() and ok
	game.player.position = Mission.TERMINAL
	ok = game.interact_mission() and game.recovery.completed and ok
	game.player.position = Commission.TERMINAL
	ok = game.interact_commissioning() and game.message.text.contains("power") and ok
	game.player.position = Puzzle.POSITIONS[2]
	ok = game.interact_power() and ok
	game.player.position = Puzzle.POSITIONS[0]
	ok = game.interact_power() and game.environmental_state.power_online() and ok
	ok = game.journal_entries()[0]["status"] == "Completed" and game.journal_entries()[1]["status"] == "Completed" and game.journal_entries()[2]["status"] == "Available" and ok
	ok = game.has_world_skill(Skills.RECOVERY) and game.has_world_skill(Skills.ENGINEERING) and not game.has_world_skill(Skills.OPERATOR) and ok
	var mission_path: String = game.progression.path
	var state_path: String = game.environmental_state.path
	game.free()
	var restarted = load("res://main.tscn").instantiate()
	restarted.progress_directory = directory
	root.add_child(restarted)
	ok = restarted.travel(Catalog.FRONTIER) and restarted.recovery.completed and restarted.environmental_state.power_online() and ok
	restarted.player.position = Commission.TERMINAL
	ok = restarted.interact_commissioning() and restarted.environmental_state.commissioned() and ok
	ok = restarted.inventory_items().get(Inventory.COMMISSION_BADGE,0) == 1 and restarted.inventory_items().get(Inventory.BADGE,0) == 1 and ok
	ok = restarted.interact_commissioning() and restarted.inventory_items().get(Inventory.COMMISSION_BADGE,0) == 1 and ok
	ok = restarted.loadout.select(Inventory.COMMISSION_BADGE,Catalog.FRONTIER,restarted.equipment_owned()) and ok
	ok = restarted.effective_insignia() == Inventory.COMMISSION_BADGE and ok
	ok = restarted.loadout.effective(Catalog.SANDBOX,restarted.equipment_owned()).is_empty() and ok
	ok = restarted.loadout.effective(Catalog.FRONTIER,{}).is_empty() and ok
	ok = not restarted.loadout.select(Inventory.CORE,Catalog.FRONTIER,restarted.equipment_owned()) and ok
	var loadout_path: String = restarted.loadout.path
	restarted.free()
	var restored = load("res://main.tscn").instantiate()
	restored.progress_directory = directory
	root.add_child(restored)
	ok = restored.inventory_items().get(Inventory.COMMISSION_BADGE,0) == 1 and ok
	ok = restored.journal_entries()[2]["status"] == "Completed" and ok
	var final_awards: Array = restored.achievement_entries()
	ok = final_awards[2]["earned"] and final_awards[3]["earned"] and final_awards[4]["earned"] and not final_awards[0]["earned"] and ok
	ok = final_awards[4]["id"] == "frontier.station_recommissioned" and final_awards[4]["issuer"] == "earthzero.genesis" and ok
	ok = not restored.environmental_state.valid({"version":1,"player_id":restored.profile.data["player_id"],"world_id":Catalog.FRONTIER,"states":{State.COMMISSIONED:true}}) and ok
	ok = restored.effective_insignia() == Inventory.COMMISSION_BADGE and ok
	ok = restored.skill_entries().is_empty() and not restored.has_world_skill(Skills.OPERATOR) and ok
	ok = restored.travel(Catalog.FRONTIER) and restored.has_world_skill(Skills.OPERATOR) and ok
	restored.player.position = Diagnostics.POSITION
	ok = restored.interact_diagnostics() and restored.message.text.contains("ONLINE") and ok
	restored.open_skills()
	ok = restored.skills_panel.dialog_text.contains("Station operator [Unlocked]") and ok
	restored.skills_panel.hide()
	restored.resume_play()
	ok = restored.travel(Catalog.EARTH) and not restored.has_world_skill(Skills.OPERATOR) and ok
	restored.open_equipment()
	ok = restored.equipment_choices.item_count == 3 and restored.equipment_status.text.contains("commissioning badge") and ok
	restored.equipment_panel.hide()
	restored.resume_play()
	ok = restored.loadout.select("",Catalog.EARTH,restored.equipment_owned()) and restored.effective_insignia().is_empty() and ok
	var reader = Loadout.new()
	ok = reader.load_for(restored.profile.data,directory) and reader.selected.is_empty() and ok
	ok = not reader.valid({"version":1,"player_id":restored.profile.data["player_id"],"slots":{"insignia":Inventory.CORE}}) and ok
	restored.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(loadout_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mission_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(state_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Commissioning prerequisites, restart, completion and reward passed")
	else:
		printerr("Commissioning regression failed")
	quit(0 if ok else 1)
