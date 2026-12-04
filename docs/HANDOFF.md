# Earth Zero — living development handoff

Updated 2026-12-03 Pacific. This is a checkpoint, not a live GitHub status feed. Verify current refs, open PRs and CI before writing; later merges supersede this snapshot.

## Permanent founding principle — 2026-12-03 Pacific

> **EarthZero is a universe, not a game engine. No single engine, operating system, hardware manufacturer or AI provider shall define its existence**

Established verbatim in FOUNDATION.md and surfaced in README.md, architecture, development rules and AGENTS.md so future contributors inherit it. Technology choices must preserve portable universe definitions, identities, state and original assets, with replaceable platform/provider boundaries and optional AI. Current Godot implementation and gameplay are unchanged; alternate runtimes and migration tooling remain future work. This permanent principle applies alongside the ongoing portal, station and avatar work.

Verified baseline [91f8dae](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/91f8dae02168b25dc3df94fee002b15b102a21ef), [Genesis CI 47252301105](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47252301105) successful, no open PRs. This is a documentation-only amendment; checked exact wording, cross-document consistency, local links and whitespace. No new runtime behavior or hardware support is claimed. Next: apply this decision rule to subsequent implementation milestones while continuing the existing visual work.

## Latest owner direction — circular cosmic jump portals

Owner requests round, Stargate-like portals with a cosmic spiral inside and entry by jumping into the ring. Implemented original circular metal frames, animated galaxy apertures, direct airborne crossing into Frontier/Genesis and assigned private worlds, dim blocked unassigned bays, full-capsule clearance and arrival cooldown. Optional E/controller directory remains available. See [COSMIC_PORTALS.md](COSMIC_PORTALS.md); this supersedes the older rectangular portal and shutter descriptions.

Baseline `67e009ed57abde95964198eb63038502008aa53c` and successful Genesis CI 47250180426 verified; main rechecked unchanged and no open PRs before publication. All 24 local Godot 4.4.1 suites, launch smoke, seven Python tests and three manifests passed. Actual desktop 4.7.2 jumps passed Genesis → Frontier, return, and a rotated private bay, all without a chooser and with identity preserved. Four final station views on 4.4.1 measured 1.037–1.624 ms median frame-loop intervals, 1.764–2.512 ms p95 (180 uncapped samples each), not isolated GPU timings. Exact reports are in docs/evidence/cosmic-portal-*.json. Physical controller and owner aesthetic acceptance remain pending; existing HDR/sky cleanup diagnostics are separate. Next: review ring/spiral appearance and arrival readability, then resume material/lighting and avatar face/hair/expression refinement. No VR work or claim of final hyperrealism.

Published [b3c9049](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/b3c9049f044287e415a80b8c105fe1ac8d301ebf); [Genesis CI 47251984821](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47251984821) passed. Published tree matched the locally tested tree. This follow-up records that evidence and limits the jump HUD instruction to bundled worlds that actually have rings; private imported return gateways keep their original interaction prompt. The jump regression passed again on both 4.4.1 and 4.7.2 after that prompt correction.

## Latest owner direction — Genesis as a central station

Owner requested a grand central station-like Genesis Plaza with portals to other worlds. Implemented a vaulted hall, stone piers, bronze ribs/inlays, clock, departure board and four private-world portal bays. Frontier retains the central gate. Private bays bind to actual validated library worlds; empty bays are visibly unassigned. Existing directory, travel validation, identity, missions, inventory and controller/menu changes are preserved. See [GENESIS_STATION.md](GENESIS_STATION.md).

Verified and pulled newer main before work: `6b3a7cc96baf732a496544af160a7a4e589c71b5`, successful CI 47247739595, no open PRs. This includes intervening community/persistence/controller work; do not regress it. All 23 local Godot suites, smoke, seven Python tests and three manifests passed. Station views on 4.4.1 and walking/jumping/landing on 4.7.2 were inspected; exact reports and limits are in the station document. Published [f3ea4ec](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/f3ea4ec902c02e43968e9b9bee0c84ae5e37b0cc); [Genesis CI 47249894676](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47249894676) passed, including the new station regression and existing community/gameplay checks. Published tree matched the locally tested tree. This following documentation checkpoint changes no runtime behavior. Next: owner review of hall scale/wayfinding, then material/lighting/service-facade refinement; keep avatar hair/skin/expression priorities.

