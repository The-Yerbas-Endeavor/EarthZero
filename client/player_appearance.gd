extends RefCounted
## Bounded shirt color preference, no asset replacement or arbitrary shader inputs.
const Profile = preload("res://player_profile.gd")
const EARTH = "00000000-0000-4000-8000-000000000001"
const FRONTIER = "00000000-0000-4000-8000-000000000003"
const COLORS = {"original":Color.WHITE,"slate":Color(0.62,0.72,0.83),"forest":Color(0.48,0.70,0.54),"sand":Color(0.85,0.72,0.52)}
var selected := "original"
var owner := ""
var path := ""
var writable := false
var error_message := ""

func load_for(profile: Dictionary, directory: String = "user://") -> bool:
	selected = "original"
	owner = ""
	path = ""
	writable = false
	error_message = ""
	if not Profile.new().valid(profile):
		error_message = "Appearance identity unavailable."
		return false
	owner = profile["player_id"]
	path = directory.path_join("appearance-" + owner + ".json")
	if not FileAccess.file_exists(path):
		writable = true
		return true
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length() > 4096:
		error_message = "Appearance unreadable; original preserved."
		return false
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK or not valid(parser.data):
		error_message = "Appearance invalid; original preserved."
		return false
	selected = parser.data["shirt"]
	writable = true
	return true

func valid(value: Variant) -> bool:
	return value is Dictionary and value.size() == 3 and value.get("version") == 1 and value.get("player_id") == owner and value.get("shirt") is String and COLORS.has(value["shirt"])

func permits(world_id: String) -> bool:
	return world_id == EARTH or world_id == FRONTIER

func effective(world_id: String) -> String:
	return selected if writable and permits(world_id) else "original"

func select(id: String, world_id: String) -> bool:
	if not writable or not permits(world_id) or not COLORS.has(id):
		return false
	if id == selected:
		return true
	var record := {"version":1,"player_id":owner,"shirt":id}
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		error_message = "Cannot write appearance."
		return false
	file.store_string(JSON.stringify(record) + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Cannot save appearance."
		return false
	selected = id
	error_message = ""
	return true
