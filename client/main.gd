extends Node3D

const Controls = preload("res://controls.gd")
const Background = preload("res://world_background.gd")
const Inventory = preload("res://player_inventory.gd")
var inventory_panel: AcceptDialog
var journal_panel: AcceptDialog
var achievement_panel: AcceptDialog
var equipment_panel: AcceptDialog
var appearance_panel: AcceptDialog
var skills_panel: AcceptDialog
const Skills = preload("res://world_skills.gd")
var diagnostics = preload("res://frontier_diagnostics.gd").new()
var appearance_choices: OptionButton
var appearance_status: Label
const Appearance = preload("res://player_appearance.gd")
var appearance = Appearance.new()
var equipment_choices: OptionButton
var equipment_status: Label
var loadout = preload("res://player_loadout.gd").new()
const Loadout = preload("res://player_loadout.gd")
const Achievements = preload("res://player_achievements.gd")
const Journal = preload("res://mission_journal.gd")
var item_store = preload("res://inventory_store.gd").new()
var collectibles = preload("res://genesis_collectible.gd").new()
var vault = preload("res://genesis_vault.gd").new()
var collectible_root: Node3D
var shelter: Node3D
var power_puzzle: Node3D
var commissioning = preload("res://frontier_commissioning.gd").new()
const PowerPuzzle = preload("res://frontier_power.gd")
var environmental_state = preload("res://world_state_store.gd").new()
const Shelter = preload("res://frontier_shelter.gd")
var world_sun: DirectionalLight3D
var world_environment: WorldEnvironment
var gamepad_mode := false
var menu: AcceptDialog
var menu_first_button: Button
var gateway_panel: AcceptDialog
var player: CharacterBody3D
var avatar: Node3D
var pivot: Node3D
var arm: SpringArm3D
var pitch := -0.25
var spawn := Vector3(0,2,0)
var station_interactions: Array = []
var portal_jump_armed := false
var portal_cooldown := 0.0
var interactions: Array = []
var community_switches: Dictionary = {}
var community_pickups: Dictionary = {}
var preview_items: Array = []
const CommunityCollectible = preload("res://community_collectible.gd")
const CommunityState = preload("res://community_state_store.gd")
var community_state: RefCounted
const CommunityMission = preload("res://community_mission.gd")
var community_mission: Dictionary = {}
var npc_dialogue_offsets: Dictionary = {}
var npc_panel: AcceptDialog
var npc_panel_line: Label
var npc_choice_buttons: Array[Button] = []
var npc_next_button: Button
var preview_decisions: Dictionary = {}
const StoryChoice = preload("res://community_choice.gd")
var npc_panel_world := ""
var npc_panel_index := -1
var prompt: Label
var message: Label
var message_time := 0.0
const Registry = preload("res://capability_registry.gd")
var registry = Registry.new()
const Catalog = preload("res://world_catalog.gd")
var catalog = Catalog.new()
var world_root: Node3D
var world_id := ""
var world_title: Label
var mission_label: Label
var mission_markers: Node3D
var recovery = preload("res://frontier_recovery.gd").new()
var progression = preload("res://mission_progress.gd").new()
# Tests can inject an isolated directory before _ready.
var progress_directory := "user://"
var creation_panel: AcceptDialog
var library_panel: AcceptDialog
var asset_panel: AcceptDialog
var library = preload("res://local_library.gd").new()
var preview_data: Dictionary = {}
var local_world := false
const WorldPackage = preload("res://world_package.gd")
const Importer = preload("res://scene_importer.gd")
var profile = preload("res://player_profile.gd").new()

