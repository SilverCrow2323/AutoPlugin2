# AutoPlugin2 Plugin Discovery Audit — 2026-12-01

Branch reviewed: `feature/definitive-plugin-hub`
Compared against: `AUTOPLUG2/plugins/plugins.lua` (167 named rows including variants; several rows represent alternate builds of the same plugin).

## Sources reviewed

- Brewology Vita Plugins catalogue: https://store.brewology.com/vita/plugins/ (213 listings; nine pages reviewed)
- PSX-Place taiHEN/HENkaku resource category: https://www.psx-place.com/resources/categories/plugins-taihen-henkaku.41/ (47 resources reported)
- PSVita Plugins Archive: https://github.com/psv-plugins-archive (175 repositories reported)
- Individual upstream repositories and release notes are linked in the entries below.

This is a discovery and comparison audit, not a claim that every candidate is ready for one-click installation. A candidate is not installable until its upstream release asset, checksum, firmware scope, taiHEN section, dependencies, conflicts, and package type have been verified.

## Newly discovered, high-priority candidates

| Plugin | Latest listing/release seen | Function | Package / install notes | Assessment |
|---|---:|---|---|---|
| Bluetooth Turbo | 0.2.0, 2026-11-23 | Bluetooth audio fixes, headset battery, latency, codecs, EQ, reconnect and controller response | Multi-module: kernel, Settings and Home-screen modules; optional AAC, aptX and LDAC modules. Firmware 3.60–3.74; upstream tested on Vita 1000 3.60. | **High priority.** Not in current plugin rows. Must model optional codec modules separately and preserve exact section order. Upstream: https://github.com/juanjsebgarcia/vita-turbo-bluetooth |
| UnityTweaks | 1.0, 2026-11-29 | Unity runner performance and memory patches | `UnityTweaks.suprx`; scope depends on the Unity runner/title. | **High priority, developer-oriented.** Upstream: https://github.com/Rinnegatamante/UnityTweaks |
| Project Diva F2nd 60FPS | 1.0.0, 2026-11-24 | 60 FPS menus and gameplay patch for Project DIVA F2nd | `f2nd60fps.suprx`; title-specific, 30 FPS Diva room remains. | **High priority, title-specific.** Confirm supported title IDs from upstream before adding. https://github.com/Pucas01/Project-Diva-F2nd-60FPS-patcher |
| DMR | 1.00, 2026-11-05 | Lets a homebrew request a larger MAIN memory budget, up to 381 MiB | `DMR.skprx`, `*KERNEL`; documented/tested only on 3.65. | **High priority, developer-oriented; firmware caution.** https://github.com/GrapheneCt/DMR |
| RePad | 1.0, 2026-10-30 | Bluetooth controller kernel plugin for DS4, DualSense and Switch Pro on Vita/PSTV | `repad.skprx`, `*KERNEL`. | **High priority.** Distinct from existing ds3vita/ds4vita/ds34vita; review coexistence and controller conflicts. https://github.com/Reyanon/RePad |
| Start Screen Music | 1.1.4, 2026-11-16 | Adds music controls to the lock/start screen | `startscreenmusic.suprx`, Home-screen scope. | **High priority.** https://github.com/rodingley/startscreenmusic_vita |
| PadUnlock | 1.0.1, 2026-11-20 | Unlocks the lockscreen without touching the display | `padunlock.skprx`, `*KERNEL`. | **High priority.** https://github.com/irxd/pad-unlock |
| LiveArea No Confirmation | 1.1.0, 2026-11-09 | Skips the close-running-app confirmation when launching another app from LiveArea | `livearea_no_confirmation.suprx`, Home-screen scope. | **High priority.** https://github.com/devnoname120/livearea-no-confirmation |
| Screenshot NoShard | 1.2.0, 2026-10-08 | Saves screenshots without random two-letter folders and avoids Photos database promotion | `screenshot_noshard.suprx`, Home-screen scope. | **High priority.** https://github.com/devnoname120/screenshot-noshard |
| Quick Menu Minus | 1.0.0, 2026-10-27 | Quick Menu Plus fork without PS Plus logos; adds PS-button hold time, standby-as-restart and background styles | `quickmenuminus.suprx`, Home-screen scope. | **High priority, mutually exclusive alternative** to Quick Menu Plus / overlapping Quick Menu replacements; never auto-install alongside them. https://github.com/arcomipiaceilseno/QuickMenuMinus |
| ComboPeel | 1.1, 2026-11-16 | Opens lockscreen with left-stick-down + Cross and plays the peel animation | VPK companion `ComboPeel.vpk` (title ID CPEL00001) plus `combo_peel.skprx`. | **High priority, dual-package audit required.** Determine whether the VPK is an installer/companion and whether direct module install is safe. https://github.com/Retroaria/combo-peel-vita |
| VitaCam (Divi-0) | 0.1.0, 2026-11-04 | USB 60 FPS webcam/streaming with sound, plus Wi-Fi stream; can work in games and Adrenaline | `vitacam.skprx` + `vitacam_settings.suprx`. | **High priority.** Separate project from VitaUSBStream/UDCD-UVC; audit USB/UVC conflicts before install. https://github.com/divi-0/VitaCam |
| VitaDock++ | 1.5.2, 2026-10-31 | Docking support for Raspberry Pi 5; plugin keeps Vita screen off while docked | `vitadock_psfix.skprx`, `*KERNEL`. | **Medium priority, niche hardware workflow.** https://github.com/Streety-1/VitaDockPlusPlus |
| VITA5 | 1.0.0, 2026-10-08 | Vita-side input receiver for PS5/DualSense-over-USB setup | `input_receiver.skprx`. | **Medium priority.** Shares the exact module filename and checksum with VITA4; treat VITA4/VITA5 as mutually exclusive profiles, not separate simultaneous modules. https://github.com/StonedModder/VITA5 |
| VITA4 | 1.0.0, 2026-10-12 | Vita-side input receiver for PS4/DS4-over-USB setup | `input_receiver.skprx`. | **Medium priority.** Same `input_receiver.skprx` payload identity as VITA5; expose as one shared payload with alternative host profiles only if upstream confirms compatibility. https://github.com/Fraudware/VITA4 |
| Accessory Mount Plugin | 0.1.6, 2026-11-13 | Settings page and storage driver for PSVSD in the Vita 1000 accessory port; can mount as ux0/uma0/grw0/imc0 | Installer VPK `Accessory_Mount_Plugin_0.1.6.vpk`, title ID RTPSV0002. | **High priority for Vita 1000 only, but not a generic SD2Vita driver.** Keep separate from YAMT/StorageMgr and audit boot/config interaction. https://store.brewology.com/vita/accessory-mount-plugin/ |
| Vita2TV USB Fix | 0.1.0, 2026-09-26 | Experimental in-memory USB-driver fix for a streaming freeze | `vita2tv_usb_fix.skprx`; author says exact tested target is one Vita 2000 on 3.65 and requires loading before USB-stream plugins. | **Experimental / do not enable by default.** Hardware and firmware whitelist required. https://github.com/agourdon/vita2tv-usb-fix |
| uac-pstv | 1.4, 2026-08-25 | USB sound-card/DAC audio output on PSTV | `uac_pstv.skprx`, `*KERNEL`; PSTV-only. | **Medium priority, PSTV-only.** https://store.brewology.com/vita/uac-pstv/ |
| psvita-usb-audio-midi | 0.2, 2026-08-10 | Experimental USB MIDI and bidirectional USB audio device | `psvita_usb_audio_midi.skprx`. | **Experimental.** Require manual-install warning and explicit hardware/host limitations. https://github.com/intermynd-instruments/psvita-usb-audio-midi |
| randomize-mac | 0.1, 2026-09-27 | Randomizes actual Vita MAC address at every boot | `randomize_mac.skprx`; author only tested PCH-1000 on 3.65. | **Experimental / privacy-network trade-off.** Not recommended as a default; document router/device identity consequences. https://store.brewology.com/vita/randomize-mac/ |
| coldboot | 1.0.0, 2026-11-20 | Performs one automatic restart after cold power-on for consoles unstable after cold start | `coldboot_reset.skprx`, `*KERNEL`. | **Low priority / troubleshooting only.** Must prevent reboot loops and validate exact trigger behavior before install. https://store.brewology.com/vita/coldboot/ |
| ds4vita Japanese Layout Edition | 1.0, 2026-09-01 | ds4vita fork swaps Cross/Circle for Japanese layout | Same `ds4vita.skprx` filename; distinct payload. | **Alternative build only.** Must conflict with standard ds4vita and ds34vita if they claim the same controller. https://store.brewology.com/vita/ds4vita-japanese-layout-edition/ |
| reVita Extended | 1.1, 2026-07-22 | Extended fork of reVita input remapping | skprx/suprx package. | **Alternative build / audit upstream diff.** Do not list as an independently installable co-resident plugin until compatibility is checked. https://store.brewology.com/vita/revita-extended/ |
| PasteUnlockFix | 1.0-hencore1, 2026-07-29 | PasteUnlock compatibility fix for h-encore environment | `.suprx`. | **Compatibility variant.** Compare against existing PasteUnlock; separate only if the patch is not already covered. https://store.brewology.com/vita/pasteunlockfix/ |
| Adrenaline Disc Swap | 0.2.0, 2026-06-23 | Disc swapping helper for Adrenaline multi-disc titles | PSP PRX package. | **PSP/Adrenaline category; audit exact install path and supported format.** https://store.brewology.com/vita/adrenaline-disc-swap/ |
| UMD Driver Probe | 0.1.0, 2026-06-22 | UMD driver diagnostic/probe plugin for Adrenaline | PSP PRX package. | **Diagnostic/experimental.** https://store.brewology.com/vita/umd-driver-probe/ |
| PluginRPC | 2026-06, pre-release | Plugin remote-procedure-call/diagnostic tooling | `.suprx`, pre-release. | **Developer/experimental; exclude from stable one-click catalogue pending release and documentation.** https://store.brewology.com/vita/pluginrpc/ |
| ps-vita-mqtt | 0.1.3, 2026-05-22 | MQTT connectivity/integration plugin | `.suprx`. | **Developer/IoT niche; inspect permissions/network behavior before listing.** https://store.brewology.com/vita/ps-vita-mqtt/ |
| pngshot-ssu | 1.0.0, 2026-04-28 | pngshot fork | `.suprx`. | **Alternative build.** Compare with existing pngshot and preserve mutual-exclusion metadata. https://store.brewology.com/vita/pngshot-ssu/ |
| Vita MP4 Recorder | 0.5, 2026-04-25 | In-game video recording | Kernel + user modules. | **High-interest feature; inspect capture overhead, output path, and compatibility with VitaUSBStream/UDCD-UVC.** https://store.brewology.com/vita/vita-mp4-recorder/ |
| novsync | 1.0, 2026-03-31 | Game-specific VSync-related plugin | `.suprx`. | **Game-specific; identify supported titles and performance implications before adding.** https://store.brewology.com/vita/novsync/ |
| VitaScrob | Listed 2026-03-24 | Scrobbling play/music activity | `.suprx`. | **Niche/network plugin; verify upstream and credentials/data handling.** https://store.brewology.com/vita/vitascrob/ |

