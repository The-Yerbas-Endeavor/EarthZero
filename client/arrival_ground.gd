extends Node3D
## Small deterministic gravel margins. No new physics or imported capabilities.
const Background = preload("res://world_background.gd")
const COUNT = 96

func build(frontier: bool) -> void:
	name = "ArrivalGround"
	var rng := RandomNumberGenerator.new()
	rng.seed = 803 if frontier else 801
	var stones := MultiMesh.new()
	stones.transform_format = MultiMesh.TRANSFORM_3D
	stones.use_colors = true
	stones.mesh = stone_mesh()
	stones.instance_count = COUNT
	var width := 2.55 if frontier else 5.2
	var center_z := 6.0 if frontier else -23.0
	var length := 0.8 if frontier else 2.7
	for i in range(COUNT):
		var x: float
		var z: float
		if i < 60:
			x = (width + rng.randf_range(0.0, 0.65)) * (-1.0 if i % 2 == 0 else 1.0)
			z = center_z + rng.randf_range(-length, length)
		else:
			x = rng.randf_range(-width, width)
			z = center_z - length - rng.randf_range(0.05, 0.5)
		var radius := rng.randf_range(0.025, 0.085)
		var scale_value := Vector3(radius * rng.randf_range(0.8, 1.6), radius * rng.randf_range(0.35, 0.65), radius)
		var basis := Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(scale_value)
		stones.set_instance_transform(i, Transform3D(basis, Vector3(x, scale_value.y * 0.62, z)))
		var shade := rng.randf_range(0.55, 0.85)
		stones.set_instance_color(i, Color(shade, shade * 0.96, shade * 0.88))
	var mesh_instance := MultiMeshInstance3D.new()
	mesh_instance.name = "GravelMargin"
	mesh_instance.multimesh = stones
	var material := Background.surface("brown_mud_03", 0.3)
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.95
	material.normal_scale = 0.4
	mesh_instance.material_override = material
	mesh_instance.visibility_range_end = 40.0
	mesh_instance.visibility_range_end_margin = 5.0
	add_child(mesh_instance)

func stone_mesh() -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 12
	sphere.rings = 6
	var arrays := sphere.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in range(vertices.size()):
		var p := vertices[i]
		var warp := 1.0 + 0.12 * sin(p.x * 4.7 + p.z * 2.2) * cos(p.y * 3.1)
		vertices[i] = p * warp
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var original := ArrayMesh.new()
	original.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var tool := SurfaceTool.new()
	tool.create_from(original, 0)
	tool.generate_normals()
	return tool.commit()
