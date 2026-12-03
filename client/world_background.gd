extends Node3D
## Original, trusted client art. Never loaded from an imported world definition.
## Static, collision-free geometry; no textures, shaders, animation or services.
const EARTH = "00000000-0000-4000-8000-000000000001"
const FRONTIER = "00000000-0000-4000-8000-000000000003"

static func environment_for(id: String) -> Environment:
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.65
	if id != EARTH and id != FRONTIER:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.42, 0.65, 0.85)
		return env
	var frontier := id == FRONTIER
	var atmosphere := ProceduralSkyMaterial.new()
	atmosphere.sky_top_color = Color("224c80") if frontier else Color("267eae")
	atmosphere.sky_horizon_color = Color("f2c5ab") if frontier else Color("c5ece5")
	atmosphere.ground_bottom_color = Color("203e51")
	atmosphere.ground_horizon_color = atmosphere.sky_horizon_color
	atmosphere.sky_curve = 0.18
	atmosphere.sun_angle_max = 8.0
	atmosphere.sun_curve = 0.08
	var sky := Sky.new()
	sky.sky_material = atmosphere
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_color = Color("c1dce7")
	env.ambient_light_energy = 0.25
	env.ambient_light_sky_contribution = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = true
	env.fog_light_color = atmosphere.sky_horizon_color
	env.fog_density = 0.0008
	env.fog_sky_affect = 0.12
	return env

func build(id: String) -> void:
	name = "WorldBackground"
	var frontier := id == FRONTIER
	var pearl := material(Color("e7eee2"))
	var teal := material(Color("347b82"))
	var garden := material(Color("438e78"))
	var far_hill := material(Color("8caeaf") if frontier else Color("8ebfc1"))
	var near_hill := material(Color("547f85") if frontier else Color("579b97"))
	var gold := material(Color("f4d79b"))
	# Complete horizon, with deterministic asymmetry and a clear playable center.
	for i in range(28):
		var angle := TAU * float(i) / 28.0
		var radial := Vector3(sin(angle), 0, cos(angle))
		var hill := SphereMesh.new()
		hill.radial_segments = 12
		hill.rings = 6
		hill.radius = 1.0
		hill.height = 2.0
		var distant := piece(hill, radial * 340.0 + Vector3(0, -14, 0), far_hill)
		distant.scale = Vector3(88, 38 + (i * 17 % 51), 65)
		var ridge := piece(hill, radial * 235.0 + Vector3(0, -18, 0), near_hill)
		ridge.scale = Vector3(58, 25 + (i * 11 % 35), 42)
	for i in range(18):
		var angle := TAU * float(i) / 18.0 + 0.12
		var radial := Vector3(sin(angle), 0, cos(angle))
		var base := radial * (150.0 + float(i * 19 % 35))
		var height := 28.0 + float(i * 13 % 42)
		if frontier:
			height *= 1.15
		# Tapered ivory spires with sky gardens and turquoise inset crowns.
		cylinder(base + Vector3(0, height / 2 - 8, 0), 5.8, 2.4, height, pearl)
		cylinder(base + Vector3(0, height - 7, 0), 2.4, 0.7, 6, teal)
		for level in range(3):
			var y := height * (0.3 + level * 0.23) - 8.0
			cylinder(base + Vector3(0, y, 0), 9.0 - level, 9.0 - level, 1.1, pearl)
			cylinder(base + Vector3(0, y + 0.8, 0), 8.2 - level, 8.2 - level, 0.5, garden)
		# Low terraced islands unite the towers with the landscape.
		cylinder(base + Vector3(0, -6, 0), 24, 19, 8, near_hill)
		cylinder(base + Vector3(0, -1.8, 0), 19, 18, 0.6, garden)
	# Three landmark 'solar gates', asymmetrically placed around the horizon.
	for i in range(3):
		var angle := -0.55 + i * 2.1
		var center := Vector3(sin(angle) * 205, 27 if frontier else 19, -cos(angle) * 205)
		var ring := TorusMesh.new()
		ring.inner_radius = 30 if frontier else 23
		ring.outer_radius = ring.inner_radius + 2.1
		ring.rings = 64
		ring.ring_segments = 8
		var gate := piece(ring, center, pearl)
		gate.rotation = Vector3(PI / 2, angle, 0)
		var inner := TorusMesh.new()
		inner.inner_radius = ring.inner_radius - 1.0
		inner.outer_radius = ring.inner_radius - 0.6
		inner.rings = 64
		inner.ring_segments = 6
		var trim := piece(inner, center, gold)
		trim.rotation = gate.rotation
		cylinder(center + Vector3(0, -26, 0), 38, 32, 3, teal)

func material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.85
	return result

func piece(mesh: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = surface
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance

func cylinder(at: Vector3, bottom: float, top: float, height: float, surface: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 1
	piece(mesh, at, surface)
