# Genesis Central — interworld concourse

Owner direction, 2026-12-03 Pacific: Genesis Plaza should feel like a grand central station with portals to other worlds. This milestone makes that idea playable within the existing Genesis footprint. It is an original station-inspired design, not a replica of a particular building. Hyperrealism remains the target; the environment is still an early architectural/material pass.

## Arrival hall

A 34 × 46 m plaza floor supports a 14.5 m high elliptical barrel vault, pale stone piers, bronze ribs and inlays, recessed windows, side galleries, warm overhead practicals, a four-faced analog clock and a departure board. The existing Frontier gate anchors the north end. Four numbered private-world bays line the sides. The clock is a fixed architectural display at approximately 10:10, not a real-time clock. Crown/window panels use opaque reflective materials; no real glass transmission or baked interior lighting is claimed.

The hall reuses existing local materials and the manufactured portal batching helper; there are no new downloaded assets or dependencies. `genesis_station.gd` builds trusted bundled geometry only. New columns, gallery walls and ring frames have segmented collisions; unassigned apertures have solid barriers; decorative vault/trim/clock geometry does not add collisions. The original central platform expands, while the Lab, Vault, token position, main gate, player spawn and world identity remain. Open side passages preserve Lab/Vault access; the south entrance remains open. Broad exterior terrain and the older service-building facades remain unfinished.

## Worlds and portals

- Gate 01 is a circular Frontier gateway with an animated cosmic spiral. Jump through it to travel directly.
- Bays 02–05 bind to the first four valid saved private worlds, sorted by world ID for stable assignment. Each displays its world name and activates its circular cosmic surface. Jump through the ring to enter that world; no confirmation is required.
- Unassigned bays are labeled **UNASSIGNED**, darkened with a solid aperture barrier, and have no travel interaction. They do not advertise invented worlds.
- Additional saved worlds remain accessible through the existing full gateway directory. No world data is copied into the station and no external server is contacted.
- Assignment refreshes on entering Genesis and after a package import. Removed/invalid destinations still fail through the existing validated travel path without changing the current world.

`main.gd` keeps station-specific gateway entries separate from serialized scene interactions. Private imported worlds and Frontier do not receive station architecture or station links. Existing controller/menu behavior, persistence, missions, local inventory and community capabilities remain intact.

## Verification

The new station regression covers four empty bays, bounded geometry, real saved-world assignment, overflow directory access, proximity selection, inactive barrier state, private-world travel, return/rebuild, removal, world isolation and preserved identity. Physical ray checks include capsule-width margins along the central route and both service passages. This is not exhaustive collision or controller acceptance.

All 23 self-contained Godot tests and launch smoke passed locally on pinned 4.4.1; seven Python tests and all three manifests passed. The station test is included in Genesis CI with error-log checks. Actual 1440×900 desktop concourse, vault, portal-bay and clock views were inspected on pinned Godot 4.4.1 / GTX 1080 Ti / GL Compatibility. See [station report](evidence/genesis-station-views.json): four views, 180 uncapped frame-loop samples per view, median 1.228–1.800 ms and p95 2.240–2.962 ms, 113–240 draw calls. These short loop timings are not isolated GPU measurements or a low-end performance guarantee.

Use `client/tools/capture_station.gd` with a desktop display and one absolute output directory to reproduce the views. The [arrival capture](evidence/genesis-station-movement.json) also passed on installed Godot 4.7.2: 7.93 m walking, 1.32 m jumping and successful landing in Genesis and Frontier. VSync-on median frame-loop intervals were 16.676 / 16.660 ms, p95 17.329 / 17.206 ms. Both desktop tools exited 0. Existing HDR metadata and sky-texture shutdown diagnostics remain separate from station behavior. Owner aesthetic acceptance and physical controller playthrough are still pending.

## Next visual work

Refine the arrival composition, service facades, layered ceiling detail and interior lighting before enlarging the station. Add reviewed preview imagery for real destinations only after the portal assignments are accepted. Keep the avatar's realism work active; this station direction does not replace the human face/hair/expression priorities. No VR or multiplayer hosting work is introduced.

## Circular portal follow-up

The current ring geometry, cosmic surface and jump entry supersede the initial rectangular gate/shutter presentation. See [COSMIC_PORTALS.md](COSMIC_PORTALS.md) for current mechanics and verification. The measurements above describe the initial station milestone.
