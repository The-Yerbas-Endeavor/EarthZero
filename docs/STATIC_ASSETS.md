# Static GLB profile — experimental foundation
GLB 2.0 with one JSON and one embedded BIN chunk; one scene/node/mesh/primitive; float32 POSITION triangles, optionally indexed with unsigned 8/16/32-bit scalar indices. Contiguous position data followed by index data with up to three padding bytes. Limits: 2 MiB, 30000 source vertices and 30000 expanded triangle vertices, ±100 m coordinates, nondegenerate triangles. Index bounds and buffer lengths validated before mesh construction. No external URIs, transforms, materials, textures, animations, extensions or scripts. SHA-256 digest and generated normals. Existing unindexed files remain supported. Ordinary Blender exports often include normals, UVs, multiple primitives or other layouts and are not generally supported yet. Not exposed in game UI or world packages. JSON duplicate-key rejection and wider hostile-file robustness remain pending.

## Vertex attributes
Optional float32 NORMAL (unit vectors within tolerance) and TEXCOORD_0 (finite, bounded UVs) are supported, with one tightly packed accessor per attribute. Order remains POSITION, optional NORMAL, optional TEXCOORD_0, optional indices. Imported normals and UVs survive index expansion and mesh construction; normals are generated if absent. Textures, arbitrary buffer layouts, and general Blender export compatibility remain unsupported.

## Flexible layouts
Accessor references may be reordered; buffer views support bounded offsets and aligned vertex strides. This supersedes the fixed-order restriction above. Synthetic reordered and invalid-offset tests added. Real Blender exports, transforms, materials and textures are not yet verified or generally supported.


## Basic PBR materials
A single referenced material (index 0) is supported. Optional name and pbrMetallicRoughness fields are accepted; baseColorFactor must contain four finite numbers in [0,1], and metallicFactor and roughnessFactor must be finite numbers in [0,1]. Defaults follow glTF: white, metallic 1, roughness 1. Linear RGB is converted to Godot's sRGB albedo color; the supported rendering mode is opaque (alpha does not enable transparency). The material is assigned to the mesh surface as StandardMaterial3D. Material-free files retain previous behavior. Unreferenced materials, additional materials, textures, extensions, custom shaders, and explicit alpha modes are rejected. This supersedes earlier material restrictions above, but does not establish general Blender compatibility. Synthetic tests cover defaults, explicit factors, mesh assignment and malformed or unsupported inputs.

## Named scene metadata
An optional string scene name is accepted as inert metadata. Other unsupported scene properties remain rejected. This addresses a structural rejection observed in a real Blender 5.0.1 export; the original 1192-byte Blender export passed the corrected importer and mesh/material test under Godot 4.7.2. Visual acceptance and wider compatibility remain pending.
