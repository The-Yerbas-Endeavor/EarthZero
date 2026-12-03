extends SceneTree
const Profile = preload("res://player_profile.gd")

func _initialize() -> void:
	var path := "user://profile-test-" + Crypto.new().generate_random_bytes(16).hex_encode() + ".json"
	var first = Profile.new()
	if not first.load_or_create(path):
		fail("creation failed", path)
		return
	var id: String = first.data["player_id"]
	first.data["display_name"] = "Genesis Tester"
	if not first.save(path):
		fail("save failed", path)
		return
	var restored = Profile.new()
	if not restored.load_or_create(path) or restored.data["player_id"] != id or restored.data["display_name"] != "Genesis Tester":
		fail("restore failed", path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		fail("test setup failed", path)
		return
	file.store_string("broken")
	file.close()
	if restored.load_or_create(path) or FileAccess.get_file_as_string(path) != "broken":
		fail("corrupt profile not preserved", path)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("EZ-ID profile tests passed")
	quit(0)

func fail(message: String, path: String) -> void:
	push_error(message)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(1)
