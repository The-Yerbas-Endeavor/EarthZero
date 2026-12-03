extends AcceptDialog
const Brief = preload("res://creation_brief.gd")
var objective: TextEdit
var status: Label
var picker: FileDialog

func _ready() -> void:
	title = "Creation Laboratory"
	ok_button_text = "Close"
	var layout := VBoxContainer.new()
	add_child(layout)
	var hint := Label.new()
	hint.text = "Describe a world for your own AI to create. No AI connection required."
	layout.add_child(hint)
	objective = TextEdit.new()
	objective.custom_minimum_size = Vector2(520,140)
	objective.placeholder_text = "Example: A peaceful mountain observatory..."
	layout.add_child(objective)
	var export_button := Button.new()
	export_button.text = "Export AI development brief"
	layout.add_child(export_button)
	status = Label.new()
	layout.add_child(status)
	picker = FileDialog.new()
	picker.access = FileDialog.ACCESS_FILESYSTEM
	picker.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	picker.filters = PackedStringArray(["*.json ; JSON brief"])
	add_child(picker)
	export_button.pressed.connect(select_path)
	picker.file_selected.connect(write_brief)

func select_path() -> void:
	if Brief.new().make(objective.text).is_empty():
		status.text = "Enter an objective of 1–1000 characters."
		return
	picker.current_file = "earth-zero-brief.json"
	picker.popup_centered_ratio(0.7)

func write_brief(path: String) -> void:
	if Brief.new().export_brief(objective.text, path):
		status.text = "Brief saved. Share it manually with your chosen AI."
	else:
		status.text = "Export failed."
