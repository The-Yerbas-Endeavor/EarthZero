extends RefCounted
const Importer = preload("res://scene_importer.gd")
const Profile = preload("res://player_profile.gd")
const MAX_RECORD = 270000
const MAX_WORLDS = 128
var directory := "user://library"

func uuid_ok(value: Variant) -> bool:
	if not value is String:
		return false
	var re := RegEx.new()
	re.compile("^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$")
	return re.search(value) != null

func new_id() -> String:
	var bytes := Crypto.new().generate_random_bytes(16)
	if bytes.size() != 16:
		return ""
	bytes[6] = (bytes[6] & 15) | 64
	bytes[8] = (bytes[8] & 63) | 128
	var hex := bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0,8),hex.substr(8,4),hex.substr(12,4),hex.substr(16,4),hex.substr(20,12)]

func hash_scene(source: String) -> String:
	return source.sha256_text()

func save_world(title: String, scene: Dictionary, profile: Dictionary) -> String:
	title = title.strip_edges()
	if title.is_empty() or title.length() > 80 or not Profile.new().valid(profile):
		return ""
	var source := JSON.stringify(scene)
	if Importer.new().parse_bytes(source.to_utf8_buffer()).is_empty():
		return ""
	var folder := ProjectSettings.globalize_path(directory)
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return ""
	var entries := DirAccess.get_files_at(directory)
	if entries.size() >= MAX_WORLDS:
		return ""
	var id := new_id()
	if id.is_empty():
		return ""
	var path := directory.path_join(id + ".json")
	if FileAccess.file_exists(path):
		return ""
	var record := {"record_version": 1, "world_id": id, "name": title, "importer_id": profile["player_id"], "scene_sha256": hash_scene(source), "scene_json": source}
	var serialized := JSON.stringify(record)
	if serialized.to_utf8_buffer().size() > MAX_RECORD:
		return ""
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return ""
	file.store_string(serialized)
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		return ""
	return id

func read_world(id: String) -> Dictionary:
	if not uuid_ok(id):
		return {}
	var path := directory.path_join(id + ".json")
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(directory)):
		return {}
	var folder := DirAccess.open(directory)
	if folder == null or folder.is_link(id + ".json"):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var bytes := file.get_buffer(MAX_RECORD + 1)
	file.close()
	if bytes.size() > MAX_RECORD:
		return {}
	var raw: Variant = JSON.parse_string(bytes.get_string_from_utf8())
	if not raw is Dictionary or raw.size() != 6 or raw.get("record_version") != 1 or raw.get("world_id") != id or not uuid_ok(raw.get("importer_id")):
		return {}
	var title: Variant = raw.get("name")
	var source: Variant = raw.get("scene_json")
	if not title is String or title.strip_edges().is_empty() or title.length() > 80 or not source is String:
		return {}
	if raw.get("scene_sha256") != hash_scene(source):
		return {}
	var scene := Importer.new().parse_bytes(source.to_utf8_buffer())
	if scene.is_empty():
		return {}
	return {"world_id": id, "name": title, "importer_id": raw["importer_id"], "scene": scene}

func list_worlds() -> Array:
	var worlds: Array = []
	# A fresh installation has no library until the first save.
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(directory)):
		return worlds
	var files := DirAccess.get_files_at(directory)
	for filename in files:
		if worlds.size() >= MAX_WORLDS:
			break
		if filename.ends_with(".json"):
			var record := read_world(filename.get_basename())
			if not record.is_empty():
				record.erase("scene")
				worlds.append(record)
	return worlds
