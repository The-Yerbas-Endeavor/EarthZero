extends AcceptDialog
signal destination_requested(id: String)
var choices: ItemList
var status: Label
var enter_button: Button

func _ready() -> void:
	title = "Universal Gateway"
	ok_button_text = "Cancel"
	var layout := VBoxContainer.new()
	add_child(layout)
	var hint := Label.new()
	hint.text = "Select a destination. D-pad / arrows to browse, Cross / A / Enter to travel."
	layout.add_child(hint)
	choices = ItemList.new()
	choices.custom_minimum_size = Vector2(600,240)
	layout.add_child(choices)
	enter_button = Button.new()
	enter_button.text = "Travel to selected world"
	layout.add_child(enter_button)
	enter_button.pressed.connect(enter_selection)
	choices.item_activated.connect(func(_index): enter_selection())
	status = Label.new()
	layout.add_child(status)

func refresh(destinations: Array, preferred: String) -> void:
	choices.clear()
	var selected := -1
	for entry in destinations:
		var index := choices.add_item(entry["name"] + " — " + entry["source"])
		choices.set_item_metadata(index, entry["world_id"])
		if entry["world_id"] == preferred:
			selected = index
	if choices.item_count > 0:
		choices.select(maxi(selected, 0))
		enter_button.disabled = false
	else:
		enter_button.disabled = true
	status.text = "Saved worlds are private local destinations."

func enter_selection() -> void:
	var selected := choices.get_selected_items()
	if not selected.is_empty():
		destination_requested.emit(str(choices.get_item_metadata(selected[0])))

func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventJoypadButton or not event.pressed:
		return
	if event.button_index == JOY_BUTTON_A:
		get_viewport().set_input_as_handled()
		enter_selection()
	elif event.button_index == JOY_BUTTON_B:
		get_viewport().set_input_as_handled()
		hide()
	elif event.button_index == JOY_BUTTON_DPAD_UP or event.button_index == JOY_BUTTON_DPAD_DOWN:
		get_viewport().set_input_as_handled()
		if choices.item_count > 0:
			var selected := choices.get_selected_items()
			var current := selected[0] if not selected.is_empty() else 0
			var step := -1 if event.button_index == JOY_BUTTON_DPAD_UP else 1
			choices.select(clampi(current + step, 0, choices.item_count - 1))
			choices.ensure_current_is_visible()
