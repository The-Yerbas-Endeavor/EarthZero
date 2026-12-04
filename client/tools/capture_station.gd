extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	root.size = Vector2i(1440,900)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process_unhandled_input(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for child in game.get_children():
		if child is CanvasLayer: child.visible = false
	for node in game.world_root.get_children():
		if node is Label3D: node.visible = false
	for frame in range(90): await physics_frame
	game.set_physics_process(false)
	game.avatar.reset_pose()
	var camera := Camera3D.new()
	game.add_child(camera)
	camera.current = true
	camera.fov = 70
	var report := {"godot":Engine.get_version_info()["string"],"gpu":RenderingServer.get_video_adapter_name(),"resolution":"1440x900","renderer":RenderingServer.get_current_rendering_method(),"views":[]}
	var views := [["concourse",Vector3(0,2.4,6),Vector3(0,6,-20)], ["vault",Vector3(-8,3,5),Vector3(4,9,-13)], ["portal-bays",Vector3(5,2.4,-7),Vector3(-15,3,-18)], ["clock",Vector3(7,2.2,-1),Vector3(0,4,9)]]
	for view in views:
		camera.position = view[1]
		camera.look_at(view[2])
		for frame in range(30): await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(args[0].path_join(view[0]+".png"))
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var timings: Array[float] = []
		var previous := Time.get_ticks_usec()
		for frame in range(180):
			await process_frame
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			timings.append((now-previous)/1000.0)
			previous = now
		timings.sort()
		report["views"].append({"name":view[0],"median_ms":timings[90],"p95_ms":timings[171],"samples":180,"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)})
	var file := FileAccess.open(args[0].path_join("station-verification.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	file.close()
	print(JSON.stringify(report))
	game.free()
	quit()
