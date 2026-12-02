# AutoPlugin 2 — Evidence-backed Plugin and Companion Discovery

**Registry state:** discovery-only. None of the records below is installable by AutoPlugin 2. No third-party VPK or plugin binary has been copied into this repository.

## Classification rules

- taiHEN plugin: one or more .skprx / .suprx payloads with explicit config.txt sections.
- VPK utility: a standalone application; it is not a plugin entry.
- VPK installer + Settings plugin: the VPK installs or manages a separate .suprx companion.
- Legacy/replaced: do not recommend as the current implementation.
- Source-only / unverified: discovery lead, not an install candidate.

docs/plugin-discovery.json is the machine-readable source for versions, firmware evidence, required and optional files, settings sections, dependencies, VPK companions, blockers and provenance. The validator rejects records marked installable.

## Findings

### Turbo Storage — upstream candidate, not synced

- Upstream latest-release API: v0.4.0, published 2026-11-05; MIT.
- Required modules: storageturbo_kernel.skprx, storageturbo.suprx, and the separate storageturbo_settings.suprx Settings page.
- taiHEN sections: *KERNEL, *main, and *NPXS10015.
- Optional: storageturbo_qm.suprx in the QuickMenuReborn folder; it is not a config.txt line and is not a VPK.
- Settings page: Settings → System → Turbo Storage.
- Firmware evidence: PCH-1000 / 3.60 tested; PCH-1100 / 3.65 reported working. Other listed firmware versions are not yet console-tested.
- Current AutoPlugin 2 state: the old v0.3.0 entry is commented out. The local bundle has the kernel and user modules but lacks the v0.4.0 Settings module and optional QuickMenuReborn module. Keep it disabled.

### Wi-Fi Turbo — active old mirror, upstream newer

- Upstream latest-release API: v0.7.2, published 2026-11-14; MIT.
- Required modules: wifiturbo_kernel.skprx, wifiturbo.suprx, wifiturbo_settings.suprx.
- taiHEN sections: *KERNEL, *main, and *NPXS10015.
- Optional: wifiturbo_qm.suprx in ux0:QuickMenuReborn/ when present, otherwise ur0:QuickMenuReborn/; no taiHEN line is added for this module.
- Firmware evidence: 3.60, 3.65 and 3.68 tested; other versions in the supported 3.60–3.74 range are not yet tested.
- Security: Developer mode is off by default. When enabled, TCP port 1339 is unauthenticated; use only on a trusted LAN.
- Current AutoPlugin 2 state: active catalogue metadata is v0.7.0. The local bundle has the three required taiHEN modules but not the optional QuickMenuReborn module. Do not change the active version/CRC metadata until all mirrored files are refreshed and verified.

### COCKPIT — standalone VPK utility

- v1.04, published 2026-11-10; MIT.
- VPK: cockpit-v01.04-b172.vpk.
- Not a plugin and does not add its own line to config.txt; it stages edits to existing entries and maintains original/session/undo snapshots.
- The developer's reported hardware run is build b166 on a PS Vita 1000 with 3.65 permanent Ensō. PSTV is unsupported. The default build needs Unsafe Homebrew enabled for the uma0: capacity read.
- Keep as a separate VPK utility; do not put it in the taiHEN plugin list.

### Tweaks/Plugins Installer — VPK plus Settings plugin

- v1.1, published 2026-11-19; MIT.
- VPK: tweaks_installer.vpk; companion plugin: tweaks.suprx, listed first under *NPXS10015.
- The VPK installs/updates/removes the Settings plugin. It can toggle Settings pages and taiHEN config lines; installation/update requires a reboot.
- This is not a standalone taiHEN plugin entry.

### Better Homebrew Browser — experimental/version discrepancy

- Official GitHub latest-release API returned V1.45 (2025-03-23).
- Brewology lists v1.46 (2026-11-02) as an open beta and explicitly labels the build untested.
- The app browses CBPS-DB and VitaDB and supports background downloads. The listing says it checks for iTLS-Enso and vita_tls_fixer on startup.
- Known caveats include background downloads ending when an enlarged-memory game is opened and possible boot crashes.
- Keep v1.46 marked experimental/unverified. Do not present it as a stable official GitHub release.

### Boot splash: retire CBS-Manager, track vita-bootanim

