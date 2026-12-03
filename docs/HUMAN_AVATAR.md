# Human avatar — anatomy and motion foundation

Updated 2026-12-03 Pacific. The avatar is the owner's primary visual focus. Start with one convincing human, then grow appearance and personality options. Hyperrealism remains the target; this starter does not yet achieve film or AAA character fidelity. VR is deferred.

## Current asset

The fixed trusted avatar uses five CC0 generated CharacterCreator/MakeHuman parts: body/face, T-shirt, jeans, shoes and short hair. Ten meshes total 46,828 triangles, with a 53-joint body rig and four matching follower rigs. Skin, eyebrows, eyelashes, sclera, iris, cornea, teeth and tongue have separate materials; source maps include skin pore normals. Hair/alpha edges use anisotropic mipmapped filtering and alpha-to-coverage under the existing 4x MSAA renderer.

Runtime GLBs total 4,904,424 bytes. Original and derived GLBs together total 15,884,360 bytes. Original source bytes, license notes, pinned upstream commit and SHA-256 records are preserved. See [attribution and reproducible offline conversion](../client/art/human/ATTRIBUTION.md). All five derivatives were reproduced byte-for-byte using the existing lockfile-pinned tools. No upstream GPL application code, paid API, account, network fetch or new runtime dependency is included.

The previous tevy Casual Walker source and derivative remain preserved in `client/art/avatar`; they are no longer loaded by the default avatar. Its custom explorer shader is also retained as legacy work. The new model uses native source PBR materials. A trial AI texture atlas did not meet the anatomical/UV fidelity target and is not shipped.

## Runtime behavior

`genesis_avatar.gd` loads only five fixed bundled paths via GLTFDocument. This does not broaden the restricted public GLB import profile. Matching bone names and rest transforms are checked before copying body poses to clothing and hair.

The source provides 12 procedural animation clips, including dedicated walk, run, jump, fall, land, breathing and look-around. Locomotion transitions blend over 0.16 seconds. Run is no longer accelerated walking. Speed-scaled playback preserves existing controller speeds. Breathing and look-around vary long idle; independent left/right blink morphs provide brief automatic blinks. This is not performance capture, conversational expression or a personality system.

The avatar is rotated into the existing controller's forward direction. A calibrated rest offset and a bounded correction based on skinned shoe sole vertices align idle/walking feet with the unchanged capsule floor. Running and airborne clips retain their vertical motion. This is whole-model sole alignment, **not foot IK**: foot sliding, uneven-ground placement and body/clothing intersections still need work. A real two-foot contact solver should precede complex terrain.

Player physics, 2 m capsule, camera, keyboard/controller mappings, EZ-ID and travel remain unchanged. The same avatar instance survives travel and resets its pose. Appearance and behavioral presentation must remain separate from the persistent identity.

## Evidence and limits

Local pinned Godot 4.4.1: all 16 self-contained Godot suites, launch smoke, seven Python tests and three world manifests passed. Avatar checks cover skeleton/part synchronization, actual thigh motion, dedicated locomotion states, blink channels, sole alignment, travel/reset, identity and capsule preservation. Portal tests cover deterministic bounded gravel and private-world isolation. Python tests cover provenance, exact hashes, payload budgets and embedded extension-free runtime data.

Actual desktop captures on NVIDIA GTX 1080 Ti, GL Compatibility, 1440x900 were inspected for face/body materials, shoes, portal and movement in both worlds. The scripted probe walked 7.93 m, jumped 1.32 m and landed in each world. VSync-on median frame-loop intervals were 16.646 / 16.677 ms; p95 16.973 / 18.633 ms. See [movement report](evidence/human-foundation-movement.json). The final probe completed with exit 0. An earlier run wrote success but was terminated during shutdown (exit 143); the repeat resolved the process-exit uncertainty, not the existing renderer diagnostics.

Five additional portal/character views sampled 180 uncapped frame-loop intervals each: median 0.823–1.407 ms and p95 2.366–3.388 ms, 72–167 draw calls. See [view report](evidence/human-foundation-views.json). These are short frame-loop measurements, not isolated GPU timings or a low-end performance guarantee. Hardware/controller acceptance and owner visual acceptance remain outstanding.

Existing HDR metadata warnings and two 87,380-byte sky-texture shutdown diagnostics remain. A Forward+ experiment produced Vulkan device-loss/driver crashes on this machine; the shipped default remains GL Compatibility. No SSAO/SSIL/SSS claim is made.

## Next fidelity gates

1. Refine face close-ups first: eyelid/eyelash edges, corneal depth, hairline/silhouette, skin roughness and subtle expressions. The present eyes/hair are visibly synthetic; this is the largest remaining gap.
2. Improve clothing folds and dedicated foot contact. Inspect front, profile, movement, and lighting in both worlds before expanding the scene.
3. Restore a small reviewed subset of source appearance morphs with clothing-fit tests and bounded local profiles. Originals retain 92 morphs; runtime currently retains only the two blink channels. No customization UI exists yet.
4. Add independent expression/gesture/posture preferences before optional conversational behavior. Do not derive personality from appearance or change EZ-ID when presentation changes. Broad personality variety is the long-term goal, not a claim of implemented infinite behavior.

## Reference direction

The owner requested Ready Player One avatar research. ILM's [production interview](https://www.fxguide.com/fxfeatured/ready-player-one-inside-the-oasis/) emphasizes distinct character identity and preserving performance. Use Parzival for recognizable humanity and personal styling, Art3mis for expressive facial readability, and Aech for future silhouette/material variety. Earth Zero's initial anatomy should remain naturally human; adopt believable material response and acting rather than copying the film's characters. Film imagery is not bundled in the repository.
