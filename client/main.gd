extends Node3D

var player: CharacterBody3D
var pivot: Node3D
var arm: SpringArm3D
var pitch := -0.25
var spawn := Vector3(0,2,0)
var interactions: Array = []
var prompt: Label
var message: Label
var message_time := 0.0
const Registry = preload("res://capability_registry.gd")
var registry = Registry.new()
const Catalog = preload("res://world_catalog.gd")
var catalog = Catalog.new()
var world_root: Node3D
var world_id := ""
var world_title: Label
var creation_panel: AcceptDialog
const Importer = preload("res://scene_importer.gd")
var profile = preload("res://player_profile.gd").new()

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.65, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.65
	add_child(env)
	if not travel(Catalog.EARTH):
		push_error("Founding scene invalid; refusing to load")
		get_tree().quit(1)
		return
	player = CharacterBody3D.new()
	add_child(player)
	player.position = spawn
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	player.add_child(shape)
	var visual := MeshInstance3D.new()
	visual.mesh = CapsuleMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1,0.65,0.85)
	visual.material_override = material
	player.add_child(visual)
	pivot = Node3D.new()
	player.add_child(pivot)
	pivot.position.y = 0.6
	arm = SpringArm3D.new()
	arm.spring_length = 5.0
	arm.rotation.x = pitch
	arm.add_excluded_object(player.get_rid())
	pivot.add_child(arm)
	var camera := Camera3D.new()
	arm.add_child(camera)
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var label := Label.new()
	label.text = "GENESIS | WASD move • Shift run • Space jump • Esc release mouse • E interact"
	if profile.load_or_create():
		label.text += "\n%s | EZ-ID: %s" % [profile.data["display_name"], profile.data["player_id"]]
	else:
		label.text += "\nProfile unavailable: " + profile.error_message
		push_error(profile.error_message)
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(label)
	label.position = Vector2(16,16)
	prompt = Label.new()
	ui.add_child(prompt)
	prompt.position = Vector2(16,72)
	message = Label.new()
	ui.add_child(message)
	message.position = Vector2(16,102)
	world_title = Label.new()
	ui.add_child(world_title)
	world_title.position = Vector2(16,132)
	world_title.text = "World: " + catalog.WORLDS[world_id]["name"]
	creation_panel = preload("res://creation_panel.gd").new()
	ui.add_child(creation_panel)
	creation_panel.preview_requested.connect(preview_file)

func travel(id: String) -> bool:
	var next := catalog.prepare(id)
	if next.is_empty():
		return false
	return activate_world(id, next)

func activate_world(id: String, next: Dictionary) -> bool:
	var old_root := world_root
	world_root = next["root"]
	add_child(world_root)
	if is_instance_valid(old_root):
		remove_child(old_root)
		old_root.queue_free()
	world_id = id
	spawn = next["spawn"]
	interactions = next["interactions"]
	if is_instance_valid(player):
		player.position = spawn
		player.velocity = Vector3.ZERO
	if is_instance_valid(world_title):
		world_title.text = "World: " + next["name"] + (" | F6 return" if id == Catalog.SANDBOX else "")
	return true

func preview_file(path: String) -> void:
	if preview_scene(Importer.new().read(path)):
		creation_panel.hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		message.text = "Private preview — press F6 to return to Earth Zero."
		message_time = 6.0
	else:
		creation_panel.status.text = "Rejected: invalid scene or unsafe spawn."

func preview_scene(scene: Dictionary) -> bool:
	# Recheck even callers that bypass the file picker.
	var validated := Importer.new().parse_bytes(JSON.stringify(scene).to_utf8_buffer())
	if validated.is_empty():
		return false
	var next := catalog.prepare_scene(validated, "Sandbox (private preview)")
	if next.is_empty():
		return false
	return activate_world(Catalog.SANDBOX, next)

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(player):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F6 and world_id == Catalog.SANDBOX:
		if travel(Catalog.EARTH):
			message.text = "Returned to Earth Zero."
			message_time = 6.0
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var target := registry.nearest(interactions, player.position)
		if not target.is_empty():
			if world_id == Catalog.EARTH and target["name"] == "Creation Laboratory" and target["capability"] == "interaction.message":
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				creation_panel.popup_centered()
			elif target["capability"] == "gateway.travel":
				if travel(target["destination"]):
					message.text = "Arrived: " + catalog.WORLDS[world_id]["name"]
				else:
					message.text = "Travel failed. Your current world is unchanged."
			else:
				message.text = target["message"]
			message_time = 6.0
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and not creation_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pivot.rotate_y(-event.relative.x * 0.003)
		pitch = clampf(pitch - event.relative.y * 0.003, -1.2, 0.6)
		arm.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var direction := Vector3.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		direction.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		direction.z = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	direction = (pivot.basis * direction).normalized()
	var speed := 8.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 4.0
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_physical_key_pressed(KEY_SPACE):
		player.velocity.y = 5.0
	player.move_and_slide()
	var target := registry.nearest(interactions, player.position)
	prompt.text = "" if target.is_empty() else "Press E — " + target["name"]
	message_time = maxf(0.0, message_time - delta)
	if message_time == 0.0:
		message.text = ""
	if player.position.y < -15:
		player.position = spawn
		player.velocity = Vector3.ZERO