func _ready() -> void:
	Controls.setup()
	var sun := DirectionalLight3D.new()
	world_sun = sun
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)
	world_environment = WorldEnvironment.new()
	add_child(world_environment)
	if not travel(Catalog.EARTH):
		push_error("Founding scene invalid; refusing to load")
		get_tree().quit(1)
		return
	player = CharacterBody3D.new()
	add_child(player)
	player.position = spawn
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	player.add_child(shape)
	avatar = preload("res://genesis_avatar.gd").new()
	avatar.name = "GenesisAvatar"
	player.add_child(avatar)
	pivot = Node3D.new()
	player.add_child(pivot)
	pivot.position.y = 0.6
	arm = SpringArm3D.new()
	arm.spring_length = 5.0
	arm.rotation.x = pitch
	arm.add_excluded_object(player.get_rid())
	pivot.add_child(arm)
	var camera := Camera3D.new()
	arm.add_child(camera)
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var label := Label.new()
	label.text = "GENESIS | WASD move • Shift run • Space jump • Esc release mouse • E interact • F7 worlds • F8 assets • F9 inventory • F10 journal"
	if profile.load_or_create():
		label.text += "\n%s | EZ-ID: %s" % [profile.data["display_name"], profile.data["player_id"]]
		if not progression.configure(profile.data, progress_directory) or not progression.restore(recovery):
			label.text += "\n" + progression.error_message
		if not item_store.load_for(profile.data, progress_directory):
			label.text += "\n" + item_store.error_message
		if not environmental_state.load_for(profile.data, progress_directory):
			label.text += "\n" + environmental_state.error_message
		if not loadout.load_for(profile.data,progress_directory):
			label.text += "\n" + loadout.error_message
		if not appearance.load_for(profile.data,progress_directory):
			label.text += "\n" + appearance.error_message
	else:
		label.text += "\nProfile unavailable: " + profile.error_message
		push_error(profile.error_message)
	apply_appearance()
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(label)
	label.position = Vector2(16,16)
	prompt = Label.new()
	ui.add_child(prompt)
	prompt.position = Vector2(16,72)
	message = Label.new()
	ui.add_child(message)
	message.position = Vector2(16,102)
	world_title = Label.new()
	ui.add_child(world_title)
	world_title.position = Vector2(16,132)
	world_title.text = "World: " + catalog.WORLDS[world_id]["name"]
	mission_label = Label.new()
	ui.add_child(mission_label)
	mission_label.position = Vector2(16,162)
	refresh_mission()
	refresh_collectibles()
	creation_panel = preload("res://creation_panel.gd").new()
	ui.add_child(creation_panel)
	creation_panel.preview_requested.connect(preview_file)
	library_panel = preload("res://library_panel.gd").new()
	ui.add_child(library_panel)
	library_panel.save_requested.connect(save_creation)
	library_panel.open_requested.connect(open_creation)
	library_panel.package_import_requested.connect(import_package)
	library_panel.package_export_requested.connect(export_package)
	asset_panel = preload("res://asset_panel.gd").new()
	ui.add_child(asset_panel)
	asset_panel.profile = profile.data
	asset_panel.visibility_changed.connect(restore_controller_capture)
	npc_panel = AcceptDialog.new()
	npc_panel.title = "Conversation"
	npc_panel.ok_button_text = "Close"
	npc_panel.min_size = Vector2i(420,180)
	ui.add_child(npc_panel)
	npc_panel_line = Label.new()
	npc_panel_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	npc_panel_line.custom_minimum_size = Vector2(380,100)
	npc_panel.add_child(npc_panel_line)
	npc_next_button = npc_panel.add_button("Continue",true,"next")
	for i in range(4):
		var button := npc_panel.add_button("",false,"choice_" + str(i))
		button.hide()
		npc_choice_buttons.append(button)
	npc_panel.custom_action.connect(advance_npc_conversation)
	npc_panel.confirmed.connect(close_npc_conversation)
	npc_panel.canceled.connect(close_npc_conversation)
	inventory_panel = AcceptDialog.new()
	inventory_panel.title = "Player inventory"
	inventory_panel.ok_button_text = "Close"
	ui.add_child(inventory_panel)
	inventory_panel.confirmed.connect(resume_play)
	inventory_panel.canceled.connect(resume_play)
	inventory_panel.visibility_changed.connect(restore_controller_capture)
	journal_panel = AcceptDialog.new()
	journal_panel.title = "Mission journal"
	journal_panel.ok_button_text = "Close"
	ui.add_child(journal_panel)
	journal_panel.confirmed.connect(resume_play)
	journal_panel.canceled.connect(resume_play)
	journal_panel.visibility_changed.connect(restore_controller_capture)
	achievement_panel = AcceptDialog.new()
	achievement_panel.title = "Player achievements"
	achievement_panel.ok_button_text = "Close"
	ui.add_child(achievement_panel)
	achievement_panel.confirmed.connect(resume_play)
	achievement_panel.canceled.connect(resume_play)
	achievement_panel.visibility_changed.connect(restore_controller_capture)
	equipment_panel = AcceptDialog.new()
	equipment_panel.title = "Equipment — insignia"
	equipment_panel.ok_button_text = "Close"
	var equipment_layout := VBoxContainer.new()
	equipment_panel.add_child(equipment_layout)
	equipment_choices = OptionButton.new()
	equipment_layout.add_child(equipment_choices)
	equipment_status = Label.new()
	equipment_layout.add_child(equipment_status)
	var apply_equipment := Button.new()
	apply_equipment.text = "Apply selection"
	equipment_layout.add_child(apply_equipment)
	apply_equipment.pressed.connect(apply_loadout)
	ui.add_child(equipment_panel)
	equipment_panel.confirmed.connect(resume_play)
	equipment_panel.canceled.connect(resume_play)
	equipment_panel.visibility_changed.connect(restore_controller_capture)
	appearance_panel = AcceptDialog.new()
	appearance_panel.title = "Character appearance"
	appearance_panel.ok_button_text = "Close"
	var appearance_layout := VBoxContainer.new()
	appearance_panel.add_child(appearance_layout)
	appearance_choices = OptionButton.new()
	appearance_layout.add_child(appearance_choices)
	appearance_status = Label.new()
	appearance_layout.add_child(appearance_status)
	var apply_color := Button.new()
	apply_color.text = "Apply shirt palette"
	appearance_layout.add_child(apply_color)
	apply_color.pressed.connect(save_appearance)
	ui.add_child(appearance_panel)
	appearance_panel.confirmed.connect(resume_play)
	appearance_panel.canceled.connect(resume_play)
	appearance_panel.visibility_changed.connect(restore_controller_capture)
	skills_panel = AcceptDialog.new()
	skills_panel.title = "World qualifications"
	skills_panel.ok_button_text = "Close"
	ui.add_child(skills_panel)
	skills_panel.confirmed.connect(resume_play)
	skills_panel.canceled.connect(resume_play)
	skills_panel.visibility_changed.connect(restore_controller_capture)
	menu = AcceptDialog.new()
	menu.title = "Earth Zero — Menu"
	menu.ok_button_text = "Resume"
	var return_button := Button.new()
	return_button.text = "Return to Earth Zero"
	var menu_layout := VBoxContainer.new()
	menu.add_child(menu_layout)
	menu_layout.add_child(return_button)
	menu_first_button = return_button
	var assets_button := Button.new()
	assets_button.text = "Private asset library"
	menu_layout.add_child(assets_button)
	assets_button.pressed.connect(func(): menu.hide(); open_assets())
	var inventory_button := Button.new()
	inventory_button.text = "Player inventory"
	menu_layout.add_child(inventory_button)
	inventory_button.pressed.connect(func(): menu.hide(); open_inventory())
	var journal_button := Button.new()
	journal_button.text = "Mission journal"
	menu_layout.add_child(journal_button)
	journal_button.pressed.connect(func(): menu.hide(); open_journal())
	var achievement_button := Button.new()
	achievement_button.text = "Player achievements"
	menu_layout.add_child(achievement_button)
	achievement_button.pressed.connect(func(): menu.hide(); open_achievements())
	var equipment_button := Button.new()
	equipment_button.text = "Equipment"
	menu_layout.add_child(equipment_button)
	equipment_button.pressed.connect(func(): menu.hide(); open_equipment())
	var appearance_button := Button.new()
	appearance_button.text = "Character appearance"
	menu_layout.add_child(appearance_button)
	appearance_button.pressed.connect(func(): menu.hide(); open_appearance())
	var skills_button := Button.new()
	skills_button.text = "World qualifications"
	menu_layout.add_child(skills_button)
	skills_button.pressed.connect(func(): menu.hide(); open_skills())
	ui.add_child(menu)
	var menu_buttons: Array[Control] = []
	for child in menu_layout.get_children():
		if child is Button:
			menu_buttons.append(child)
	menu_buttons.append(menu.get_ok_button())
	for i in range(menu_buttons.size()):
		var current := menu_buttons[i]
		current.focus_neighbor_top = current.get_path_to(menu_buttons[posmod(i-1,menu_buttons.size())])
		current.focus_neighbor_bottom = current.get_path_to(menu_buttons[(i+1)%menu_buttons.size()])
	return_button.pressed.connect(return_home)
	menu.confirmed.connect(resume_play)
	menu.canceled.connect(resume_play)
	gateway_panel = preload("res://gateway_panel.gd").new()
	ui.add_child(gateway_panel)
	gateway_panel.destination_requested.connect(gateway_travel)
	gateway_panel.visibility_changed.connect(restore_controller_capture)
	library_panel.visibility_changed.connect(restore_controller_capture)
	creation_panel.visibility_changed.connect(restore_controller_capture)

