"""Check the source export settings required for tablet-only distribution."""

import argparse
import configparser
import plistlib
import re
import subprocess
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile


def check_android_manifest(manifest, package_name):
    if manifest.get("package") != package_name:
        raise SystemExit(f"Android manifest must identify {package_name}.")
    screens = manifest.findall("supports-screens")
    namespace = "{http://schemas.android.com/apk/res/android}"
    expected = {"smallScreens": "false", "normalScreens": "false",
                "largeScreens": "true", "xlargeScreens": "true"}
    if len(screens) != 1 or any(
        screens[0].get(namespace + key) != value for key, value in expected.items()
    ):
        raise SystemExit("Android manifest must enable only large and xlarge screens.")

    name = namespace + "name"
    activities = {
        activity.get(name): activity for activity in manifest.findall("./application/activity")
    }
    launchers = set()
    for entry in [*activities.values(), *manifest.findall("./application/activity-alias")]:
        for intent in entry.findall("intent-filter"):
            actions = {action.get(name) for action in intent.findall("action")}
            categories = {category.get(name) for category in intent.findall("category")}
            if "android.intent.action.MAIN" in actions and "android.intent.category.LAUNCHER" in categories:
                launchers.add(entry.get(namespace + "targetActivity", entry.get(name)))
    # Bundletool prints the compiled Android enum values as decimal strings.
    landscape = {"landscape", "reverseLandscape", "sensorLandscape", "userLandscape",
                 "0", "8", "6", "11"}
    if not launchers or any(
        target not in activities or activities[target].get(namespace + "screenOrientation") not in landscape
        for target in launchers
    ):
        raise SystemExit("Android launcher activities must use landscape orientation.")


def check_ipad_plist(info, bundle_identifier):
    if info.get("CFBundleIdentifier") != bundle_identifier:
        raise SystemExit(f"Built iPad Info.plist must identify {bundle_identifier}.")
    if info.get("UIDeviceFamily") != [2]:
        raise SystemExit("Built iPad Info.plist must list only device family 2.")
    orientations = info.get("UISupportedInterfaceOrientations~ipad",
                            info.get("UISupportedInterfaceOrientations"))
    landscape = {"UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"}
    if not isinstance(orientations, list) or not orientations or any(
        orientation not in landscape for orientation in orientations
    ):
        raise SystemExit("Built iPad Info.plist must list only landscape orientations.")


def check_ipad_archive(path, bundle_identifier):
    with ZipFile(path) as archive:
        app_plists = [
            name for name in archive.namelist()
            if Path(name).match("Payload/*.app/Info.plist") and len(Path(name).parts) == 3
        ]
        if len(app_plists) != 1:
            raise SystemExit("IPA must contain exactly one top-level app Info.plist.")
        check_ipad_plist(plistlib.loads(archive.read(app_plists[0])), bundle_identifier)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    android = parser.add_mutually_exclusive_group()
    android.add_argument("--android-manifest", type=Path, help="Decoded base manifest from the built AAB")
    android.add_argument("--android-aab", type=Path, help="Built Android App Bundle")
    parser.add_argument("--bundletool-jar", type=Path, help="Bundletool JAR for decoding an AAB with Java")
    ipad = parser.add_mutually_exclusive_group()
    ipad.add_argument("--ipad-plist", type=Path, help="Info.plist from the built iPad app")
    ipad.add_argument("--ipad-ipa", type=Path, help="Built iPad IPA archive")
    args = parser.parse_args()
    if args.bundletool_jar and not args.android_aab:
        parser.error("--bundletool-jar requires --android-aab")
    presets = configparser.ConfigParser(interpolation=None)
    project_root = Path(__file__).resolve().parents[1]
    presets.read(project_root / "export_presets.cfg")
    project_text = (project_root / "project.godot").read_text(encoding="utf-8")
    display = re.search(r"(?m)^\[display\]\n([^\[]*)", project_text)
    if not display or not re.search(r"(?m)^window/handheld/orientation\s*=\s*0[ \t]*$", display[1]):
        raise SystemExit("Godot handheld orientation must be landscape (0).")
    expected = {
        "iOS": {"application/targeted_device_family": "1"},
        "Android": {
            "gradle_build/use_gradle_build": "true",
            "gradle_build/export_format": "1",
            "screen/support_small": "false",
            "screen/support_normal": "false",
            "screen/support_large": "true",
            "screen/support_xlarge": "true",
        },
    }
    identifiers = {}
    identifier_keys = {"iOS": "application/bundle_identifier", "Android": "package/unique_name"}
    for platform, settings in expected.items():
        matching = [
            section for section in presets.sections()
            if presets[section].get("platform") == f'"{platform}"'
        ]
        if len(matching) != 1:
            raise SystemExit(f"Expected exactly one {platform} export preset.")
        options = presets[f"{matching[0]}.options"]
        identifiers[platform] = options.get(identifier_keys[platform], "").strip('"')
        if not identifiers[platform]:
            raise SystemExit(f"{platform}: missing the app identifier in the export preset.")
        for key, value in settings.items():
            if options.get(key) != value:
                raise SystemExit(f"{platform}: expected {key}={value}.")
    print("Tablet export preset settings passed.")
    if args.android_manifest:
        check_android_manifest(ET.parse(args.android_manifest).getroot(), identifiers["Android"])
        print("Android package screen settings and orientation passed.")
    if args.android_aab:
        decoder = ["java", "-jar", str(args.bundletool_jar)] if args.bundletool_jar else ["bundletool"]
        try:
            manifest_xml = subprocess.check_output([
                *decoder, "dump", "manifest", "--module=base",
                f"--bundle={args.android_aab.resolve()}",
            ])
        except FileNotFoundError:
            raise SystemExit("Install bundletool or supply --bundletool-jar with Java available.")
        except subprocess.CalledProcessError as error:
            raise SystemExit(f"Bundletool could not decode the base manifest (exit {error.returncode}).")
        check_android_manifest(ET.fromstring(manifest_xml), identifiers["Android"])
        print("Android package screen settings and orientation passed.")
    if args.ipad_plist:
        with args.ipad_plist.open("rb") as plist_file:
            check_ipad_plist(plistlib.load(plist_file), identifiers["iOS"])
        print("iPad package device family and orientation passed.")
    if args.ipad_ipa:
        check_ipad_archive(args.ipad_ipa, identifiers["iOS"])
        print("iPad package device family and orientation passed.")


if __name__ == "__main__":
    main()
