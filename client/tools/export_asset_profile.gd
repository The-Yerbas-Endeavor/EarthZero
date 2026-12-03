extends SceneTree
const GLB = preload("res://static_glb.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].ends_with(".json") or FileAccess.file_exists(args[0]):
		printerr("Provide one new JSON output path")
		quit(1)
		return
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	if file == null:
		printerr("Cannot open profile output")
		quit(1)
		return
	file.store_string(JSON.stringify(GLB.new().compatibility_profile(), "\t") + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	if result != OK:
		printerr("Profile export failed")
	quit(0 if result == OK else 1)
