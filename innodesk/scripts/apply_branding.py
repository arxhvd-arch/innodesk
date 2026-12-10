"""Apply the InnoDesk brand kit (innodesk/branding/kit) to the upstream RustDesk tree.

Run from the repository root:
  python innodesk/scripts/apply_branding.py --edition support   # default, committed state
  python innodesk/scripts/apply_branding.py --edition quick     # CI runs this for Quick Support

Edition-specific files (executable icon, logos, in-app icon) are overwritten per build. The UI
icon set and illustrations are the same for both editions and are copied into
flutter/assets/innodesk/, which pubspec.yaml registers.

Every upstream destination is listed in innodesk/docs/UPSTREAM_CHANGES.md. After merging a new
upstream release, take upstream's files and re-run this script.
"""
import argparse
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
KIT = ROOT / "innodesk" / "branding" / "kit"
# Navy Desktop kit (2026-12-11): app mark for the executable, window, tray and in-app icon.
# Paths starting with "navy:" are read from here.
NAVY = ROOT / "innodesk" / "branding" / "navy-kit" / "assets"


def edition_copies(edition: str):
    icons = "02_App_Icons/app" if edition == "support" else "02_App_Icons/quick_support"
    ico = f"{icons}/innodesk_app.ico" if edition == "support" else f"{icons}/innodesk_quick_support.ico"
    master = "02_App_Icons/master/app.svg" if edition == "support" else "02_App_Icons/master/quick_support.svg"
    logo = "support" if edition == "support" else "quick_support"
    return [
        # Executable icon (Runner.rc) and the icon RustDesk's Rust side embeds
        ("navy:innodesk.ico", "flutter/windows/runner/resources/app_icon.ico"),
        ("navy:innodesk.ico", "res/icon.ico"),
        # Tray: the app icon until the tray follows connection state (03_Tray_Icons, planned);
        # a static tray icon must not show a state it does not know.
        ("navy:innodesk.ico", "res/tray-icon.ico"),
        # PNG icons used by packaging and Flutter's launcher-icon config
        ("navy:png/icon_256.png", "res/icon.png"),
        ("navy:png/icon_32.png", "res/32x32.png"),
        ("navy:png/icon_64.png", "res/64x64.png"),
        ("navy:png/icon_128.png", "res/128x128.png"),
        ("navy:png/icon_256.png", "res/128x128@2x.png"),
        # Flutter UI: loadIcon() prefers assets/icon.png, falls back to assets/icon.svg
        ("navy:png/icon_256.png", "flutter/assets/icon.png"),
        ("navy:innodesk.svg", "flutter/assets/icon.svg"),
        # Flutter UI: loadLogo() shows assets/logo_light.png / logo_dark.png when present
        (f"01_Logos/editions/{logo}_light.png", "flutter/assets/logo_light.png"),
        (f"01_Logos/editions/{logo}_dark.png", "flutter/assets/logo_dark.png"),
        # Edition logo for the InnoDesk screens (vector)
        (f"01_Logos/editions/{logo}_light.svg", "flutter/assets/innodesk/logo_light.svg"),
        (f"01_Logos/editions/{logo}_dark.svg", "flutter/assets/innodesk/logo_dark.svg"),
        ("navy:innodesk.svg", "flutter/assets/innodesk/app_icon.svg"),
        # All-white logo for the cobalt hero surfaces
        ("01_Logos/horizontal_mono_white.svg", "flutter/assets/innodesk/logo_white.svg"),
    ]


def shared_dirs():
    # (kit folder, destination folder, file suffix)
    return [
        ("04_UI_Icons/light", "flutter/assets/innodesk/icons/light", ".svg"),
        ("04_UI_Icons/dark", "flutter/assets/innodesk/icons/dark", ".svg"),
        ("04_UI_Icons/accent", "flutter/assets/innodesk/icons/accent", ".svg"),
        ("05_Illustrations/light", "flutter/assets/innodesk/illustrations/light", ".svg"),
        ("05_Illustrations/dark", "flutter/assets/innodesk/illustrations/dark", ".svg"),
    ]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--edition", choices=["support", "quick"], default="support")
    args = ap.parse_args()

    for src, dst in edition_copies(args.edition):
        s = NAVY / src[5:] if src.startswith("navy:") else KIT / src
        d = ROOT / dst
        if not s.is_file():
            raise SystemExit(f"missing {s}")
        d.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(s, d)
        print(f"{src:58} -> {dst}")

    for src_dir, dst_dir, suffix in shared_dirs():
        s, d = KIT / src_dir, ROOT / dst_dir
        d.mkdir(parents=True, exist_ok=True)
        n = 0
        for f in sorted(s.glob(f"*{suffix}")):
            shutil.copyfile(f, d / f.name)
            n += 1
        if n == 0:
            raise SystemExit(f"no {suffix} files in {s}")
        print(f"{src_dir:58} -> {dst_dir} ({n} files)")


if __name__ == "__main__":
    main()
