extends SceneTree
const GLB = preload("res://static_glb.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		printerr("Expected one Blender-exported GLB path")
		quit(1)
		return
	var loader = GLB.new()
	var result: Dictionary = loader.read(args[0])
	if result.is_empty():
		printerr("Restricted GLB importer rejected original Blender export: ", args[0])
		quit(1)
		return
	if result["vertices"].size() != 3 or result["normals"].size() != 3 or result["uvs"].size() != 3 or result["triangles"] != 1:
		printerr("Export geometry or attributes differ from expected fixture")
		quit(1)
		return
	var node: MeshInstance3D = loader.build(result)
	if node == null:
		printerr("Export mesh construction failed")
		quit(1)
		return
	var mat := node.mesh.surface_get_material(0) as StandardMaterial3D
	var ok := mat != null
	if ok:
		ok = is_equal_approx(mat.metallic,0.75) and is_equal_approx(mat.roughness,0.3) and mat.albedo_color.is_equal_approx(Color(0.5,0.25,0.1,1.0).linear_to_srgb())
	node.free()
	if not ok:
		printerr("Export material differs from expected fixture")
	else:
		print("Original Blender GLB accepted: ", result["sha256"])
	quit(0 if ok else 1)
