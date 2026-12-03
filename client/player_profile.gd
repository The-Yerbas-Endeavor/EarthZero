extends RefCounted
## Local identity only. UUIDs are not authentication.
const DEFAULT_PATH = "user://player.json"
var data: Dictionary = {}
var error_message := ""

func load_or_create(path: String = DEFAULT_PATH) -> bool:
	data = {}
	error_message = ""
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null or file.get_length() > 16384:
			error_message = "Cannot read profile safely"
			return false
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if not valid(parsed):
			error_message = "Invalid profile; original preserved"
			return false
		data = parsed
		return true
	var bytes := Crypto.new().generate_random_bytes(16)
	if bytes.size() != 16:
		error_message = "Random identity generation failed"
		return false
	bytes[6] = (bytes[6] & 15) | 64
	bytes[8] = (bytes[8] & 63) | 128
	var hex := bytes.hex_encode()
	var id := "%s-%s-%s-%s-%s" % [hex.substr(0,8), hex.substr(8,4), hex.substr(12,4), hex.substr(16,4), hex.substr(20,12)]
	data = {"version": 1, "player_id": id, "display_name": "Inhabitant"}
	return save(path)

func valid(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	if value.get("version") != 1 or not value.get("player_id") is String or not value.get("display_name") is String:
		return false
	var pattern := RegEx.new()
	pattern.compile("^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$")
	var display: String = value["display_name"]
	return pattern.search(value["player_id"]) != null and not display.strip_edges().is_empty() and display.length() <= 40

func save(path: String = DEFAULT_PATH) -> bool:
	if not valid(data):
		error_message = "Invalid profile"
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		error_message = "Cannot open temporary profile"
		return false
	file.store_string(JSON.stringify(data, "\t") + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		error_message = "Cannot save profile"
		return false
	error_message = ""
	return true
