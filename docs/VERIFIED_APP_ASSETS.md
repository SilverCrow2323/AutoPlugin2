# Verified upstream package acquisition

This manifest is the source of truth for `tools/fetch-app-assets.sh`.
All hashes below are published by the upstream GitHub release API. The fetch
script independently verifies the downloaded bytes before accepting a file.

| ID | Version | Artifact | Kind | SHA-256 | Upstream |
|---|---:|---|---|---|---|
| `vitaforge-0.1.16` | 0.1.16 | `vitaforge.vpk` | VPK | `d93a051634fb23d54e01ac30f19ab49a49c0b48aeff38d96992aa3cd5ae7ce7a` | [Release](https://github.com/josephinoo/vitaForge/releases/tag/v0.1.16) |
| `vitatweakbox-3.1` | 3.1 | `VTBX00001-03.10-VitaTweakBox.vpk` | VPK | `d8a0a9aa1368b59bf69adcb3759553c421f83f5b164de066f07c3156f6b978e4` | [Release](https://github.com/BMK-Studio/VitaTweakBox/releases/tag/3.1) |
| `vitausbstream-1.4` | 1.4 | `VUSC00001-01.40-VitaUSBStream.vpk` | VPK | `a4c95719e98e5cd9bb5cef8190c30d5c5c077dc2d7ee4567cc74c0ddd67c99c0` | [Release](https://github.com/BMK-Studio/VitaUSBStream/releases/tag/1.4) |
| `homebrewupdate-1.6` | 1.6 | `HomebrewUpdate.suprx` | taiHEN user module | `dd28b10904799be27c7cbe834d0f538a33a8d99440b9dfe82710e382424845c1` | [Release](https://github.com/BMK-Studio/HomeBrewUpdate/releases/tag/1.6) |

## Acquisition

Run from the repository root:

```sh
tools/fetch-app-assets.sh --list
tools/fetch-app-assets.sh --all
# Or fetch one item:
tools/fetch-app-assets.sh vitaforge-0.1.16
```

Files are written to `build/app-assets/`, which is generated output and must
not be committed as part of the source tree. Requirements: Bash, curl,
sha256sum and awk.

## Safety boundary

- This fetcher downloads only the four allowlisted upstream artifacts.
- A mismatch or an already-present file with a different hash is a hard error.
- It does not install, unpack, patch, or write to a PS Vita.
- A published upstream digest establishes byte integrity against that release
  metadata; it does not establish safety, compatibility, license permission,
  or successful runtime behavior.
- VitaForge's plugin manager and VitaUSBStream are marked beta upstream.
- Before any future installer integration, inspect each VPK's `param.sfo`,
  archive paths, embedded modules, permissions, dependencies and uninstall
  behavior. Keep the VPKs out of the AutoPlugin2 release until that audit passes.
