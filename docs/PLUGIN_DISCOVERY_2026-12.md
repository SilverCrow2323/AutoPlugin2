# PS Vita Plugin Discovery — December 2026

## Scope and sources

This discovery pass compares the AutoPlugin2 catalogue with two maintained public indexes:

- [VitaHomebrewDB — entries added after 2026-07-31](https://drdecki.github.io/VitaHomebrewDB/ADDED.html), which currently lists 59 plugin entries in its Plugins section.
- [Brewology — Vita plugin store](https://store.brewology.com/vita/plugins/), which currently lists 213 plugin packages and exposes recent release dates and package files.
- Individual developer repositories and release notes are used to verify file names, taiHEN sections, firmware support, configuration files and known limitations.

A name match is not treated as proof that the bundled binary is current. Existing bundled payloads are compared separately with the newest upstream release.

## Changes integrated in this pass

### Turbo Storage

The previously disabled catalogue entry is now enabled using the two payloads already shipped in AutoPlugin2:

- `storageturbo_kernel.skprx` → `KERNEL`
- `storageturbo.suprx` → `main` and the existing shared Settings entry under `NPXS10015`
- Bundled version: **v0.3.0**
- New upstream release: **v0.4.0**

The newer upstream package contains four modules: kernel, main, Quick Menu and Settings. The current AutoPlugin2 resource bundle only contains the older kernel and main modules. The app therefore labels v0.4.0 as an upstream update instead of pretending that the bundled payload is current. The v0.4.0 modules must be packaged and their section mapping reviewed before replacing the bundled payload.

### Wi-Fi Turbo

The current bundled entry remains **v0.7.0**. Upstream is **v0.7.2**. The detail screen and list now display an update notice. The newer package includes a separate Quick Menu module and a fix for unnecessary battery drain while Wi-Fi is off; those newer files are not in the current AutoPlugin2 resource bundle.

### Existing recent entries confirmed

The catalogue already has entries for LiveArea NoLimits v2.1.0, VitaBtFix v1.1, VitaQmBluetooth, Vitacompanion, VitaBright, NoPspEmuDrm, QuickMenuReborn, VitaGrafix, VitaStick, VitaPad, VitaKeyboard, BetterTrackPlug, reScreeny and several other recently updated projects. Their presence does not automatically mean their bundled files are the newest upstream builds; they remain part of the row-by-row version audit.

## New or changed candidates requiring full integration

The following names are not currently represented by an exact active catalogue row, or need a specific variant/alias review. They are **not** marked installable until the actual release files, hashes, destinations and dependencies have been verified and packaged.

| Plugin / project | Latest indexed version | Initial classification | Integration notes |
|---|---:|---|---|
| AnalogsEnhancerKai | 1.2.0 | Input & Accessibility | Modified AnalogsEnhancer variant; must be checked against the existing AnalogsEnhancer entry to prevent duplicate installation. |
| Bluetooth Turbo | 0.2.0 | Bluetooth & Controllers / Audio | Multi-module package: kernel, main, Settings and optional AAC/aptX/LDAC add-ons. aptX HD and LDAC Adaptive are experimental. Must model optional modules and ordering explicitly. |
| CPU Tweaks | 2.0.1 | Performance & CPU | Kernel plugin plus `cpu_tweaks.ini` in `ur0:tai/`; config is essential to safe operation. Firmware 3.60–3.74; first test on an untested device should use `enable = once`. |
| DD TouchOnVita | 0.59 | Input & Accessibility | Verify exact module path, supported firmware and whether it is a plugin or an app-assisted package. |
| DS34Motion | 1.3.1 | Bluetooth & Controllers | Check relationship with DS34Vita and avoid duplicate controller/motion hooks. |
| fpsvita | 0.4.1 | Performance & Monitoring | Verify plugin type, load section and overlap with frame counters/overlays. |
| Framecapper | 1.1 | Performance & CPU | Force-30-FPS plugin; check game-specific scope and interaction with existing frame/clock tools. |
| iduSpoof | 1.0 | System & Compatibility | Verify supported firmware and whether this should be Legacy/advanced-only. |
| JamaisVu | 2.0.0-rc5 | LiveArea & Shell | Release candidate; requires an Experimental label and firmware-safety review. |
| LiveArea Search | 1.0.4 | LiveArea & Shell | Verify exact section and interaction with LiveArea NoLimits. |
| novsync | 1.0 | Graphics & Display | Per-title VSync control; title-specific configuration and compatibility need verification. |
| PadUnlock | 1.0.1 | Input & Accessibility | Verify module path, supported controllers and conflicts with other input hooks. |
| Pocketstation Unlocker | 1.1 | PSP & Adrenaline | Confirm whether it is a taiHEN plugin or an app/PS1 helper before categorizing. |
| Project Diva F2nd 60FPS | 1.0.0 | Cheats & Game Mods | Game-specific patch; title ID and compatibility must be explicit. |
| qaSpoofer | 0.1 | System & Compatibility | Advanced system plugin; inspect source and firmware requirements before exposing in the standard list. |
| Ratchet & Clank Audio Fixes | 1.1.0 | Cheats & Game Mods | Game-specific patch; title ID and patch ordering required. |
| Ratchet & Clank: Size Matters Remastered Controls | 1.0.0 | Cheats & Game Mods | Game-specific control patch; check whether it is a plugin or patch data package. |
| Red Msg Delete | 1.1 | LiveArea & Shell | Verify target module and compatibility with other shell patches. |
| Screenshot NoShard | 1.2.0 | Screenshots & Monitoring | User plugin; Brewology documents the target section as `NPXS10036`, not `main`. |
| Start Screen Music | 1.1.4 | LiveArea & Shell / Audio | Verify user-plugin section, configuration and audio conflicts. |
| UAC PSTV | 1.4 | Audio | PSTV-only kernel plugin; hardware restriction must be enforced. |
| UnityOC | 2.0 | Performance & CPU | Verify relation to UnityTweaks and game-specific patch behavior. |
| unmount | 1.0 | Storage & Filesystem | Verify exact function and whether it duplicates existing mount/storage tools. |
| USB Audio MIDI | 0.2 | USB & Streaming | Explicitly experimental; USB class-device behavior and conflicts with USB video/audio streaming must be documented. |
| UserAgentSpoofer | 1.0 | Network & Wi-Fi | Verify scope, settings and compatibility with network plugins. |
| Vita JP Overlay | 0.7 | Tools & Utilities / Overlay | OCR/dictionary overlay; inspect whether its companion app/data files are mandatory. |
| Vita MP4 Recorder | 0.5 | Screenshots & Monitoring | Verify capture module, audio support, storage path and conflicts with vitastream/UDCD. |
| VitaBrightEX | 1.3 | Graphics & Display | Enhanced fork of VitaBright. Treat as a mutually exclusive replacement, not a second independent brightness plugin. |
| vitastream | 2.3 | USB & Streaming | Kernel plugin with normal and diagnostic builds. The diagnostic module is installed instead of the normal module, not alongside it. |
| Vitc | 0.0.1 | Tools & Utilities | Verify what the package actually installs before categorizing. |
| vshPatch | 1.0 | LiveArea & Shell | Verify supported firmware, shell patch sites and compatibility. |

## Additional recent Brewology candidates

The current Brewology first page also surfaces these newer packages for a separate source/package review:

- UnityTweaks 1.0 — Unity runner performance/memory patches.
- coldboot 1.0.0.
- RePad 1.0 — DualShock 4, DualSense and Switch Pro controller support; the developer warns against running it with VitaControl or ds4vita.
- ComboPeel 1.1.
- Accessory Mount Plugin 0.1.6.
- LiveArea No Confirmation 1.1.0.
- DMR 1.00.
- VitaCam 0.1.0.
- VitaDock++ 1.5.2 — its optional Vita-side power-save fix depends on the vitastream docking setup and must load after the relevant vitastream module.
- Quick Menu Minus 1.0.0.
- VITA4 1.0.0 and VITA5 1.0.0.

These entries need individual source review. The presence of a package on a store page is not enough to assume it is safe for every Vita model or firmware.

## Newly verified update and USB-streaming plugin sources

### HomeBrewUpdate 1.6 — BMK-Studio

- User plugin module: `HomebrewUpdate.suprx`.
- Destination: `ur0:tai/HomebrewUpdate.suprx`, under `*main`.
- Global setting: `ux0:data/HomebrewUpdater/setting.ini`.
- Compatible applications must ship `sce_sys/homebrew_update.ini`; it does not add update support to arbitrary VPKs by itself.
- Release asset SHA-256: `dd28b10904799be27c7cbe834d0f538a33a8d99440b9dfe82710e382424845c1`.
- Release: https://github.com/BMK-Studio/HomeBrewUpdate/releases/tag/1.6
- Discovery only: the published module is not yet imported into the AutoPlugin2 payload tree or tested on hardware.

### VitaHomebrewUpdate 1.0.1 — zm2283145

- Separate project from BMK-Studio HomeBrewUpdate.
- Module: `vita-homebrew-update.suprx`; install destination `ur0:tai/`.
- Publisher notes allow `*main`, `*ALL` or a title-ID section according to the target application's instructions.
- Source listing: https://store.brewology.com/vita/vitahomebrewupdate/
- Discovery only: exact package hash and compatibility details still need verification.

### VitaUSBStream 1.4 — BMK-Studio

- The current upstream GitHub release found is tag `1.4`, not the older PSX-Place listing label `1.10`.
- It is an all-in-one VPK that manages its own kernel plugin, not a standalone taiHEN module download.
- VPK: `VUSC00001-01.40-VitaUSBStream.vpk`, title ID `VUSC00001`.
- SHA-256: `a4c95719e98e5cd9bb5cef8190c30d5c5c077dc2d7ee4567cc74c0ddd67c99c0`.
- Uses USB UVC video + UAC audio; includes camera and microphone modes and an OBS workflow.
- Upstream README explicitly labels the project beta. Remove old UDCD-UVC audio bridge config lines before installing. Its passive startup reduces USB conflicts but does not prove universal compatibility.
- Source: https://github.com/BMK-Studio/VitaUSBStream
- Release: https://github.com/BMK-Studio/VitaUSBStream/releases/tag/1.4
- Discovery only: package not yet imported or install/uninstall tested in AutoPlugin2.

## Do not confuse plugins with installer apps

The discovery process also found apps whose purpose is to install or manage plugins, including Tweaks/Plugins Installer, COCKPIT and VitaForge. They belong in a separate companion-app / tools catalogue, not as ordinary taiHEN plugin rows. A companion app may still be listed from a plugin's detail screen when the plugin genuinely requires or optionally uses it.

## Integration rules

1. No catalogue row becomes installable until every required module is packaged or has a verified download path.
2. Multi-module plugins must list each file, taiHEN section and load order. The current installer supports three module paths; larger bundles require a deliberate installer extension before being exposed.
3. Diagnostic builds replace normal builds unless the developer explicitly documents otherwise.
4. Experimental subfeatures are labelled separately from the stability status of the base plugin.
5. Mutually exclusive forks and aliases must share a conflict family so the preflight blocks duplicate installation.
6. Game-specific plugins require title IDs and must not be presented as global plugins.
7. Settings files must show their exact destination and whether the file is required.
8. Firmware and hardware restrictions must be enforced before installation, not merely mentioned in a README.

## Verification boundary

The current milestone enables Turbo Storage v0.3.0 from already packaged files and adds visible notices for newer upstream releases. It does **not** yet bundle Turbo Storage v0.4.0, Wi-Fi Turbo v0.7.2, vitastream v2.3, CPU Tweaks, Bluetooth Turbo, RePad or the other candidates above. No claim is made that these candidates have been installed or tested on a physical Vita.

## Packaged asset integrity checks

The following existing resource files were fetched from the feature branch and their CRC32 values were recomputed from the stored bytes. Every value matches the catalogue metadata:

| Resource | Computed CRC32 | Result |
|---|---:|---|
| `storageturbo_kernel.skprx` | `0x669b6f9d` | PASS |
| `storageturbo.suprx` | `0x31b23a9b` | PASS |
| `wifiturbo_kernel.skprx` | `0xebdbe1b1` | PASS |
| `wifiturbo.suprx` | `0xffdab0b4` | PASS |
| `wifiturbo_settings.suprx` | `0xe131f018` | PASS |
| `livearea_nolimits.suprx` | `0xf197781d` | PASS |
| `vitabtfix.skprx` | `0xab34f2aa` | PASS |

This validates the identity of those repository assets against the catalogue's stored CRC values. It does not validate runtime behavior or replace installation tests on a Vita.
