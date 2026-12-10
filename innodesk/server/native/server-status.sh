#!/usr/bin/env bash
# Writes InnoDesk server health for the admin panel (root cron, every minute):
#   * * * * * /bin/bash /root/innodesk-deploy/server-status.sh
# PHP cannot read /proc or systemd under aaPanel's open_basedir, so this script measures and the
# panel only displays (with the measurement time).
set -u
OUT=/www/wwwroot/innodesk.innobrains.pk/storage/app/server-status.json
hbbs=$(systemctl is-active innodesk-hbbs 2>/dev/null)
hbbr=$(systemctl is-active innodesk-hbbr 2>/dev/null)
read -r l1 l5 l15 _ < /proc/loadavg
cpus=$(nproc)
mem_total=$(awk '/MemTotal/{print $2}' /proc/meminfo)
mem_avail=$(awk '/MemAvailable/{print $2}' /proc/meminfo)
disk=$(df -P / | awk 'NR==2{print $2" "$3" "$5}')
peers=$(sqlite3 -readonly /opt/innodesk-server/data/db_v2.sqlite3 "select count(*) from peer;" 2>/dev/null || echo null)
relays=$(ss -Htn state established "( sport = :21117 )" 2>/dev/null | wc -l)
read -r rx tx < <(awk -F'[: ]+' 'NR>2 && $2!="lo"{rx+=$3; tx+=$11} END{print rx, tx}' /proc/net/dev)
uptime_s=$(cut -d. -f1 /proc/uptime)
set -- $disk
tmp=$(mktemp)
cat > "$tmp" <<JSON
{"time": $(date +%s), "hbbs": "$hbbs", "hbbr": "$hbbr", "load": [$l1, $l5, $l15], "cpus": $cpus,
 "mem_total_kb": $mem_total, "mem_available_kb": $mem_avail, "disk_total_kb": $1, "disk_used_kb": $2,
 "disk_used_pct": "${3%\%}", "registered_devices": $peers, "relay_connections": $relays,
 "net_rx_bytes": ${rx:-0}, "net_tx_bytes": ${tx:-0}, "uptime_s": $uptime_s}
JSON
chown www:www "$tmp" && chmod 644 "$tmp" && mv "$tmp" "$OUT"
