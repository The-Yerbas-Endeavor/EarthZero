extends RefCounted
const Loader = preload("res://world_loader.gd")
const MAX_BYTES = 131072

func parse_bytes(bytes: PackedByteArray) -> Dictionary:
	if bytes.is_empty() or bytes.size() > MAX_BYTES:
		return {}
	var source := bytes.get_string_from_utf8()
	if source.to_utf8_buffer() != bytes:
		return {}
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return {}
	var scene: Variant = parser.data
	var loader = Loader.new()
	if not loader.validate(scene) or (scene["scene_version"] != 2 and scene["scene_version"] != 4 and scene["scene_version"] != 5 and scene["scene_version"] != 6 and scene["scene_version"] != 7 and scene["scene_version"] != 8 and scene["scene_version"] != 9):
		return {}
	# Require a clear spawn and a supporting surface no more than 4 m below.
	var spawn := loader.vec(scene["spawn"])
	var supported := false
	for block in scene["blocks"]:
		var center := loader.vec(block["position"])
		var half := loader.vec(block["size"]) * 0.5
		var top := center.y + half.y
		if absf(spawn.x-center.x) < half.x + 0.5 and absf(spawn.z-center.z) < half.z + 0.5:
			if spawn.y + 1.0 > center.y-half.y and spawn.y-1.0 < top:
				return {}
			if absf(spawn.x-center.x) + 0.5 <= half.x and absf(spawn.z-center.z) + 0.5 <= half.z and spawn.y-1.0 >= top and spawn.y-top <= 4.0:
				supported = true
	if not supported:
		return {}
	return scene

func read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	if file.get_length() > MAX_BYTES:
		file.close()
		return {}
	var bytes := file.get_buffer(MAX_BYTES + 1)
	file.close()
	return parse_bytes(bytes)