## Older Brewology entries not matched by current plugin display names

These were found in older catalogue pages and are candidates for a second-pass upstream check. Several may be obsolete, superseded, title-specific, PSP-only, or functionally covered by a newer item. They should not be bulk-added without that check.

- FakeCamera
- VitaBilinear
- Vitc
- MK9HookVita
- VITABatteryPlus
- Walk
- Vita Recorder (legacy recorder; compare with Vita MP4 Recorder)
- DS4Ambi
- hbRedirect
- Moonshine (VPK package; verify whether this is a plugin or installer/app)
- Virtual mass storage / vmass
- Trigger Remap
- RemasteredControls
- MakePsmGreatAgain
- MusicNonStop
- gamecard-microsd (legacy Gamecard-to-MicroSD driver; do not confuse with YAMT/StorageMgr)
- NoPsmWhitelist
- ShipLog
- psvgamesd
- VitaStorage
- DynClockVita
- noPsLock
- SoundPlayDisable
- imc0-mount
- HENkaku Settings Mod
- Vita-FPS
- ReNpDrm
- Vita2PC
- SavedataPlus
- AdrBubbleBooter
- unmount
- TouchRemap
- Screenie
- Freescreenshots
- ArkRightAnalog
- Watermark Disabler
- History Wipe
- hidmouse
- c0ck bl0cker
- ButtonSwap
- Better Amphetamin
- Amphetamin

