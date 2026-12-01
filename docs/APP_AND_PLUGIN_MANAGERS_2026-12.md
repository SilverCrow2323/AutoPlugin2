# PS Vita Applications, Plugin Managers & System Tools — December 2026

This catalogue is separate from the taiHEN plugin registry. A VPK application is not automatically a plugin, and an installer VPK must not be confused with the module it installs.

## Plugin management and Settings integration

### Tweaks/Plugins Installer 1.1 — badmanwazzy37

- Type: installer VPK + taiHEN user plugin.
- Installer title ID: `TWKS00001`.
- Installer package: `tweaks_installer.vpk` (Brewology reports 437 KB).
- Plugin module: `tweaks.suprx`.
- Destination: `ur0:tai/tweaks.suprx`.
- taiHEN section: `*NPXS10015` (Settings app).
- Load order: first line under `*NPXS10015`, before HENkaku and other Settings plugins.
- Installer functions: install/update/remove the plugin; checks GitHub for updates.
- Settings integration: consolidates plugin Settings pages under a Tweaks/Plugins menu; can leave selected pages in their original menus.
- Config: `ur0:data/tweaks/config.txt` supports `enabled=`, `move=`, `keep=`, and `name=`.
- Log: `ur0:data/tweaks/log.txt`.
- Safety: crash guard disables its menu modifications after repeated Settings launch failures. It does not replace config.txt recovery.
- Version: 1.1, released 2026-11-20.

Important installer distinction: the VPK is the installer app; `tweaks.suprx` is the actual Settings plugin. Do not list the VPK as a taiHEN module. The current AutoPlugin2 payload tree does not yet contain a verified copy of either asset, so this is a discovered integration candidate, not an installable AutoPlugin2 entry.

