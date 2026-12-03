# QuickMenu Studio

QuickMenu Studio is an independent PS Vita plugin project. It adds a Settings extension and a QuickMenuReborn companion. It is developed on `quickmenu-studio` and does not modify AutoPlugin II/NX source files or existing VPK targets.

## Source milestone implemented

- Settings extension source for **Settings > System > QuickMenu Studio**, with a master enable switch.
- QuickMenuReborn companion source registering a panel with plugin-path count and config size.
- Manual backup of `ur0:tai/config.txt`.
- Two-step-confirmed restore of the saved backup, with a pre-restore copy and rollback rename.
- Reboot notice after restoring taiHEN configuration.
- VitaSDK CMake projects for both SUPRX modules.

## Not implemented yet

- Plugin-by-plugin enable/disable and reordering.
- Full Quick Menu Organizer and user-created elements.
- Game session metadata and storage free-space statistics.
- VitaGrafix, Sharpscale and PSP2WPP/Wave controls.
- EQVita live equalizer controls.
- VPK installer, icon editor and profiles.

## Build and validation status

The first CI attempt failed at link time because the QMR target linked a non-existent `SceKernel_stub`. The CMake projects have since been corrected to use the available VitaSDK stub dependencies. A successful build of the corrected commit has **not yet been verified**. No installable VPK or validated SUPRX is being claimed.

Even after a successful CI build, the Settings hook and QuickMenuReborn widget lifecycle must be tested on a PS Vita before daily-use installation. Do not manually install this source milestone yet.