## Cross-source duplicates and variants

- VitaBtFix, noled, ViXEn, Quick Menu Plus, ds4vita, VitaUSBStream, HomeBrewUpdate, GR544P, and many legacy plugins already have corresponding rows or equivalents in the current catalogue. Do not duplicate them merely because Brewology/PSX-Place list another release.
- ViXEn's abduct PSTV preview is a fork/pre-release with PSTV controller-port allocation and 8BitDo Ultimate 2 support; it is a replacement build for existing ViXEn, not a second plugin. Upstream preview: https://store.brewology.com/vita/vixen-abduct/
- VitaUSBStream 1.10 (PSX-Place) is an update to an existing app/plugin package and should be handled as an app/plugin version refresh, not a new plugin row.
- HomeBrewUpdate 1.4 on PSX-Place is a newer release than the 1.6 app row noted in the existing app catalogue only if upstream version numbering confirms it; verify source before changing version metadata.
- GR544P on PSX-Place is already represented by the Gravity Rush 544p row.
- VITA4 and VITA5 both expose a same-named `input_receiver.skprx` with the same Brewology hash; one payload, two host-side workflows.
- Standard ds4vita and Japanese Layout Edition share `ds4vita.skprx`; treat as mutually exclusive.
- Quick Menu Minus is a fork of Quick Menu Plus; don't allow both at once.
- reVita Extended is a fork/extension of reVita; compare code and config compatibility before treating as independent.

