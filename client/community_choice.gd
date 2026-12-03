extends RefCounted
## Story choices are local declarative data, never executable instructions.
const Registry = preload("res://capability_registry.gd")
const MAX_OPTIONS = 4

func valid(definition: Variant) -> bool:
	if not definition is Dictionary or definition.size() != 3:
		return false
	var registry := Registry.new()
	if not registry.object_id_ok(definition.get("choice_id")):
		return false
	if not text_ok(definition.get("prompt"),240):
		return false
	var options: Variant = definition.get("options")
	if not options is Array or options.size() < 2 or options.size() > MAX_OPTIONS:
		return false
	var seen := {}
	for option in options:
		if not option is Dictionary or option.size() != 3:
			return false
		var id: Variant = option.get("option_id")
		if not registry.object_id_ok(id) or seen.has(id):
			return false
		if not text_ok(option.get("label"),80) or not text_ok(option.get("response"),240):
			return false
		seen[id] = true
	return true

func text_ok(value: Variant, limit: int) -> bool:
	return value is String and not value.strip_edges().is_empty() and value.length() <= limit

func resolve(definition: Dictionary, option_id: String) -> Dictionary:
	if not valid(definition):
		return {}
	for option in definition["options"]:
		if option["option_id"] == option_id:
			return option.duplicate(true)
	return {}
