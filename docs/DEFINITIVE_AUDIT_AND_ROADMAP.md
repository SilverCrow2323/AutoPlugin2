# AutoPlugin II Definitive — Repository Audit & Roadmap

Audit date: 2026-12-01  
Repository: `SilverCrow2323/AutoPlugin2`  
Working branch: `feature/definitive-plugin-hub`  
Audited base: `03c638f3edd740cc586aa46388183f4b4a4598a5`  
Upstream: `ONElua/AutoPlugin2`

## 1. Executive assessment

The fork is a clean starting point, not yet a distinct implementation: its `master` currently points to the exact same commit as upstream (`03c638f3edd740cc586aa46388183f4b4a4598a5`; compare result: identical, 0 commits ahead/behind). The base is AutoPlugin II 2.20 and already includes useful upstream work such as three-section plugin installation/removal, ioplus dependent checks, optional README display, and temporary-file verification before writing tai config.

The right strategy is an evolutionary refactor with compatibility preserved, not a rewrite. Keep the existing Lua/ONElua runtime and installation knowledge; introduce structured plugin metadata, a proper feature-category layer, a unified plugin detail experience, a central settings registry, and a safer state/configuration manager.

## 2. Verified repository inventory

- Recursive repository tree: 453 entries.
- Bundled Vita catalogue: 165 selectable rows.
- Bundled PSP/Adrenaline catalogue: 11 selectable rows.
- Catalogue entries are not the same as unique plugin binaries: variants and multi-section plugins must remain distinct where their behavior differs.
- Screenshot directory: 62 image files.
- Catalogue image identifiers: 155 unique identifiers; 93 do not currently have an exact matching file in `screenshots/`.
- Existing source modules include installer, online catalogue, plugin information, taiHEN parser/writer, uninstall manager, PSP/Adrenaline manager, settings, language and extras modules.
- No repository test suite or CI workflow is present in the audited tree.
- The current detail screen already shows a screenshot when its image loads, description, installed-file/section information and CRC/version status. README is fetched online and opened in a separate dialog with Triangle; it is not an integrated tabbed document view.
- The plugin detail module contains a commented-out customization dispatcher. Current settings/customization are therefore fragmented rather than driven by a shared capability registry.

## 3. Current limitations against the requested product

### Catalogue and discovery
1. The installer catalogues are primarily alphabetically sorted. KERNEL, main, ALL and title-ID sections are installation targets, not useful user-facing functional categories.
2. Plugin binaries bundled under `resources/plugins/` are not necessarily active catalogue entries. A binary's presence must not silently imply support.
3. No structured distinction consistently separates kernel plugins, user plugins, companion VPKs, helper libraries, configuration files, services and optional add-ons.
4. Plugin variants, firmware ranges, hardware restrictions, dependencies and mutually exclusive implementations need first-class metadata rather than scattered special cases.

### Detail / documentation / screenshots
1. `info.lua` fetches the README when opening the information screen and displays it only after Triangle in a modal dialog.
2. Screenshot loading is conditional on `obj.id`; failed downloads leave the detail panel without a useful visual fallback.
3. The audit found 93 missing exact screenshot matches for the current 155 unique image identifiers.
4. README, short description, requirements, install paths, configuration instructions, known issues and compatibility evidence are not presented as one consistent information model.
5. The detail screen should work offline after catalogue data and documentation have been cached.

### Configuration and plugin lifecycle
1. The current plugin manager is fundamentally an uninstall manager. It does not provide a proper enable/disable state while retaining installed binaries and metadata.
2. Installed plugin discovery is based on tai sections and bridge matching. This is useful, but it does not yet provide a complete lifecycle view for installed, disabled, missing-file, orphaned-file, outdated and partially installed components.
3. Dependency/conflict behavior is spread through path-specific conditional logic in installer and manager modules. It is difficult to audit and easy for new entries to bypass.
4. Companion VPK installation, plugin installation and extra-file copying need a single transaction/preview model with explicit user consent for companion apps.

### taiHEN safety findings requiring priority work
1. `tai.parse()` removes duplicate/empty entries from the array being traversed with a numeric loop. Mutating the array while incrementing the loop index can skip the next entry and makes parsing/repair fragile.
2. `tai.load()` merges alternate config files and then deletes the source files. This is destructive behavior and should become a previewed, backed-up, verified migration with explicit confirmation.
3. `tai.sync()` creates `.bak` only if one does not already exist. That can leave a stale backup after later successful changes.
4. `tai.sync()` verifies the temporary file but then writes the destination directly and does not read back/verify the final destination. It also does not use a rotating pre-change snapshot for each mutation.
5. `tai.hasHenkakuVariant()` returns true if it finds HENkaku in any one of the critical sections; its name and current use can be mistaken for validation that all required system sections are healthy.
6. Callers need to handle a failed write explicitly. A successful return from a UI action must not be inferred merely because `tai.sync()` was called.

These are audit findings from source inspection, not claims that every one has caused a field failure. They should be addressed before adding more configuration features.

## 4. Target product architecture

### A. Home / dashboard
- Search all plugins by name, feature, author, binary, tag or capability.
- Show installed/enabled/disabled/missing/outdated states.
- Show device/firmware context and outstanding warnings.
- Shortcuts to Browse, Installed, Settings, Profiles, Diagnostics and Backups.

