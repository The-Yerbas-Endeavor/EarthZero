"""Integrity and runtime compatibility of the fixed trusted human asset."""
import hashlib
import json
from pathlib import Path
import struct
import unittest

ART = Path(__file__).resolve().parents[1] / 'client/art/avatar'


class AvatarAssetTest(unittest.TestCase):
    def test_preserved_source_and_decoded_model(self):
        records = json.loads((ART / 'sources.json').read_text())
        self.assertEqual({r['file'] for r in records}, {'source-casual-walker-v1.glb.source', 'explorer.glb'})
        self.assertLess(sum(r['bytes'] for r in records), 6_000_000)
        for record in records:
            with self.subTest(file=record['file']):
                data = (ART / record['file']).read_bytes()
                self.assertEqual(len(data), record['bytes'])
                self.assertEqual(hashlib.sha256(data).hexdigest(), record['sha256'])
                self.assertEqual(record['license'], 'CC0-1.0')
                self.assertEqual(struct.unpack_from('<4sII', data), (b'glTF', 2, len(data)))
        data = (ART / 'explorer.glb').read_bytes()
        length, kind = struct.unpack_from('<II', data, 12)
        self.assertEqual(kind, 0x4E4F534A)
        manifest = json.loads(data[20:20 + length])
        self.assertFalse(manifest.get('extensionsRequired'))
        self.assertEqual(len(manifest['skins'][0]['joints']), 55)
        self.assertTrue({'idle', 'walk'}.issubset({a['name'] for a in manifest['animations']}))
        self.assertEqual(len(manifest['images']), 3)
        for image in manifest['images']:
            self.assertEqual(image['mimeType'], 'image/png')
            self.assertNotIn('uri', image)
        for buffer in manifest['buffers']:
            self.assertNotIn('uri', buffer)
        triangles = sum(manifest['accessors'][p['indices']]['count'] // 3
                        for mesh in manifest['meshes'] for p in mesh['primitives'])
        self.assertEqual(triangles, 27997)
