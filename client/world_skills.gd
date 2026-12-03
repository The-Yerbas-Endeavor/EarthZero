extends RefCounted
## World-local qualifications derived from durable accomplishments.
const FRONTIER = "00000000-0000-4000-8000-000000000003"
const RECOVERY = "frontier.field_recovery"
const ENGINEERING = "frontier.power_engineering"
const OPERATOR = "frontier.station_operator"

static func entries(world: String, recovery: RefCounted, progress: RefCounted, state: RefCounted) -> Array:
	if world != FRONTIER:
		return []
	return [
		{"id":RECOVERY,"name":"Field recovery","unlocked":progress.writable and progress.error_message.is_empty() and recovery.completed,"requirement":"Complete Frontier Recovery."},
		{"id":ENGINEERING,"name":"Power engineering","unlocked":state.writable and state.power_online(),"requirement":"Restore auxiliary power."},
		{"id":OPERATOR,"name":"Station operator","unlocked":state.writable and state.commissioned(),"requirement":"Complete Frontier Recommissioning."}
	]

static func has_skill(id: String, world: String, recovery: RefCounted, progress: RefCounted, state: RefCounted) -> bool:
	for skill in entries(world,recovery,progress,state):
		if skill["id"] == id:
			return skill["unlocked"]
	return false

static func describe(world: String, records: Array) -> String:
	if world != FRONTIER:
		return "No local qualifications defined for this world.\nYour Frontier qualifications are retained."
	var lines := PackedStringArray(["Frontier qualifications — local to this world."])
	for skill in records:
		lines.append("%s [%s]\n%s" % [skill["name"],"Unlocked" if skill["unlocked"] else "Locked",skill["requirement"]])
	return "\n\n".join(lines)
