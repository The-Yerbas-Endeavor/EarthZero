# Blender export compatibility test

This is a development-only check, not a dependency for players. Install Blender and Godot 4 using existing free tools. On Ubuntu 26.04 with distribution Blender 5.0.1, install the exporter dependency with `sudo apt install python3-numpy` if missing. Verify with `blender --background --factory-startup --python-exit-code 1 --python-expr "import numpy; print(numpy.__version__)"`. Draco is not required for this uncompressed fixture. From the repository root:

```sh
work=$(mktemp -d)
blender --background --factory-startup --python-exit-code 1 --python tools/export_blender_fixture.py -- "$work/triangle.glb" &&
test -s "$work/triangle.glb" &&
godot --headless --path client --script res://tests/blender_glb_test.gd -- "$work/triangle.glb"
```

The generator creates original triangle geometry, UVs, normals and a single metallic/roughness PBR material and exports through Blender's native GLB exporter. The test reads the unmodified exported bytes via the restricted Earth Zero importer and checks geometry counts, attributes, mesh construction and material properties. A rejection is a compatibility failure, not permission to rewrite the input or bypass validation. Record Blender version, Godot version and test output. Delete the temporary directory when finished.

The test does not establish general Blender compatibility or visual correctness. No external assets or paid services are required. Blender is not required by the normal client or synthetic regression suite. The actual exporter output must be tested before claiming compatibility.

## Observed export (2026-12-02 Pacific)
Blender 5.0.1 / Khronos glTF Blender I/O v5.0.21, NumPy 2.3.5, Godot 4.7.2. Original 1192-byte GLB, BIN 104 bytes, SHA-256 b1e33bcd3e0f7f213732e2661bbd09c8f7e03e0c35637794dadc9aabf090e7c5. Export succeeded after NumPy installation. Import failed on main 50a7d2a; JSON contains scenes[0].name = "Scene", rejected by the previous strict scene allowlist. Named-scene correction and synthetic regression tests are included; the original bytes were subsequently accepted by Godot 4.7.2 on the corrected branch at 3a4df433636363b12e8481651219c507b64efe6e. Draco library warning was nonfatal.

### Acceptance evidence
Owner ran both `glb_test.gd` and `blender_glb_test.gd` on the corrected branch. Both exited successfully, and the latter printed `Original Blender GLB accepted: b1e33bcd3e0f7f213732e2661bbd09c8f7e03e0c35637794dadc9aabf090e7c5`. This establishes one real Blender export's geometry, normals, UVs and material acceptance without modifying its bytes. General compatibility, visual acceptance and pinned Godot CI remain separate.