- GameBrew marks CBS-Manager v3.1 obsolete and recommends vita-bootanim instead.
- vita-bootanim is version 1.1, last updated 2021-06-21; 3.65 is tested and Ensō 3.60–3.73 is the expected range.
- User-supplied boot.rcf is limited to 108 MiB. Holding L at boot skips a faulty animation.
- Do not confuse the retired CBS-Manager app with AutoPlugin 2's separate custom_boot_splash.skprx plugin entry.

### PSX-Place and Ergon

- PSX-Place is a community discovery source with separate taiHEN plugin and Vita utility categories. Every candidate still needs an author-controlled source and release artifact before promotion.
- Ergon remains unverified. No exact PS Vita project/source was found; unrelated projects with the same name were excluded.


### Project DIVA F2nd 60 FPS patch-er — game-specific taiHEN plugin

- Official source: https://github.com/Pucas01/Project-Diva-F2nd-60FPS-patcher; GPL-3.0.
- Release 1.0.0 was published 2026-11-24. The upstream release asset is f2nd60fps.suprx (5,931 bytes; SHA-256 recorded in the machine-readable registry).
- Supported builds are EU 1.00 (PCSB00554), US 1.00 (PCSE00434) and JP 1.01 (PCSG00205). The plugin belongs under the matching game title-ID section, not *ALL by default.
- L + R + SELECT toggles 60/30 FPS. Upstream recommends overclocking for stable 60 FPS; this is not a required plugin dependency.
- The upstream README does not state a tested Vita model/firmware. Keep discovery-only until the payload is mirrored, region-aware config preview is reviewed and hardware tests are recorded.

### Project DIVA f rear-touch swipe emulator

- Official source: https://github.com/counter185/pjdf-touch-emu; release 1.0 from 2024-02-08.
- Payload: divaf-touch-emu.suprx. The upstream README documents PCSB00419 (EU), PCSE00326 (US), PCSG00074 (JP) and MMFE21622 (MegaMix f Edition).
- It maps analog-stick movements to rear-touch swipes. In-game, set Other → Options → Scratch Target to Rear Touch Pad or Both.
- Upstream reports testing on Vita 1000 and PSTV, but does not state firmware versions. The repository does not declare a license and the release asset has no published SHA-256 in the GitHub API response.
- Keep discovery-only until license, payload digest, regional sections and input-plugin conflicts are reviewed.

### coldboot_reset — unverified source, not installable

- Brewology lists v1.0.0 (module v1.2), published 2026-11-20, with SHA-256 3261074a2aabbffdb4e7ddf7b55e6f0f56796163967ecc62cceee42ee5a57b38 for coldboot_reset.skprx.
- The listing describes a single automatic cold reset after a genuine power-on, with bypass controls and a log file. These are third-party listing claims, not independently verified hardware results.
- The listing's upstream GitHub source link currently returns 404. Author-controlled source and license are therefore unresolved. Keep this record explicitly unverified and do not mirror or install it until the source and binary are independently authenticated.

### Quick Menu and connectivity cross-check

- QuickMenuReborn and QuickLauncher are already separate active catalogue records; QuickLauncher is an add-on using the QuickMenuReborn framework, not a second copy of the framework.
- Quick Menu Plus is also already present as a distinct menu-enhancement plugin.
- ftpeverywhere is already present in the active catalogue and provides a background FTP service; it is not a Quick Menu widget.
- No authoritative Vita project named exactly "Connect Everywhere" was identified in this pass. Do not alias that name to ftpeverywhere or QuickMenuReborn without an exact source URL.

## AutoPlugin 2 integration findings

The active installer already supports a third payload path and a third taiHEN section during a fresh install. The online updater did not download or copy path3, so a plugin with a Settings module could receive only its first two modules during an online update. The updater now handles the third module for both new catalogue downloads and existing-plugin updates, and restores the section3 entry when missing.

The catalogue audit now treats path3 and section3 as part of entry identity and rejects an incomplete third-section contract. The optional QuickMenuReborn file still needs a dedicated non-taiHEN destination workflow; it is deliberately not auto-installed.

## Promotion gate

Before a discovery record can enter the active Lua catalogue:

1. Verify the author-controlled release and license.
2. Mirror every required payload without publishing a new release or importing unreviewed binaries.
3. Record and validate exact hashes/CRC values for each mirrored file.
4. Verify every taiHEN section and optional companion destination.
5. Check dependencies, conflicts, firmware and model evidence.
6. Add host regression coverage and obtain separate Vita/PSTV hardware evidence where applicable.
7. Update the active catalogue version only after the complete bundle is synchronized.

No version bump or release is implied by this discovery register.
