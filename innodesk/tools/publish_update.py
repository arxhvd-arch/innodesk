"""Publish an InnoDesk Support update that installed copies pick up automatically.

    python innodesk/tools/publish_update.py --version 1.0.1 --run 48641152446 --upload
    python innodesk/tools/publish_update.py --version 1.0.1 --msi X.msi --exe X.exe   # stage only

1. Takes the Support MSI and exe (from a GitHub Actions run with --run, or local files). The build
   must have been made with the same --version (workflow input "version").
2. Writes innodesk-support.json (version, file names, sizes, SHA-256) and signs it with the
   InnoDesk update key: Ed25519 over b"InnoDesk update metadata v1\\n" + the JSON bytes. The
   private key is read from Documents/InnoDesk-Update-Signing-Key.txt and never leaves this PC.
3. With --upload, copies the installers first and the signed metadata last to
   /www/wwwroot/innodesk.innobrains.pk/public/updates/ (served at
   https://innodesk.innobrains.pk/updates/), so a copy never sees metadata for missing files.

Installed copies check every 4 hours (and 30 s after the service starts), and install only when
no session is active. See src/innodesk_update.rs.
"""
import argparse
import base64
import datetime as dt
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import nacl.signing

CONTEXT = b"InnoDesk update metadata v1\n"
BASE_URL = "https://innodesk.innobrains.pk/updates/"
REMOTE_DIR = "/www/wwwroot/innodesk.innobrains.pk/public/updates"
REPO = "arxhvd-arch/innodesk"
DEFAULT_KEY = Path.home() / "Documents" / "InnoDesk-Update-Signing-Key.txt"


def load_key(path: Path) -> nacl.signing.SigningKey:
    text = path.read_text(encoding="utf-8")
    m = re.search(r"^PRIVATE_SEED_BASE64=(\S+)$", text, re.M)
    if not m:
        raise SystemExit(f"no PRIVATE_SEED_BASE64 in {path}")
    key = nacl.signing.SigningKey(base64.b64decode(m.group(1)))
    pub = re.search(r"^PUBLIC_KEY_BASE64=(\S+)$", text, re.M)
    if pub and base64.b64encode(bytes(key.verify_key)).decode() != pub.group(1):
        raise SystemExit("key file is inconsistent (public key does not match)")
    return key


def sha256(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def from_run(run_id: str, dest: Path) -> tuple[Path, Path]:
    name = "InnoDesk-Support-x64-production"
    subprocess.run(["gh", "run", "download", run_id, "-R", REPO, "-n", name, "-D", str(dest)],
                   check=True)
    msi = next(dest.rglob("*.msi"), None)
    exe = next((p for p in dest.rglob("*.exe")), None)
    if not msi or not exe:
        raise SystemExit(f"run {run_id} artifact {name} has no MSI and exe")
    return msi, exe


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--version", required=True, help="x.y.z, as given to the build")
    ap.add_argument("--run", help="GitHub Actions run id to take the Support installers from")
    ap.add_argument("--msi")
    ap.add_argument("--exe")
    ap.add_argument("--notes", default="", help="short release note (stored, not shown yet)")
    ap.add_argument("--key-file", type=Path, default=DEFAULT_KEY)
    ap.add_argument("--out", type=Path, help="staging folder (default: a temporary folder)")
    ap.add_argument("--upload", action="store_true", help="copy to the server")
    ap.add_argument("--ssh-host", default="agropos")
    args = ap.parse_args()

    if not re.fullmatch(r"\d+\.\d+\.\d+", args.version):
        raise SystemExit("--version must be x.y.z")
    key = load_key(args.key_file)
    out = args.out or Path(tempfile.mkdtemp(prefix="innodesk-update-"))
    out.mkdir(parents=True, exist_ok=True)

    if args.run:
        msi, exe = from_run(args.run, out / "run")
    elif args.msi and args.exe:
        msi, exe = Path(args.msi), Path(args.exe)
    else:
        raise SystemExit("give --run, or both --msi and --exe")

    artifacts = []
    for src, fmt in ((msi, "msi"), (exe, "exe")):
        name = f"InnoDesk-Support-{args.version}-x64.{fmt}"
        dst = out / name
        if src.resolve() != dst.resolve():
            shutil.copyfile(src, dst)
        artifacts.append({
            "format": fmt,
            "file_name": name,
            "url": BASE_URL + name,
            "size": dst.stat().st_size,
            "sha256": sha256(dst),
        })

    meta = {
        "schema": 1,
        "app": "InnoDesk",
        "edition": "support",
        "version": args.version,
        "published_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "notes": args.notes,
        "artifacts": artifacts,
    }
    body = (json.dumps(meta, indent=2) + "\n").encode("utf-8")
    sig = base64.b64encode(key.sign(CONTEXT + body).signature)
    key.verify_key.verify(CONTEXT + body, base64.b64decode(sig))  # self-check
    (out / "innodesk-support.json").write_bytes(body)
    (out / "innodesk-support.json.sig").write_bytes(sig + b"\n")
    print(body.decode())
    print(f"staged in {out}")

    if args.upload:
        host = args.ssh_host
        files = [out / a["file_name"] for a in artifacts]
        subprocess.run(["scp", "-q", *map(str, files), f"{host}:{REMOTE_DIR}/"], check=True)
        # Metadata last, via temporary names and an atomic rename.
        subprocess.run(["scp", "-q", str(out / "innodesk-support.json.sig"),
                        f"{host}:{REMOTE_DIR}/.innodesk-support.json.sig.tmp"], check=True)
        subprocess.run(["scp", "-q", str(out / "innodesk-support.json"),
                        f"{host}:{REMOTE_DIR}/.innodesk-support.json.tmp"], check=True)
        keep = " ".join(a["file_name"] for a in artifacts)
        remote = (
            f"cd {REMOTE_DIR} && mv -f .innodesk-support.json.sig.tmp innodesk-support.json.sig && "
            f"mv -f .innodesk-support.json.tmp innodesk-support.json && "
            # keep this release and the previous one
            f"ls -1t InnoDesk-Support-*-x64.* | awk 'NR>4' | xargs -r rm -f && "
            f"chown www:www * && chmod 644 *"
        )
        subprocess.run(["ssh", host, remote], check=True)
        print(f"published {args.version} at {BASE_URL}innodesk-support.json ({keep})")


if __name__ == "__main__":
    sys.exit(main())
