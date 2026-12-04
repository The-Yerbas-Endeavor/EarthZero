extends RefCounted
## Unique, non-stackable, revision-local collectibles. No global inventory grants.
const Registry = preload("res://capability_registry.gd")
const MAX_ITEMS = 32

func valid(entry: Variant) -> bool:
	if not entry is Dictionary or entry.size() != 6:
		return false
	if entry.get("capability") != "interaction.collectible" or entry.get("version") != 1:
		return false
	if not Registry.new().object_id_ok(entry.get("object_id")):
		return false
	if not text_ok(entry.get("name"),64) or not text_ok(entry.get("description"),240):
		return false
	var position: Variant = entry.get("position")
	if not position is Array or position.size() != 3:
		return false
	for coordinate in position:
		if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)) or absf(float(coordinate)) > 100.0:
			return false
	return true

func text_ok(value: Variant, limit: int) -> bool:
	return value is String and not value.strip_edges().is_empty() and value.length() <= limit

func definitions(entries: Array) -> Dictionary:
	var result := {}
	for entry in entries:
		if not entry is Dictionary or entry.get("capability") != "interaction.collectible":
			continue
		if not valid(entry) or result.has(entry["object_id"]) or result.size() >= MAX_ITEMS:
			return {}
		result[entry["object_id"]] = entry.duplicate(true)
	return result

func valid_inventory(items: Variant, allowed: Dictionary) -> bool:
	if not items is Array or items.size() > MAX_ITEMS or items.size() > allowed.size():
		return false
	var seen := {}
	for id in items:
		if not id is String or not allowed.has(id) or seen.has(id):
			return false
		seen[id] = true
	return true

func collect(items: Array, allowed: Dictionary, id: String) -> Dictionary:
	if not valid_inventory(items,allowed) or not allowed.has(id) or items.has(id) or items.size() >= MAX_ITEMS:
		return {"ok":false,"items":items.duplicate()}
	var next := items.duplicate()
	next.append(id)
	return {"ok":true,"items":next}
