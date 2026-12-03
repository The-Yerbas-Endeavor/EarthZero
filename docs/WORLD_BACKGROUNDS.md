# Bundled world test backgrounds — temporary stylized prototype

`client/world_background.gd` is original procedural client art: a complete horizon of tapered ivory towers, garden terraces, three solar rings, and two layers of low-poly hills. Earth Zero uses a turquoise morning palette; Frontier uses a peach/lavender horizon and taller spires. Native ProceduralSkyMaterial, ordinary materials and restrained depth fog work with GL Compatibility. No downloaded art, textures, custom shaders, paid services or new dependencies are required. No repository-wide license has been selected; do not infer a redistribution license from public visibility. No third-party art was added.

## Owner direction supersedes this prototype

The owner requires hyperrealism from the beginning, with very small Genesis/Earth Zero and Frontier environments. This skyline is stylized and does not meet that target. It is retained as a functional testing prototype; its successful tests and captures are not final visual acceptance. Next work follows [VISUAL_DIRECTION.md](VISUAL_DIRECTION.md), prioritizing a small realistic slice over more decorative geometry.

## Integration and reuse

`WorldCatalog.prepare()` adds one `WorldBackground` under the prepared bundled root. It is freed with that world during travel. `prepare_scene()` never adds it, so imported, library and Sandbox scenes remain untouched. `main.activate_world()` selects the matching environment only after successful preparation, and restores the original flat background, ambient lighting and sunlight for private worlds. Failed travel preserves the current presentation.

For another trusted bundled preset, extend the explicit ID handling in `environment_for()` and `build()` and the trusted catalog, then add regression coverage. Do not expose executable background scripts or arbitrary materials through imported JSON. Geometry construction and environment selection are separate so the helper can be reused without a second WorldEnvironment.

The backdrop contains 245 static MeshInstance3D children, six shared materials, no collision bodies, lights, labels or processing callbacks. Geometry centers are at least 150 m from the origin, beyond the current 80 m-wide playable platforms. Backdrop meshes do not cast shadows or obstruct the player's spring-arm collision. The existing gameplay geometry, spawn data, interactions and mission logic are unchanged.

## Verification and limits

On 2026-12-02 Pacific, tested with CI-pinned Godot 4.4.1: all 15 self-contained GDScript test scripts, launch smoke (120 frames), asset-profile export, three Python tests and all three manifests passed. The profile test intentionally writes `broken` JSON; its expected parser diagnostic was inspected and its preservation assertion passed. Optional Blender fixture testing was not repeated (no asset importer changes).

Actual 1440×900 desktop-rendered gameplay captures were inspected on NVIDIA GTX 1080 Ti / OpenGL Compatibility with Godot 4.4.1 and installed 4.7.2. Confirmed both sky palettes, layered horizons, ring/tower silhouettes, avatar and research/gateway marker visibility. Initial overbright lighting was reduced before final captures. Captures are not a manual controller playthrough or a low-end performance benchmark. Existing large billboard labels still obscure parts of the spawn view; label UX is outside this milestone.

The capture environment reported shader-cache write diagnostics and two sky-texture cleanup warnings at renderer shutdown; rendering completed, while headless gameplay checks were clean apart from the intentional corrupt-profile fixture. These desktop diagnostics remain a limitation to reproduce on a normal local launch, not evidence of a clean desktop log.

This is a static distant testing backdrop, not traversable terrain, weather, a city simulation or a general world-environment format. No dynamic reflections, expensive postprocessing, parallax simulation or animation. Low-end frame-rate measurement and physical keyboard/controller acceptance remain follow-up work.

Run the new regression with:

```sh
godot --headless --path client --script res://tests/background_test.gd
```

It checks repeated bundled travel, geometry bounds/budget, collision-free children, failed-travel preservation, private-world isolation and lighting reset. Genesis CI runs it alongside the existing gateway and Frontier mission tests.
