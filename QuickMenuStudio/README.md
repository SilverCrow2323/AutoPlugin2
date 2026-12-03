# QuickMenu Studio

QuickMenu Studio is a standalone PS Vita project that adds a Settings page and a QuickMenuReborn companion plugin. It is developed on the `quickmenu-studio` branch and does not modify AutoPlugin II/NX source files or its existing VPK targets.

## Target deliverables

- `quickmenu-studio-settings.suprx`: Settings > System > QuickMenu Studio page.
- `quickmenu-studio-qmr.suprx`: QuickMenuReborn widgets and actions.
- `QuickMenuStudio.vpk`: installer and configuration assets (only after the two modules are buildable and validated).

## Planned modules

- Plugin Manager: enumerate taiHEN plugin entries, stage enable/disable changes, validate paths, and apply on reboot.
- Quick Menu Organizer: manage QuickMenuReborn entries, ordering, visibility, labels, and icon assignments.
- Element Creator: app shortcuts, toggles, sliders, action buttons, and separators.
- Game Info: active title ID, title name, app version and available process metadata.
- Storage Monitor: free/total bytes for ux0, uma0, ur0 and imc0; installed app/game and plugin counts.
- Config Recovery: timestamped backups of ur0:tai/config.txt, validation and guarded restore.
- Video Control: optional adapters for VitaGrafix and Sharpscale, gated by plugin detection and supported configuration keys.
- Wave Control: detection and management of the installed Wave plugin; only expose settings actually supported by its installed version.
- Equalizer: adapter for EQVita, with explicit version/ABI detection. EQVita's kernel plugin is not a QuickMenuReborn widget and must be controlled through a safe userland bridge or its supported configuration interface.
- Profiles, icon import, diagnostics and backup/restore.

## Important implementation constraints

QuickMenuReborn explicitly supports user plugins/widgets, not kernel plugins. Kernel plugin state changes therefore must be staged in taiHEN config and require a reboot. The QMR companion must never attempt to call kernel-only functionality directly.

The Settings page follows the Settings extension pattern used by Engram (hooking Settings module load and extending the System settings XML). This requires matching PAF headers and firmware-aware validation. A successful compile alone is not proof that the page is safe on hardware.

## Build status

This branch is the clean project workspace and technical baseline. No installable VPK or SUPRX is claimed by this commit. Release artifacts will only be published after VitaSDK compilation, module/package inspection, CI checks, and real-device validation.