## Latest correction — Godot 4.7 avatar import errors

Owner screenshot exposed 12 repeated sparse-index decode errors on Godot 4.7.2, missed by the 4.4.1-only CI runtime. Reproduced locally. The offline converter now emits dense accessors instead of shared sparse-index views. All five derived avatar parts were regenerated; decoded geometry/skinning/morph/animation arrays are identical, original upstream assets untouched. Runtime payload is now 6,020,916 bytes. The Python regression rejects sparse accessors in runtime derivatives.

Verification: all 16 Godot suites and launch smoke passed on both 4.4.1 and installed 4.7.2, seven Python tests and three manifests passed, and all five derivatives reproduced byte-for-byte. Desktop 4.7.2 front/profile/blink captures exited 0 with no glTF errors. See HUMAN_AVATAR.md and `docs/evidence/godot47-avatar-compatibility.json`. Existing HDR and sky-texture shutdown diagnostics remain separate. Baseline verified: main `84530f25cb83fc2c3491089b56030fa1cddf3170`, CI 47141559579 successful, no open PRs. Published [4e17dfc](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/4e17dfc459df4ec40a1716e4703ba99ab23557ab); [Genesis CI 47154004169](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47154004169) passed. Published tree matched the tested local tree. This following documentation checkpoint changes no runtime behavior.

Owner update: close the running game, run `git pull --ff-only` from the existing EarthZero checkout, then `godot --path client`. No profile deletion, cache reset or identity migration is needed. Resume avatar hair/skin/expression refinement after confirming the correction.

## Latest follow-up — face material correction

Fixed a native-GLB texture issue: avatar maps lacked mipmaps even with mipmapped filtering enabled. The runtime now generates/cache-shares mip chains without modifying source assets, with normalized normal-map levels. Soft eyebrow/eyelash transparency reduces visible speckling; the source eyelash geometry remains visible and blinking still closes the lids. See [HUMAN_AVATAR.md](HUMAN_AVATAR.md) for implementation, costs and repeatable front/profile/blink captures.

Before writes, verified main `e521434918304cf668dd9a041060bde9481982ec`, successful Genesis CI 47073258024, and no open PRs. Local checks: 16 Godot suites, smoke, seven Python tests, three manifests; all passed. Two desktop capture tools exited 0; reports are in `docs/evidence/face-refinement*.json`. Existing sky-texture shutdown warnings remain. Published [c18c29b](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/c18c29b6670db701c26583a89ecaf484a045030f); [Genesis CI 47141296931](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47141296931) passed. The published tree matched the locally tested tree. This follow-up documentation checkpoint changes no runtime code.

Next priority: hair silhouette/highlights, skin resolution, corneal depth and natural facial expression. Current art remains visibly synthetic. This small correction does not implement appearance customization, personality or VR.

## Latest milestone — modular human foundation

The avatar is now the primary visual focus: one realistic human first, with appearance and personality variety growing later. Ready Player One is a material/performance reference, not source character art. Five CC0 human/clothing/hair parts replace the previous default, with 53-bone synchronized rigs, dedicated run/jump/landing, blinking and bounded sole alignment. See [HUMAN_AVATAR.md](HUMAN_AVATAR.md) for exact source/license, asset budgets, tests, desktop evidence and limits. Existing identity, controls, physics and public import boundaries remain intact. No VR work or personality/customization UI is included.

Baseline verified before this milestone: main `e46f6beb00ae8fb83373e4f896d1c1d60ac50f8d`, [Genesis CI 47064755747](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47064755747) successful; no open PRs. Local verification: 16 Godot suites + smoke, seven Python tests, three manifests; all five converted assets reproduced byte-for-byte. Actual desktop views and successful movement measurements are recorded in `docs/evidence/human-foundation-*.json`; final movement capture exited 0 (an earlier run was terminated during shutdown after writing success). Published [535f8d0](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/535f8d025aaadf0cfd7032834ca2b7dc16548a33); [Genesis CI 47073016871](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47073016871) passed all stages, including avatar, portal, Python asset integrity and launch smoke. Remote tree matched the locally tested tree exactly. This subsequent documentation checkpoint does not change runtime.

Next action: refine eyelash/eye artifacts, hair and facial expression in close-up, then foot contact/clothing fit. Current art remains visibly synthetic and does not yet meet the hyperrealistic target. Do not expand worlds or claim infinite personalities. GL Compatibility remains default after unstable Forward+ experiments; existing sky shutdown diagnostics remain.

