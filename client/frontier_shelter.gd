extends Node3D
## Small isolated Frontier maintenance shelter; durable state supplied by game.
const WORLD = "00000000-0000-4000-8000-000000000003"
const SWITCH = Vector3(-10,1,-18)
const DOOR = preload("res://interactive_door.gd")
var door: Node3D
var switch_indicator: MeshInstance3D

func block(at: Vector3, size: Vector3, color: Color, solid: bool = true) -> MeshInstance3D:
	var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
	add_child(holder)
	holder.position = at
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.25
	material.roughness = 0.55
	instance.material_override = material
	holder.add_child(instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		holder.add_child(collision)
	return instance

func build(opened: bool) -> void:
	# Detached from the existing solid station and mission targets.
	var wall := Color("79858a")
	block(Vector3(-13,1.5,-22),Vector3(0.3,3,6),wall)
	block(Vector3(-7,1.5,-22),Vector3(0.3,3,6),wall)
	block(Vector3(-10,1.5,-25),Vector3(6,3,0.3),wall)
	block(Vector3(-11.95,1.5,-19),Vector3(2.1,3,0.3),wall)
	block(Vector3(-8.05,1.5,-19),Vector3(2.1,3,0.3),wall)
	block(Vector3(-10,3.25,-22),Vector3(6.3,0.5,6.3),wall)
	door = DOOR.new()
	add_child(door)
	door.build(Vector3(-10,0,-19))
	door.set_open(opened)
	block(SWITCH+Vector3(-1.5,-0.5,0),Vector3(0.35,1,0.35),Color("303c42"))
	switch_indicator = block(SWITCH+Vector3(-1.5,0.1,0),Vector3(0.35,0.2,0.35),Color.WHITE,false)
	update_indicator()
	var label := Label3D.new()
	label.text = "Maintenance shelter — door control"
	label.position = SWITCH+Vector3(0,1.4,0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.005
	add_child(label)

func update_indicator() -> void:
	var material: StandardMaterial3D = switch_indicator.material_override
	material.albedo_color = Color("45bd86") if door.opened else Color("c76b45")
	material.emission_enabled = true
	material.emission = material.albedo_color
	material.emission_energy_multiplier = 0.4

func nearby(world_id: String, player_position: Vector3) -> Dictionary:
	if world_id != WORLD or not is_instance_valid(door):
		return {}
	# Controls on both sides of doorway prevent trapping the player inside.
	if minf(player_position.distance_to(SWITCH),player_position.distance_to(Vector3(-10,1,-21))) > 3.0:
		return {}
	return {"name":"Close shelter door" if door.opened else "Open shelter door"}

func interact(world_id: String, player_position: Vector3, state: RefCounted) -> String:
	if nearby(world_id,player_position).is_empty():
		return ""
	if door.opened and not door.can_close(player_position):
		return "Doorway occupied. Move clear before closing."
	var next: bool = not door.opened
	if not state.save_door(next):
		return "Door state could not be saved. Door unchanged."
	door.set_open(next)
	update_indicator()
	return "Shelter door opened." if door.opened else "Shelter door closed."
