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
	var identity: Dictionary = game.profile.data.duplicate(true)
	game.library.directory = "user://jump-capture-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var private_id: String = game.library.save_world("Portal Test Garden",load("res://creation_brief.gd").new().make("Garden")["example"],identity)
	game.refresh_station()
	var report := {"godot":Engine.get_version_info()["string"],"gpu":RenderingServer.get_video_adapter_name(),"crossings":[]}
	var ok := true
	var routes := [
		{"title":"departure","expected":game.Catalog.FRONTIER,"position":Vector3(0,2,-20.2),"yaw":0.0},
		{"title":"return","expected":game.Catalog.EARTH,"position":Vector3(0,2,3.2),"yaw":PI},
		{"title":"private-bay","expected":private_id,"position":Vector3(-12.2,2,-18),"yaw":PI/2}
	]
	for route in routes:
		var expected: String = route["expected"]
		game.player.position = route["position"]
		game.player.velocity = Vector3.ZERO
		game.pivot.rotation.y = route["yaw"]
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		for frame in range(90): await physics_frame
		ok = game.player.is_on_floor() and ok
		await RenderingServer.frame_post_draw
		var title: String = route["title"]
		root.get_texture().get_image().save_png(args[0].path_join(title+"-ready.png"))
		Input.action_press("ez_forward")
		Input.action_press("ez_jump")
		await physics_frame
		await physics_frame
		Input.action_release("ez_jump")
		var frames := 0
		while game.world_id != expected and frames < 120:
			await physics_frame
			frames += 1
			if frames == 20:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(args[0].path_join(title+"-jump.png"))
		Input.action_release("ez_forward")
		var passed: bool = game.world_id == expected and not game.gateway_panel.visible and game.profile.data == identity
		ok = passed and ok
		report["crossings"].append({"route":title,"passed":passed,"frames":frames,"chooser_visible":game.gateway_panel.visible})
		for frame in range(60): await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(args[0].path_join(title+"-arrived.png"))
		if not passed: break
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.library.directory.path_join(private_id+".json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.library.directory))
	report["passed"] = ok
	var file := FileAccess.open(args[0].path_join("jump-verification.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	file.close()
	print(JSON.stringify(report))
	game.free()
	quit(0 if ok else 1)
