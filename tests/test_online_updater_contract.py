import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UPDATER = ROOT / "AUTOPLUG2" / "scripts" / "psvita" / "plugins_online.lua"


class OnlineUpdaterContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = UPDATER.read_text(encoding="utf-8")

    def test_existing_plugin_update_downloads_path3(self):
        self.assertIn("Online_Plugins[j].path3", self.source)
        self.assertIn("tmpdir..Online_Plugins[j].path3", self.source)

    def test_new_plugin_downloads_path3(self):
        self.assertIn("Online_Plugins[i].path3", self.source)
        self.assertIn("tmpdir..Online_Plugins[i].path3", self.source)

    def test_existing_update_copies_path3_and_restores_section3(self):
        self.assertIn("tb_cop[i].path3", self.source)
        self.assertIn("tb_cop[i].section3", self.source)
        self.assertIn("tai.find(tb_cop[i].section3", self.source)
        self.assertIn("tai.put(tb_cop[i].section3", self.source)


if __name__ == "__main__":
    unittest.main()
