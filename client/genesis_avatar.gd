extends Node3D
## Fixed CC0 human parts. Identity, controller and public import remain independent.
const ART = "res://art/human/"
const PARTS = ["base_body_anim", "clothing_tshirt", "clothing_jeans", "clothing_shoes", "hair_short02"]
const Surface = preload("res://human_surface.gd")
const LOOPS = ["idle", "idle_breathe", "idle_look", "walk", "run", "fall"]
var model: Node3D
var skeleton: Skeleton3D
var animation_player: AnimationPlayer
var followers: Array[Skeleton3D] = []
var surface_cache := {}
var shirt_materials: Array[StandardMaterial3D] = []
var shirt_originals: Array[Color] = []
var blink_meshes: Array[MeshInstance3D] = []
var ready_for_animation := false
var gait := 0.0
var pose_state := "idle"
var clock_time := 0.0
var idle_time := 0.0
var landing_time := 0.0
var was_grounded := true
var shoe_mesh: MeshInstance3D
var sole_vertices: Array[int] = []
const REST_FOOT_OFFSET = -1.064

func _ready() -> void:
	model = Node3D.new()
	model.name = "HumanFoundation"
	add_child(model)
	model.position.y = REST_FOOT_OFFSET
	model.rotation.y = PI
	for part in PARTS:
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		if document.append_from_file(ART + part + ".glb", state) != OK:
			push_error("Bundled human part could not be decoded: " + part)
			return
		var scene := document.generate_scene(state)
		if scene == null:
			push_error("Bundled human part has no scene: " + part)
			return
		model.add_child(scene)
		var rigs := scene.find_children("*", "Skeleton3D", true, false)
		if rigs.size() != 1:
			push_error("Bundled human part must have exactly one skeleton")
			return
		var rig: Skeleton3D = rigs[0]
		if part == PARTS[0]:
			skeleton = rig
			var players := scene.find_children("*", "AnimationPlayer", true, false)
			if players.size() != 1:
				push_error("Bundled human requires its animation library")
				return
			animation_player = players[0]
		else:
			if not matching_rig(rig):
				push_error("Bundled clothing/hair rig mismatch: " + part)
				return
			followers.append(rig)
		for instance in scene.find_children("*", "MeshInstance3D", true, false):
			if part == "clothing_shoes":
				shoe_mesh = instance
				var vertices: PackedVector3Array = instance.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				for index in range(vertices.size()):
					if vertices[index].y < 0.025: sole_vertices.append(index)
			if instance.find_blend_shape_by_name("blink_left") >= 0:
				blink_meshes.append(instance)
			for surface in range(instance.mesh.get_surface_count()):
				var material: StandardMaterial3D = instance.mesh.surface_get_material(surface)
				Surface.configure(material, surface_cache)
				if part == "clothing_tshirt":
					var local: StandardMaterial3D = material.duplicate()
					instance.set_surface_override_material(surface,local)
					shirt_materials.append(local)
					shirt_originals.append(material.albedo_color)
				if material.resource_name in ["Eyebrow", "Eyelash"]:
					# Fine alpha cards should not cast coarse shadow-map dots onto the eyes.
					instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for clip in ["idle", "walk", "run", "jump", "fall", "land", "idle_look"]:
		if not animation_player.has_animation(clip):
			push_error("Bundled human missing clip: " + clip)
			return
	for clip in animation_player.get_animation_list():
		animation_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR if clip in LOOPS else Animation.LOOP_NONE
	ready_for_animation = true
	reset_pose()

func set_shirt_tint(tint: Color) -> void:
	for i in range(shirt_materials.size()):
		shirt_materials[i].albedo_color = shirt_originals[i] * tint

func matching_rig(rig: Skeleton3D) -> bool:
	if rig.get_bone_count() != skeleton.get_bone_count(): return false
	for bone in range(skeleton.get_bone_count()):
		if rig.get_bone_name(bone) != skeleton.get_bone_name(bone): return false
		if not rig.get_bone_rest(bone).is_equal_approx(skeleton.get_bone_rest(bone)): return false
	return true

