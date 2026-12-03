extends RefCounted
## Bounded declarative mission definitions and read-only objective projection.
const Registry = preload("res://capability_registry.gd")
const MAX_OBJECTIVES = 16
const Choice = preload("res://community_choice.gd")

func valid(definition: Variant, objects: Dictionary, choices: Dictionary = {}) -> bool:
	if not definition is Dictionary or definition.size() != 4:
		return false
	var registry := Registry.new()
	if not registry.object_id_ok(definition.get("mission_id")):
		return false
	if not text_ok(definition.get("name"),80) or not text_ok(definition.get("description"),240):
		return false
	var objectives: Variant = definition.get("objectives")
	if not objectives is Array or objectives.is_empty() or objectives.size() > MAX_OBJECTIVES:
		return false
	var seen := {}
	var targets := {}
	for objective in objectives:
		if not objective is Dictionary or objective.size() != 4:
			return false
		var id: Variant = objective.get("objective_id")
		if objective.has("choice_id"):
			if not registry.object_id_ok(id) or seen.has(id) or not text_ok(objective.get("name"),80):
				return false
			var choice_id: Variant = objective.get("choice_id")
			var option_id: Variant = objective.get("option_id")
			if not registry.object_id_ok(choice_id) or not registry.object_id_ok(option_id) or not choices.has(choice_id) or targets.has("choice:" + choice_id):
				return false
			if Choice.new().resolve(choices[choice_id],option_id).is_empty():
				return false
			seen[id] = true
			targets["choice:" + choice_id] = true
			continue
		var target: Variant = objective.get("object_id")
		if not registry.object_id_ok(id) or not registry.object_id_ok(target):
			return false
		if seen.has(id) or targets.has(target) or not objects.has(target):
			return false
		if not text_ok(objective.get("name"),80) or not objective.get("required_on") is bool:
			return false
		if not objects[target]["capability"] in ["interaction.switch","interaction.door"]:
			return false
		seen[id] = true
		targets[target] = true
	return true

func text_ok(value: Variant, limit: int) -> bool:
	return value is String and not value.strip_edges().is_empty() and value.length() <= limit

func progress(definition: Dictionary, device_states: Dictionary, decisions: Dictionary = {}) -> Dictionary:
	var objectives: Array = []
	var completed := 0
	for objective in definition.get("objectives",[]):
		var achieved := false
		if objective.has("choice_id"):
			achieved = decisions.get(objective["choice_id"],"") == objective["option_id"]
		else:
			var target: String = objective["object_id"]
			achieved = device_states.has(target) and device_states[target] is bool and device_states[target] == objective["required_on"]
		if achieved:
			completed += 1
		objectives.append({"objective_id":objective["objective_id"],"name":objective["name"],"complete":achieved})
	return {"mission_id":definition.get("mission_id",""),"name":definition.get("name",""),"description":definition.get("description",""),"objectives":objectives,"completed":completed,"total":objectives.size(),"complete":not objectives.is_empty() and completed == objectives.size()}
