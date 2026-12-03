extends Node3D
## Trusted bundled presentation only. Portable/imported scene schemas are unchanged.
const EARTH = "00000000-0000-4000-8000-000000000001"
const FRONTIER = "00000000-0000-4000-8000-000000000003"
const ART = "res://art/arrival/"
static var textures: Dictionary = {}

static func texture(file: String) -> ImageTexture:
	if not textures.has(file):
		# Read original bundled bytes: also works on a clean headless checkout.
		var image := Image.load_from_file(ART + file)
		if image == null or image.is_empty():
			push_error("Missing bundled arrival texture: " + file)
			return null
		image.generate_mipmaps(file.contains("_nor_gl_"))
		textures[file] = ImageTexture.create_from_image(image)
	return textures[file]

static func environment_for(id: String) -> Environment:
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.65
	if id != EARTH and id != FRONTIER:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.42, 0.65, 0.85)
		return env
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = texture("kloppenheim_06_2k.hdr")
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.sky_material = panorama
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.background_energy_multiplier = 0.4
	env.ambient_light_color = Color("d4e0eb")
	env.ambient_light_energy = 0.25
	env.ambient_light_sky_contribution = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color("c0c5bc")
	env.fog_density = 0.0005
	env.fog_sky_affect = 0.0
	return env

