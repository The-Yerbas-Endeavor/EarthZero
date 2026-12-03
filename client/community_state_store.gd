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
var mission_completed := false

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
	mission_completed = false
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
		if not objects.has(objective["object_id"]):
			error_message = "Invalid community mission target."
			return false
		mission_targets[key_for(objects[objective["object_id"]])] = objective["required_on"]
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
	writable = true
	return true

func key_for(index: int) -> String:
	return "switch." + str(index) # Retain existing revision-local save keys.

func valid(record: Variant) -> bool:
	if not record is Dictionary or (record.size() != 5 and record.size() != 6) or record.get("version") != 1 or record.get("player_id") != owner or record.get("world_id") != world or record.get("scene_sha256") != revision or not record.get("states") is Dictionary:
		return false
	if record.size() == 6 and (mission.is_empty() or not record.get("mission_completed") is bool):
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

func mission_conditions_met(values: Dictionary) -> bool:
	if mission_targets.is_empty():
		return false
	for key in mission_targets:
		if values.get(key,allowed[key]) != mission_targets[key]:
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
	var record := {"version":1,"player_id":owner,"world_id":world,"scene_sha256":revision,"states":next}
	if not mission.is_empty():
		record["mission_completed"] = mission_completed or mission_conditions_met(states) or mission_conditions_met(next)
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
	states = next
	mission_completed = record.get("mission_completed",false)
	error_message = ""
	return true
