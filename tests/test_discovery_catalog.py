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


if __name__ == "__main__":
    unittest.main()
