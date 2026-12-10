#!/usr/bin/env bash
# InnoDesk server preflight. READ-ONLY: inspects the VPS and changes nothing.
# Run it before the first deployment and before every upgrade, then keep the output with the
# change record.
#
#   bash scripts/preflight.sh
#
# Exit code 0 = no blocking problem found, 1 = at least one FAIL.
set -u

PORTS_TCP=(21115 21116 21117)
PORTS_UDP=(21116)
PORTS_CLOSED=(21118 21119 21114)
MIN_FREE_GB=5

fail=0
ok()   { printf '  [ OK ] %s\n' "$*"; }
warn() { printf '  [WARN] %s\n' "$*"; }
bad()  { printf '  [FAIL] %s\n' "$*"; fail=1; }
section() { printf '\n== %s\n' "$*"; }

section "System"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  case "${VERSION_ID:-}" in
    24.04) ok "$PRETTY_NAME" ;;
    *) warn "$PRETTY_NAME (tested target is Ubuntu 24.04 LTS)" ;;
  esac
fi
printf '  CPU cores: %s\n' "$(nproc 2>/dev/null || echo '?')"
free -h 2>/dev/null | sed 's/^/  /'
printf '  Load: %s\n' "$(cut -d' ' -f1-3 /proc/loadavg 2>/dev/null)"

section "Disk"
here_free_gb=$(df -BG --output=avail . 2>/dev/null | tail -1 | tr -dc '0-9')
if [ -n "$here_free_gb" ] && [ "$here_free_gb" -ge "$MIN_FREE_GB" ]; then
  ok "${here_free_gb} GB free on the filesystem holding $(pwd)"
else
  bad "only ${here_free_gb:-?} GB free here; need at least ${MIN_FREE_GB} GB"
fi
docker_root=$(docker info --format '{{.DockerRootDir}}' 2>/dev/null || true)
[ -n "$docker_root" ] && df -h "$docker_root" 2>/dev/null | sed 's/^/  /'

section "Docker"
if command -v docker >/dev/null 2>&1; then
  ok "$(docker --version)"
  if docker compose version >/dev/null 2>&1; then ok "$(docker compose version)"; else bad "docker compose plugin missing"; fi
  echo "  Running containers (existing Innobrains services must keep running):"
  docker ps --format '    {{.Names}}\t{{.Image}}\t{{.Status}}' 2>/dev/null || warn "cannot list containers (run as a user in the docker group, or with sudo)"
  if docker ps -a --format '{{.Names}}' 2>/dev/null | grep -qE '^(innodesk-)?hbb[sr]$|^innodesk-hbb[sr]$'; then
    warn "an hbbs/hbbr container already exists: this is an upgrade, not a first install"
  fi
  systemctl is-enabled docker >/dev/null 2>&1 && ok "docker starts at boot" || warn "docker is not enabled at boot (systemctl enable docker)"
else
  bad "docker not installed"
fi

section "Ports InnoDesk needs (must be free, or already used by InnoDesk)"
listeners=$(ss -H -tulpn 2>/dev/null || true)
for p in "${PORTS_TCP[@]}"; do
  line=$(printf '%s\n' "$listeners" | awk -v p=":$p" '$1=="tcp" && $5 ~ p"$"')
  if [ -z "$line" ]; then ok "TCP $p free"
  elif printf '%s' "$line" | grep -q hbb; then ok "TCP $p used by hbbs/hbbr"
  else bad "TCP $p in use: $line"; fi
done
for p in "${PORTS_UDP[@]}"; do
  line=$(printf '%s\n' "$listeners" | awk -v p=":$p" '$1=="udp" && $5 ~ p"$"')
  if [ -z "$line" ]; then ok "UDP $p free"
  elif printf '%s' "$line" | grep -q hbb; then ok "UDP $p used by hbbs"
  else bad "UDP $p in use: $line"; fi
done

section "Firewall"
if command -v ufw >/dev/null 2>&1; then
  ufw_status=$(ufw status verbose 2>/dev/null || echo "needs sudo")
  printf '%s\n' "$ufw_status" | sed 's/^/  /'
  for p in "${PORTS_CLOSED[@]}"; do
    if printf '%s' "$ufw_status" | grep -qE "^$p(/tcp)?\s+ALLOW"; then
      warn "port $p is allowed; InnoDesk does not need it (web client / Pro API)"
    fi
  done
else
  warn "ufw not installed; check the provider firewall and iptables manually"
fi
echo "  Note: the Contabo control panel may have its own firewall; check it as well."

section "Caddy / web (InnoDesk does not touch these)"
if command -v caddy >/dev/null 2>&1 || docker ps --format '{{.Image}}' 2>/dev/null | grep -qi caddy; then
  ok "Caddy present. InnoDesk's hbbs/hbbr traffic is raw TCP/UDP and is NOT proxied through Caddy."
  for f in /etc/caddy/Caddyfile ./Caddyfile; do [ -f "$f" ] && echo "  Caddyfile: $f (not modified)"; done
else
  echo "  Caddy not found on the host (may run elsewhere)."
fi

section "DNS"
if [ -f .env ]; then
  # shellcheck disable=SC1091
  . ./.env
  my_ip=$(curl -4 -fsS --max-time 5 https://api.ipify.org 2>/dev/null || true)
  for h in "${INNODESK_ID_HOST:-}" "${INNODESK_RELAY_HOST:-}"; do
    [ -z "$h" ] && continue
    resolved=$(getent ahostsv4 "$h" 2>/dev/null | awk 'NR==1{print $1}')
    if [ -z "$resolved" ]; then bad "$h does not resolve"
    elif [ -n "$my_ip" ] && [ "$resolved" != "$my_ip" ]; then warn "$h -> $resolved, but this VPS is $my_ip"
    else ok "$h -> $resolved"; fi
  done
else
  warn ".env not found; copy .env.example to .env first for DNS checks"
fi

echo
if [ "$fail" -eq 0 ]; then echo "Preflight: no blocking problems."; else echo "Preflight: FAIL items must be resolved first."; fi
exit "$fail"