func travel(id: String) -> bool:
	var next := catalog.prepare(id)
	if next.is_empty():
		return false
	return activate_world(id, next)

func activate_world(id: String, next: Dictionary) -> bool:
	if is_instance_valid(npc_panel) and npc_panel.visible:
		npc_panel.hide()
		close_npc_conversation()
	portal_jump_armed = false
	portal_cooldown = 0.8
	var old_root := world_root
	world_root = next["root"]
	add_child(world_root)
	if is_instance_valid(old_root):
		remove_child(old_root)
		old_root.queue_free()
	world_environment.environment = Background.environment_for(id)
	world_sun.light_energy = 0.35 if catalog.WORLDS.has(id) else 1.0
	world_sun.light_color = Color("fff0dc") if catalog.WORLDS.has(id) else Color.WHITE
	world_sun.rotation_degrees = Vector3(-4.75, -40.6, 0) if catalog.WORLDS.has(id) else Vector3(-55, -30, 0)
	world_id = id
	local_world = not catalog.WORLDS.has(id)
	preview_data = {}
	spawn = next["spawn"]
	interactions = next["interactions"]
	refresh_station()
	npc_dialogue_offsets.clear()
	preview_decisions.clear()
	preview_items.clear()
	community_pickups = next.get("collectibles",{})
	community_switches = next.get("switches",{})
	community_state = next.get("community_state")
	community_mission = next.get("mission",{})
	for item_id in community_pickups:
		community_pickups[item_id].set_collected(community_state != null and community_state.items.has(item_id))
	if community_state != null:
		for index in community_switches:
			community_switches[index].active = community_state.current(index)
			community_switches[index].refresh()
	mission_markers = Node3D.new()
	world_root.add_child(mission_markers)
	collectible_root = Node3D.new()
	world_root.add_child(collectible_root)
	refresh_collectibles()
	shelter = null
	power_puzzle = null
	if id == Catalog.FRONTIER:
		shelter = Shelter.new()
		world_root.add_child(shelter)
		shelter.build(environmental_state.door_open())
		power_puzzle = PowerPuzzle.new()
		world_root.add_child(power_puzzle)
		power_puzzle.build(environmental_state)
		commissioning.build(world_root)
		diagnostics.build(world_root)
	refresh_mission()
	if is_instance_valid(player):
		player.position = spawn
		player.velocity = Vector3.ZERO
		if is_instance_valid(avatar):
			avatar.reset_pose()
			apply_appearance()
	if is_instance_valid(world_title):
		world_title.text = "World: " + next["name"] + (" | F6 return" if local_world else "")
	return true

func refresh_mission() -> void:
	if is_instance_valid(mission_markers):
		for child in mission_markers.get_children():
			mission_markers.remove_child(child)
			child.queue_free()
		recovery.rebuild_markers(mission_markers, world_id)
	if is_instance_valid(mission_label):
		mission_label.text = recovery.objective(world_id) + "\n" + commissioning.objective(recovery,environmental_state)
		if not community_mission.is_empty():
			var progress := community_mission_progress()
			mission_label.text = "%s: %d/%d objectives%s" % [progress["name"],progress["completed"],progress["total"]," — Completed" if progress["ever_completed"] else (" — Conditions met" if progress["complete"] else "")]

