# Genesis development history
Checkpoint 2026-12-02 Pacific. PR numbers link to https://github.com/The-Yerbas-Endeavor/EarthZero/pulls; use live GitHub to confirm current status.

| PR | Milestone | Evidence / limitations |
|---|---|---|
| 1 | Repository and six founding specifications | Reconstructed v0.1.0 drafts |
| 2 | Playable inhabitant and local EZ-ID | Owner verified walking, running, jumping, camera and identity across restart |
| 3 | Declarative 3D world loader | Bounded scenes |
| 4 | Capability registry | Predefined interactions |
| 5 | World travel | Owner verified Frontier travel and interactions |
| 6 | AI creation briefs | Provider-independent manual export |
| 7 | Sandbox imports | Owner explored Aurora Outpost and interacted with crystal; identity unchanged |
| 8 | Universal world library | Owner verified persistence across restart |
| 9 | First-use library fix | Missing directory regression tests |
| 10 | Portable .ezw world packages | Four CI workflows passed; experimental JSON envelope |
| 11 | Native controller support | PS5-style controller physically verified; Xbox hardware unverified |
| 12 | Universal Gateway | Unified destination selector; hardware dialog acceptance pending |
| 13 | Genesis Avatar | Four CI workflows passed; visual acceptance pending |
| 14 | Static GLB geometry | Numeric scene-index validation fixed |
| 15 | Indexed GLB geometry | u8/u16/u32 indices; four CI workflows passed |
| 16 | Normals and UV coordinates | Fixture allocation fix f7f7c6b707d4f670a565d4ed192fcb2209c23136 |
| 17 | Flexible bounded GLB accessors | Main merge ea7ce8aefb423f86201402a38782c0863ab4590a; CI 47044225624, 47044225660, 47044232684, 47044232675 all passed |
| 18 | Basic bounded PBR materials | Main merge b678d207d93b02419de6d1620b2eaf18c8502100; CI 47045375710, 47045381337, 47045381371 passed |
| 19 | Reproducible Blender export test | Merged df0d46d354ed40446f903f304dadb56081c4475e; owner exported real GLB after installing NumPy, importer rejected named scene |
| 20 | Permanent development handoff | Documentation present on main 50a7d2a25d2cf5ce30b8b92892d726befbc16b14 |
| 21 | Named scene metadata correction | Owner verified regression and original-byte acceptance on 3a4df433636363b12e8481651219c507b64efe6e (Godot 4.7.2); CI 47049005006, 47049019738, 47049019846 passed; merged 66bfa33e8dc2b7f53de75d1ba2321bfe1bd31329; visual acceptance pending |

Record subsequent milestones here with PR, commit, CI, failures/fixes, actual hardware acceptance, and remaining limitations. Historical entries are not claims of current compatibility or production security.

- PR #22: merged 93085cc4725fe6aae47dd8632bbb9755dfa2c6a3. Fixed Godot 4.4.1 inference and semantic JSON round-trip test; CI 47049620668, 47049620666, 47049633203, 47049633243 passed.

- PR #23: merged 54e7f964c3645960c0dda1cfdf03d2942c876e9c; CI 47049951400, 47049969417, 47049969411 passed. Local immutable asset blobs and UUID records.
- PR #24: merged 4256179479bfcae3de10086fb1f43fd81631ccb2; F8/menu asset listing, import and isolated preview. Dedicated UI test and visual/controller acceptance pending.
- Unified CI: consolidate genesis.yml and client.yml; all existing test commands retained. CI pending.

- PR #25 merged bc5c725c1ddea255f661342b67fa68d4b8f62e73; unified CI run 47050915564 passed.
- PR #26 merged 5f83ed8612b32175111dc3dd40b645819884dda6; existing CI 47051650181 passed, mission test not yet invoked. Owner changed beta workflow to direct main commits, no new branches or PRs. Dedicated mission CI added at next checkpoint; desktop acceptance pending.

- 2026-12-02 Pacific: bundled background milestone adds original procedural skies, terraced spires, solar rings and layered hills to Earth Zero/Frontier; private worlds retain original presentation. Added background isolation/travel regression to Genesis CI. Local Godot 4.4.1: 15 self-contained test scripts, launch smoke, asset export passed; three Python tests and three manifests passed. Expected corrupt-profile parser diagnostic inspected. Desktop captures inspected on 4.4.1 and 4.7.2; cache/sky shutdown warnings and hardware acceptance limitations recorded in WORLD_BACKGROUNDS.md. Baseline 2372571 / CI 47051984583 verified green, no open PRs. Delivered directly to main as [7166699](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/716669970ab6c5b135d7ffced176e6f9b01ef5d3); unified Genesis CI [47055224791](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47055224791) passed, including the new background regression and existing mission/travel/smoke checks.

