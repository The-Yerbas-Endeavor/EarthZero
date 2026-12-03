extends AcceptDialog
signal save_requested(title: String)
signal open_requested(id: String)
signal package_import_requested(path: String)
signal package_export_requested(id: String, path: String, license_id: String)
var license_choice: OptionButton
var rights: CheckBox
var export_picker: FileDialog
var import_picker: FileDialog
var export_id := ""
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
	license_choice = OptionButton.new()
	for license_id in ["CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"]:
		license_choice.add_item(license_id)
	layout.add_child(license_choice)
	rights = CheckBox.new()
	rights.text = "I have permission to share this world under the selected license."
	layout.add_child(rights)
	var export_button := Button.new()
	export_button.text = "Export selected world (.ezw)"
	layout.add_child(export_button)
	export_button.pressed.connect(export_selection)
	var import_button := Button.new()
	import_button.text = "Import world package (.ezw)"
	layout.add_child(import_button)
	import_button.pressed.connect(func(): import_picker.popup_centered_ratio(0.7))
	export_picker = FileDialog.new()
	export_picker.access = FileDialog.ACCESS_FILESYSTEM
	export_picker.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	export_picker.filters = PackedStringArray(["*.ezw ; Earth Zero world"])
	add_child(export_picker)
	export_picker.file_selected.connect(func(path): package_export_requested.emit(export_id, path, license_choice.get_item_text(license_choice.selected)))
	import_picker = FileDialog.new()
	import_picker.access = FileDialog.ACCESS_FILESYSTEM
	import_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	import_picker.filters = PackedStringArray(["*.ezw ; Earth Zero world"])
	add_child(import_picker)
	import_picker.file_selected.connect(func(path): package_import_requested.emit(path))
	status = Label.new()
	layout.add_child(status)

func refresh(records: Array, can_save: bool) -> void:
	items.clear()
	rights.button_pressed = false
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

func export_selection() -> void:
	var selected := items.get_selected_items()
	if selected.is_empty() or not rights.button_pressed:
		status.text = "Select a world and confirm sharing rights first."
		return
	export_id = str(items.get_item_metadata(selected[0]))
	export_picker.current_file = export_id + ".ezw"
	export_picker.popup_centered_ratio(0.7)
