#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v luac5.1 >/dev/null 2>&1 || {
  echo "ERROR: luac5.1 is required for the syntax-only check." >&2
  exit 127
}

TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT
COUNT=0

while IFS= read -r -d '' FILE; do
  # ONElua accepts != while stock Lua 5.1 expects ~=. Normalize only the
  # temporary parser input; never touch the original source or VPK contents.
  sed 's/!=/~=/g' "$FILE" > "$TMP_FILE"
  if ! luac5.1 -p "$TMP_FILE"; then
    echo "Lua syntax check failed (ONElua operator normalized): $FILE" >&2
    exit 1
  fi
  COUNT=$((COUNT + 1))
done < <(find "$ROOT/AUTOPLUG2" -type f -name '*.lua' -print0 | sort -z)

if [[ "$COUNT" -eq 0 ]]; then
  echo "ERROR: no Lua source files found under AUTOPLUG2." >&2
  exit 1
fi

echo "Lua syntax check passed for $COUNT files."
