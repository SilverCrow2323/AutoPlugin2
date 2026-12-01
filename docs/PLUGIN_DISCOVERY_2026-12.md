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


## Brewology full-index pass — 2026-12-01

The current Brewology Vita Plugins index exposes **213 packages across nine pages**. All nine listing pages were reviewed in this pass. The index is a discovery source, not a clean list of 213 unique, current, taiHEN-installable modules: it includes VPK installers, zipped multi-file distributions, per-title patches, old releases, forks and package variants. Each candidate therefore needs a type and payload audit before being exposed as an install action.

### Newly surfaced entries to integrate or explicitly classify

| Entry | Brewology version | Package type / first classification | Integration decision |
|---|---:|---|---|
| UnityTweaks | 1.0 | SUPRX | Discovery; inspect module and title scope |
| vita-memio | 1.6.0 | ZIP + tester VPK; three plugin modules | High priority; multi-module storage plugin |
| CPU Tweaks | 2.0.1 | SKPRX | High priority; config file required |
| Project Diva F2nd 60FPS | 1.0.0 | SUPRX | Per-title patch; title ID required |
| Bluetooth Turbo | 0.2.0 | SUPRX + SKPRX | High priority; optional codec modules and conflicts |
| coldboot | 1.0.0 | SKPRX | Discovery; boot-sensitive |
| PadUnlock | 1.0.1 | SKPRX | Discovery; controller compatibility |
| Start Screen Music | 1.1.4 | SUPRX | Discovery; LiveArea audio |
| ComboPeel | 1.1 | VPK + SKPRX | VPK-assisted plugin package; inspect installer workflow |
| Accessory Mount Plugin | 0.1.6 | VPK | Installer VPK for PSVSD accessory-port storage |
| LiveArea No Confirmation | 1.1.0 | SUPRX | Discovery; LiveArea |
| NoLockScreen | 1.0.0 | SUPRX | New standalone release; replaces old firmware-specific variants |
| DMR | 1.00 | SKPRX | Discovery; homebrew memory budget extension |
| VitaCam | 0.1.0 | SKPRX + SUPRX | Discovery; camera hook and app component |
| vitastream | 2.3 | SKPRX | Two alternative builds; diagnostic replaces normal |
| VitaDock++ | 1.5.2 | SKPRX | Dock integration; dependency/order review |
| RePad | 1.0 | SKPRX | Controller stack; conflict with VitaControl/ds4vita |
| Quick Menu Minus | 1.0.0 | SUPRX | Discovery; Quick Menu patch |
| VITA4 | 1.0.0 | SKPRX | Discovery; inspect target and behavior |
| Screenshot NoShard | 1.2.0 | SUPRX | Verified target section `*NPXS10036` |
| VITA5 | 1.0.0 | SKPRX | Discovery; inspect target and behavior |
| PasteUnlockFix | 1.0 | SUPRX | Newer paste/clipboard fix variant; compare with PasteUnlock |
| reVita Extended | 1.1 | SKPRX + SUPRX | Compare against reVita; avoid duplicate hooks |
| Adrenaline Disc Swap | 0.2.0 | PRX | PSP/Adrenaline scope |
| UMD Driver Probe | 0.1.0 | PRX | PSP/Adrenaline diagnostic |
| PluginRPC | pre-release | SUPRX | Experimental developer interface |
| ps-vita-mqtt | 0.1.3 | SUPRX | Network/automation; inspect broker config |
| pngshot-ssu | 1.0.0 | SUPRX | Screenshot fork; compare with pngshot |
| Vita MP4 Recorder | 0.5 | SKPRX + SUPRX | Capture stack; conflict/overlap with vitastream |
| novsync | 1.0 | SUPRX | Per-title VSync control |
| CheatDevice Remastered | 1.0h3 | VPK | VPK-installed cheat tool; not a bare taiHEN row |
| VitaScrob | Public | SUPRX | Discovery; metadata/scrobbling |
| ViXEn | 2.0 | SKPRX | Compatibility/controller framework; compare fork |
| Vita2TV USB Fix | 0.1.0 | SKPRX | PSTV/USB hardware-specific |
| ViXEn (abduct) | pre-release | SKPRX | Experimental fork; do not merge with stable ViXEn |
| ds4vita Japanese Layout Edition | 1.0 | SKPRX | Variant of ds4vita; mutually exclusive |
| uac-pstv | 1.4 | SKPRX | PSTV-only audio |
| VitaBtFix | 1.1 | SKPRX | Already present; audit bundled version |
| psvita-usb-audio-midi | 0.2 | SKPRX | Experimental USB audio/MIDI |
| reVita Extended | 1.1 | SKPRX + SUPRX | Variant, not a separate independent install |
| Adrenaline Disc Swap | 0.2.0 | PRX | PSP plugin |
| UMD Driver Probe | 0.1.0 | PRX | PSP diagnostic plugin |
| https_checks_disable | 1.02 | SUPRX | Legacy/advanced network check override |
| AnalogsEnhancer MOD | — | SKPRX | Fork/variant; compare with AnalogsEnhancer |
| USBDisable | 3.03 | SUPRX | System USB control |
| NoTrpDrm | 1.1 | SUPRX | Trophy-related plugin; verify exact function before aliasing |
| Vitc | 0.0.1 | SKPRX | Discovery; inspect source |
| Tvikey | 1.0 | SKPRX | Discovery; inspect source |
| ViBeS | 1.0 | SUPRX | Discovery; inspect source |
| ds3ext | 1.0 | SKPRX | DualShock 3 extension |
| MAFU-I | 2.0-Alpha.1 | SKPRX | Experimental |
| VitaBilinear | 1.0 | SUPRX | Graphics filtering |
| MK9HookVita | 0.1 | SUPRX | Game-specific hook |
| VITABatteryPlus | 1.8 | SUPRX | Battery overlay; compare with existing battery plugins |
| Walk | 1.0 | SUPRX | Discovery; inspect scope |
| Vita Recorder | 0.1.1 | SUPRX | Capture plugin |
| Mac address spoofer | 1.0 | SKPRX | Alias/variant review against vita-macspoofer |
| DS4Ambi | 1.0 | SKPRX + SUPRX | Controller/ambient lighting |
| hbRedirect | 1.0 | SUPRX | Homebrew redirect |
| Moonshine | 1.0 | VPK | VPK-managed utility; not assumed taiHEN module |
| MiniVitaTV | 0.5 | SKPRX | PSTV / Vita TV feature |
| Virtual mass storage | 1.40 | SKPRX | USB mass-storage feature |
| TrophyShot | 1.1.1.1 | SUPRX | Trophy screenshot hook |
| Vita-SysDualTouch | 0.1 | SKPRX | System dual-touch |
| BootMenu | 0.2 | SKPRX | Boot-sensitive |
| GE Patch | 0.2 | PRX | PSP/Adrenaline scope |
| Trigger Remap | 1.0 | VPK + SUPRX | VPK-assisted remapping |
| Vita-BootSound | 1.0 | SUPRX | Boot audio |
| RemasteredControls | — | PRX | Game-specific / PSP-style controls |
| LowMemMode | 1.2 | SUPRX | System memory behavior |
| ftpeverywhere | 1.0 | SUPRX | FTP server; conflicts with FTP for Vita on port 1337 |
| VitaPresence | 1.0.0 | SKPRX | System presence |
| SharedFb-PSV | 1.0 | SUPRX | Framebuffer sharing |
| QuickVolume | 1.2.1 | SUPRX | Quick Menu volume control |
| Quick Power | 1.1.0 | SUPRX | Quick Menu power |
| QAscreenshot | 1.1 | SUPRX | Screenshot variant |
| MusicNonStop | 1.0 | SUPRX | Audio playback behavior |
| DolcePolce | 1.0 | SUPRX | PSTV-specific feature |
| DerInClocKS | 1.0 | SKPRX | Clock/CPU utility |
| psvgamesd | 2.0 | SKPRX | Storage driver; inspect against current storage stacks |
| reSkype | 1.0 | SUPRX | Legacy application-specific plugin |
| VitaCheat | Z06 | VPK | VPK installer and plugin payload; existing variant audit |
| NoPsmWhitelist | 1.0 | SKPRX | PSM compatibility |
| LOLIcon | 1.0.1.1 | SKPRX | Legacy overclock manager; prefer maintained alternatives |
| ShipLog | 2.0 | VPK + SKPRX | VPK-assisted plugin |
| Framecounter | 1.2 | SUPRX | Frame-rate overlay |
| DynClockVita | 1.0 | SUPRX | Dynamic clock |
| VitaStorage | 0.1 | SKPRX | Storage-related; verify overlap |
| Download Enabler | 5.0 | SUPRX | Download restriction override |
| noPsLock | 1.0 | SUPRX | Lock/PSN-related patch; verify against NoLockScreen |
| SoundPlayDisable | 1.0 | SUPRX | Audio behavior |
| HENkaku Settings Mod | 1.0 | SUPRX | Settings modification |
| Vita-FPS | 1.0 | SUPRX | FPS overlay |
| Uclockvita | 1.0 | SUPRX | Legacy clock plugin |
| ReNpDrm | 5-beta | SKPRX | Legacy DRM compatibility; avoid alongside newer DRM stacks |
| VITA2PC | 0.2 | SUPRX | Remote streaming |
| PSV-VSH-Menu Mod | 1.420-2 | SUPRX | Fork/variant; compare with PSV-VSH Menu |
| SavedataPlus | 0.8 | SKPRX | Save-data plugin |
| AdrBubbleBooter | 0.5 | SUPRX | Adrenaline bubble boot |
| DSMotion | 1.2 | SKPRX + SUPRX | DS3 motion |
| unmount | 1.0 | SKPRX | Storage mount control |
| LastSeconds Fork | 1.1 | SUPRX | Fork; compare with LastSeconds |
| TouchRemap | 1.1 | SUPRX | Touch input remap |
| VITABattery | 1.4 | SUPRX | Legacy battery overlay |
| Screenie | 1.1 | SUPRX | Screenshot plugin |
| Freescreenshots | 1.0 | SUPRX | Screenshot restrictions |
| ArkRightAnalog | 1.0 | SUPRX | ARK/PSP right analog |
| WDNR | 1.0 | SUPRX | Network/DRM utility; inspect before inclusion |
| Watermark Disabler | 1.0 | SUPRX | Screenshot watermark patch |
| VitaFlux | 1.0 | SUPRX | Display/brightness |
| History Wipe | 1.0 | SKPRX | System history utility |
| hidmouse | 0.1 | SKPRX + VPK | HID mouse support and companion app |
| c0ck bl0cker | 1.1 | SUPRX | Advertisement/content blocker |
| ButtonSwap | 0.02 | SUPRX | Button remapping |
| Better Amphetamin | 3.5-beta2 | SUPRX | Legacy overclock fork |
| Amphetamin | 1.0 | SUPRX | Legacy overclock plugin |

