extends AcceptDialog
signal save_requested(title: String)
signal open_requested(id: String)
var name_field: LineEdit
var save_button: Button
var items: ItemList
var status: Label

func _ready() -> void:
	title = "Universal Library — Private worlds"
	ok_button_text = "Close"
	var layout := VBoxContainer.new()
	add_child(layout)
	name_field = LineEdit.new()
	name_field.placeholder_text = "Name your current Sandbox creation"
	name_field.max_length = 80
	layout.add_child(name_field)
	save_button = Button.new()
	save_button.text = "Save current preview as a new world"
	layout.add_child(save_button)
	save_button.pressed.connect(func(): save_requested.emit(name_field.text))
	items = ItemList.new()
	items.custom_minimum_size = Vector2(560,200)
	layout.add_child(items)
	var open_button := Button.new()
	open_button.text = "Explore selected saved world"
	layout.add_child(open_button)
	open_button.pressed.connect(open_selection)
	status = Label.new()
	layout.add_child(status)

func refresh(records: Array, can_save: bool) -> void:
	items.clear()
	for record in records:
		var index := items.add_item(record["name"] + " | " + record["world_id"])
		items.set_item_metadata(index, record["world_id"])
	save_button.disabled = not can_save
	name_field.editable = can_save
	status.text = "Private local worlds. Attribution identifies the importer, not proven authorship."

func open_selection() -> void:
	var selected := items.get_selected_items()
	if not selected.is_empty():
		open_requested.emit(str(items.get_item_metadata(selected[0])))
