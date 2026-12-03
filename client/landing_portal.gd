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
	var half_width := 2.0 if frontier else 3.0
	portal_height = 4.0 if frontier else 6.0
	aperture_width = half_width * 2.0 - (0.8 if frontier else 1.0)
	var pillar := 0.8 if frontier else 1.0
	var depth := pillar
	position = Vector3(0, 0, 6 if frontier else -23)
	rotation.y = PI if frontier else 0.0
	var shell := metal("8b9498", 0.60, 0.42)
	var ceramic := metal("9a9f94", 0.02, 0.62)
	var dark := metal("202829", 0.18, 0.6)
	var copper := metal("9b6950", 0.82, 0.34)
	var lamp := StandardMaterial3D.new()
	lamp.albedo_color = Color("c6dedb")
	lamp.emission_enabled = true
	lamp.emission = Color("8dbdb4")
	lamp.emission_energy_multiplier = 1.1
	lamp.roughness = 0.3
	# Two structural columns, with service panels, exposed fasteners and inset emitters.
	for side in [-1.0, 1.0]:
		var x: float = half_width * side
		part(Vector3(x, portal_height * 0.5, 0), Vector3(pillar + 0.06, portal_height, depth + 0.06), dark, 0.065)
		for i in range(4):
			var y := 0.62 + (portal_height - 1.1) * (float(i) + 0.5) / 4.0
			var panel_h := (portal_height - 1.1) / 4.0 - 0.035
			part(Vector3(x, y, depth * 0.5 + 0.045), Vector3(pillar - 0.075, panel_h, 0.10), ceramic, 0.035)
			for sx in [-1.0, 1.0]:
				for sy in [-1.0, 1.0]:
					bolt(Vector3(x + sx * (pillar * 0.5 - 0.115), y + sy * (panel_h * 0.5 - 0.09), depth * 0.5 + 0.105), dark)
		part(Vector3(x, 0.28, 0), Vector3(pillar + 0.10, 0.52, depth + 0.10), shell, 0.06)
		# The inner edge carries a dark channel, a copper conductor and continuous diffuser.
		var inner: float = x - side * (pillar * 0.5 - 0.10)
		part(Vector3(inner, portal_height * 0.5, depth * 0.5 + 0.11), Vector3(0.13, portal_height - 1.3, 0.07), dark, 0.02)
		part(Vector3(inner, portal_height * 0.5, depth * 0.5 + 0.15), Vector3(0.035, portal_height - 1.4, 0.025), lamp, 0.008)
		part(Vector3(x + side * 0.19, portal_height * 0.5, -depth * 0.5 - 0.035), Vector3(0.07, portal_height - 0.7, 0.08), copper, 0.025)
		# Horizontal heat exchanger slots are real geometry, not painted stripes.
		for i in range(12):
			part(Vector3(x, 0.67 + i * 0.035, depth * 0.5 + 0.105), Vector3(pillar * 0.48, 0.016, 0.015), dark, 0.004)
	# Header silhouette stays aligned with the original beam's collision extents.
	var beam_height := 0.7 if frontier else 1.0
	part(Vector3(0, portal_height, 0), Vector3(half_width * 2 + 1.02, beam_height + 0.025, depth + 0.07), shell, 0.09)
	part(Vector3(0, portal_height, depth * 0.5 + 0.07), Vector3(half_width * 2 - 0.7, beam_height * 0.6, 0.08), dark, 0.04)
	part(Vector3(0, portal_height - beam_height * 0.5 + 0.02, depth * 0.5 + 0.11), Vector3(aperture_width - 0.2, 0.025, 0.025), lamp, 0.006)
	for side in [-1.0, 1.0]:
		for i in range(6):
			part(Vector3(side * (half_width - 0.45 - i * 0.11), portal_height + 0.08, depth * 0.5 + 0.12), Vector3(0.045, 0.16, 0.025), copper, 0.006)
	# Thin approach inlays sit above existing floors and do not create collision steps.
	var floor_y := 0.012 if frontier else 0.071
	for side in [-1.0, 1.0]:
		part(Vector3(side * (half_width - 0.6), floor_y, 4.1), Vector3(0.05, 0.012, 3.0), dark, 0.004)
		for i in range(3):
			part(Vector3(side * (half_width - 0.6), floor_y + 0.008, 3.3 + i * 0.8), Vector3(0.026, 0.008, 0.22), lamp, 0.002)
	flush_batches()
	var sign := Label3D.new()
	sign.name = "PortalIdentification"
	sign.text = "EARTH ZERO  /  01" if frontier else "FRONTIER  /  03"
	sign.position = Vector3(0, portal_height, depth * 0.5 + 0.125)
	sign.font_size = 64
	sign.pixel_size = 0.0024 if frontier else 0.003
	sign.outline_size = 0
	sign.modulate = Color("d2d9cf")
	sign.no_depth_test = false
	add_child(sign)
	# One warm practical fill gives skin, fabric and the approach legible local form.
	var light := SpotLight3D.new()
	light.name = "PortalDownlight"
	light.position = Vector3(0, portal_height - 0.5, 0.7)
	light.rotation_degrees.x = -122
	light.light_color = Color("ffead0")
	light.light_energy = 1.15
	light.spot_range = 9.0
	light.spot_angle = 65
	light.spot_attenuation = 1.5
	light.shadow_enabled = true
	add_child(light)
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
