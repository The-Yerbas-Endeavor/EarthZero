extends RefCounted
## Independent inventory. Mission rewards remain derived from the mission save.
const Catalog = preload("res://player_inventory.gd")
const Profile = preload("res://player_profile.gd")
const MAX_BYTES = 8192
const INDEPENDENT = {Catalog.TOKEN: 1, Catalog.VAULT_PASS: 1}
var items: Dictionary = {}
var owner := ""
var path := ""
var writable := false
var error_message := ""

func load_for(profile: Dictionary, directory: String = "user://") -> bool:
	items = {}
	owner = ""
	path = ""
	writable = false
	error_message = ""
	if not Profile.new().valid(profile):
		error_message = "Inventory identity unavailable."
		return false
	owner = profile["player_id"]
	path = directory.path_join("inventory-" + owner + ".json")
	if not FileAccess.file_exists(path):
		writable = true
		return true
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		error_message = "Inventory unreadable; original preserved."
		return false
	var parser := JSON.new()
	var result := parser.parse(file.get_as_text())
	file.close()
	if result != OK or not valid(parser.data):
		error_message = "Inventory invalid; original preserved."
		return false
	for id in parser.data["items"]:
		items[id] = int(parser.data["items"][id])
	writable = true
	return true

func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 3 or value.get("version") != 1 or value.get("player_id") != owner or not value.get("items") is Dictionary:
		return false
	for id in value["items"]:
		if not INDEPENDENT.has(id):
			return false
		var count: Variant = value["items"][id]
		if not (count is int or count is float) or not is_finite(float(count)) or floor(float(count)) != float(count) or count < 1 or count > INDEPENDENT[id]:
			return false
	return not (value["items"].has(Catalog.TOKEN) and value["items"].has(Catalog.VAULT_PASS))

func grant(id: String, count: int = 1) -> bool:
	if not writable or id != Catalog.TOKEN or items.has(Catalog.VAULT_PASS) or count < 1 or count > INDEPENDENT[id] - int(items.get(id,0)):
		return false
	var next := items.duplicate()
	next[id] = int(next.get(id,0)) + count
	return commit_items(next)

func redeem_vault_token() -> bool:
	if not writable or items.get(Catalog.TOKEN,0) != 1 or items.has(Catalog.VAULT_PASS):
		return false
	var next := items.duplicate()
	next.erase(Catalog.TOKEN)
	next[Catalog.VAULT_PASS] = 1
	return commit_items(next)

func commit_items(next: Dictionary) -> bool:
	if not writable:
		return false
	var record := {"version":1,"player_id":owner,"items":next}
	if not valid(record):
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		error_message = "Inventory save unavailable."
		return false
	file.store_string(JSON.stringify(record) + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Inventory save failed."
		return false
	items = next
	error_message = ""
	return true
