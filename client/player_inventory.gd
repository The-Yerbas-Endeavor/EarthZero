extends RefCounted
## Trusted item catalog and mission-derived inventory view.
const CORE = "frontier.signal_core"
const BADGE = "frontier.recovery_badge"
const TOKEN = "genesis.discovery_token"
const ITEMS = {
	TOKEN: {"name":"Genesis discovery token","description":"A commemorative token discovered in Genesis Plaza.","maximum":1},
	CORE: {"name":"Signal core","description":"Quest item — return to the Frontier research terminal.","maximum":3},
	BADGE: {"name":"Frontier Recovery badge","description":"Awarded once for restoring the Frontier station.","maximum":1}
}

static func from_mission(mission: RefCounted) -> Dictionary:
	if mission.completed:
		return {BADGE:1}
	if mission.started and not mission.collected.is_empty():
		return {CORE:mission.collected.size()}
	return {}

static func describe(items: Dictionary) -> String:
	if items.is_empty():
		return "Your inventory is empty."
	var lines := PackedStringArray()
	for id in ITEMS:
		if items.has(id):
			lines.append("%s × %d\n%s" % [ITEMS[id]["name"],items[id],ITEMS[id]["description"]])
	return "\n\n".join(lines)
