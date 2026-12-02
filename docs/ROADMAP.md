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
- [x] Keep taiHEN/Adrenaline plugins separate from standalone VPK applications and plugin managers.
- [x] Record verified upstream URL, author, license, firmware range, required files, settings, dependencies and conflicts where the source provides them.
- [x] Add explicit REQUIRED / OPTIONAL and EXPERIMENTAL / UNVERIFIED status only when supported by source evidence.
- [x] Review candidate sources including Tweaks/Plugins, COCKPIT, Ergon, Custom Boot Splash Manager, Better Homebrew Browser and PSX-Place.
- [x] Keep unverified or conflicting entries visible as warnings, not silently enabled defaults.

Acceptance: every promoted entry has a traceable source and file manifest; duplicate aliases and mutually exclusive storage/controller/display components are identified; unknown values remain unknown. Discovery records are not automatically promoted into the active installer catalogue.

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


## 2026-12-01 — third-module online update contract

- [x] Download the optional third taiHEN payload (path3) when refreshing an existing plugin.
- [x] Download path3 for newly discovered online plugin entries.
- [x] Copy the third module during an existing-plugin update and restore its section3 entry when absent.
- [x] Include path3 and section3 in catalogue identity and validate their relationship.
- [x] Add host-side static regressions for both online download paths and the third-section install contract.
- [ ] Await the updated GitHub Actions run; no Vita hardware validation is claimed.

## 2026-12-01 — discovery registry

- [x] Add a structured, source-linked registry for Turbo Storage, Wi-Fi Turbo, COCKPIT, Tweaks/Plugins Installer, Better Homebrew Browser, vita-bootanim, CBS-Manager, PSX-Place and the unresolved Ergon name.
- [x] Record upstream versions, firmware evidence, required/optional modules, taiHEN sections, VPK companions, known risks and promotion blockers.
- [x] Keep all records non-installable; no third-party binaries were imported.
- [x] Add a deterministic validator and unit tests for provenance, status and component contracts.
- [ ] Promote only after payload mirrors, checksums and hardware evidence are complete.


## 2026-12-01 — game-specific plugin and cold-boot discovery

- [x] Add a source-backed, non-installable Project DIVA F2nd 60 FPS record with exact regional title IDs, official GPL-3.0 release asset and SHA-256.
- [x] Add a separate Project DIVA f rear-touch emulator record with regional title IDs and explicit license/checksum gaps.
- [x] Record coldboot_reset as unverified: Brewology provides a digest, but the linked upstream GitHub source currently returns 404.
- [x] Cross-check QuickMenuReborn, QuickLauncher, Quick Menu Plus and ftpeverywhere against the active Lua catalogue; avoid duplicate entries and keep Connect Everywhere unresolved until an exact source is supplied.
- [ ] Promote no new payload until source/license, binary digest, config preview, localization and Vita/PSTV hardware gates are complete.


## 2026-12-02 — plugin payload suffix enforcement

- [x] Require every non-empty `path`, `path2` and `path3` catalogue field to identify a supported plugin payload type (`.skprx`, `.suprx`, `.prx` or `.vpk`).
- [x] Add regression coverage for unsupported suffixes in primary, secondary and third taiHEN payload fields.
- [x] Keep catalogue auditing discovery-only: this change validates metadata and does not promote or install any payload.
- [ ] Review upstream licensing and checksums before promoting any discovery record into the installable catalogue; validate on a physical Vita before release.


## 2026-12-02 — Discovery registry URL trust boundary

- [x] Reject malformed HTTPS source URLs, missing hosts, embedded credentials, invalid ports, whitespace and Unicode control/format characters.
- [x] Require an actual integer schema version; JSON booleans no longer pass as version 1.
- [x] Add host unit tests for accepted HTTPS origins and rejected URL/schema edge cases.
- [ ] Keep discovery records non-installable until each source, license, binary digest and Vita/PSTV compatibility is independently verified.


## 2026-12-02 — Lua long-bracket comment handling

- [x] Recognize Lua long-comment delimiters with arbitrary equals counts instead of treating long comments as line comments.
- [x] Preserve comment-like text inside Lua long-bracket strings and quoted strings while stripping comments.
- [x] Reject unterminated long comments/strings during the static audit rather than silently scanning their contents.
- [x] Add regression cases for mixed delimiter levels, mismatched closing delimiters and comment-like string contents.
- [ ] The audit remains a bounded catalogue reader, not a complete Lua parser; validate syntax and plugin behavior separately on the Vita/PSTV target.


## 2026-12-02 — bounded discovery registry parsing

- [x] Reject duplicate JSON object keys before interpreting the non-installable discovery registry.
- [x] Require a regular non-symlink registry file, valid UTF-8 object root and a 1 MiB input ceiling.
- [x] Bound discovery records to 256 and add regressions for duplicate keys, invalid roots, oversized files and entry overflow.
- [ ] Continue source/license and firmware review; the registry remains discovery-only and no plugin installation is enabled.