## Recommended integration order

1. **First wave:** Bluetooth Turbo, UnityTweaks, DMR, PadUnlock, Start Screen Music, LiveArea No Confirmation, Screenshot NoShard, Project Diva F2nd 60FPS, RePad, VitaCam.
2. **Second wave:** ComboPeel (VPK + module audit), Accessory Mount Plugin (Vita 1000 PSVSD-only installer audit), Quick Menu Minus (mutual exclusion), Vita MP4 Recorder, uac-pstv (PSTV-only).
3. **Explicit opt-in / experimental:** Vita2TV USB Fix, psvita-usb-audio-midi, randomize-mac, coldboot, PluginRPC.
4. **Variant review:** ds4vita Japanese Layout Edition, reVita Extended, PasteUnlockFix, pngshot-ssu, ViXEn abduct preview, VITA4/VITA5.
5. **Historical second pass:** older list above; add only maintained/useful items and clearly mark legacy or experimental.

## Safety and completeness rules

- No plugin should be installed from a store listing alone. Resolve the upstream repository and exact release asset.
- Record module filename(s), SHA-256, taiHEN section(s), firmware/model support, title IDs, dependencies, conflicts, config files, companion VPKs and reboot requirements.
- Never overwrite an installed config or user data file without a backup and explicit merge semantics.
- Do not silently switch storage drivers. Accessory Mount Plugin (PSVSD accessory-port storage), YAMT, StorageMgr and other storage drivers need separate hardware/path/conflict analysis.
- Do not treat a VPK companion, installer, test app, or desktop tool as a taiHEN plugin.
- Preserve exact distinctions between Vita plugins and PSP/Adrenaline PRX modules.


