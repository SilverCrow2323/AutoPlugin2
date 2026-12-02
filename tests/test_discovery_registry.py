import unittest

from tools.validate_discovery import validate_registry


def _document(url="https://example.test/plugins/source"):
    return {
        "schema_version": 1,
        "registry_kind": "discovery-only",
        "entries": [{
            "id": "sample-source",
            "kind": "community_source",
            "status": "discovery-only",
            "installable_by_autoplugin2": False,
            "source": {"url": url},
        }],
    }


class DiscoveryRegistryUrlTests(unittest.TestCase):
    def test_accepts_well_formed_https_source(self):
        self.assertEqual(validate_registry(_document("https://example.test:8443/source")), [])

    def test_rejects_malformed_or_credential_bearing_source_urls(self):
        control_url = "https://example.test/source" + chr(10)
        format_url = "https://example.test/" + chr(0x202e)
        for url in (
            "https://",
            "https:///missing-host",
            "https://user:secret@example.test/source",
            "https://example.test:99999/source",
            "https://bad host/source",
            control_url,
            format_url,
        ):
            with self.subTest(url=url):
                errors = validate_registry(_document(url))
                self.assertTrue(any("well-formed HTTPS" in error for error in errors))

    def test_non_object_registry_entries_are_reported_without_crashing(self):
        for entry in ("not-an-object", None, 7, []):
            document = _document()
            document["entries"] = [entry]
            with self.subTest(entry=entry):
                self.assertEqual(validate_registry(document), ["entry 1: must be an object"])

    def test_boolean_schema_version_is_not_accepted_as_integer_one(self):
        document = _document()
        document["schema_version"] = True
        errors = validate_registry(document)
        self.assertIn("schema_version must be 1", errors)


if __name__ == "__main__":
    unittest.main()
