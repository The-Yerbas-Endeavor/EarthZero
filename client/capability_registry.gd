extends RefCounted
## Trusted runtime capability allowlist. Scene data cannot register code.
const VERSIONS = {"interaction.message": 1}

func supports(id: Variant, version: Variant) -> bool:
	return id is String and VERSIONS.has(id) and (version is int or version is float) and version == VERSIONS[id]

func validate_message(entry: Variant) -> bool:
	if not entry is Dictionary or entry.size() != 5:
		return false
	if not supports(entry.get("capability"), entry.get("version")):
		return false
	var title: Variant = entry.get("name")
	var message: Variant = entry.get("message")
	return title is String and title.length() > 0 and title.length() <= 64 and message is String and message.length() > 0 and message.length() <= 240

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
