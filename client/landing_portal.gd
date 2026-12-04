extends Node3D
## Original manufactured portal detail. Existing bodies remain the collision authority.
const Background = preload("res://world_background.gd")
var batches: Dictionary = {}
var builder = Background.new()
var portal_height := 6.0
var aperture_width := 5.0

func metal(color: String, metallic: float, roughness: float) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string("res://shaders/portal_surface.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("base_color", Color(color))
	mat.set_shader_parameter("metalness", metallic)
	mat.set_shader_parameter("base_roughness", roughness)
	return mat

func build(frontier: bool) -> void:
	name = "LandingPortal"
	position = Vector3(0,0,6 if frontier else -23)
	rotation.y = PI if frontier else 0.0
	var portal = preload("res://circular_portal.gd").new()
	portal.name = "Ring"
	portal.position.y = 2.4 if frontier else 3.3
	portal.build(2.0 if frontier else 2.7,"JUMP TO EARTH ZERO" if frontier else "JUMP TO FRONTIER","00000000-0000-4000-8000-000000000001" if frontier else "00000000-0000-4000-8000-000000000003")
	add_child(portal)
	builder.free()
	builder = null

func part(at: Vector3, size: Vector3, mat: Material, bevel: float) -> void:
	append_mesh(builder.beveled_box(size, bevel), Transform3D(Basis.IDENTITY, at), mat)

func bolt(at: Vector3, mat: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.022
	mesh.bottom_radius = 0.022
	mesh.height = 0.012
	mesh.radial_segments = 6
	mesh.rings = 1
	append_mesh(mesh, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at), mat)

func append_mesh(mesh: Mesh, transform: Transform3D, mat: Material) -> void:
	if not batches.has(mat):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[mat] = tool
	# append_from accepts ArrayMesh; primitive arrays preserve normals and indices.
	var array_mesh := ArrayMesh.new()
	var arrays := mesh.surface_get_arrays(0)
	# Mixed indexed bolts and unindexed bevels must share one index convention.
	# Otherwise SurfaceTool's final index buffer renders only the indexed parts.
	if arrays[Mesh.ARRAY_INDEX] == null or arrays[Mesh.ARRAY_INDEX].is_empty():
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(range(arrays[Mesh.ARRAY_VERTEX].size()))
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	batches[mat].append_from(array_mesh, 0, transform)

func flush_batches() -> void:
	for mat in batches:
		var instance := MeshInstance3D.new()
		instance.mesh = batches[mat].commit()
		instance.material_override = mat
		add_child(instance)
	batches.clear()