### B. Functional categories
Initial proposed categories:
1. System & Compatibility
2. Storage & Filesystems
3. Performance & CPU
4. Graphics & Display
5. Audio
6. Bluetooth & Controllers
7. Input, Remapping & Accessibility
8. Wi-Fi & Networking
9. USB, Streaming & Capture
10. LiveArea & Shell
11. Quick Menu & Overlays
12. Cheats & Game Modifications
13. Screenshots, Recording & Monitoring
14. PSP / Adrenaline
15. Developer & Troubleshooting

A plugin may belong to more than one category. Categories describe what the user wants to do; taiHEN sections describe where the plugin is loaded. Keep those concepts separate.

### C. Unified plugin detail screen
Every catalogue entry should open the same detail experience:
- Overview: plain-language purpose and feature summary.
- Screenshot: actual screenshot of the plugin in use, with multiple images where useful.
- Features: what it changes and what it does not change.
- Requirements: firmware, hardware, dependencies, companion VPK, storage and configuration paths.
- Compatibility: known-good, known-bad, unverified combinations and evidence source.
- README: formatted, searchable/scrollable documentation, cached for offline use.
- Configuration: launch the appropriate built-in editor when supported.
- Actions: install/update, enable/disable, uninstall, backup/restore and inspect files.

A screenshot is a required catalogue asset for a supported entry. If no authentic screenshot is available, show an explicitly labelled designed illustration/placeholder; never invent a screenshot or present a promotional image as proof of in-app behavior.

### D. Central Settings Studio
Create a single Settings Studio that discovers all configurable installed plugins, including plugins that also ship a companion VPK. Our editor should be the primary configuration UI where technically possible.

Each settings adapter declares:
- plugin ID and supported versions;
- config file(s) and format;
- editable fields, types, defaults and validation;
- firmware/hardware constraints;
- whether a companion VPK is optional or required for a separate capability;
- read/write/backup/restore behavior;
- whether a setting requires taiHEN reload, app restart or full reboot.

Do not pretend every plugin is configurable. Plugins without a documented configuration interface should show an accurate read-only information page. Companion apps remain installable only after explicit confirmation; our editor does not remove a companion's unique functions.

### E. Installed plugin manager
- Enable/disable without deleting plugin binaries.
- Uninstall with dependent-plugin analysis.
- Detect missing binaries, orphaned binaries, duplicate/alternative implementations and incomplete multi-file installs.
- Show exact taiHEN section and load path for every installed item.
- Preview changes before writing.
- Restore a previous snapshot and inspect change history.

Disabled entries should use a reversible, explicit representation understood by our parser; do not silently comment/uncomment arbitrary user text or discard formatting.

### F. Safety / compatibility engine
Metadata model should include:
`id`, `name`, `author`, `description`, `categories`, `tags`, `paths[]`, `sections[]`, `firmware`, `hardware`, `requires[]`, `conflicts[]`, `coexists_with[]`, `companion_vpk`, `config_adapter`, `screenshots[]`, `readme`, `source`, `evidence_level`, `status`.

Use severity levels:
- BLOCKER: documented hard incompatibility or impossible dependency.
- WARNING: credible risk, resource overlap, uncertain compatibility.
- INFO: optional component or operational note.

Never infer safety from the fact that a plugin is listed or bundled.

## 5. Recommended implementation milestones

### Milestone 1 — Safety foundation
- Fix parser mutation behavior and add fixture-based parser tests.
- Replace destructive config merge with backup + diff + confirmation + verified migration.
- Implement per-change rotating backups, final write verification and error propagation.
- Add a tai config validator for duplicate entries, malformed sections, missing paths, disabled entries and required HENkaku placements.
- Add host-side tests and CI.

### Milestone 2 — Structured catalogue
- Convert existing 165 Vita + 11 PSP rows to a structured registry without losing selectable variants.
- Add feature categories, dependencies, conflicts, firmware/hardware, files, companion apps, README/source and evidence metadata.
- Scan bundled resources against registry to identify unlisted candidates, stale files, duplicates and missing payloads.
- Keep unverified candidates separate from supported entries until reviewed.

### Milestone 3 — Detail and visual documentation
- Redesign plugin information as tabs/panels.
- Cache README and metadata with network/offline states.
- Build a screenshot inventory and capture workflow; prioritize missing assets by most-used and most-risky plugins.
- Add image fallbacks with explicit labels.

### Milestone 4 — Installed lifecycle manager
- Add enable/disable, restore, uninstall and missing/orphan detection.
- Add transaction preview and dependency impact display.
- Handle multi-path plugins and companion components as one logical installation.

### Milestone 5 — Settings Studio
- Build a generic configuration adapter API.
- Migrate existing customizers into adapters.
- Implement editors for high-value plugins first (reVita, PSVshellPlus, VitaGrafix, QuickMenuPlus, Wi-Fi/storage/audio tools where their formats permit).
- Support backup, validation, reset-to-default and import/export.

### Milestone 6 — Release hardening
- Full regression matrix for firmware 3.60/3.65 and supported device variants.
- Validate install/uninstall/enable/disable/rollback and interrupted writes.
- Build VPK, inspect package contents and publish release notes with known limitations.
- Hardware testing remains a separate required gate; CI success is not Vita hardware validation.

## 6. Working rules

- Preserve upstream attribution and licensing; inspect the upstream license before redistributing modified assets or binaries.
- Do not replace upstream binaries with rebuilt or repackaged copies unless their source, version and checksum are verified.
- Keep the original user config untouched until the user previews and confirms a specific change.
- Do not automatically install companion VPKs.
- Do not label a plugin safe/compatible without evidence.
- Every milestone must produce a usable, reviewable artifact and tests; documentation alone is not considered feature completion.