Sources: [Brewology listing](https://store.brewology.com/vita/tweaks-plugins-installer/), [source repository](https://github.com/chazzarchibald-ops/vita-tweaks-plugins).

### COCKPIT 1.04 — ghostmeson

- Type: standalone VPK application; **no taiHEN plugin of its own**.
- VPK: `cockpit-v01.04-b172.vpk`.
- Title ID: `COCKPIT01`.
- Size: 143 KB (Brewology listing); developer's published artifact: 146,932 bytes.
- SHA-256: `6f4937e3f7881c308c297949f68aca52c7cd8a0fa85614cd8f9417fdd4721fec`.
- Function: reads the active taiHEN config (ux0 first, ur0 fallback), shows current load state and next-boot state, stages enable/disable changes, previews diffs, and supports original/session/undo restore points.
- VITALS: reports CPU cores, memory, battery, storage and system details; unsupported values are shown as N/A rather than invented.
- It edits only existing config lines. It does not add a COCKPIT entry, and never edits `boot_config.txt`.
- Locks critical entries including taihen, henkaku and YAMT.
- Reboot guard refuses reboot below 20% while discharging and when power state is invalid or recovery is active.
- Compatibility declared by developer: PS Vita 3.65 with permanent Ensō; PSTV unsupported. Default build requires Unsafe Homebrew for `uma0:` capacity readout; restricted safe build is available.
- Version 1.04 is primarily a launcher icon/artwork update over the v1.01 code base; do not imply that v1.04 contains new editor behavior beyond the documented 1.01–1.03 features.

The app overlaps AutoPlugin2's config/recovery domain but is not a plugin installer and should remain a separate utility entry. Its editor writes the active config; AutoPlugin2's Time Machine and COCKPIT restore points are distinct systems.

Sources: [Brewology listing and release notes](https://store.brewology.com/vita/cockpit/), [developer repository](https://github.com/ghostmeson/vitacockpit).

### Other plugin managers found on PSX-Place

#### VITAPluginsManager 0.6 — STLcardsWS

- Legacy manager for Vitamin/Mai dumps, not the modern taiHEN global plugin system.
- Works with `ux0:/plugins` and `ux0:/plugins_disabled`.
- Enable/disable modifies per-title `game.txt` entries and moves SUPRX files between those folders.
- Includes a beta scan for dangerous paths in plugin binaries.
- Requires HENkaku and VitaShell/MolecularShell.
- Last update: 2016-10-23.
- Catalogue as Legacy / per-title Vitamin-Mai plugin manager, not as a replacement for AutoPlugin2.

Source: [PSX-Place resource](https://www.psx-place.com/resources/vita-plugins-manager.406/).

## Boot splash and animation tools

### Custom Boot Splash Manager / CBS-Manager 3.1 — SKGleba

- Type: legacy VPK manager plus boot-time plugin integration.
- Version 3.1, last updated 2019-10-15.
- Installs CBSM into Ensō boot configuration and taiHEN config; adds a Boot Screen page in Settings.
- Supports static RGBA splash, animation and console-info animation.
- Data paths: `ur0:tai/boot_splash.img`, `ur0:tai/boot_animation.img`, `ur0:tai/lboot_animation.img`.
- The PS boot logo is not hidden by default; separate no-logo component is required.
- The GameBrew entry explicitly marks CBS-Manager obsolete and points users to vita-bootanim. The upstream SKGleba repository is archived and says the same.
- Do not offer CBS-Manager as the preferred current boot animation solution. Retain it in Legacy with a migration note.

Sources: [GameBrew CBS-Manager](https://www.gamebrew.org/Custom_Boot_Splash_Manager_Vita), [archived source repository](https://github.com/SKGleba/CBS-Manager).

### vita-bootanim 1.1 — SKGleba

- Type: VPK installer/manager for an Ensō boot animation plugin.
- VPK: `vbanim.vpk`, title ID `SKGVBANIM`.
- Plugin data: `boot.rcf` in `ur0:tai/`.
- Animation files are generated with the PC-side `mkanim` tool from GIF using ImageMagick and gzip.
- Maximum animation size documented: 108 MiB.
- Faulty animations can be skipped by holding L during boot.
- Settings page: Settings → Theme & Background.
- Compatibility stated by GameBrew: tested on 3.65; expected Ensō 3.60–3.73.
- This is the preferred successor to CBS-Manager in the boot animation category, but its VPK and plugin assets still need to be obtained and verified before AutoPlugin2 can offer automated installation.

Sources: [Brewology](https://store.brewology.com/vita/vita-bootanim/), [GameBrew](https://www.gamebrew.org/wiki/Vita-bootanim), [VitaTools source](https://github.com/SKGleba/VitaTools/tree/main/vita-bootanim/source).

## Homebrew discovery and download clients

### Better Homebrew Browser 1.46 — Ibrahim778

- Type: standalone VPK homebrew store client.
- VPK: `BetterHomebrewBrowser.vpk`, title ID `BHBB00001`, listed size 1.1 MB.
- Browses both CBPS-DB and VitaDB.
- Supports background downloads and multitasking using Sony PAF.
- Release 1.46 (2026-11-02) adds boot-time checks for iTLS-Enso and vita_tls_fixer.
- Explicit warning from the release listing: open beta; the 1.46 build is marked completely untested. Do not state that it requires those TLS plugins in every case; the build checks for them before exiting.
- AutoPlugin2 should list it as a companion discovery/store app, not as a plugin or plugin dependency.

Source: [Brewology v1.46](https://store.brewology.com/vita/better-homebrew-browser/).

### Vita Homebrew Browser (VHBB)

- Native VitaDB browser/downloader, separate from Better Homebrew Browser.
- Requires Unsafe Homebrew access for installing downloaded homebrew.
- Include both clients as distinct apps; do not merge their identities or release histories.

Source: [VHBB official site](https://vhbb.download/).

### VitaDB Downloader

- Official Vita client for VitaDB, also listed as a top PSX-Place utility.
- Separate entry from VHBB and Better Homebrew Browser.

Source: [PSX-Place Utilities/Apps](https://www.psx-place.com/resources/categories/utilities-apps.35/).

## Homebrew update plugins — separate projects

### HomeBrewUpdate 1.6 — BMK-Studio / BenMitnicK

- Type: taiHEN user plugin, not a standalone VPK.
- Release asset: `HomebrewUpdate.suprx`, 231,714 bytes.
- SHA-256: `dd28b10904799be27c7cbe834d0f538a33a8d99440b9dfe82710e382424845c1`.
- Destination: `ur0:tai/HomebrewUpdate.suprx`.
- taiHEN section: `*main`.
- Global setting: `ux0:data/HomebrewUpdater/setting.ini`; `enabled=true` by default.
- Compatible applications must include `sce_sys/homebrew_update.ini`; this is not a universal updater for every VPK.
- Checks update metadata, displays release notes, downloads through the Vita download manager, supports pause/resume/cancel and interrupted-download recovery, and verifies VPK size, SHA-1, internal structure, application identity and announced version before installation.
- Release 1.6 is the latest published asset found in the upstream Releases API. The release includes a separate Developer Client ZIP; it is not the Vita plugin.
- AutoPlugin2 status: discovery only. The exact module hash is published, but the binary has not been imported into the repository bundle or tested on hardware.

Sources: [upstream repository](https://github.com/BMK-Studio/HomeBrewUpdate), [v1.6 release](https://github.com/BMK-Studio/HomeBrewUpdate/releases/tag/1.6).

### VitaHomebrewUpdate 1.0.1 — zm2283145

- Separate taiHEN plugin project and release history; do not merge it with BMK-Studio HomeBrewUpdate.
- Module: `vita-homebrew-update.suprx`.
- Destination: `ur0:tai/`.
- The publisher's install notes allow `*main`, `*ALL`, or a specific title-ID section according to the developer's instructions.
- AutoPlugin2 status: discovery only; package hash, full source and exact compatibility matrix still require verification.

Source: [Brewology v1.0.1 listing](https://store.brewology.com/vita/vitahomebrewupdate/).

## VitaUSBStream 1.4 — BMK-Studio / BenMitnicK

- Type: standalone VPK control application plus an automatically installed/updated taiHEN kernel plugin; do not list it as a bare plugin-only package.
- VPK: `VUSC00001-01.40-VitaUSBStream.vpk`; title ID `VUSC00001`; 763,315 bytes.
- SHA-256: `a4c95719e98e5cd9bb5cef8190c30d5c5c077dc2d7ee4567cc74c0ddd67c99c0`.
- Latest GitHub release located: tag `1.4` (2026-09-10). PSX-Place's older 1.10 listing does not represent the current upstream tag.
- Features: USB UVC video and UAC audio, OBS capture, screen-on/off modes, front/rear camera streaming, microphone capture, 44.1/48 kHz audio handling, automatic active audio-port detection and automatic USB recovery.
- Beta status: upstream README explicitly says beta and documents known audio issues.
- Migration: remove old UDCD-UVC audio-bridge configuration lines before installing. The plugin is based on UDCD-UVC but uses passive startup; USB is taken over only when streaming is requested, then previous USB services are restored when streaming stops. This improves coexistence but is not a guarantee against every plugin-specific conflict.
- Release 1.4 improves camera streaming, UI, PAF and installation/update detection for VitaUSBStream, HomebrewUpdate and HomebrewPatch.
- AutoPlugin2 status: discovery only. VPK asset and hash are identified but the binary has not been imported or installation/uninstallation tested.

Sources: [upstream README](https://github.com/BMK-Studio/VitaUSBStream), [v1.4 release](https://github.com/BMK-Studio/VitaUSBStream/releases/tag/1.4), [PSX-Place resource](https://psx-place.com/resources/vitausbstream.1759/).

## Full-suite managers and plugin-aware stores

### VitaForge 0.1.16 — josephinoo

- Type: native Rust homebrew catalogue, installer and plugin manager.
- Latest release found: v0.1.16, published 2026-11-30.
- VPK: `vitaforge.vpk`, title ID `VITAFORGE`, 6,948,453 bytes.
- SHA-256: `d93a051634fb23d54e01ac30f19ab49a49c0b48aeff38d96992aa3cd5ae7ce7a`.
- Installs homebrew, PSP/PS1 content and taiHEN plugins; plugin modules are registered with taiHEN.
- Plugin manager was introduced as **BETA** in v0.1.11: manage plugins from Settings → Plugins, enable/disable/reorder/remove, support global and per-title scopes, save/apply/import/export profiles, warn about dependencies, back up config.txt before edits, and restore the old module if a plugin update fails verification.
- The v0.1.16 release adds encrypted chat, safer app updates and UI/catalogue improvements. Its release notes say PSP/PS1 install target support is new and not yet hardware-verified.
- Safety: upstream specifically warns that the plugin manager is beta and recommends backing up `config.txt`. Do not equate its 2026-11-30 VPK release with a hardware test of every feature.
- AutoPlugin2 status: discovery only; VPK hash is recorded but the asset has not been imported or tested here.

Sources: [VitaForge repository](https://github.com/josephinoo/vitaForge), [v0.1.16 release](https://github.com/josephinoo/vitaForge/releases/tag/v0.1.16), [Brewology versions](https://store.brewology.com/vita/vitaforge/versions/).

### VitaTweakBox 3.1 — BenMitnicK / BMK-Studio

- Type: modified VitaShell-based standalone VPK with integrated plugin and theme managers.
- Latest upstream release found: 3.1 (2026-08-28); the PSX-Place/Brewology 3.0 listing is behind the GitHub release.
- VPK: `VTBX00001-03.10-VitaTweakBox.vpk`, title ID `VTBX00001`, 44,874,303 bytes.
- SHA-256: `d8a0a9aa1368b59bf69adcb3759553c421f83f5b164de066f07c3156f6b978e4`.
- Features: modified VitaShell, Plugin Manager, Theme Manager, file viewers, PDF/MOBI/AZW and archive book reader, AT9/AT3 music player, custom background music, HomebrewUpdate status integration and HomebrewPatch integration.
- v3.1 release notes specifically mention improved HomebrewUpdate and HomebrewPatch module version handling.
- AutoPlugin2 status: discovery only; VPK is 44.9 MB and has not been imported, hash-checked locally or tested for install/uninstall here.

Sources: [VitaTweakBox repository](https://github.com/BMK-Studio/VitaTweakBox), [v3.1 release](https://github.com/BMK-Studio/VitaTweakBox/releases/tag/3.1), [Brewology listing](https://store.brewology.com/vita/vitatweakbox/).

## Further PSX-Place discovery candidates

These entries surfaced in PSX-Place's current Vita resource categories and need individual source/package audits before automated installation:

- Apollo Save Tool 2.4.0 is the only additional standalone application candidate retained for evaluation. Other streaming, media, launcher and theme candidates are excluded from this AutoPlugin2 app-catalogue scope.
- VitaTweakBox 3.0 — all-in-one Vita toolbox VPK; app category, not plugin.
- Apollo Save Tool 2.4.0 — save-management VPK.
- Vita Plugins Manager / VITAPluginsManager — older per-title manager; keep separate from taiHEN plugin installation.

Source discovery: [PSX-Place resources](https://www.psx-place.com/resources/), [Utilities/Apps category](https://www.psx-place.com/resources/categories/utilities-apps.35/), [Vita prefix results](https://www.psx-place.com/resources/?prefix_id=6).

## Ergon — unresolved identity

The name "Ergon" did not resolve to a verifiable PS Vita application or repository in the current searches of Brewology, GameBrew, PSX-Place and GitHub. Do not create a speculative entry. Keep it as an unresolved search term until a link, developer name or screenshot identifies the intended project.

## AutoPlugin2 integration policy

The application registry must be a separate dataset from `plugins.lua`. Each app entry should record:

- Display name, author, app version, VPK filename, title ID, source/release URL and verified package hash.
- Type: standalone VPK, VPK installer for plugin, plugin companion/configurator, boot manager, browser/store, or legacy manager.
- Whether it installs taiHEN modules, and if so their exact filenames, destinations, sections and order.
- Required firmware, Ensō, PSTV/model restrictions, Unsafe Homebrew requirement and external dependencies.
- Whether it writes `config.txt`, `boot_config.txt`, storage databases or other system files.
- Backup/recovery behavior and known boot risks.
- Relationship to other catalogued apps/plugins (successor, alternative, companion, conflict, overlap).

Never classify an app VPK as a taiHEN plugin. Never mark an app installable from AutoPlugin2 until the exact release asset has been fetched, package hash verified and install/uninstall behavior tested. In particular, do not add COCKPIT or CBS Manager's VPK as if they were `.skprx`/ `.suprx` files.


## Newly confirmed VPK workflows and application entries

### NestFolder 1.0.3
Standalone LiveArea VPK (`nestfolder.vpk`, title ID `NESTF0001`); creates nested LiveArea folders. It is not a taiHEN plugin and has no AutoPlugin2 direct-plugin mode.

### Caffeine for Vita 1.0.1
Installer VPK (`CaffeineForVita.vpk`, title ID `CFNE00001`) installs `caffeine.suprx` and `caffeine.png` into `ur0:QuickMenuReborn/`. Requires QuickMenuReborn 2.5 in standalone mode; disable NoSleep to avoid overlapping sleep-prevention behavior. Future AutoPlugin2 entry must offer VPK-installer and direct-install choices only after the direct payload has been audited.

### FTP for Vita 1.0.0
Installer VPK (`FTPForVita.vpk`, title ID `FTPV00001`) installs `FTPForVita.suprx` and `ftp_for_vita.png` into `ur0:QuickMenuReborn/`. Requires QuickMenuReborn 2.5; conflicts with FTP Everywhere because both use TCP port 1337. Its installer supports removal. Future AutoPlugin2 direct mode must reproduce the installer's complete file and config behavior.

### Vitacompanion 1.11 — current release check
Brewology's current index reports 1.11 (paired `vitacompanion.suprx` + `vitacompanion_kernel.skprx`). Install/update both from the same release; kernel module under `*KERNEL`, user module under `*main`. Provides FTP on port 1337 and command listener on port 1338. This is a plugin distribution, not an installer VPK. Existing AutoPlugin2 bundled metadata/payload is v1.06, so do not mark it current until both v1.11 binaries are fetched, hash-verified and tested together.

Sources: [NestFolder](https://store.brewology.com/vita/nestfolder/), [Caffeine for Vita](https://store.brewology.com/vita/caffeine-for-vita/), [FTP for Vita](https://store.brewology.com/vita/ftp-for-vita/), [Vitacompanion](https://store.brewology.com/vita/vitacompanion/).


## EQVita 1.14.0 — system-wide equalizer

- Developer: shev0k; source: https://github.com/shev0k/EQVita
- Type: kernel plugin plus companion VPK; the VPK is the current live control and preset editor.
- Plugin module: `eq_speaker.skprx`, destination `ur0:tai/eq_speaker.skprx`, taiHEN section `*KERNEL`.
- Companion VPK: `EQVita.vpk`, title ID `EQSP00001`. The plugin and VPK must come from the same release/ABI.
- Data: `ur0:data/eqvita/`; three preset slots (`preset0.eqvp`–`preset2.eqvp`) and startup state (`boot.eqbs`).
- Features: system-wide 10-band equalizer for Vita speakers, wired headphones and Bluetooth; simple and advanced tuning, presets, HPF and headroom modes.
- AutoPlugin2 status: discovery only. The binary preset and boot-state structures have been source-audited, including magic/version/size fields and FNV-1a checksums, but no AutoPlugin2 parser/writer or payload integration exists yet.
- Companion policy: keep the VPK as the supported editor until AutoPlugin2 can safely read/write presets and boot state with validation, backups, rollback and read-back checks. The VPK is not optional yet; live tuning remains its responsibility.

Sources: [upstream README](https://github.com/shev0k/EQVita), [Brewology listing](https://store.brewology.com/vita/eqvita/), [shared format definitions](https://github.com/shev0k/EQVita/blob/main/common/eq_shared.h).

## Catalogue placement updates — iTLS-Enso and YAMT

iTLS-Enso and YAMT are represented in the regular plugin catalogue, not as separate standalone-app cards. Their installer bubbles are still required for the supported install/update/removal workflow; AutoPlugin2's entries are discovery/status-only until direct payload handling is audited.

### YAMT vs StorageMgr

YAMT and StorageMgr are alternative SD2Vita/storage drivers. AutoPlugin2's SD2Vita Storage Driver page checks for both and refuses to proceed if both are detected. If YAMT is present, use the official YAMT installer to remove it before switching to StorageMgr. YAMT's mount settings are managed in System Settings → Devices → Storage Devices. StorageMgr retains its own mount-point editor on the SD2Vita page and, when installed, gains a dedicated entry in Customize. Do not enable both drivers.


## Rich application catalogue and lifecycle controls

The Vita-side **Homebrew Apps & Managers** screen now uses compact app cards with a 38 px icon area on the left. It loads the installed LiveArea icon0.png when the app is present; if no icon is available, it draws a consistent built-in APP tile. Each row shows the application name, version and author. The selected card shows category, last-update date, firmware note, VPK filename and a longer description. Unknown dates remain explicitly marked as not verified rather than being guessed.

### App actions

- **Install** is exposed only when the registry contains a direct package URL and filename. Companion installers can declare a required plugin; the install action checks that the plugin is present first.
- **Reinstall** uses the same package and Vita promoter update path; the existing bubble is not deleted first.
- **Uninstall** uses the registered Title ID and asks for confirmation for standalone apps. If a VPK also installs or manages plugin/boot files, generic deletion is blocked until a complete cleanup procedure is audited, preventing orphaned modules or boot entries.
- Entries without a verified direct package remain discoverable and link to their upstream source/release instructions; they are not falsely advertised as one-tap installs.
- VitaDeploy 1.2.3 is registered with its official VitaDeploy.vpk GitHub release asset, Title ID SKGD3PL0Y, published SHA-256, exact package size and release date (2025-10-25). The VitaDeploy mshell build is intentionally not mixed with the standard VitaShell build.
- The VitaDeploy package installer checks the downloaded size when the ONElua file-size helper is available and checks SHA-256 when that helper is available. If this runtime has no SHA-256 helper, the UI explicitly warns that cryptographic verification is unavailable; it never claims that the digest was verified on-device.

### Companion applications

- Sharpscale Configurator — Title ID AKRK00005, VPK sharpscale_config.vpk, version 1.5.0; paired with Sharpscale.
- VitaGrafix Configurator — Title ID VGCF00001, version 3.0; paired with VitaGrafix. Its VPK remains source/discovery-only until a direct package asset is audited.
- VitaBrightEX LUT Editor — Title ID VBRIGHTTL, app release 1.3 / editor 4.2; paired with VitaBrightEX, not the legacy VitaBright plugin.
- EQVita remains discovery-only until its exact VPK/plugin pair and binary editor workflow are validated.

The plugin detail page displays the installed companion icon when the Title ID is known, or the bundled companion VPK icon when available. It also labels plugin category, VPK companion presence, extra configuration/data files and detected upstream updates. The plugin list shows compact VPK / DATA / UPDATE markers plus the catalogue category.


## HENkaku Control Center installers

The app catalogue now includes official HENkaku Offline Installer 1.0 (3.60 only), HENkaku Ensō Installer 1.1 (3.65 only), and YAMT Installer 4.0 (Ensō + 3.60/3.65 only). Each has a verified upstream VPK URL and expected package size. The HENkaku Control Center separately installs StorageMgr v3.2 from its official kernel-module release asset; StorageMgr is not a VPK app. Firmware and Ensō preconditions are checked before downloads.
