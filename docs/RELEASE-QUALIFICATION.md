# AutoPlugin 2 — Release Qualification

## Product boundary

AutoPlugin 2 is a PS Vita/PSTV plugin manager. Vita taiHEN plugins, PSP/Adrenaline plugins, companion resources, standalone VPK utilities and discovery-only leads are distinct item types. A discovery record is not an installable package.

The application must preserve existing taiHEN/Adrenaline configuration, require explicit user intent for install/remove, and use transactional backup/rollback for any future configuration editor.

## Automated acceptance

- Active Lua catalogue parsing is comment/string aware and validates required fields, identities and payload paths.
- Bundled payload paths reject traversal, case-collisions, symlinks and non-regular files.
- Discovery registry is strictly marked discovery-only; every entry is a JSON object and none is installable by AutoPlugin2.
- Source URLs are valid HTTPS without credentials or Unicode controls.
- Plugin-specific dependencies, firmware evidence, companion files and configuration sections are explicit.
- Catalogue and discovery audit workflows pass.

## Vita/PSTV acceptance

Record console model, firmware, taiHEN/Adrenaline versions, storage layout and exact application build. Verify discovery, detail view, preview, install, update, removal, backup and rollback. Test PSP and Vita plugin paths separately. No host catalogue test proves that a plugin loads correctly on hardware.

## Promotion blockers

- Missing author-controlled source or license.
- Missing or unverified asset digest.
- Unknown firmware/device evidence.
- Incomplete multi-file plugin/Settings/QuickMenu companion set.
- A discovery-only entry being promoted to installable without a separate reviewed payload and transaction.
- No physical Vita/PSTV installation evidence.

## Target

Target: maintenance VPK for the existing AutoPlugin 2 application, version unchanged until a release owner approves a bump. Do not bundle discovery-only binaries or publish a new VPK from this branch.
