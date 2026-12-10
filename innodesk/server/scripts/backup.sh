#!/usr/bin/env bash
# Encrypted backup of the InnoDesk server identity (key pair) and hbbs database.
# The archive contains the server PRIVATE key, so it is always encrypted (GPG, to
# BACKUP_GPG_RECIPIENT in .env) and never written in plaintext.
#
#   bash scripts/backup.sh [output-dir]     # default output: ./backups
#
# Losing data/id_ed25519 means every InnoDesk client must be rebuilt with a new key, so keep a copy
# of each backup off this server.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck disable=SC1091
. ./.env
out_dir="${1:-backups}"

[ -n "${BACKUP_GPG_RECIPIENT:-}" ] || { echo "Set BACKUP_GPG_RECIPIENT in .env (import that public key with gpg --import first)."; exit 1; }
gpg --list-keys "$BACKUP_GPG_RECIPIENT" >/dev/null 2>&1 || { echo "GPG public key for $BACKUP_GPG_RECIPIENT not found: gpg --import <key.asc>"; exit 1; }
[ -s data/id_ed25519 ] || { echo "data/id_ed25519 not found: nothing to back up"; exit 1; }

umask 077
mkdir -p "$out_dir"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cp -p data/id_ed25519 data/id_ed25519.pub "$work/"
# Consistent copy of the SQLite database: online backup if sqlite3 is installed, otherwise stop
# hbbs for the few seconds the copy takes.
if [ -f data/db_v2.sqlite3 ]; then
  if command -v sqlite3 >/dev/null 2>&1; then
    sqlite3 data/db_v2.sqlite3 ".backup '$work/db_v2.sqlite3'"
  else
    echo "sqlite3 not installed: stopping hbbs briefly for a consistent copy"
    docker compose stop hbbs >/dev/null
    cp -p data/db_v2.sqlite3* "$work/"
    docker compose start hbbs >/dev/null
  fi
fi
cp -p .env "$work/env.backup"
docker compose images --format json > "$work/images.json" 2>/dev/null || docker compose images > "$work/images.txt"

stamp=$(date -u +%Y%m%dT%H%M%SZ)
file="$out_dir/innodesk-server-$stamp.tar.gz.gpg"
tar -C "$work" -czf - . | gpg --batch --yes --trust-model always --encrypt --recipient "$BACKUP_GPG_RECIPIENT" --output "$file"
chmod 600 "$file"
sha256sum "$file" > "$file.sha256"
echo "Encrypted backup: $file"
echo "Copy it off this server (and verify a restore on a test machine periodically)."
