# QuickMenu Studio — technical architecture

## Process split

### Settings extension
- Runs in Settings process contexts (NPXS10015 and NPXS10016).
- Adds a System settings page using the Engram-style Settings XML / registry hook pattern.
- Reads and writes a private QuickMenu Studio configuration store.
- Performs file operations through a dedicated service layer; Settings UI must not perform long scans on the PAF callback thread.

### QuickMenuReborn companion
- Userland SUPRX loaded from `ur0:QuickMenuReborn/`.
- Registers widgets through the public QuickMenuReborn API.
- Owns the live Quick Menu controls and displays state supplied by the shared config/service layer.
- Must unregister all widgets, textures and separators on unload.

## State and reboot model

All plugin toggles use a two-state model:
- **Active now**: what is currently present in the loaded taiHEN configuration.
- **Pending**: the desired state saved for the next boot.

The UI must clearly distinguish pending changes and expose a reboot action only after the user confirms. Before writing config:
1. Create a timestamped backup.
2. Parse and validate sections and plugin paths.
3. Write a temporary file.
4. Re-read and validate the temporary file.
5. Replace the active config only after validation.
6. Keep the prior backup available for one-touch recovery.

Never silently remove unknown sections, comments, or unrelated plugin entries.

## Plugin catalog

- Parse taiHEN sections without assuming a fixed plugin count.
- Distinguish kernel entries from title-specific user plugins.
- Preserve section order and comments when possible.
- Detect missing paths, duplicate entries and conflicting paths.
- Do not toggle mandatory storage/boot dependencies without an explicit warning and confirmation.
- Do not claim a plugin is runtime-disabled merely because its config line is staged for the next boot.

## QuickMenuReborn element model

Each user element has a stable ID, type, label, icon path, order, enabled flag and type-specific payload.

Initial types:
- app shortcut (validated title ID and app existence);
- toggle (only for a documented userland API or a supported config-backed feature);
- slider (bounded values, persistence callback);
- action button (allowlisted operation);
- separator / label.

Arbitrary shell command execution is out of scope.

## Integrations

### VitaGrafix / Sharpscale / Wave
Detection must identify installed plugin paths and versions where possible. Each adapter must use only documented configuration keys or a verified IPC interface. Unknown versions are shown as detected but unsupported; no speculative config writes.

### EQVita
EQVita is a separate kernel plugin plus companion VPK. QuickMenuReborn cannot call kernel plugin APIs. Integration requires a verified userland interface to EQVita's app/plugin state or a version-matched file protocol. Until verified, the QMR item can show detection/status and open EQVita, but must not claim live band control.

## Diagnostics
- report plugin counts by taiHEN section;
- report storage values from filesystem statvfs;
- report installed applications by valid app metadata rather than directory count alone;
- report game/session data only where SceAppMgr provides it;
- record errors without exposing sensitive data.

## Validation gates
1. Host-side parser and config transaction tests.
2. VitaSDK build of both SUPRX modules.
3. VPK structure, title ID and file integrity checks.
4. QMR widget registration/unregistration smoke test.
5. Settings page load test on target firmware.
6. Reboot and recovery tests with a backed-up config.
7. Hardware tests on PS Vita 1000 / 3.65 Ensō.
