# AutoPlugin2 — definitive hub implementation notes

## Status labels
- **EXPERIMENTAL**: explicitly marked test/beta/alpha or declared experimental in catalogue metadata; distinct from Legacy.
- **LEGACY**: explicitly reviewed as obsolete, unmaintained, superseded, or historical. Never infer this label from age alone.
- **Companion VPK**: metadata must say REQUIRED or OPTIONAL. If evidence is incomplete, display STATUS NOT VERIFIED.
- **Dependencies**: distinguish required runtime dependencies from optional helper plugins and companion applications.
- **Conflicts**: list direct conflicts and mutually exclusive variants; block unsafe combinations before editing config.txt.

## Config Time Machine
The Vita app now has a Config Time Machine / Recovery screen. Managed config writes create automatic snapshots; users can save named recovery profiles and restore a selected snapshot/profile. Restore validates the candidate, creates a pre-restore snapshot, stages the file, verifies the final write, and puts the previous content back if verification fails.

Storage:
- `ux0:data/AUTOPLUGIN2/recovery/snapshots/`
- `ux0:data/AUTOPLUGIN2/recovery/profiles/`

## taiHEN config safety
Managed writes stage and verify a temporary file, verify the final destination, and restore the previous bytes if final verification fails. Alternate config files are deleted only after a successful merge write. Snapshot history replaces reliance on a permanent one-time .bak.

## VPK builder
Run `tools/build-vpk.sh` from repository root in an environment with VitaSDK's `vita-pack-vpk`. It validates `eboot.bin` and `sce_sys/param.sfo`, stages all application files, and writes the package under `build/`.

## Remaining catalogue work
The UI reads explicit metadata fields (`experimental`, `status="legacy"`, `legacy_warning`, `companion_required`, `dependencies`, `conflicts`). Mandatory/optional labels must not be populated until the plugin's own documentation or maintainer confirms the requirement. The full row-by-row catalogue and companion audit remains in progress.

## Verification boundary
These are source-level changes. VitaSDK build and on-device testing are still required to confirm package output, ONElua behavior, and taiHEN restore behavior on hardware.
