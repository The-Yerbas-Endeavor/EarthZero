extends Node3D
## Trusted bundled puzzle. Relay facts are durable; completion is derived.
const WORLD = "00000000-0000-4000-8000-000000000003"
const POSITIONS = [Vector3(7,1,-3),Vector3(11,1,-3),Vector3(15,1,-3)]
const NAMES = ["A","B","C"]
var lamps: Array[MeshInstance3D] = []
var signs: Array[Label3D] = []
var status: Label3D
var beacon: OmniLight3D

func build(state: RefCounted) -> void:
	for i in range(3):
		var at: Vector3 = POSITIONS[i]
		var pedestal := StaticBody3D.new()
		pedestal.position = at + Vector3(0,-0.5,0)
		add_child(pedestal)
		var body := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.55,1,0.55)
		body.mesh = box
		pedestal.add_child(body)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		pedestal.add_child(collision)
		var lamp := MeshInstance3D.new()
		var lens := BoxMesh.new()
		lens.size = Vector3(0.4,0.15,0.4)
		lamp.mesh = lens
		lamp.position = at + Vector3(0,0.1,0)
		lamp.material_override = StandardMaterial3D.new()
		add_child(lamp)
		lamps.append(lamp)
		var sign := Label3D.new()
		sign.position = at + Vector3(0,0.7,0)
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign.pixel_size = 0.005
		add_child(sign)
		signs.append(sign)
	status = Label3D.new()
	status.position = Vector3(11,2.5,-3)
	status.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status.pixel_size = 0.005
	add_child(status)
	beacon = OmniLight3D.new()
	beacon.position = Vector3(11,2,-3)
	beacon.light_color = Color("72e7b1")
	beacon.omni_range = 5.0
	add_child(beacon)
	refresh(state)

func refresh(state: RefCounted) -> void:
	for i in range(3):
		var active: bool = state.relay_on(i)
		var mat: StandardMaterial3D = lamps[i].material_override
		mat.albedo_color = Color("45bd86") if active else Color("c76b45")
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		signs[i].text = "Relay %s: %s" % [NAMES[i],"ON" if active else "OFF"]
	status.text = "Auxiliary power restored" if state.power_online() else "Restore all three relays\nA toggles A • B toggles A/B • C toggles B/C"
	beacon.visible = state.power_online()

func nearby(world_id: String, position: Vector3) -> Dictionary:
	if world_id != WORLD:
		return {}
	var best := -1
	var distance := 2.5
	for i in range(3):
		var d: float = position.distance_to(POSITIONS[i])
		if d <= distance:
			best = i
			distance = d
	return {} if best < 0 else {"index":best,"name":"Power relay " + NAMES[best]}

func interact(world_id: String, position: Vector3, state: RefCounted) -> String:
	var target := nearby(world_id,position)
	if target.is_empty():
		return ""
	if state.power_online():
		return "Auxiliary power is online."
	if not state.toggle_relay(target["index"]):
		return "Relay change could not be saved. State unchanged."
	refresh(state)
	return "Auxiliary power restored!" if state.power_online() else "Relay network updated."
