extends SceneTree
const Catalog = preload("res://world_catalog.gd")
const Appearance = preload("res://player_appearance.gd")
func _initialize() -> void: call_deferred("run")
func check(value: bool, label: String) -> bool:
	if not value: printerr("Avatar: " + label)
	return value
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	var directory := "user://appearance-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	game.progress_directory = directory
	root.add_child(game)
	var avatar = game.avatar
	var player = game.player
	var identity: Dictionary = game.profile.data.duplicate(true)
	var collision: CollisionShape3D = player.get_child(0)
	var ok: bool = check(avatar.ready_for_animation and avatar.get_parent() == player, "ready")
	ok = check(avatar.skeleton.get_bone_count() == 53 and avatar.followers.size() == 4, "modular rig") and ok
	var meshes: Array = avatar.model.find_children("*", "MeshInstance3D", true, false)
	ok = check(meshes.size() == 10, "body, face and four clothing/hair parts") and ok
	for mesh in meshes: ok = check(mesh.skin != null and mesh.mesh is ArrayMesh, "skinned geometry") and ok
	var saw_lashes := false
	for mesh in meshes:
		for surface in range(mesh.mesh.get_surface_count()):
			var material: StandardMaterial3D = mesh.mesh.surface_get_material(surface)
			for slot in avatar.Surface.TEXTURE_SLOTS:
				var texture: Texture2D = material.get(slot)
				if texture != null:
					ok = check(texture.get_image().has_mipmaps(), "real mip chain " + material.resource_name + "/" + slot) and ok
			if material.resource_name == "Eyelash":
				saw_lashes = true
				ok = check(mesh.visible and material.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS, "visible soft eyelashes") and ok
				ok = check(mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "no coarse eyelash shadow") and ok
	ok = check(saw_lashes, "eyelash material present") and ok
	# Shared source maps reuse one derivative, without changing source image bytes.
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.5, 0.5, 1.0, 1.0))
	var source := ImageTexture.create_from_image(image)
	var first := StandardMaterial3D.new()
	var second := StandardMaterial3D.new()
	first.albedo_texture = source
	second.albedo_texture = source
	second.normal_texture = source
	var cache := {}
	avatar.Surface.configure(first, cache)
	avatar.Surface.configure(second, cache)
	ok = check(not source.get_image().has_mipmaps(), "source image unchanged") and ok
	ok = check(first.albedo_texture == second.albedo_texture and cache.size() == 2, "shared map cache and separate normal semantics") and ok
	for clip in ["idle", "walk", "run", "jump", "fall", "land", "idle_look"]:
		ok = check(avatar.animation_player.has_animation(clip), "clip " + clip) and ok
	var leg: int = avatar.skeleton.find_bone("thigh_l")
	var before: Quaternion = avatar.skeleton.get_bone_pose_rotation(leg)
	avatar.animate_motion(0.25, Vector3(0,0,-4), true)
	ok = check(avatar.pose_state == "walk" and avatar.animation_player.current_animation == "walk", "walk state") and ok
	ok = check(not avatar.skeleton.get_bone_pose_rotation(leg).is_equal_approx(before), "actual leg motion") and ok
	ok = check(absf(avatar.sole_height() + 1.0) < 0.025, "grounded walking sole") and ok
	avatar.animate_motion(0.1, Vector3(8,0,0), true)
	ok = check(avatar.pose_state == "run" and avatar.animation_player.current_animation == "run", "dedicated run") and ok
	avatar.animate_motion(0.1, Vector3(0,5,0), false)
	ok = check(avatar.pose_state == "airborne" and avatar.animation_player.current_animation == "jump", "jump clip") and ok
	avatar.animate_motion(0.2, Vector3(0,-4,0), false)
	ok = check(avatar.animation_player.current_animation == "fall", "fall clip") and ok
	avatar.animate_motion(0.05, Vector3.ZERO, true)
	ok = check(avatar.animation_player.current_animation == "land", "landing clip") and ok
	for rig in avatar.followers:
		for bone in range(53):
			ok = check(rig.get_bone_pose(bone).is_equal_approx(avatar.skeleton.get_bone_pose(bone)), "clothing follows bones") and ok
	avatar.set_blink(1.0)
	for mesh in avatar.blink_meshes:
		ok = check(mesh.get_blend_shape_value(mesh.find_blend_shape_by_name("blink_left")) == 1.0, "blink channel") and ok
	for i in range(90): avatar.animate_motion(0.1, Vector3.ZERO, true)
	ok = check(avatar.animation_player.current_animation == "idle_look", "idle variation") and ok
	ok = check(game.travel(Catalog.FRONTIER) and game.avatar == avatar and game.player == player and game.profile.data == identity, "identity and travel") and ok
	ok = check(avatar.pose_state == "idle" and avatar.gait == 0.0, "reset") and ok
	ok = check(absf(avatar.sole_height() + 1.0) < 0.025, "idle sole contact") and ok
	ok = check(player.get_child(0) == collision and collision.shape is CapsuleShape3D and is_equal_approx(collision.shape.height, 2.0), "unchanged capsule") and ok
	ok = check(not avatar.shirt_materials.is_empty(),"shirt materials") and ok
	ok = check(game.appearance.select("forest",Catalog.FRONTIER),"save palette") and ok
	game.apply_appearance()
	for i in range(avatar.shirt_materials.size()):
		ok = check(avatar.shirt_materials[i].albedo_color.is_equal_approx(avatar.shirt_originals[i] * Appearance.COLORS["forest"]),"shirt tint") and ok
	ok = check(game.appearance.effective(Catalog.SANDBOX) == "original" and not game.appearance.select("sand",Catalog.SANDBOX),"world restrictions") and ok
	ok = check(not game.appearance.select("unknown",Catalog.FRONTIER),"reject unknown palette") and ok
	var reader = Appearance.new()
	ok = check(reader.load_for(identity,directory) and reader.selected == "forest","restore palette") and ok
	avatar.set_shirt_tint(Color.WHITE)
	for i in range(avatar.shirt_materials.size()):
		ok = check(avatar.shirt_materials[i].albedo_color.is_equal_approx(avatar.shirt_originals[i]),"original tint restored") and ok
	var path: String = game.appearance.path
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	if ok: print("Modular human materials, rig sync, authored clips, blinking, sole alignment and identity passed")
	quit(0 if ok else 1)