The table is a discovery ledger, not an instruction to install every item. Existing entries, duplicates, forks and obsolete builds must be reconciled against the active AutoPlugin2 rows before code integration. Entries that are unsafe, redundant, unmaintained or not actually taiHEN modules remain excluded or Legacy.

### Explicitly requested VPK/installer cases

#### vita-memio 1.6.0

- Brewology classifies it under Plugins but its distribution is ZIP + tester VPK.
- The actual plugin is three files: `vitamemio_kernel.skprx`, `vitamemio_hud.skprx`, `vitamemio.suprx`.
- Destinations: all three in `ur0:tai/`; kernel module under `*KERNEL`, user module under `*NPXS10015`, HUD loads automatically.
- The optional `vitamemio_tester.vpk` is a benchmark/diagnostic app, not the plugin itself.
- Conflicts with Turbo Storage; do not install both.
- Requires updating all three modules together; backup storage first. Upstream tested only one PCH-1000 on 3.65.
- The current AutoPlugin2 installer only supports two explicit plugin paths per row. A third-module installation path and config behavior must be implemented and tested before enabling this entry.
- Brewology source: https://store.brewology.com/vita/vita-memio/

#### Caffeine for Vita 1.0.1

- The VPK is an installer app (`CaffeineForVita.vpk`, title ID `CFNE00001`); the installed payload is `caffeine.suprx` plus `caffeine.png`.
- It adds a sleep-prevention toggle to QuickMenuReborn.
- Standalone mode requires QuickMenuReborn 2.5 loaded under `*main`; payload destination is `ur0:QuickMenuReborn/`.
- Disable `NoSleep` when using Caffeine; otherwise the sleep behavior overlaps.
- The VPK installer can install and configure the plugin; the VPK is not itself a taiHEN module.
- Brewology source: https://store.brewology.com/vita/caffeine-for-vita/