func community_mission_progress() -> Dictionary:
	if community_mission.is_empty():
		return {}
	var states := {}
	for index in community_switches:
		if interactions[index].has("object_id"):
			states[interactions[index]["object_id"]] = community_switches[index].active
	var result := CommunityMission.new().progress(community_mission,states,community_state.decisions if community_state != null else preview_decisions)
	result["ever_completed"] = community_state != null and community_state.mission_completed
	return result

func interact_mission() -> bool:
	var before: Dictionary = progression.snapshot(recovery)
	var result: String = recovery.interact(world_id, player.position)
	if result.is_empty():
		return false
	refresh_mission()
	message.text = result
	if not before["completed"] and recovery.completed:
		message.text += "\nAwarded: Frontier Recovery badge."
	if before != progression.snapshot(recovery) and not progression.save(recovery):
		message.text += "\nProgress not saved; session only."
	message_time = 6.0
	return true

func preview_file(path: String) -> void:
	if preview_scene(Importer.new().read(path)):
		creation_panel.hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		message.text = "Private preview — press F6 to return to Earth Zero."
		message_time = 6.0
	else:
		creation_panel.status.text = "Rejected: invalid scene or unsafe spawn."

func preview_scene(scene: Dictionary) -> bool:
	# Recheck even callers that bypass the file picker.
	var validated := Importer.new().parse_bytes(JSON.stringify(scene).to_utf8_buffer())
	if validated.is_empty():
		return false
	var next := catalog.prepare_scene(validated, "Sandbox (private preview)")
	if next.is_empty():
		return false
	activate_world(Catalog.SANDBOX, next)
	preview_data = validated
	return true

func save_creation(title: String) -> void:
	if world_id != Catalog.SANDBOX or preview_data.is_empty():
		return
	var id: String = library.save_world(title, preview_data, profile.data)
	library_panel.refresh(library.list_worlds(), not preview_data.is_empty())
	library_panel.status.text = "Save failed." if id.is_empty() else "Saved privately: " + id

func open_creation(id: String) -> void:
	if reopen_creation(id):
		library_panel.hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		library_panel.status.text = "Cannot open: missing or invalid world."

func reopen_creation(id: String) -> bool:
	if catalog.WORLDS.has(id) or id == Catalog.SANDBOX:
		return false
	var record: Dictionary = library.read_world(id)
	if record.is_empty():
		return false
	var next := catalog.prepare_scene(record["scene"], record["name"])
	if next.is_empty():
		return false
	var has_choices := false
	for entry in next["interactions"]:
		if entry.has("choice"):
			has_choices = true
	if not next.get("switches",{}).is_empty() or has_choices or not next.get("collectibles",{}).is_empty():
		var state = CommunityState.new()
		state.load_for(profile.data,id,record["record"]["scene_sha256"],next["interactions"],progress_directory,next.get("mission",{}))
		next["community_state"] = state
	return activate_world(id, next)

func import_package(path: String) -> void:
	var package := WorldPackage.new().read(path)
	var id: String = "" if package.is_empty() else library.import_package(package)
	library_panel.refresh(library.list_worlds(), world_id == Catalog.SANDBOX and not preview_data.is_empty())
	refresh_station()
	library_panel.status.text = "Import rejected: invalid, duplicate ID or library unavailable." if id.is_empty() else "Imported privately: " + id

func export_package(id: String, path: String, license_id: String) -> void:
	var saved: Dictionary = library.read_world(id)
	if saved.is_empty():
		library_panel.status.text = "World unavailable."
		return
	var content := WorldPackage.new().encode(saved["record"], license_id)
	if content.is_empty() or not path.ends_with(".ezw"):
		library_panel.status.text = "Export rejected: preserve existing license and use .ezw."
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		library_panel.status.text = "Cannot write package."
		return
	file.store_string(content)
	file.flush()
	var result := file.get_error()
	file.close()
	library_panel.status.text = "Package exported." if result == OK else "Export failed."

func try_jump_portal(before: Vector3, after: Vector3) -> bool:
	if not portal_jump_armed or portal_cooldown > 0 or player.is_on_floor():
		return false
	var portals: Array = []
	if world_root.has_node("LandingPortal/Ring"): portals.append(world_root.get_node("LandingPortal/Ring"))
	if world_root.has_node("GenesisStation"): portals.append_array(world_root.get_node("GenesisStation").bay_portals)
	var capsule: CapsuleShape3D = player.get_child(0).shape
	for portal in portals:
		if portal.crossed(before,after,capsule.radius,capsule.height):
			var target: String = portal.destination
			portal_jump_armed = false
			portal_cooldown = 0.8
			if not select_destination(target):
				refresh_station()
				message.text = "Portal unavailable. Your current world is unchanged."
				message_time = 6.0
			return true
	return false

func refresh_station() -> void:
	station_interactions.clear()
	if world_id == Catalog.EARTH and is_instance_valid(world_root) and world_root.has_node("GenesisStation"):
		station_interactions = world_root.get_node("GenesisStation").bind_worlds(gateway_destinations())

func gateway_destinations() -> Array:
	var result: Array = []
	for id in [Catalog.EARTH, Catalog.FRONTIER]:
		if id != world_id:
			result.append({"world_id": id, "name": catalog.WORLDS[id]["name"], "source": "Founding world" if id == Catalog.EARTH else "Expedition world"})
	for record in library.list_worlds():
		var id: String = record["world_id"]
		if id != world_id and id != Catalog.SANDBOX and not catalog.WORLDS.has(id):
			result.append({"world_id": id, "name": record["name"], "source": "Private library"})
	return result

