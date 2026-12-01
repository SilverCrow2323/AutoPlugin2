import copy
import json
import unittest
from pathlib import Path

from tools.validate_discovery import validate_registry

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = json.loads((ROOT / "docs" / "plugin-discovery.json").read_text(encoding="utf-8"))


class DiscoveryRegistryTests(unittest.TestCase):
    def test_checked_in_registry_is_valid(self):
        self.assertEqual(validate_registry(REGISTRY), [])

    def test_duplicate_ids_are_rejected(self):
        broken = copy.deepcopy(REGISTRY)
        broken["entries"].append(copy.deepcopy(broken["entries"][0]))
        self.assertTrue(any("duplicate id" in error for error in validate_registry(broken)))

    def test_discovery_entries_cannot_be_marked_installable(self):
        broken = copy.deepcopy(REGISTRY)
        broken["entries"][0]["installable_by_autoplugin2"] = True
        self.assertTrue(any("must not be installable" in error for error in validate_registry(broken)))

    def test_required_taihen_module_must_have_a_section(self):
        broken = copy.deepcopy(REGISTRY)
        broken["entries"][0]["config_sections"] = broken["entries"][0]["config_sections"][:-1]
        self.assertTrue(any("lack config sections" in error for error in validate_registry(broken)))

    def test_experimental_entry_requires_promotion_blockers(self):
        broken = copy.deepcopy(REGISTRY)
        entry = next(item for item in broken["entries"] if item["status"] == "experimental-unverified")
        entry["promotion_blockers"] = []
        self.assertTrue(any("needs promotion_blockers" in error for error in validate_registry(broken)))

    def test_community_source_cannot_carry_install_payloads(self):
        broken = copy.deepcopy(REGISTRY)
        entry = next(item for item in broken["entries"] if item["kind"] == "community_source")
        entry["vpk"] = {"filename": "fake.vpk"}
        self.assertTrue(any("must not masquerade" in error for error in validate_registry(broken)))


    def test_project_diva_plugins_are_region_scoped_and_not_installable(self):
        entries = {entry["id"]: entry for entry in REGISTRY["entries"]}
        for identifier in ("project-diva-f2nd-60fps", "project-diva-f-touch-emu"):
            entry = entries[identifier]
            self.assertEqual(entry["kind"], "taihen_plugin")
            self.assertFalse(entry["installable_by_autoplugin2"])
            self.assertTrue(entry["required_files"])
            self.assertTrue(entry["config_sections"])
            self.assertTrue(entry["promotion_blockers"])
        f2nd_sections = {item["section"] for item in entries["project-diva-f2nd-60fps"]["config_sections"]}
        self.assertEqual(f2nd_sections, {"PCSB00554", "PCSE00434", "PCSG00205"})
        touch_sections = {item["section"] for item in entries["project-diva-f-touch-emu"]["config_sections"]}
        self.assertEqual(touch_sections, {"PCSB00419", "PCSE00326", "PCSG00074", "MMFE21622"})

    def test_coldboot_candidate_stays_unverified_without_author_source(self):
        entry = next(item for item in REGISTRY["entries"] if item["id"] == "vita-coldboot-reset")
        self.assertEqual(entry["status"], "unverified")
        self.assertIsNone(entry["source"])
        self.assertIn("404", entry["reason"])
        self.assertFalse(entry["installable_by_autoplugin2"])

    def test_quick_menu_and_ftp_entries_are_not_duplicated_in_discovery(self):
        active = (ROOT / "AUTOPLUG2" / "plugins" / "plugins.lua").read_text(encoding="utf-8")
        self.assertIn('name = "(QuickMenuReborn) by Ibrahim778"', active)
        self.assertIn('name = "(QuickMenuReborn) QuickLauncher by Ibrahim778"', active)
        self.assertIn('name = "Quick Menu Plus by GrayJack (Original by cuevavirus)"', active)
        self.assertIn('name = "ftpeverywhere by teakhanirons"', active)
        discovery_ids = {entry["id"] for entry in REGISTRY["entries"]}
        self.assertNotIn("quicklauncher", discovery_ids)
        self.assertNotIn("quickmenureborn", discovery_ids)
        self.assertNotIn("ftpeverywhere", discovery_ids)

if __name__ == "__main__":
    unittest.main()
