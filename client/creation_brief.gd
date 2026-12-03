extends RefCounted
## Manual, provider-independent creation brief. No network access.
func make(objective: String) -> Dictionary:
	var goal := objective.strip_edges()
	if goal.is_empty() or goal.length() > 1000:
		return {}
	return {
		"brief_version": 1,
		"objective": goal,
		"deliverable": "scene.json",
		"instructions": "Return only a JSON object matching the example and constraints. Design an explorable world using static boxes and optional proximity messages and local indicator switches. No scripts, assets, gateways, URLs or extra fields. Include a floor and an unobstructed spawn above it.",
		"coordinates": "Right-handed Y-up, meters; positions are box centers.",
		"limits": {"bytes": 131072, "blocks": 256, "interactions": 64, "position_range": [-100,100], "size_range": [0.05,100], "rgb_range": [0,1], "label_chars": 64, "message_chars": 240},
		"capabilities": {"interaction.message": 1, "interaction.switch": 1},
		"example": {"scene_version": 2, "spawn": [0,2,0], "blocks": [{"position": [0,-0.5,0], "size": [40,1,40], "color": [0.3,0.4,0.5], "label": ""}], "interactions": [{"capability": "interaction.message", "version": 1, "position": [0,1,4], "name": "Welcome", "message": "Welcome to your creation."}, {"capability":"interaction.switch","version":1,"position":[4,1,4],"name":"Test lamp","initial_on":false}]}
	}

func export_brief(objective: String, path: String) -> bool:
	var brief := make(objective)
	if brief.is_empty():
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(brief, "\t") + "\n")
	file.flush()
	var result := file.get_error()
	file.close()
	return result == OK