## Current owner direction — read before visual work

Hyperrealism is required from the beginning, including Genesis/Earth Zero and Frontier. Start with very small environments; prioritize fidelity over scope. The repeated stylized skyline has now been replaced by a small photographed-sky/material starting point. A skinned human now replaces the block avatar; full hyperrealistic environment/character acceptance remains outstanding. Read [VISUAL_DIRECTION.md](VISUAL_DIRECTION.md). Owner clarification: “minimal frames” means a basic visual starting point, not a full-fledged video rendering. Build a small in-engine presentation; no cinematic production or FPS requirement is implied.

Arrival presentation delivered in [aa53598](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/aa535980ec44a3096ac5b9d5d31314f732149117), Genesis CI [47059253963](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47059253963) passed; this is the verified baseline for the human-avatar change. The new milestone replaces the old skyline with a CC0 photographic panorama, concrete/soil material detail, chamfered visual edges and small facades. See WORLD_BACKGROUNDS.md and docs/evidence/arrival-verification.json. All 15 local Godot tests, launch smoke, asset export, four Python tests and three manifests passed. Rendered walking/jumping and both world views verified at 1440×900 on GTX 1080 Ti / Godot 4.4.1; VSync median ~16.7 ms. Desktop sky cleanup warnings remain unresolved; no final hyperrealistic acceptance is claimed.

## Human avatar update — owner steering

Delivered as [ffa5fa4](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/ffa5fa4422a04c7dc2044c02f68492eb98c6a366); Genesis CI [47061191849](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47061191849) passed. The documented offline conversion was rerun and reproduced the bundled GLB byte-for-byte.

The owner explicitly rejected the Minecraft-like block avatar and cited GTA/Red Dead as naturalistic fidelity references. `genesis_avatar.gd` now loads a fixed CC0 clothed human with a 55-bone rig and real skeletal idle/walk clips. Physics/camera/identity/travel unchanged. All 15 local Godot suites plus smoke and five Python tests passed; actual close-up and gameplay captures inspected, and walking/jumping/landing passed. See HUMAN_AVATAR.md for source, offline conversion, evidence and limits. Sprint uses faster walk playback and airborne pose is held; dedicated run/jump/IK and detailed character shading remain future work. Do not claim AAA quality achieved.

## Landing portal and explorer refinement — 2026-12-03 Pacific

Owner requested the portal and avatar together; no headset is available and VR was explicitly removed from the current focus. New manufactured portal detail uses five material batches, fixed signage and practical lighting, with original collision/travel behavior preserved. Explorer uses source-preserving skin/fabric shading, authored look-around and bounded additive sprint/airborne/landing poses. 4× MSAA and 4096 directional shadows enabled. All 16 local Godot tests, smoke, five Python tests and three manifests passed. Actual runtime visual/movement evidence and limits are in LANDING_PORTAL.md; source character fidelity, dedicated locomotion, surrounding terrain and sky cleanup warnings remain unfinished. Baseline e3a9fb5 / CI 47061443363 was verified green with no open PRs before work. Delivered directly to main as [d68e252](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/d68e2522ae152e4ea31a0d9bb0cb5064c711ed63); Genesis CI [47064548613](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47064548613) passed all stages, including the new portal batch/index regression and existing avatar/travel/mission/smoke checks.

## Previous stylized background milestone (superseded; 2026-12-02 Pacific)

Original reusable sky/horizon art was integrated with Earth Zero and Frontier; this is historical evidence for the now-replaced stylized prototype. See [WORLD_BACKGROUNDS.md](WORLD_BACKGROUNDS.md) for code paths, reuse, tests and desktop limitations. All 15 self-contained Godot 4.4.1 tests, launch smoke, asset-profile export, Python tests and manifests passed locally. Desktop gameplay captures inspected on 4.4.1 and 4.7.2; shader-cache/sky cleanup diagnostics remain documented, and physical playthrough/low-end performance are not verified. No gameplay JSON, import format or mission behavior changed. Delivered in [7166699](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/716669970ab6c5b135d7ffced176e6f9b01ef5d3); Genesis CI [47055224791](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47055224791) passed all stages, including background, gateway, Frontier mission and launch smoke.

