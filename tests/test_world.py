import json
import unittest
from pathlib import Path
from tools.validate_world import validate, MAX_BYTES


class WorldTests(unittest.TestCase):
    def setUp(self):
        self.path = Path("worlds/earth-zero/manifest.json")
        self.obj = json.loads(self.path.read_text())

    def test_examples(self):
        for path in Path("worlds").glob("*/manifest.json"):
            with self.subTest(path=path):
                validate(path.read_bytes())

    def test_rejections(self):
        for changes in [
            {"format_version": True}, {"format_version": 2},
            {"world_id": "../bad"}, {"name": ""}, {"name": "x" * 101},
            {"capabilities": ["execute"]}, {"script": "evil.gd"},
            {"capabilities": {}},
        ]:
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                validate(json.dumps(self.obj | changes).encode())

    def test_invalid_input(self):
        for data in [b"{}", b"[]", b"not json", b"\xff", b" " * (MAX_BYTES + 1),
                     b'{"name":"a","name":"b"}']:
            with self.subTest(length=len(data)), self.assertRaises(ValueError):
                validate(data)


if __name__ == "__main__":
    unittest.main()
