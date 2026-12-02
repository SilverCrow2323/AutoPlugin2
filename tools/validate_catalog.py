#!/usr/bin/env python3
"""Audit active Vita plugin catalogue entries without executing Lua."""

from __future__ import annotations

import argparse
import json
import re
import stat
import sys
import unicodedata
from pathlib import Path, PurePosixPath
from typing import Any

FIELD_RE = re.compile(
    r"""([A-Za-z_][A-Za-z0-9_]*)\s*=\s*("""
    r'"(?:\\.|[^"\\])*"|'
    r"'(?:\\.|[^'\\])*'|"
    r"[^,\n}]+)"
)
PLUGIN_SUFFIXES = (".skprx", ".suprx", ".prx", ".vpk")


def _long_bracket_opener(source: str, index: int):
    """Return content offset and closing delimiter for Lua [=*[ strings."""
    if index >= len(source) or source[index] != "[":
        return None
    cursor = index + 1
    while cursor < len(source) and source[cursor] == "=":
        cursor += 1
    if cursor >= len(source) or source[cursor] != "[":
        return None
    equals = source[index + 1:cursor]
    return cursor + 1, "]" + equals + "]"


def strip_lua_comments(source: str) -> str:
    """Replace Lua comments with spaces while preserving string contents."""
    out: list[str] = []
    i = 0
    state = "normal"
    quote = ""
    long_close = ""

    while i < len(source):
        char = source[i]
        nxt = source[i + 1] if i + 1 < len(source) else ""

        if state == "normal":
            if char in ("'", '"'):
                quote = char
                state = "string"
                out.append(char)
                i += 1
            elif char == "-" and nxt == "-":
                opener = _long_bracket_opener(source, i + 2)
                if opener is None:
                    state = "line"
                    out.extend("  ")
                    i += 2
                else:
                    content_start, long_close = opener
                    out.extend(" " * (content_start - i))
                    i = content_start
                    state = "long_comment"
            elif char == "[":
                opener = _long_bracket_opener(source, i)
                if opener is None:
                    out.append(char)
                    i += 1
                else:
                    content_start, long_close = opener
                    out.append(source[i:content_start])
                    i = content_start
                    state = "long_string"
            else:
                out.append(char)
                i += 1

        elif state == "string":
            out.append(char)
            i += 1
            if char == chr(92) and i < len(source):
                out.append(source[i])
                i += 1
            elif char == quote:
                state = "normal"

        elif state == "line":
            if char == chr(10):
                out.append(chr(10))
                state = "normal"
            else:
                out.append(" ")
            i += 1

        elif state == "long_comment":
            if source.startswith(long_close, i):
                out.extend(" " * len(long_close))
                i += len(long_close)
                state = "normal"
            else:
                out.append(chr(10) if char == chr(10) else " ")
                i += 1

        else:
            if source.startswith(long_close, i):
                out.append(long_close)
                i += len(long_close)
                state = "normal"
            else:
                out.append(char)
                i += 1

    if state == "long_comment":
        raise ValueError("unterminated Lua long comment")
    if state == "long_string":
        raise ValueError("unterminated Lua long string")
    return "".join(out)

def extract_plugin_entries(source: str) -> list[str]:
    clean = strip_lua_comments(source)
    match = re.search(r"\bplugins\s*=\s*\{", clean)
    if not match:
        raise ValueError("could not find the active 'plugins = {' table")
    opening = clean.find("{", match.start())
    depth = 0
    quote = ""
    escaped = False
    entry_start: int | None = None
    entries: list[str] = []
    for index in range(opening, len(clean)):
        char = clean[index]
        if quote:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = ""
            continue
        if char in ("'", '"'):
            quote = char
        elif char == "{":
            if depth == 1:
                entry_start = index
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 1 and entry_start is not None:
                entries.append(clean[entry_start:index + 1])
                entry_start = None
            elif depth == 0:
                return entries
    raise ValueError("unterminated active 'plugins' table")


def _brace_depths(source: str) -> list[int]:
    """Return Lua table depth at each character, ignoring braces inside strings."""
    depths = [0] * len(source)
    depth = 0
    quote = ""
    escaped = False
    for index, char in enumerate(source):
        depths[index] = depth
        if quote:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = ""
            continue
        if char in ("'", '"'):
            quote = char
        elif char == "{":
            depth += 1
        elif char == "}":
            depth = max(0, depth - 1)
    return depths


def parse_fields(entry: str) -> dict[str, str]:
    fields: dict[str, str] = {}
    depths = _brace_depths(entry)
    for match in FIELD_RE.finditer(entry):
        if depths[match.start()] != 1:
            continue
        key, raw = match.group(1), match.group(2).strip()
        if key in fields:
            raise ValueError(f"duplicate Lua field: {key}")
        if raw.startswith(('"', "'")) and raw[-1:] == raw[:1]:
            value = raw[1:-1]
        else:
            value = raw
        fields[key] = value
    return fields


