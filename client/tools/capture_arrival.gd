extends SceneTree
## Desktop-only reproducible visual/movement probe. Pass an absolute output folder.
## Use an isolated absolute XDG_DATA_HOME to avoid touching a real player profile.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or DisplayServer.get_name() == "headless":
		printerr("Desktop display and one absolute output directory are required")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(args[0]) != OK:
		printerr("Cannot create capture directory")
		quit(1)
		return
	root.size = Vector2i(1440, 900)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	var report := {"godot": Engine.get_version_info()["string"], "gpu": RenderingServer.get_video_adapter_name(), "resolution": "1440x900", "vsync": DisplayServer.window_get_vsync_mode(), "worlds": []}
	var ok := true
	for id in [game.Catalog.EARTH, game.Catalog.FRONTIER]:
		ok = game.travel(id) and ok
		game.pivot.rotation.y = 0
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		for frame in range(90):
			await physics_frame
		var title := "genesis" if id == game.Catalog.EARTH else "frontier"
		await RenderingServer.frame_post_draw
		ok = root.get_texture().get_image().save_png(args[0].path_join(title + "-arrival.png")) == OK and ok
		var before: Vector3 = game.player.position
		Input.action_press("ez_forward")
		for frame in range(120):
			await physics_frame
		Input.action_release("ez_forward")
		var traveled: float = before.distance_to(game.player.position)
		ok = traveled > 6.0 and traveled < 10.0 and ok
		var floor_y: float = game.player.position.y
		var peak := floor_y
		Input.action_press("ez_jump")
		await physics_frame
		await physics_frame
		Input.action_release("ez_jump")
		for frame in range(90):
			await physics_frame
			peak = maxf(peak, game.player.position.y)
			if frame == 12:
				await RenderingServer.frame_post_draw
				ok = root.get_texture().get_image().save_png(args[0].path_join(title + "-jump.png")) == OK and ok
		ok = peak > floor_y + 0.5 and game.player.is_on_floor() and ok
		game.pivot.rotation.y = 0.22
		await RenderingServer.frame_post_draw
		ok = root.get_texture().get_image().save_png(args[0].path_join(title + "-walked.png")) == OK and ok
		var timings: Array[float] = []
		var previous := Time.get_ticks_usec()
		for frame in range(180):
			await process_frame
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			timings.append(float(now - previous) / 1000.0)
			previous = now
		timings.sort()
		report["worlds"].append({"world": title, "walked_m": traveled, "jump_height_m": peak - floor_y, "landed": game.player.is_on_floor(), "median_frame_ms": timings[90], "p95_frame_ms": timings[171], "samples": timings.size()})
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	report["movement_passed"] = ok
	var file := FileAccess.open(args[0].path_join("arrival-verification.json"), FileAccess.WRITE)
	if file == null:
		printerr("Cannot write capture report")
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	# Release the environment before the render loop ends so renderer cleanup runs.
	game.world_environment.environment = null
	game.free()
	for frame in range(8):
		await process_frame
		await RenderingServer.frame_post_draw
	print(JSON.stringify(report))
	quit(0 if ok else 1)
