# AutoPlugin2 — definitive hub implementation notes

## Catalogue labels and safeguards
- **EXPERIMENTAL**: explicit `experimental=true` or a beta/alpha/experimental version string. This is separate from Legacy.
- **LEGACY**: explicit `legacy=true` metadata. The first reviewed entry is reF00D, superseded by 0syscall6; the installer warns against using both.
- **Companion VPK**: metadata distinguishes REQUIRED from OPTIONAL. The reviewed set includes VitaStick, VitaPad, VitaKeyboard, LCD Colour Space Changer, Volume Control, BetterTrackPlug, Sharpscale Configurator, VitaBright LUT Editor, and VitaGrafix Configurator.
- **Settings files**: selected editable text/config files display their exact destination and whether they are optional. Resource archives and plugin modules are not mislabeled as user settings.
- **Dependencies and conflicts**: required ioplus/kuio dependencies are called out; known mutually-exclusive families are checked before config.txt is modified.
- **Categories**: the Vita catalogue has functional category filters, search, a separate Legacy view, and a visible destination/load-section summary. Category assignment is currently automatic with metadata override support; a user-facing category editor remains future work.
- Categories describe function. taiHEN sections (`KERNEL`, `main`, `ALL`, or title IDs) describe load destinations and are displayed separately.

## Config Time Machine
The Vita app now has a Config Time Machine / Recovery screen. Managed config writes create automatic snapshots (last 50 retained); users can save named recovery profiles and restore a selected snapshot/profile. Restore validates the candidate, creates a pre-restore snapshot, stages the file, verifies the final write, restores previous bytes if verification fails, and refreshes the in-memory taiHEN model.

Storage:
- `ux0:data/AUTOPLUGIN2/recovery/snapshots/`
- `ux0:data/AUTOPLUGIN2/recovery/profiles/`

## taiHEN config safety
Managed writes stage and verify a temporary file, verify the final destination, and restore the previous bytes if final verification fails. Alternate config files are deleted only after a successful merge write. Snapshot history replaces reliance on a permanent one-time .bak.

## VPK builder
Run `tools/build-vpk.sh` from repository root in an environment with VitaSDK's `vita-pack-vpk`. It validates `eboot.bin` and `sce_sys/param.sfo`, stages all application files, and writes the package under `build/`.

## Remaining catalogue work
The UI reads explicit metadata fields (`experimental`, `legacy`, `legacy_warning`, `companion_required`, `companion_label`, `settings_file`, `dependencies`, `conflicts`). Automatic category assignment has fallback rules; manual review and multi-category curation remain in progress. The full row-by-row catalogue audit, remaining plugin dependencies/conflicts, and upstream version verification remain in progress.

## Verification boundary
The VPK builder passed a shell syntax check and a packaging smoke test with a stub packer; this validates its staging/argument flow, not a real Vita package. VitaSDK is not installed in the current build environment. Source-level review and repository metadata checks passed, but ONElua runtime, real VPK installation, and taiHEN recovery still require a Vita hardware test.

## December 2026 plugin discovery milestone

- Rechecked the branch against VitaHomebrewDB's post-2026-07-31 plugin additions (59 indexed plugin entries) and Brewology's current Vita plugin listings (213 packages).
- Enabled the already-packaged Turbo Storage v0.3.0 entry. Its upstream v0.4.0 package has four modules; the current AutoPlugin2 bundle only contains the older kernel and main modules, so the detail screen flags the update without claiming it is bundled.
- Added upstream-version warnings to the plugin list and detail screen. Wi-Fi Turbo remains bundled at v0.7.0 and is flagged against upstream v0.7.2, whose separate Quick Menu module is not bundled.
- Added `docs/PLUGIN_DISCOVERY_2026-12.md` with the source comparison, candidate list, firmware/section/config notes, and package gaps.
- Confirmed that several recent entries are already represented (including LiveArea NoLimits v2.1.0, VitaBtFix v1.1 and VitaQmBluetooth). A name match is not treated as proof that the bundled binary is up to date.

### Still pending before new plugins become installable

- Package and verify vitastream v2.3 (normal and diagnostic builds; diagnostic replaces normal).
- Package CPU Tweaks v2.0.1 and its required `cpu_tweaks.ini`.
- Integrate Bluetooth Turbo as a multi-module package with optional codec add-ons and explicit experimental subfeatures.
- Package RePad with conflict checks against existing controller drivers.
- Package Screenshot NoShard with its correct `NPXS10036` load section.
- Package UnityTweaks, Framecapper, novsync, VitaBrightEX and the other candidates individually after source and firmware review.
- Update Turbo Storage to v0.4.0 and Wi-Fi Turbo to v0.7.2 only after all new modules and their taiHEN sections are included.
- Recomputed CRC32 for the packaged Turbo Storage, Wi-Fi Turbo, LiveArea NoLimits and VitaBtFix payloads; all seven checked values match their catalogue metadata. This is asset-integrity verification only, not a Vita runtime test.
- The full row-by-row metadata and upstream version audit of all Vita and PSP entries remains in progress.

