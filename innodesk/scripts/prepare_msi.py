"""Prepare upstream's WiX project (res/msi) to build the InnoDesk Support MSI.

Run from the repository root after the Flutter build, before res/msi/preprocess.py:
  python innodesk/scripts/prepare_msi.py --dist rustdesk --out msi-dist

- Copies the built program folder to --out and renames rustdesk.exe to InnoDesk.exe. Upstream's
  preprocess.py locates the app as <app-name>.exe, and the MSI installs it under that name.
- Uses the InnoDesk installer art (innodesk/installer/art) for the MSI dialogs.
- Replaces res/msi/Package/License.rtf (upstream's text is Purslane Tech's privacy policy, which
  does not apply to InnoDesk) with innodesk/installer/License.rtf, filling in the source-code
  offer and contact from the environment (repository variables in CI).
- Runs upstream's res/msi/preprocess.py with InnoDesk's name, manufacturer, version and
  Add/Remove Programs entries (argument list, no shell quoting).
"""
import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def rtf_escape(s: str) -> str:
    out = []
    for ch in s:
        if ch in "\\{}":
            out.append("\\" + ch)
        elif ord(ch) < 128:
            out.append(ch)
        else:
            out.append(f"\\u{ord(ch)}?")
    return "".join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dist", required=True, help="built program folder containing rustdesk.exe")
    ap.add_argument("--out", required=True, help="folder to create for the MSI payload")
    ap.add_argument("--app-name", default="InnoDesk")
    ap.add_argument("--version", required=True, help="InnoDesk product version, e.g. 1.0.0")
    ap.add_argument("--manufacturer", default="Innobrains Technologies")
    args = ap.parse_args()

    dist, out = Path(args.dist), Path(args.out)
    if out.exists():
        shutil.rmtree(out)
    shutil.copytree(dist, out)
    src = out / "rustdesk.exe"
    if not src.is_file():
        raise SystemExit(f"{src} not found")
    src.rename(out / f"{args.app_name}.exe")

    source_offer = os.environ.get("INNODESK_SOURCE_OFFER") or (
        "on written request to Innobrains Technologies, for at least three years after you "
        "receive this version."
    )
    contact = os.environ.get("INNODESK_CONTACT") or "Innobrains Technologies support team."
    text = (ROOT / "innodesk/installer/License.rtf").read_text(encoding="utf-8")
    text = text.replace("@INNODESK_SOURCE_OFFER@", rtf_escape(source_offer))
    text = text.replace("@INNODESK_CONTACT@", rtf_escape(contact))
    if "@INNODESK_" in text:
        raise SystemExit("unreplaced placeholder in License.rtf")
    (ROOT / "res/msi/Package/License.rtf").write_text(text, encoding="utf-8")

    # InnoDesk installer art (innodesk/installer/art, built by make_installer_art.py) instead of
    # WiX's stock bitmaps: 493x312 dialog (welcome/finish pages) and 493x58 banner (inner pages).
    res = ROOT / "res/msi/Package/Resources"
    for name in ("dialog", "banner"):
        shutil.copyfile(ROOT / f"innodesk/installer/art/{name}.bmp", res / f"innodesk_{name}.bmp")
    wxs = ROOT / "res/msi/Package/Package.wxs"
    w = wxs.read_text(encoding="utf-8")
    anchor = '<WixVariable Id="WixUILicenseRtf" Value="License.rtf" />'
    if anchor not in w:
        raise SystemExit("Package.wxs: license WixVariable not found")
    if "WixUIDialogBmp" not in w:
        w = w.replace(anchor, anchor
                      + '\n\t\t<WixVariable Id="WixUIDialogBmp" Value="Resources\\innodesk_dialog.bmp" />'
                      + '\n\t\t<WixVariable Id="WixUIBannerBmp" Value="Resources\\innodesk_banner.bmp" />')
        wxs.write_text(w, encoding="utf-8")

    url = os.environ.get("INNODESK_WEBSITE_URL") or ""
    arp = {"Contact": {"msi": "ARPCONTACT", "v": "Innobrains Technologies"}}
    if url:
        arp["HelpLink"] = {"msi": "ARPHELPLINK", "v": url}
        arp["ReadMe"] = {"msi": "ARPREADME", "v": url}
    else:
        # No URL yet: point both at the contact text rather than at RustDesk's GitHub.
        arp["HelpLink"] = {"msi": "ARPHELPLINK", "v": "Innobrains Technologies"}
        arp["ReadMe"] = {"msi": "ARPREADME", "v": "Innobrains Technologies"}
    msi_dir = ROOT / "res/msi"
    cmd = [
        sys.executable, "preprocess.py",
        "-d", str(out.resolve()),
        "--app-name", args.app_name,
        "-m", args.manufacturer,
        "-v", args.version,
        "--custom-arp", json.dumps(arp),
    ]
    print("running:", " ".join(cmd))
    subprocess.run(cmd, cwd=msi_dir, check=True)


if __name__ == "__main__":
    main()
