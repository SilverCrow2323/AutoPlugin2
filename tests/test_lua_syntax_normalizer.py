import importlib.util
import unittest
from pathlib import Path

MODULE_PATH = Path(__file__).resolve().parents[1] / "tools" / "check-lua-syntax.py"
SPEC = importlib.util.spec_from_file_location("check_lua_syntax", MODULE_PATH)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC is not None and SPEC.loader is not None
SPEC.loader.exec_module(MODULE)
normalize_source = MODULE.normalize_source


class OneluaSyntaxNormalizationTests(unittest.TestCase):
    def test_not_equal_operator_is_normalized(self):
        self.assertEqual(normalize_source("if model != expected then\nend\n"),
                         "if model ~= expected then\nend\n")

    def test_member_and_index_compound_assignments_are_normalized(self):
        source = "stars.math[i].y+=stars.math[i].s\nstars.math[i].a-=1\n"
        expected = (
            "stars.math[i].y = stars.math[i].y + stars.math[i].s\n"
            "stars.math[i].a = stars.math[i].a - 1\n"
        )
        self.assertEqual(normalize_source(source), expected)

    def test_multiplication_and_modulo_compound_assignments_are_normalized(self):
        source = "state.count*=2\nstate.phase%=limit\n"
        expected = "state.count = state.count * 2\nstate.phase = state.phase % limit\n"
        self.assertEqual(normalize_source(source), expected)

    def test_comments_and_non_assignment_lines_remain_parseable(self):
        source = "-- x += y\nlocal label = 'a != b'\n"
        normalized = normalize_source(source)
        self.assertTrue(normalized.startswith("-- x += y\n"))
        self.assertIn("local label = 'a ~= b'", normalized)


if __name__ == "__main__":
    unittest.main()