## Integration milestone 1 — 2026-12-01

Integrated into `AUTOPLUG2/plugins/plugins.lua` as installable entries (10 rows):

- Bluetooth Turbo v0.2.0 — kernel + Home screen + Settings modules. Optional AAC/aptX/LDAC add-ons are intentionally not installed by the base entry.
- UnityTweaks v1.0 — Alisa profile only (`ALSA50001`), not global.
- DMR v1.00 — guarded to firmware 3.65 because upstream reports testing only on 3.65.
- RePad v1.0 — Bluetooth controller driver; mutual exclusion with ds3vita, ds4vita, ds34vita and VitaControl.
- Start Screen Music v1.1.4.
- PadUnlock v1.0.1 — mutual exclusion with NoLockScreen.
- LiveArea No Confirmation v1.1.0.
- Screenshot NoShard v1.2.0.
- VitaCam v0.1.0 — kernel + Settings modules; mutual exclusion with UDCD-UVC variants.
- Project DIVA F2nd 60FPS v1.0.0 — EU/US/JP title IDs in one entry.

The installer now stages upstream release assets under `ux0:data/AUTOPLUGIN2/plugin_downloads/`, requires an HTTP 200 response, checks the exact published asset byte size with ONElua `files.size()` when available, and aborts before changing taiHEN config if any download or size check fails. The staged payload is copied to `ur0:tai/` and the staging directory is removed after installation. Firmware min/max and exact-firmware restrictions are checked before downloading.

GitHub release API SHA-256 digests are recorded in the plugin metadata for provenance. The current ONElua installer path does not compute SHA-256 at runtime; therefore the runtime gate is HTTPS release download + HTTP status + byte-size validation, not a local SHA-256 verification. No false claim of runtime digest verification is made.

Not included in this milestone:
- Bluetooth Turbo AAC/aptX/LDAC add-ons: separate opt-in assets with codec licensing disclaimers; need dedicated per-codec entries and explicit user consent.
- VitaCam Wi-Fi stream is upstream work-in-progress; USB UVC is the mature path.
- UnityTweaks is scoped to the Alisa profile; generic per-title profile selection is a separate feature.
- No PS Vita hardware test has been performed for these new entries.


## Quick Menu family review — 2026-12-01

The Quick Menu entries were checked against the upstream installation instructions:

- **QuickMenuReborn 2.5** is the shared Quick Menu widget framework. Its core plugin is loaded from `ur0:tai/QuickMenuReborn.suprx`; the framework resource `qmr_plugin.rco` belongs in `ur0:QuickMenuReborn/`.
- **QuickLauncher 1.3** was already present in the catalogue and installer. It adds app-launch buttons to Quick Menu and reads app title IDs from `ux0:data/quicklauncher.txt`, separated by semicolons. It requires QuickMenuReborn; the catalogue description now states this explicitly and the row is explicitly classified as `Quick Menu & Overlays`.
- **vitaQmBluetooth 1.0.0** was already present. It adds a Bluetooth Devices section to Quick Menu for reconnecting paired devices without opening Settings. It requires four components: QuickMenuReborn core, its `qmr_plugin.rco` resource, the `vitaQmBluetooth.suprx` widget and the `vitaQmBluetooth.skprx` kernel module. The existing row is now explicitly classified and its description clarifies the function and dependency.
- These are distinct widgets sharing one framework; they are not alternate Quick Menu replacements. Do not install multiple copies of the QuickMenuReborn core.

### Coldboot — verified behavior, installation still pending

Brewology lists **coldboot v1.0.0** (20 Nov 2026), a kernel plugin that performs one automatic cold reset after a genuine power-on, intended for devices that are unstable immediately after a full shutdown. It skips standby/resume and manual reboot, has a one-boot bypass (hold SELECT or R), a Safe Mode/update/BSOD guard and a log at `ur0:tai/coldboot_reset.log`. Published SHA-256: `3261074a2aabbffdb4e7ddf7b55e6f0f56796163967ecc62cceee42ee5a57b38`.

