extends Node3D
## Trusted bundled skinned human. Does not change the player's physics or identity.
const MODEL_PATH = "res://art/avatar/explorer.glb"
var model: Node3D
var skeleton: Skeleton3D
var animation_player: AnimationPlayer
var gait := 0.0
var pose_state := "idle"
var ready_for_animation := false
var idle_time := 0.0
var landing_weight := 0.0
var airborne_time := 0.0
var previous_vertical_speed := 0.0
var base_rotations: Dictionary = {}
var detail_material: ShaderMaterial

func _ready() -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(MODEL_PATH, state) != OK:
		push_error("Bundled explorer could not be decoded")
		return
	model = document.generate_scene(state)
	if model == null:
		push_error("Bundled explorer scene is unavailable")
		return
	add_child(model)
	# Asset feet are at Y=0, facing +Z; controller center is 1 m above ground.
	model.position.y = -1.0
	model.rotation.y = PI
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	animation_player = model.find_children("*", "AnimationPlayer", true, false)[0]
	animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for clip in ["idle", "walk"]:
		if not animation_player.has_animation(clip):
			push_error("Bundled explorer missing clip: " + clip)
			return
		animation_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string("res://shaders/explorer_surface.gdshader")
	for instance in model.find_children("*", "MeshInstance3D", true, false):
		for surface in range(instance.mesh.get_surface_count()):
			var source: StandardMaterial3D = instance.mesh.surface_get_material(surface)
			var detail := ShaderMaterial.new()
			detail.shader = shader
			detail.set_shader_parameter("albedo_map", source.albedo_texture)
			detail.set_shader_parameter("normal_map", source.normal_texture)
			detail.set_shader_parameter("roughness_map", source.roughness_texture)
			instance.set_surface_override_material(surface, detail)
			detail_material = detail
	ready_for_animation = true
	reset_pose()

func animate_motion(delta: float, velocity: Vector3, grounded: bool) -> void:
	if not ready_for_animation:
		return
	# Remove last frame's additive pose before evaluating authored animation.
	for bone in base_rotations:
		skeleton.set_bone_pose_rotation(bone, base_rotations[bone])
	base_rotations.clear()
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), minf(delta * 14.0, 1.0))
	var next := "airborne" if not grounded else ("run" if speed > 5.0 else ("walk" if speed > 0.1 else "idle"))
	gait = lerpf(gait, clampf(speed / 4.0, 0.0, 1.0) if grounded else 0.0, minf(delta * 10.0, 1.0))
	if next != pose_state:
		if pose_state == "airborne" and grounded:
			landing_weight = clampf(absf(previous_vertical_speed) / 7.0, 0.0, 1.0)
		pose_state = next
		if pose_state == "airborne":
			animation_player.pause()
		else:
			animation_player.play("idle" if pose_state == "idle" else "walk", 0.18)
	if grounded:
		# Temporary sprint adaptation; a dedicated running capture is still needed.
		animation_player.speed_scale = 1.0 if pose_state == "idle" else clampf(speed / 2.6, 0.65, 2.2)
		idle_time = idle_time + delta if pose_state == "idle" else 0.0
		if idle_time > 7.0 and animation_player.has_animation("look_around") and animation_player.current_animation == "idle":
			animation_player.play("look_around", 0.5)
		if pose_state == "idle" and not animation_player.is_playing():
			idle_time = 0.0
			animation_player.play("idle", 0.4)
		animation_player.advance(delta)
		airborne_time = 0.0
	else:
		airborne_time += delta
		var tuck := smoothstep(0.0, 0.2, airborne_time)
		# Small additive anticipation/fall pose; source rig local X is its flexion axis.
		for side in ["L", "R"]:
			offset_bone("thigh_" + side, -0.24 * tuck)
			offset_bone("calf_" + side, 0.48 * tuck)
			offset_bone("forearm_" + side, -0.28 * tuck)
	if pose_state == "run":
		offset_bone("spine", 0.12)
		for side in ["L", "R"]:
			offset_bone("forearm_" + side, -0.45)
	landing_weight = move_toward(landing_weight, 0.0, delta * 3.5)
	model.position.y = -1.0
	offset_bone("spine", landing_weight * 0.14)
	previous_vertical_speed = velocity.y

func offset_bone(bone_name: String, radians: float) -> void:
	var bone := skeleton.find_bone(bone_name)
	if bone < 0:
		return
	if not base_rotations.has(bone):
		base_rotations[bone] = skeleton.get_bone_pose_rotation(bone)
	skeleton.set_bone_pose_rotation(bone, skeleton.get_bone_pose_rotation(bone) * Quaternion(Vector3.RIGHT, radians))

func reset_pose() -> void:
	gait = 0.0
	pose_state = "idle"
	idle_time = 0.0
	airborne_time = 0.0
	landing_weight = 0.0
	previous_vertical_speed = 0.0
	base_rotations.clear()
	if is_instance_valid(model):
		model.position.y = -1.0
	if ready_for_animation:
		skeleton.reset_bone_poses()
		animation_player.speed_scale = 1.0
		animation_player.play("idle", 0.0)
		animation_player.seek(0.0, true)
		animation_player.advance(0.0)
