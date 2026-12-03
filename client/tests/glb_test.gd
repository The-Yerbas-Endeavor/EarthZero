extends SceneTree
const GLB = preload("res://static_glb.gd")

func fixture(indexed: bool = false, component: int = 5123, attributes: bool = false) -> PackedByteArray:
	var doc := {"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],"meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}],"buffers":[{"byteLength":36}],"bufferViews":[{"buffer":0,"byteLength":36}],"accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3"}]}
	var width := 1 if component == 5121 else (2 if component == 5123 else 4)
	var binary_size := 36
	if attributes:
		doc["meshes"][0]["primitives"][0]["attributes"]["NORMAL"] = 1
		doc["meshes"][0]["primitives"][0]["attributes"]["TEXCOORD_0"] = 2
		doc["accessors"].append({"bufferView":1,"componentType":5126,"count":3,"type":"VEC3"})
		doc["accessors"].append({"bufferView":2,"componentType":5126,"count":3,"type":"VEC2"})
		doc["bufferViews"].append({"buffer":0,"byteOffset":36,"byteLength":36})
		doc["bufferViews"].append({"buffer":0,"byteOffset":72,"byteLength":24})
		binary_size = 96
		doc["buffers"][0]["byteLength"] = binary_size
	var index_start := binary_size
	var index_accessor := 3 if attributes else 1
	if indexed:
		doc["meshes"][0]["primitives"][0]["indices"] = index_accessor
		doc["accessors"].append({"bufferView":index_accessor,"componentType":component,"count":3,"type":"SCALAR"})
		doc["bufferViews"].append({"buffer":0,"byteOffset":index_start,"byteLength":3*width})
		doc["buffers"][0]["byteLength"] = index_start+3*width
		binary_size = index_start+3*width
		while binary_size % 4 != 0:
			binary_size += 1
	var json := JSON.stringify(doc).to_utf8_buffer()
	while json.size() % 4 != 0:
		json.append(32)
	var bytes := PackedByteArray()
	bytes.resize(28 + json.size() + binary_size)
	bytes.encode_u32(0,0x46546c67)
	bytes.encode_u32(4,2)
	bytes.encode_u32(8,bytes.size())
	bytes.encode_u32(12,json.size())
	bytes.encode_u32(16,0x4e4f534a)
	for index in range(json.size()):
		bytes[20+index] = json[index]
	var offset := 20 + json.size()
	bytes.encode_u32(offset,binary_size)
	bytes.encode_u32(offset+4,0x004e4942)
	var points := [0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0]
	for index in range(points.size()):
		bytes.encode_float(offset+8+index*4,points[index])
	if attributes:
		for i in range(3):
			bytes.encode_float(offset+8+36+i*12+8,1.0)
		bytes.encode_float(offset+8+72+8,1.0)
		bytes.encode_float(offset+8+72+20,1.0)
	if indexed:
		for i in range(3):
			var at := offset+8+index_start+i*width
			if width == 1:
				bytes[at] = i
			elif width == 2:
				bytes.encode_u16(at,i)
			else:
				bytes.encode_u32(at,i)
	return bytes

func reordered(bytes: PackedByteArray, invalid: bool = false) -> PackedByteArray:
	var length := bytes.decode_u32(12)
	var doc: Dictionary = JSON.parse_string(bytes.slice(20,20+length).get_string_from_utf8())
	var accessors: Array = doc["accessors"]
	doc["accessors"] = [accessors[3],accessors[2],accessors[0],accessors[1]]
	doc["meshes"][0]["primitives"][0]["indices"] = 0
	doc["meshes"][0]["primitives"][0]["attributes"] = {"POSITION":2,"NORMAL":3,"TEXCOORD_0":1}
	if invalid:
		doc["bufferViews"][0]["byteOffset"] = 1000000
	var json := JSON.stringify(doc).to_utf8_buffer()
	while json.size() % 4 != 0:
		json.append(32)
	var output := bytes.slice(0,20)
	output.append_array(json)
	output.append_array(bytes.slice(20+length))
	output.encode_u32(8,output.size())
	output.encode_u32(12,json.size())
	return output

