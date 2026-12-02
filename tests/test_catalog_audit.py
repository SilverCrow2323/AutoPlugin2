import tempfile
import unittest
from pathlib import Path

from tools.validate_catalog import audit_catalog, extract_plugin_entries, parse_fields, strip_lua_comments


VALID = '''
plugins = {
  -- commented-out entries must not be audited:
  -- { name = "Disabled", id = "x.png", path = "disabled.skprx", section = "KERNEL", desc = "x", KEY = "X", version = "1" },
  { name = "First -- still text", id = "first.png", path = "first.skprx",
    section = "KERNEL", desc = LANGUAGE["FIRST"], KEY = "FIRST", version = "0001" },
  { name = "Variant", id = "variant.png", path = "shared.suprx",
    section = "main", desc = LANGUAGE["VARIANT"], KEY = "VARIANT", version = "0001",
    config = "variant.suprx" },
  { name = "Second variant", id = "second.png", path = "shared.suprx",
    section = "main", desc = LANGUAGE["SECOND"], KEY = "SECOND", version = "0002",
    config = "second.suprx" },
  { name = "Removal record", path = "old-plugin.suprx",
    desc = LANGUAGE["REMOVE"], KEY = "REMOVE", version = "0001", REMOVE = true },
}
'''


class CatalogAuditTests(unittest.TestCase):
    def test_comments_are_removed_without_changing_string_content(self):
        clean = strip_lua_comments('name = "keep -- this"; -- remove this\n--[[ block ]] value = 1')
        self.assertIn('"keep -- this"', clean)
        self.assertNotIn("remove this", clean)
        self.assertNotIn("block", clean)

    def test_only_active_table_entries_are_extracted(self):
        self.assertEqual(len(extract_plugin_entries(VALID)), 4)

    def test_shared_payload_is_warning_not_duplicate_failure(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / "first.skprx").write_bytes(b"fixture")
            (root / "shared.suprx").write_bytes(b"fixture")
            report = audit_catalog(VALID, root)
        self.assertEqual(report["errors"], [])
        self.assertEqual(report["entry_count"], 4)
        self.assertEqual(report["remove_only_count"], 1)
        self.assertIn("shared.suprx", report["shared_payloads"])

    def test_missing_local_payload_is_reported_as_warning(self):
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(VALID, Path(temp))
        self.assertTrue(any("not bundled locally" in item for item in report["warnings"]))
        self.assertEqual(report["errors"], [])

    def test_path_traversal_is_rejected(self):
        unsafe = VALID.replace("first.skprx", "../first.skprx")
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(unsafe, Path(temp))
        self.assertTrue(any("unsafe path" in item or "must name a supported plugin payload file" in item for item in report["errors"]))

    def test_windows_drive_paths_are_rejected(self):
        unsafe = VALID.replace("first.skprx", "C:/first.skprx")
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(unsafe, Path(temp))
        self.assertTrue(any("unsafe path" in item or "must name a supported plugin payload file" in item for item in report["errors"]))

    def test_missing_metadata_is_rejected_for_installable_entries(self):
        malformed = VALID.replace('KEY = "FIRST", version = "0001"', 'version = "0001"')
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(malformed, Path(temp))
        self.assertTrue(any("missing required fields" in item for item in report["errors"]))



    def test_dot_empty_and_control_path_components_are_rejected(self):
        for path in ("plugins/./first.skprx", "plugins//first.skprx",
                     "plugins/first.skprx/", "first\x01.skprx"):
            with self.subTest(path=path):
                unsafe = VALID.replace("first.skprx", path)
                with tempfile.TemporaryDirectory() as temp:
                    report = audit_catalog(unsafe, Path(temp))
                self.assertTrue(any("unsafe path" in item or "must name a supported plugin payload file" in item for item in report["errors"]))

    def test_case_only_payload_path_variants_are_rejected(self):
        unsafe = VALID.replace("shared.suprx", "FIRST.SKPRX")
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(unsafe, Path(temp))
        self.assertTrue(any("case-colliding payload path" in item for item in report["errors"]))


    def test_symlinked_payload_is_an_error_not_a_bundled_file(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            outside = root / "outside.skprx"
            outside.write_bytes(b"external payload")
            try:
                (root / "first.skprx").symlink_to(outside)
            except (OSError, NotImplementedError):
                self.skipTest("symlink creation is not supported on this runner")
            report = audit_catalog(VALID, root)
        self.assertTrue(any("payload traverses a symbolic link" in item for item in report["errors"]))

    def test_symlinked_payload_root_is_rejected(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            target = base / "target"
            target.mkdir()
            (target / "first.skprx").write_bytes(b"external payload")
            root = base / "payload-root"
            try:
                root.symlink_to(target, target_is_directory=True)
            except (OSError, NotImplementedError):
                self.skipTest("symlink creation is not supported on this runner")
            report = audit_catalog(VALID, root)
        self.assertTrue(any("payload traverses a symbolic link" in item for item in report["errors"]))

    def test_non_nfc_payload_path_is_rejected(self):
        unsafe = VALID.replace("first.skprx", "e\u0301.skprx")
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(unsafe, Path(temp))
        self.assertTrue(any("unsafe path" in item or "must name a supported plugin payload file" in item for item in report["errors"]))


    def test_all_plugin_payload_fields_require_a_supported_file_suffix(self):
        malformed_sources = (
            VALID.replace("first.skprx", "first.txt"),
            VALID.replace(
                'path = "first.skprx",',
                'path = "first.skprx", path2 = "settings.txt", section2 = "main",'
            ),
            VALID.replace(
                'path = "first.skprx",',
                'path = "first.skprx", path3 = "settings.txt", section3 = "NPXS10015",'
            ),
        )
        for source in malformed_sources:
            with self.subTest(source=source[:120]), tempfile.TemporaryDirectory() as temp:
                report = audit_catalog(source, Path(temp))
            self.assertTrue(any("must name a supported plugin payload file" in item
                                for item in report["errors"]))

    def test_path3_requires_a_third_taihen_section(self):
        malformed = VALID.replace(
            'path = "first.skprx",',
            'path = "first.skprx", path3 = "settings.suprx",'
        )
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(malformed, Path(temp))
        self.assertIn("entry 1: path3 requires section3", report["errors"])

    def test_section3_can_reuse_path2(self):
        valid_third_section = VALID.replace(
            'path = "first.skprx",',
            'path = "first.skprx", path2 = "settings.suprx", section2 = "main", section3 = "NPXS10015",'
        )
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(valid_third_section, Path(temp))
        self.assertNotIn("entry 1: section3 requires path2 or path3", report["errors"])

    def test_section3_without_an_extra_module_is_rejected(self):
        malformed = VALID.replace(
            'path = "first.skprx",',
            'path = "first.skprx", section3 = "NPXS10015",'
        )
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(malformed, Path(temp))
        self.assertIn("entry 1: section3 requires path2 or path3", report["errors"])

    def test_path3_is_checked_for_traversal(self):
        malformed = VALID.replace(
            'path = "first.skprx",',
            'path = "first.skprx", path3 = "../settings.suprx", section3 = "NPXS10015",'
        )
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(malformed, Path(temp))
        self.assertTrue(any("unsafe path" in item or "must name a supported plugin payload file" in item for item in report["errors"]))

    def test_duplicate_lua_fields_are_reported_instead_of_silently_overwriting(self):
        malformed = VALID.replace(
            'name = "First -- still text"',
            'name = "First -- still text", name = "Shadow"',
        )
        with tempfile.TemporaryDirectory() as temp:
            report = audit_catalog(malformed, Path(temp))
        self.assertTrue(any("duplicate Lua field: name" in item for item in report["errors"]))


    def test_nested_lua_table_keys_do_not_shadow_top_level_fields(self):
        fields = parse_fields(
            '{name = "Plugin", version = "1.0", config = { version = "nested" }}'
        )
        self.assertEqual(fields["version"], "1.0")
        self.assertIn("config", fields)



    def test_long_bracket_comments_with_arbitrary_equals_are_removed(self):
        source = '''plugins = {
          --[=[
          { name = "Disabled", id = "x.png", path = "disabled.skprx" }
          ]=]
          --[==[
          { name = "Also disabled", id = "y.png", path = "also.skprx" }
          ]==]
          { name = "Enabled", id = "z.png", path = "enabled.skprx" }
        }'''
        self.assertEqual(len(extract_plugin_entries(source)), 1)

    def test_long_bracket_comment_closes_only_on_matching_delimiter(self):
        source = """--[=[ hidden ]==] still hidden ]=]
visible = 1"""
        clean = strip_lua_comments(source)
        self.assertNotIn("still hidden", clean)
        self.assertIn("visible = 1", clean)

    def test_comment_markers_inside_lua_long_strings_are_preserved(self):
        source = 'value = [=[ -- this is literal text, not a comment ]=]'
        clean = strip_lua_comments(source)
        self.assertIn("-- this is literal text", clean)

    def test_unterminated_lua_long_comment_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "unterminated Lua long comment"):
            strip_lua_comments("--[=[ never closed")


if __name__ == "__main__":
    unittest.main()
