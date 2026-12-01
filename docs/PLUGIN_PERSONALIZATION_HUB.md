# Plugin Personalization Hub

## Product rule

The existing PS Vita **Customize** menu is the single entry point for plugin settings that AutoPlugin2 can genuinely edit.

Include a plugin only when its adjustable values are stored in a file that AutoPlugin2 can safely read, validate, back up and write. Supported formats may include INI, TXT, JSON and documented binary formats with a fully verified schema and checksum.

Exclude plugins whose only configuration interface is a dedicated page inside PS Vita system Settings. Those remain installable/catalogued plugins, but do not appear in this hub. **Wi-Fi Turbo is excluded** because its controls live in Settings → Network → Wi-Fi Turbo.

## Companion application policy

A companion VPK is optional when AutoPlugin2 provides equivalent, validated editing of the same persistent settings. The detail screen should offer the companion as an optional convenience, never as a prerequisite for those edits.

Do not mark every VPK optional indiscriminately. If the VPK is part of the plugin's runtime feature or is the only supported way to communicate live settings to a running plugin, retain that dependency until AutoPlugin2 implements a safe equivalent. Distinguish optional configuration UI, runtime companion/required service, and standalone app.

## UI and behavior

Reuse the existing **Customize** menu in menu_personalize.lua; expand it into a list of installed, file-configurable plugins. Do not create a second competing menu.

Each editor must provide current values and documented ranges, exact file paths and format, validation, backup/restore/reset, preservation of comments and unknown keys where possible, atomic write/read-back verification and rollback, and explicit apply/reload/reboot requirements. Show companion VPKs as optional only after equivalent editing is implemented.

No decorative controls: every setting shown must write the correct underlying file or call a verified plugin API. Do not expose native system Settings pages as though AutoPlugin2 controls them.

## Audited candidates

### psp2wpp — custom LiveArea wave

- Upstream: https://github.com/Princess-of-Sleeping/psp2wpp, v1.1.4.
- Plugin: psp2wpp.suprx under *main.
- Primary text configuration: ux0:data/waveparam.txt.
- Binary fallback: ux0:data/waveparam.bin; text takes precedence when present.
- Alternate multi-wave / non-Enso workflow: ux0:data/waveparams/0.txt through 30.txt. The current AutoPlugin2 row already provisions 0.txt in this directory.
- Grammar is structured text: type blocks and set_value <parameter> <value> directives, with comments. Upstream samples document RGBA float colors in the 0.0–1.0 range and rotation values from -1.0 to 1.0; many other values are 0.0–1.0, with some larger values. The complete parameter catalogue and per-field limits must be parsed from upstream sample/list files before creating typed controls.
- The upstream sample covers these blocks: Select, Material, PointLightSphere, Fog1, Fog0, Sky, FFTWave, WaveInstance and WaveRenderer. Examples demonstrate why a universal 0–1 clamp is wrong: specular_power is 68.75, density.d is 10.0, sun_power is 21.56, wind_dir is about -π, and uv_rotate is 221.79. RGBA color channels are the documented 0.0–1.0 case; other fields need field-specific metadata.
- The upstream color/list.txt enumerates 31 named color templates. This can later feed preset selection, but those names are not parameter bounds.
- The initial editor should preserve comments and unknown directives and validate numeric syntax; do not assume every parameter has the same range.
- Apply/reload: reboot is the documented installation path; text can be reloaded with the upstream reload helper, then the user must visit a non-custom wave page to refresh the shader parameter cache. AutoPlugin2 must not claim live reload unless it implements and verifies that operation.
- Companion status: external PC remote configurator is optional; AutoPlugin2 should become the primary text-parameter editor. No companion VPK is required for basic text editing.

### EQVita — system-wide equalizer

