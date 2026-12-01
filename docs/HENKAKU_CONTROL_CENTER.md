# HENkaku Control Center

The former SD2Vita driver entry is now the **HENkaku Control Center**. It is the central status and maintenance page for firmware, HENkaku, Ensō, storage drivers and mount assignments.

## Dashboard sections

- **System Identity**: runtime target family, reported firmware version, Sysident plugin presence and a note when model/serial data is not exposed by the ONElua API. Serial numbers and Console IDs are not copied into AutoPlugin2.
- **HENkaku & Ensō Status**: firmware installed, active HENkaku/taiHEN session, Ensō boot configuration and the resulting environment label.
- **Storage & Mount Overview**: detected storage driver, current ux0:/uma0: source assignments when StorageMgr is active, and mounted-state checks for ux0:, uma0: and imc0:.
- **Control Center Actions**: firmware-appropriate exploit guide, offline installer, Ensō installer, YAMT installer, StorageMgr installer, VitaDeploy one-touch installation, mount configuration and the full app catalogue.

## Detection rules and limits

- AutoPlugin2 can report the firmware version through the existing ONElua `os.swversion()` call.
- HENkaku/taiHEN is marked active because the AutoPlugin2 homebrew process is currently running inside that environment. This is a runtime observation, not a guess based on a config line.
- Ensō is reported as detected when an Ensō boot configuration is found at `ur0:tai/boot_config.txt` or `vs0:tai/boot_config.txt`. If neither is found, the dashboard says not detected; it does not claim that Ensō was uninstalled.
- The current ONElua wrapper does not expose a documented model/serial API. If Sysident is installed, the dashboard points the user to Settings > System > System Information rather than fabricating a model or reading sensitive identifiers.
- Unsafe Homebrew status is not exposed by the current runtime and is explicitly shown as not queried.
- Storage partition presence is checked with `files.exists()` and `os.devinfo()`. The dashboard does not invent free-space figures or infer a device type from a mount name.

## Exploit guide routing

- Firmware 3.60 opens the official HENkaku website directly through ONElua `os.uri()`.
- Firmware 3.65 / 3.68 / 3.74 opens the h-encore guide directly through the Vita browser.
- Other firmware opens the main Vita Hacks Guide.
- The HENkaku Offline Installer VPK is offered only on 3.60.
- The registered Ensō VPK is the 3.65 installer and is offered only on 3.65.
- YAMT v4.0 is offered only on firmware 3.60/3.65 when an Ensō boot configuration is detected.

## Storage driver safety

StorageMgr, YAMT, gamesd, usbmc and sdgamesd are treated as mutually exclusive storage-driver choices. The dashboard blocks installation or mount editing if more than one driver is detected.

### StorageMgr

The StorageMgr action downloads the official v3.2 `storagemgr.skprx` release asset, checks the published file size, backs up existing module/config files, copies the module to `ur0:tai/`, adds its `*KERNEL` entry and writes taiHEN config through the existing transactional `tai.sync()` path. A reboot is required. The installer does not format storage or remove another driver.

### YAMT

YAMT remains installed through its official VPK installer because it modifies the Ensō boot configuration and exposes settings through Settings > Devices > Storage Devices. AutoPlugin2 does not duplicate that install/uninstall behavior. The user must remove the existing driver with its own supported uninstaller before switching.

### Mount configuration

- With StorageMgr active, a new mount-point-first editor presents ux0:, uma0:, imc0:, xmc0: and grw0: as rows, with source choices GCD (SD2Vita), MCD (Sony Memory Card), INT (internal storage), UMA (USB / PSVSD) or Not assigned. It enforces one source per mount and requires ux0: to have a source.
- With YAMT active, the dashboard directs the user to Settings > Devices > Storage Devices.
- With no supported driver, the dashboard offers StorageMgr installation or the YAMT installer where requirements are met.
- A mount edit must retain exactly one ux0: assignment; the existing StorageMgr editor validates duplicate mount targets.

## Installer registry entries

- HENkaku Offline Installer 1.0 — title ID `MLCL00002`, 409,671 bytes, firmware 3.60 only.
- HENkaku Ensō Installer 1.1 — title ID `MLCL00003`, 61,977 bytes, firmware 3.65 only.
- YAMT Installer 4.0 — title ID `SKGYAMT01`, 68,071 bytes, Ensō + firmware 3.60/3.65 required.
- StorageMgr v3.2 is a direct kernel-module installation, not a VPK application.

All installers are fetched from their upstream GitHub release assets. Package-size checks are not a substitute for cryptographic signature verification.

## Validation status

The dashboard and registry have been committed to `feature/definitive-plugin-hub`. They still require an on-device test for ONElua rendering, `os.uri()` browser handoff, download redirects, filesystem rollback and actual storage-driver behavior. No Ensō/YAMT installation or storage formatting is automated by this dashboard.


The dashboard now has a dedicated mount-point-first editor for StorageMgr. It writes the existing `storage_config.txt` format with a temporary file, readback verification, backup and recovery snapshot before asking for a reboot.

The Control Center also exposes a one-touch VitaDeploy installation action through the verified application registry entry.
