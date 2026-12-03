extends SceneTree
const Store = preload("res://asset_store.gd")
const Fixture = preload("res://tests/glb_test.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var store = Store.new()
	store.directory = "user://asset-test-" + Crypto.new().generate_random_bytes(16).hex_encode()
	var fixture = Fixture.new()
	var bytes: PackedByteArray = fixture.fixture(true,5123,true)
	fixture.free()
	var profile := {"version":1,"player_id":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","display_name":"Tester"}
	var ok: bool = store.read_asset("../bad").is_empty()
	ok = ok and store.import_bytes("Bad",PackedByteArray([1,2,3]),profile).is_empty()
	ok = ok and store.import_bytes("Bad",bytes,{}).is_empty()
	var first: String = store.import_bytes("Triangle",bytes,profile)
	var second: String = store.import_bytes("Second identity",bytes,profile)
	var reopened = Store.new()
	reopened.directory = store.directory
	var one: Dictionary = reopened.read_asset(first)
	var two: Dictionary = reopened.read_asset(second)
	ok = ok and not first.is_empty() and not second.is_empty() and first != second
	ok = ok and not one.is_empty() and not two.is_empty()
	if not one.is_empty() and not two.is_empty():
		ok = ok and one["bytes"] == bytes and two["bytes"] == bytes
		ok = ok and one["record"]["sha256"] == two["record"]["sha256"]
		ok = ok and one["record"]["importer_id"] == profile["player_id"]
		ok = ok and DirAccess.get_files_at(store.directory.path_join("blobs")).size() == 1
		var blob: String = store.directory.path_join("blobs").path_join(one["record"]["sha256"] + ".glb")
		var file := FileAccess.open(blob,FileAccess.WRITE)
		if file == null:
			ok = false
		else:
			file.store_buffer(PackedByteArray([1,2,3]))
			file.close()
			ok = ok and reopened.read_asset(first).is_empty() and reopened.read_asset(second).is_empty()
			ok = ok and reopened.import_bytes("Do not overwrite",bytes,profile).is_empty()
	for sub in ["records","blobs"]:
		var folder: String = store.directory.path_join(sub)
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(folder)):
			for name in DirAccess.get_files_at(folder):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(folder.path_join(name)))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(store.directory)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(store.directory))
	if ok:
		print("Asset storage persistence, deduplication and integrity tests passed")
	else:
		printerr("Asset storage test failed")
	quit(0 if ok else 1)
