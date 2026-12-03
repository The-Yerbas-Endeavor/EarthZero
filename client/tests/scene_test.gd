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
	bad = scene.duplicate(true)
	bad["interactions"][0]["capability"] = "execute.script"
	if loader.validate(bad):
		quit(1)
		return
	bad = scene.duplicate(true)
	bad["interactions"][0]["version"] = 99
	if loader.validate(bad):
		quit(1)
		return
	var registry = preload("res://capability_registry.gd").new()
	if registry.nearest(scene["interactions"], Vector3(0,1,-20)).get("name") != "Travel to Frontier":
		quit(1)
		return
	if not registry.nearest(scene["interactions"], Vector3(90,90,90)).is_empty():
		quit(1)
		return
	bad = scene.duplicate(true)
	bad.erase("interactions")
	bad["scene_version"] = 1
	if not loader.validate(bad):
		quit(1)
		return
	bad = scene.duplicate(true)
	bad["scene_version"] = 2
	if loader.validate(bad):
		quit(1)
		return
	print("Scene and capability tests passed")
	quit(0)
