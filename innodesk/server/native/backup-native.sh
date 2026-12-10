#!/usr/bin/env bash
# Encrypted backup of the InnoDesk server identity (key pair) and hbbs database, native install.
# The archive contains the server PRIVATE key, so it is only ever written GPG-encrypted, to the
# recipient in /root/innodesk-deploy/backup.env (BACKUP_GPG_RECIPIENT=<fingerprint>). The matching
# private key is NOT on this server.
#
#   bash backup-native.sh            # writes /root/innodesk-backups/innodesk-server-<UTC>.tar.gz.gpg
# Keeps the newest 14 backups. Copy backups off the server: the key pair never changes, so one
# off-server copy of any backup is enough to restore the server identity.
set -euo pipefail
DATA=/opt/innodesk-server/data
OUT=/root/innodesk-backups
# shellcheck disable=SC1091
. /root/innodesk-deploy/backup.env
[ -n "${BACKUP_GPG_RECIPIENT:-}" ] || { echo "BACKUP_GPG_RECIPIENT not set"; exit 1; }
gpg --batch --list-keys "$BACKUP_GPG_RECIPIENT" >/dev/null

umask 077
mkdir -p "$OUT"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp -p "$DATA/id_ed25519" "$DATA/id_ed25519.pub" "$work/"
sqlite3 "$DATA/db_v2.sqlite3" ".backup '$work/db_v2.sqlite3'"
systemctl cat innodesk-hbbs innodesk-hbbr > "$work/systemd-units.txt"
# Staff portal (innodesk/web): signing key for "verified technician" answers, and its database.
PORTAL=${PORTAL:-/www/wwwroot/innodesk.innobrains.pk}
[ -f "$PORTAL/storage/app/verify-ed25519.key" ] && cp -p "$PORTAL/storage/app/verify-ed25519.key" "$work/portal-verify-ed25519.key"
if command -v pg_dump >/dev/null && sudo -u postgres psql -lqt 2>/dev/null | cut -d'|' -f1 | grep -qw innodesk; then
  sudo -u postgres pg_dump -Fc innodesk > "$work/portal-db.dump"
fi

stamp=$(date -u +%Y%m%dT%H%M%SZ)
file="$OUT/innodesk-server-$stamp.tar.gz.gpg"
tar -C "$work" -czf - . | gpg --batch --yes --trust-model always --encrypt \
  --recipient "$BACKUP_GPG_RECIPIENT" --output "$file"
(cd "$OUT" && sha256sum "$(basename "$file")" > "$(basename "$file").sha256")
ls -1t "$OUT"/innodesk-server-*.tar.gz.gpg | tail -n +15 | while read -r old; do rm -f "$old" "$old.sha256"; done
echo "$file"