#### FTP for Vita 1.0.0

- The VPK is an installer app (`FTPForVita.vpk`, title ID `FTPV00001`); it installs a Quick Menu plugin and includes QuickMenuReborn 2.5.
- Standalone mode requires QuickMenuReborn 2.5 and installs `FTPForVita.suprx` plus `ftp_for_vita.png` in `ur0:QuickMenuReborn/`.
- Remove/disable FTP Everywhere first: both use TCP port 1337.
- Installer supports uninstall through the app (Square).
- Brewology source: https://store.brewology.com/vita/ftp-for-vita/

#### nestfolder 1.0.3

- Brewology classifies this as a standalone Apps VPK (`nestfolder.vpk`, title ID `NESTF0001`), not a taiHEN plugin package.
- Adds nested folders to LiveArea and supports firmware 3.60–3.74, including devkit/testkit according to its release notes.
- It must not be inserted as a `.skprx`/`.suprx` plugin row. Keep it separate from the plugin installer registry.
- Brewology source: https://store.brewology.com/vita/nestfolder/

#### NoTrophyMsg / trophy notifications

- AutoPlugin2 already contains a NoTrophyMsg row. Keep this as the user's requested trophy-notification suppression plugin; verify the exact payload and source version during the bundle audit.
- Do not confuse it with NoTrpDrm, which is a different Brewology listing.

