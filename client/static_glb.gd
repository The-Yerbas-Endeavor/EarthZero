extends RefCounted
## Deliberately restricted GLB 2.0 profile: one untextured triangle mesh.
## Does not execute Godot's generic glTF importer or allocate GPU resources.
const MAX_BYTES = 2097152
const MAX_VERTICES = 30000
const MAX_INDICES = 30000

## Public, engine-independent description of the implemented restricted profile.
## This describes compatibility, not a security certification or a full glTF schema.
func compatibility_profile() -> Dictionary:
	return {
		"profile_id": "ez.asset.glb.static",
		"profile_version": 1,
		"format": "GLB",
		"format_version": 2,
		"limits": {
			"file_bytes": MAX_BYTES,
			"source_vertices": MAX_VERTICES,
			"expanded_vertices": MAX_INDICES,
			"triangles": int(MAX_INDICES / 3.0),
			"scenes": 1, "nodes": 1, "meshes": 1, "primitives": 1,
			"buffers": 1, "materials": 1,
			"position_abs_meters": 100,
			"uv_abs": 1000,
			"normal_squared_length_tolerance": 0.02
		},
		"geometry": {
			"primitive_mode": 4,
			"required_attributes": {"POSITION": {"component_type": 5126, "type": "VEC3"}},
			"optional_attributes": {
				"NORMAL": {"component_type": 5126, "type": "VEC3"},
				"TEXCOORD_0": {"component_type": 5126, "type": "VEC2"}
			},
			"optional_indices": {"component_types": [5121,5123,5125], "type": "SCALAR"},
			"buffer_layout": "bounded embedded buffer views; independent accessor order; aligned offsets and vertex strides",
			"vertex_stride_bytes_max": 252,
			"degenerate_triangles": "rejected"
		},
		"materials": {
			"optional": true,
			"reference_index": 0,
			"model": "pbrMetallicRoughness",
			"baseColorFactor": {"count": 4, "range": [0,1], "default": [1,1,1,1], "rgb_space": "linear"},
			"metallicFactor": {"range": [0,1], "default": 1},
			"roughnessFactor": {"range": [0,1], "default": 1},
			"rendering": "opaque only; alpha does not enable transparency",
			"explicit_alpha_mode": false
		},
		"metadata": {"scene_name": "optional string", "node_name": "optional", "mesh_name": "optional", "material_name": "optional string", "asset_generator": "optional"},
		"unsupported": ["external_uris","textures","extensions","transforms","multiple_primitives","multiple_nodes","multiple_meshes","multiple_materials","skinning","morph_targets","animations","custom_shaders","scripts","explicit_alpha_modes","double_sided"],
		"source_integrity": {"algorithm": "SHA-256", "preserve_original_bytes": true},
		"validation_required": true,
		"world_asset_references_supported": false,
		"compatibility_scope": "restricted static profile; not general Blender or glTF compatibility"
	}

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

