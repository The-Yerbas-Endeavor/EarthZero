extends SceneTree
const Ring = preload("res://circular_portal.gd")
func _initialize() -> void: call_deferred("run")
func check(value: bool, label: String) -> bool:
	if not value: printerr("Jump portal: "+label)
	return value
func run() -> void:
	var ring := Ring.new()
	ring.build(2.1,"Test","target")
	root.add_child(ring)
	var ok := check(ring.crossed(Vector3(0,0,1),Vector3(0,0,-1)),"swept crossing")
	ok = check(ring.crossed(Vector3(0,0,-1),Vector3(0,0,1)),"two-sided entry") and ok
	ok = check(not ring.crossed(Vector3(0,0,2),Vector3(0,0,1)),"approach is not entry") and ok
	ok = check(not ring.crossed(Vector3(-1,0,0.1),Vector3(1,0,0.1)),"parallel motion") and ok
	ok = check(not ring.crossed(Vector3(1.9,0,1),Vector3(1.9,0,-1)),"capsule rim clearance") and ok
	ok = check(not ring.crossed(Vector3(0,1.2,1),Vector3(0,1.2,-1)),"head and foot clearance") and ok
	ring.position = Vector3(12,3,-5)
	ring.rotation.y = PI/2
	ok = check(ring.crossed(ring.to_global(Vector3(0,0,1)),ring.to_global(Vector3(0,0,-1))),"rotated side bay") and ok
	ring.set_destination("")
	ok = check(not ring.crossed(ring.to_global(Vector3(0,0,1)),ring.to_global(Vector3(0,0,-1))),"unassigned inactive") and ok
	ring.free()
	var game = load("res://main.tscn").instantiate()
	game.progress_directory = "user://jump-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+"/"
	root.add_child(game)
	game.set_physics_process(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var identity: Dictionary = game.profile.data.duplicate(true)
	var gateway = game.world_root.get_node("LandingPortal/Ring")
	var before: Vector3 = gateway.to_global(Vector3(0,0,1))
	var after: Vector3 = gateway.to_global(Vector3(0,0,-1))
	game.portal_cooldown = 0.0
	ok = check(not game.try_jump_portal(before,after),"walking does not arm travel") and ok
	game.portal_jump_armed = true
	game.portal_cooldown = 0.5
	ok = check(not game.try_jump_portal(before,after),"arrival cooldown") and ok
	game.portal_cooldown = 0.0
	var previous_root = game.world_root
	gateway.set_destination("missing-destination")
	ok = check(game.try_jump_portal(before,after) and game.world_root == previous_root,"failed destination preserves world") and ok
	gateway.set_destination(game.Catalog.FRONTIER)
	game.portal_jump_armed = true
	game.portal_cooldown = 0.0
	ok = check(game.try_jump_portal(before,after) and game.world_id == game.Catalog.FRONTIER,"direct travel without chooser") and ok
	ok = check(not game.gateway_panel.visible and not game.portal_jump_armed and game.portal_cooldown > 0,"no dialog and no bounce") and ok
	ok = check(game.profile.data == identity,"identity preserved") and ok
	game.free()
	if ok: print("Swept jump entry, capsule clearance, rotation, inactive gates, failure safety and direct travel passed")
	quit(0 if ok else 1)