**Not yet enabled as a one-click install entry:** the upstream GitHub repository/release endpoint currently returns 404, and the Brewology mirror download is not retrievable by the integration environment. The listing reports only a rounded 6 KB size, not an exact byte count. We therefore cannot populate a verified remote asset and exact size for the staged-download installer without guessing. Keep it as a reviewed candidate until a working upstream/mirror asset can be fetched and checked.

### Naming clarification

No separately verifiable PS Vita plugin titled **Connect Everywhere** was found in the reviewed sources. The Quick Menu Bluetooth reconnection feature matching the described behavior is **vitaQmBluetooth**; it is already in the catalogue. QuickLauncher is also already integrated, not missing.


## Coldboot integration — 2026-12-01

**Coldboot v1.0.0 by Gcmilanez** is now in the installable plugin catalogue under `System & Compatibility`.

The user supplied `coldboot_reset.skprx`; its exact size is 6,565 bytes and SHA-256 is `3261074a2aabbffdb4e7ddf7b55e6f0f56796163967ecc62cceee42ee5a57b38`. Both values match the Brewology v1.0.0 release listing. The catalogue uses Brewology's direct download endpoint, with the exact byte-size preflight and the published digest retained as metadata. If the endpoint rejects a device download, the existing staged downloader fails closed before modifying taiHEN config.

Installation target: `ur0:tai/coldboot_reset.skprx`, under `*KERNEL`. Requires HENkaku Ensō. The plugin performs one automatic cold reset after genuine full power-on; it skips manual reboot and standby resume. Hold SELECT or R during startup to skip this reset once; hold L to bypass all taiHEN plugins. Log: `ur0:tai/coldboot_reset.log`.

The uploaded binary was hash-verified, but is not bundled as a binary file in the repository; the installer retrieves the matching payload from Brewology at installation time. Device-side download and boot behavior still require Vita testing.


## Integration milestone 2 — VPK installer companions and storage safety — 2026-12-01

- **ComboPeel v1.1:** registered its official `ComboPeel.vpk` in the standalone Apps catalogue with release asset size (94,035 bytes) and GitHub SHA-256. The existing kernel-module row remains manual-only in the plugin installer; the VPK is the preferred path because its own installer backs up `config.txt`, adds/removes the `*KERNEL` line and requests reboot. Upstream hardware test: Vita 2000 / 3.65 Ensō; Vita 1000 remains unverified. Unsafe Homebrew must be enabled.
- **Accessory Mount Plugin v0.1.6:** registered its official installer VPK (182,032 bytes; SHA-256 recorded) as a standalone Apps entry. Firmware list is restricted to 3.60, 3.65, 3.67 and 3.68. Explicitly identified as a PSVSD accessory-port solution for Vita 1000, not SD2Vita and not a YAMT replacement. Added an installer preflight block for an active `psvsd_am.skprx` legacy driver. The VPK itself manages the Settings module, kernel driver, config backup and uninstall.
- **Quick Menu Minus v1.0.0:** already present in `plugins.lua` as a direct-installable `*main` plugin, with verified release size/hash and an explicit conflict with Quick Menu Plus. No duplicate row was added.

The app installer now enforces declared `conflicts` before downloading an app installer VPK. Package size and SHA-256 are checked when the ONElua runtime exposes the relevant helpers; the UI warns when cryptographic verification is unavailable. No Vita hardware test was performed by this integration task.


## Additional verified discovery — Wi-Fi Turbo v0.7.2 — 2026-12-01

Added `juanjsebgarcia/vita-turbo-wifi` after reviewing its upstream README and the v0.7.2 release assets. The installable AutoPlugin2 entry now downloads the three required base modules from the v0.7.2 release (the previous bundled v0.7.0 payload has been retired from this entry):

