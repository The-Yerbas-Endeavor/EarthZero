extends SceneTree
const GLB = preload("res://static_glb.gd")

func _initialize() -> void:
	var profile: Dictionary = GLB.new().compatibility_profile()
	var limits: Dictionary = profile.get("limits", {})
	var geometry: Dictionary = profile.get("geometry", {})
	var materials: Dictionary = profile.get("materials", {})
	var ok: bool = profile.get("profile_id") == "ez.asset.glb.static"
	ok = ok and profile.get("profile_version") == 1 and profile.get("format_version") == 2
	ok = ok and limits.get("file_bytes") == GLB.MAX_BYTES and limits.get("source_vertices") == GLB.MAX_VERTICES and limits.get("expanded_vertices") == GLB.MAX_INDICES
	ok = ok and limits.get("triangles") == 10000 and geometry.get("primitive_mode") == 4
	ok = ok and materials.get("optional") == true and materials.get("explicit_alpha_mode") == false
	ok = ok and profile.get("world_asset_references_supported") == false and profile.get("validation_required") == true
	var restored: Variant = JSON.parse_string(JSON.stringify(profile))
	ok = ok and restored is Dictionary and JSON.stringify(restored) == JSON.stringify(profile)
	if not ok:
		printerr("Asset compatibility profile mismatch")
	else:
		print("Asset compatibility profile tests passed")
	quit(0 if ok else 1)
