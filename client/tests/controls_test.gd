extends SceneTree
const Controls = preload("res://controls.gd")
func _initialize() -> void:
	Controls.setup()
	Controls.setup()
	for id in ["ez_left","ez_right","ez_forward","ez_back","ez_look_left","ez_look_right","ez_look_up","ez_look_down","ez_jump","ez_interact","ez_sprint","ez_library","ez_menu","ez_return"]:
		if not InputMap.has_action(id) or InputMap.action_get_events(id).is_empty():
			quit(1)
			return
	var jump := InputEventJoypadButton.new()
	jump.device = 0
	jump.button_index = JOY_BUTTON_A
	jump.pressed = true
	if not InputMap.event_is_action(jump, "ez_jump"):
		quit(1)
		return
	Input.action_press("ez_right", 0.5)
	var movement := Input.get_vector("ez_left","ez_right","ez_forward","ez_back")
	Input.action_release("ez_right")
	if movement.x <= 0.0 or movement.x >= 1.0:
		quit(1)
		return
	print("Controller action mapping tests passed")
	quit(0)
