import fs from 'node:fs';
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dequantize, prune } from '@gltf-transform/functions';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);
if (process.argv.length !== 4) throw Error('Usage: node convert-foundation.mjs source-folder output-folder');
const folder = process.argv[2];
const output = process.argv[3];
fs.mkdirSync(output, {recursive:true});
for(const file of ['base_body_anim','clothing_tshirt','clothing_jeans','clothing_shoes','hair_short02']){
 const doc=await io.readBinary(new Uint8Array(fs.readFileSync(folder+'/'+file+'.glb.source')));
 await doc.transform(dequantize());
 for(const mesh of doc.getRoot().listMeshes()){
  const names=mesh.getExtras().targetNames||[];
  const keep=names.map((name,i)=>({name,i})).filter(x=>['blink_left','blink_right'].includes(x.name));
  for(const prim of mesh.listPrimitives()){
   const targets=prim.listTargets();
   for(let i=targets.length-1;i>=0;i--)if(!keep.some(x=>x.i===i))prim.removeTarget(targets[i]);
  }
  mesh.setWeights(keep.map(()=>0));mesh.setExtras({targetNames:keep.map(x=>x.name)});
 }
 for(const node of doc.getRoot().listNodes())if(node.getMesh())node.setWeights(node.getMesh().getWeights());
 for(const ext of doc.getRoot().listExtensionsUsed())if(ext.extensionName==='KHR_mesh_quantization')ext.dispose();
 await doc.transform(prune());
 // Godot 4.7 rejects shared sparse-index buffer views emitted by this writer.
 // Dense accessors preserve values and avoid that version-sensitive decode path.
 for(const accessor of doc.getRoot().listAccessors())accessor.setSparse(false);
 await io.write(output+'/'+file+'.glb',doc);
 console.log(file,fs.statSync(output+'/'+file+'.glb').size);
}
