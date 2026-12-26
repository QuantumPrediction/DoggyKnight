"""Reject release drift, even when the editor or Xcode reports success."""
import os
import plistlib
from pathlib import Path
import tempfile
from unittest import TestCase, mock

from export import ios_candidate as ios


class OfflineRelease(TestCase):
    def test_preset_is_isolated_from_android_and_rejects_version_or_identity_drift(self):
        text = (ios.ROOT / "export_presets.cfg").read_text()
        args = [text, ios.UNSIGNED_TEAM, ios.DEFAULT_BUNDLE, ios.project_version(), "5"]
        result = ios.configured_preset(*args)
        self.assertEqual(result.split('name="iOS"')[0], text.split('name="iOS"')[0])
        self.assertEqual(result.split('name="Windows Desktop"')[1], text.split('name="Windows Desktop"')[1])
        self.assertEqual(result.count("application/export_project_only=true"), 1)
        for index, value in [(1, ""), (2, "com.doggyknight.prototype"), (2, 'com.bad"'),
                             (3, "0.1.0"), (4, "0"), (4, "1\nother=42"),
                             (0, text.replace("offline_ios", "live")),
                             (0, text.replace('application/version="1"', 'application/version="1"\napplication/version="2"'))]:
            with self.subTest(index=index), self.assertRaises(ValueError):
                ios.configured_preset(*(args[:index]+[value]+args[index+1:]))

    def test_empty_template_keys_are_removed_and_real_purposes_need_review(self):
        with tempfile.TemporaryDirectory() as folder:
            app = Path(folder)
            loc = app / "en.lproj"
            loc.mkdir()
            strings = loc / "InfoPlist.strings"
            strings.write_text('NSCameraUsageDescription = "";\nCFBundleDisplayName = "Game";\n')
            info = app / "Info.plist"
            info.write_bytes(plistlib.dumps({k: "" for k in ios.UNUSED_PERMISSIONS}))
            ios.clean_offline_permissions(app, info)
            self.assertEqual(plistlib.loads(info.read_bytes()), {})
            self.assertEqual(strings.read_text(), 'CFBundleDisplayName = "Game";\n')
            info.write_bytes(plistlib.dumps({"NSCameraUsageDescription": "camera enabled"}))
            with self.assertRaises(ValueError):
                ios.clean_offline_permissions(app, info)

    def test_tracking_or_missing_api_reasons_cannot_pass(self):
        privacy = {"NSPrivacyTracking": False, "NSPrivacyAccessedAPITypes": [
            {"NSPrivacyAccessedAPIType": "NSPrivacyAccessedAPICategory"+key,
             "NSPrivacyAccessedAPITypeReasons": ["reason"]} for key in ios.REQUIRED_REASONS]}
        ios.check_privacy(privacy)
        for change in [{"NSPrivacyTracking": True}, {"NSPrivacyCollectedDataTypes": [{}]},
                       {"NSPrivacyTrackingDomains": ["x"]}, {"NSPrivacyAccessedAPITypes": []}]:
            with self.assertRaises(ValueError):
                ios.check_privacy({**privacy, **change})
        privacy["NSPrivacyAccessedAPITypes"][0]["NSPrivacyAccessedAPITypeReasons"] = []
        with self.assertRaises(ValueError):
            ios.check_privacy(privacy)

    def test_unsigned_build_cannot_use_a_secret_team_by_accident(self):
        with mock.patch.dict(os.environ, APPLE_TEAM_ID="1234567890"), \
                mock.patch("sys.argv", ["ios_candidate", "out"]), mock.patch.object(ios, "export_project") as run:
            ios.main()
            self.assertEqual(run.call_args.args[1], ios.UNSIGNED_TEAM)

    def test_exit_diagnostics_fail_even_if_pack_validation_succeeded(self):
        for warning in ("8 ObjectDB instances were leaked at exit", "4 resources still in use at exit",
                        "Audio playback still referenced at shutdown after mixer drain"):
            with self.subTest(warning=warning), mock.patch("subprocess.run") as process, \
                    mock.patch("sys.stderr"):
                process.return_value.returncode = 0
                process.return_value.stdout = "PACK_OK: 36 levels\nWARNING: " + warning
                with self.assertRaisesRegex(RuntimeError, "--main-pack"):
                    ios.godot("godot", ios.ROOT, "--main-pack", "candidate.pck")

    def test_no_accidental_loss_of_apple_checks(self):
        info = {"CADisableMinimumFrameDurationOnPhone": True,
                "UISupportedInterfaceOrientations": ["UIInterfaceOrientationPortrait"]}
        ios.check_info(info)
        for change in [{"UIFileSharingEnabled": True}, {"NSUserTrackingUsageDescription": ""},
                       {"UISupportedInterfaceOrientations": []}, {"CADisableMinimumFrameDurationOnPhone": False}]:
            with self.assertRaises(ValueError):
                ios.check_info({**info, **change})
