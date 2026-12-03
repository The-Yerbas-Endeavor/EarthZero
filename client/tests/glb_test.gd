extends SceneTree
const GLB = preload("res://static_glb.gd")

func fixture() -> PackedByteArray:
	var doc := {"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],"meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}],"buffers":[{"byteLength":36}],"bufferViews":[{"buffer":0,"byteLength":36}],"accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3"}]}
	var json := JSON.stringify(doc).to_utf8_buffer()
	while json.size() % 4 != 0:
		json.append(32)
	var bytes := PackedByteArray()
	bytes.resize(28 + json.size() + 36)
	bytes.encode_u32(0,0x46546c67)
	bytes.encode_u32(4,2)
	bytes.encode_u32(8,bytes.size())
	bytes.encode_u32(12,json.size())
	bytes.encode_u32(16,0x4e4f534a)
	for index in range(json.size()):
		bytes[20+index] = json[index]
	var offset := 20 + json.size()
	bytes.encode_u32(offset,36)
	bytes.encode_u32(offset+4,0x004e4942)
	var points := [0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0]
	for index in range(points.size()):
		bytes.encode_float(offset+8+index*4,points[index])
	return bytes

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
	if ok:
		print("Static GLB validation and mesh construction passed")
	else:
		printerr("Malformed GLB rejection test failed")
	quit(0 if ok else 1)