func animate_motion(delta: float, velocity: Vector3, grounded: bool) -> void:
	if not ready_for_animation: return
	clock_time += delta
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), minf(delta * 12.0, 1.0))
	var next := "airborne" if not grounded else ("run" if speed > 5.0 else ("walk" if speed > 0.1 else "idle"))
	if grounded and not was_grounded:
		landing_time = 0.22
	landing_time = maxf(0.0, landing_time - delta)
	idle_time = idle_time + delta if next == "idle" else 0.0
	var clip := next
	if next == "airborne": clip = "jump" if velocity.y > 0.2 else "fall"
	elif landing_time > 0.0 and speed < 0.1: clip = "land"
	elif next == "idle" and idle_time > 7.0: clip = "idle_look"
	elif next == "idle" and idle_time > 3.0: clip = "idle_breathe"
	if animation_player.current_animation != clip:
		animation_player.play(clip, 0.16)
	animation_player.speed_scale = clampf(speed / (5.5 if next == "run" else 2.5), 0.7, 1.7) if next in ["run", "walk"] else 1.0
	animation_player.advance(delta)
	pose_state = next
	gait = lerpf(gait, clampf(speed / 4.0, 0.0, 1.0) if grounded else 0.0, minf(delta * 10.0, 1.0))
	was_grounded = grounded
	sync_parts()
	model.position.y = REST_FOOT_OFFSET
	if grounded and next != "run":
		model.position.y += clampf(-1.0 - sole_height(), -0.12, 0.12)
	# Deterministic brief blinks. Separate morph channels leave future expression scope open.
	var phase := fmod(clock_time, 4.6)
	var blink := sin(PI * clampf(phase / 0.18, 0.0, 1.0)) if phase < 0.18 else 0.0
	set_blink(blink)

func sync_parts() -> void:
	for rig in followers:
		for bone in range(skeleton.get_bone_count()):
			rig.set_bone_pose_position(bone, skeleton.get_bone_pose_position(bone))
			rig.set_bone_pose_rotation(bone, skeleton.get_bone_pose_rotation(bone))
			rig.set_bone_pose_scale(bone, skeleton.get_bone_pose_scale(bone))

func sole_height() -> float:
	if shoe_mesh == null or sole_vertices.is_empty(): return -1.0
	var rig: Skeleton3D = shoe_mesh.get_parent()
	var arrays := shoe_mesh.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var poses: Array[Transform3D] = []
	for bind in range(shoe_mesh.skin.get_bind_count()):
		var name_value := shoe_mesh.skin.get_bind_name(bind)
		var bone := rig.find_bone(name_value) if not name_value.is_empty() else shoe_mesh.skin.get_bind_bone(bind)
		poses.append(rig.get_bone_global_pose(bone) * shoe_mesh.skin.get_bind_pose(bind))
	var to_avatar := global_transform.affine_inverse() * rig.global_transform
	var lowest := INF
	for index in sole_vertices:
		var point := Vector3.ZERO
		for influence in range(4):
			var slot := index * 4 + influence
			point += (poses[bones[slot]] * vertices[index]) * weights[slot]
		lowest = minf(lowest, (to_avatar * point).y)
	return lowest

func set_blink(amount: float) -> void:
	for mesh in blink_meshes:
		for side in ["blink_left", "blink_right"]:
			var index := mesh.find_blend_shape_by_name(side)
			if index >= 0: mesh.set_blend_shape_value(index, clampf(amount, 0.0, 1.0))

func reset_pose() -> void:
	gait = 0.0
	pose_state = "idle"
	clock_time = 0.5
	idle_time = 0.0
	landing_time = 0.0
	was_grounded = true
	if ready_for_animation:
		skeleton.reset_bone_poses()
		animation_player.speed_scale = 1.0
		animation_player.play("idle", 0.0)
		animation_player.seek(0.0, true)
		animation_player.advance(0.0)
		sync_parts()
		model.position.y = REST_FOOT_OFFSET
		model.position.y += clampf(-1.0 - sole_height(), -0.12, 0.12)
		set_blink(0.0)
