"""Verify the exact small, local-only art payload documented for redistribution."""
import hashlib
import json
from pathlib import Path
import unittest

ART = Path(__file__).resolve().parents[1] / 'client/art/arrival'


class ArrivalAssetsTest(unittest.TestCase):
    def test_payload_integrity_and_budget(self):
        records = json.loads((ART / 'sources.json').read_text())
        names = [record['file'] for record in records]
        self.assertEqual(len(names), len(set(names)))
        self.assertEqual(len(names), 7)
        self.assertLess(sum(record['bytes'] for record in records), 10_000_000)
        for record in records:
            with self.subTest(file=record['file']):
                self.assertEqual(Path(record['file']).name, record['file'])
                payload = (ART / record['file']).read_bytes()
                self.assertEqual(len(payload), record['bytes'])
                self.assertEqual(hashlib.sha256(payload).hexdigest(), record['sha256'])
                self.assertEqual(record['license'], 'CC0-1.0')
                self.assertTrue(record['source'].startswith('https://polyhaven.com/a/'))
                self.assertTrue(record['author'])
