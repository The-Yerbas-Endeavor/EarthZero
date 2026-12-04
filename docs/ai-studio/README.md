# Earth Zero AI Studio

Optional, independent local graphics production environment. EarthZero's permanent [technological independence principle](../FOUNDATION.md) applies: Blender, CUDA, SDXL and Ollama are replaceable production tools, not runtime requirements.

## Verified development checkpoint — 2026-12-03 Pacific

- Two existing workstations, three GTX 1080 Ti GPUs (11 GiB each, independent VRAM).
- Local ComfyUI/SDXL image generation, Ollama Qwen planning and vision inspection, TripoSR textured reconstruction and GLB conversion.
- GPU job locking and synchronization of generated assets between workstations.
- Official Blender 5.0.1, build a3db93c5b259, on both workstations.
- Poly Haven photographic HDRI, 2K PBR materials (stone_floor, forrest_ground_01, rock_tile_floor), and native botanical assets (fern_02, pachira_aquatica_01, island_tree_01). Downloads checked against provider size and checksums; preserve source and CC0 provenance.
- Oasis V1 procedural scene, V2 HDRI lighting, V3 photographic materials, V4 botanical instances. V4 hides 1,357 primitive vegetation objects. V4 scene saved at approximately 243 MB.
- Owner-reported V4 full-HD 128-sample benchmarks on one dedicated GTX 1080 Ti, CPU OpenImageDenoise: CUDA 56.45 seconds; OptiX 57.75 seconds. Both passed. CUDA is the initial default; performance varies by scene.
- Initial local SDXL architectural image completed in 90 seconds at 1024 square. Dedicated 1344 x 768 concept workflow installed and submitted; completion not yet verified in the available logs. Concept directory synchronization enabled.

## Image gallery and provenance

Local images belong under concepts/oasis/ and benchmarks/oasis/ as documentation evidence, not playable assets. Upload actual workstation-generated PNGs with SHA-256, seed, model and workflow metadata where available; distinguish 2D concepts from editable Blender scene renders. Do not publish private configuration, model weights or generated working scene files. Review licensing before publication. ChatGPT-generated references are not evidence of local generation.

No image files are included in this documentation-only checkpoint: they remain on the owner workstations.

## Next steps

1. Verify and inspect the widescreen local concept.
2. Compare V4 reference-conditioned SDXL variations with a common seed and denoising strengths 0.25, 0.45 and 0.65. The proposed workflow has not been verified; image-to-image does not guarantee geometric preservation.
3. Evaluate locally with Qwen vision, including photographic realism and structural consistency; retain human acceptance.
4. Refine the actual editable V5 scene: limestone details, structural joints, pool corners, water, terrain, lighting and composition. Preserve V4.
5. Test a high-resolution local render, then export a small portable asset slice with source attribution and resource budgets; validate against the EarthZero import profile before in-game integration.

Hyperrealism remains a target, not an accepted result. Automated scene refinement, 4K acceptance and game integration remain unverified. No paid generation service or mandatory external runtime is required. This checkpoint does not modify gameplay or claim that the local scripts are versioned in this repository.
