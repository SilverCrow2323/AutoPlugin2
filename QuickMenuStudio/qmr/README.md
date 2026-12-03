# QuickMenu Studio — QuickMenuReborn companion

This is the userland companion module for QuickMenuReborn. It is intentionally isolated from AutoPlugin II/NX.

## Current implementation

- Registers a QuickMenuReborn separator and five text widgets.
- Registers an OnLoad callback and updates the panel when the menu opens.
- Unregisters all widgets and the separator on module unload.
- Does not write taiHEN configuration, change plugin state, or modify other plugins.

## Build requirements

The upstream QuickMenuReborn sample uses Vita Development Suite (VDS) and the SCE PSP2 SDK import library for QuickMenuReborn. Build this module with the same SDK/toolchain generation as the installed QuickMenuReborn release. Do not substitute the generic VitaSDK toolchain unless the matching QMR import stubs have been generated and verified.

## Installation target

The resulting SUPRX belongs in:

`ur0:tai/QuickMenuStudio/`

The QuickMenuReborn plugin configuration must load it using the exact syntax/path supported by the installed QuickMenuReborn version.

## Planned follow-up

Dynamic storage/game information, staged taiHEN plugin changes, custom entries and the Settings extension are not implemented in this initial module. Those require separate tested service and Settings components.
