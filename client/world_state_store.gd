extends RefCounted
## Trusted local world-object state, isolated by player and world.
const Profile = preload("res://player_profile.gd")
const FRONTIER = "00000000-0000-4000-8000-000000000003"
const DOOR = "maintenance_shelter.door_open"
const MAX_BYTES = 4096
var path := ""
var owner := ""
var writable := false
var error_message := ""
var states: Dictionary = {}

func load_for(profile: Dictionary, directory: String = "user://") -> bool:
	path = ""
	owner = ""
	states = {}
	writable = false
	error_message = ""
	if not Profile.new().valid(profile):
		error_message = "World state identity unavailable."
		return false
	owner = profile["player_id"]
	path = directory.path_join("world-state-" + owner + "-" + FRONTIER + ".json")
	if not FileAccess.file_exists(path):
		writable = true
		return true
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		error_message = "Frontier state unreadable; original preserved."
		return false
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK or not valid(parser.data):
		error_message = "Frontier state invalid; original preserved."
		return false
	states = parser.data["states"].duplicate()
	writable = true
	return true

func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 4 or value.get("version") != 1 or value.get("player_id") != owner or value.get("world_id") != FRONTIER or not value.get("states") is Dictionary:
		return false
	for key in value["states"]:
		if key != DOOR or not value["states"][key] is bool:
			return false
	return true

func door_open() -> bool:
	return states.get(DOOR,false)

func save_door(opened: bool) -> bool:
	if not writable:
		return false
	var next := states.duplicate()
	next[DOOR] = opened
	var record := {"version":1,"player_id":owner,"world_id":FRONTIER,"states":next}
	if not valid(record):
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		error_message = "Cannot write Frontier state."
		return false
	file.store_string(JSON.stringify(record) + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Cannot save Frontier state."
		return false
	states = next
	error_message = ""
	return true