func with_material(bytes: PackedByteArray, materials: Variant, reference: Variant = 0, include_reference: bool = true) -> PackedByteArray:
	var length := bytes.decode_u32(12)
	var doc: Dictionary = JSON.parse_string(bytes.slice(20,20+length).get_string_from_utf8())
	doc["materials"] = materials
	if include_reference:
		doc["meshes"][0]["primitives"][0]["material"] = reference
	var json := JSON.stringify(doc).to_utf8_buffer()
	while json.size() % 4 != 0:
		json.append(32)
	var output := bytes.slice(0,20)
	output.append_array(json)
	output.append_array(bytes.slice(20+length))
	output.encode_u32(8,output.size())
	output.encode_u32(12,json.size())
	return output

func test_materials(loader: RefCounted) -> bool:
	var bytes := fixture(true,5123,true)
	var materials := [{"name":"Copper","pbrMetallicRoughness":{"baseColorFactor":[0.5,0.25,0.1,1.0],"metallicFactor":0.75,"roughnessFactor":0.3}}]
	var result: Dictionary = loader.validate(with_material(bytes,materials))
	if result.is_empty():
		printerr("Valid PBR material rejected")
		return false
	var model: MeshInstance3D = loader.build(result)
	if model == null:
		return false
	var mat := model.mesh.surface_get_material(0) as StandardMaterial3D
	var ok := mat != null
	if ok:
		ok = is_equal_approx(mat.metallic,0.75) and is_equal_approx(mat.roughness,0.3) and mat.albedo_color.is_equal_approx(Color(0.5,0.25,0.1,1.0).linear_to_srgb())
	model.free()
	var defaults: Dictionary = loader.validate(with_material(bytes,[{}]))
	if defaults.is_empty():
		ok = false
	else:
		ok = ok and defaults["material"]["color"] == Color.WHITE and defaults["material"]["metallic"] == 1.0 and defaults["material"]["roughness"] == 1.0
	for bad in [[],[{},{}],{},[{"extensions":{}}],[{"normalTexture":{"index":0}}],[{"pbrMetallicRoughness":{"baseColorTexture":{"index":0}}}],[{"pbrMetallicRoughness":{"baseColorFactor":[1,1,1]}}],[{"pbrMetallicRoughness":{"baseColorFactor":[1,1,1,2]}}],[{"pbrMetallicRoughness":{"metallicFactor":-0.1}}],[{"pbrMetallicRoughness":{"roughnessFactor":"0.5"}}],[{"alphaMode":"BLEND"}]]:
		if not loader.validate(with_material(bytes,bad)).is_empty():
			printerr("Unsupported material accepted: ",bad)
			ok = false
	for ref in [-1,1,0.5,"0",true]:
		if not loader.validate(with_material(bytes,materials,ref)).is_empty():
			printerr("Invalid material reference accepted: ",ref)
			ok = false
	if not loader.validate(with_material(bytes,materials,0,false)).is_empty():
		printerr("Unreferenced material accepted")
		ok = false
	return ok

func with_scene(bytes: PackedByteArray, scene: Dictionary) -> PackedByteArray:
	var length := bytes.decode_u32(12)
	var doc: Dictionary = JSON.parse_string(bytes.slice(20,20+length).get_string_from_utf8())
	doc["scenes"][0] = scene
	var json := JSON.stringify(doc).to_utf8_buffer()
	while json.size() % 4 != 0:
		json.append(32)
	var output := bytes.slice(0,20)
	output.append_array(json)
	output.append_array(bytes.slice(20+length))
	output.encode_u32(8,output.size())
	output.encode_u32(12,json.size())
	return output