#### DMR (not “DMP”)

- Brewology lists DMR v1.00 by GrapheneCt, file `DMR.skprx`, installed under `*KERNEL` at `ur0:tai/DMR.skprx`.
- It lets compatible homebrew request a larger main-memory budget (up to 381 MiB); it does nothing unless an app calls `sceAppMgrGrowMemory`.
- The listing reports support for 3.55, 3.57, 3.60 and 3.65, with the developer having tested 3.65.
- Source: https://store.brewology.com/vita/dmr/
- The user mentioned “DMP”; DMR is the closest verified matching listing. Do not silently assume they are the same until the intended name is confirmed.

#### FTP/Vita notification suppression clarification

- Brewology's old AutoPlugin listing explicitly names NoTrophyMsg, and AutoPlugin2 already has that entry.
- The new FTP for Vita is not a bare plugin download: the VPK installer includes QuickMenuReborn and supports uninstall.
- Caffeine for Vita similarly uses an installer VPK and a QuickMenuReborn plugin payload.
- NestFolder is a standalone LiveArea app, not a taiHEN plugin.

### Brewology pages reviewed

- Page 1: https://store.brewology.com/vita/plugins/
- Page 2: https://store.brewology.com/vita/plugins/?page=2
- Page 3: https://store.brewology.com/vita/plugins/?page=3
- Page 4: https://store.brewology.com/vita/plugins/?page=4
- Page 5: https://store.brewology.com/vita/plugins/?page=5
- Page 6: https://store.brewology.com/vita/plugins/?page=6
- Page 7: https://store.brewology.com/vita/plugins/?page=7
- Page 8: https://store.brewology.com/vita/plugins/?page=8
- Page 9: https://store.brewology.com/vita/plugins/?page=9

The listing currently reports 213 plugin packages. The page scan identifies candidate gaps; it does not claim that all 213 are safe, unique, or appropriate for automatic installation.


## Additional current-release reconciliation

### Vitacompanion 1.11
Current Brewology listing reports paired files:
- `vitacompanion_kernel.skprx` under `*KERNEL`
- `vitacompanion.suprx` under `*main`
- FTP service TCP 1337 and command listener TCP 1338.
Both files must be updated as a pair. Existing AutoPlugin2 row references older v1.06 CRCs; the current release must not be declared bundled until both v1.11 payloads are fetched and verified.
Source: https://store.brewology.com/vita/vitacompanion/

### CPU Tweaks 2.0.1
- Payload: `cpu_tweaks.skprx` and `cpu_tweaks.ini`, both in `ur0:tai/`.
- taiHEN: `*KERNEL` → `ur0:tai/cpu_tweaks.skprx`.
- Firmware support stated: 3.60–3.74; release 2.0.1 fixes loading on 3.63–3.74.
- Config is user-preserved across plugin updates. Do not overwrite an existing INI when updating the module.
- SHA-256 module: `823edff677b9d32c9337af20151ceb4d3a808e627ae9211407917ef2ccc443fb`.
- AutoPlugin2 customization integration must expose actual INI keys only after the current sample/config schema has been parsed; never infer CPU clock ranges or option names from the plugin title.
Source: https://store.brewology.com/vita/cpu-tweaks/

