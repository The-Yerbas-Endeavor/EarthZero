# Development rules

Read docs/HANDOFF.md first, then docs/DEVELOPMENT.md, docs/DEVELOPMENT_HISTORY.md, docs/ARCHITECTURE.md and relevant founding specifications. Verify live main, active PRs and CI before writes. Resume the existing implementation; never assume the checkpoint is current or restart completed work.

Keep one evolving universe. Working title may change. Entertainment first. Use portable data, optional BYO AI, local-first development and reviewed capabilities. No paid APIs, purchases, compute rentals or autonomous background development. Target $20/month software/AI budget. Do not embed arbitrary executable code or shaders in ordinary world packages. Preserve identity, attribution, original assets, licensing and compatibility. Do not introduce dependencies without justification. Time travel is deferred.

Make small tested changes, add regression tests, push actual code and documentation, inspect failed CI logs and fix root causes, never bypass tests. Preserve controller and keyboard/mouse support. Distinguish automated checks from actual hardware/visual testing. Do not claim successful implementation, merge, test or review without evidence.

**Continuity is part of every milestone:** keep docs/HANDOFF.md and docs/DEVELOPMENT_HISTORY.md updated with verified commit/PR links, exact test evidence, limitations, blockers and next action. Update on changes of direction or interrupted work where practical. Keep founding specifications intact; distinguish current functionality from long-term objectives. At a natural handoff, provide the repository and these document paths, not a conversation-dependent state. "Continue" means proceed with the next practical implementation milestone.

## Beta delivery policy (owner directive, 2026-12-02 Pacific)
Push directly to main in small coherent commits; do not create feature branches or pull requests unless the owner explicitly changes this policy. Check current main and unified Genesis CI before each milestone, preserve existing changes, and fix failed CI before advancing. Prefer atomic commits containing code, tests, and documentation. Existing branches are not to be deleted automatically. Do not force-push or bypass branch protection.

## Visual direction (owner directive, 2026-12-02 Pacific)
Hyperrealism is the visual target from the beginning, including Genesis/Earth Zero and Frontier. Start with very small environments; reduce scope before visual fidelity. Stylized/low-poly runtime assets are temporary prototypes, not accepted target art. Read docs/VISUAL_DIRECTION.md before visual work. Preserve local-first constraints and measure performance; do not equate passing CI with visual acceptance.

## Permanent founding principle (owner directive, 2026-12-03 Pacific)

> **EarthZero is a universe, not a game engine. No single engine, operating system, hardware manufacturer or AI provider shall define its existence**

Apply docs/FOUNDATION.md and docs/ARCHITECTURE.md to every technology decision. Keep universe definitions, identity, persistent state and original assets portable; isolate replaceable engine/platform/provider integrations. Document new dependencies, their scope, and a preservation or migration path. Do not make an AI provider mandatory for participation. Godot is the current client implementation; cross-engine execution is not yet implemented.
