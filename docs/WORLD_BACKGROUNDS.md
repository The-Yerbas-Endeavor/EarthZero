# Bundled arrival presentation — small realistic starting point

The original repeated spires/rings/hills have been replaced by a photographed cloud-and-hill panorama and a small material/detail pass on Genesis/Earth Zero and Frontier. This follows the owner's clarified scope: a basic realistic starting point, not a finished cinematic or full environment. The complete game is not yet hyperrealistic; the avatar, broad box-shaped buildings, platform edges and terrain remain prototypes.

## Implementation and reuse

`client/world_background.gd` supplies a PanoramaSkyMaterial, restrained sunlight/exposure, world-scale concrete and soil with albedo/normal/AO/roughness maps, small edge chamfers, window frames, panel seams and gateway light strips. The same local materials are shared between both worlds. There are 40 extra static mesh instances in Genesis and 21 in Frontier, replacing 245 distant skyline instances per world. No new collision bodies or processing callbacks. Thin facade details are decorative and confined to existing structures; they do not add rooms or accessible interiors.

`WorldCatalog.prepare()` constructs the trusted presentation after validating the bundled scene. `prepare_scene()` remains untouched, so Sandbox/imported/library scenes get no textures, facade details or label resizing. Existing box collision sizes/transforms, player, spawn, interactions, identity and mission data are unchanged. Beveled visual meshes retain original outer bounds. Existing bundled world signs are smaller so they no longer dominate the arrival view; nearby HUD interaction prompts remain intact.

`main.activate_world()` selects the sky and restores original environment/sun energy/color/rotation for private worlds. Failed travel does not replace the active presentation. The sunlight direction approximates the panorama's brightest sun pixel (1255,485 of 2048×1024), using Godot's equirectangular mapping: elevation 4.75°, yaw -40.6°. No renderer change, custom shader, external runtime server, paid service or new library dependency.

To add another trusted preset, extend the explicit bundled catalog and presentation selection, choose small local materials, and add collision-equivalence/fallback tests. Do not expose script/material paths in imported JSON. Texture decoding is cached across travel; mipmaps are derived in memory. The source-tree client can run from a fresh clone without an editor import pass because images are loaded from bundled bytes. Future export presets must retain these raw `art/arrival/*.hdr` and `*.jpg` files; exported builds have not been verified.

## Sources and budget

Seven CC0 files from Poly Haven: Kloppenheim 06 panorama (Greg Zaal), Concrete Floor 02 and Brown Mud 03 material maps (Rob Tuytel). Source payload is **8,979,114 bytes**, with a 10 MB regression budget. See [attribution](../client/art/arrival/ATTRIBUTION.md) and [exact sources/hashes](../client/art/arrival/sources.json). These are free licensed photographic assets, not original Earth Zero photography. Original facade/chamfer code remains repository source. The asset license does not establish a repository-wide software license.

## Verification — 2026-12-02 Pacific

Baseline main 84aba44 / Genesis CI 47056359410 was green; no open PRs. Local pinned Godot 4.4.1: all 15 self-contained test scripts, 120-frame launch smoke and asset-profile export passed. Four Python tests and three manifests passed. The corrupt-profile fixture still emits its intentional parser diagnostic; it was inspected rather than suppressed in repository tests. Optional real Blender fixture testing was not repeated; no asset importer changes.

The extended background test compares every static collision shape, transform, layer and mask against the original scene, plus interactions/spawn/player/identity, material/sky loading, bevel bounds, failed travel, geometry budget and private-world lighting reset. Asset CI verifies source hashes, authors/license records and aggregate file size.

Actual gameplay screenshots at spawn and after movement were inspected on Godot 4.4.1, GL Compatibility, NVIDIA GTX 1080 Ti, 1440×900. Confirmed photographed clouds, tiled ground detail, less intrusive labels, window framing, visible avatar/mission markers and unchanged paths. The desktop probe walks ~7.93 m, jumps ~1.32 m and lands successfully in each world; travel occurs through the normal game method. This is scripted desktop verification, not physical keyboard/controller acceptance.

With VSync enabled, 180 rendered-frame samples per world measured median 16.661 ms / p95 18.882 ms for Genesis and median 16.674 ms / p95 17.522 ms for Frontier. These short observations on this machine are not an uncapped GPU benchmark or a low-end performance guarantee. See [recorded report](evidence/arrival-verification.json).

Reproduce with an absolute writable test-data directory to isolate player data:

```sh
XDG_DATA_HOME=/absolute/test-data godot --path client --script res://tools/capture_arrival.gd -- /absolute/captures
godot --headless --path client --script res://tests/background_test.gd
python3 -m unittest discover -s tests -v
```

## Remaining limitations

Using a normalized absolute XDG_DATA_HOME eliminated the earlier shader-cache write errors in this environment. The original HDR file includes GAMMA and PRIMARIES metadata Godot reports as unsupported; the file is preserved unchanged. Two 87,380-byte sky-texture cleanup warnings still appear on desktop renderer shutdown, including after explicitly clearing the environment and allowing cleanup frames. No clean desktop shutdown is claimed; investigate this before treating the renderer as production-ready. Headless tests have no unexpected errors.

The panorama is distant photographic scenery with no positional parallax or traversable terrain. Source material repetition is visible over the large legacy platforms. No imported texture support, full physical light calibration, screen-space effects, dense vegetation, finished character, interior or general environment pipeline was added. Next visual work should refine a single small focal area, terrain/platform transitions and avatar realism, with owner feedback before expansion.