func open_gateway(preferred: String) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	gateway_panel.refresh(gateway_destinations(), preferred)
	gateway_panel.popup_centered()
	gateway_panel.choices.grab_focus()

func select_destination(id: String) -> bool:
	if id == world_id or id == Catalog.SANDBOX:
		return false
	if catalog.WORLDS.has(id):
		return travel(id)
	return reopen_creation(id)

func gateway_travel(id: String) -> void:
	if select_destination(id):
		gateway_panel.hide()
		resume_play()
		message.text = "Gateway travel complete."
		message_time = 6.0
	else:
		gateway_panel.status.text = "Destination unavailable. Your current world is unchanged."

func refresh_collectibles() -> void:
	if not is_instance_valid(collectible_root):
		return
	for child in collectible_root.get_children():
		collectible_root.remove_child(child)
		child.queue_free()
	collectibles.build(collectible_root,world_id,item_store)

func interact_collectible() -> bool:
	if collectibles.nearby(world_id,player.position,item_store).is_empty():
		return false
	if item_store.grant(Inventory.TOKEN):
		refresh_collectibles()
		message.text = "Collected: Genesis discovery token."
	else:
		message.text = "Collection failed; item not granted."
	message_time = 6.0
	return true

func interact_vault() -> bool:
	var result: String = vault.interact(world_id,player.position,item_store)
	if result.is_empty():
		return false
	refresh_collectibles()
	message.text = result
	message_time = 10.0
	return true

func interact_shelter() -> bool:
	if not is_instance_valid(shelter):
		return false
	var result: String = shelter.interact(world_id,player.position,environmental_state)
	if result.is_empty():
		return false
	message.text = result
	message_time = 6.0
	return true

func interact_power() -> bool:
	if not is_instance_valid(power_puzzle):
		return false
	var result: String = power_puzzle.interact(world_id,player.position,environmental_state)
	if result.is_empty():
		return false
	refresh_mission()
	message.text = result
	message_time = 6.0
	return true

func interact_commissioning() -> bool:
	var result: String = commissioning.interact(world_id,player.position,recovery,progression,environmental_state)
	if result.is_empty():
		return false
	refresh_mission()
	message.text = result
	message_time = 6.0
	return true

func inventory_items() -> Dictionary:
	var result: Dictionary = Inventory.from_mission(recovery)
	result.merge(item_store.items)
	if environmental_state.commissioned():
		result[Inventory.COMMISSION_BADGE] = 1
	return result

func journal_entries() -> Array:
	var records: Array = Journal.entries(recovery,environmental_state,item_store)
	var progress := community_mission_progress()
	if not progress.is_empty():
		var lines := PackedStringArray()
		for objective in progress["objectives"]:
			lines.append(("[x] " if objective["complete"] else "[ ] ") + objective["name"])
		records.append({"id":"community." + world_id + "." + progress["mission_id"],"name":progress["name"],"world":"Community world (local)","status":"Completed" if progress["ever_completed"] else ("Conditions met" if progress["complete"] else "Active"),"progress":"%d/%d objectives" % [progress["completed"],progress["total"]],"next":progress["description"] + "\n" + "\n".join(lines)})
	return records

func achievement_entries() -> Array:
	return Achievements.entries(recovery,progression,environmental_state,item_store)

func apply_appearance() -> void:
	if is_instance_valid(avatar):
		avatar.set_shirt_tint(Appearance.COLORS[appearance.effective(world_id)])

func open_appearance() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	appearance_choices.clear()
	for id in Appearance.COLORS:
		appearance_choices.add_item(id.capitalize())
		var index := appearance_choices.item_count - 1
		appearance_choices.set_item_metadata(index,id)
		if appearance.selected == id:
			appearance_choices.select(index)
	appearance_status.text = "Preferred: " + appearance.selected.capitalize()
	if not appearance.writable:
		appearance_status.text += "\nAppearance storage unavailable."
	elif not appearance.permits(world_id):
		appearance_status.text += "\nOriginal palette required in this world."
	appearance_panel.popup_centered()
	appearance_choices.grab_focus()

func save_appearance() -> void:
	var id: String = appearance_choices.get_item_metadata(appearance_choices.selected)
	if appearance.select(id,world_id):
		apply_appearance()
		appearance_status.text = "Saved: " + id.capitalize()
	else:
		appearance_status.text = "Selection not permitted or could not be saved."

func skill_entries() -> Array:
	return Skills.entries(world_id,recovery,progression,environmental_state)

func has_world_skill(id: String) -> bool:
	return Skills.has_skill(id,world_id,recovery,progression,environmental_state)

func open_skills() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	skills_panel.dialog_text = Skills.describe(world_id,skill_entries())
	if not progression.writable or not progression.error_message.is_empty() or not environmental_state.writable:
		skills_panel.dialog_text += "\n\nSome saved qualifications are unavailable or unsaved."
	skills_panel.popup_centered()
	skills_panel.get_ok_button().grab_focus()

func interact_diagnostics() -> bool:
	var result: String = diagnostics.interact(world_id,player.position,has_world_skill(Skills.OPERATOR),environmental_state)
	if result.is_empty():
		return false
	message.text = result
	message_time = 6.0
	return true

func equipment_owned() -> Dictionary:
	# Do not equip unsaved recovery rewards or rewards from invalid stores.
	var result := {}
	if progression.writable and progression.error_message.is_empty() and recovery.completed:
		result[Inventory.BADGE] = 1
	if environmental_state.writable and environmental_state.commissioned():
		result[Inventory.COMMISSION_BADGE] = 1
	return result

