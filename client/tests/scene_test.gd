extends SceneTree
const Loader = preload("res://world_loader.gd")

func _initialize() -> void:
	var loader = Loader.new()
	var scene := loader.read_scene("res://worlds/earth-zero/scene.json")
	if scene.is_empty():
		quit(1)
		return
	var parent := Node3D.new()
	if not loader.build(parent, scene) or parent.get_child_count() != scene["blocks"].size():
		parent.free()
		quit(1)
		return
	parent.free()
	var bad := scene.duplicate(true)
	bad["blocks"][0]["size"] = [-1, 1, 1]
	if loader.validate(bad):
		quit(1)
		return
	bad = scene.duplicate(true)
	bad["blocks"][0]["script"] = "bad.gd"
	if loader.validate(bad):
		quit(1)
		return
	print("Scene tests passed")
	quit(0)
