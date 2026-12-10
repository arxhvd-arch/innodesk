#!/usr/bin/env bash
# Restore the InnoDesk server identity from a backup made by backup-native.sh.
# Decrypt on a machine that holds the backup GPG private key, then copy the extracted folder here:
#   gpg -d innodesk-server-<UTC>.tar.gz.gpg | tar -xzf - -C restore/      (on the key holder's PC)
#   scp -r restore root@server:/root/innodesk-restore
#   bash restore-native.sh /root/innodesk-restore
# The current data folder is moved aside, never deleted.
set -euo pipefail
SRC="${1:?usage: restore-native.sh <extracted-backup-dir>}"
DATA=/opt/innodesk-server/data
[ -s "$SRC/id_ed25519" ] && [ -s "$SRC/id_ed25519.pub" ] || { echo "no key pair in $SRC"; exit 1; }
echo "Restoring server with public key: $(cat "$SRC/id_ed25519.pub")"
read -r -p "Type RESTORE to continue: " a; [ "$a" = RESTORE ] || exit 1
systemctl stop innodesk-hbbs innodesk-hbbr
[ -d "$DATA" ] && mv "$DATA" "$DATA.before-restore-$(date -u +%Y%m%dT%H%M%SZ)"
install -d -m 700 -o innodesk -g innodesk "$DATA"
install -m 600 -o innodesk -g innodesk "$SRC/id_ed25519" "$SRC/id_ed25519.pub" "$DATA/"
[ -f "$SRC/db_v2.sqlite3" ] && install -m 600 -o innodesk -g innodesk "$SRC/db_v2.sqlite3" "$DATA/"
systemctl start innodesk-hbbr innodesk-hbbs
shred -u "$SRC/id_ed25519" 2>/dev/null || rm -f "$SRC/id_ed25519"
echo "Restored. Services: $(systemctl is-active innodesk-hbbs) / $(systemctl is-active innodesk-hbbr)"
