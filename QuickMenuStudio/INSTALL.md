# Manual alpha installation (source milestone)

**Do not install until both SUPRX modules have a successful VitaSDK build and have been tested on hardware.**

1. Back up `ur0:tai/config.txt`.
2. Copy `quickmenu_studio_settings.suprx` to `ur0:tai/`.
3. Add the Settings extension path under both Settings title sections:
   ```ini
   *NPXS10015
   ur0:tai/quickmenu_studio_settings.suprx
   *NPXS10016
   ur0:tai/quickmenu_studio_settings.suprx
   ```
4. Copy `quickmenu_studio_qmr.suprx` to `ur0:QuickMenuReborn/`.
5. Confirm QuickMenuReborn itself is installed and already working.
6. Reboot.

Do not replace your existing taiHEN config with a sample file. Merge only the two Settings lines into the existing sections; preserve all other plugin entries and their order.

The Settings page is under **Settings > System > QuickMenu Studio**. The QMR companion currently shows plugin-path count, creates a backup at `ur0:data/quickmenu-studio/config.txt.bak`, and can restore it while preserving a pre-restore copy. A reboot is needed after restoring taiHEN configuration.

This alpha does not yet include plugin-by-plugin toggles, game session details, free-space figures, a menu layout editor, Wave/VitaGrafix/Sharpscale adapters, EQVita live controls, or a VPK installer.
