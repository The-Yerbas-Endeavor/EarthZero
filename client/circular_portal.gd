extends Node3D
## Fixed trusted portal. Swept capsule crossing, never a distance-only teleport.
var aperture_radius := 2.1
var destination := ""
var aperture: MeshInstance3D
var inactive_blocker: CollisionShape3D
var surface: ShaderMaterial
var rim_material: StandardMaterial3D
var identification: Label3D

func build(radius: float, title: String, target: String) -> void:
	aperture_radius = radius
	var shell := StandardMaterial3D.new()
	shell.albedo_color = Color("424e55")
	shell.metallic = 0.8
	shell.roughness = 0.34
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color("9e784c")
	bronze.metallic = 0.8
	bronze.roughness = 0.4
	var light := StandardMaterial3D.new()
	rim_material = light
	light.albedo_color = Color("7dbed1")
	light.emission_enabled = true
	light.emission = Color("54bddc")
	light.emission_energy_multiplier = 2.0
	ring(radius,radius+0.5,0.0,shell)
	ring(radius+0.32,radius+0.43,0.20,bronze)
	ring(radius-0.015,radius+0.045,0.24,light)
	var chassis := StaticBody3D.new()
	chassis.name = "RingCollision"
	add_child(chassis)
	var markers := MultiMesh.new()
	markers.transform_format = MultiMesh.TRANSFORM_3D
	var marker_mesh := BoxMesh.new()
	marker_mesh.size = Vector3(0.055,0.23,0.09)
	markers.mesh = marker_mesh
	markers.instance_count = 32
	for i in range(32):
		var angle := TAU*float(i)/32.0
		var radial := Vector3(sin(angle),cos(angle),0)
		markers.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,-angle),radial*(radius+0.23)+Vector3(0,0,0.27)))
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(2*(radius+0.25)*sin(PI/32.0)+0.02,0.45,0.48)
		collision.shape = shape
		collision.position = radial*(radius+0.25)
		collision.rotation.z = -angle
		chassis.add_child(collision)
	var marker_instance := MultiMeshInstance3D.new()
	marker_instance.multimesh = markers
	marker_instance.material_override = bronze
	add_child(marker_instance)
	# Original luminous wedges; no franchise glyphs or imported character art.
	var emitters := MultiMesh.new()
	emitters.transform_format = MultiMesh.TRANSFORM_3D
	var emitter_mesh := PrismMesh.new()
	emitter_mesh.size = Vector3(0.32,0.38,0.18)
	emitters.mesh = emitter_mesh
	emitters.instance_count = 8
	for i in range(8):
		var angle := TAU*float(i)/8.0
		emitters.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,-angle),Vector3(sin(angle),cos(angle),0)*(radius+0.2)+Vector3(0,0,0.32)))
	var emitter_instance := MultiMeshInstance3D.new()
	emitter_instance.multimesh = emitters
	emitter_instance.material_override = light
	add_child(emitter_instance)
	aperture = MeshInstance3D.new()
	aperture.name = "CosmicSurface"
	var disc := QuadMesh.new()
	disc.size = Vector2.ONE*radius*2
	aperture.mesh = disc
	surface = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string("res://shaders/cosmic_portal.gdshader")
	surface.shader = shader
	aperture.material_override = surface
	aperture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(aperture)
	var blocker_body := StaticBody3D.new()
	var blocker_shape := CylinderShape3D.new()
	blocker_shape.radius = radius
	blocker_shape.height = 0.12
	inactive_blocker = CollisionShape3D.new()
	inactive_blocker.shape = blocker_shape
	inactive_blocker.rotation.x = PI/2
	blocker_body.add_child(inactive_blocker)
	add_child(blocker_body)
	identification = Label3D.new()
	identification.position = Vector3(0,radius+0.8,0.3)
	identification.font_size = 64
	identification.pixel_size = 0.0038
	identification.outline_size = 0
	identification.modulate = Color("d3e7df")
	add_child(identification)
	set_destination(target,title)

func ring(inner: float, outer: float, z: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 64
	mesh.ring_segments = 12
	instance.mesh = mesh
	instance.rotation.x = PI/2
	instance.position.z = z
	instance.material_override = material
	add_child(instance)

func set_destination(target: String, title: String = "") -> void:
	destination = target
	var active := not target.is_empty()
	surface.set_shader_parameter("active",active)
	rim_material.emission_energy_multiplier = 2.0 if active else 0.1
	rim_material.albedo_color = Color("7dbed1") if active else Color("42565c")
	inactive_blocker.set_deferred("disabled",active)
	if not title.is_empty(): identification.text = title.replace("\n"," ").left(48)

func crossed(from_world: Vector3, to_world: Vector3, capsule_radius: float = 0.5, capsule_height: float = 2.0) -> bool:
	if destination.is_empty(): return false
	var a := to_local(from_world)
	var b := to_local(to_world)
	if not ((a.z > 0 and b.z <= 0) or (a.z < 0 and b.z >= 0)): return false
	var hit := a.lerp(b,a.z/(a.z-b.z))
	var half_segment := maxf(capsule_height*0.5-capsule_radius,0.0)
	return Vector2(hit.x,absf(hit.y)+half_segment).length()+capsule_radius < aperture_radius-0.04
