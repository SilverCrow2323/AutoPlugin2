# Active Lua Catalogue Field Integrity

The catalog audit parses active `plugins = { ... }` records without executing Lua. Each record must now contain each parsed field at most once. Duplicate keys are reported as entry errors instead of allowing the later value to silently overwrite the earlier one in the audit representation.

This matters for fields that determine the plugin identity, install path, section, configuration file and update metadata. A duplicate path or ID can otherwise make a human review and the parser disagree about the effective entry.

The regression uses an active record with two `name` fields and requires a structured audit error. The audit remains a static parser: it does not execute Lua, install a plugin, or prove that a catalog entry works on a particular firmware.
