extends SceneTree
const Library = preload("res://local_library.gd")
const Package = preload("res://world_package.gd")
const Brief = preload("res://creation_brief.gd")

func _initialize() -> void:
	var lib = Library.new()
	lib.directory = "user://package-test-" + Crypto.new().generate_random_bytes(16).hex_encode()
	var scene: Dictionary = Brief.new().make("Garden")["example"]
	var profile = {"version":1,"player_id":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","display_name":"Tester"}
	var id: String = lib.save_world("Garden", scene, profile)
	var original: Dictionary = lib.read_world(id)
	if original.is_empty():
		quit(1)
		return
	var codec = Package.new()
	var encoded: String = codec.encode(original["record"], "CC-BY-4.0")
	var decoded: Dictionary = codec.decode(encoded.to_utf8_buffer())
	var other = Library.new()
	other.directory = lib.directory + "-recipient"
	var imported: String = other.import_package(decoded)
	var restored: Dictionary = other.read_world(imported)
	var ok: bool = imported == id and not restored.is_empty() and restored.get("importer_id") == profile["player_id"] and restored.get("scene") == original["scene"] and other.import_package(decoded).is_empty()
	if not restored.is_empty():
		ok = ok and codec.encode(restored["record"], "CC0-1.0").is_empty()
	var bad := decoded.duplicate(true)
	if not bad.is_empty():
		bad["record"]["scene_sha256"] = "bad"
		ok = ok and codec.decode(JSON.stringify(bad).to_utf8_buffer()).is_empty()
	for directory in [lib.directory, other.directory]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join(id + ".json")))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok:
		print("Portable package round trip and conflict tests passed")
	quit(0 if ok else 1)
