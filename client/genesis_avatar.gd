extends Node3D
## Trusted bundled skinned human. Does not change the player's physics or identity.
const MODEL_PATH = "res://art/avatar/explorer.glb"
var model: Node3D
var skeleton: Skeleton3D
var animation_player: AnimationPlayer
var gait := 0.0
var pose_state := "idle"
var ready_for_animation := false

func _ready() -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(MODEL_PATH, state) != OK:
		push_error("Bundled explorer could not be decoded")
		return
	model = document.generate_scene(state)
	if model == null:
		push_error("Bundled explorer scene is unavailable")
		return
	add_child(model)
	# Asset feet are at Y=0, facing +Z; controller center is 1 m above ground.
	model.position.y = -1.0
	model.rotation.y = PI
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	animation_player = model.find_children("*", "AnimationPlayer", true, false)[0]
	animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for clip in ["idle", "walk"]:
		if not animation_player.has_animation(clip):
			push_error("Bundled explorer missing clip: " + clip)
			return
		animation_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	ready_for_animation = true
	reset_pose()

func animate_motion(delta: float, velocity: Vector3, grounded: bool) -> void:
	if not ready_for_animation:
		return
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), minf(delta * 14.0, 1.0))
	var next := "airborne" if not grounded else ("run" if speed > 5.0 else ("walk" if speed > 0.1 else "idle"))
	gait = lerpf(gait, clampf(speed / 4.0, 0.0, 1.0) if grounded else 0.0, minf(delta * 10.0, 1.0))
	if next != pose_state:
		pose_state = next
		if pose_state == "airborne":
			animation_player.pause()
		else:
			animation_player.play("idle" if pose_state == "idle" else "walk", 0.18)
	if grounded:
		# Temporary sprint adaptation; a dedicated running capture is still needed.
		animation_player.speed_scale = 1.0 if pose_state == "idle" else clampf(speed / 2.6, 0.65, 2.2)
		animation_player.advance(delta)

func reset_pose() -> void:
	gait = 0.0
	pose_state = "idle"
	if ready_for_animation:
		skeleton.reset_bone_poses()
		animation_player.speed_scale = 1.0
		animation_player.play("idle", 0.0)
		animation_player.seek(0.0, true)
		animation_player.advance(0.0)
