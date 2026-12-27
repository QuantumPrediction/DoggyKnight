"""Regression fixtures for the simulator launch gate. No Apple account required."""
from pathlib import Path
import unittest

from export.ci.check_ios_menu import has_title_controls


VALIDATION = Path(__file__).resolve().parents[2] / "docs/validation"


class MenuFrames(unittest.TestCase):
    def test_titles(self):
        for path in ("v121-difficulty-conversion/title_piggy_badge_zh.png",
                     "dual-ai-foundation/frames/title_pass_shortcut_360x640.png"):
            with self.subTest(path=path):
                self.assertTrue(has_title_controls(VALIDATION / path))

    def test_not_every_gold_button_is_start(self):
        frames = list((VALIDATION / "ios-offline-152/revive").glob("*.png"))
        self.assertEqual(len(frames), 6)
        for path in frames:
            with self.subTest(path=path.name):
                self.assertFalse(has_title_controls(path))

    def test_splash_art_is_not_a_menu(self):
        self.assertFalse(has_title_controls(VALIDATION.parents[1] / "assets/illustrated/title_art.png"))
