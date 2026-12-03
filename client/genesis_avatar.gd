extends Node3D
## Original procedural low-poly explorer. Visual only; the player owns collision.
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var torso: Node3D
var phase := 0.0
var gait := 0.0
var pose_state := "idle"

func material(rgb: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = rgb
	result.roughness = 0.75
	return result

func joint(parent: Node3D, location: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = location
	return node

func box(parent: Node3D, location: Vector3, dimensions: Vector3, surface: StandardMaterial3D) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.material_override = surface
	parent.add_child(node)
	node.position = location

func _ready() -> void:
	var suit := material(Color(0.12, 0.28, 0.38))
	var armor := material(Color(0.72, 0.8, 0.84))
	var accent := material(Color(0.1, 0.8, 0.85))
	var dark := material(Color(0.06, 0.11, 0.17))
	torso = joint(self, Vector3.ZERO)
	box(torso, Vector3(0,0.19,0), Vector3(0.49,0.58,0.30), suit)
	box(torso, Vector3(0,0.29,-0.11), Vector3(0.45,0.29,0.16), armor)
	box(torso, Vector3(0,0.31,-0.20), Vector3(0.20,0.055,0.035), accent)
	box(torso, Vector3(0,0.0,0), Vector3(0.44,0.12,0.31), dark)
	box(torso, Vector3(0,0.61,0), Vector3(0.34,0.35,0.34), armor)
	box(torso, Vector3(0,0.64,-0.18), Vector3(0.29,0.16,0.05), dark)
	box(torso, Vector3(0,0.20,0.20), Vector3(0.33,0.39,0.16), dark)
	box(torso, Vector3(0,0.23,0.29), Vector3(0.16,0.08,0.02), accent)
	left_arm = joint(torso, Vector3(-0.32,0.37,0))
	right_arm = joint(torso, Vector3(0.32,0.37,0))
	for limb in [left_arm,right_arm]:
		box(limb, Vector3(0,-0.055,0), Vector3(0.19,0.22,0.22), armor)
		box(limb, Vector3(0,-0.29,0), Vector3(0.14,0.32,0.16), suit)
		box(limb, Vector3(0,-0.48,0), Vector3(0.15,0.14,0.16), dark)
	left_leg = joint(self, Vector3(-0.13,-0.06,0))
	right_leg = joint(self, Vector3(0.13,-0.06,0))
	for limb in [left_leg,right_leg]:
		box(limb, Vector3(0,-0.19,0), Vector3(0.20,0.40,0.22), suit)
		box(limb, Vector3(0,-0.53,0), Vector3(0.17,0.29,0.19), armor)
		box(limb, Vector3(0,-0.80,-0.06), Vector3(0.20,0.20,0.32), dark)

func animate_motion(delta: float, velocity: Vector3, grounded: bool) -> void:
	var planar := Vector2(velocity.x, velocity.z)
	var speed := planar.length()
	if speed > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), minf(delta * 14.0, 1.0))
	var target := clampf(speed / 4.0, 0.0, 1.0)
	if not grounded:
		target = 0.0
		pose_state = "airborne"
	elif speed > 5.0:
		pose_state = "run"
	elif speed > 0.1:
		pose_state = "walk"
	else:
		pose_state = "idle"
	gait = lerpf(gait, target, minf(delta * 10.0, 1.0))
	phase = fmod(phase + delta * (4.0 + speed * 1.5), TAU)
	var stride := sin(phase) * gait * (0.85 if pose_state == "run" else 0.48)
	left_leg.rotation.x = stride
	right_leg.rotation.x = -stride
	left_arm.rotation.x = -stride * 0.75
	right_arm.rotation.x = stride * 0.75
	torso.position.y = absf(sin(phase)) * gait * 0.035
	if not grounded:
		left_leg.rotation.x = -0.22
		right_leg.rotation.x = 0.18
		left_arm.rotation.x = -0.42
		right_arm.rotation.x = -0.42

func reset_pose() -> void:
	phase = 0.0
	gait = 0.0
	animate_motion(0.0, Vector3.ZERO, true)
