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
