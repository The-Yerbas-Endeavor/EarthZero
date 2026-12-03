extends RefCounted
## Private local accomplishments derived from durable trusted Genesis facts.
## IDs and issuer are stable; this is not an authenticated passport.
const Inventory = preload("res://player_inventory.gd")
const ISSUER = "earthzero.genesis"
const DISCOVERY = "genesis.first_discovery"
const VAULT = "genesis.vault_explorer"
const RECOVERY = "frontier.recovery_complete"
const POWER = "frontier.power_restored"
const COMMISSION = "frontier.station_recommissioned"

static func entries(recovery: RefCounted, progress: RefCounted, state: RefCounted, store: RefCounted) -> Array:
	var recovery_saved: bool = progress.writable and progress.error_message.is_empty()
	var world_saved: bool = state.writable
	var inventory_saved: bool = store.writable
	return [
		{"id":DISCOVERY,"issuer":ISSUER,"name":"First Discovery","description":"Discover the Genesis token.","earned":inventory_saved and (store.items.has(Inventory.TOKEN) or store.items.has(Inventory.VAULT_PASS))},
		{"id":VAULT,"issuer":ISSUER,"name":"Keeper of Genesis","description":"Unlock the Genesis Vault archive.","earned":inventory_saved and store.items.has(Inventory.VAULT_PASS)},
		{"id":RECOVERY,"issuer":ISSUER,"name":"Frontier Rescuer","description":"Complete Frontier Recovery.","earned":recovery_saved and recovery.completed},
		{"id":POWER,"issuer":ISSUER,"name":"Power Restored","description":"Bring all auxiliary relays online.","earned":world_saved and state.power_online()},
		{"id":COMMISSION,"issuer":ISSUER,"name":"Frontier Pioneer","description":"Complete Frontier Recommissioning.","earned":world_saved and state.commissioned()}
	]

static func describe(records: Array) -> String:
	var earned := 0
	var lines := PackedStringArray()
	for record in records:
		if record["earned"]:
			earned += 1
		lines.append("%s [%s]\n%s" % [record["name"],"Earned" if record["earned"] else "Locked",record["description"]])
	return "%d/%d accomplishments earned\nPrivate local record — not verified by a server.\n\n%s" % [earned,records.size(),"\n\n".join(lines)]
