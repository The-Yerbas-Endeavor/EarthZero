# Earth Zero — living development handoff

Updated 2026-12-02 Pacific / 2026-12-03 UTC. This is a checkpoint, not a live GitHub status feed. Verify current refs, open PRs and CI before writing; later merges supersede this snapshot.

## Resume first
- Repository: https://github.com/The-Yerbas-Endeavor/EarthZero
- Main at checkpoint: 4256179479bfcae3de10086fb1f43fd81631ccb2, merged PR #24 (asset import/preview UI). PR #23 merged at 54e7f964c3645960c0dda1cfdf03d2942c876e9c, CI 47049951400, 47049969417, 47049969411 passed.
- Current branch ci/unified-genesis: consolidate both Actions workflows into genesis.yml, preserving all existing tests; verify CI before merge. PR #24 was merged before its dedicated UI regression test was committed; desktop preview/controller acceptance and UI regression test remain outstanding.
- Owner verified both GLB regression suite and original Blender export at branch commit 3a4df433636363b12e8481651219c507b64efe6e, Godot 4.7.2. Original SHA-256 b1e33bcd3e0f7f213732e2661bbd09c8f7e03e0c35637794dadc9aabf090e7c5; Blender 5.0.1 / NumPy 2.3.5. See BLENDER_EXPORT_TEST.md. Visual acceptance pending.
- Next action: verify unified CI, then add the missing asset panel regression test and perform desktop import/preview acceptance. Licensing before sharing; revision updates and world asset references remain unimplemented.
- Check for other open PRs, changes since checkpoint, failed CI and review findings. Do not duplicate PR #19 or restart completed work. Documentation may have advanced main without changing runtime.
- PR #18 reported successful workflows 47045375710, 47045381337, 47045381371. Synthetic tests are not proof of real Blender compatibility.

## Read in order
Root AGENTS.md; this file; DEVELOPMENT.md; DEVELOPMENT_HISTORY.md; ARCHITECTURE.md; FOUNDATION.md, EZUP.md, EZWF.md, EZ-ID.md, EZ-AI.md, EZ-CAP.md; STATIC_ASSETS.md, WORLD_PACKAGES.md and task-specific code/tests. Founding specs are reconstructed v0.1.0 drafts, not finalized standards.

## Current implementation
Godot 4 GDScript, Linux-first, GL Compatibility renderer, local JSON worlds. CI pinned to Godot 4.4.1 stable; desktop previously reported 4.7.2. No mandatory backend or paid APIs. Launch with git pull on main and godot --path client (use actual checkout and executable). Existing user data and identities must be preserved.

Playable inhabitant with movement, sprint, jump, mouse camera and persistent local EZ-ID; founding world, Frontier, predefined interactions, safe gateway travel, Creation Laboratory brief export, validated external JSON import to private Sandbox, persistent local world library, experimental .ezw packages, unified gateway picker, controller mappings, temporary procedural animated explorer avatar. PS5-style controller physically verified; Xbox hardware, gateway dialog and avatar visual acceptance not established. User verified Frontier travel and interactions, Aurora Outpost AI-created scene exploration and library persistence across restart. No multiplayer, authenticated global identity or hosting network.

## Code map
- client/main.gd orchestration: player, camera, physics, world activation, travel, UI and avatar. Separate responsibilities incrementally.
- player_profile.gd local UUID; controls.gd shared InputMap; genesis_avatar.gd rigid-part procedural character (not skeletal).
- world_loader.gd, world_catalog.gd, capability_registry.gd: bounded scene construction, trusted catalog and reviewed capabilities.
- scene_importer.gd: external scene and spawn validation; creation_brief.gd and creation_panel.gd: external AI instructions.
- local_library.gd, library_panel.gd, world_package.gd: persistence and portable package handling; gateway_panel.gd: destination UI.
- static_glb.gd: restricted parser and mesh builder; tests/glb_test.gd synthetic fixtures. PR #19 adds tests/blender_glb_test.gd and tools/export_blender_fixture.py.
All above client filenames are relative to client/ unless specified.

## Controls
WASD / left stick movement; mouse / right stick camera; Space / Cross or A jump; E / Square or X interact; Shift / held L3 sprint; F7 / Triangle or Y library; Options/Menu game menu; F6 or menu return from private worlds. Gateway D-pad up/down, Cross/A confirm, Circle/B cancel. Deadzone 0.2. Preserve keyboard/mouse and controller behavior.

## World and package invariants
Reserved IDs: Earth Zero 00000000-0000-4000-8000-000000000001; Sandbox ...0002; Frontier ...0003 (same prefix). Local worlds generated UUIDs. Validate before changing active world; failed travel preserves current world. Private by default. EZ-ID is local UUID, not authenticated.
Current .ezw is bounded UTF-8 JSON, not final proposed archive. package_version, world_revision, license, record (world UUID/name, original recorded importer, scene and SHA-256). CC0-1.0, CC-BY-4.0, CC-BY-SA-4.0; sender confirms redistribution rights; imported license retained and cannot be changed on re-export. Duplicate IDs rejected. Attribution is not authenticated authorship; hash is not proof of authorship. No embedded assets, signatures or revision migration. Export of previously unlicensed local record does not permanently assign license to original. Strict duplicate-key rejection and filesystem hardening outstanding.

## Asset baseline
GLB 2.0 one scene/node/mesh/triangle primitive, one JSON/BIN chunk, embedded buffers; float32 POSITION, optional NORMAL and TEXCOORD_0, optional u8/u16/u32 indices, bounded independent views/offsets/aligned strides. 2 MiB file, 30k source/expanded vertices, 10k triangles, +/-100 m positions; finite bounded UV, near-unit normals, nondegenerate triangles; SHA-256 source bytes. One referenced untextured opaque PBR material with baseColorFactor, metallicFactor, roughnessFactor; glTF defaults; linear RGB converted to sRGB for Godot StandardMaterial3D. No textures, extensions, explicit alpha modes, transforms, multiple nodes/meshes/primitives, skinning or morphs. Local asset storage and F8 private asset import/preview UI are implemented; UI acceptance and package embedding remain pending. Preserve original source bytes. No general Blender or production security claim.

## Next milestones
Real Blender export evidence; documented machine-readable compatibility profile; content-addressed local asset storage and permanent asset IDs; import/preview UI; licensing and placement; bounded transform and separate collision support; world references and portable assets; expanded materials/textures. Avoid infrastructure-only development: deliver a small polished playable mission with objectives, collection, inventory, doors/switches and puzzles. Later avatar customization, community creation, multiplayer and independent hosting. See ARCHITECTURE.md for boundaries.

## Continuity
Update this checkpoint on each milestone, blocker, change of direction or handoff. Include exact commits/PR links, test evidence and outstanding issues. Never claim success absent evidence. Fresh chat prompt: "Continue Earth Zero from repository AGENTS.md and docs/HANDOFF.md; verify live GitHub state and resume next implementation." No paid services, purchases, autonomous tasks, or Work-mode migration required by this project. Warn at natural milestones if context continuity becomes unreliable. No exact context percentage is available.
