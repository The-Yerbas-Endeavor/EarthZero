# Human foundation — source and reproduction

Five generated output assets from [CharacterCreator by Kasper Olesen](https://github.com/kblood/CharacterCreator/tree/852e48f316b90a0937234886630e4fb4cdfd1f78), pinned commit `852e48f316b90a0937234886630e4fb4cdfd1f78`: animated base body, T-shirt, jeans, shoes and short02 hair. Underlying human assets are from MakeHuman/MPFB. Generated assets and baked procedural animation are **CC0-1.0**, explicitly distinguished from the upstream GPL-3.0-or-later application code in the preserved [LICENSE-NOTES.md](source/LICENSE-NOTES.md), sections “Generated files” and third-party inventory. No upstream application code is included or used at runtime. The preserved [asset inventory](source/asset_licenses.json) records upstream attribution; only the five listed GLBs are bundled here.

Original GLBs are preserved unmodified with `.glb.source` suffix to avoid editor importing their unsupported quantization extension. [sources.json](sources.json) records pinned source URLs, exact sizes and SHA-256 for originals and derivatives. Runtime GLBs total 6,020,916 bytes / 46,828 triangles, across ten meshes and five matching 53-joint rigs. Combined originals and runtime files total 17,000,852 bytes.

Our optional offline converter uses the existing lockfile-pinned glTF-Transform 4.2.1 dependencies. It dequantizes vertices, removes KHR_mesh_quantization, retains only blink_left/blink_right morphs at zero weight, prunes unused data, writes dense accessors and embeds all buffers/textures. Dense buffers avoid Godot 4.7 rejecting shared sparse-index buffer views. Every decoded accessor value was compared against the previous derivatives and preserved exactly. The full 92-morph originals remain available for later reviewed appearance work. No network or Node dependency is needed to play.

From repository root, with Node installed:

```sh
cd tools/avatar-conversion
npm ci
node convert-foundation.mjs ../../client/art/human/source /tmp/earth-zero-human-runtime
```

Compare output SHA-256 against the manifest. All five files were reproduced byte-for-byte locally. This helper is Earth Zero code, independently written using glTF-Transform; it does not copy the upstream GPL implementation.

This is a human anatomy and animation foundation, not a scanned production digital double. Hair/eyelashes, eyes, skin, clothing folds and foot contact need further visual refinement. Original source material textures are retained; no AI-generated texture replacement ships in this milestone. Ready Player One imagery is research reference only and is not bundled.
