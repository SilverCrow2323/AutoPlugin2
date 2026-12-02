#!/usr/bin/env python3
"""Patch the Vita SFO identity for the standalone AutoPlugin NX application."""
from __future__ import annotations

import struct
import sys
from pathlib import Path

TITLE = "AutoPlugin NX"
TITLE_ID = "APNEXUS01"


def patch_sfo(path: Path) -> None:
    data = bytearray(path.read_bytes())
    if len(data) < 20:
        raise SystemExit("ERROR: param.sfo is truncated")

    magic, version, key_table, data_table, count = struct.unpack_from("<5I", data, 0)
    if magic != 0x46535000:
        raise SystemExit("ERROR: invalid param.sfo magic")

    found: set[str] = set()
    for index in range(count):
        entry = 20 + index * 16
        if entry + 16 > len(data):
            raise SystemExit("ERROR: param.sfo index table is truncated")
        key_offset, fmt, length, max_length, value_offset = struct.unpack_from("<HHIII", data, entry)
        key_start = key_table + key_offset
        key_end = data.find(b"\\0", key_start)
        if key_end < 0:
            raise SystemExit("ERROR: malformed param.sfo key table")
        key = data[key_start:key_end].decode("ascii", errors="strict")
        replacement = {"TITLE": TITLE, "TITLE_ID": TITLE_ID}.get(key)
        if replacement is None:
            continue
        if fmt != 0x0204:
            raise SystemExit(f"ERROR: {key} is not a string field")
        encoded = replacement.encode("utf-8") + b"\\0"
        if len(encoded) > max_length:
            raise SystemExit(f"ERROR: {key} replacement exceeds its SFO field")
        start = data_table + value_offset
        end = start + max_length
        if end > len(data):
            raise SystemExit(f"ERROR: {key} data field is outside param.sfo")
        data[start:end] = encoded + bytes(max_length - len(encoded))
        struct.pack_into("<I", data, entry + 4, len(encoded))
        found.add(key)

    missing = {"TITLE", "TITLE_ID"} - found
    if missing:
        raise SystemExit("ERROR: missing SFO fields: " + ", ".join(sorted(missing)))

    path.write_bytes(data)
    print(f"Patched {path}: TITLE={TITLE!r}, TITLE_ID={TITLE_ID}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: patch-param-sfo.py <param.sfo>")
    patch_sfo(Path(sys.argv[1]))
