extends RefCounted
## Local, versioned mission state, separate from permanent identity.
const Mission = preload("res://frontier_recovery.gd")
const Profile = preload("res://player_profile.gd")
const MAX_BYTES = 4096
var path := ""
var owner := ""
var writable := false
var error_message := ""

func configure(profile: Dictionary, directory: String = "user://") -> bool:
	writable = false
	path = ""
	owner = ""
	error_message = ""
	if not Profile.new().valid(profile):
		error_message = "Mission progress unavailable: invalid identity."
		return false
	owner = profile["player_id"]
	path = directory.path_join("frontier-progress-" + owner + ".json")
	return true

func snapshot(mission: RefCounted) -> Dictionary:
	var ids: Array = []
	for id in Mission.SAMPLES:
		if mission.collected.has(id):
			ids.append(id)
	return {"version":1,"player_id":owner,"started":mission.started,"completed":mission.completed,"collected":ids}

func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 5 or value.get("version") != 1 or value.get("player_id") != owner:
		return false
	if not value.get("started") is bool or not value.get("completed") is bool or not value.get("collected") is Array:
		return false
	var ids: Array = value["collected"]
	if ids.size() > Mission.SAMPLES.size():
		return false
	var seen: Array = []
	for id in ids:
		if not id is String or not Mission.SAMPLES.has(id) or seen.has(id):
			return false
		seen.append(id)
	if not value["started"] and (value["completed"] or not ids.is_empty()):
		return false
	return not value["completed"] or ids.size() == Mission.SAMPLES.size()

func restore(mission: RefCounted) -> bool:
	writable = false
	error_message = ""
	if path.is_empty():
		return false
	if not FileAccess.file_exists(path):
		writable = true
		return true
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		error_message = "Mission save unreadable; original preserved."
		return false
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK or not valid(parser.data):
		error_message = "Mission save invalid; original preserved."
		return false
	var state: Dictionary = parser.data
	mission.started = state["started"]
	mission.completed = state["completed"]
	mission.collected.clear()
	for id in state["collected"]:
		mission.collected[id] = true
	writable = true
	return true

func save(mission: RefCounted) -> bool:
	if not writable:
		return false
	var state := snapshot(mission)
	if not valid(state):
		error_message = "Invalid mission state."
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		error_message = "Cannot write mission save."
		return false
	file.store_string(JSON.stringify(state) + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Cannot save mission progress."
		return false
	error_message = ""
	return true
