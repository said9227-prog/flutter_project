#!/usr/bin/env python3
"""Patch the generated Android manifest for AL-AWNI LAB.

- sets the application label to the Arabic app name
- adds the INTERNET permission (needed by the local server of the 3D viewer)
- allows cleartext traffic to the loopback server used by the 3D viewer

Run from the Flutter project root after `flutter create` generated android/.
"""
import pathlib
import re
import sys

MANIFEST = pathlib.Path("android/app/src/main/AndroidManifest.xml")

if not MANIFEST.exists():
    print("AndroidManifest.xml not found: run flutter create first", file=sys.stderr)
    sys.exit(1)

text = MANIFEST.read_text(encoding="utf-8")

if "android.permission.INTERNET" not in text:
    text = text.replace(
        "<application",
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
        1,
    )
    print("added INTERNET permission")

if "usesCleartextTraffic" not in text:
    text = text.replace(
        "<application",
        '<application android:usesCleartextTraffic="true"',
        1,
    )
    print("enabled cleartext traffic for the local 3D server")

text, count = re.subn(r'android:label="[^"]*"', 'android:label="العوني لاب"', text, count=1)
print("label updated" if count else "label attribute not found")

MANIFEST.write_text(text, encoding="utf-8")
print("AndroidManifest.xml patched")
