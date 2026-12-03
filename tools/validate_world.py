"""Validate experimental EZWF metadata; never load assets or execute data."""
import argparse
import json
import re
from pathlib import Path

MAX_BYTES = 65536
UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
KEYS = {"format_version", "world_id", "creator_id", "name", "capabilities"}


def unique_pairs(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Duplicate JSON key")
        result[key] = value
    return result


def validate(data):
    if len(data) > MAX_BYTES:
        raise ValueError("Manifest too large")
    obj = json.loads(data.decode("utf-8"), object_pairs_hook=unique_pairs)
    if type(obj) is not dict or set(obj) != KEYS:
        raise ValueError("Invalid manifest fields")
    if type(obj["format_version"]) is not int or obj["format_version"] != 1:
        raise ValueError("Unsupported version")
    for key in ("world_id", "creator_id"):
        if type(obj[key]) is not str or not UUID.fullmatch(obj[key]):
            raise ValueError("Invalid identifier")
    name = obj["name"]
    if type(name) is not str or not 1 <= len(name) <= 100:
        raise ValueError("Invalid name")
    if type(obj["capabilities"]) is not list or obj["capabilities"]:
        raise ValueError("Unsupported capabilities")
    return obj


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    args = parser.parse_args()
    try:
        if not args.manifest.is_file() or args.manifest.is_symlink():
            raise ValueError("Expected regular manifest file")
        with args.manifest.open("rb") as source:
            validate(source.read(MAX_BYTES + 1))
    except (ValueError, OSError, RecursionError) as exc:
        parser.exit(1, f"Rejected: {exc}\n")
    print("Valid EZWF v1 metadata")


if __name__ == "__main__":
    main()
