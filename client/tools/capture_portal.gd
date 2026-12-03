extends SceneTree
## Real runtime views; no offline renderer or image compositing.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or DisplayServer.get_name() == "headless":
		printerr("Desktop and absolute output directory required")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	root.size = Vector2i(1440, 900)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for child in game.get_children():
		if child is CanvasLayer: child.visible = false
	var camera := Camera3D.new()
	game.add_child(camera)
	camera.current = true
	camera.fov = 48
	var views := [
		["landing-portal", game.Catalog.EARTH, Vector3(1.6, 2, -18.3), Vector3(7.7, 2.7, -10.0), Vector3(0, 2.5, -23)],
		["portal-detail", game.Catalog.EARTH, Vector3(1.6, 2, -18.3), Vector3(4.8, 2.0, -19.6), Vector3(3, 2.4, -23)],
		["explorer-materials", game.Catalog.EARTH, Vector3(0, 2, -20.3), Vector3(1.1, 1.65, -23.5), Vector3(0, 1.2, -20.3)],
		["explorer-face", game.Catalog.EARTH, Vector3(0, 2, -20.3), Vector3(0.38, 1.8, -21.4), Vector3(0, 1.72, -20.3)],
		["frontier-portal", game.Catalog.FRONTIER, Vector3(1, 2, 3), Vector3(-5.5, 1.8, -2.5), Vector3(0, 1.8, 6)]
	]
	var report := {"godot": Engine.get_version_info()["string"], "gpu": RenderingServer.get_video_adapter_name(), "resolution": "1440x900", "msaa": root.msaa_3d, "renderer": RenderingServer.get_current_rendering_method(), "views": []}
	for view in views:
		game.travel(view[1])
		game.player.position = view[2]
		game.avatar.rotation.y = 0
		camera.position = view[3]
		camera.look_at(view[4])
		for frame in range(75): await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(args[0].path_join(view[0] + ".png"))
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var timings: Array[float] = []
		var previous := Time.get_ticks_usec()
		for frame in range(180):
			await process_frame
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			timings.append(float(now - previous) / 1000.0)
			previous = now
		timings.sort()
		report["views"].append({"name": view[0], "median_ms": timings[90], "p95_ms": timings[171], "samples": 180, "vsync": false, "player_on_floor": game.player.is_on_floor(), "draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
	var file := FileAccess.open(args[0].path_join("portal-verification.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	print(JSON.stringify(report))
	game.free()
	quit()
