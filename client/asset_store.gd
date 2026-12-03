extends RefCounted
const GLB = preload("res://static_glb.gd")
const Identity = preload("res://local_library.gd")
const Profile = preload("res://player_profile.gd")
const MAX_ASSETS = 128
const MAX_RECORD = 4096
var directory := "user://assets"

func hash_ok(value: Variant) -> bool:
	if not value is String or value.length() != 64:
		return false
	for c in value:
		if not "0123456789abcdef".contains(c):
			return false
	return true

func folder_ok(path: String, create: bool = false) -> bool:
	var parent := DirAccess.open(path.get_base_dir())
	if parent == null or parent.is_link(path.get_file()):
		return false
	if create and not parent.dir_exists(path.get_file()):
		if parent.make_dir(path.get_file()) != OK:
			return false
	return parent.dir_exists(path.get_file())

func read_bounded(folder: String, name: String, limit: int) -> PackedByteArray:
	if not folder_ok(directory) or not folder_ok(folder):
		return PackedByteArray()
	var dir := DirAccess.open(folder)
	if dir == null or dir.is_link(name):
		return PackedByteArray()
	var file := FileAccess.open(folder.path_join(name), FileAccess.READ)
	if file == null:
		return PackedByteArray()
	var bytes := file.get_buffer(limit + 1)
	file.close()
	return bytes if bytes.size() <= limit else PackedByteArray()

# Local single-writer store. Never intentionally replace existing records or blobs.
func write_new(folder: String, name: String, bytes: PackedByteArray) -> bool:
	var dir := DirAccess.open(folder)
	if dir == null or dir.is_link(name) or dir.file_exists(name) or dir.dir_exists(name):
		return false
	var suffix := Crypto.new().generate_random_bytes(16).hex_encode()
	if suffix.length() != 32:
		return false
	var temp := name + "." + suffix + ".tmp"
	if dir.is_link(temp) or dir.file_exists(temp) or dir.dir_exists(temp):
		return false
	var file := FileAccess.open(folder.path_join(temp), FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK and not dir.file_exists(name) and not dir.is_link(name) and not dir.dir_exists(name):
		result = dir.rename(temp, name)
	else:
		result = ERR_ALREADY_EXISTS
	if result != OK:
		dir.remove(temp)
	return result == OK

func read_asset(id: String) -> Dictionary:
	if not Identity.new().uuid_ok(id):
		return {}
	var bytes := read_bounded(directory.path_join("records"), id + ".json", MAX_RECORD)
	if bytes.is_empty():
		return {}
	var source := bytes.get_string_from_utf8()
	if source.to_utf8_buffer() != bytes:
		return {}
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return {}
	var record: Variant = parser.data
	if not GLB.new().keys_are(record, ["record_version","asset_id","revision","name","importer_id","sha256","profile_id","profile_version"]):
		return {}
	if record["record_version"] != 1 or record["revision"] != 1 or record["asset_id"] != id or not Identity.new().uuid_ok(record["importer_id"]) or not hash_ok(record["sha256"]):
		return {}
	var title: Variant = record["name"]
	if not title is String or title.strip_edges().is_empty() or title.length() > 80 or record["profile_id"] != "ez.asset.glb.static" or record["profile_version"] != 1:
		return {}
	var payload := read_bounded(directory.path_join("blobs"), record["sha256"] + ".glb", GLB.MAX_BYTES)
	var validated: Dictionary = GLB.new().validate(payload)
	if validated.is_empty() or validated["sha256"] != record["sha256"]:
		return {}
	return {"record": record, "bytes": payload, "validated": validated}

func import_bytes(title: String, bytes: PackedByteArray, profile: Dictionary) -> String:
	title = title.strip_edges()
	if title.is_empty() or title.length() > 80 or not Profile.new().valid(profile):
		return ""
	var validated: Dictionary = GLB.new().validate(bytes)
	if validated.is_empty():
		return ""
	var records := directory.path_join("records")
	var blobs := directory.path_join("blobs")
	if not folder_ok(directory, true) or not folder_ok(records, true) or not folder_ok(blobs, true):
		return ""
	if DirAccess.get_files_at(records).size() >= MAX_ASSETS:
		return ""
	var hash_value: String = validated["sha256"]
	var name := hash_value + ".glb"
	var blob_dir := DirAccess.open(blobs)
	if blob_dir == null or blob_dir.is_link(name):
		return ""
	if blob_dir.file_exists(name):
		if read_bounded(blobs, name, GLB.MAX_BYTES) != bytes:
			return ""
	else:
		if DirAccess.get_files_at(blobs).size() >= MAX_ASSETS or not write_new(blobs, name, bytes):
			return ""
	var id: String = Identity.new().new_id()
	if not Identity.new().uuid_ok(id):
		return ""
	var record := {"record_version":1,"asset_id":id,"revision":1,"name":title,"importer_id":profile["player_id"],"sha256":hash_value,"profile_id":"ez.asset.glb.static","profile_version":1}
	var encoded := JSON.stringify(record).to_utf8_buffer()
	if encoded.size() > MAX_RECORD or not write_new(records, id + ".json", encoded):
		return ""
	return id

func import_file(title: String, path: String, profile: Dictionary) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var bytes := file.get_buffer(GLB.MAX_BYTES + 1)
	file.close()
	return import_bytes(title, bytes, profile)

# Metadata only; every listed asset has passed payload validation.
func list_assets() -> Array:
	var result: Array = []
	var records := directory.path_join("records")
	if not folder_ok(directory) or not folder_ok(records):
		return result
	var files := DirAccess.get_files_at(records)
	files.sort()
	var scanned := 0
	for filename in files:
		if scanned >= MAX_ASSETS:
			break
		scanned += 1
		if not filename.ends_with(".json"):
			continue
		var entry := read_asset(filename.get_basename())
		if not entry.is_empty():
			result.append(entry["record"])
	return result
