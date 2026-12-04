extends RefCounted
## Trusted runtime capability allowlist. Scene data cannot register code.
const VERSIONS = {"interaction.message": 1, "gateway.travel": 1, "interaction.switch": 1, "interaction.door": 1, "interaction.npc": 1, "interaction.collectible": 1}

func supports(id: Variant, version: Variant) -> bool:
	return id is String and VERSIONS.has(id) and (version is int or version is float) and version == VERSIONS[id]

func validate_interaction(entry: Variant, scene_version: int) -> bool:
	if not entry is Dictionary:
		return false
	if scene_version in [4,5,6,7,8,9] and entry.get("capability") in ["interaction.switch","interaction.door"]:
		if not object_id_ok(entry.get("object_id")):
			return false
		var linked: bool = entry.has("target_id")
		if linked and (entry["capability"] != "interaction.switch" or not object_id_ok(entry["target_id"])):
			return false
		if entry.size() != (7 if linked else 6):
			return false
		for field in ["capability","version","position","name","initial_on","object_id"]:
			if not entry.has(field):
				return false
	elif entry.get("capability") == "interaction.npc":
		if entry.size() != 5 + int(entry.has("mission_dialogue")) + int(entry.has("choice")) + int(entry.has("decision_dialogue")):
			return false
		if (entry.has("choice") or entry.has("decision_dialogue")) and scene_version != 8 and scene_version != 9:
			return false
	elif entry.get("capability") == "interaction.collectible":
		if scene_version != 9 or entry.size() != 6 or not object_id_ok(entry.get("object_id")) or not entry.has("position"):
			return false
	elif entry.size() != 5:
		return false
	if not supports(entry.get("capability"), entry.get("version")):
		return false
	var title: Variant = entry.get("name")
	if not title is String or title.length() == 0 or title.length() > 64:
		return false
	if entry["capability"] == "interaction.npc":
		if scene_version != 7 and scene_version != 8 and scene_version != 9:
			return false
		if not dialogue_ok(entry.get("dialogue")):
			return false
		if entry.has("mission_dialogue"):
			var branches: Variant = entry["mission_dialogue"]
			if not branches is Dictionary or branches.is_empty() or branches.size() > 2:
				return false
			for key in branches:
				if not key in ["active","completed"] or not dialogue_ok(branches[key]):
					return false
		if entry.has("decision_dialogue"):
			var branches_by_choice: Variant = entry["decision_dialogue"]
			if not branches_by_choice is Dictionary or branches_by_choice.size() != 2:
				return false
			if not object_id_ok(branches_by_choice.get("choice_id")):
				return false
			var options: Variant = branches_by_choice.get("options")
			if not options is Dictionary or options.is_empty() or options.size() > 4:
				return false
			for id in options:
				if not object_id_ok(id) or not dialogue_ok(options[id]):
					return false
		return true
	if entry["capability"] == "interaction.collectible":
		var description: Variant = entry.get("description")
		return description is String and not description.strip_edges().is_empty() and description.length() <= 240 and not title.strip_edges().is_empty()
	if entry["capability"] == "interaction.message":
		var message: Variant = entry.get("message")
		return message is String and message.length() > 0 and message.length() <= 240
	if entry["capability"] == "interaction.door":
		return scene_version >= 2 and entry.get("initial_on") is bool
	if entry["capability"] == "interaction.switch":
		return scene_version >= 2 and entry.get("initial_on") is bool
	if scene_version != 3:
		return false
	var destination: Variant = entry.get("destination")
	if not destination is String:
		return false
	var pattern := RegEx.new()
	pattern.compile("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$")
	return pattern.search(destination) != null

func dialogue_ok(dialogue: Variant) -> bool:
	if not dialogue is Array or dialogue.is_empty() or dialogue.size() > 8:
		return false
	for line in dialogue:
		if not line is String or line.strip_edges().is_empty() or line.length() > 240:
			return false
	return true

func nearest(entries: Array, position: Vector3, radius: float = 3.0) -> Dictionary:
	var best := {}
	var distance := radius
	for entry in entries:
		var p: Array = entry["position"]
		var d := position.distance_to(Vector3(p[0], p[1], p[2]))
		if d <= distance:
			best = entry
			distance = d
	return best

func object_id_ok(value: Variant) -> bool:
	if not value is String or value.length() < 1 or value.length() > 32:
		return false
	var pattern := RegEx.new()
	pattern.compile("^[a-z][a-z0-9_-]{0,31}$")
	return pattern.search(value) != null
