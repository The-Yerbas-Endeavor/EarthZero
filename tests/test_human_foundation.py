"""Bundled human provenance, bounded payload and native-runtime compatibility."""
import hashlib
import json
from pathlib import Path
import struct
import unittest

ART = Path(__file__).resolve().parents[1] / 'client/art/human'
PARTS = {'base_body_anim', 'clothing_tshirt', 'clothing_jeans', 'clothing_shoes', 'hair_short02'}

class HumanFoundationTest(unittest.TestCase):
    def test_source_integrity_and_budget(self):
        records = json.loads((ART / 'sources.json').read_text())
        self.assertEqual({r['file'] for r in records},
                         {p + '.glb' for p in PARTS} | {'source/' + p + '.glb.source' for p in PARTS})
        self.assertLess(sum(r['bytes'] for r in records), 20_000_000)
        for record in records:
            with self.subTest(file=record['file']):
                data = (ART / record['file']).read_bytes()
                self.assertEqual(len(data), record['bytes'])
                self.assertEqual(hashlib.sha256(data).hexdigest(), record['sha256'])
                self.assertEqual(record['license'], 'CC0-1.0')
                self.assertIn('852e48f316b90a0937234886630e4fb4cdfd1f78', record['source'])
                self.assertEqual(struct.unpack_from('<4sII', data), (b'glTF', 2, len(data)))
        self.assertIn('CC0-1.0', (ART / 'source/LICENSE-NOTES.md').read_text())

    def test_runtime_parts_and_animation(self):
        mesh_count = triangles = runtime_bytes = 0
        for part in sorted(PARTS):
            data = (ART / (part + '.glb')).read_bytes()
            runtime_bytes += len(data)
            length, kind = struct.unpack_from('<II', data, 12)
            self.assertEqual(kind, 0x4E4F534A)
            gltf = json.loads(data[20:20 + length])
            self.assertFalse(gltf.get('extensionsRequired'))
            # Native Godot 4.7 rejects the converter's shared sparse-index views.
            # Keep shipped derivatives dense regardless of source encoding.
            for accessor in gltf['accessors']:
                self.assertNotIn('sparse', accessor)
            self.assertEqual(len(gltf['skins']), 1)
            self.assertEqual(len(gltf['skins'][0]['joints']), 53)
            for item in gltf.get('buffers', []) + gltf.get('images', []):
                self.assertNotIn('uri', item)
            for mesh in gltf['meshes']:
                mesh_count += 1
                self.assertEqual(mesh['extras']['targetNames'], ['blink_left', 'blink_right'])
                self.assertEqual(mesh['weights'], [0, 0])
                for primitive in mesh['primitives']:
                    self.assertEqual(len(primitive['targets']), 2)
                    self.assertIn('JOINTS_0', primitive['attributes'])
                    self.assertIn('WEIGHTS_0', primitive['attributes'])
                    triangles += gltf['accessors'][primitive['indices']]['count'] // 3
            if part == 'base_body_anim':
                names = {a['name'] for a in gltf['animations']}
                self.assertTrue({'idle', 'idle_breathe', 'idle_look', 'walk', 'run', 'jump', 'fall', 'land'} <= names)
                self.assertEqual(len(names), 12)
        self.assertEqual(mesh_count, 10)
        self.assertLess(triangles, 60_000)
        self.assertLess(runtime_bytes, 7_000_000)