- 2026-12-02 Pacific, subsequent owner correction: hyperrealism is required from the beginning, with very small initial Genesis/Earth Zero and Frontier environments. The tested 7166699 skyline is now explicitly classified as a temporary stylized prototype, not accepted final art. Added VISUAL_DIRECTION.md and aligned development rules, README, founding amendment, architecture, roadmap, asset limitations and handoff. No renderer/gameplay change in this directive update. Baseline documentation commit 0010205 passed Genesis CI [47055446289](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47055446289). At that checkpoint “minimal frames” was unconfirmed; the subsequent clarification below resolves it.

- 2026-12-02 Pacific, owner clarification: “minimal frames” means a basic visual starting point, not a full-fledged video rendering. Hyperrealism remains the target for small initial Genesis/Frontier presentations; no video production or FPS requirement is implied. Updated VISUAL_DIRECTION.md and HANDOFF.md; documentation only. Prior main 7c3801f and Genesis CI 47055797695 verified passing.

- 2026-12-02 Pacific: implemented the clarified basic realistic starting point. Replaced 245 skyline meshes with a local CC0 2K photographed panorama; added 1K concrete/soil albedo/normal/ARM maps, world-scale UVs, visual chamfers and small facade/gateway details (40 Genesis / 21 Frontier meshes). Collision-equivalence and private-world fallback regressions extended; source integrity/budget test added. 8,979,114 bytes of art with authors/licenses/SHA-256 recorded. All 15 local pinned Godot tests, smoke, asset export, four Python tests and three manifests passed. Actual desktop movement/captures verified; ~7.93 m walking and ~1.32 m jumps/landing in each world. VSync median ~16.7 ms on GTX 1080 Ti at 1440×900 (not low-end validation). Absolute test-data path fixes cache-write diagnostics; two sky-texture shutdown warnings remain. Broad geometry/avatar are still prototypes. See WORLD_BACKGROUNDS.md and evidence/arrival-verification.json. Baseline 84aba44 / CI 47056359410 was green, no open PRs. Delivered as [aa53598](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/aa535980ec44a3096ac5b9d5d31314f732149117); Genesis CI [47059253963](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47059253963) passed.

- 2026-12-02 Pacific, owner steering: Minecraft-like block avatar explicitly rejected; GTA/Red Dead cited as realistic fidelity references. Replaced boxes with the CC0 Casual Walker v1 human (tevy), 55-joint skin, embedded material maps and authored idle/walk. Preserved source bytes and documented offline decompression; no runtime dependency or public-import expansion. Added skin/bone/transition/physics/travel regressions and source-integrity/budget test. All 15 local Godot tests plus smoke and five Python tests passed. Actual front/gameplay captures and scripted walk/jump/landing verified; VSync median ~16.7 ms at 1440×900 on GTX 1080 Ti. Sprint/airborne animation and character fidelity remain provisional, not AAA acceptance. See HUMAN_AVATAR.md and evidence/human-avatar-verification.json. Baseline aa53598 / CI 47059253963 verified passing. Delivered as [ffa5fa4](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/ffa5fa4422a04c7dc2044c02f68492eb98c6a366); Genesis CI [47061191849](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47061191849) passed. The documented offline conversion was rerun and reproduced the bundled GLB byte-for-byte.

- 2026-12-03 Pacific: owner requested hyperrealistic portal and avatar, then explicitly deferred VR focus (no headset available). Added manufactured portal casing/panels/fasteners/vents/conductors, five material batches, occluded destination plaque and practical light. Rendered inspection found mixed indexed/unindexed mesh batching hid surfaces; normalized indices and added full-vertex coverage regression. Original collision/identity/travel/private-world contracts retained. Explorer retains licensed source with asset-specific skin/fabric shading, look-around idle and bounded additive sprint/airborne/landing poses. 4× MSAA, 4× anisotropy and 4096 directional shadow resolution. All 16 local Godot suites, smoke, five Python tests and three manifests passed. See LANDING_PORTAL.md and recorded visual/movement evidence; no hyperrealistic completion, VR acceptance, foot IK or captured sprint/jump claim. Baseline e3a9fb5 / CI 47061443363 verified green; no open PRs. Delivered directly to main as [d68e252](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/d68e2522ae152e4ea31a0d9bb0cb5064c711ed63); Genesis CI [47064548613](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47064548613) passed all stages, including the new portal batch/index regression and existing avatar/travel/mission/smoke checks.

