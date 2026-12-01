# AutoPlugin 2 — Roadmap

This roadmap separates catalogue integrity from installation safety and physical-device validation.

## M0 — Existing application baseline
- [x] Lua application shell and localized menu.
- [x] Separate Vita and PSP/Adrenaline catalogues.
- [x] Bundled resources and online update/download modules.
- [ ] Produce a reproducible baseline build from the current source tree.

## M1 — Catalogue integrity gate
- [x] Parse active Vita catalogue entries while ignoring Lua comments and quoted strings.
- [x] Validate required metadata and reject unsafe relative payload paths.
- [x] Detect exact duplicate entries without rejecting intentional shared-payload variants.
- [x] Report bundled payload coverage separately from remotely supplied payloads.
- [x] Run unit tests and the audit in GitHub Actions.

Acceptance: the audit completes deterministically on a clean checkout, reports all active entries, fails on malformed metadata, path traversal and exact duplicates, and does not misclassify intentionally shared payloads as duplicate installations.

## M1 verification

- GitHub Actions run [#46673003370](https://github.com/SilverCrow2323/AutoPlugin2/actions/runs/46673003370) passed both the Python regression suite and the live catalogue audit.
- The parser scanned 147 active Vita table entries. Six records are removal-only entries and are validated with their own required-field set.
- Missing local payloads and shared payload groups remain warnings for manual source/bundle review; they are not treated as automatic proof of a broken plugin.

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

## 2026-12-01 — portable payload path identity

- [x] Reject empty, repeated-separator, dot, parent and trailing path components before platform path normalization.
- [x] Reject control/format/surrogate characters in active plugin payload paths.
- [x] Detect case-only payload path collisions while preserving exact shared-payload variants as review warnings.
- [x] Add host regressions for ambiguous path components and case-folded collisions.
- [ ] Continue evidence-backed upstream/firmware/dependency review; this static audit does not install plugins or prove Vita/PSTV compatibility.


## 2026-12-01 — bundled plugin payload provenance

- [x] Inspect payload references with lstat-based checks and reject symlinked roots, parent components and payload files.
- [x] Reject non-NFC payload path spellings and non-regular payload objects.
- [x] Add host regressions for file symlinks, root symlinks and decomposed Unicode paths.
- [ ] Verify each bundled binary's upstream source, license and version independently; a local regular file is not proof of publisher authenticity.
