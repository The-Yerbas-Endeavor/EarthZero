# Visual direction — hyperrealism from Genesis

Owner directive, 2026-12-02 Pacific: Earth Zero must target hyperrealism from the beginning. This applies to the Genesis/Earth Zero arrival space and Frontier, not only a future release. Begin very small. Reduce the amount of environment before compromising the visual target.

## Target and current state

Aim for believable real-world scale, physically plausible lighting, material response, surface detail, natural forms and atmospheric depth. The optimistic utopian/oasis mood and original futuristic architecture remain valid; they must be expressed realistically. Avoid copying recognizable copyrighted settings. A futuristic setting need not look cartoonish or low-poly. The owner specifically cited GTA/Red Dead as fidelity references and rejected Minecraft-like block characters. Aim for human anatomy, believable clothing and natural motion while keeping the initial scene scope small.

The current broad box-based gameplay worlds remain prototypes. The rigid block explorer has been replaced by a clothed skinned human starter; dedicated locomotion and blink channels now exist, while higher-fidelity face/hair/skin work remains outstanding. The stylized skyline delivered at 7166699 has been replaced by a small photographic sky/material pass with local CC0 assets, refined edges and facade detail (see WORLD_BACKGROUNDS.md). This is a realistic starting point, not a claim that the full game now meets the hyperrealistic target. Automated tests establish behavior, not artistic acceptance.

## Small first milestone

Build one tiny, coherent arrival view/playable area for Genesis and one tiny Frontier view, preserving travel and the mission. Each should demonstrate a realistic sky/horizon, carefully tuned daylight and shadows, convincing ground and one focal environmental feature. Expand only after inspecting actual in-engine gameplay views and getting owner feedback. Existing test geometry can remain outside the finished slice while it is explicitly labeled prototype content.

Use original or appropriately licensed free content, local assets, bounded resources and existing hardware. Record sources and redistribution terms. No paid services, giant asset pipeline or external runtime server. Do not loosen import validation to obtain visual detail. Bundled trusted rendering work and the portable imported-world profile remain distinct; any new material/texture support needs bounded implementation and tests.

Start by inspecting the current Godot Compatibility rendering and asset constraints, then implement the smallest realistic slice they can support. If a renderer or asset-format change is necessary, document the concrete visual need, performance cost and compatibility impact. Do not silently change the renderer or promise hyperrealistic output from the current untextured box subset.

## Verification

Capture the real game at player eye/camera height, including movement around the small area and travel between worlds. Inspect exposure, material scale, lighting consistency, silhouettes, texture detail, shadows, ground contact and UI readability. Preserve mission, collision, identity and controls. Record Godot version, renderer, hardware, resolution and measured frame time/FPS; no minimum FPS or hardware budget has yet been agreed. Do not invent a performance target.

The owner clarified “minimal frames” as a basic visual starting point, not a full-fledged video rendering. Deliver a small initial in-engine presentation for Genesis and Frontier; no cinematic/video production or frame-rate requirement is implied. Hyperrealism remains the visual target, with deliberately limited initial scope.

## Immediate handoff

The next visual implementation should refine one small focal area and platform/terrain transitions using owner feedback on the photographic/material starting point. Do not expand environment scope prematurely. Shader-cache write errors were resolved in the test environment by an absolute data path; sky-texture shutdown diagnostics remain to investigate. Existing gameplay tests and direct-to-main beta delivery remain required.

## Current scope — 2026-12-03 Pacific

The owner requested the initial landing portal and avatar together, then explicitly removed VR from the current focus after confirming no headset is available. The manufactured gateway/detail and character material/motion pass is documented in [LANDING_PORTAL.md](LANDING_PORTAL.md). Keep the fidelity target, small scene and honest visual acceptance boundary. Do not treat this as headset-tested or AAA-complete.

## Avatar-first direction — 2026-12-03 Pacific

The owner identifies the avatar as the primary user focus and wants a realistic basic human that can grow into broad appearance and personality variety. Prioritize face/eyes/hair, expressive movement and natural clothing before world size. Ready Player One is a reference for believable digital materials and distinctive identity, not a request to copy its characters or exaggerate the initial human anatomy. See [HUMAN_AVATAR.md](HUMAN_AVATAR.md) for the implemented modular foundation and staged fidelity gates. Personality remains separate from appearance and permanent EZ-ID; no infinite behavior system is claimed.

## Genesis station direction — 2026-12-03 Pacific

The owner wants Genesis Plaza to become a grand central station for travel between worlds. Build a monumental but bounded arrival hall with recognizable station wayfinding, a central clock, a departure board and distinct portal bays. Deliver real connections to existing destinations and clearly mark unassigned bays. Preserve the avatar realism priority and the small-scope approach. The initial implementation is documented in [GENESIS_STATION.md](GENESIS_STATION.md).

## Circular cosmic gateways — 2026-12-03 Pacific

Owner requests round, Stargate-like portals with a cosmic spiral inside and entry by jumping into the ring. Implemented original metal rings and luminous wedges with a procedural galaxy surface, without franchise glyphs or assets. Keep the central-station layout and realistic material direction. Jump entry is immediate; the directory remains optional. See COSMIC_PORTALS.md.