func test_scene_metadata(loader: RefCounted) -> bool:
	var bytes := fixture(true,5123,true)
	var original: Dictionary = loader.validate(bytes)
	var named: Dictionary = loader.validate(with_scene(bytes,{"name":"Scene","nodes":[0]}))
	if original.is_empty() or named.is_empty() or named["vertices"] != original["vertices"] or named["normals"] != original["normals"] or named["uvs"] != original["uvs"]:
		printerr("Blender scene name rejected or geometry changed")
		return false
	for scene in [{"name":12,"nodes":[0]},{"name":null,"nodes":[0]},{"name":"Scene","nodes":[0],"extensions":{}},{"name":"Scene","nodes":[1]},{"name":"Scene","nodes":[0,0]}]:
		if not loader.validate(with_scene(bytes,scene)).is_empty():
			printerr("Invalid scene metadata accepted")
			return false
	return true

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var loader = GLB.new()
	var bytes := fixture()
	var result: Dictionary = loader.validate(bytes)
	if result.is_empty() or result["vertices"].size() != 3 or result["sha256"].length() != 64:
		printerr("Valid GLB fixture rejected or incorrect metadata: ", result)
		quit(1)
		return
	var model = loader.build(result)
	if model == null or model.mesh == null or model.mesh.get_surface_count() != 1:
		printerr("Mesh construction failed")
		if model != null:
			model.free()
		quit(1)
		return
	model.free()
	var bad := bytes.duplicate()
	bad.encode_u32(8,1)
	var ok: bool = loader.validate(bad).is_empty()
	bad = bytes.duplicate()
	bad.encode_float(bad.size()-4,1000.0)
	ok = ok and loader.validate(bad).is_empty()
	bad = bytes.duplicate()
	bad.encode_u32(12,0xffffffff)
	ok = ok and loader.validate(bad).is_empty()
	ok = ok and loader.validate(bytes.slice(0,bytes.size()-1)).is_empty()
	for component in [5121,5123,5125]:
		var indexed := fixture(true, component)
		var indexed_result: Dictionary = loader.validate(indexed)
		if indexed_result.is_empty() or indexed_result["vertices"] != result["vertices"]:
			printerr("Indexed fixture rejected: ", component)
			ok = false
		var at := 28 + indexed.decode_u32(12) + 36
		indexed[at] = 255
		if not loader.validate(indexed).is_empty():
			printerr("Out-of-range index accepted: ", component)
			ok = false
	for indexed in [false,true]:
		var rich := fixture(indexed,5123,true)
		var rich_result: Dictionary = loader.validate(rich)
		if rich_result.is_empty() or rich_result["normals"].size() != 3 or rich_result["uvs"].size() != 3:
			printerr("Normal/UV fixture rejected")
			ok = false
		else:
			var rich_model = loader.build(rich_result)
			if rich_model == null:
				ok = false
			else:
				var arrays: Array = rich_model.mesh.surface_get_arrays(0)
				ok = ok and arrays[Mesh.ARRAY_NORMAL].size() == 3 and arrays[Mesh.ARRAY_TEX_UV].size() == 3
				rich_model.free()
		rich.encode_float(28+rich.decode_u32(12)+36+8,0.0)
		if not loader.validate(rich).is_empty():
			printerr("Zero normal accepted")
			ok = false
	var changed: Dictionary = loader.validate(reordered(fixture(true,5123,true)))
	if changed.is_empty() or changed["vertices"] != result["vertices"]:
		printerr("Reordered accessors rejected")
		ok = false
	if not loader.validate(reordered(fixture(true,5123,true),true)).is_empty():
		printerr("Out-of-bounds buffer accepted")
		ok = false
	var scene_ok := test_scene_metadata(loader)
	ok = ok and scene_ok
	var materials_ok := test_materials(loader)
	ok = ok and materials_ok
	if ok:
		print("Static, indexed, normal, UV and reordered GLB tests passed")
	else:
		printerr("Malformed GLB rejection test failed")
	quit(0 if ok else 1)
