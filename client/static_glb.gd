extends RefCounted
## Deliberately restricted GLB 2.0 profile: one untextured triangle mesh.
## Does not execute Godot's generic glTF importer or allocate GPU resources.
const MAX_BYTES = 2097152
const MAX_VERTICES = 30000
const MAX_INDICES = 30000

func integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= low and value <= high and floor(float(value)) == float(value)

func keys_are(value: Variant, required: Array, optional: Array = []) -> bool:
	if not value is Dictionary:
		return false
	for key in required:
		if not value.has(key):
			return false
	for key in value:
		if not required.has(key) and not optional.has(key):
			return false
	return true

func validate(bytes: PackedByteArray) -> Dictionary:
	if bytes.size() < 28 or bytes.size() > MAX_BYTES or bytes.decode_u32(0) != 0x46546c67 or bytes.decode_u32(4) != 2 or bytes.decode_u32(8) != bytes.size():
		return {}
	var json_size := bytes.decode_u32(12)
	if json_size < 4 or json_size % 4 != 0 or json_size > bytes.size() - 28 or bytes.decode_u32(16) != 0x4e4f534a:
		return {}
	var offset := 20 + json_size
	var binary_size := bytes.decode_u32(offset)
	if binary_size % 4 != 0 or bytes.decode_u32(offset + 4) != 0x004e4942 or offset + 8 + binary_size != bytes.size():
		return {}
	var raw_json := bytes.slice(20, offset)
	var source := raw_json.get_string_from_utf8()
	if source.to_utf8_buffer() != raw_json:
		return {}
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return {}
	var doc: Variant = parser.data
	if not keys_are(doc, ["asset","scene","scenes","nodes","meshes","buffers","bufferViews","accessors"]):
		return {}
	if not keys_are(doc["asset"], ["version"], ["generator"]) or doc["asset"]["version"] != "2.0" or doc["scene"] != 0:
		return {}
	for key in ["scenes","nodes","meshes","buffers"]:
		if not doc[key] is Array or doc[key].size() != 1:
			return {}
	if not keys_are(doc["scenes"][0], ["nodes"]):
		return {}
	var scene_nodes: Variant = doc["scenes"][0]["nodes"]
	if not scene_nodes is Array or scene_nodes.size() != 1 or not integer(scene_nodes[0], 0, 0):
		return {}
	if not keys_are(doc["nodes"][0], ["mesh"], ["name"]) or doc["nodes"][0]["mesh"] != 0:
		return {}
	var mesh: Variant = doc["meshes"][0]
	if not keys_are(mesh, ["primitives"], ["name"]) or not mesh["primitives"] is Array or mesh["primitives"].size() != 1:
		return {}
	var primitive: Variant = mesh["primitives"][0]
	if not keys_are(primitive, ["attributes"], ["mode","indices"]) or primitive.get("mode",4) != 4 or not keys_are(primitive["attributes"], ["POSITION"], ["NORMAL","TEXCOORD_0"]) or primitive["attributes"]["POSITION"] != 0:
		return {}
	var indexed: bool = primitive.has("indices")
	var attributes: Dictionary = primitive["attributes"]
	var attribute_count := attributes.size()
	var total_accessors := attribute_count + (1 if indexed else 0)
	if indexed and not integer(primitive["indices"], attribute_count, attribute_count):
		return {}
	for key in ["bufferViews","accessors"]:
		if not doc[key] is Array or doc[key].size() != total_accessors:
			return {}
	var accessor: Variant = doc["accessors"][0]
	if not keys_are(accessor, ["bufferView","componentType","count","type"], ["byteOffset","min","max"]) or accessor["bufferView"] != 0 or accessor["componentType"] != 5126 or accessor["type"] != "VEC3" or accessor.get("byteOffset",0) != 0:
		return {}
	if not integer(accessor["count"], 3, MAX_VERTICES) or (not indexed and int(accessor["count"]) % 3 != 0):
		return {}
	var count := int(accessor["count"])
	var expected := count * 12
	var buffer: Variant = doc["buffers"][0]
	var view: Variant = doc["bufferViews"][0]
	if not keys_are(buffer, ["byteLength"]) or not integer(buffer["byteLength"], expected, binary_size) or binary_size - int(buffer["byteLength"]) > 3 :
		return {}
	if not keys_are(view, ["buffer","byteLength"], ["byteOffset","target"]) or view["buffer"] != 0 or view["byteLength"] != expected or view.get("byteOffset",0) != 0 or view.get("target",34962) != 34962:
		return {}
	var vertices := PackedVector3Array()
	vertices.resize(count)
	for index in range(count):
		var pos := offset + 8 + index * 12
		var point := Vector3(bytes.decode_float(pos), bytes.decode_float(pos+4), bytes.decode_float(pos+8))
		if not point.is_finite() or absf(point.x) > 100 or absf(point.y) > 100 or absf(point.z) > 100:
			return {}
		vertices[index] = point
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var next_accessor := 1
	for semantic in ["NORMAL","TEXCOORD_0"]:
		if not attributes.has(semantic):
			continue
		if not integer(attributes[semantic], next_accessor, next_accessor):
			return {}
		var components := 3 if semantic == "NORMAL" else 2
		var length := count * components * 4
		var aa: Variant = doc["accessors"][next_accessor]
		var av: Variant = doc["bufferViews"][next_accessor]
		if not keys_are(aa, ["bufferView","componentType","count","type"], ["byteOffset","min","max"]) or aa["bufferView"] != next_accessor or aa["componentType"] != 5126 or aa["count"] != count or aa["type"] != ("VEC3" if components == 3 else "VEC2") or aa.get("byteOffset",0) != 0:
			return {}
		if not keys_are(av, ["buffer","byteLength","byteOffset"], ["target"]) or av["buffer"] != 0 or av["byteLength"] != length or av["byteOffset"] != expected or av.get("target",34962) != 34962 or expected + length > int(buffer["byteLength"]):
			return {}
		for i in range(count):
			var at := offset + 8 + expected + i * components * 4
			var x := bytes.decode_float(at)
			var y := bytes.decode_float(at+4)
			if not is_finite(x) or not is_finite(y):
				return {}
			if components == 3:
				var normal := Vector3(x,y,bytes.decode_float(at+8))
				if not normal.is_finite() or absf(normal.length_squared()-1.0) > 0.02:
					return {}
				normals.append(normal.normalized())
			else:
				if absf(x) > 1000.0 or absf(y) > 1000.0:
					return {}
				uvs.append(Vector2(x,y))
		expected += length
		next_accessor += 1
	if indexed:
		var ia: Variant = doc["accessors"][next_accessor]
		if not keys_are(ia, ["bufferView","componentType","count","type"], ["byteOffset","min","max"]) or ia["bufferView"] != next_accessor or ia["type"] != "SCALAR" or ia.get("byteOffset",0) != 0:
			return {}
		if not integer(ia["count"], 3, MAX_INDICES) or int(ia["count"]) % 3 != 0 or (ia["componentType"] != 5121 and ia["componentType"] != 5123 and ia["componentType"] != 5125):
			return {}
		var width := 1 if ia["componentType"] == 5121 else (2 if ia["componentType"] == 5123 else 4)
		var index_count := int(ia["count"])
		var index_bytes := index_count * width
		var iv: Variant = doc["bufferViews"][next_accessor]
		if not keys_are(iv, ["buffer","byteLength","byteOffset"], ["target"]) or iv["buffer"] != 0 or iv["byteLength"] != index_bytes or iv["byteOffset"] != expected or iv.get("target",34963) != 34963:
			return {}
		if int(buffer["byteLength"]) != expected + index_bytes:
			return {}
		var expanded := PackedVector3Array()
		var expanded_normals := PackedVector3Array()
		var expanded_uvs := PackedVector2Array()
		expanded.resize(index_count)
		for i in range(index_count):
			var at := offset + 8 + expected + i * width
			var vertex_index: int = bytes[at] if width == 1 else (bytes.decode_u16(at) if width == 2 else bytes.decode_u32(at))
			if vertex_index >= count:
				return {}
			expanded[i] = vertices[vertex_index]
			if not normals.is_empty():
				expanded_normals.append(normals[vertex_index])
			if not uvs.is_empty():
				expanded_uvs.append(uvs[vertex_index])
		vertices = expanded
		normals = expanded_normals
		uvs = expanded_uvs
		count = index_count
	elif int(buffer["byteLength"]) != expected:
		return {}
	for index in range(0, count, 3):
		if (vertices[index+1]-vertices[index]).cross(vertices[index+2]-vertices[index]).length_squared() < 0.000000000001:
			return {}
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return {"vertices": vertices, "normals": normals, "uvs": uvs, "sha256": context.finish().hex_encode(), "triangles": count / 3}

func read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var bytes := file.get_buffer(MAX_BYTES + 1)
	file.close()
	return validate(bytes)

func build(validated: Dictionary) -> MeshInstance3D:
	var vertices: PackedVector3Array = validated.get("vertices", PackedVector3Array())
	if vertices.is_empty():
		return null
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# glTF counterclockwise winding; Godot uses clockwise.
	var normals: PackedVector3Array = validated.get("normals", PackedVector3Array())
	var uvs: PackedVector2Array = validated.get("uvs", PackedVector2Array())
	for index in range(0, vertices.size(), 3):
		for i in [index,index+2,index+1]:
			if not normals.is_empty():
				surface.set_normal(normals[i])
			if not uvs.is_empty():
				surface.set_uv(uvs[i])
			surface.add_vertex(vertices[i])
	if normals.is_empty():
		surface.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	return node
