import fs from 'node:fs';
import { createRequire } from 'node:module';
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dequantize } from '@gltf-transform/functions';
import { MeshoptDecoder } from 'meshoptimizer';
import { PNG } from 'pngjs';
const require = createRequire(import.meta.url);
if (process.argv.length !== 4) throw Error('Usage: node convert.mjs source.glb output.glb');
fs.copyFileSync('node_modules/three/examples/jsm/libs/basis/basis_transcoder.js','basis_transcoder.cjs');
const factory=require('./basis_transcoder.cjs');
const basis=await factory({wasmBinary:fs.readFileSync('node_modules/three/examples/jsm/libs/basis/basis_transcoder.wasm')});
basis.initializeBasis();
await MeshoptDecoder.ready;
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder});
const doc=await io.readBinary(new Uint8Array(fs.readFileSync(process.argv[2])));
await doc.transform(dequantize());
for(const texture of doc.getRoot().listTextures()){
 const file=new basis.KTX2File(texture.getImage());
 if(!file.isValid()||!file.startTranscoding())throw Error('Invalid KTX2');
 const width=file.getWidth(),height=file.getHeight();
 const pixels=new Uint8Array(file.getImageTranscodedSizeInBytes(0,0,0,13));
 if(!file.transcodeImage(pixels,0,0,0,13,0,-1,-1))throw Error('Transcode failed');
 texture.setImage(PNG.sync.write({width,height,data:Buffer.from(pixels)})).setMimeType('image/png');
 console.log(texture.getName(),width,height);
 file.close();file.delete();
}
for(const ext of doc.getRoot().listExtensionsUsed()){
 if(['EXT_meshopt_compression','KHR_mesh_quantization','KHR_texture_basisu'].includes(ext.extensionName))ext.dispose();
}
await io.write(process.argv[3],doc);
console.log('Converted',fs.statSync(process.argv[3]).size);
