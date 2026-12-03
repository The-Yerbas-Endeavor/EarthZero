extends SceneTree
const Avatar = preload("res://genesis_avatar.gd")
const Catalog = preload("res://world_catalog.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var avatar = game.avatar
	var player = game.player
	var identity: Dictionary = game.profile.data.duplicate(true)
	var ok: bool = avatar != null and avatar.get_parent() == player and player.get_child(0) is CollisionShape3D
	avatar.animate_motion(0.1, Vector3(0,0,-4), true)
	ok = ok and avatar.pose_state == "walk" and avatar.gait > 0.0 and avatar.left_leg.rotation.x != 0.0
	avatar.animate_motion(0.1, Vector3(8,0,0), true)
	ok = ok and avatar.pose_state == "run"
	avatar.animate_motion(0.1, Vector3(0,5,0), false)
	ok = ok and avatar.pose_state == "airborne"
	ok = ok and game.travel(Catalog.FRONTIER) and game.avatar == avatar and game.player == player and game.profile.data == identity
	ok = ok and avatar.pose_state == "idle" and avatar.gait == 0.0
	if ok:
		print("Avatar animation and world travel tests passed")
	quit(0 if ok else 1)
