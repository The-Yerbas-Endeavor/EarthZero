# Visual direction — hyperrealism from Genesis

Owner directive, 2026-12-02 Pacific: Earth Zero must target hyperrealism from the beginning. This applies to the Genesis/Earth Zero arrival space and Frontier, not only a future release. Begin very small. Reduce the amount of environment before compromising the visual target.

## Target and current state

Aim for believable real-world scale, physically plausible lighting, material response, surface detail, natural forms and atmospheric depth. The optimistic utopian/oasis mood and original futuristic architecture remain valid; they must be expressed realistically. Avoid copying recognizable copyrighted settings. A futuristic setting need not look cartoonish or low-poly.

The current box-based gameplay worlds, rigid-part explorer and procedural skyline are functional prototypes. The backdrop delivered at 7166699 was rendered and tested, but is stylized and does **not** satisfy the owner's hyperrealistic target. Keep that distinction in every handoff. Automated tests establish behavior, not artistic acceptance. Do not describe current graphics as hyperrealistic or visually approved.

## Small first milestone

Build one tiny, coherent arrival view/playable area for Genesis and one tiny Frontier view, preserving travel and the mission. Each should demonstrate a realistic sky/horizon, carefully tuned daylight and shadows, convincing ground and one focal environmental feature. Expand only after inspecting actual in-engine gameplay views and getting owner feedback. Existing test geometry can remain outside the finished slice while it is explicitly labeled prototype content.

Use original or appropriately licensed free content, local assets, bounded resources and existing hardware. Record sources and redistribution terms. No paid services, giant asset pipeline or external runtime server. Do not loosen import validation to obtain visual detail. Bundled trusted rendering work and the portable imported-world profile remain distinct; any new material/texture support needs bounded implementation and tests.

Start by inspecting the current Godot Compatibility rendering and asset constraints, then implement the smallest realistic slice they can support. If a renderer or asset-format change is necessary, document the concrete visual need, performance cost and compatibility impact. Do not silently change the renderer or promise hyperrealistic output from the current untextured box subset.

## Verification

Capture the real game at player eye/camera height, including movement around the small area and travel between worlds. Inspect exposure, material scale, lighting consistency, silhouettes, texture detail, shadows, ground contact and UI readability. Preserve mission, collision, identity and controls. Record Godot version, renderer, hardware, resolution and measured frame time/FPS; no minimum FPS or hardware budget has yet been agreed. Do not invent a performance target.

The owner clarified “minimal frames” as a basic visual starting point, not a full-fledged video rendering. Deliver a small initial in-engine presentation for Genesis and Frontier; no cinematic/video production or frame-rate requirement is implied. Hyperrealism remains the visual target, with deliberately limited initial scope.

## Immediate handoff

The next visual implementation must replace/refine the prototype presentation into a small realistic slice, not grow the stylized skyline into a larger environment. Resolve recorded desktop shader-cache/sky cleanup diagnostics as part of verifying that slice. Existing gameplay tests and direct-to-main beta delivery remain required.
