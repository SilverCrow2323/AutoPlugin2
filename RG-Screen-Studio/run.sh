#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec python3 rg_screen_studio.py "$@"
