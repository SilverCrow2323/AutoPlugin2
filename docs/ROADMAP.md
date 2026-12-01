# AutoPlugin 2 — Roadmap

This roadmap separates catalogue integrity from installation safety and physical-device validation.

## M0 — Existing application baseline
- [x] Lua application shell and localized menu.
- [x] Separate Vita and PSP/Adrenaline catalogues.
- [x] Bundled resources and online update/download modules.
- [ ] Produce a reproducible baseline build from the current source tree.

## M1 — Catalogue integrity gate
- [ ] Parse active Vita catalogue entries while ignoring Lua comments and quoted strings.
- [ ] Validate required metadata and reject unsafe relative payload paths.
- [ ] Detect exact duplicate entries without rejecting intentional shared-payload variants.
- [ ] Report bundled payload coverage separately from remotely supplied payloads.
- [ ] Run unit tests and the audit in GitHub Actions.

Acceptance: the audit completes deterministically on a clean checkout, reports all active entries, fails on malformed metadata, path traversal and exact duplicates, and does not misclassify intentionally shared payloads as duplicate installations.

## M2 — Evidence-backed component registry
- [ ] Keep taiHEN/Adrenaline plugins separate from standalone VPK applications and plugin managers.
- [ ] Record verified upstream URL, author, license, firmware range, required files, settings, dependencies and conflicts.
- [ ] Add explicit REQUIRED / OPTIONAL and EXPERIMENTAL / UNVERIFIED status only when supported by source evidence.
- [ ] Review candidate sources including Tweaks/Plugins, COCKPIT, Ergon, Custom Boot Splash Manager, Better Homebrew Browser and PSX-Place.
- [ ] Keep unverified or conflicting entries visible as warnings, not silently enabled defaults.

Acceptance: every promoted entry has a traceable source and file manifest; duplicate aliases and mutually exclusive storage/controller/display components are identified; unknown values remain unknown.

## M3 — Safe installation and configuration
- [ ] Add a dry-run plan showing destination files, taiHEN section, companion VPKs and required settings.
- [ ] Add dependency and conflict inspection before installation.
- [ ] Add verified backup and rollback for configuration changes.
- [ ] Preserve user ordering and unknown lines in config.txt.
- [ ] Make install/update/removal transactional and fail closed on ambiguous paths.

Acceptance: interrupted operations leave the prior configuration recoverable; no automatic kernel reordering, config creation or deletion of unowned files.

## M4 — Device verification and release
- [ ] Run host-side catalogue and package tests.
- [ ] Verify VPK installation and plugin loading on PS Vita and PSTV separately.
- [ ] Record firmware, storage layout, plugin combinations and rollback results.
- [ ] Publish a release only after license notices, changelog, package contents and device evidence are reviewed.

## Test matrix
- Automated: parser, metadata, path safety, duplicate identity and resource coverage.
- Manual: menu navigation, localization, install preview and update prompts.
- Hardware: VPK install, taiHEN/Adrenaline load, reboot, conflict combinations and rollback on Vita/PSTV.