func effective_insignia() -> String:
	return loadout.effective(world_id,equipment_owned())

func open_equipment() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	equipment_choices.clear()
	equipment_choices.add_item("None")
	equipment_choices.set_item_metadata(0,"")
	var owned := equipment_owned()
	for id in Loadout.ALLOWED:
		if owned.has(id) and loadout.permits(world_id,id):
			equipment_choices.add_item(Inventory.ITEMS[id]["name"])
			var index := equipment_choices.item_count - 1
			equipment_choices.set_item_metadata(index,id)
			if loadout.selected == id:
				equipment_choices.select(index)
	refresh_equipment_status()
	equipment_panel.popup_centered()
	equipment_choices.grab_focus()

func refresh_equipment_status() -> void:
	var active := effective_insignia()
	equipment_status.text = "Active: " + ("None" if active.is_empty() else Inventory.ITEMS[active]["name"])
	if not loadout.writable:
		equipment_status.text += "\nLoadout unavailable; original preserved."
	elif active.is_empty() and not loadout.selected.is_empty():
		equipment_status.text += "\nPreferred insignia suspended by ownership or world rules."

func apply_loadout() -> void:
	var id: String = equipment_choices.get_item_metadata(equipment_choices.selected)
	if loadout.select(id,world_id,equipment_owned()):
		refresh_equipment_status()
	else:
		equipment_status.text = "Selection rejected or could not be saved."

func open_achievements() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	achievement_panel.dialog_text = Achievements.describe(achievement_entries())
	if not progression.writable or not progression.error_message.is_empty() or not environmental_state.writable or not item_store.writable:
		achievement_panel.dialog_text += "\n\nSome saved accomplishments are unavailable or unsaved."
	achievement_panel.popup_centered()
	achievement_panel.get_ok_button().grab_focus()

func open_journal() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	journal_panel.dialog_text = Journal.describe(journal_entries())
	if not progression.writable or not progression.error_message.is_empty() or not environmental_state.writable or not environmental_state.error_message.is_empty() or not item_store.writable or not item_store.error_message.is_empty():
		journal_panel.dialog_text += "\n\nSome progress storage is unavailable or unsaved."
	journal_panel.popup_centered()
	journal_panel.get_ok_button().grab_focus()

func open_inventory() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	inventory_panel.dialog_text = Inventory.describe(inventory_items())
	if not community_pickups.is_empty():
		inventory_panel.dialog_text += "\n\nWorld-local inventory" + (" (temporary preview)" if world_id == Catalog.SANDBOX else "")
		var owned := community_inventory()
		if owned.is_empty():
			inventory_panel.dialog_text += "\nNo local items collected."
		for entry in interactions:
			if entry["capability"] == "interaction.collectible" and owned.has(entry["object_id"]):
				inventory_panel.dialog_text += "\n" + entry["name"] + " — " + entry["description"]
		if community_state != null and not community_state.writable:
			inventory_panel.dialog_text += "\nLocal inventory storage unavailable."
	if not progression.writable or not progression.error_message.is_empty() or not item_store.writable or not item_store.error_message.is_empty():
		inventory_panel.dialog_text += "\n\nProgress storage unavailable or unsaved."
	inventory_panel.popup_centered()
	inventory_panel.get_ok_button().grab_focus()

func open_assets() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	asset_panel.refresh()
	asset_panel.popup_centered()
	asset_panel.items.grab_focus()

func restore_controller_capture() -> void:
	if gamepad_mode and not creation_panel.visible and not library_panel.visible and not menu.visible and not gateway_panel.visible and not asset_panel.visible and not inventory_panel.visible and not journal_panel.visible and not achievement_panel.visible and not equipment_panel.visible and not appearance_panel.visible and not skills_panel.visible and not npc_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func resume_play() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func return_home() -> void:
	if travel(Catalog.EARTH):
		menu.hide()
		resume_play()

func open_npc_conversation() -> bool:
	if not interact_community_npc():
		return false
	var target := nearest_community_interaction()
	npc_panel_world = world_id
	npc_panel_index = interactions.find(target)
	npc_panel.title = target["name"]
	npc_panel_line.text = message.text
	message.text = ""
	message_time = 0.0
	refresh_npc_choices(target)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	npc_panel.popup_centered()
	npc_panel.get_ok_button().grab_focus()
	return true

func advance_npc_conversation(action: StringName) -> void:
	if not npc_panel.visible:
		return
	var target := nearest_community_interaction()
	if npc_panel_world != world_id or target.is_empty() or interactions.find(target) != npc_panel_index:
		npc_panel.hide()
		close_npc_conversation()
		return
	if String(action).begins_with("choice_"):
		var index := String(action).trim_prefix("choice_").to_int()
		if index >= 0 and index < npc_choice_buttons.size() and npc_choice_buttons[index].visible and target.has("choice"):
			var options: Array = target["choice"]["options"]
			if index < options.size():
				choose_npc_option(target["choice"],options[index]["option_id"])
		return
	if action != &"next" or not interact_community_npc():
		return
	npc_panel_line.text = message.text
	message.text = ""
	message_time = 0.0
	refresh_npc_choices(target)

func story_decision(id: String) -> String:
	if community_state != null:
		return community_state.decisions.get(id,"")
	return preview_decisions.get(id,"")

