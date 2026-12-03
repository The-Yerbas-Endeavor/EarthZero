extends RefCounted
## Bounded declarative mission definitions and read-only objective projection.
const Registry = preload("res://capability_registry.gd")
const MAX_OBJECTIVES = 16

func valid(definition: Variant, objects: Dictionary) -> bool:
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

func progress(definition: Dictionary, device_states: Dictionary) -> Dictionary:
	var objectives: Array = []
	var completed := 0
	for objective in definition.get("objectives",[]):
		var target: String = objective["object_id"]
		var achieved: bool = device_states.has(target) and device_states[target] is bool and device_states[target] == objective["required_on"]
		if achieved:
			completed += 1
		objectives.append({"objective_id":objective["objective_id"],"name":objective["name"],"complete":achieved})
	return {"mission_id":definition.get("mission_id",""),"name":definition.get("name",""),"description":definition.get("description",""),"objectives":objectives,"completed":completed,"total":objectives.size(),"complete":not objectives.is_empty() and completed == objectives.size()}
