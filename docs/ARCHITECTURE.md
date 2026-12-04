# Architecture — development draft

Start with a modular local application: Godot client, Core (identity and persistence), World Engine, Creation Engine, Capability Registry, Validation Engine, Universal Library. Keep interfaces data-driven and replaceable. Python tools validate packages independently of Godot. Use atomic local saves and versioned formats. No distributed services required for Genesis.

## Permanent founding principle

> **EarthZero is a universe, not a game engine. No single engine, operating system, hardware manufacturer or AI provider shall define its existence**

This permanent owner directive is established in [FOUNDATION.md](FOUNDATION.md#permanent-founding-principle--technological-independence). Apply it as follows:

- Define universe identity, worlds, capabilities and persistent state through documented, versioned contracts, independent of a single engine or vendor account. Preserve identity and authorized state during migrations.
- Treat rendering, physics, input, operating-system services, hardware acceleration and AI integrations as replaceable implementation boundaries. Engine-specific resources and caches are derived from preserved source data wherever practical.
- Preserve original assets, licensing, attribution and portable representations. Document any feature that depends on a particular runtime and its compatibility, fallback or migration requirements; never silently discard required behavior.
- Keep AI optional and provider-independent. A provider subscription or continued operation must not be a condition for the universe to exist or for basic participation.
- Evaluate dependencies for lock-in and document how data and functionality can be preserved or migrated if the engine, platform, hardware vendor or provider changes.

Godot/GDScript and the current desktop are the present implementation. This principle sets the enduring architectural requirement; it does not claim that alternate clients, all operating systems/hardware, automatic migration or cross-engine execution already work. Continue bounded delivery in the existing runtime while maintaining these boundaries.

## Vision and boundaries
One persistent evolving universe, no sequel; Earth Zero is a working title. Entertainment first; independent worlds may have different genres, physics, objectives, progression and access rules. Community creation is intended to become the primary expansion mechanism. The six founding v0.1.0 drafts remain authoritative conceptual foundations, not finalized standards.

## Portable assets and Universal Library
The planned library contains materials, textures, buildings, furniture, environmental objects, characters, animations, vehicles, terrain, audio, interactive objects and capabilities. Reuse compatible assets subject to license and permissions; avoid unnecessary duplicate payloads across worlds. GLB/glTF 2.0 is the preferred portable model source, not Godot-specific resources. Preserve original assets; generated engine caches and optimizations are derived data.

Asset IDs identify an asset across authorized revisions; content hashes identify exact bytes, independent of filename, storage location, repository or host. Plan independent versions, creator attribution, licensing, dependencies, compatibility/resource requirements and historical versions. Pin historical world references to exact revisions. Hashes do not prove creator identity or legal rights. Do not prematurely implement a distributed registry.

Material roadmap: PBR base color/textures, metallic/roughness, normal maps, ambient occlusion, emissive, alpha/transparency, multiple materials, UVs/texture transforms, double-sided materials, overrides and reusable references. Advanced effects through reviewed versioned capabilities, never unrestricted imported shaders. Warn or reject unsupported properties; document explicit fallbacks. Current single opaque untextured material is only an early bounded profile; see STATIC_ASSETS.md.

## Worlds and capabilities
Separate world definitions, portable assets, material definitions, capabilities, runtime state and engine-specific caches. Proposed .ezw packages reference portable assets and declare required/optional capabilities, versions and dependencies. Never silently ignore unsupported required functionality. Implement reusable reviewed capabilities once; illustrative future identifiers: movement.walk/run/jump, interaction.inspect/activate/door, gateway.travel, state.local_save. These examples are not promises of implemented registry entries. Imported worlds should be playable without recompilation.

Universal identity persists across world travel, updates and hosting changes. World-specific abilities, equipment, progression and appearance restrictions are separate from permanent identity. Future avatar customization references portable models/materials. Current EZ-ID is only a local UUID.

## Bring Your Own AI
AI is optional for gameplay, useful for growth. Manual brief export and package import precede direct agent connections. Provide agents structured assignments, supported capabilities, reusable assets/materials, specs/schemas, examples, performance limits, validation tools and acceptance criteria. Users should not need game source access to contribute. Example: create a metallic futuristic doorway using library materials and emissive blue lighting, compatible with interaction.door once that capability exists. Do not encourage invented unsupported shader or gameplay definitions. Publish machine-readable compatibility profiles where practical.

## Security, preservation and independence
Treat all external and AI-created inputs as untrusted. Enforce formats, paths, geometry complexity, texture dimensions/memory, material/texture counts, dependency integrity, extension allowlists and aggregate resource budgets. No arbitrary scripts, native code or shaders in ordinary packages. Target modest hardware. Keep original data, validate before commit and preserve existing identities. Genesis Vault is a future way to revisit historical worlds/assets/materials where preservation is practical and lawful; updates must not make history unnecessarily unreconstructable.

Godot 4 is the initial runtime, not a permanent requirement. Universal specifications should not depend on rendering/physics engines, graphics APIs, networking stacks, AI providers, OS or hardware. Cross-engine runtime support itself is deferred.

## Scope and sequence
Target $20/month software/AI budget; free/open-source tools, no required paid APIs, compute rentals or purchases. Local-first small tested increments. Immediate work: real Blender exporter evidence, bounded compatibility profile, local asset identity/storage, preview and placement, portable references. Deliver small polished missions in parallel with foundations rather than indefinitely postponing entertainment. Later community creation, skeletal avatars and independent hosting. Time travel, butterfly effects, autonomous civilizations, massive multiplayer, advanced economies, VR/AR and cross-engine execution are deferred.

## Rendering direction — owner amendment, 2026-12-02
Hyperrealism is required as the initial visual target for Genesis/Earth Zero and Frontier. Deliver very small realistic slices before enlarging environments. The current GL Compatibility renderer, bounded box scenes and restricted untextured GLB profile describe implementation limits, not the final aesthetic. Evaluate realistic lighting/material needs without weakening portable-world security or introducing a giant pipeline. See [VISUAL_DIRECTION.md](VISUAL_DIRECTION.md).