## December 2026 standalone app and manager discovery

- Added `AUTOPLUG2/plugins/apps.lua`, a separate registry for standalone VPK apps, plugin installers, config managers, boot animation tools, homebrew stores and legacy per-title managers. It is intentionally not mixed into the taiHEN plugin rows.
- Added `docs/APP_AND_PLUGIN_MANAGERS_2026-12.md` with verified details and integration rules.
- Catalogued Tweaks/Plugins Installer 1.1: VPK installer plus `tweaks.suprx`, first under `*NPXS10015`, config/log under `ur0:data/tweaks/`.
- Catalogued COCKPIT 1.04 as a standalone config manager with staged edits, snapshots and live readout; it has no taiHEN plugin of its own. Recorded its 3.65 Ensō / non-PSTV restriction and published VPK SHA-256.
- Catalogued Better Homebrew Browser 1.46 as an open-beta store client for CBPS-DB and VitaDB; the release listing explicitly says the build is untested.
- Classified Custom Boot Splash Manager 3.1 as Legacy and vita-bootanim 1.1 as its successor.
- Added VITAPluginsManager 0.6 as a Legacy Vitamin/Mai per-title manager, not a modern taiHEN config editor.
- Expanded the research with upstream GitHub release metadata: BMK-Studio HomeBrewUpdate 1.6 is a `*main` user plugin requiring compatible apps to ship `sce_sys/homebrew_update.ini`; VitaHomebrewUpdate 1.0.1 by zm2283145 is a separate project.
- Corrected VitaUSBStream to upstream release 1.4 (PSX-Place's 1.10 label is stale relative to GitHub tags). Recorded VPK title ID, filename and SHA-256; documented beta status, UVC/UAC features, passive startup and removal of old UDCD-UVC audio-bridge lines.
- Added published SHA-256 and exact module/VPK destinations to the discovery registry where upstream assets provide them. Hash metadata is not treated as proof that the package is locally bundled.
- Added PSX-Place discovery candidates including VitaTweakBox 3.0, OpenNow Vita, GreenVita, VivoTube, ViTube Music, RetroFlow, SwitchView UI, Custom Themes Manager and Apollo Save Tool.
- "Ergon" remains unresolved: searches did not identify a verifiable Vita project under that exact name, so no guessed entry was created.
- Added a dedicated **Homebrew Apps & Managers** screen to the PS Vita menu. It reads the separate app registry and shows each entry's version, type, status and description. Discovery-only entries are explicitly marked as not installable; Legacy entries carry a migration warning.
- Important boundary: this screen is an informational catalogue only. None of these VPK assets has been imported into the AutoPlugin2 package or marked installable. Exact package retrieval, hash verification, installation and removal tests are required before enabling those actions.


- Added VitaForge v0.1.16 (2026-11-30) as a current homebrew store and plugin manager; documented its beta plugin-management feature, profiles, dependency warnings, config backups and verified release SHA-256.
- Updated VitaTweakBox from the older 3.0 listing to upstream v3.1, with exact VPK filename, title ID and SHA-256; documented its integrated Plugin Manager, Theme Manager and HomebrewUpdate/HomebrewPatch support.

### December 2026 app catalogue refinement

- The Homebrew Apps & Managers screen now shows title ID, version, package/module filename, destination or taiHEN section, and a concise status warning for the selected entry.
- Fixed description marquee reset when changing the selected row; replaced unverified orange palette references with the already-used yellow palette.
- Corrected HomebrewUpdate identity/version data and kept the two update-plugin projects separate.
- VitaUSBStream is recorded as a VPK application that installs/updates its own plugin, not as a bare plugin download.
- Verification remains source-level only. No binary VPK/SUPRX assets have been added to the package tree and no physical Vita test has been performed.


### Verified upstream asset acquisition milestone

- Added `tools/fetch-app-assets.sh`, an allowlist-only downloader for four upstream assets with published SHA-256 digests: VitaForge 0.1.16, VitaTweakBox 3.1, VitaUSBStream 1.4 and HomeBrewUpdate 1.6.
- The downloader writes only to `build/app-assets/`, verifies the complete file before renaming it into place, refuses to overwrite a mismatched existing file and removes partial downloads on curl failure.
- Added `docs/VERIFIED_APP_ASSETS.md` with release URLs, artifact names, hashes, and the explicit no-install safety boundary.
- Added `.gitignore` coverage for downloaded binary assets and a GitHub Actions workflow for Bash syntax, allowlist output and unknown-ID rejection.
- No binaries have been downloaded into this repository by the automation session; CI execution and real upstream download/hash verification remain pending.


## User-approved integration policy — VPK installers and customization

### Dual installation mode

For every plugin distributed with an installer VPK, expose two choices only when both paths have been independently audited:

1. **Install VPK Installer** — install the upstream application as supplied.
2. **Install with AutoPlugin2** — reproduce the installer's actual file copies, taiHEN/QuickMenuReborn registrations, dependencies, configuration and removal behavior without installing the installer bubble.

Never show the AutoPlugin2 option as available until the exact VPK has been inspected and its complete payload and install/uninstall behavior are known. Store mode availability per entry with explicit status; do not infer direct installability from a VPK filename.

### Plugin Personalization hub

The existing PS Vita **Customize** menu is the destination for all adjustable plugin settings, whether the plugin has a companion VPK, an optional companion, or no companion. Each entry must describe:

- adjustable values and valid ranges/choices;
- configuration file path and format;
- whether AutoPlugin2 can edit the setting directly or must launch/open a companion;
- whether a restart, plugin reload or reboot is required;
- dependencies, conflicts and mutually exclusive variants;
- safe defaults, backup/restore and reset-to-default behavior.

Initial candidates for the hub: CPU Tweaks (INI), Wi-Fi Turbo (multiple module/config profiles), vita-memio (three-module configuration, mutually exclusive with Turbo Storage), VitaBright/LUT tools, VitaGrafix, Sharpscale, VitaCompanion and existing plugins that expose config files. Exact setting schemas must be read from upstream source/docs before creating controls. Do not invent option names or ranges.

### Brewology VPK installer mappings

- Caffeine for Vita 1.0.1: VPK `CaffeineForVita.vpk`, title ID `CFNE00001`; payload `caffeine.suprx` and `caffeine.png` under `ur0:QuickMenuReborn/`; QuickMenuReborn 2.5 required in standalone mode; NoSleep overlap. Direct mode remains pending payload audit.
- FTP for Vita 1.0.0: VPK `FTPForVita.vpk`, title ID `FTPV00001`; payload `FTPForVita.suprx` and `ftp_for_vita.png` under `ur0:QuickMenuReborn/`; QuickMenuReborn 2.5 required; conflicts with FTP Everywhere on TCP port 1337. Direct mode remains pending payload audit.
- NestFolder 1.0.3: standalone LiveArea VPK, not a taiHEN plugin and not a dual-mode plugin installer.
- Vitacompanion: current Brewology index reports v1.11, with paired `vitacompanion_kernel.skprx` and `vitacompanion.suprx`; install both from the same release, under `*KERNEL` and `*main` respectively. The current AutoPlugin2 row is behind at v1.06 and needs a paired payload update audit.

### Names and identification

- User's “DME” is understood as **DMR** by GrapheneCt (`DMR.skprx`).
- “Vita Connect Everywhere” is not an exact Brewology title found. The likely intended matches are **VitaCompanion** (developer helper with FTP port 1337 and command port 1338) or **FTP Everywhere** (background FTP server on port 1337). Keep both distinct; ask for confirmation before inventing a new project identity.


## Personalization hub: functional requirements

The PS Vita `Customize` menu is the single entry point for every plugin with adjustable options, whether the plugin has a required companion VPK, optional companion VPK, or no companion. It must include both:
- native-settings integrations (open/use the plugin's own Settings/Quick Menu page and clearly identify it);
- AutoPlugin2-managed configuration editors for documented INI/TXT/JSON formats, with validation, safe defaults, backup, reset and rollback.

Initial settings schemas already researched:
- Wi-Fi Turbo 0.7.2: Keep Wi-Fi on, HUD, auto-reconnect, mesh roaming, 40 MHz, power profile and developer mode. Native Settings page is authoritative.
- CPU Tweaks 2.0.1: `cpu_tweaks.ini` is installed/preserved beside the kernel module; parse upstream INI schema before building controls.
- vita-memio: three-module bundle and storage tuning; mutually exclusive with Turbo Storage. Expose settings only after reading its current config schema.
- Vitacompanion: paired kernel/user modules, FTP 1337 and command 1338; do not assume user-adjustable settings until documented.
- VitaBright/LUT, VitaGrafix and Sharpscale: include the existing config-file/companion metadata and add editors only for verified formats.

The hub must not be a passive list pretending to edit settings. Every control must be wired to a real validated file write or a clearly identified native companion/settings page. Reboot/reload requirements must be shown per setting.
