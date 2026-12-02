#!/usr/bin/env python3
"""Validate the evidence-backed, non-installable Vita discovery registry."""

from __future__ import annotations

import json
import os
import stat
from pathlib import Path
import unicodedata
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "docs" / "plugin-discovery.json"
ALLOWED_STATUSES = {"upstream-newer-not-synced", "discovery-only", "experimental-unverified", "legacy-replaced", "source-only", "unverified"}
MAX_REGISTRY_BYTES = 1024 * 1024
MAX_REGISTRY_ENTRIES = 256
ALLOWED_KINDS = {"taihen_plugin", "standalone_vpk", "installer_vpk_plugin", "legacy_vpk_manager", "community_source", "unresolved_candidate"}

def _valid_https_source_url(value: object) -> bool:
    if (
        not isinstance(value, str)
        or not value.startswith("https://")
        or any(character.isspace() or unicodedata.category(character) in {"Cc", "Cf", "Cs"} for character in value)
    ):
        return False
    try:
        parsed = urlsplit(value)
        parsed.port  # Force malformed and out-of-range port validation.
    except ValueError:
        return False
    return (
        parsed.scheme == "https"
        and bool(parsed.hostname)
        and parsed.username is None
        and parsed.password is None
    )



def _unique_json_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate JSON object key: %s" % key)
        result[key] = value
    return result


def load_registry_document(path: Path = REGISTRY, max_bytes: int = MAX_REGISTRY_BYTES) -> dict:
    try:
        metadata = path.lstat()
    except OSError as exc:
        raise ValueError("registry cannot be inspected: %s" % exc) from exc
    if not stat.S_ISREG(metadata.st_mode):
        raise ValueError("registry must be a regular non-symlink file")
    if metadata.st_size > max_bytes:
        raise ValueError("registry exceeds %d-byte limit" % max_bytes)
    try:
        descriptor = os.open(path, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
        with os.fdopen(descriptor, "rb") as stream:
            payload = stream.read(max_bytes + 1)
    except OSError as exc:
        raise ValueError("registry cannot be read: %s" % exc) from exc
    if len(payload) > max_bytes:
        raise ValueError("registry exceeds %d-byte limit" % max_bytes)
    try:
        document = json.loads(payload.decode("utf-8"), object_pairs_hook=_unique_json_object)
    except (UnicodeError, ValueError) as exc:
        raise ValueError("registry JSON is invalid: %s" % exc) from exc
    if not isinstance(document, dict):
        raise ValueError("registry root must be an object")
    return document


def validate_registry(document: dict) -> list[str]:
    if not isinstance(document, dict):
        return ["registry root must be an object"]
    errors: list[str] = []
    if type(document.get("schema_version")) is not int or document.get("schema_version") != 1:
        errors.append("schema_version must be 1")
    if document.get("registry_kind") != "discovery-only":
        errors.append("registry_kind must remain discovery-only")
    entries = document.get("entries")
    if not isinstance(entries, list) or not entries:
        return errors + ["entries must be a non-empty list"]
    if len(entries) > MAX_REGISTRY_ENTRIES:
        errors.append(f"entries exceeds {MAX_REGISTRY_ENTRIES} item limit")
    seen: set[str] = set()
    for index, entry in enumerate(entries, start=1):
        prefix = f"entry {index}"
        if not isinstance(entry, dict):
            errors.append(f"{prefix}: must be an object")
            continue
        identifier = entry.get("id")
        if not isinstance(identifier, str) or not identifier.strip():
            errors.append(f"{prefix}: id is required")
        elif identifier in seen:
            errors.append(f"{prefix}: duplicate id {identifier!r}")
        else:
            seen.add(identifier)
        if entry.get("kind") not in ALLOWED_KINDS:
            errors.append(f"{prefix}: unsupported kind")
        if entry.get("status") not in ALLOWED_STATUSES:
            errors.append(f"{prefix}: unsupported status")
        if entry.get("installable_by_autoplugin2") is not False:
            errors.append(f"{prefix}: discovery entries must not be installable")
        source = entry.get("source")
        if entry.get("status") == "unverified":
            if not entry.get("reason"):
                errors.append(f"{prefix}: unverified entry needs an explicit reason")
        elif not isinstance(source, dict) or not source.get("url"):
            errors.append(f"{prefix}: source URL is required")
        elif not _valid_https_source_url(source.get("url")):
            errors.append(f"{prefix}: source URL must be a well-formed HTTPS URL without credentials")
        if entry.get("kind") == "taihen_plugin":
            required_files = entry.get("required_files")
            sections = entry.get("config_sections")
            if not isinstance(required_files, list) or not required_files:
                errors.append(f"{prefix}: taiHEN plugin needs required_files")
            if not isinstance(sections, list) or not sections:
                errors.append(f"{prefix}: taiHEN plugin needs config_sections")
            else:
                configured = {item.get("file") for item in sections if isinstance(item, dict)}
                missing = set(required_files or []) - configured
                if missing:
                    errors.append(f"{prefix}: required taiHEN files lack config sections: {sorted(missing)}")
            if not isinstance(entry.get("vpk_companion"), str):
                errors.append(f"{prefix}: vpk_companion must explicitly say none or describe the companion")
        if entry.get("status") == "experimental-unverified" and not entry.get("promotion_blockers"):
            errors.append(f"{prefix}: experimental entry needs promotion_blockers")
        if entry.get("kind") in {"standalone_vpk", "installer_vpk_plugin"}:
            if not entry.get("vpk") and not entry.get("download_page"):
                errors.append(f"{prefix}: VPK utility needs a VPK asset or explicit download page")
        if entry.get("kind") == "community_source" and (entry.get("required_files") or entry.get("vpk")):
            errors.append(f"{prefix}: community source must not masquerade as a package")
    return errors


def main() -> int:
    try:
        document = load_registry_document(REGISTRY)
    except (OSError, ValueError) as exc:
        print(f"discovery registry could not be read: {exc}")
        return 2
    errors = validate_registry(document)
    print(f"Discovery entries: {len(document.get('entries', []))}")
    print("Registry mode: discovery-only (no entry is installable)")
    for error in errors:
        print(f"ERROR: {error}")
    if errors:
        return 1
    print("Discovery registry validation passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
