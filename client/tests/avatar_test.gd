extends SceneTree
const Catalog = preload("res://world_catalog.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var avatar = game.avatar
	var player = game.player
	var identity: Dictionary = game.profile.data.duplicate(true)
	var collision: CollisionShape3D = player.get_child(0)
	var ok: bool = avatar != null and avatar.get_parent() == player and avatar.ready_for_animation
	ok = avatar.skeleton.get_bone_count() == 55 and ok
	ok = avatar.model.position.y == -1.0 and ok
	var meshes: Array = avatar.model.find_children("*", "MeshInstance3D", true, false)
	ok = not meshes.is_empty() and ok
	for mesh in meshes:
		ok = mesh.skin != null and mesh.mesh is ArrayMesh and ok
		var mat: StandardMaterial3D = mesh.mesh.surface_get_material(0)
		ok = mat.albedo_texture != null and mat.normal_texture != null and ok
		var detail: ShaderMaterial = mesh.get_surface_override_material(0)
		ok = detail != null and detail.get_shader_parameter("albedo_map") == mat.albedo_texture and ok
		ok = detail.get_shader_parameter("normal_map") == mat.normal_texture and ok
	var leg: int = avatar.skeleton.find_bone("thigh_L")
	var before: Quaternion = avatar.skeleton.get_bone_pose_rotation(leg)
	avatar.animate_motion(0.25, Vector3(0,0,-4), true)
	ok = avatar.pose_state == "walk" and avatar.gait > 0.0 and ok
	ok = avatar.animation_player.current_animation == "walk" and ok
	ok = not avatar.skeleton.get_bone_pose_rotation(leg).is_equal_approx(before) and ok
	avatar.animate_motion(0.1, Vector3(8,0,0), true)
	ok = avatar.pose_state == "run" and avatar.animation_player.speed_scale > 1.0 and ok
	avatar.animate_motion(0.1, Vector3(0,5,0), false)
	var launch: Quaternion = avatar.skeleton.get_bone_pose_rotation(leg)
	avatar.animate_motion(0.18, Vector3(0,-4,0), false)
	ok = not avatar.skeleton.get_bone_pose_rotation(leg).is_equal_approx(launch) and ok
	ok = avatar.pose_state == "airborne" and not avatar.animation_player.is_playing() and ok
	avatar.animate_motion(0.2, Vector3.ZERO, true)
	ok = avatar.pose_state == "idle" and avatar.animation_player.is_playing() and ok
	for i in range(90): avatar.animate_motion(0.1, Vector3.ZERO, true)
	ok = avatar.animation_player.current_animation == "look_around" and ok
	ok = avatar.model.position.y == -1.0 and ok
	ok = game.travel(Catalog.FRONTIER) and game.avatar == avatar and game.player == player and game.profile.data == identity and ok
	ok = avatar.pose_state == "idle" and avatar.gait == 0.0 and ok
	ok = player.get_child(0) == collision and collision.shape is CapsuleShape3D and ok
	ok = is_equal_approx(collision.shape.height, 2.0) and ok
	game.free()
	if ok:
		print("Skinned human materials, bone motion, locomotion transitions and travel passed")
	else:
		printerr("Human avatar regression failed")
	quit(0 if ok else 1)