func refresh_npc_choices(target: Dictionary) -> void:
	for button in npc_choice_buttons:
		button.hide()
	npc_next_button.show()
	if not target.has("choice"):
		return
	var definition: Dictionary = target["choice"]
	var selected := story_decision(definition["choice_id"])
	if not selected.is_empty():
		var option := StoryChoice.new().resolve(definition,selected)
		if not option.is_empty():
			npc_panel_line.text += "\n\nYour decision: " + option["label"] + "\n" + option["response"]
		return
	npc_panel_line.text += "\n\n" + definition["prompt"]
	npc_next_button.hide()
	for i in range(definition["options"].size()):
		npc_choice_buttons[i].text = definition["options"][i]["label"]
		npc_choice_buttons[i].show()

func choose_npc_option(definition: Dictionary, option_id: String) -> bool:
	var id: String = definition["choice_id"]
	var option := StoryChoice.new().resolve(definition,option_id)
	if option.is_empty() or not story_decision(id).is_empty():
		return false
	if community_state != null:
		if not community_state.save_decision(id,option_id):
			npc_panel_line.text = "Decision could not be saved. Please try again."
			return false
	elif world_id == Catalog.SANDBOX:
		preview_decisions[id] = option_id
	else:
		return false
	refresh_mission()
	npc_panel_line.text = option["response"]
	for button in npc_choice_buttons:
		button.hide()
	npc_next_button.show()
	npc_next_button.grab_focus()
	return true

func close_npc_conversation() -> void:
	npc_panel_world = ""
	npc_panel_index = -1
	resume_play()

func interact_community_npc() -> bool:
	var target := nearest_community_interaction()
	if target.is_empty() or target["capability"] != "interaction.npc":
		return false
	var index := interactions.find(target)
	var lines: Array = target["dialogue"]
	var branch := "default"
	if target.has("mission_dialogue"):
		var progress := community_mission_progress()
		if not progress.is_empty():
			if progress["ever_completed"] or progress["complete"]:
				branch = "completed"
			elif progress["completed"] > 0:
				branch = "active"
			if target["mission_dialogue"].has(branch):
				lines = target["mission_dialogue"][branch]
			else:
				branch = "default"
	# Explicit story decisions override the mission branch when a matching line exists.
	if target.has("decision_dialogue"):
		var definition: Dictionary = target["decision_dialogue"]
		var selected := story_decision(definition["choice_id"])
		if definition["options"].has(selected):
			lines = definition["options"][selected]
			branch = "decision:" + definition["choice_id"] + ":" + selected
	var key := str(index) + ":" + branch
	var offset: int = npc_dialogue_offsets.get(key,0)
	message.text = "%s (%d/%d)\n%s" % [target["name"],offset+1,lines.size(),lines[offset]]
	npc_dialogue_offsets[key] = (offset+1) % lines.size()
	message_time = 12.0
	return true

func community_inventory() -> Array:
	return community_state.items.duplicate() if community_state != null else preview_items.duplicate()

func nearest_community_interaction(include_station: bool = false) -> Dictionary:
	var candidates: Array = []
	var owned := community_inventory()
	for entry in interactions:
		if entry["capability"] == "interaction.collectible" and owned.has(entry["object_id"]):
			continue
		candidates.append(entry)
	if include_station:
		candidates.append_array(station_interactions)
	return registry.nearest(candidates,player.position)

func interact_community_collectible() -> bool:
	var target := nearest_community_interaction()
	if target.is_empty() or target["capability"] != "interaction.collectible":
		return false
	var id: String = target["object_id"]
	if not community_pickups.has(id):
		return false
	var saved := false
	if community_state != null:
		saved = community_state.save_collection(id)
	elif world_id == Catalog.SANDBOX:
		var definitions := CommunityCollectible.new().definitions(interactions)
		var result := CommunityCollectible.new().collect(preview_items,definitions,id)
		saved = result["ok"]
		if saved:
			preview_items = result["items"]
	if saved:
		community_pickups[id].set_collected(true)
		message.text = "Collected: " + target["name"] + " (world-local)"
	else:
		message.text = "Collection unavailable; item remains in world."
	message_time = 6.0
	return true

