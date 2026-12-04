extends RefCounted
## Saved community worlds only. Keys are derived from validated immutable scene entries.
const Profile = preload("res://player_profile.gd")
const Library = preload("res://local_library.gd")
const Catalog = preload("res://world_catalog.gd")
var owner := ""
var world := ""
var revision := ""
var path := ""
var writable := false
var error_message := ""
var allowed: Dictionary = {}
var states: Dictionary = {}
var links: Dictionary = {}
var mission: Dictionary = {}
var mission_targets: Dictionary = {}
var mission_conditions: Dictionary = {}
var mission_decisions: Dictionary = {}
var mission_completed := false
const Choice = preload("res://community_choice.gd")
const Mission = preload("res://community_mission.gd")
var choice_definitions: Dictionary = {}
var decisions: Dictionary = {}
const Collectible = preload("res://community_collectible.gd")
var item_definitions: Dictionary = {}
var items: Array = []

func load_for(profile: Dictionary, world_id: String, scene_hash: String, entries: Array, directory: String, definition: Dictionary = {}) -> bool:
	owner = ""
	world = ""
	revision = ""
	path = ""
	writable = false
	error_message = ""
	allowed = {}
	states = {}
	links = {}
	mission = definition.duplicate(true)
	mission_targets = {}
	mission_conditions = {}
	mission_decisions = {}
	mission_completed = false
	choice_definitions = {}
	decisions = {}
	items = []
	item_definitions = {}
	var pattern := RegEx.new()
	pattern.compile("^[0-9a-f]{64}$")
	if not Profile.new().valid(profile) or not Library.new().uuid_ok(world_id) or Catalog.WORLDS.has(world_id) or world_id == Catalog.SANDBOX or pattern.search(scene_hash) == null:
		error_message = "Community state identity unavailable."
		return false
	owner = profile["player_id"]
	world = world_id
	revision = scene_hash
	var objects := {}
	for i in range(entries.size()):
		if entries[i]["capability"] == "interaction.collectible":
			var item: Dictionary = entries[i]
			if not Collectible.new().valid(item) or item_definitions.has(item["object_id"]) or item_definitions.size() >= Collectible.MAX_ITEMS:
				error_message = "Invalid community collectible."
				return false
			item_definitions[item["object_id"]] = item.duplicate(true)
		if entries[i].has("choice"):
			var definition_entry: Dictionary = entries[i]["choice"]
			if not Choice.new().valid(definition_entry) or choice_definitions.has(definition_entry["choice_id"]) or choice_definitions.size() >= 16:
				error_message = "Invalid community story choice."
				return false
			choice_definitions[definition_entry["choice_id"]] = definition_entry.duplicate(true)
		if entries[i]["capability"] in ["interaction.switch","interaction.door"]:
			if entries[i].has("object_id"):
				objects[entries[i]["object_id"]] = i
			allowed[key_for(i)] = entries[i]["initial_on"]
	for i in range(entries.size()):
		if entries[i].has("target_id"):
			if not objects.has(entries[i]["target_id"]):
				error_message = "Invalid community state link."
				return false
			links[key_for(i)] = key_for(objects[entries[i]["target_id"]])
	for objective in mission.get("objectives",[]):
		if objective.has("choice_id"):
			var id: String = objective["choice_id"]
			var options := Mission.new().accepted_options(objective)
			if not choice_definitions.has(id) or options.is_empty():
				error_message = "Invalid community mission decision."
				return false
			for option_id in options:
				if not option_id is String or Choice.new().resolve(choice_definitions[id],option_id).is_empty():
					error_message = "Invalid community mission option."
					return false
			mission_decisions[id] = options
			continue
		if not objects.has(objective["object_id"]):
			error_message = "Invalid community mission target."
			return false
		var key := key_for(objects[objective["object_id"]])
		mission_targets[key] = objective["required_on"]
		if objective.has("when"):
			mission_conditions[key] = objective["when"].duplicate(true)
	path = directory.path_join("community-state-" + owner + "-" + world + "-" + revision + ".json")
	if not FileAccess.file_exists(path):
		writable = true
		return true
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length() > 8192:
		error_message = "Community state unreadable; original preserved."
		return false
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK or not valid(parser.data):
		error_message = "Community state invalid; original preserved."
		return false
	states = parser.data["states"].duplicate()
	mission_completed = parser.data.get("mission_completed",false)
	decisions = parser.data.get("decisions",{}).duplicate()
	items = parser.data.get("items",[]).duplicate()
	writable = true
	return true

