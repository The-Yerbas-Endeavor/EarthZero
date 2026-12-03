# Blender export compatibility test

This is a development-only check, not a dependency for players. Install Blender and Godot 4 using existing free tools. From the repository root:

```sh
work=$(mktemp -d)
blender --background --factory-startup --python-exit-code 1 --python tools/export_blender_fixture.py -- "$work/triangle.glb"
godot --headless --path client --script res://tests/blender_glb_test.gd -- "$work/triangle.glb"
```

The generator creates original triangle geometry, UVs, normals and a single metallic/roughness PBR material and exports through Blender's native GLB exporter. The test reads the unmodified exported bytes via the restricted Earth Zero importer and checks geometry counts, attributes, mesh construction and material properties. A rejection is a compatibility failure, not permission to rewrite the input or bypass validation. Record Blender version, Godot version and test output. Delete the temporary directory when finished.

The test does not establish general Blender compatibility or visual correctness. No external assets or paid services are required. Blender is not required by the normal client or synthetic regression suite. The actual exporter output must be tested before claiming compatibility.