## 2026-12-03 — avatar-first modular human foundation

Owner made the avatar the main realism focus and requested Ready Player One research. Replaced the previous default with five CC0 generated CharacterCreator/MakeHuman parts, preserving original bytes and pinned attribution. Added synchronized 53-joint rigs, dedicated run/jump/fall/land, breathing/look-around, two blink morphs and bounded sole alignment. Kept player/EZ-ID, physics, controls and public imports unchanged. Added sky ambient, localized shadow range and deterministic gravel margins. Runtime character payload 4,904,424 bytes / 46,828 triangles. All five derivatives reproduce byte-for-byte with the offline converter.

Local verification passed: all 16 self-contained Godot 4.4.1 suites, launch smoke, seven Python tests, three manifests. Desktop view capture exited 0. Final movement probe confirmed walking/jumping/landing in both worlds and exited 0; an earlier capture was terminated during shutdown after writing success. Exact reports and limitations are in HUMAN_AVATAR.md. Forward+ experiments were unstable and not shipped; rejected AI atlas is not bundled. Existing sky shutdown warnings remain. Published [535f8d0](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/535f8d025aaadf0cfd7032834ca2b7dc16548a33); [Genesis CI 47073016871](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47073016871) passed all stages, including avatar, portal, Python asset integrity and launch smoke. Remote tree matched the locally tested tree exactly. This subsequent documentation checkpoint does not change runtime.

## 2026-12-03 — face filtering and eyelash refinement

Diagnosed missing mipmaps on the native-loaded avatar textures. Added cached immutable-source mip derivatives with normal-map renormalization, soft eyebrow/eyelash alpha depth pre-pass and disabled coarse card shadows. No asset bytes, physics, identity or public import boundaries changed. Added repeatable front/three-quarter/profile/blink captures for both worlds and regression coverage for mipmaps, source preservation and shared-map caching.

All 16 local Godot suites, smoke, seven Python tests and three manifests passed. Desktop face and portal tools exited 0 on Godot 4.4.1 / GTX 1080 Ti / GL Compatibility. HUMAN_AVATAR.md records exact reports, costs, remaining hair/skin/expression limits and existing sky shutdown diagnostics. Published [c18c29b](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/c18c29b6670db701c26583a89ecaf484a045030f); [Genesis CI 47141296931](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47141296931) passed. The published tree matched the locally tested tree. This follow-up documentation checkpoint changes no runtime code.

## 2026-12-03 — Godot 4.7 sparse avatar compatibility

Owner reported repeated glTF sparse-index errors. Reproduced 12 errors on 4.7.2 despite a successful script exit; pinned 4.4.1 had accepted the assets. Changed the offline converter to dense accessors and regenerated five runtime GLBs, retaining originals and exact decoded accessor values. Added version-independent rejection of sparse runtime accessors and refreshed hashes/budgets (6,020,916 runtime bytes).

All 16 Godot suites and smoke passed on both 4.4.1 and 4.7.2; seven Python tests and three manifests passed. Every derived asset reproduced byte-for-byte. Actual 4.7.2 desktop face/blink capture exited 0 without glTF errors. Existing HDR/sky shutdown diagnostics remain; see HUMAN_AVATAR.md and the compatibility report. Published [4e17dfc](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/4e17dfc459df4ec40a1716e4703ba99ab23557ab); [Genesis CI 47154004169](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47154004169) passed. Published tree matched the tested local tree. This following documentation checkpoint changes no runtime behavior.

## Persistent Frontier progression
Baseline e4ca8a0 / CI 47154292522 passed. Added per-EZ-ID local versioned mission saves, automatic save on state changes, restore at launch, corruption preservation and isolated restart tests. Direct main delivery; new CI pending. No desktop test or cloud persistence claimed.

## First persistent inventory view
Baseline c129f77 / CI 47170932008 passed, no open PRs. Added trusted mission-derived inventory, quest core quantities, one completion badge, F9/menu read-only view and regression tests. No independent inventory save or migration, no desktop acceptance; new CI pending.

## Independent inventory and first collectible
Baseline 418ee5e / CI 47172719570 passed. Added local per-EZ-ID inventory store and trusted Genesis discovery token with atomic save-before-grant, bounded quantities and duplicate prevention, merged inventory view, regression stage. Direct main delivery, new CI pending; no physical testing.

## First item-dependent interaction
Baseline def3e53 / CI 47176235712 passed. Bundled Vault terminal atomically exchanges discovery token for durable local pass, preserves token on failed write, blocks repeat collection and displays archive message. Added regression coverage. Direct main delivery, new CI and desktop acceptance pending.

