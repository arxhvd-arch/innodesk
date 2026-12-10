#!/usr/bin/env bash
# Restore the InnoDesk server identity and database from an encrypted backup made by backup.sh.
# Needs the GPG private key of BACKUP_GPG_RECIPIENT on the machine running this script.
#
#   bash scripts/restore.sh backups/innodesk-server-YYYYMMDDTHHMMSSZ.tar.gz.gpg
#
# The current data/ folder is moved aside (data.before-restore-<time>), never deleted.
set -euo pipefail
cd "$(dirname "$0")/.."
backup="${1:?usage: restore.sh <backup.tar.gz.gpg>}"
[ -f "$backup" ] || { echo "Not found: $backup"; exit 1; }
if [ -f "$backup.sha256" ]; then sha256sum -c "$backup.sha256"; fi

umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
gpg --batch --decrypt "$backup" | tar -C "$work" -xzf -
[ -s "$work/id_ed25519" ] && [ -s "$work/id_ed25519.pub" ] || { echo "Backup has no key pair; aborting"; exit 1; }

echo "Restoring server with public key: $(cat "$work/id_ed25519.pub")"
read -r -p "Type RESTORE to continue: " answer
[ "$answer" = "RESTORE" ] || { echo "Cancelled."; exit 1; }

docker compose down 2>/dev/null || true
if [ -d data ]; then mv data "data.before-restore-$(date -u +%Y%m%dT%H%M%SZ)"; fi
mkdir -p data && chmod 700 data
cp -p "$work"/id_ed25519 "$work"/id_ed25519.pub data/
cp -p "$work"/db_v2.sqlite3* data/ 2>/dev/null || echo "No database in backup; hbbs starts with an empty one (clients re-register automatically)."
chmod 600 data/id_ed25519
if [ ! -f .env ] && [ -f "$work/env.backup" ]; then cp -p "$work/env.backup" .env; fi
docker compose up -d
echo "Restored. Run: bash scripts/healthcheck.sh"
