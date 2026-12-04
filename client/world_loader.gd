extends RefCounted
## Experimental bounded declarative scene subset. No external resources or scripts.
const MAX_BYTES = 131072
const MAX_BLOCKS = 256
const Registry = preload("res://capability_registry.gd")
const Mission = preload("res://community_mission.gd")
const Choice = preload("res://community_choice.gd")
const Collectible = preload("res://community_collectible.gd")
var registry = Registry.new()

func vector_ok(value: Variant, low: float, high: float) -> bool:
	if not value is Array or value.size() != 3:
		return false
	for n in value:
		if not (n is float or n is int) or not is_finite(float(n)) or n < low or n > high:
			return false
	return true

func vec(value: Array) -> Vector3:
	return Vector3(float(value[0]), float(value[1]), float(value[2]))

func validate(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var version: Variant = value.get("scene_version")
	if not (version is int or version is float):
		return false
	if version == 1:
		if value.size() != 3:
			return false
	elif version == 2 or version == 3 or version == 4 or version == 5 or version == 6 or version == 7 or version == 8 or version == 9:
		if value.size() != (5 if version == 6 or ((version == 7 or version == 8 or version == 9) and value.has("mission")) else 4):
			return false
		var interactions: Variant = value.get("interactions")
		if not interactions is Array or interactions.size() > 64:
			return false
		var choice_ids := {}
		var collectible_count := 0
		for entry in interactions:
			if not registry.validate_interaction(entry, int(version)) or not vector_ok(entry.get("position"), -100.0, 100.0):
				return false
			if entry["capability"] == "interaction.collectible":
				collectible_count += 1
				if version != 9 or collectible_count > Collectible.MAX_ITEMS or not Collectible.new().valid(entry):
					return false
			if entry.has("choice"):
				if entry["capability"] != "interaction.npc" or (version != 8 and version != 9) or not Choice.new().valid(entry["choice"]):
					return false
				var choice_id: String = entry["choice"]["choice_id"]
				if choice_ids.has(choice_id) or choice_ids.size() >= 16:
					return false
				choice_ids[choice_id] = entry["choice"]
			if entry.has("mission_dialogue") and not value.has("mission"):
				return false
		for entry in interactions:
			if entry.has("decision_dialogue"):
				if (version != 8 and version != 9) or entry["capability"] != "interaction.npc":
					return false
				var branch: Dictionary = entry["decision_dialogue"]
				var id: String = branch["choice_id"]
				if not choice_ids.has(id):
					return false
				for option_id in branch["options"]:
					if Choice.new().resolve(choice_ids[id],option_id).is_empty():
						return false
		if version == 4 or version == 5 or version == 6 or version == 7 or version == 8 or version == 9:
			var objects := {}
			var controlled := {}
			for entry in interactions:
				if entry.has("object_id"):
					if objects.has(entry["object_id"]):
						return false
					objects[entry["object_id"]] = entry
			for entry in interactions:
				if entry.has("target_id"):
					var target: String = entry["target_id"]
					if not objects.has(target) or (version == 4 and controlled.has(target)):
						return false
					if objects[target]["capability"] != "interaction.door":
						return false
					if not controlled.has(target):
						controlled[target] = []
					controlled[target].append(entry["initial_on"])
					if controlled[target].size() > 8:
						return false
			for target in controlled:
				var all_on := true
				for initial in controlled[target]:
					all_on = all_on and initial
				if objects[target]["initial_on"] != all_on:
					return false
			if (version == 6 or ((version == 7 or version == 8 or version == 9) and value.has("mission"))) and not Mission.new().valid(value.get("mission"),objects,choice_ids):
				return false
		# Never spawn or respawn inside either possible panel position or its sweep.
		if not vector_ok(value.get("spawn"), -100.0, 100.0):
			return false
		var spawn := vec(value["spawn"])
		for entry in interactions:
			if entry["capability"] == "interaction.door":
				var offset := spawn - vec(entry["position"])
				if absf(offset.x) <= 2.0 and absf(offset.z) <= 1.0 and offset.y >= -2.0 and offset.y <= 5.0:
					return false
	else:
		return false
	if not vector_ok(value.get("spawn"), -100.0, 100.0):
		return false
	var entries: Variant = value.get("blocks")
	if not entries is Array or entries.is_empty() or entries.size() > MAX_BLOCKS:
		return false
	for entry in entries:
		if not entry is Dictionary or entry.size() != 4:
			return false
		if not vector_ok(entry.get("position"), -100.0, 100.0) or not vector_ok(entry.get("size"), 0.05, 100.0) or not vector_ok(entry.get("color"), 0.0, 1.0):
			return false
		var label: Variant = entry.get("label")
		if not label is String or label.length() > 64:
			return false
	return true

func read_scene(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not validate(parsed):
		return {}
	return parsed

func build(parent: Node3D, scene: Dictionary) -> bool:
	if not validate(scene):
		return false
	for entry in scene["blocks"]:
		var body := StaticBody3D.new()
		parent.add_child(body)
		body.position = vec(entry["position"])
		var size := vec(entry["size"])
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = size
		mesh.mesh = box
		var material := StandardMaterial3D.new()
		var rgb := vec(entry["color"])
		material.albedo_color = Color(rgb.x, rgb.y, rgb.z)
		mesh.material_override = material
		body.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		if not entry["label"].is_empty():
			var sign := Label3D.new()
			sign.text = entry["label"]
			sign.position = Vector3(0, size.y / 2 + 0.8, 0)
			sign.font_size = 64
			sign.pixel_size = 0.015
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			body.add_child(sign)
	return true
