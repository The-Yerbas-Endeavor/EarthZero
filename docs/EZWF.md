# Earth Zero Universal World Format — EZWF
Version: 0.1.0 | Founding draft | Genesis
Reconstructed from the founding conversation; not a verbatim archive.

## Purpose
Portable, versioned, identifiable, extensible, validatable, attributable and preservable world definitions independent of engine and AI provider. Earth Zero itself uses the same format.

## Package
Proposed .ezw ZIP-compatible archive or directory: manifest.json, environment/, scenes/, assets/ (models, textures, audio, animations), entities/, behaviors/, gameplay/, gateways/, permissions/, localization/, tests/, LICENSE, contributors.json. Only manifest and profile-required files mandatory. No credentials or unrestricted executable code.

## Manifest
Permanent world ID, name, world and format versions, protocol compatibility, description, creator, entry scene, required/optional capabilities, dependencies, access, classification, license and integrity. Forks receive new IDs and lineage.

## Coordinates and scenes
Right-handed Y-up, meters, seconds, quaternion rotations, local scene origins. Planetary coordinates deferred. Portable scene definitions include terrain, static/dynamic objects, characters, lighting, atmosphere, collision, spawn points, interactions, audio and gateways. Engine caches are derived, not authoritative.

## Entities and assets
Component-based transforms, visuals, collision, physics, interaction, inventory, animation, behavior, audio and persistence using supported capabilities. GLB/glTF, PNG/JPEG/WebP, Ogg/WAV and UTF-8 JSON. Validate hashes, dependencies, formats and license metadata.

## Environment and gameplay
Configure gravity, lighting, atmosphere, weather, cycles, temperature, terrain, water and hazards where supported. Unsupported required functionality must not silently alter gameplay. World-specific rules cannot directly modify universal records.

## Behaviors
Declarative events, conditions and bounded predefined actions: doors, switches, messages, collection, animation, environmental changes and gateways. No arbitrary scripts or native libraries. Future programmable extensions require separate security design.

## Gateways and avatars
Gateway ID, destination, entry, access, capabilities and interaction; safe failure under EZ-GATEWAY. Worlds may restrict avatar appearance, dimensions, movement, equipment and abilities without permanently changing universal identity.

## State and permissions
Runtime state separate from packages; updates preserve state through explicit migrations. Entry, observation, interaction, building, modification, administration, AI, publishing and export permissions enforced by runtime/server, not manifest alone.

## Attribution and validation
Preserve licenses, sources, modifications, redistribution and fork rights; AI does not automatically confer ownership. Validate schema, paths, integrity, formats, dependencies, capabilities, references, gateways, resources and security. Reject unsafe paths and executables. Failed import must not alter trusted state. Validation is not proof of safety or copyright clearance.

## Performance and versions
Declare geometry, textures, entities, physics, audio, simulation and network requirements; enforce actual limits. Lightweight, standard, high-detail and experimental profiles proposed. Pin dependencies, version worlds independently, preserve archives and provide migrations.

## AI and Genesis
Supply schemas, capabilities, assets, examples, limits and validation to agents. Genesis supports one entry scene, static 3D, lighting, spawn, entities, collision, movement, predefined interactions, local gateways, portable assets, local import and persistence. Multiplayer, advanced physics, programmable extensions, autonomous simulations and planetary scale deferred.
