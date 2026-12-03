# Human explorer — small character foundation

The owner identified the block avatar as incompatible with the desired GTA/Red Dead level of naturalism. `client/genesis_avatar.gd` now displays a clothed, human-proportioned skinned model instead of rigid boxes. This is a concrete starting improvement, not a claim of AAA character fidelity or final visual acceptance. Facial detail, skin/hair shading, clothing detail and locomotion still need refinement.

## Asset and runtime

Casual Walker v1 by tevy, CC0-1.0: hoodie, jeans and trainers; 27,997 triangles; 55-joint skeleton; embedded skin/clothing albedo, normal and roughness maps. The source includes idle, walk, wave and look-around clips. Original compressed bytes are retained alongside the offline-decoded Godot 4.4.1 derivative, totaling 5,163,756 bytes. See [attribution and reproduction](../client/art/avatar/ATTRIBUTION.md) and [hash manifest](../client/art/avatar/sources.json).

The source requires meshopt/quantization/Basis extensions unavailable in the pinned runtime. The optional, lockfile-pinned `tools/avatar-conversion` helper decodes them offline into ordinary GLB geometry and PNG maps, retaining the rig and animations. No conversion dependency, network, paid service or account is needed during play. No proprietary game character assets were used.

The runtime uses Godot's native GLTFDocument only for the fixed trusted `res://art/avatar/explorer.glb` path. It does not route imported user GLBs through the native loader or expand the restricted public asset profile. Python checks enforce exact hashes, a 6 MB source-plus-derivative budget, no external buffers/images or required extensions in the derivative, embedded PNG maps, expected skeleton and triangle count.

The model's feet-origin is offset -1 m under the existing player capsule center and rotated from +Z to the controller's -Z forward convention. Capsule dimensions, camera, controls, movement speed, player identity and travel remain unchanged. The same avatar instance survives travel.

## Current material and motion refinement — 2026-12-03 Pacific

The portal milestone adds a source-map-preserving shader with asset-specific skin/knit/denim response and derivative-filtered microdetail. Authored look-around now interrupts long idle; additive sprint arm/spine, airborne limb flexion and landing response are evaluated without bone-pose accumulation. The original -1 m feet offset and player physics remain unchanged. See [LANDING_PORTAL.md](LANDING_PORTAL.md) for implementation, regression evidence and limitations. This improves presentation without replacing the source face/hair/geometry or claiming photorealistic completion.

## Previous animation baseline (superseded by refinement above)

An AnimationPlayer evaluates authored idle/walk skeletal animation manually in the movement update, with 0.18 s transitions and movement-direction turning. Sprint currently uses faster walk playback; it is not a dedicated running capture, and foot sliding is possible at the existing 4/8 m/s controller speeds. Airborne motion holds the launch pose until landing rather than pretending a proper jump animation exists. Travel resets bones and returns to idle. No foot IK, root-motion locomotion, facial animation, cloth simulation or customization UI was added.

Dedicated jog/run/jump/landing clips, gait speed matching and grounded feet are the next character work. Preserve existing movement behavior until intentional gameplay changes are tested. Do not call the current character hyperrealistic or equivalent to GTA/Red Dead production assets.

## Verification — 2026-12-02 Pacific

Pinned Godot 4.4.1: avatar regression checks skin/normal textures, a live 55-bone rig, actual thigh rotation under animation, idle/walk/run/airborne transitions, reset after travel, the unchanged 2 m capsule and preserved player/EZ-ID. All 15 self-contained Godot suites plus launch smoke passed; five Python tests passed. Existing scene, import, library, asset, package, gateway and Frontier mission tests remain active.

Actual in-engine front close-up and both worlds' gameplay captures were inspected: human head/hands/body proportions, clothing, skinned silhouette, feet placement and material visibility. The desktop probe walked ~7.93 m, jumped ~1.32 m and landed in each world. On GTX 1080 Ti / GL Compatibility / 1440×900, VSync-on median frame times were 16.662 ms (Genesis) and 16.668 ms (Frontier), with p95 16.995 / 19.909 ms over 180 samples each. See [recorded report](evidence/human-avatar-verification.json). This is short scripted desktop evidence, not physical controller acceptance or an uncapped/low-end benchmark.

The existing HDR metadata warnings and two sky-texture renderer-shutdown warnings remain as documented in WORLD_BACKGROUNDS.md. They are not hidden by the avatar change.
