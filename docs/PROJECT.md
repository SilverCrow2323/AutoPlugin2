# AutoPlugin 2 — Project Definition

## Purpose
AutoPlugin 2 is a controller-friendly PS Vita and PlayStation TV application for discovering and managing the plugin payloads and related packages represented by its bundled Vita and PSP/Adrenaline catalogues.

## Scope and boundaries
- Manage catalogue-backed Vita taiHEN plugins and PSP/Adrenaline plug-ins using the paths and configuration conventions already implemented by the application.
- Preserve the distinction between a plugin loaded by taiHEN/Adrenaline, a companion resource (for example an RCO or configuration file), and a separately installable VPK application.
- Expose source, version, firmware/device notes, dependencies and known conflicts when these facts have been verified.
- Do not become a general system Settings replacement. The separate Rt:Settings Extended project owns the native Settings integration and its Rt Manager entry.
- Do not silently create taiHEN configuration files, reconstruct HENkaku, reorder kernel entries, delete unknown files, merge unrelated storage volumes or perform non-transactional writes.

## Users and use cases
PS Vita and PSTV owners use the application to inspect available plugins, install or update a selected component, and understand the files and configuration changes that an installation requires. PSP/Adrenaline entries remain a separate catalogue with their own game.txt, vsh.txt and directory rules.

## Targets
- Sony PS Vita and PlayStation TV.
- taiHEN plugin loading for Vita entries; Adrenaline plugin loading for PSP entries.
- Firmware compatibility is plugin-specific and must be recorded from the plugin's own source. A catalogue entry is not a universal compatibility guarantee.

## Main components
- Lua application UI and navigation under AUTOPLUG2/.
- Vita catalogue: AUTOPLUG2/plugins/plugins.lua.
- PSP/Adrenaline catalogue: AUTOPLUG2/plugins/plugins_psp.lua.
- Bundled payloads and companion files: AUTOPLUG2/resources/.
- Online update and download logic: AUTOPLUG2/git/ and related application modules.
- Optional standalone VPK downloads are not taiHEN plugin entries.

## Integration and upstream
The source credits TheHeroeGAC, Gdljjrod, DevDavisNunez and other collaborators in the application header. Plugin payloads and metadata refer to independent upstream projects. AutoPlugin 2 must preserve upstream author credits and each payload's own license; the application's license does not relicense bundled third-party binaries.

## Safety, accessibility and localization
- Never treat a valid checksum as proof of publisher identity.
- Show unresolved source, firmware, dependency or conflict information as unknown rather than guessing.
- Require explicit user intent for installation, removal and configuration changes.
- Preserve existing taiHEN configuration and provide preview, backup and rollback before any future editor writes.
- Keep navigation usable with physical controls and retain the existing translation system. New user-facing strings must be added to every maintained language or have a deliberate fallback.
- Do not log credentials, private tokens or sensitive device identifiers.

## Current verified state
The default branch contains Lua Vita and PSP catalogues, application resources, language files and a version marker. The active Vita catalogue includes entries with multiple files and shared payloads; a missing file in the local resource directory may be supplied by an online installer path and must be reported separately from a broken catalogue reference. The maintenance branch now adds a comment-aware Python catalogue audit, regression tests and a GitHub Actions workflow. The audit reports missing local payloads and shared-payload variants as warnings rather than assuming every active record maps to a bundled binary.

## Release direction
The next maintenance release should be gated by reproducible catalogue checks, reviewed source and compatibility metadata, and a successful Vita/PSTV installation test. No version number is assigned by this project note.
