# Earth Zero — Genesis

> **EarthZero is a universe, not a game engine. No single engine, operating system, hardware manufacturer or AI provider shall define its existence**

[Permanent founding principle](docs/FOUNDATION.md#permanent-founding-principle--technological-independence). This governs all future technology choices.

Working title; one evolving universe, no sequel. A community-built virtual universe with optional bring-your-own AI, portable worlds and persistent identity. Entertainment first. No time travel in current scope.

## Visual direction

Hyperrealism is the target from the beginning, including Genesis/Earth Zero and Frontier. Start with very small environments and prioritize visual fidelity over area. A small photographic-sky/material starting point is implemented for both worlds; the broad box-shaped environments remain prototypes. A skinned human now replaces the block explorer, with further character refinement still needed. See [visual direction](docs/VISUAL_DIRECTION.md) for the next small realistic slice and acceptance requirements.

## Start here — development continuity

- [Living handoff](docs/HANDOFF.md): checkpoint, exact resume action and known limitations.
- [Development rules](AGENTS.md) and [workflow](docs/DEVELOPMENT.md).
- [Development history](docs/DEVELOPMENT_HISTORY.md): milestone evidence.
- [Architecture](docs/ARCHITECTURE.md) and [founding specification](docs/FOUNDATION.md).
- [Static GLB asset profile](docs/STATIC_ASSETS.md) and [world packages](docs/WORLD_PACKAGES.md).

Always verify live GitHub state; documentation checkpoints may lag active branches.

## Development
Install Godot 4 (standard edition) from https://godotengine.org/download/linux/ and Git. Clone this repository and run `godot --path client` (use installed executable name). CI pins Godot 4.4.1 stable. No paid API or server required.

See [bundled arrival presentation](docs/WORLD_BACKGROUNDS.md) for the local CC0 assets, visual evidence, measured frame times and remaining limits.

## Current Genesis functionality
Playable local inhabitant with persistent UUID, founding and Frontier worlds, interactions, gateway travel, external AI creation briefs, validated JSON sandbox imports, persistent private world library, experimental portable .ezw packages, unified gateway, controller input and bundled skinned human explorer. Restricted GLB geometry, normals, UV and basic PBR material parsing/mesh construction are implemented but not exposed through an asset UI. Real Blender compatibility is an active development task. No multiplayer, globally authenticated identity or independent network hosting yet. No project license selected in the prior README; public visibility alone does not grant reuse rights.

## Controls
WASD / left stick movement; mouse / right stick camera; Space / Cross or A jump; Shift / held L3 sprint; E / Square or X interact; F7 / Triangle or Y library; Options/Menu game menu. Escape releases mouse; click recaptures. Default stick deadzone 0.2. PS5-style controller gameplay verified by owner; Xbox hardware and full controller-only dialog navigation remain unverified. Text entry and file pickers may require keyboard/mouse.

## Universal Gateway
Approach a bundled gateway and interact. Destination picker lists other bundled worlds and validated local library worlds. D-pad up/down selects, Cross/A travels, Circle/B cancels. Failed destinations preserve current world. F6 or controller return menu exits private worlds. Hardware acceptance of new gateway dialog remains pending.

## Genesis Avatar
The avatar is the main visual focus. A modular CC0 human now provides separate face/eye/skin materials, fitted clothing, a 53-joint rig, dedicated running/jumping/landing clips, breathing, look-around and blinking. Runtime mipmaps and soft eyelash/brow materials reduce fine-feature speckling. Appearance and personality diversity will grow from this small foundation; customization and conversational personality are not implemented. See [human avatar](docs/HUMAN_AVATAR.md) for sources, verification and remaining fidelity gaps. Physics, identity and travel remain unchanged.

## Genesis Central station
Genesis Plaza now has a vaulted interworld concourse, stone piers, bronze trim, a central clock and departure signage. Frontier remains the main gate; four side bays link saved private worlds, while empty bays are clearly unassigned. The gates are now round metal rings with animated cosmic spirals: jump through an active ring to enter its world directly. The gateway picker remains available as an optional directory. See [Genesis station](docs/GENESIS_STATION.md) for behavior, verification and remaining art work.

## Roadmap
Real Blender export compatibility, portable asset profile, Universal Asset Library, model placement, world asset references, small polished missions, AI-assisted creation and eventual multiplayer/independent hosting. See living handoff for the next actual task.

One universe. No sequel. Build small. Design for infinity.

### Landing portal and explorer

The small Genesis/Frontier presentation now includes a manufactured gateway with fitted panels, recessed lighting and fixed destination signage, plus refined human skin/fabric response and idle/airborne/landing poses. See [implementation and verification](docs/LANDING_PORTAL.md). Hyperrealism remains the target; current character art and the wider environments are unfinished. VR is deferred at the owner's request.