def _payload_state(payload_root: Path, relative: str) -> str:
    """Inspect a bundled payload without following symlinks."""
    absolute_root = payload_root.absolute()
    for component in reversed((absolute_root, *absolute_root.parents)):
        if component.is_symlink():
            return "symlinked"
    current = payload_root
    for part in PurePosixPath(relative).parts:
        current = current / part
        if current.is_symlink():
            return "symlinked"
    try:
        mode = current.lstat().st_mode
    except OSError:
        return "missing"
    return "regular" if stat.S_ISREG(mode) else "not-regular"


def audit_catalog(source: str, payload_root: Path) -> dict[str, Any]:
    entries: list[dict[str, str]] = []
    errors: list[str] = []
    for index, raw in enumerate(extract_plugin_entries(source), start=1):
        try:
            entries.append(parse_fields(raw))
        except ValueError as exc:
            errors.append(f"entry {index}: {exc}")
    warnings: list[str] = []
    seen_identity: set[tuple[str, ...]] = set()
    payload_users: dict[str, list[str]] = {}
    payload_spellings: dict[str, str] = {}
    remove_only_count = 0

    for index, fields in enumerate(entries, start=1):
        remove_only = fields.get("REMOVE", "").strip().lower() == "true"
        if remove_only:
            remove_only_count += 1
            required = ("name", "path", "desc", "KEY", "version")
        else:
            required = ("name", "id", "path", "section", "desc", "KEY", "version")
        missing = [key for key in required if not fields.get(key)]
        if missing:
            errors.append(f"entry {index}: missing required fields: {', '.join(missing)}")

        if fields.get("path3") and not fields.get("section3"):
            errors.append(f"entry {index}: path3 requires section3")
        if fields.get("section3") and not (fields.get("path3") or fields.get("path2")):
            errors.append(f"entry {index}: section3 requires path2 or path3")

        identity = (
            fields.get("name", ""),
            fields.get("path", ""),
            fields.get("section", ""),
            fields.get("config", ""),
            fields.get("path2", ""),
            fields.get("section2", ""),
            fields.get("path3", ""),
            fields.get("section3", ""),
        )
        if identity in seen_identity:
            errors.append(f"entry {index}: exact duplicate entry identity {identity!r}")
        seen_identity.add(identity)

        for key in ("path", "path2", "path3"):
            value = fields.get(key, "")
            if not value:
                continue
            lower_value = value.lower()
            if not lower_value.endswith(PLUGIN_SUFFIXES):
                errors.append(
                    f"entry {index}: {key} must name a supported plugin payload file: {value!r}"
                )
                continue
            normalized = value.replace("\\", "/")
            raw_parts = normalized.split("/")
            if (
                normalized.startswith("/")
                or ":" in normalized
                or any(part in {"", ".", ".."} for part in raw_parts)
                or any(
                    unicodedata.category(character) in {"Cc", "Cf", "Cs"}
                    for character in normalized
                )
                or normalized != unicodedata.normalize("NFC", normalized)
            ):
                errors.append(f"entry {index}: unsafe {key} path {value!r}")
                continue
            folded_path = normalized.casefold()
            previous_spelling = payload_spellings.get(folded_path)
            if previous_spelling is not None and previous_spelling != normalized:
                errors.append(
                    f"entry {index}: case-colliding payload path {value!r} "
                    f"conflicts with {previous_spelling!r}"
                )
                continue
            payload_spellings[folded_path] = normalized
            payload_users.setdefault(value, []).append(fields.get("name", f"entry {index}"))
            state = _payload_state(payload_root, normalized)
            if state == "symlinked":
                errors.append(f"entry {index}: {key} payload traverses a symbolic link: {value}")
            elif state == "not-regular":
                errors.append(f"entry {index}: {key} payload is not a regular file: {value}")
            elif state == "missing":
                warnings.append(
                    f"entry {index}: {key} payload is not bundled locally: {value}"
                )

    shared = {
        path: names for path, names in payload_users.items() if len(names) > 1
    }
    for path, names in sorted(shared.items()):
        warnings.append(
            f"shared payload {path}: {', '.join(names)}; review as a variant/bundle group"
        )

    return {
        "entry_count": len(entries),
        "remove_only_count": remove_only_count,
        "errors": errors,
        "warnings": warnings,
        "shared_payloads": shared,
        "bundled_payload_references": len(payload_users),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--json", action="store_true", help="print machine-readable JSON")
    args = parser.parse_args()
    catalogue = args.root / "AUTOPLUG2" / "plugins" / "plugins.lua"
    payload_root = args.root / "AUTOPLUG2" / "resources" / "plugins"
    try:
        report = audit_catalog(catalogue.read_text(encoding="utf-8"), payload_root)
    except (OSError, ValueError) as exc:
        print(f"catalogue audit failed: {exc}", file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps(report, indent=2, ensure_ascii=False))
    else:
        print(f"Active Vita catalogue entries: {report['entry_count']}")
        print(f"Remove-only entries: {report['remove_only_count']}")
        print(f"Payload references: {report['bundled_payload_references']}")
        for warning in report["warnings"]:
            print(f"WARNING: {warning}")
        for error in report["errors"]:
            print(f"ERROR: {error}")
    return 1 if report["errors"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
