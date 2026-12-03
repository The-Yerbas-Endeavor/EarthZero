extends SceneTree
const Library = preload("res://local_library.gd")
const Brief = preload("res://creation_brief.gd")
const Profile = preload("res://player_profile.gd")

func _initialize() -> void:
	var library = Library.new()
	library.directory = "user://library-test-" + Crypto.new().generate_random_bytes(16).hex_encode()
	if not library.list_worlds().is_empty() or not library.read_world("aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa").is_empty():
		quit(1)
		return
	var scene: Dictionary = Brief.new().make("Garden")["example"]
	var profile = {"version":1,"player_id":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","display_name":"Tester"}
	var id: String = library.save_world("Garden", scene, profile)
	var reopened = Library.new()
	reopened.directory = library.directory
	var record: Dictionary = reopened.read_world(id)
	var ok: bool = not id.is_empty() and record.get("name") == "Garden" and record.get("importer_id") == profile["player_id"] and reopened.list_worlds().size() == 1 and reopened.read_world("../bad").is_empty()
	if not id.is_empty():
		var path: String = library.directory.path_join(id + ".json")
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if raw is Dictionary:
			raw["scene_json"] += " "
			var file := FileAccess.open(path, FileAccess.WRITE)
			file.store_string(JSON.stringify(raw))
			file.close()
			ok = ok and reopened.read_world(id).is_empty()
		else:
			ok = false
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(library.directory))
	if ok:
		print("Library persistence and integrity tests passed")
	quit(0 if ok else 1)
