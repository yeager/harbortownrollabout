"""Apply the public app name to a Godot macOS export before code signing."""
import plistlib
import re
import sys
from pathlib import Path

image_dir = Path(sys.argv[1])
app, = image_dir.glob("*.app")
contents = app / "Contents"
plist = contents / "Info.plist"
info = plistlib.loads(plist.read_bytes())
old_executable_name = info["CFBundleExecutable"]
executable_name = "harbortown"
display_name = "Harbortown Rollabout"
for directory, suffix in [("MacOS", ""), ("Resources", ".pck")]:
    source = contents / directory / (old_executable_name + suffix)
    source.rename(source.with_name(executable_name + suffix))
info["CFBundleExecutable"] = executable_name
for key in ("CFBundleName", "CFBundleDisplayName"):
    info[key] = display_name
plist.write_bytes(plistlib.dumps(info))
for path in contents.glob("Resources/*.lproj/InfoPlist.strings"):
    strings = path.read_text(encoding="utf-8")
    strings = re.sub(r'^(CFBundle(?:Display)?Name)\s*=\s*"[^"]*";',
                     lambda match: f'{match[1]} = "{display_name}";',
                     strings, flags=re.MULTILINE)
    path.write_text(strings, encoding="utf-8")
app.rename(image_dir / (display_name + ".app"))
