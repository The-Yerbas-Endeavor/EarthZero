# Earth Zero Universal Protocol — EZUP
Version: 0.1.0 | Founding draft | Genesis
Reconstructed from the founding conversation; not a verbatim archive.

## Purpose and principles
Interoperability between players, worlds, clients, servers, creations and agents independent of engine, language, OS, hardware or provider. Stable IDs, portability, independent hosting, extensibility, compatibility, privacy, attribution and affordability. Compatibility does not imply trust.

## Modules
Independently versioned EZ-ID (identity), EZ-WORLD (definitions), EZ-DISCOVERY (addressing), EZ-GATEWAY (travel), EZ-STATE (persistence), EZ-ASSET (assets), EZ-CAP (capabilities), EZ-CREATE (packages), EZ-AI (agents), EZ-NET (networking), EZ-TRUST (security), EZ-HISTORY (preservation). Profiles determine required modules.

## Identity and discovery
Random UUIDs initially for players, worlds, creators, organizations, assets, agents, creations and objects. IDs are not authentication. World manifests declare identity, version, creator, protocol, capabilities, entry points, dependencies, access, classification, hosting, license and integrity. Forks get new IDs. Local and independent directories, invites and gateways resolve aliases such as ez://zero and ez://world/<world-id> to stable IDs. No permanent central directory required.

## Gateway
Resolve destination, retrieve metadata, check compatibility and access, authenticate if necessary, transfer permitted state, load/connect, confirm arrival. Failed travel must preserve identity and state and allow safe return. Minimize disclosure.

## State
Separate player, world, session and history records. World operator controls local world state, not trusted universal player records. Transfers require authorization and compatibility.

## Assets and capabilities
Portable GLB/glTF, PNG/JPEG/WebP, Ogg/WAV, JSON UTF-8 and ZIP-compatible containers. Asset metadata includes ID, version, type, creator, license, dependencies, hash and resource requirements. Hashes establish integrity, not rights. Versioned capability identifiers such as movement.walk and interaction.inspect; reject unsupported mandatory capabilities, documented fallback for optional ones.

## Packages and agents
Proposed .ezw world, .eza asset, .ezc creation and .ezb brief extensions. Validate schema, integrity, dependencies, capabilities, resources, licensing metadata and security. No unrestricted executable code in Genesis. Manual brief exchange first; connected agents later with scoped permissions and explicit approval.

## Networking and trust
HTTPS for discovery/distribution, JSON messages, WebSocket or equivalent where appropriate. Gameplay transport separate and initially engine-specific. Authentication, scoped credentials, integrity, resource limits, restricted execution, revocation, reporting and recovery. Signatures do not establish safety. No credentials in packages.

## History and compatibility
Record versions, lineage, contributors and archives subject to privacy and rights. Distinguish verified records from claims. Semantic versioning, stable IDs, explicit migrations and namespaced extensions with review and tests.

## Genesis profile
Local identity, discovery, manifests, loading, gateways, packages, asset hash checks, capability negotiation, brief export, validation and local records. Federation, multiplayer, direct AI connections, cross-engine support and public hosting deferred. Governance, ownership and namespace administration unresolved.

One universe. One evolving protocol.
