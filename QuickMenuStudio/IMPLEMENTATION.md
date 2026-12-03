# QuickMenu Studio — implementation notes

## Current source modules

- `qmr/`: QuickMenuReborn companion SUPRX. It registers a small management panel and implements a guarded taiHEN config backup/restore flow. Restore keeps a pre-restore copy and rollback path; reboot is required for taiHEN changes.
- `settings/`: Settings extension SUPRX. It uses the Engram-style Settings XML / registry hook pattern to add Settings > System > QuickMenu Studio and stores the companion enabled state in a marker file.

## Installation layout (manual alpha)

- Settings extension: load under both `*NPXS10015` and `*NPXS10016` in `ur0:tai/config.txt`.
- QuickMenuReborn companion: copy `quickmenu_studio_qmr.suprx` into `ur0:QuickMenuReborn/`.
- QuickMenuReborn itself must already be installed and working.
- Keep a copy of `ur0:tai/config.txt` before editing it.

## Scope of this source milestone

This is an early source milestone, not a feature-complete release. The QMR companion currently provides config status, plugin-path counting, backup and guarded restore. The Settings page currently provides the master enable switch and project information. Plugin inventory/activation, full menu organizer and custom element editor, game-session metadata, filesystem free-space stats, Wave/VitaGrafix/Sharpscale adapters and live EQVita controls remain to be implemented and hardware-tested.

Do not install these modules on a primary Vita until CI compilation and target-device tests pass. No VPK is produced by these source projects yet.