func unit_factor(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0.0 and value <= 1.0

func material_data(doc: Dictionary, primitive: Dictionary) -> Dictionary:
	if not doc.has("materials"):
		return {} if primitive.has("material") else {"present": false}
	var materials: Variant = doc["materials"]
	if not materials is Array or materials.size() != 1 or not integer(primitive.get("material"),0,0):
		return {}
	var entry: Variant = materials[0]
	if not keys_are(entry, [], ["name","pbrMetallicRoughness"]):
		return {}
	if entry.has("name") and not entry["name"] is String:
		return {}
	var pbr: Variant = entry.get("pbrMetallicRoughness", {})
	if not keys_are(pbr, [], ["baseColorFactor","metallicFactor","roughnessFactor"]):
		return {}
	var color: Variant = pbr.get("baseColorFactor",[1.0,1.0,1.0,1.0])
	if not color is Array or color.size() != 4:
		return {}
	for channel in color:
		if not unit_factor(channel):
			return {}
	var metallic: Variant = pbr.get("metallicFactor",1.0)
	var roughness: Variant = pbr.get("roughnessFactor",1.0)
	if not unit_factor(metallic) or not unit_factor(roughness):
		return {}
	return {"present":true,"color":Color(float(color[0]),float(color[1]),float(color[2]),float(color[3])),"metallic":float(metallic),"roughness":float(roughness)}

func layout(doc: Dictionary, a: Dictionary, count: int, width: int, target: int, limit: int) -> Dictionary:
	if not keys_are(a,["bufferView","componentType","count","type"],["byteOffset","min","max"]) or not integer(a["bufferView"],0,doc["bufferViews"].size()-1):
		return {}
	var v: Variant = doc["bufferViews"][int(a["bufferView"])]
	if not keys_are(v,["buffer","byteLength"],["byteOffset","target","byteStride"]) or v["buffer"] != 0 or v.get("target",target) != target:
		return {}
	if not integer(v.get("byteOffset",0),0,limit) or not integer(v["byteLength"],1,limit) or not integer(a.get("byteOffset",0),0,limit):
		return {}
	var start := int(v.get("byteOffset",0))
	var length := int(v["byteLength"])
	var relative := int(a.get("byteOffset",0))
	var stride := width
	if v.has("byteStride"):
		if target != 34962 or not integer(v["byteStride"],width,252) or int(v["byteStride"]) % 4 != 0:
			return {}
		stride = int(v["byteStride"])
	var alignment := 4 if target == 34962 else width
	if relative % alignment != 0 or (start+relative) % alignment != 0 or start+length > limit or relative+(count-1)*stride+width > length:
		return {}
	return {"start":start+relative,"stride":stride}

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
	if not keys_are(doc, ["asset","scene","scenes","nodes","meshes","buffers","bufferViews","accessors"], ["materials"]):
		return {}
	if not keys_are(doc["asset"], ["version"], ["generator"]) or doc["asset"]["version"] != "2.0" or doc["scene"] != 0:
		return {}
	for key in ["scenes","nodes","meshes","buffers"]:
		if not doc[key] is Array or doc[key].size() != 1:
			return {}
	if not keys_are(doc["scenes"][0], ["nodes"], ["name"]):
		return {}
	if doc["scenes"][0].has("name") and not doc["scenes"][0]["name"] is String:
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
	if not keys_are(primitive, ["attributes"], ["mode","indices","material"]) or primitive.get("mode",4) != 4 or not keys_are(primitive["attributes"], ["POSITION"], ["NORMAL","TEXCOORD_0"]):
		return {}
	var material := material_data(doc, primitive)
	if material.is_empty():
		return {}
	var indexed: bool = primitive.has("indices")
	var attributes: Dictionary = primitive["attributes"]
	var total := attributes.size() + (1 if indexed else 0)
	if not doc["accessors"] is Array or doc["accessors"].size() != total or not doc["bufferViews"] is Array or doc["bufferViews"].is_empty() or doc["bufferViews"].size() > total:
		return {}
	var references: Array = attributes.values()
	if indexed:
		references.append(primitive["indices"])
	var seen: Array = []
	for ref in references:
		if not integer(ref,0,total-1) or seen.has(int(ref)):
			return {}
		seen.append(int(ref))
	var buffer: Variant = doc["buffers"][0]
	if not keys_are(buffer,["byteLength"]) or not integer(buffer["byteLength"],1,binary_size) or binary_size-int(buffer["byteLength"]) > 3:
		return {}
	var limit := int(buffer["byteLength"])
	var pos_access: Variant = doc["accessors"][int(attributes["POSITION"])]
	if not pos_access is Dictionary or not integer(pos_access.get("count"),3,MAX_VERTICES):
		return {}
	var count := int(pos_access["count"])
	if not indexed and count % 3 != 0:
		return {}
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	for semantic in ["POSITION","NORMAL","TEXCOORD_0"]:
		if not attributes.has(semantic):
			continue
		var components := 2 if semantic == "TEXCOORD_0" else 3
		var a: Variant = doc["accessors"][int(attributes[semantic])]
		if not a is Dictionary or a.get("componentType") != 5126 or a.get("count") != count or a.get("type") != ("VEC2" if components == 2 else "VEC3"):
			return {}
		var span := layout(doc,a,count,components*4,34962,limit)
		if span.is_empty():
			return {}
		for i in range(count):
			var at: int = offset+8+span["start"]+i*span["stride"]
			var x := bytes.decode_float(at)
			var y := bytes.decode_float(at+4)
			if not is_finite(x) or not is_finite(y):
				return {}
			if components == 2:
				if absf(x)>1000.0 or absf(y)>1000.0:
					return {}
				uvs.append(Vector2(x,y))
			else:
				var point := Vector3(x,y,bytes.decode_float(at+8))
				if not point.is_finite():
					return {}
				if semantic == "POSITION":
					if absf(point.x)>100 or absf(point.y)>100 or absf(point.z)>100:
						return {}
					vertices.append(point)
				else:
					if absf(point.length_squared()-1.0)>0.02:
						return {}
					normals.append(point.normalized())
	if indexed:
		var ia: Variant = doc["accessors"][int(primitive["indices"])]
		if not ia is Dictionary or ia.get("type") != "SCALAR" or not integer(ia.get("count"),3,MAX_INDICES):
			return {}
		var component: Variant = ia.get("componentType")
		if component != 5121 and component != 5123 and component != 5125:
			return {}
		var width := 1 if component == 5121 else (2 if component == 5123 else 4)
		var index_count := int(ia["count"])
		if index_count % 3 != 0:
			return {}
		var span := layout(doc,ia,index_count,width,34963,limit)
		if span.is_empty():
			return {}
		var expanded := PackedVector3Array()
		var expanded_normals := PackedVector3Array()
		var expanded_uvs := PackedVector2Array()
		for i in range(index_count):
			var at: int = offset+8+span["start"]+i*span["stride"]
			var idx: int = bytes[at] if width == 1 else (bytes.decode_u16(at) if width == 2 else bytes.decode_u32(at))
			if idx >= count:
				return {}
			expanded.append(vertices[idx])
			if not normals.is_empty():
				expanded_normals.append(normals[idx])
			if not uvs.is_empty():
				expanded_uvs.append(uvs[idx])
		vertices = expanded
		normals = expanded_normals
		uvs = expanded_uvs
		count = index_count
	for index in range(0, count, 3):
		if (vertices[index+1]-vertices[index]).cross(vertices[index+2]-vertices[index]).length_squared() < 0.000000000001:
			return {}
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return {"vertices": vertices, "normals": normals, "uvs": uvs, "sha256": context.finish().hex_encode(), "triangles": count / 3, "material": material}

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
	var data: Dictionary = validated.get("material", {})
	if data.get("present", false):
		var material := StandardMaterial3D.new()
		var linear_color: Color = data["color"]
		material.albedo_color = linear_color.linear_to_srgb()
		material.metallic = data["metallic"]
		material.roughness = data["roughness"]
		# The supported glTF alpha mode is OPAQUE (default).
		surface.set_material(material)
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
