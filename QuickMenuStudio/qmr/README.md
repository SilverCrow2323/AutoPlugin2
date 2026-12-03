# QuickMenu Studio — QuickMenuReborn companion

This is the userland companion module for QuickMenuReborn. It is isolated from AutoPlugin II/NX and uses VitaSDK plus the public QuickMenuReborn widget NIDs.

## Current implementation

- Registers a QuickMenuReborn separator and the Quick Menu Studio panel.
- Shows taiHEN plugin-path count and config size.
- Creates a backup of `ur0:tai/config.txt`.
- Restores the saved backup using a temporary file and rollback rename.
- Shows a reboot notice after restoring the taiHEN config.
- Unregisters all widgets and the separator on module unload.

## Build

Use the VitaSDK toolchain:

```sh
cmake -S . -B build -DCMAKE_TOOLCHAIN_FILE="$VITASDK/share/vita.toolchain.cmake" -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

The generated module is `build/quickmenu_studio_qmr.suprx`.

## Important limitations

The current Quick Menu module does not yet toggle arbitrary plugins, enumerate game metadata or calculate partition free space. It currently provides configuration backup/restore and a plugin-path count. The Settings companion and the QuickMenuReborn module are separate SUPRX components; real-device validation is still required before installation on a daily-use Vita.
