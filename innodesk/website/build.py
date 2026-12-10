"""Assemble the InnoDesk website into a deployable folder.

  python innodesk/website/build.py --out <dist> [--release <ci-artifacts-dir> --version 1.0.0 --environment production]

- Expands <!--#include header/footer--> in every page from partials/.
- Copies brand assets from innodesk/branding/kit (logos, favicons, app icons, UI icons, social card)
  and product images from innodesk/docs/screenshots (design previews with sample data only, so no
  real device IDs are published).
- With --release: copies the CI installers into downloads/ (public: Quick Support) and
  staff/downloads/ (Support edition), and writes latest.json with size and SHA-256 for each.
"""
import argparse
import datetime
import hashlib
import json
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
KIT = ROOT / "innodesk/branding/kit"
SHOTS = ROOT / "innodesk/docs/screenshots"

PAGES = ["index.html", "download.html", "legal.html", "staff/index.html"]

ASSETS = {
    "img/logo-light.svg": KIT / "07_Web/header_logo_light.svg",
    "img/logo-dark.svg": KIT / "07_Web/header_logo_dark.svg",
    "img/favicon.svg": KIT / "07_Web/favicon.svg",
    "img/favicon-32.png": KIT / "07_Web/favicon_32.png",
    "img/favicon-180.png": KIT / "07_Web/favicon_180.png",
    "img/social-preview.png": KIT / "07_Web/social_preview_light_1200x630.png",
    "img/icon-quick-support.png": KIT / "02_App_Icons/quick_support/icon_128.png",
    "img/icon-support.png": KIT / "02_App_Icons/app/icon_128.png",
    "img/shot-support-home.png": SHOTS / "preview-support-home-light.png",
    "img/shot-quick-support.png": SHOTS / "preview-quick-support-light.png",
    "img/shot-incoming-request.png": SHOTS / "preview-incoming-request-light.png",
}

# CI artifact file -> (site path, manifest key, public?)
RELEASE_FILES = {
    "InnoDesk-QuickSupport-x64.exe": ("downloads/InnoDesk-QuickSupport-x64.exe", "quick-exe", True),
    "InnoDesk-Support-x64.exe": ("staff/downloads/InnoDesk-Support-x64.exe", "support-exe", False),
    "InnoDesk-Support-x64.msi": ("staff/downloads/InnoDesk-Support-x64.msi", "support-msi", False),
}


def sha256(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--release", help="folder containing the CI installer files")
    ap.add_argument("--version", default="1.0.0")
    ap.add_argument("--environment", default="production")
    args = ap.parse_args()

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for child in out.iterdir():  # empty it (the folder itself may be in use, e.g. by a preview server)
        shutil.rmtree(child) if child.is_dir() else child.unlink()

    header = (HERE / "partials/header.html").read_text(encoding="utf-8")
    footer = (HERE / "partials/footer.html").read_text(encoding="utf-8")
    for page in PAGES:
        html = (HERE / page).read_text(encoding="utf-8")
        html = html.replace("<!--#include header-->", header).replace("<!--#include footer-->", footer)
        if "<!--#include" in html:
            raise SystemExit(f"unexpanded include in {page}")
        dst = out / page
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_text(html, encoding="utf-8", newline="\n")

    shutil.copytree(HERE / "assets", out / "assets")
    for rel, src in ASSETS.items():
        if not src.is_file():
            raise SystemExit(f"missing asset {src}")
        (out / "assets" / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, out / "assets" / rel)
    icons = out / "assets/icons"
    icons.mkdir(exist_ok=True)
    for svg in (KIT / "04_UI_Icons/accent").glob("*.svg"):
        shutil.copyfile(svg, icons / svg.name)

    if args.release:
        rel_dir = Path(args.release)
        built = datetime.date.today().isoformat()
        manifests = {True: {}, False: {}}
        for name, (site_path, key, public) in RELEASE_FILES.items():
            matches = list(rel_dir.rglob(name))
            if not matches:
                raise SystemExit(f"{name} not found under {rel_dir}")
            dst = out / site_path
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(matches[0], dst)
            manifests[public][key] = {
                "url": "/" + site_path,
                "size": dst.stat().st_size,
                "sha256": sha256(dst),
            }
            print(f"{name:34} {dst.stat().st_size:>10}  {manifests[public][key]['sha256']}")
        for public, files in manifests.items():
            m = {"product": "InnoDesk", "version": args.version, "environment": args.environment,
                 "built": built, "files": files}
            path = out / ("downloads/latest.json" if public else "staff/downloads/latest.json")
            path.write_text(json.dumps(m, indent=2), encoding="utf-8")
    print(f"site built in {out}")


if __name__ == "__main__":
    main()
