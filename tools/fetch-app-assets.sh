#!/usr/bin/env bash
# Fetch upstream PS Vita packages only after verifying their published SHA-256.
# This script does not install plugins or VPKs and never writes to a Vita.
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${ROOT_DIR}/build/app-assets"
ACTION="${1:---list}"

usage() {
    cat <<'EOF'
Usage:
  tools/fetch-app-assets.sh --list
  tools/fetch-app-assets.sh --all
  tools/fetch-app-assets.sh <asset-id>

Verified assets:
  vitaforge-0.1.16
  vitatweakbox-3.1
  vitausbstream-1.4
  homebrewupdate-1.6

Downloads are saved to build/app-assets/. No installation is performed.
EOF
}

asset_url() {
    case "$1" in
        vitaforge-0.1.16) printf '%s' 'https://github.com/josephinoo/vitaForge/releases/download/v0.1.16/vitaforge.vpk' ;;
        vitatweakbox-3.1) printf '%s' 'https://github.com/BMK-Studio/VitaTweakBox/releases/download/3.1/VTBX00001-03.10-VitaTweakBox.vpk' ;;
        vitausbstream-1.4) printf '%s' 'https://github.com/BMK-Studio/VitaUSBStream/releases/download/1.4/VUSC00001-01.40-VitaUSBStream.vpk' ;;
        homebrewupdate-1.6) printf '%s' 'https://github.com/BMK-Studio/HomeBrewUpdate/releases/download/1.6/HomebrewUpdate.suprx' ;;
        *) return 1 ;;
    esac
}

asset_sha256() {
    case "$1" in
        vitaforge-0.1.16) printf '%s' 'd93a051634fb23d54e01ac30f19ab49a49c0b48aeff38d96992aa3cd5ae7ce7a' ;;
        vitatweakbox-3.1) printf '%s' 'd8a0a9aa1368b59bf69adcb3759553c421f83f5b164de066f07c3156f6b978e4' ;;
        vitausbstream-1.4) printf '%s' 'a4c95719e98e5cd9bb5cef8190c30d5c5c077dc2d7ee4567cc74c0ddd67c99c0' ;;
        homebrewupdate-1.6) printf '%s' 'dd28b10904799be27c7cbe834d0f538a33a8d99440b9dfe82710e382424845c1' ;;
        *) return 1 ;;
    esac
}

asset_filename() {
    case "$1" in
        vitaforge-0.1.16) printf '%s' 'vitaforge.vpk' ;;
        vitatweakbox-3.1) printf '%s' 'VTBX00001-03.10-VitaTweakBox.vpk' ;;
        vitausbstream-1.4) printf '%s' 'VUSC00001-01.40-VitaUSBStream.vpk' ;;
        homebrewupdate-1.6) printf '%s' 'HomebrewUpdate.suprx' ;;
        *) return 1 ;;
    esac
}

fetch_one() {
    local id="$1" url expected filename target temporary actual
    url="$(asset_url "$id")" || { printf 'Unknown asset: %s\n' "$id" >&2; return 2; }
    expected="$(asset_sha256 "$id")"
    filename="$(asset_filename "$id")"
    target="${OUT_DIR}/${filename}"
    temporary="${target}.part"

    mkdir -p -- "$OUT_DIR"
    if [[ -f "$target" ]]; then
        actual="$(sha256sum "$target" | awk '{print $1}')"
        if [[ "$actual" == "$expected" ]]; then
            printf 'OK (already verified): %s\n' "$target"
            return 0
        fi
        printf 'Existing file has wrong SHA-256; refusing to overwrite: %s\n' "$target" >&2
        return 1
    fi

    rm -f -- "$temporary"
    printf 'Downloading %s...\n' "$id"
    if ! curl --fail --location --show-error --retry 3 --output "$temporary" "$url"; then
        rm -f -- "$temporary"
        printf 'Download failed for %s\n' "$id" >&2
        return 1
    fi
    actual="$(sha256sum "$temporary" | awk '{print $1}')"
    if [[ "$actual" != "$expected" ]]; then
        rm -f -- "$temporary"
        printf 'SHA-256 mismatch for %s\nExpected: %s\nActual:   %s\n' "$id" "$expected" "$actual" >&2
        return 1
    fi
    mv -- "$temporary" "$target"
    printf 'VERIFIED: %s  sha256:%s\n' "$target" "$actual"
}

case "$ACTION" in
    --list)
        printf '%s\n' vitaforge-0.1.16 vitatweakbox-3.1 vitausbstream-1.4 homebrewupdate-1.6
        ;;
    --all)
        fetch_one vitaforge-0.1.16
        fetch_one vitatweakbox-3.1
        fetch_one vitausbstream-1.4
        fetch_one homebrewupdate-1.6
        ;;
    -h|--help)
        usage
        ;;
    *)
        fetch_one "$ACTION"
        ;;
esac
