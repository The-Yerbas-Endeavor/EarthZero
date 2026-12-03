extends SceneTree
const GLB = preload("res://static_glb.gd")

# JSON numbers may deserialize as floats, even when the source was an int.
# Compare semantic values recursively without accepting strings or booleans as numbers.
func same_value(expected: Variant, actual: Variant, location: String) -> bool:
	if expected is int or expected is float:
		if (actual is int or actual is float) and float(expected) == float(actual):
			return true
	elif expected is Dictionary:
		if actual is Dictionary and expected.size() == actual.size():
			for key in expected:
				if not actual.has(key):
					printerr("Missing profile field: ", location, ".", key)
					return false
				if not same_value(expected[key], actual[key], location + "." + str(key)):
					return false
			return true
	elif expected is Array:
		if actual is Array and expected.size() == actual.size():
			for i in range(expected.size()):
				if not same_value(expected[i], actual[i], location + "[" + str(i) + "]"):
					return false
			return true
	elif typeof(expected) == typeof(actual) and expected == actual:
		return true
	printerr("Mismatch at ", location, ": expected ", expected, "; actual ", actual)
	return false

func _initialize() -> void:
	var profile: Dictionary = GLB.new().compatibility_profile()
	var limits: Dictionary = profile.get("limits", {})
	var geometry: Dictionary = profile.get("geometry", {})
	var materials: Dictionary = profile.get("materials", {})
	var checks: Array = [
		["profile_id", "ez.asset.glb.static", profile.get("profile_id")],
		["profile_version", 1, profile.get("profile_version")],
		["format_version", 2, profile.get("format_version")],
		["limits.file_bytes", GLB.MAX_BYTES, limits.get("file_bytes")],
		["limits.source_vertices", GLB.MAX_VERTICES, limits.get("source_vertices")],
		["limits.expanded_vertices", GLB.MAX_INDICES, limits.get("expanded_vertices")],
		["limits.triangles", 10000, limits.get("triangles")],
		["geometry.primitive_mode", 4, geometry.get("primitive_mode")],
		["materials.optional", true, materials.get("optional")],
		["materials.explicit_alpha_mode", false, materials.get("explicit_alpha_mode")],
		["world_asset_references_supported", false, profile.get("world_asset_references_supported")],
		["validation_required", true, profile.get("validation_required")]
	]
	var ok: bool = true
	for check in checks:
		if not same_value(check[1], check[2], check[0]):
			ok = false
	var restored: Variant = JSON.parse_string(JSON.stringify(profile, "", true, true))
	if not same_value(profile, restored, "round_trip"):
		ok = false
	if not ok:
		printerr("Asset compatibility profile mismatch")
	else:
		print("Asset compatibility profile tests passed")
	quit(0 if ok else 1)
