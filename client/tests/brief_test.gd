extends SceneTree
const Brief = preload("res://creation_brief.gd")
const Loader = preload("res://world_loader.gd")
func _initialize() -> void:
	var exporter = Brief.new()
	var brief := exporter.make("A garden")
	if brief.is_empty() or not Loader.new().validate(brief["example"]) or not exporter.make(" ").is_empty() or not exporter.make("x".repeat(1001)).is_empty():
		quit(1)
		return
	var path := "user://brief-test-" + Crypto.new().generate_random_bytes(16).hex_encode() + ".json"
	if not exporter.export_brief("A garden", path):
		quit(1)
		return
	var restored: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not restored is Dictionary or restored.get("objective") != "A garden" or restored.has("player_id"):
		quit(1)
		return
	print("Creation brief tests passed")
	quit(0)