static func surface(asset: String, meters: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_texture = texture(asset + "_diff_1k.jpg")
	result.normal_enabled = true
	result.normal_texture = texture(asset + "_nor_gl_1k.jpg")
	result.normal_scale = 0.65
	result.roughness_texture = texture(asset + "_arm_1k.jpg")
	result.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	result.ao_enabled = true
	result.ao_texture = result.roughness_texture
	result.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	result.uv1_triplanar = true
	result.uv1_world_triplanar = true
	result.uv1_scale = Vector3.ONE / meters
	result.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return result

func build(id: String) -> void:
	name = "WorldBackground"
	# Retain the reusable lifecycle root; no repeated fantasy skyline geometry.
	set_meta("preset", "frontier-arrival" if id == FRONTIER else "genesis-arrival")

func apply_to(root: Node3D, id: String) -> void:
	var concrete := surface("concrete_floor_02", 2.0)
	var earth := surface("brown_mud_03", 1.3)
	var alloy := material(Color("727b80"), 0.65, 0.28)
	var ceramic := material(Color("bbc0b9"), 0.05, 0.52)
	ceramic.normal_enabled = true
	ceramic.normal_texture = concrete.normal_texture
	ceramic.normal_scale = 0.12
	ceramic.uv1_triplanar = true
	ceramic.uv1_world_triplanar = true
	ceramic.uv1_scale = Vector3.ONE * 2.0
	var trim := material(Color("212e34"), 0.6, 0.32)
	var glass := material(Color("203a42"), 0.45, 0.16)
	var beacon := material(Color("a7ddd8"), 0.2, 0.28)
	beacon.emission_enabled = true
	beacon.emission = Color("73b4b0")
	beacon.emission_energy_multiplier = 0.4
	# Resurface existing collision geometry without changing shape, size or position.
	for child in root.get_children():
		if child is StaticBody3D:
			for part in child.get_children():
				if part is MeshInstance3D and part.mesh is BoxMesh:
					var size: Vector3 = part.mesh.size
					if size.y > 0.5 and size.x < 70.0:
						part.mesh = beveled_box(size, minf(0.045, size.y * 0.08))
					if size.x >= 70:
						part.material_override = earth
					elif size.y <= 1.0 and size.x >= 3.0:
						part.material_override = concrete
					elif size.y >= 3.0 and size.x >= 6.0:
						part.material_override = ceramic
					else:
						part.material_override = ceramic if size.x > 4 else alloy
				elif part is Label3D:
					part.pixel_size = 0.005
					part.modulate = Color("d7e3df")
					part.outline_size = 6
					part.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		elif child is Label3D:
			child.pixel_size = 0.003
			child.outline_size = 6
	# Small, original facade details confined to existing buildings/paths.
	if id == EARTH:
		for x in [-22.0, 22.0]:
			facade(Vector3(x, 0, -5.96), 10.8, glass, alloy, trim)
		# Ground seams are shallow visual inlays, not collision edges.
		for x in [-9.0, -3.0, 3.0, 9.0]:
			box(Vector3(x, 0.106, 0), Vector3(0.025, 0.008, 25.8), trim)
		for z in [-9.0, -3.0, 3.0, 9.0]:
			box(Vector3(0, 0.106, z), Vector3(25.8, 0.008, 0.025), trim)
		for x in [-3.0, 3.0]:
			box(Vector3(x, 3, -22.35), Vector3(0.12, 4.6, 0.04), beacon)
	else:
		facade(Vector3(0, 0, -19.46), 11.8, glass, alloy, trim)
		for z in [-3.0, -7.0, -11.0, -15.0]:
			box(Vector3(0, 0.205, z), Vector3(4.9, 0.008, 0.025), trim)
		for x in [-2.0, 2.0]:
			box(Vector3(x, 2.0, 6.42), Vector3(0.12, 3.2, 0.04), beacon)

func facade(at: Vector3, width: float, glass: Material, alloy: Material, trim: Material) -> void:
	box(at + Vector3(0, 2.1, 0), Vector3(width, 2.3, 0.06), trim)
	for i in range(6):
		var x := -width / 2 + (float(i) + 0.5) * width / 6
		box(at + Vector3(x, 2.1, 0.045), Vector3(width / 6 - 0.08, 2.12, 0.035), glass)
		box(at + Vector3(x, 2.1, 0.07), Vector3(0.025, 2.2, 0.025), alloy)
	box(at + Vector3(0, 0.92, 0.16), Vector3(width + 0.2, 0.12, 0.4), alloy)
	box(at + Vector3(0, 3.3, 0.32), Vector3(width + 0.3, 0.10, 0.72), alloy)

func material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	return result

func box(at: Vector3, size: Vector3, surface_material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = surface_material
	instance.position = at
	# Existing building bodies supply shadows; thin overlays need not cast them.
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

## Small edge chamfers catch highlights; original collision extents stay intact.
func beveled_box(size: Vector3, radius: float) -> ArrayMesh:
	var half := size * 0.5
	var inset := half - Vector3.ONE * minf(radius, minf(half.x, minf(half.y, half.z)) * 0.5)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for axis in range(3):
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for sign_value in [-1.0, 1.0]:
			var points: Array[Vector3] = []
			for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var p := Vector3.ZERO
				p[axis] = half[axis] * sign_value
				p[u] = inset[u] * corner.x
				p[v] = inset[v] * corner.y
				points.append(p)
			polygon(tool, points)
	# Twelve edge strips connect the inset faces.
	for axis in range(3):
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for su in [-1.0, 1.0]:
			for sv in [-1.0, 1.0]:
				var points: Array[Vector3] = []
				for pair in [Vector2(-1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 1)]:
					var p := Vector3.ZERO
					p[axis] = inset[axis] * pair.x
					p[u] = (half[u] if pair.y == 0 else inset[u]) * su
					p[v] = (inset[v] if pair.y == 0 else half[v]) * sv
					points.append(p)
				polygon(tool, points)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var points: Array[Vector3] = []
				for axis in range(3):
					var p := inset
					p[axis] = half[axis]
					points.append(p * Vector3(sx, sy, sz))
				polygon(tool, points)
	return tool.commit()

func polygon(tool: SurfaceTool, points: Array[Vector3]) -> void:
	var normal := (points[1] - points[0]).cross(points[2] - points[0]).normalized()
	var center := Vector3.ZERO
	for p in points:
		center += p
	if normal.dot(center) < 0:
		points.reverse()
		normal = -normal
	# Godot front faces use clockwise winding.
	for i in range(1, points.size() - 1):
		for p in [points[0], points[i + 1], points[i]]:
			tool.set_normal(normal)
			tool.add_vertex(p)