## First physical door and switch
Baseline e0d8678 / CI 47177250659 passed. Added bundled Frontier shelter, reusable physical door panel/collider, switch interaction, obstruction guard, travel-retained session state and regression stage. New CI pending; desktop traversal and visual acceptance outstanding.

## Persistent environment
Baseline 5a60d81 / CI 47177727309 passed. Added local world-state record scoped to EZ-ID and Frontier UUID, atomic save-before-door-change and restart/corruption regressions. Direct main delivery; new CI pending. No multiplayer or desktop acceptance.

## Frontier Power Restoration
Baseline 7be4389 / CI 47178588314 passed. Added trusted linked-relay puzzle, durable partial progress and derived locked completion with beacon; backward-compatible door state and regression stage. New CI and desktop acceptance pending.

## Frontier Recommissioning
Baseline 8ab2730 / CI 47179379644 passed. Connected existing Recovery and power restoration through a final commissioning objective, durable completion and derived badge. Added regression stage. Direct main delivery, new CI and desktop acceptance pending.

## Mission journal
Baseline 48042b6 / CI 47180081355 passed. Added four-entry read-only journal, status/progress/prerequisite/reward display and F10/menu access, backed by existing records. Regression tests expanded. Direct main delivery; new CI and desktop acceptance pending.

## Player accomplishments
Baseline f1cdf34 / CI 47181303489 passed. Added five stable private local accomplishment IDs, Genesis issuer, earned/locked collection and regression coverage. Direct main delivery; new CI pending. No ranking, timestamps, signed records or desktop acceptance.

## Equipment and loadouts
Baseline 5024e7b / CI 47182349190 passed. Added local versioned preferred insignia, durable ownership checks, world-specific effective selection, atomic equip/unequip and regression coverage. Direct main delivery; new CI and physical acceptance pending. No visual attachment or stat changes.

## Character appearance
Baseline 23efc08 / CI 47183312183 passed. Added per-player versioned shirt tint preference and per-instance material overrides, world fallback and regression coverage. No model replacement, rig changes or visual acceptance. Direct main delivery; new CI pending.

## World-specific qualifications
Baseline 2016031 / CI 47186007495 passed. Added three Frontier qualifications derived from saved accomplishments, local-only authorization and operator-gated diagnostic console, menu and regression coverage. Direct main delivery, new CI pending. Provisional visuals; no authenticated permissions or universal levels.

## Community switch capability
Baseline 66308d6 / CI 47191392815 passed. Added declarative interaction.switch v1, scene-local indicator toggle, brief example and import regressions. Direct main delivery; new CI pending. Session only, no external targets or desktop acceptance.

## Persistent community switches
Baseline ab7a833 / CI 47192541932 passed. Added isolated revision-bound local state for saved community switches, save-before-toggle and corruption preservation, Sandbox reset and regression stage. Direct main delivery; new CI and desktop acceptance pending.

## Community physical doors
Baseline 7802e26 / CI 47192998309 passed. Added declarative fixed-size physical doors, obstruction/spawn checks and existing persistent community state, brief example and regression stage. Direct main delivery; new CI pending. No links, variable dimensions or physical desktop acceptance.

## Linked community objects
Direct main delivery: bf4dbee atomic state transactions; 7dfa212 and 6205a60 object/link validation; ca6c004 runtime; cdd70fd scene v4 import; 45374a2 numeric JSON import correction after Sandbox failure; 3369437 linked regression coverage; 5f91481 AI brief; 7c68db3 and d280922 linked save consistency and regression coverage. Final verified CI [47211582856](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47211582856) passed at [d280922](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/d280922414d7036f7aa506ef658a51b2ce5dc24d). Physical acceptance pending. No cross-revision save migration or arbitrary scripts.

## Community multi-switch puzzles
Direct main: f3a1886 schema, 853aa45 group validation, 1c4f6b5 persistence, a38bf1e runtime, 0bf5cac importer, 5592161 puzzle regressions, 2e50b60 AI brief. Dedicated puzzle CI [47217015896](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47217015896) and final brief CI [47217480316](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47217480316) passed. Physical acceptance pending.

## Community mission engine
Main commits 80800e0 (definition/projection), 644bc95/fc51dce (v6 validation), 69aae4b/96e40a4/4f442aa (runtime, HUD, journal, import), 950cad8 (regression), 0f5f702/71984bf (atomic completion history), 5a7ac8d (completion regressions, CI 47220716677 passed), 93d1aa8/996eadd (AI brief and example test, CI 47220992839 passed). Desktop acceptance pending.

