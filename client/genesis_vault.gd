extends RefCounted
## Bundled archive terminal only. Not a portable capability or network permission.
const Inventory = preload("res://player_inventory.gd")
const EARTH = "00000000-0000-4000-8000-000000000001"
const POSITION = Vector3(22,1,-4)
const ARCHIVE = "Genesis archive: One universe, no sequel. The founding generation preserves its creations for future inhabitants."

func nearby(world_id: String, position: Vector3) -> Dictionary:
	if world_id != EARTH or position.distance_to(POSITION) > 3.0:
		return {}
	return {"name":"Genesis Vault terminal"}

func interact(world_id: String, position: Vector3, store: RefCounted) -> String:
	if nearby(world_id,position).is_empty():
		return ""
	if not store.writable:
		return "Vault unavailable: inventory storage could not be verified."
	if store.items.has(Inventory.VAULT_PASS):
		return ARCHIVE
	if not store.items.has(Inventory.TOKEN):
		return "Vault locked. Discover the Genesis token near the plaza."
	if not store.redeem_vault_token():
		return "Authorization could not be saved. Your token has been retained."
	return "Genesis Vault unlocked. Your token was exchanged for a permanent Vault pass.\n" + ARCHIVE
