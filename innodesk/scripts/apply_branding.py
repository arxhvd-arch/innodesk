"""Copy generated InnoDesk brand assets over upstream RustDesk's icon and logo files.

Run after innodesk/branding/build_assets.py, from the repository root:
  python innodesk/scripts/apply_branding.py

Every destination is an upstream file (or an optional asset upstream looks for), listed in
innodesk/docs/UPSTREAM_CHANGES.md. After merging a new upstream release, re-run this script.
"""
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
B = ROOT / "innodesk" / "branding"

COPIES = [
    # Windows executable icon (Runner.rc) and the icon RustDesk's Rust side embeds
    ("ico/innodesk.ico", "flutter/windows/runner/resources/app_icon.ico"),
    ("ico/innodesk.ico", "res/icon.ico"),
    # System tray (src/tray.rs includes res/tray-icon.ico)
    ("ico/tray.ico", "res/tray-icon.ico"),
    # PNG icons used by packaging and the Flutter launcher-icon config
    ("raster/icon-1024.png", "res/icon.png"),
    ("raster/icon-32.png", "res/32x32.png"),
    ("raster/icon-64.png", "res/64x64.png"),
    ("raster/icon-128.png", "res/128x128.png"),
    ("raster/icon-256.png", "res/128x128@2x.png"),
    # Flutter UI: loadIcon() prefers assets/icon.png, falls back to assets/icon.svg
    ("raster/icon-256.png", "flutter/assets/icon.png"),
    ("vector/innodesk-icon.svg", "flutter/assets/icon.svg"),
    # Flutter UI: loadLogo() shows assets/logo_light.png / logo_dark.png when present
    ("raster/logo-horizontal-light@2x.png", "flutter/assets/logo_light.png"),
    ("raster/logo-horizontal-dark@2x.png", "flutter/assets/logo_dark.png"),
]

for src, dst in COPIES:
    s, d = B / src, ROOT / dst
    if not s.is_file():
        raise SystemExit(f"missing {s}; run innodesk/branding/build_assets.py first")
    d.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(s, d)
    print(f"{src:40} -> {dst}")
