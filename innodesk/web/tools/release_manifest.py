"""Arrange CI installers for the website and write latest.json manifests.

  python release_manifest.py --release <dir> --out <dir> [--version 1.0.0] [--environment production]

Output (relative to Laravel's public/):
  downloads/InnoDesk-QuickSupport-x64.exe      + downloads/latest.json        (public)
  staff/downloads/InnoDesk-Support-x64.exe     + staff/downloads/latest.json  (basic auth)
  staff/downloads/InnoDesk-Support-x64.msi
"""
import argparse
import datetime
import hashlib
import json
import shutil
from pathlib import Path

FILES = {
    "InnoDesk-QuickSupport-x64.exe": ("downloads", "quick-exe"),
    "InnoDesk-Support-x64.exe": ("staff/downloads", "support-exe"),
    "InnoDesk-Support-x64.msi": ("staff/downloads", "support-msi"),
}


def sha256(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--release", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--version", default="1.0.0")
    ap.add_argument("--environment", default="production")
    a = ap.parse_args()
    src, out = Path(a.release), Path(a.out)
    manifests = {}
    for name, (folder, key) in FILES.items():
        found = list(src.rglob(name))
        if not found:
            raise SystemExit(f"{name} not found under {src}")
        dst = out / folder / name
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(found[0], dst)
        manifests.setdefault(folder, {})[key] = {
            "url": f"/{folder}/{name}",
            "size": dst.stat().st_size,
            "sha256": sha256(dst),
        }
        print(f"{name:32} {dst.stat().st_size:>10}  {manifests[folder][key]['sha256']}")
    built = datetime.date.today().isoformat()
    for folder, files in manifests.items():
        (out / folder / "latest.json").write_text(json.dumps({
            "product": "InnoDesk", "version": a.version, "environment": a.environment,
            "built": built, "files": files}, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
