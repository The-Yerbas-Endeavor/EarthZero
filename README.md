# Earth Zero — Genesis

Working title; one evolving universe, no sequel. A community-built virtual universe with optional bring-your-own AI, portable worlds and persistent identity. No time travel in current scope.

## Development
Install Godot 4 (standard edition) from https://godotengine.org/download/linux/ and Git. Clone this repository and run `godot --path client` (use the installed executable name). No paid API or server required.

## Controls
WASD move, Shift run, Space jump, mouse orbit, Escape release mouse, click recapture.

## Status
Genesis starter is experimental. Local identity is not authenticated. Portable world loading, validation, AI creation and multiplayer are future milestones. No license selected yet; public visibility does not grant reuse rights.

## Roadmap
G0 repository and specifications; G1 playable inhabitant; G2 portable founding world; G3 gateways; G4 AI briefs and validated imports; G5 externally created playable world.

## Controller (experimental)
Godot standardized gamepad mapping: left stick movement, right stick camera, Cross/A jump, Square/X interact, L3 held sprint, Triangle/Y library, Options/Menu opens resume/return menu. Keyboard and mouse remain supported. Default stick deadzone 0.2. Physical DualSense/Xbox testing and complete controller-only dialog navigation remain pending. Text entry and file pickers may require keyboard/mouse.

## Universal Gateway
Approach a bundled gateway and interact (E or Square/X). The destination picker lists other bundled worlds and validated local library worlds. D-pad up/down selects, Cross/A travels, Circle/B cancels. Keyboard and mouse remain supported. Failed destinations preserve the current world. F6 or the controller return menu exits private worlds. PS5-style controller gameplay was reported working by the project owner on December 2, 2026; the new gateway dialog still needs hardware acceptance testing.

## Genesis Avatar
The original procedural low-poly explorer replaces the visual capsule without changing character collision, camera, identity or world travel. Idle, walk, run and airborne poses are driven by actual player motion. This is a temporary rigid-part humanoid, not a skinned skeletal model; imported character models, customization and animation retargeting remain future work. No third-party asset dependencies.