func key_for(index: int) -> String:
	return "switch." + str(index) # Retain existing revision-local save keys.

func valid(record: Variant) -> bool:
	if not record is Dictionary or record.get("version") != 1 or record.get("player_id") != owner or record.get("world_id") != world or record.get("scene_sha256") != revision or not record.get("states") is Dictionary:
		return false
	if record.size() != 5 + int(record.has("mission_completed")) + int(record.has("decisions")) + int(record.has("items")):
		return false
	if record.has("mission_completed") and (mission.is_empty() or not record["mission_completed"] is bool):
		return false
	if record.has("items") and (item_definitions.is_empty() or not Collectible.new().valid_inventory(record["items"],item_definitions)):
		return false
	if record.has("decisions"):
		if choice_definitions.is_empty() or not record["decisions"] is Dictionary or record["decisions"].size() > choice_definitions.size():
			return false
		for id in record["decisions"]:
			if not choice_definitions.has(id) or not record["decisions"][id] is String or Choice.new().resolve(choice_definitions[id],record["decisions"][id]).is_empty():
				return false
	for key in record["states"]:
		if not allowed.has(key) or not record["states"][key] is bool:
			return false
	var conditions := {}
	for source in links:
		var target: String = links[source]
		conditions[target] = conditions.get(target,true) and record["states"].get(source,allowed[source])
	for target in conditions:
		if conditions[target] != record["states"].get(target,allowed[target]):
			return false
	return true

func mission_conditions_met(values: Dictionary, selected: Dictionary = {}) -> bool:
	if mission_targets.is_empty() and mission_decisions.is_empty():
		return false
	for key in mission_targets:
		if mission_conditions.has(key) and not Mission.new().applicable({"when":mission_conditions[key]},selected):
			continue
		if values.get(key,allowed[key]) != mission_targets[key]:
			return false
	for id in mission_decisions:
		if not mission_decisions[id].has(selected.get(id,"")):
			return false
	return true

func current(index: int) -> bool:
	var key := key_for(index)
	return states.get(key,allowed.get(key,false))

func save_switch(index: int, active: bool) -> bool:
	return save_devices({index: active})

## Validate all changes before replacing the durable record once.
func save_devices(changes: Dictionary) -> bool:
	if not writable or changes.is_empty() or changes.size() > allowed.size():
		return false
	var next := states.duplicate()
	for index in changes:
		if not index is int or not changes[index] is bool:
			return false
		var key := key_for(index)
		if not allowed.has(key):
			return false
		next[key] = changes[index]
	return commit_state(next,decisions,items)

func save_decision(choice_id: String, option_id: String) -> bool:
	if not writable or not choice_definitions.has(choice_id) or decisions.has(choice_id) or Choice.new().resolve(choice_definitions[choice_id],option_id).is_empty():
		return false
	var next := decisions.duplicate()
	next[choice_id] = option_id
	return commit_state(states,next,items)

func save_collection(id: String) -> bool:
	if not writable:
		return false
	var result := Collectible.new().collect(items,item_definitions,id)
	if not result["ok"]:
		return false
	return commit_state(states,decisions,result["items"])

func commit_state(next: Dictionary, next_decisions: Dictionary, next_items: Array) -> bool:
	if not writable:
		return false
	var record := {"version":1,"player_id":owner,"world_id":world,"scene_sha256":revision,"states":next}
	if not choice_definitions.is_empty():
		record["decisions"] = next_decisions
	if not item_definitions.is_empty():
		record["items"] = next_items
	if not mission.is_empty():
		record["mission_completed"] = mission_completed or mission_conditions_met(states,decisions) or mission_conditions_met(next,next_decisions)
	if not valid(record):
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		error_message = "Community state write unavailable."
		return false
	file.store_string(JSON.stringify(record) + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Community state save failed."
		return false
	states = next.duplicate()
	decisions = next_decisions.duplicate()
	items = next_items.duplicate()
	mission_completed = record.get("mission_completed",false)
	error_message = ""
	return true