## Resume first
- Repository: https://github.com/The-Yerbas-Endeavor/EarthZero
- Baseline for background work: [2372571](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/2372571eace47bab1f040ec596062e153c20589d), Genesis CI [47051984583](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47051984583) passed including Frontier mission test; no open PRs at start.
- Previous verified main: 5f83ed8612b32175111dc3dd40b645819884dda6 (PR #26 Frontier Recovery merged; existing CI run 47051650181 passed, mission-specific test was not yet wired into CI).
- Owner directive: beta development pushes directly to main, no new branches or PRs. Unified CI from PR #25 passed run 47050915564.
- Owner verified both GLB regression suite and original Blender export at branch commit 3a4df433636363b12e8481651219c507b64efe6e, Godot 4.7.2. Original SHA-256 b1e33bcd3e0f7f213732e2661bbd09c8f7e03e0c35637794dadc9aabf090e7c5; Blender 5.0.1 / NumPy 2.3.5. See BLENDER_EXPORT_TEST.md. Visual acceptance pending.
- Next action: follow the avatar-first fidelity gates in HUMAN_AVATAR.md: eyes/eyelashes, hair, expression and foot contact before expanding scenes. Preserve travel/Frontier mission behavior. Physical playthrough, low-end performance, persistent mission progression/inventory and portable world asset references remain outstanding.
- Check for other open PRs, changes since checkpoint, failed CI and review findings. Do not duplicate PR #19 or restart completed work. Documentation may have advanced main without changing runtime.
- PR #18 reported successful workflows 47045375710, 47045381337, 47045381371. Synthetic tests are not proof of real Blender compatibility.

## Read in order
Root AGENTS.md; this file; DEVELOPMENT.md; DEVELOPMENT_HISTORY.md; ARCHITECTURE.md; FOUNDATION.md, EZUP.md, EZWF.md, EZ-ID.md, EZ-AI.md, EZ-CAP.md; STATIC_ASSETS.md, WORLD_PACKAGES.md and task-specific code/tests. Founding specs are reconstructed v0.1.0 drafts, not finalized standards.

## Current implementation
Godot 4 GDScript, Linux-first, GL Compatibility renderer, local JSON worlds. CI pinned to Godot 4.4.1 stable; desktop previously reported 4.7.2. No mandatory backend or paid APIs. Launch with git pull on main and godot --path client (use actual checkout and executable). Existing user data and identities must be preserved.

Playable inhabitant with movement, sprint, jump, mouse camera and persistent local EZ-ID; founding world, Frontier, predefined interactions, safe gateway travel, Creation Laboratory brief export, validated external JSON import to private Sandbox, persistent local world library, experimental .ezw packages, unified gateway picker, controller mappings, bundled skinned human explorer. PS5-style controller physically verified; Xbox hardware, gateway dialog and avatar visual acceptance not established. User verified Frontier travel and interactions, Aurora Outpost AI-created scene exploration and library persistence across restart. No multiplayer, authenticated global identity or hosting network.

## Code map
- client/main.gd orchestration: player, camera, physics, world activation, travel, UI and avatar. Separate responsibilities incrementally.
- player_profile.gd local UUID; controls.gd shared InputMap; genesis_avatar.gd trusted bundled modular human with 53-joint rig; HUMAN_AVATAR.md records sources, animation behavior and limits.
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

## First playable mission
Frontier Recovery: travel to Frontier, interact with research terminal, collect three signal cores using existing E / Square / X interaction, return to terminal. HUD tracks progress, markers disappear when collected. Progress now saves locally per EZ-ID on state changes and restores at startup. Invalid saves are preserved and disable disk writes for the session; no cloud sync or authenticated progression. CI and desktop acceptance pending. Bundled trusted world only. No persistent inventory or actual station mechanical restoration yet.

## Mission persistence checkpoint
Baseline e4ca8a0, Genesis CI 47154292522 passed, no open PRs. Added versioned per-player mission save, atomic replacement, validation, automatic restore and restart/corruption regressions. New CI pending. Next: verify CI, then persistent inventory and collectibles. Avatar visual work deferred until owner has desktop access.

## First player inventory checkpoint
Persistent Frontier progress verified on c129f77 / Genesis CI 47170932008 (passed). First inventory uses stable mission item IDs derived from the same durable save; cores exchange for one badge at completion. F9/menu inventory and restart/partial-save regressions added. New CI and physical acceptance pending. See PLAYER_INVENTORY.md. Next: independent inventory records and transactional migration, then general collectible capabilities.

## Independent inventory checkpoint
Baseline 418ee5e / Genesis CI 47172719570 passed, no open PRs. Added independent versioned inventory, one trusted Genesis discovery token, atomic save-before-grant and restart/rejection tests. Existing mission rewards remain derived, no migration needed. New CI pending. Next: verify CI, then bounded item usage and reviewed collectible capabilities. Desktop visual acceptance remains pending.

## Item usage checkpoint
Baseline def3e53 / Genesis CI 47176235712 passed, no open PRs. Added bundled Genesis Vault terminal and atomic token-to-pass exchange, permanent archive access, duplicate prevention and regression coverage. No save migration, physical door, multiplayer permissions or imported-world capability. New CI pending. Next: verify CI, then small reusable door/switch gameplay with world-local state.

## Interactive shelter checkpoint
Baseline e0d8678 / Genesis CI 47177250659 passed, no open PRs. Added trusted Frontier maintenance shelter, physical door, switch and obstruction guard, session state across travel, dedicated CI test. New CI pending. Next: verify CI, persist world-local state, then puzzle mechanics. Provisional geometry, actual traversal and visuals unverified.

## Persistent environment checkpoint
Baseline 5a60d81 / Genesis CI 47177727309 passed; no open PRs. Added per-player/per-Frontier versioned world-object store, save-before-toggle, restart restoration and fail-closed corruption behavior. Existing shelter test expanded. New CI pending. Next: verify CI, then a small multi-switch puzzle using bounded trusted state. Desktop visuals/traversal remain unverified.

## Power puzzle checkpoint
Baseline 7be4389 / Genesis CI 47178588314 passed, no open PRs. Added persistent three-relay linked-switch puzzle and auxiliary beacon, compatible world-state extension and dedicated regression stage. New CI pending. Next: verify CI, then connect objectives through a multi-stage mission without invalidating existing completed saves. Desktop acceptance pending.

## Multi-stage mission checkpoint
Baseline 8ab2730 / Genesis CI 47179379644 passed, no open PRs. Added Frontier Recommissioning follow-up, existing Recovery and power prerequisites, final terminal, persistent completion and derived commissioning badge. Existing saves compatible. New CI pending. Next: verify CI, then mission journal with objective history. Desktop acceptance pending.

## Mission journal checkpoint
Baseline 48042b6 / Genesis CI 47180081355 passed, no open PRs. Added read-only F10/menu journal derived from existing recovery, relay, commissioning and inventory records; no save format change. Expanded commissioning/inventory regression coverage. New CI pending. Next: verify CI, then achievement overview with stable accomplishment IDs. Physical and visual testing remains deferred.

## Player accomplishments checkpoint
Baseline f1cdf34 / Genesis CI 47181303489 passed, no open PRs. Added five stable local accomplishment IDs, Genesis issuer, derived earned status and private game-menu collection. Expanded commissioning and inventory tests. No new save or authenticated passport. New CI pending. Next: verify CI, then bounded equipment/loadout foundation. Desktop acceptance pending.

## Equipment checkpoint
Baseline 5024e7b / Genesis CI 47182349190 passed, no open PRs. Added persistent preferred insignia slot, ownership and world policy, game-menu selection/clear and expanded regression tests. No visual attachment or stat changes. New CI pending. Next: verify CI, then avatar appearance preferences without changing current accepted model. Desktop acceptance pending.

## Character appearance checkpoint
Baseline 23efc08 / Genesis CI 47183312183 passed, no open PRs. Added persistent bounded shirt palette, isolated material overrides, world restrictions and menu selection, expanded avatar tests. Original human assets and default unchanged. New CI pending. Next: verify CI and implement world-specific progression or defer further visual customization until desktop acceptance.

## World qualifications checkpoint
Baseline 2016031 / Genesis CI 47186007495 passed; no open PRs. Added local Frontier qualification projection, game-menu view, operator-gated diagnostics and expanded commissioning test. No new saves, global XP, stat boosts or imported authority. New CI pending. Next: verify CI then implement first bounded reusable imported-world gameplay capability, keeping local state isolated. Desktop acceptance remains outstanding.

## Community switch checkpoint
Baseline 66308d6 / CI 47191392815 passed, no open PRs. Added reviewed interaction.switch v1 to scene v2, bounded indicator toggle, active-scene state, AI creation brief and import regression. New CI pending. Next: verify CI, then stable object IDs and isolated persistent community state. No arbitrary targets/scripts or trusted grants. Desktop acceptance pending.

## Community state checkpoint
Baseline ab7a833 / CI 47192541932 passed, no open PRs. Added saved-community switch persistence scoped to player/world/scene hash with revision-local index keys, atomic writes, preview isolation, reserved-ID reopen protection and dedicated CI test. New CI pending. Next: verify CI; introduce bounded configurable doors and explicit object IDs for links. No revision migration or desktop acceptance.

## Community door checkpoint
Baseline 7802e26 / CI 47192998309 passed, no open PRs. Added interaction.door v1 fixed-size vertical door with collision, swept-volume guard, spawn validation, persistent state, AI brief and dedicated regression stage. New CI pending. Next: verify CI then explicit object IDs and linked switch/door controls, including atomic multi-object saves. Desktop acceptance remains outstanding. Fresh chat recommended after this checkpoint; read AGENTS.md and this file before resuming.

## Linked community object checkpoint
Verified main d280922414d7036f7aa506ef658a51b2ce5dc24d / [Genesis CI 47211582856](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47211582856) passed. Scene v4 supports explicit switch/door IDs, one switch per linked door, atomic durable transitions, obstruction guards, direct-control prevention, consistent save validation, external AI creation example and regression tests. Scene v2 remains compatible; revision-local save keys retained. Next: implement bounded declarative multi-switch puzzles with an all-input condition, validate references and initial states, preserve v4 single-link behavior, guard physical transitions and save all affected states atomically. Desktop acceptance outstanding. Check live main and CI before writes; direct main only.

## Community puzzle checkpoint
Verified main 2e50b60974b016865a9e42686bb2610392d63714 / [Genesis CI 47217480316](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47217480316) passed. Scene v5 supports up to eight switches per door (all active), durable partial progress, atomic transitions, obstruction rollback, initial/saved condition validation, v4 compatibility and AI example. Dedicated regression CI 47217015896 passed. Next: bounded community mission definitions referencing local reviewed devices, derived objective progress and eventually persistent completion and journal integration. Never grant trusted rewards or global privileges from community scenes. Desktop acceptance outstanding. Verify live main and CI before writes; direct main only.

## Community mission checkpoint
Verified main 996eadd7c3f93fb44e372c19b2ed946606b2f17f / [Genesis CI 47220992839](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47220992839). Scene v6 missions support bounded local device objectives, live HUD/journal, atomic durable completion, restart and reset persistence, temporary Sandbox previews and AI creation instructions. No trusted rewards. Next: reviewed community NPC dialogue capability, initially bounded static dialogue; later consider mission-specific dialogue. Desktop acceptance outstanding. Verify main/CI before writes; direct main only.

## Community NPC checkpoint
Verified main 2700106cd384d6699a3990b294e2fea8b5f30a5e / [Genesis CI 47224943908](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47224943908). Scene v7 supports named static NPCs, bounded sequential dialogue, mission-aware branches, dedicated conversation dialog and external AI creation examples. Regression tests cover spawning, validation, proximity, branch isolation, durable completion recognition and interface lifecycle. Desktop acceptance pending. Next: bounded declarative dialogue choices with revision-local persistent decisions; no arbitrary scripts or trusted rewards. Verify main and CI before writes; direct main only.

## Interactive storytelling checkpoint
Verified main 8eaed6eec17f4d635a305144ee5cffa6e5b0cced / [Genesis CI 47233922728](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47233922728) passed. Scene v8 provides persistent irreversible NPC choices, cross-character decision dialogue, decision-dependent objectives, alternative accepted options, conditional device objectives, atomic completion and provider-independent AI creation briefs. Dedicated tests verify both branching paths, restart persistence, invalid references, failed saves and Sandbox isolation; exported example tested on both paths. Desktop visual/controller acceptance pending. Next: scene v9 bounded collectible objects, world-local inventory, item objectives and item interactions. Keep local items isolated from trusted global inventory, use validated declarative data and atomic saves, preserve earlier scene formats, verify live main/CI before writes and deliver directly to main only. Do not assume paid AI APIs or autonomous work are authorized.
