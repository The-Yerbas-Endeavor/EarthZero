extends RefCounted
## Experimental single-document EZWF envelope, not a ZIP archive.
const Library = preload("res://local_library.gd")
const MAX_PACKAGE = 300000
const LICENSES = ["CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"]

func encode(record: Dictionary, license_id: String) -> String:
	if not LICENSES.has(license_id) or (record.has("license") and record["license"] != license_id):
		return ""
	var lib = Library.new()
	var id: Variant = record.get("world_id")
	if not lib.uuid_ok(id) or lib.decode_record(JSON.stringify(record).to_utf8_buffer(), id).is_empty():
		return ""
	return JSON.stringify({"package_version": 1, "world_revision": 1, "license": license_id, "record": record})

func decode(bytes: PackedByteArray) -> Dictionary:
	if bytes.is_empty() or bytes.size() > MAX_PACKAGE:
		return {}
	var text := bytes.get_string_from_utf8()
	if text.to_utf8_buffer() != bytes:
		return {}
	var parser := JSON.new()
	if parser.parse(text) != OK:
		return {}
	var raw: Variant = parser.data
	if not raw is Dictionary or raw.size() != 4 or raw.get("package_version") != 1 or raw.get("world_revision") != 1 or not LICENSES.has(raw.get("license")):
		return {}
	var record: Variant = raw.get("record")
	if not record is Dictionary:
		return {}
	if record.has("license") and record["license"] != raw["license"]:
		return {}
	var lib = Library.new()
	var id: Variant = record.get("world_id")
	if not lib.uuid_ok(id) or lib.decode_record(JSON.stringify(record).to_utf8_buffer(), id).is_empty():
		return {}
	return raw

func read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var bytes := file.get_buffer(MAX_PACKAGE + 1)
	file.close()
	return decode(bytes)
