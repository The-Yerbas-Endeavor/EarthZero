extends AcceptDialog
const GLB = preload("res://static_glb.gd")
const Store = preload("res://asset_store.gd")
var store = Store.new()
var profile: Dictionary = {}
var items: ItemList
var status: Label
var name_field: LineEdit
var picker: FileDialog
var viewport: SubViewport
var model_root: Node3D
var camera: Camera3D
var angle := 0.0

func _ready() -> void:
	title = "Universal Library — Private assets"
	ok_button_text = "Close"
	var layout := VBoxContainer.new()
	add_child(layout)
	name_field = LineEdit.new()
	name_field.placeholder_text = "Asset name (optional)"
	name_field.max_length = 80
	layout.add_child(name_field)
	var button := Button.new()
	button.text = "Import GLB"
	layout.add_child(button)
	items = ItemList.new()
	items.custom_minimum_size = Vector2(620,120)
	layout.add_child(items)
	var container := SubViewportContainer.new()
	container.custom_minimum_size = Vector2(620,260)
	container.stretch = true
	layout.add_child(container)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	container.add_child(viewport)
	model_root = Node3D.new()
	viewport.add_child(model_root)
	camera = Camera3D.new()
	viewport.add_child(camera)
	camera.current = true
	camera.position = Vector3(0,0,4)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35,-30,0)
	viewport.add_child(light)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.16,0.19,0.23)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = 0.7
	viewport.add_child(environment)
	var rotate := Button.new()
	rotate.text = "Rotate preview"
	layout.add_child(rotate)
	rotate.pressed.connect(func(): model_root.rotate_y(PI / 4.0))
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status)
	picker = FileDialog.new()
	picker.access = FileDialog.ACCESS_FILESYSTEM
	picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	picker.filters = PackedStringArray(["*.glb ; Static GLB asset"])
	add_child(picker)
	button.pressed.connect(func(): picker.popup_centered_ratio(0.7))
	picker.file_selected.connect(import_path)
	items.item_selected.connect(select_item)

func refresh() -> void:
	clear_preview()
	items.clear()
	for record in store.list_assets():
		var index := items.add_item(record["name"])
		items.set_item_metadata(index,record["asset_id"])
	status.text = "Private assets. Import only files you have permission to use."

func clear_preview() -> void:
	for child in model_root.get_children():
		model_root.remove_child(child)
		child.queue_free()
	model_root.rotation = Vector3.ZERO

func import_path(path: String) -> void:
	var label := name_field.text.strip_edges()
	if label.is_empty():
		label = path.get_file().get_basename().left(80)
	var id: String = store.import_file(label,path,profile)
	if id.is_empty():
		status.text = "Import rejected: unsupported GLB, invalid identity or storage unavailable."
		return
	refresh()
	for i in range(items.item_count):
		if items.get_item_metadata(i) == id:
			items.select(i)
			select_item(i)
			break

func select_item(index: int) -> void:
	clear_preview()
	var entry: Dictionary = store.read_asset(str(items.get_item_metadata(index)))
	if entry.is_empty():
		status.text = "Asset unavailable or invalid."
		return
	var model: MeshInstance3D = GLB.new().build(entry["validated"])
	if model == null or model.mesh == null:
		if model != null:
			model.free()
		status.text = "Preview unavailable."
		return
	var bounds := model.mesh.get_aabb()
	var extent := maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	var factor := 1.8 / maxf(extent,0.00001)
	model.scale = Vector3.ONE * factor
	model.position = -bounds.get_center() * factor
	model_root.add_child(model)
	model_root.rotation_degrees = Vector3(-15,25,0)
	status.text = "%s | %s triangles | %s" % [entry["record"]["name"],entry["validated"]["triangles"],entry["record"]["asset_id"]]
