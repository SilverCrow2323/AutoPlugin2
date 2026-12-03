# QuickMenu Studio — verified integration notes

## PSP2WPP (Wave)

The target is **psp2wpp by Princess of Sleeping**, not a generic animated-wave addon.

Verified behavior:
- Plugin: `psp2wpp.suprx`, loaded under taiHEN `*main`.
- Text configuration: `ux0:data/waveparam.txt`; when present it takes precedence over `waveparam.bin`.
- Multi-wave text presets: `ux0:data/waveparams/0.txt` through numbered files (the plugin enumerates slots 0–30).
- The official reload helper opens the named semaphore `psp2wpp_sema`, signals it, then closes the helper app. The plugin reload thread reads the text file and refreshes the current wave.

QuickMenu Studio adapter design:
1. Detect `psp2wpp.suprx` in the active `*main` config section.
2. Detect whether `ux0:data/waveparam.txt` exists; if absent, explain that the plugin is using the binary preset and text editing is unavailable until a text file is installed.
3. Back up the text file before the first edit.
4. Parse the file by `type` section; never replace a duplicate key in the wrong section.
5. Expose only controls with known ranges. The RGB channels in the `Material` section are normalized floats (0.0–1.0); other fields need individually verified ranges.
6. Reload by signaling `psp2wpp_sema` after a successful atomic write.
7. Keep a restore action for the previous text file.

## EQVita

The target is **EQVita 1.14.0**. Its shared ABI declares:
- `EqSetControl(const eq_control_t *)`
- `EqGetStatus(eq_status_t *)`
- `EqDrainDiagnostics(eq_diag_snapshot_t *)`
- `EqGetVersion(eq_version_t *)`

The userland export library is named `EqSpeakerForUser` and is marked as a syscall library in EQVita's `plugin/exports.yml`. It is therefore not necessary to invent a kernel-to-userland bridge. QuickMenu Studio must link an import stub generated against the exact EQVita export metadata and check the returned ABI/version before exposing live controls.

The ABI control object has 10 bands (31 Hz through 16 kHz), preamp in millidecibels, enabled state, speaker-only mode, HPF and route hint. A compatible adapter can expose:
- master enable;
- preamp;
- 10 band sliders with a bounded ±12 dB range;
- HPF and output scope;
- live status and bypass reason.

If the plugin is missing or the ABI does not match, the EQ page must show detection/status only and must not call the exports.

## Sharpscale

Sharpscale is a kernel plugin plus its own configuration app. Its documented modes include Original, Integer, Real and Fitted, PS1 aspect ratios Pixel/4:3/16:9, Point/Bilinear filtering and framebuffer unlock. The configuration app applies changes immediately without closing the foreground app or rebooting. QuickMenu Studio should integrate only through a verified config interface or a supported launch path; it must not write guessed keys.

## VitaGrafix

VitaGrafix is a per-title graphics configuration plugin. The adapter must detect its installed version and use the exact config syntax supported by that version. It should show the active title ID and only expose that title's available settings; it must not assume one global setting applies to every game.

## Safety rule

All adapter writes are transactional: backup first, write temporary file, validate the result, replace only the intended file, and keep a one-action restore. Unknown plugin versions are read-only.
