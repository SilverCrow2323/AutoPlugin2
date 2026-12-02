#!/usr/bin/env python3
"""Syntax-check bundled ONElua sources with a temporary Lua 5.1 normalization."""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

_COMPOUND = re.compile(
    r"(?P<lhs>[A-Za-z_][A-Za-z0-9_]*(?:(?:\.[A-Za-z_][A-Za-z0-9_]*)|(?:\[[^\]\r\n]+\]))*)"
    r"\s*(?P<operator>[+\-*/%])=\s*(?P<rhs>[^;]+?)"
    r"(?=\s+(?:elseif|else|end)\b|\s*;|$)"
)


def normalize_source(source: str) -> str:
    """Convert ONElua operators in a parser-only copy; never rewrite source files."""
    source = source.replace("!=", "~=")
    # ONElua's legacy dialect accepts bitwise operators not present in Lua 5.1.
    source = source.replace("<<", "+").replace(">>", "-")
    source = source.replace("|", "+").replace("&", "*")

    normalized = []
    for line in source.splitlines(keepends=True):
        ending = "\n" if line.endswith("\n") else ""
        body = line[:-1] if ending else line
        if body.endswith("\r"):
            body = body[:-1]
            ending = "\r" + ending

        # Do not interpret compound-assignment-looking text inside full-line comments.
        if body.lstrip().startswith("--"):
            normalized.append(body + ending)
            continue

        def expand(match: re.Match[str]) -> str:
            lhs = match.group("lhs")
            operator = match.group("operator")
            rhs = match.group("rhs").rstrip()
            return f"{lhs} = {lhs} {operator} {rhs}"

        body = _COMPOUND.sub(expand, body)
        normalized.append(body + ending)
    return "".join(normalized)


def read_lua_source(path: Path) -> str:
    """Read UTF-8 sources and retain compatibility with legacy Windows-1252 files."""
    raw = path.read_bytes()
    try:
        return raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        try:
            source = raw.decode("cp1252")
        except UnicodeDecodeError as exc:
            raise ValueError(f"unsupported source encoding: {exc}") from exc
        print(
            f"NOTICE: {path}: legacy Windows-1252 encoding; "
            "decoded for syntax checking without changing the source file.",
            file=sys.stderr,
        )
        return source


def main() -> int:
    compiler = shutil.which("luac5.1")
    if compiler is None:
        print("ERROR: luac5.1 is required for the syntax-only check.", file=sys.stderr)
        return 127

    root = Path(__file__).resolve().parents[1]
    sources = sorted((root / "AUTOPLUG2").rglob("*.lua"))
    if not sources:
        print("ERROR: no Lua source files found under AUTOPLUG2.", file=sys.stderr)
        return 1

    with tempfile.TemporaryDirectory(prefix="autoplug-lua-check-") as directory:
        temporary = Path(directory) / "source.lua"
        for source_path in sources:
            try:
                original = read_lua_source(source_path)
            except ValueError as exc:
                print(f"ERROR: {source_path}: {exc}", file=sys.stderr)
                return 1
            temporary.write_text(normalize_source(original), encoding="utf-8", newline="\n")
            result = subprocess.run(
                [compiler, "-p", str(temporary)],
                capture_output=True,
                text=True,
                check=False,
            )
            if result.returncode != 0:
                detail = (result.stderr or result.stdout).strip()
                print(f"Lua syntax check failed: {source_path}: {detail}", file=sys.stderr)
                return result.returncode or 1

    print(f"Lua syntax check passed for {len(sources)} files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
