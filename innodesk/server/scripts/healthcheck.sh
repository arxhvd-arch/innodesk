#!/usr/bin/env bash
# InnoDesk server health check. Read-only. Exit 0 = healthy.
#
#   bash scripts/healthcheck.sh            # on the VPS
#   bash scripts/healthcheck.sh --remote   # from another Linux machine: port reachability only
set -u
cd "$(dirname "$0")/.."
# shellcheck disable=SC1091
[ -f .env ] && . ./.env
host="${INNODESK_ID_HOST:-}"
fail=0
ok()  { printf '  [ OK ] %s\n' "$*"; }
bad() { printf '  [FAIL] %s\n' "$*"; fail=1; }

tcp_open() { timeout 5 bash -c "exec 3<>/dev/tcp/$1/$2" 2>/dev/null; }

if [ "${1:-}" != "--remote" ]; then
  echo "== Containers"
  for c in innodesk-hbbs innodesk-hbbr; do
    state=$(docker inspect -f '{{.State.Status}} restarts={{.RestartCount}} policy={{.HostConfig.RestartPolicy.Name}}' "$c" 2>/dev/null)
    case "$state" in running*) ok "$c $state" ;; *) bad "$c ${state:-missing}" ;; esac
  done
  echo "== Listening"
  listeners=$(ss -H -tuln 2>/dev/null)
  for spec in tcp:21115 tcp:21116 udp:21116 tcp:21117; do
    proto=${spec%%:*}; port=${spec##*:}
    if printf '%s\n' "$listeners" | awk -v pr="$proto" -v p=":$port" '$1==pr && $5 ~ p"$"' | grep -q .; then ok "$proto $port"; else bad "$proto $port not listening"; fi
  done
  echo "== Key"
  if [ -s data/id_ed25519 ] && [ -s data/id_ed25519.pub ]; then
    perms=$(stat -c '%a' data/id_ed25519)
    [ "$perms" = "600" ] && ok "private key present, mode 600" || bad "data/id_ed25519 mode is $perms; run chmod 600"
    printf '  Public key: %s\n' "$(cat data/id_ed25519.pub)"
  else
    bad "key files missing in data/"
  fi
  echo "== Recent errors (last 200 log lines)"
  docker compose logs --tail 200 2>/dev/null | grep -iE 'error|panic|fatal' | tail -5 | sed 's/^/  /' || true
fi

if [ -n "$host" ]; then
  echo "== Reachability of $host (from this machine)"
  for p in 21115 21116 21117; do
    if tcp_open "$host" "$p"; then ok "tcp $host:$p"; else bad "tcp $host:$p unreachable"; fi
  done
  for p in 21118 21119; do
    if tcp_open "$host" "$p"; then printf '  [WARN] tcp %s:%s is reachable; it should be closed\n' "$host" "$p"; fi
  done
  echo "  (UDP 21116 cannot be checked this way; a client showing 'Ready' confirms it.)"
fi

exit "$fail"