### Wi-Fi Turbo 0.7.2 — first settings schema for the Personalization hub
Native page: Settings → Network → Wi-Fi Turbo. The plugin's own Settings page is the authoritative control surface; AutoPlugin2 should link/document it and may later edit its persistent config only after the config format is validated.

Documented controls:
- Keep Wi-Fi on (default On)
- Wi-Fi HUD overlay (default Off)
- Auto-reconnect on drop (default On)
- Smart Mesh Roaming (default Off)
- 40 MHz (default Off; access point must support 2.4 GHz 40 MHz)
- Power profile: Max performance / Balanced / Battery saver (default Balanced)
- Developer mode / remote control port 1339 (default Off)

Module set is multi-part: `wifiturbo_kernel.skprx`, `wifiturbo.suprx`, `wifiturbo_settings.suprx`, plus optional `wifiturbo_qm.suprx` when using QuickMenuReborn toggles. The settings module loads in Settings under `*NPXS10015`; kernel module under `*KERNEL`; user module under `*main`. Optional Quick Menu component belongs in the QuickMenuReborn asset folder, not taiHEN config. Settings persist across updates; replace the complete required module set together.

The release page reports support across 3.60–3.74, with console testing on 3.60, 3.65 and 3.68; other versions are not hardware-tested. The plugin itself warns that changes to MAC, power profile or receive buffer can briefly disconnect Wi-Fi; redact SSID and AP MAC addresses from diagnostic logs.
Sources: https://github.com/juanjsebgarcia/vita-turbo-wifi and https://store.brewology.com/vita/wi-fi-turbo-vita/


## File-based customization audit — 2026-12-01

The customization scope has been narrowed by user decision: only file-backed settings that AutoPlugin2 can validate and write belong in the Customize hub. Plugins whose controls exist only in the Vita system Settings app are excluded. Wi-Fi Turbo's Network Settings page is therefore not a Customize-hub entry, despite its available toggles.

### psp2wpp / Wave — source-confirmed text configuration

Upstream source: https://github.com/Princess-of-Sleeping/psp2wpp

- Plugin module: `psp2wpp.suprx`, loaded under `*main`.
- Text configuration: `ux0:data/waveparam.txt`; when present it takes precedence over `waveparam.bin`.
- Alternative multi-wave workflow: `ux0:data/waveparams/0.txt` through `30.txt`.
- Syntax uses `type` blocks and `set_value` directives. Upstream samples show RGBA float values, with color channels in 0.0–1.0, rotation in -1.0–1.0, and many other values in 0.0–1.0; some parameters can be larger.
- The current AutoPlugin2 catalogue row already installs a starter `waveparam.txt` and `waveparams/0.txt`.
- The Customize editor should target the active text file, preserve comments/unknown directives, and validate parameter-specific values. Do not treat all values as 0–1.
- The upstream reload helper can reload the text file; after reload the user must visit a non-custom wave page to refresh the shader parameter cache. Reboot remains the conservative apply path until AutoPlugin2 implements and verifies reload.
- The external PC remote configurator is not required for editing the text file; AutoPlugin2 should provide the editor directly.

### EQVita — equalizer candidate

Upstream source: https://github.com/shev0k/EQVita

- Latest source inspected: ABI 1.14.0.
- Kernel module: `eq_speaker.skprx`, under `*KERNEL`.
- Companion VPK title ID: `EQSP00001`; upstream requires plugin and VPK from the same release.
- Persistent files: `ur0:data/eqvita/preset0.eqvp` through `preset2.eqvp`, and `boot.eqbs`.
- Control model: enabled, speaker-only, HPF, headroom Safe/Loud/Raw, preamp, and ten bands (31 Hz to 16 kHz). Preamp and band gains are clamped to ±12000 mdB.
- Preset and boot-state files are binary structures with version/size/magic fields and FNV-1a checksums. They are not INI/TXT.
- AutoPlugin2 can replace the companion for persistent settings only after implementing a tested binary parser/writer, preserving ABI and checksum rules, backing up both active preset and boot state, verifying writes, and handling rollback. Live tuning still belongs to the companion until a direct runtime API bridge is implemented.
- Do not mark the VPK optional yet. This is a source-audited candidate, not an integrated or tested plugin.

### Companion classification

Companion VPKs used only to edit persistent file values should become optional after AutoPlugin2 offers equivalent editing. A VPK that supplies a runtime service or live control channel is not automatically optional. Keep these cases distinct in catalogue metadata.
