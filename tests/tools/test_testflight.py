"""Regression checks for offline iOS export and App Store Connect inputs."""
import hashlib
import io
import json
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from export import localize_ios, preflight_mobile
from store import generate_sku_pack as sku


class TestFlightPackaging(unittest.TestCase):
    def test_preflight_consumes_only_its_own_flag(self):
        output = io.StringIO()
        with redirect_stdout(output):
            status = preflight_mobile.main(["--allow-live-sdk"])
        self.assertEqual(status, 0, output.getvalue())
        self.assertIn("[SKIP] Pre-Launch", output.getvalue())
        output = io.StringIO()
        with tempfile.TemporaryDirectory() as folder, redirect_stdout(output):
            status = preflight_mobile.main(["--pck", f"{folder}/one.pck",
                                            "--allow-live-sdk", "--pck", f"{folder}/two.pck"])
        self.assertNotEqual(status, 0)
        for name in ("one.pck", "two.pck"):
            self.assertIn(f"Missing mobile PCK: {folder}/{name}", output.getvalue())

    def test_generated_descriptions_match_all_catalog_entries(self):
        products = json.loads(sku.OUT_ASC_JSON.read_text(encoding="utf-8"))["products"]
        self.assertEqual(len(products), 12)
        self.assertEqual(sku.validate_app_store_products(products), [])
        strings = sku.load_strings()
        expected = {p["id"]: sku.app_store_description(p, sku.format_title(strings, p, "en"))
                    for p in sku.load_catalog_products()}
        self.assertEqual({p["internal_id"]: p["localizations"]["en-US"]["description"]
                          for p in products}, expected)

    def test_iphone_screens_have_distinct_localized_frames(self):
        captures = ROOT / "store/screenshots/generated/iphone"
        for size in ("1206x2622", "1320x2868"):
            for shot in ("01_combat.jpg", "02_choice.jpg"):
                hashes = {hashlib.sha256((captures / size / locale / shot).read_bytes()).digest()
                          for locale in ("zh_TW", "en", "ja")}
                self.assertEqual(len(hashes), 3, f"Repeated locale in {size}/{shot}")

    def test_localized_metadata_limits(self):
        fields = {"display_name": "名" * 30, "description": "a" * 45}
        product = {"product_id": "example", "localizations": {
            locale: fields.copy() for locale in ("en-US", "zh-Hant", "ja")}}
        self.assertEqual(sku.validate_app_store_products([product]), [])
        product["localizations"]["en-US"]["description"] += "b"
        product["localizations"]["ja"]["display_name"] += "号"
        del product["localizations"]["zh-Hant"]
        self.assertEqual(len(sku.validate_app_store_products([product])), 4)

    def test_require_single_native_promotion_key(self):
        with tempfile.TemporaryDirectory() as folder:
            app = Path(folder)
            plist = app / f"{app.name}-Info.plist"
            key = "<key>CADisableMinimumFrameDurationOnPhone</key>"
            for entries in ("", key + "<false/>", (key + "<true/>") * 2, key + "<true/>"):
                plist.write_text(f'<plist version="1.0"><dict>{entries}</dict></plist>', encoding="utf-8")
                if entries == key + "<true/>":
                    localize_ios.check_plist(app)
                else:
                    with self.assertRaises(ValueError):
                        localize_ios.check_plist(app)

    def test_localized_names_preserve_other_info_strings(self):
        with tempfile.TemporaryDirectory() as folder:
            app = Path(folder)
            expected = {"en": "The Golden Knight", "ja": "ゴールデンナイト", "zh_TW": "黃金騎士"}
            other = 'NSCameraUsageDescription = "";'
            for locale in expected:
                path = app / f"{locale}.lproj" / "InfoPlist.strings"
                path.parent.mkdir()
                initial = '' if locale == "zh_TW" else 'CFBundleDisplayName = "黃金騎士";\n'
                path.write_text(initial + other + "\n", encoding="utf-8")
            localize_ios.localize(app)
            localize_ios.localize(app)
            for locale, name in expected.items():
                text = (app / f"{locale}.lproj" / "InfoPlist.strings").read_text(encoding="utf-8")
                self.assertIn(f'CFBundleDisplayName = "{name}";', text)
                self.assertEqual(text.count("CFBundleDisplayName"), 1)
                self.assertIn(other, text)


if __name__ == "__main__":
    unittest.main()
