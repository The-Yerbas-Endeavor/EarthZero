extends SceneTree
## Actual runtime close-ups for material and eyelid review, without lighting overrides.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or DisplayServer.get_name() == "headless":
		printerr("Desktop display and absolute output directory required")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(args[0]) != OK:
		quit(1)
		return
	root.size = Vector2i(1200, 900)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for child in game.get_children():
		if child is CanvasLayer: child.visible = false
	var camera := Camera3D.new()
	game.add_child(camera)
	camera.current = true
	camera.fov = 34
	var views := [
		["face-front", Vector3(0, 0.03, -1.2), 0.0],
		["face-three-quarter", Vector3(0.65, 0.03, -1.1), 0.0],
		["face-profile", Vector3(1.15, 0.03, -0.3), 0.0],
		["face-blink", Vector3(0, 0.03, -1.2), 1.0]
	]
	var ok := true
	var report := {"godot": Engine.get_version_info()["string"], "gpu": RenderingServer.get_video_adapter_name(), "renderer": RenderingServer.get_current_rendering_method(), "resolution": "1200x900", "views": []}
	for id in [game.Catalog.EARTH, game.Catalog.FRONTIER]:
		ok = game.travel(id) and ok
		for label in game.world_root.find_children("*", "Label3D", true, false): label.visible = false
		game.set_physics_process(true)
		var offset := Vector3.ZERO if id == game.Catalog.EARTH else Vector3(0, 0, 23.3)
		game.player.position = Vector3(0, 2, -20.3) + offset
		game.avatar.rotation.y = 0
		for frame in range(60): await physics_frame
		ok = game.player.is_on_floor() and ok
		game.set_physics_process(false)
		game.avatar.reset_pose()
		for frame in range(2): await process_frame
		var rig: Skeleton3D = game.avatar.skeleton
		var head := rig.global_transform * rig.get_bone_global_pose(rig.find_bone("head")).origin - Vector3(0, 0.08, 0)
		for view in views:
			camera.current = true
			camera.position = head + view[1]
			camera.look_at(head)
			game.avatar.set_blink(view[2])
			for frame in range(3): await process_frame
			await RenderingServer.frame_post_draw
			var name_value: String = ("genesis-" if id == game.Catalog.EARTH else "frontier-") + view[0]
			ok = root.get_texture().get_image().save_png(args[0].path_join(name_value + ".png")) == OK and ok
			report["views"].append({"name": name_value, "blink": view[2], "draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)})
	report["captures_passed"] = ok
	var file := FileAccess.open(args[0].path_join("face-verification.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	game.free()
	print(JSON.stringify(report))
	quit(0 if ok else 1)
