#!/usr/bin/env bash
# InnoDesk server, native install (no Docker): RustDesk Server OSS 1.1.16 hbbs + hbbr as hardened
# systemd services. Used on hosts where installing Docker would interfere with an existing
# firewall setup (for example aaPanel-managed UFW on a shared production server).
#
#   sudo bash install-native.sh <rustdesk-server-linux-amd64.zip> <relay-host>
#
# - Verifies the official release zip against the pinned SHA-256 before installing anything.
# - Runs as the unprivileged system user `innodesk` (ports are above 1024).
# - Data (key pair, database) in /opt/innodesk-server/data, mode 700, never world-readable.
# - `-k _`: hbbs and hbbr reject clients that do not present this server's public key.
# - Opens only TCP 21115-21117 and UDP 21116 in UFW; 21118/21119 (web client) stay closed.
# Idempotent: re-running keeps the existing key pair and database.
set -euo pipefail

ZIP="${1:?usage: install-native.sh <zip> <relay-host>}"
RELAY_HOST="${2:?usage: install-native.sh <zip> <relay-host>}"
VERSION=1.1.16
ZIP_SHA256=0565c41affe6c3f409b0bddfaf5a24ccbf3f64f5f8e3fec250b69a0d5f6bdbcf
BASE=/opt/innodesk-server
BIN=$BASE/bin-$VERSION
DATA=$BASE/data

[ "$(id -u)" -eq 0 ] || { echo "run as root"; exit 1; }
echo "$ZIP_SHA256  $ZIP" | sha256sum -c - || { echo "SHA-256 mismatch: refusing to install"; exit 1; }

command -v unzip >/dev/null || apt-get install -y -q unzip >/dev/null
id innodesk >/dev/null 2>&1 || useradd --system --home-dir "$BASE" --shell /usr/sbin/nologin innodesk

mkdir -p "$BIN" "$DATA"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
unzip -q -o "$ZIP" -d "$tmp"
install -m 755 "$tmp/amd64/hbbs" "$tmp/amd64/hbbr" "$tmp/amd64/rustdesk-utils" "$BIN/"
ln -sfn "$BIN" "$BASE/bin"
chown -R root:root "$BIN"
chown -R innodesk:innodesk "$DATA"
chmod 700 "$DATA"

unit() { # name, command
  cat > "/etc/systemd/system/$1.service" <<EOF
[Unit]
Description=InnoDesk $1 (RustDesk Server OSS $VERSION)
After=network-online.target
Wants=network-online.target

[Service]
User=innodesk
Group=innodesk
WorkingDirectory=$DATA
Environment=HOME=$DATA
ExecStart=$2
Restart=always
RestartSec=3
LimitNOFILE=1048576
# Hardening
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
RestrictSUIDSGID=yes
LockPersonality=yes
ReadWritePaths=$DATA
UMask=0077

[Install]
WantedBy=multi-user.target
EOF
}
unit innodesk-hbbr "$BASE/bin/hbbr -k _"
unit innodesk-hbbs "$BASE/bin/hbbs -r $RELAY_HOST:21117 -k _"

systemctl daemon-reload
systemctl enable --now innodesk-hbbr.service
systemctl restart innodesk-hbbr.service
sleep 1
systemctl enable --now innodesk-hbbs.service
systemctl restart innodesk-hbbs.service

if command -v ufw >/dev/null && ufw status | grep -q "Status: active"; then
  ufw allow 21115/tcp comment 'InnoDesk hbbs NAT test' >/dev/null
  ufw allow 21116/tcp comment 'InnoDesk hbbs rendezvous' >/dev/null
  ufw allow 21116/udp comment 'InnoDesk hbbs rendezvous' >/dev/null
  ufw allow 21117/tcp comment 'InnoDesk hbbr relay' >/dev/null
fi

for _ in $(seq 1 20); do [ -s "$DATA/id_ed25519.pub" ] && break; sleep 0.5; done
echo "Services: $(systemctl is-active innodesk-hbbs) / $(systemctl is-active innodesk-hbbr)"
echo "Public key: $(cat "$DATA/id_ed25519.pub" 2>/dev/null || echo 'not created yet')"
