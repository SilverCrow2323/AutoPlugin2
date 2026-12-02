#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="${APP_DIR:-$ROOT/AUTOPLUG2}"
OUT_DIR="${OUT_DIR:-$ROOT/build}"
OUTPUT="${OUTPUT:-$OUT_DIR/AutoPluginNX.vpk}"
PACKER="${VITA_PACK_VPK:-vita-pack-vpk}"
command -v "$PACKER" >/dev/null 2>&1 || { echo "ERROR: $PACKER not found; install VitaSDK." >&2; exit 127; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 is required to set the standalone app identity." >&2; exit 127; }
[[ -f "$APP_DIR/eboot.bin" ]] || { echo "ERROR: missing $APP_DIR/eboot.bin" >&2; exit 2; }
[[ -f "$APP_DIR/sce_sys/param.sfo" ]] || { echo "ERROR: missing $APP_DIR/sce_sys/param.sfo" >&2; exit 2; }
python3 "$ROOT/tools/patch-param-sfo.py" "$APP_DIR/sce_sys/param.sfo"
mkdir -p "$OUT_DIR"; TMP_OUT="$OUTPUT.tmp"; rm -f "$TMP_OUT"
args=(-s "$APP_DIR/sce_sys/param.sfo" -b "$APP_DIR/eboot.bin")
while IFS= read -r -d '' file; do
 rel="${file#"$APP_DIR/"}"
 [[ "$rel" == "eboot.bin" || "$rel" == "sce_sys/param.sfo" ]] && continue
 args+=(-a "$file=$rel")
done < <(find "$APP_DIR" -type f -print0 | sort -z)
"$PACKER" "${args[@]}" "$TMP_OUT"
[[ -s "$TMP_OUT" ]] || { echo "ERROR: packer produced no VPK." >&2; exit 3; }
mv "$TMP_OUT" "$OUTPUT"; echo "Built: $OUTPUT"
