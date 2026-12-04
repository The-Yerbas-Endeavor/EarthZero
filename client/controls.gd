extends RefCounted
## Runtime bindings, shared by all worlds. Godot standardized controller indices.
static func action(id: String, key: int = 0, button: int = -1, axis: int = -1, sign_value: float = 0.0) -> void:
	if InputMap.has_action(id):
		return
	InputMap.add_action(id, 0.2)
	if key != 0:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(id, event)
	if button >= 0:
		var event := InputEventJoypadButton.new()
		event.device = -1
		event.button_index = button
		InputMap.action_add_event(id, event)
	if axis >= 0:
		var event := InputEventJoypadMotion.new()
		event.device = -1
		event.axis = axis
		event.axis_value = sign_value
		InputMap.action_add_event(id, event)

## Add explicit controller GUI bindings without replacing Godot's keyboard defaults.
static func ui_button(id: String, button: int) -> void:
	if not InputMap.has_action(id):
		InputMap.add_action(id)
	var event := InputEventJoypadButton.new()
	event.device = -1
	event.button_index = button
	if not InputMap.action_has_event(id,event):
		InputMap.action_add_event(id,event)

static func ui_axis(id: String, axis: int, direction: float) -> void:
	if not InputMap.has_action(id):
		InputMap.add_action(id,0.5)
	var event := InputEventJoypadMotion.new()
	event.device = -1
	event.axis = axis
	event.axis_value = direction
	if not InputMap.action_has_event(id,event):
		InputMap.action_add_event(id,event)

static func setup() -> void:
	ui_button("ui_up",JOY_BUTTON_DPAD_UP)
	ui_button("ui_down",JOY_BUTTON_DPAD_DOWN)
	ui_button("ui_left",JOY_BUTTON_DPAD_LEFT)
	ui_button("ui_right",JOY_BUTTON_DPAD_RIGHT)
	ui_button("ui_accept",JOY_BUTTON_A)
	ui_button("ui_cancel",JOY_BUTTON_B)
	ui_axis("ui_up",JOY_AXIS_LEFT_Y,-1.0)
	ui_axis("ui_down",JOY_AXIS_LEFT_Y,1.0)
	ui_axis("ui_left",JOY_AXIS_LEFT_X,-1.0)
	ui_axis("ui_right",JOY_AXIS_LEFT_X,1.0)
	action("ez_left", KEY_A, -1, JOY_AXIS_LEFT_X, -1.0)
	action("ez_right", KEY_D, -1, JOY_AXIS_LEFT_X, 1.0)
	action("ez_forward", KEY_W, -1, JOY_AXIS_LEFT_Y, -1.0)
	action("ez_back", KEY_S, -1, JOY_AXIS_LEFT_Y, 1.0)
	action("ez_look_left", 0, -1, JOY_AXIS_RIGHT_X, -1.0)
	action("ez_look_right", 0, -1, JOY_AXIS_RIGHT_X, 1.0)
	action("ez_look_up", 0, -1, JOY_AXIS_RIGHT_Y, -1.0)
	action("ez_look_down", 0, -1, JOY_AXIS_RIGHT_Y, 1.0)
	action("ez_jump", KEY_SPACE, JOY_BUTTON_A)
	action("ez_interact", KEY_E, JOY_BUTTON_X)
	action("ez_sprint", KEY_SHIFT, JOY_BUTTON_LEFT_STICK)
	action("ez_library", KEY_F7, JOY_BUTTON_Y)
	action("ez_return", KEY_F6)
	action("ez_menu", 0, JOY_BUTTON_START)
