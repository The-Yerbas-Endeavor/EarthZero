extends RefCounted
## Read-only journal: derives objectives from existing gameplay records.
const Inventory = preload("res://player_inventory.gd")

static func entries(recovery: RefCounted, state: RefCounted, store: RefCounted) -> Array:
	var count: int = recovery.collected.size()
	var relays := 0
	for i in range(3):
		if state.relay_on(i):
			relays += 1
	var recovery_status := "Completed" if recovery.completed else ("Active" if recovery.started else "Available")
	var recovery_next := "Reward: Frontier Recovery badge" if recovery.completed else ("Visit the research terminal" if not recovery.started else ("Return to the research terminal" if count == 3 else "Recover remaining signal cores"))
	var power_status := "Completed" if state.power_online() else ("Active" if relays > 0 else "Available")
	var commission_status := "Completed" if state.commissioned() else ("Available" if recovery.completed and state.power_online() else "Locked")
	var commission_next := "Reward: Frontier commissioning badge" if state.commissioned() else ("Activate the commissioning terminal" if recovery.completed and state.power_online() else "Complete Recovery and restore auxiliary power")
	var vault_status := "Completed" if store.items.has(Inventory.VAULT_PASS) else ("Active" if store.items.has(Inventory.TOKEN) else "Available")
	var vault_next := "Reward: permanent Genesis Vault pass" if vault_status == "Completed" else ("Redeem at the Genesis Vault terminal" if vault_status == "Active" else "Discover the token near Genesis Plaza")
	return [
		{"id":"frontier.recovery","name":"Frontier Recovery","world":"Frontier","status":recovery_status,"progress":"%d/3 signal cores" % count,"next":recovery_next},
		{"id":"frontier.power","name":"Auxiliary Power Restoration","world":"Frontier","status":power_status,"progress":"%d/3 relays online" % relays,"next":"Auxiliary beacon online" if state.power_online() else "Restore all three linked relays"},
		{"id":"frontier.commissioning","name":"Frontier Recommissioning","world":"Frontier","status":commission_status,"progress":"%d/2 prerequisites" % (int(recovery.completed)+int(state.power_online())),"next":commission_next},
		{"id":"genesis.vault","name":"Genesis Vault Discovery","world":"Earth Zero","status":vault_status,"progress":"","next":vault_next}
	]

static func describe(records: Array) -> String:
	var lines := PackedStringArray()
	for record in records:
		var line: String = "%s [%s]\n%s" % [record["name"],record["status"],record["world"]]
		if not record["progress"].is_empty():
			line += " — " + record["progress"]
		lines.append(line + "\n" + record["next"])
	return "\n\n".join(lines)
