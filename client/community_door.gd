extends Node3D
## Fixed-size physical door, with a bounded reviewed mechanism.
const Door = preload("res://interactive_door.gd")
var mechanism: Node3D
var sign: Label3D
var title := ""
var active := false

func build(entry: Dictionary) -> void:
	title = entry["name"]
	var p: Array = entry["position"]
	position = Vector3(p[0],p[1],p[2])
	mechanism = Door.new()
	add_child(mechanism)
	# Interaction position is at player waist height; door origin is floor height.
	mechanism.build(Vector3(0,-1,0))
	sign = Label3D.new()
	sign.position = Vector3(0,1.8,0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.pixel_size = 0.005
	add_child(sign)
	active = entry["initial_on"]
	refresh()

func refresh() -> void:
	mechanism.set_open(active)
	sign.text = title + (" — OPEN" if active else " — CLOSED")

func can_toggle(player_position: Vector3) -> bool:
	# Both directions move a solid panel, so guard the entire sweep.
	return mechanism.can_close(player_position)

func toggle() -> String:
	active = not active
	refresh()
	return title + (" opened." if active else " closed.")
