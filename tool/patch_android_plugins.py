#!/usr/bin/env python3
"""Patch pub-cache Android plugins for Android Gradle Plugin 9+.

Newer Flutter templates use AGP 9.x, where
`getDefaultProguardFile('proguard-android.txt')` is no longer supported
(it contains `-dontoptimize`). Some published plugins still use it, which
makes `flutter build apk` fail while evaluating the plugin's build.gradle.

This script rewrites that call to `proguard-android-optimize.txt` inside the
downloaded pub-cache copies. It is idempotent and safe to run repeatedly.

Run it after `flutter pub get` and before `flutter build apk`.
"""
from __future__ import annotations

import os
import pathlib
import sys

OLD = "getDefaultProguardFile('proguard-android.txt')"
NEW = "getDefaultProguardFile('proguard-android-optimize.txt')"


def cache_roots() -> list[pathlib.Path]:
    roots: list[pathlib.Path] = []
    env = os.environ.get("PUB_CACHE")
    if env:
        roots.append(pathlib.Path(env))
    roots.append(pathlib.Path.home() / ".pub-cache")
    # De-duplicate while preserving order.
    seen: set[pathlib.Path] = set()
    unique: list[pathlib.Path] = []
    for root in roots:
        if root not in seen:
            seen.add(root)
            unique.append(root)
    return unique


def main() -> int:
    patched = 0
    checked = 0
    for root in cache_roots():
        hosted = root / "hosted"
        if not hosted.is_dir():
            continue
        for gradle in hosted.glob("*/*/android/build.gradle"):
            checked += 1
            try:
                text = gradle.read_text(encoding="utf-8")
            except (OSError, UnicodeDecodeError) as error:
                print(f"skip {gradle}: {error}", file=sys.stderr)
                continue
            if OLD not in text:
                continue
            gradle.write_text(text.replace(OLD, NEW), encoding="utf-8")
            patched += 1
            print(f"patched {gradle}")

    print(f"checked {checked} plugin build.gradle files, patched {patched}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
