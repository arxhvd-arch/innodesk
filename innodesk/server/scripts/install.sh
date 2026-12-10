#!/usr/bin/env bash
# First-time start of the InnoDesk server (hbbs + hbbr). Run from innodesk/server/ on the VPS,
# after preflight.sh passes and with written approval for the deployment.
#
#   bash scripts/install.sh
#
# Idempotent: re-running keeps the existing key and database.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] || { echo "Missing .env: cp .env.example .env, edit it, chmod 600 .env"; exit 1; }
chmod 600 .env

# The data folder holds the server's private key: owner-only.
mkdir -p data
chmod 700 data

docker compose config --quiet
docker compose pull
docker compose up -d

# hbbs writes id_ed25519 / id_ed25519.pub on first start.
for _ in $(seq 1 30); do
  [ -s data/id_ed25519.pub ] && break
  sleep 1
done
[ -s data/id_ed25519.pub ] || { echo "hbbs did not create data/id_ed25519.pub; check: docker compose logs hbbs"; exit 1; }
chmod 600 data/id_ed25519
chmod 644 data/id_ed25519.pub

echo
echo "Server started. PUBLIC key (safe to share; set it as the INNODESK_SERVER_KEY repository variable):"
echo
cat data/id_ed25519.pub
echo
echo
echo "Next: bash scripts/healthcheck.sh, then make an encrypted backup: bash scripts/backup.sh"
echo "The PRIVATE key is data/id_ed25519. It never leaves this server except inside encrypted backups."