func interact_community_switch() -> bool:
	var target := nearest_community_interaction()
	if target.is_empty() or not target["capability"] in ["interaction.switch","interaction.door"]:
		return false
	var index := interactions.find(target)
	if not community_switches.has(index):
		return false
	var desired: bool = not community_switches[index].active
	var changes := {index: desired}
	# A linked door is controlled only by its switch, not directly.
	if target["capability"] == "interaction.door" and target.has("object_id"):
		for entry in interactions:
			if entry.get("target_id", "") == target["object_id"]:
				message.text = "Operate the linked switch."
				message_time = 6.0
				return true
	if target.has("target_id"):
		var linked_index := -1
		for i in range(interactions.size()):
			if interactions[i].get("object_id", "") == target["target_id"]:
				linked_index = i
				break
		if not community_switches.has(linked_index):
			return false
		var all_on: bool = desired
		for i in range(interactions.size()):
			if i != index and interactions[i].get("target_id", "") == target["target_id"]:
				if not community_switches.has(i):
					return false
				all_on = all_on and community_switches[i].active
		changes[linked_index] = all_on
	for i in changes:
		if interactions[i]["capability"] == "interaction.door" and community_switches[i].active != changes[i] and not community_switches[i].can_toggle(player.position):
			message.text = "Doorway occupied. Move clear before operating."
			message_time = 6.0
			return true
	if community_state != null and not community_state.save_devices(changes):
		message.text = "Switch state could not be saved. State unchanged."
		message_time = 6.0
		return true
	message.text = community_switches[index].toggle()
	for i in changes:
		if i != index:
			community_switches[i].active = changes[i]
			community_switches[i].refresh()
	if not community_mission.is_empty():
		refresh_mission()
	message_time = 6.0
	return true

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(player):
		return
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.25):
		gamepad_mode = true
	elif event is InputEventKey or event is InputEventMouseButton:
		gamepad_mode = false
	if creation_panel.visible or library_panel.visible or menu.visible or gateway_panel.visible or asset_panel.visible or inventory_panel.visible or journal_panel.visible or achievement_panel.visible or equipment_panel.visible or appearance_panel.visible or skills_panel.visible or npc_panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
		open_journal()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		open_inventory()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8:
		open_assets()
		return
	if event.is_action_pressed("ez_menu"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		menu.popup_centered()
		menu_first_button.grab_focus()
		return
	if event.is_action_pressed("ez_library"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		library_panel.refresh(library.list_worlds(), world_id == Catalog.SANDBOX and not preview_data.is_empty())
		library_panel.popup_centered()
		if gamepad_mode:
			library_panel.items.grab_focus()
	elif event.is_action_pressed("ez_return") and local_world:
		if travel(Catalog.EARTH):
			message.text = "Returned to Earth Zero."
			message_time = 6.0
	elif event.is_action_pressed("ez_interact") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if interact_mission() or interact_collectible() or interact_vault() or interact_shelter() or interact_power() or interact_commissioning() or interact_diagnostics():
			return
		var target := nearest_community_interaction(true)
		if not target.is_empty():
			if world_id == Catalog.EARTH and target["name"] == "Creation Laboratory" and target["capability"] == "interaction.message":
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				creation_panel.popup_centered()
				if gamepad_mode:
					creation_panel.get_ok_button().grab_focus()
			elif target["capability"] == "gateway.travel":
				open_gateway(target["destination"])
			elif target["capability"] == "interaction.npc":
				open_npc_conversation()
				return
			elif target["capability"] == "interaction.collectible":
				interact_community_collectible()
				return
			elif target["capability"] in ["interaction.switch","interaction.door"]:
				interact_community_switch()
			else:
				message.text = target["message"]
			message_time = 6.0
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and not creation_panel.visible and not library_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pivot.rotate_y(-event.relative.x * 0.003)
		pitch = clampf(pitch - event.relative.y * 0.003, -1.2, 0.6)
		arm.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	portal_cooldown = maxf(0.0,portal_cooldown-delta)
	if player.is_on_floor(): portal_jump_armed = false
	var before_motion := player.global_position
	var direction := Vector3.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not menu.visible and not gateway_panel.visible and not library_panel.visible and not creation_panel.visible and not asset_panel.visible and not inventory_panel.visible and not journal_panel.visible and not achievement_panel.visible and not equipment_panel.visible and not appearance_panel.visible and not skills_panel.visible and not npc_panel.visible:
		var movement := Input.get_vector("ez_left", "ez_right", "ez_forward", "ez_back")
		direction = pivot.basis * Vector3(movement.x, 0, movement.y)
		var look := Input.get_vector("ez_look_left", "ez_look_right", "ez_look_up", "ez_look_down")
		pivot.rotate_y(-look.x * 2.5 * delta)
		pitch = clampf(pitch - look.y * 2.0 * delta, -1.2, 0.6)
		arm.rotation.x = pitch
	var speed := 8.0 if Input.is_action_pressed("ez_sprint") else 4.0
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_action_just_pressed("ez_jump") and not menu.visible and not gateway_panel.visible and not library_panel.visible and not creation_panel.visible and not asset_panel.visible and not inventory_panel.visible and not journal_panel.visible and not achievement_panel.visible and not equipment_panel.visible and not appearance_panel.visible and not skills_panel.visible and not npc_panel.visible:
		player.velocity.y = 5.0
		portal_jump_armed = true
	player.move_and_slide()
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and try_jump_portal(before_motion,player.global_position): return
	avatar.animate_motion(delta, player.get_real_velocity(), player.is_on_floor())
	var target := nearest_community_interaction(true)
	var mission_target: Dictionary = recovery.nearby(world_id, player.position)
	var collectible_target: Dictionary = collectibles.nearby(world_id,player.position,item_store)
	if not mission_target.is_empty():
		target = mission_target
	elif not collectible_target.is_empty():
		target = collectible_target
	else:
		var vault_target: Dictionary = vault.nearby(world_id,player.position)
		if not vault_target.is_empty():
			target = vault_target
		elif is_instance_valid(shelter):
			var shelter_target: Dictionary = shelter.nearby(world_id,player.position)
			if not shelter_target.is_empty():
				target = shelter_target
			elif is_instance_valid(power_puzzle):
				var power_target: Dictionary = power_puzzle.nearby(world_id,player.position)
				if not power_target.is_empty():
					target = power_target
				else:
					var commission_target: Dictionary = commissioning.nearby(world_id,player.position)
					if not commission_target.is_empty():
						target = commission_target
					else:
						var diagnostics_target: Dictionary = diagnostics.nearby(world_id,player.position)
						if not diagnostics_target.is_empty():
							target = diagnostics_target
	prompt.text = "" if target.is_empty() else ("Press Square / X — " if gamepad_mode else "Press E — ") + target["name"]
	if target.get("capability","") == "gateway.travel" and world_root.has_node("LandingPortal/Ring"):
		prompt.text = "Jump through the ring to travel  |  E / Square / X: destination directory"
	message_time = maxf(0.0, message_time - delta)
	if message_time == 0.0:
		message.text = ""
	if player.position.y < -15:
		player.position = spawn
		player.velocity = Vector3.ZERO
