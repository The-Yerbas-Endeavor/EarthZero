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
		"instructions": "Return only a JSON object matching the example and constraints. Design an explorable world using static boxes and optional proximity messages and local indicator switches and fixed-size vertical doors. Door position is 1 meter above floor, opening along Y; panel 2.4 by 2.6 by 0.25 meters, rises 2.8 meters. Leave the doorway and its upper sweep clear of blocks and spawn. No scripts, assets, gateways, URLs or extra fields. Include a floor and an unobstructed spawn above it.",
		"coordinates": "Right-handed Y-up, meters; positions are box centers.",
		"limits": {"bytes": 131072, "blocks": 256, "interactions": 64, "position_range": [-100,100], "size_range": [0.05,100], "rgb_range": [0,1], "label_chars": 64, "message_chars": 240},
		"capabilities": {"interaction.message": 1, "interaction.switch": 1, "interaction.door": 1},
		"linked_scene_instructions": "Optional scene version 4: give every switch and door a unique object_id (1-32 lowercase letters, digits, underscores or hyphens, beginning with a letter). A switch may include target_id referencing exactly one door in the same scene. Each door may have only one controlling switch; both initial_on values must match. Linked doors are operated only through their switch. Keep the switch and player clear of the door sweep. Message entries remain unchanged. No gateways or extra fields.",
		"linked_example": {"scene_version":4,"spawn":[0,2,0],"blocks":[{"position":[0,-0.5,0],"size":[40,1,40],"color":[0.3,0.4,0.5],"label":""}],"interactions":[{"capability":"interaction.switch","version":1,"position":[4,1,4],"name":"Door control","object_id":"control","target_id":"access","initial_on":false},{"capability":"interaction.door","version":1,"position":[8,1,4],"name":"Access door","object_id":"access","initial_on":false}]},
		"puzzle_scene_instructions": "Optional scene version 5 extends version 4: up to eight switches may share a target_id referencing the same local door. The door opens only when all linked switches are active, and closes when any is inactive. The initial_on value of the door must equal the logical AND of its linked switches. Use unique object_id values. Place controls outside the door sweep and sufficiently far apart for independent interaction. Progress persists in saved local worlds; Sandbox previews are temporary. No arbitrary scripts, rewards, global privileges or cross-world links.",
		"puzzle_example": {"scene_version":5,"spawn":[0,2,0],"blocks":[{"position":[0,-0.5,0],"size":[40,1,40],"color":[0.3,0.4,0.5],"label":""}],"interactions":[{"capability":"interaction.switch","version":1,"position":[4,1,4],"name":"Relay A","object_id":"relay_a","target_id":"access","initial_on":false},{"capability":"interaction.switch","version":1,"position":[4,1,-4],"name":"Relay B","object_id":"relay_b","target_id":"access","initial_on":false},{"capability":"interaction.door","version":1,"position":[8,1,4],"name":"Puzzle door","object_id":"access","initial_on":false}]},
		"door_example":{"capability":"interaction.door","version":1,"position":[8,1,4],"name":"Access door","initial_on":false},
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
