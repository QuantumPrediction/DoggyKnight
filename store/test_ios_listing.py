"""Regression cases for the offline iPhone listing and public contact boundary."""
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest.mock import patch

from store import ios_listing as ios


class StoreListingTests(unittest.TestCase):
    def test_locales_match_exported_names_and_mandatory_fields(self):
        self.assertEqual(ios.check_listings(), [])
        for code in ios.LOCALES:
            fields = ios.read_listing(code)
            self.assertEqual(set(fields), set(ios.LIMITS))
            self.assertNotIn("**", fields["description"])
            self.assertNotIn(">", fields["description"])
            self.assertNotIn("Google Play", fields["description"])

    def test_keyword_bytes_boundary_and_duplicate_term(self):
        fields = ios.read_listing("zh_TW")
        fields["keywords"] = "劍" * 32 + ",RPG"
        self.assertEqual(ios.check_fields(fields, fields["name"]), [])
        for bad in ("劍" * 32 + ",RPGx", "RPG,rpg", "RPG,,dog", "劍,冒險遊戲"):
            with self.subTest(bad=bad):
                fields["keywords"] = bad
                self.assertTrue(ios.check_fields(fields, fields["name"]))

    def test_reject_missing_and_oversize_copy(self):
        for key, limit in ios.LIMITS.items():
            for value in ("", "a" * (limit + 1)):
                with self.subTest(key=key):
                    fields = ios.read_listing("en")
                    fields[key] = value
                    self.assertTrue(ios.check_fields(fields, fields["name"]))

    def test_reject_empty_example_or_injected_contact(self):
        for email in ("", "x@example.com", "x@m.example.com", "x@host.example",
                      "x@-broken.com", "..@broken.com", "a@x.test", "a@x.com\nBcc:other"):
            with self.assertRaises(ValueError):
                ios.contact_page(email)

    def test_export_plain_text_without_public_contact_by_default(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "export"
            with patch.object(sys, "argv", ["ios_listing.py", "--out", str(out)]), \
                    patch.dict(os.environ, {"STORE_SUPPORT_EMAIL": "not-public"}), \
                    redirect_stdout(StringIO()):
                ios.main()
            self.assertFalse((out / "web").exists())
            self.assertEqual(len(list(out.rglob("*.txt"))), 15)
            for code, (locale, *_) in ios.LOCALES.items():
                for key, value in ios.read_listing(code).items():
                    self.assertEqual((out / "metadata" / locale / f"{key}.txt").read_text(encoding="utf-8"), value)


if __name__ == "__main__":
    unittest.main()