| File | taiHEN section | Bytes | SHA-256 |
|---|---|---:|---|
| `wifiturbo_kernel.skprx` | `*KERNEL` | 30,075 | `5e03301fab9a635159234afcf724cf252014ae084370bb1217c27f9527a730a1` |
| `wifiturbo.suprx` | `*main` | 52,879 | `9cafafd210a2dafe6dfc519333ed5fcda2238146a7460bc926c9ad9446a10385` |
| `wifiturbo_settings.suprx` | `*NPXS10015` | 52,672 | `9aaf9945591e6a1c7a1ac1afc3fb1483ee0966a206371953c8088200997199bf` |

Supported firmware is 3.60–3.74; upstream console testing is reported on 3.60, 3.65 and 3.68 only. The optional fourth module `wifiturbo_qm.suprx` (12,177 bytes; SHA-256 `63a4c272cf3ba52f436d5921280cf76d3e6e8b98b2f5b6dd3494656dbf0ee871`) is intentionally not part of the automatic install: it belongs in the QuickMenuReborn folder, not taiHEN config, and requires the QuickMenuReborn library. The plugin description records this manual optional workflow.

Safety notes recorded in the catalog: Keep Wi-Fi on defaults to enabled and can keep the Vita awake behind a dark screen; MAC customization is experimental and tested only on 3.60; receive-buffer tuning is experimental, particularly on 3.67–3.74; changing MAC/profile/buffer briefly disconnects Wi-Fi; Bluetooth and Wi-Fi share the 2.4 GHz radio. No coexistence conflict is asserted, but simultaneous radio use can reduce Wi-Fi performance. The v0.7.2 release replaces the previous v0.7.0 bundled payload in AutoPlugin2; the installer now stages and size-checks all three release assets before changing taiHEN config.


## Additional verified discovery - uac-pstv v1.4 - 2026-12-01

Added `SJK132/uac-pstv-host` as a PlayStation TV-only kernel plugin. Release asset `uac_pstv.skprx` is 11,982 bytes with SHA-256 `69ef40e2d7ed86b1bbf89537fd0da3e59a950114575af00309b89f0f63d9c9a9`. It routes system audio to compatible USB Audio Class 1 output devices at 48 kHz stereo 16-bit; microphone/headset input is not supported. The driver requires a compatible isochronous OUT endpoint; UAC2-only DACs are not supported.

Firmware profiles verified by upstream: 3.60, 3.61, 3.63, 3.65, 3.67, 3.68, 3.69, 3.70, 3.71, 3.72 and 3.73. Firmware 3.74 is rejected. The plugin checks/unloads on handheld Vita; AutoPlugin2 also applies a PlayStation TV model gate. **StorageMgr ordering is enforced:** if `storagemgr.skprx` is present under `*KERNEL`, AutoPlugin2 inserts `uac_pstv.skprx` before it, as required by upstream. Bluetooth audio handoff is not implemented; unplug the USB audio device before starting a new Bluetooth audio session.


## Additional verified discovery - VitaDock++ v1.5.2 optional Vita-side fix - 2026-12-01

Added two hardware-specific entries for `vitadock_psfix.skprx`, the optional screen power-saving fix distributed with Streety-1/VitaDockPlusPlus v1.5.2. The release asset is 7,112 bytes; SHA-256 `5d503206b423db7ec0c57d35a9b10433d96da079f9bd9c91c3aca7e72544ac74`. The fix is not required for every dock: install it only if the Vita screen comes back on while docked.

- Vita 1000 OLED entry requires `vitastream_oled_off.skprx` and loads immediately after it.
- Vita 2000 LCD entry requires `vitastream_lcd_off.skprx` and loads immediately after it.

Both entries are gated by detected hardware model and the required vitastream variant. The installer now supports `order_after` metadata in addition to the existing `order_before` behavior. This is only the Vita-side optional fix; the full dock also requires a Raspberry Pi 5 and the upstream VitaDock++ host installation. Log: `ur0:data/vitadock_psfix.txt`.