- Upstream: https://github.com/shev0k/EQVita, current app/plugin ABI 1.14.0.
- Plugin module: eq_speaker.skprx under *KERNEL.
- Companion VPK title ID: EQSP00001. Upstream install requires plugin and VPK from the same release; the VPK currently supplies live tuning, preset management, route hints, themes and logs.
- Persistent data directory: ur0:data/eqvita/.
- Presets: preset0.eqvp, preset1.eqvp, preset2.eqvp. Startup state: boot.eqbs. These are binary, versioned structures with magic values, fixed sizes and FNV-1a checksums; they are not plain text.
- Verified control model in upstream common/eq_shared.h: enable, speaker-only mode, HPF, headroom mode (Safe/Loud/Raw), preamp, and ten frequency bands at 31, 62, 125, 250, 500, 1000, 2000, 4000, 8000 and 16000 Hz. Preamp and each band are clamped to ±12000 mdB. The upstream app provides simple bass/mids/treble/preamp and advanced per-band editing.
- AutoPlugin2 can offer direct editing only after implementing and testing the exact little-endian structures, ABI compatibility, file-size checks, checksum calculation, backup/atomic replacement and read-back validation. Boot state must remain consistent with the active preset; do not write one and leave the other stale.
- Companion policy: the VPK becomes optional only after AutoPlugin2 can edit preset slots and boot state safely. Until then, retain it as the supported live editor and do not claim that AutoPlugin2 already replaces it. If the plugin requires the VPK for its live control interface, retain that runtime dependency until a direct plugin-control bridge exists.
- Reboot/apply: boot state is read during plugin startup; changes made only to persistent boot state require reboot to guarantee application. A live API bridge is a separate feature and must be verified.

### Explicit exclusions

- Wi-Fi Turbo: controls are exposed through Vita Settings → Network → Wi-Fi Turbo. It is not part of this file-based hub.
- Any other plugin whose only settings live in the system Settings app is excluded, even if its settings page is installed by a third module.

## Existing file-config candidates to audit

The current catalogue already declares or provisions files for VitaBright (vitabright_lut.txt), TransparentImpose (trimpose.txt), Custom Warning (custom_warning.txt), and psp2wpp (waveparam.txt and waveparams/0.txt), plus other plugin-specific files and companion-managed formats. Each must be audited individually before appearing as an editable card. Metadata alone is not proof of a usable schema.

CPU Tweaks (cpu_tweaks.ini) remains a candidate, but its exact upstream INI keys, types and bounds must be extracted before controls are added. Preserve unknown keys and the user's existing file.

## Implementation stages

1. Inventory installed plugins whose settings are file-backed; exclude native Settings-only plugins.
2. Add per-plugin schema definitions, parser/serializer, ranges, defaults, path resolution and apply requirements.
3. Build safe file I/O, backup, reset, atomic save, verification and rollback.
4. Implement psp2wpp and the already documented text/INI candidates first; add EQVita only after binary-format tests.
5. Mark companion VPKs optional only when the corresponding AutoPlugin2 editor is complete and equivalent.
6. Add host tests for parsers/serializers and failure paths, then hardware tests for plugin behavior and apply/reload semantics.

## Verification boundary

This document records upstream source research and implementation requirements. It does not claim that the unified editor, psp2wpp editor or EQVita binary editor is already implemented. Existing Customize entries remain legacy per-plugin utilities until migrated into the shared editor framework.

## User interface language and contextual help

- The first implementation language is English. Additional translations are a later milestone.
- Labels must be human-readable, not raw variable names or unexplained abbreviations. Internal parameter identifiers remain attached to controls only for file serialization and diagnostics.
- Every editor/detail screen that exposes adjustments provides **GUIDE & ABOUT** on Triangle. This is a contextual overlay written by the AutoPlugin2 project, explaining what each setting changes, safe ranges, recommended starting points, save/apply behavior, recovery and known risks.
- Help text must be authored from verified source behavior. If a parameter's meaning or safe range is not established, do not expose it as a friendly slider yet; show it as advanced/undocumented or leave it out.
- Wave guide examples: “Surface Colour”, “Surface Shine”, “Fog Colour”, “Fog Depth”, “Sky Colour”, “Light Direction”, “Wave Shape” and “Camera Movement”. These labels are presentation names; the editor still maps each control to its verified upstream key. Never apply a generic 0–1 range to all Wave values.



## Graphics and display companion entries

Customize now surfaces installed VitaGrafix, Sharpscale and VitaBright companion workflows:

- VitaGrafix — Game Profiles: routes the user to the VitaGrafix Configurator and documents ux0:data/VitaGrafix/config.txt, MAIN defaults and per-game overrides.
- Sharpscale — Display Settings: routes the user to the Sharpscale Configurator (Title ID AKRK00005) and explains its live scaling controls.
- VitaBright — LUT Editor: routes the user to the legacy VitaBright LUT editor and warns against applying OLED LUT data to LCD hardware.
- VitaBrightEX — Display Filters: shown only when the VitaBrightEX configuration marker is detected; it remains separate from legacy VitaBright.

These Customize entries are companion launch guides, not claims that AutoPlugin2 has implemented the companion's runtime controls or a direct file editor. A future native editor must validate the exact file format, preserve unknown values, back up before writes and provide read-back/rollback before replacing the companion app.