## Community NPC milestone
Main: 8f72c14/1e8c51e validation, dc3076c/70feeab/f84a0f0/6c0097a representation and runtime, 2d167b6 NPC regressions, a98e47b/92f87ff/f037b39 mission dialogue, 0c684ab branch regressions, 989cf51 conversation dialog, 2d02f21/2700106 AI example and interface regressions. Final CI [47224943908](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47224943908) passed. Desktop acceptance pending.

## Interactive storytelling milestone (scene v8)
Direct main: 1a410bd choice definitions; 891f38c/2bb2409 validation; d72dae5 persistent decisions; 2f6a70e NPC choice UI; 87b3536/aa38975 v8 import and persistence regressions; 2785aaa/9ee2dcf/7783ad2 cross-NPC dialogue and validation correction; 53f9fdb cross-NPC regressions; 5383213 decision objectives; d0e2707/dbd8d4e/ff5b575 completion integration; 7463564/875e1b1 alternative successful decisions; 2784bd5 alternative completion tests; f559d30/a877abe conditional objective paths; 843818c branching regressions (CI 47232783063 passed); 7cc4781/8eaed6e AI story brief and exported example regressions. Final verified CI [47233922728](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47233922728) passed at 8eaed6e. Desktop acceptance pending. Next: world-local collectible items and inventory, isolated from trusted global rewards.

## 2026-12-03 — Genesis Central station

Owner redirected Genesis Plaza toward a grand central station with world portals. Built a bounded vaulted concourse, stone/bronze architecture, clock, board and four private-world bays. Kept Frontier's gate, existing full destination directory and validated travel. Added stable saved-world binding, explicit unassigned bays, private isolation and physical closures. Preserved the newer inventory/mission/community/controller baseline at 6b3a7cc. Station regression covers geometry budget, route clearance, assignment/overflow, travel, removal and identity. Actual desktop evidence and limits are in GENESIS_STATION.md. Published [f3ea4ec](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/f3ea4ec902c02e43968e9b9bee0c84ae5e37b0cc); [Genesis CI 47249894676](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47249894676) passed, including the new station regression and existing community/gameplay checks. Published tree matched the locally tested tree. This following documentation checkpoint changes no runtime behavior.

### Circular cosmic portals — 2026-12-03 Pacific

Replaced bundled rectangular gateways and private station shutters with circular frames and animated galaxy apertures. Jumping through an active opening enters its assigned world directly; swept full-capsule checks, jump arming, cooldown and existing destination validation protect travel. Optional directory and existing gameplay are preserved. All 24 local Godot 4.4.1 suites, smoke, seven Python tests and three manifests passed. Actual desktop Godot 4.7.2 completed forward, return and rotated private-bay jumps with unchanged identity and no dialog. Four station views recaptured/measured on 4.4.1; see COSMIC_PORTALS.md and evidence/cosmic-portal-*.json. Controller/aesthetic acceptance pending.

Published [b3c9049](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/b3c9049f044287e415a80b8c105fe1ac8d301ebf); [Genesis CI 47251984821](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47251984821) passed. Published tree matched the locally tested tree. This follow-up records that evidence and limits the jump HUD instruction to bundled worlds that actually have rings; private imported return gateways keep their original interaction prompt. The jump regression passed again on both 4.4.1 and 4.7.2 after that prompt correction.

## Permanent founding principle — 2026-12-03 Pacific

> **EarthZero is a universe, not a game engine. No single engine, operating system, hardware manufacturer or AI provider shall define its existence**

Established verbatim in FOUNDATION.md and surfaced in README.md, architecture, development rules and AGENTS.md so future contributors inherit it. Technology choices must preserve portable universe definitions, identities, state and original assets, with replaceable platform/provider boundaries and optional AI. Current Godot implementation and gameplay are unchanged; alternate runtimes and migration tooling remain future work. This permanent principle applies alongside the ongoing portal, station and avatar work.

Verified baseline [91f8dae](https://github.com/The-Yerbas-Endeavor/EarthZero/commit/91f8dae02168b25dc3df94fee002b15b102a21ef), [Genesis CI 47252301105](https://github.com/The-Yerbas-Endeavor/EarthZero/actions/runs/47252301105) successful, no open PRs. This is a documentation-only amendment; checked exact wording, cross-document consistency, local links and whitespace. No new runtime behavior or hardware support is claimed. Next: apply this decision rule to subsequent implementation milestones while continuing the existing visual work.
