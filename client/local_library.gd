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
	return id if write_record(record) else ""

func write_record(record: Dictionary) -> bool:
	var id: String = record["world_id"]
	var path := directory.path_join(id + ".json")
	var serialized := JSON.stringify(record)
	if serialized.to_utf8_buffer().size() > MAX_RECORD or FileAccess.file_exists(path):
		return false
	var temp := path + "." + Crypto.new().generate_random_bytes(16).hex_encode() + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(serialized)
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path))
	if result != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		return false
	return true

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
	return decode_record(bytes, id)

func decode_record(bytes: PackedByteArray, id: String) -> Dictionary:
	if bytes.size() > MAX_RECORD or not uuid_ok(id):
		return {}
	var source_text := bytes.get_string_from_utf8()
	if source_text.to_utf8_buffer() != bytes:
		return {}
	var raw: Variant = JSON.parse_string(source_text)
	if not raw is Dictionary or (raw.size() != 6 and raw.size() != 7) or raw.get("record_version") != 1 or raw.get("world_id") != id or not uuid_ok(raw.get("importer_id")):
		return {}
	if raw.size() == 7 and not ["CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"].has(raw.get("license")):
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
	return {"world_id": id, "name": title, "importer_id": raw["importer_id"], "scene": scene, "record": raw}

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
				record.erase("record")
				worlds.append(record)
	return worlds

func import_package(package: Dictionary) -> String:
	var record: Variant = package.get("record")
	if not record is Dictionary:
		return ""
	var id: Variant = record.get("world_id")
	if not uuid_ok(id):
		return ""
	var license_id: Variant = package.get("license")
	if not ["CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"].has(license_id):
		return ""
	record = record.duplicate(true)
	if record.has("license") and record["license"] != license_id:
		return ""
	record["license"] = license_id
	if decode_record(JSON.stringify(record).to_utf8_buffer(), id).is_empty():
		return ""
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK:
		return ""
	if DirAccess.get_files_at(directory).size() >= MAX_WORLDS:
		return ""
	return id if write_record(record) else ""
