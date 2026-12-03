# Human explorer source and license

**Casual Walker v1**, by tevy, released under **CC0-1.0**.

- Model and license declaration: https://tevy.dev/models/casual-walker
- Pinned original: https://tevy.dev/models/casual-walker/v1/lod0.glb
- CC0: https://creativecommons.org/publicdomain/zero/1.0/
- Verified 2026-12-02 Pacific. `sources.json` pins byte counts and SHA-256.

`source-casual-walker-v1.glb.source` preserves the unmodified 1,789,516-byte download. The `.source` suffix prevents Godot's editor from trying to import the unsupported compressed original. `explorer.glb` is a 3,374,240-byte decoded derivative for the CI-pinned Godot 4.4.1: meshopt geometry decoded, quantized attributes dequantized, and Basis/KTX2 textures transcoded to lossless PNG. Compression-extension declarations were removed only after decoding. The skeleton, geometry, texture dimensions and animation data are retained. No proprietary game character or Rockstar asset is included.

The model contains 27,997 triangles, a 55-joint skeleton, three embedded material maps and idle/walk/wave/look-around clips. The game currently uses idle and walk only. The original model faces +Z with feet at Y=0; the client rotates it 180° and lowers it 1 m relative to the unchanged player capsule.

## Optional offline reproduction

No npm, Blender, network or decoder installation is required to play. Conversion tools are confined to `tools/avatar-conversion` and are not part of the game runtime. To reproduce, from that directory:

```sh
npm ci --ignore-scripts --no-audit --no-fund
node convert.mjs ../../client/art/avatar/source-casual-walker-v1.glb.source /absolute/path/explorer.glb
```

The lockfile pins glTF Transform, meshoptimizer, the Three.js Basis transcoder and PNG encoder. The helper makes a local CommonJS copy of the installed transcoder for Node execution. Generated `node_modules` and `basis_transcoder.cjs` must not be committed. No generator/library code is embedded in the exported GLB. The CC0 asset license does not relicense the game's source code.

This is a fixed trusted client asset, not newly supported arbitrary public GLB import. The existing restricted importer and its validation tests remain unchanged.
