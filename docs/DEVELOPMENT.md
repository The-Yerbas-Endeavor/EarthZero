# Development and continuity
## Operating constraints
Local-first, target $20/month software/AI subscription, no purchases or compute rentals, no mandatory paid API, no autonomous background development. Use existing hardware and free tools. The owner requires direct-to-main development during beta, without new branches or PRs. "Continue" means advance the next practical milestone, not repeat a plan. Avoid unnecessary questions.

## Technology decision rule

The [permanent founding principle](FOUNDATION.md#permanent-founding-principle--technological-independence) applies to all work. For a new engine, OS, hardware or AI dependency, document what depends on it, which portable data and contracts remain authoritative, and the replacement/preservation path. Keep provider-specific code behind explicit boundaries and AI optional. Review migrations for preserved IDs, state, originals, attribution and compatibility. Continue using the current Godot client; this rule does not require an immediate engine rewrite or claim universal runtime support.

## Workflow
1. Read AGENTS.md, HANDOFF.md, current task docs and code. Verify live main, open PRs, branch heads, reviews and CI; do not assume checkpoint refs are current.
2. Make bounded changes directly on main in coherent commits; do not create feature branches or PRs. Preserve identity, save data, compatibility, controls and previous functionality.
3. Add regression tests for accepted and rejected inputs. Update docs alongside behavior and record limitations. No bypassing tests, suppressing errors or weakening validation for convenience.
4. Push reviewed changes; record commit, PR, CI URLs. Check workflows for exact head, inspect failed job logs and correct root cause before rerunning. Test before pushing when available; otherwise verify main CI after pushing and fix failures before advancing. Do not bypass branch protection. Do not intentionally trigger paid automated reviews; repository automation settings may independently trigger them.
5. Distinguish actual desktop acceptance from automated/headless testing. Do not assert an action succeeded unless verified. Update living HANDOFF.md and history with current state and next action, including outstanding work and exact evidence.
6. When continuity degrades, provide a fresh-chat prompt pointing to repository docs. Never rely exclusively on conversational memory.

## Test environment
Godot 4.4.1 stable pinned in .github/workflows/genesis.yml; keep compatibility unless intentionally upgraded. Desktop has previously reported 4.7.2. From repo root:
```sh
godot --path client
godot --headless --path client --script res://tests/glb_test.gd
godot --headless --path client --quit-after 120
```
Use actual installed executable. Run all relevant CI tests: profile, scene, capability/travel, brief, import, library, package, controls, gateway selection, avatar, GLB and launch smoke. Check exit codes and SCRIPT ERROR / ERROR: logs, including headless tests; preserve existing checks. Some earlier corrupt-profile tests emitted expected parse diagnostics; investigate rather than blanket-ignore. Historical GLB issues: numeric JSON indices needed explicit validation; indexed normal/UV fixture allocation fixed to index_start + 3 * width. PR #19 adds optional real Blender test, see BLENDER_EXPORT_TEST.md on that branch until merged.

## Safety and acceptance
Untrusted worlds/assets: bound sizes, geometry, textures, offsets, indices, finite values, references, spawn conditions, dependency hashes, licensing, paths and resource use. No arbitrary scripts, shaders, native code or automatic external fetch. Validate before state mutation, preserve original data and identities, reject unsupported required capabilities. Hashes are not authenticity or legal clearance. Future work includes strict duplicate-key JSON, filesystem and archive hardening, signatures, cumulative resource budgets and isolated processing.

## Unified CI
Genesis CI is the single Actions workflow. It runs all Python unit tests, manifest validation, pinned Godot tests, asset checks and launch smoke checks sequentially in one job. Triggers: pushes to main, pull requests, and manual dispatch; superseded runs for the same PR/ref are canceled. Feature branch pushes without a PR do not automatically run CI. If branch protection still requires retired workflow checks, the repository administrator must update those requirements to the unified check after verification. Keep future CI stages in this workflow.

## Visual milestone policy
Follow [VISUAL_DIRECTION.md](VISUAL_DIRECTION.md): hyperrealism from Genesis onward, very small initial environments, scope reduced before fidelity. Existing stylized graphics are prototypes. Require actual in-engine visual evidence and measured performance; CI success alone does not approve art. No FPS target has been established.
