extends RefCounted
## Local preferred insignia; effective equipment depends on ownership and world policy.
const Profile = preload("res://player_profile.gd")
const Inventory = preload("res://player_inventory.gd")
const EARTH = "00000000-0000-4000-8000-000000000001"
const FRONTIER = "00000000-0000-4000-8000-000000000003"
const SLOT = "insignia"
const ALLOWED = [Inventory.BADGE,Inventory.COMMISSION_BADGE]
var path := ""
var owner := ""
var writable := false
var error_message := ""
var selected := ""

func load_for(profile: Dictionary, directory: String = "user://") -> bool:
	path = ""
	owner = ""
	selected = ""
	writable = false
	error_message = ""
	if not Profile.new().valid(profile):
		error_message = "Loadout identity unavailable."
		return false
	owner = profile["player_id"]
	path = directory.path_join("loadout-" + owner + ".json")
	if not FileAccess.file_exists(path):
		writable = true
		return true
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length() > 4096:
		error_message = "Loadout unreadable; original preserved."
		return false
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK or not valid(parser.data):
		error_message = "Loadout invalid; original preserved."
		return false
	selected = parser.data["slots"].get(SLOT,"")
	writable = true
	return true

func valid(record: Variant) -> bool:
	if not record is Dictionary or record.size() != 3 or record.get("version") != 1 or record.get("player_id") != owner or not record.get("slots") is Dictionary:
		return false
	for key in record["slots"]:
		if key != SLOT or not record["slots"][key] is String or not ALLOWED.has(record["slots"][key]):
			return false
	return true

func permits(world_id: String, id: String) -> bool:
	# No implicit permission for imported or unknown worlds.
	return (world_id == EARTH or world_id == FRONTIER) and ALLOWED.has(id)

func effective(world_id: String, owned: Dictionary) -> String:
	if not writable or not permits(world_id,selected) or owned.get(selected,0) != 1:
		return ""
	return selected

func select(id: String, world_id: String, owned: Dictionary) -> bool:
	if not writable:
		return false
	if id != "" and (not permits(world_id,id) or owned.get(id,0) != 1):
		return false
	if id == selected:
		return true
	var slots: Dictionary = {} if id.is_empty() else {SLOT:id}
	var record := {"version":1,"player_id":owner,"slots":slots}
	if not valid(record):
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		error_message = "Cannot write loadout."
		return false
	file.store_string(JSON.stringify(record) + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Cannot save loadout."
		return false
	selected = id
	error_message = ""
	return true
