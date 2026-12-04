# Circular cosmic portals

Owner direction, 2026-12-03 Pacific: round, Stargate-like portals with a cosmic spiral display; users jump into a portal to enter its world.

## Current behavior

Genesis's central ring leads directly to Frontier; Frontier's ring returns to Genesis. Four station side rings bind to validated saved private worlds, preserving the existing stable assignment. Run toward an active ring and jump through its opening. No interaction button, destination dialog or confirmation is required. E / Square / X still opens the optional full directory, including overflow worlds. Imported private worlds retain their existing return gateway interaction; no circular geometry is injected into arbitrary packages.

A jump must cross the portal plane while airborne, with the whole player capsule inside the opening. Swept crossing works from either side and on rotated side bays. Walking nearby, touching the outside, approaching without crossing, or falling without a player-initiated jump does not trigger travel. A short arrival cooldown and jump-state reset prevent immediate repeated travel. Existing destination validation runs before replacing the world; a missing destination leaves the current world and identity intact. Unassigned bays are dim, physically blocked and cannot teleport.

## Presentation and implementation

`circular_portal.gd` creates three smooth 64 × 12 torus layers, batched bronze markings and eight original luminous wedges. The frame has 32 collision segments around an open center. `cosmic_portal.gdshader` draws a bounded animated blue/violet three-arm galaxy with stars and a luminous core, clipped to the circular aperture. The display is a procedural cosmic effect, not a live destination preview. Inactive surfaces are darkened. Old rectangular gate bodies were removed from the two bundled scenes so invisible posts cannot block the round opening. Existing portal foundations remain.

All geometry and shader code are trusted bundled client content. No downloaded art, dependency, service, paid compute, franchise glyph or public shader-import capability is added. GL Compatibility and the current avatar remain unchanged. The manufactured ring/material detail and wider station still need artistic refinement; this is not final hyperrealistic acceptance or VR validation.

## Verification

All 24 self-contained Godot 4.4.1 suites, launch smoke, seven Python tests and three manifests passed locally.

`portal_test.gd` checks circular geometry, open-center bounds, collision segments, shader presence, private isolation and retained ground detail. `portal_jump_test.gd` covers swept crossing, both directions, rotated rings, full-capsule clearance, inactive gates, jump arming, cooldown, missing-destination safety, direct travel, dialog suppression and identity preservation. `station_test.gd` retains actual private-world binding/travel/removal, overflow and route-clearance checks. Genesis CI runs the new jump regression with error-log failure detection.

Actual desktop Godot 4.7.2 / GL Compatibility / GTX 1080 Ti at 1440 × 900 completed three input-driven jumps: Genesis → Frontier, Frontier → Genesis, and Genesis → a saved private world through a rotated side ring. Each crossed in 41 physics frames; every destination, hidden chooser and unchanged identity assertion passed. See [jump evidence](evidence/cosmic-portal-jumps.json). Reproduce with `client/tools/capture_portal_jump.gd` and one absolute output directory, using an isolated absolute XDG_DATA_HOME. Its temporary private-world record is removed after the capture.

Station views are captured with `client/tools/capture_station.gd`; [view evidence](evidence/cosmic-portal-views.json) records four views with 180 uncapped frame-loop samples each on pinned Godot 4.4.1. These short timings are not isolated GPU measurements or a lower-end hardware guarantee. Existing HDR metadata warnings and sky-texture shutdown diagnostics are separate. Physical controller acceptance and owner aesthetic review remain pending.
