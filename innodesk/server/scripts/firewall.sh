#!/usr/bin/env bash
# UFW rules for the InnoDesk server. Prints the commands by default; applies them only with
# --apply (needs sudo). Existing rules (SSH, HTTP/HTTPS for Caddy, other services) are not touched.
#
#   bash scripts/firewall.sh            # show what would be run
#   sudo bash scripts/firewall.sh --apply
#
# Before --apply on a server where UFW is inactive: make sure SSH is allowed, or enabling UFW will
# lock you out.
set -euo pipefail
rules=(
  "ufw allow 21115/tcp comment 'InnoDesk hbbs NAT test'"
  "ufw allow 21116/tcp comment 'InnoDesk hbbs rendezvous'"
  "ufw allow 21116/udp comment 'InnoDesk hbbs rendezvous'"
  "ufw allow 21117/tcp comment 'InnoDesk hbbr relay'"
)
# 21118/21119 (web client WebSocket) and 21114 (Pro API) are intentionally NOT opened.

if [ "${1:-}" != "--apply" ]; then
  printf '%s\n' "${rules[@]}"
  echo "# (dry run; re-run with --apply to execute)"
  exit 0
fi
command -v ufw >/dev/null || { echo "ufw not installed"; exit 1; }
if ufw status | grep -q "Status: inactive"; then
  echo "UFW is inactive. Enabling it is a separate, deliberate step (allow SSH first):"
  echo "  sudo ufw allow OpenSSH && sudo ufw enable"
fi
for r in "${rules[@]}"; do eval "$r"; done
ufw status numbered
