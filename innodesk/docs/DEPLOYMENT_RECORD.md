# Deployment record

## 2026-12-10: production server, first install

| Item | Value |
|---|---|
| Host | 194.233.64.22 (Ubuntu 24.04.4, aaPanel). Shared with AgroPOS, MediPOS and other Innobrains sites |
| Hostname | `innodesk.innobrains.pk`, Cloudflare "DNS only", resolves to 194.233.64.22 (switched 2026-12-10) |
| Software | RustDesk Server OSS 1.1.16, official `rustdesk-server-linux-amd64.zip`, SHA-256 `0565c41a…bdcf`, verified before install |
| Method | Native systemd services. Docker was not installed, to keep aaPanel's UFW and iptables rules unchanged |
| Installer | [`innodesk/server/native/install-native.sh`](../server/native/install-native.sh) |
| Services | `innodesk-hbbs`, `innodesk-hbbr`: user `innodesk`, `-k _`, sandboxed, restart always, enabled at boot |
| Data | `/opt/innodesk-server/data` (mode 700). `id_ed25519` (private key, 600, never leaves the server), `db_v2.sqlite3` |
| Public key | `Pl6segHnLrr6reLcy2BWFJSDJmEi+EzI8RGHoOEPij8=` (repository variable `INNODESK_SERVER_KEY`) |
| Relay announced by hbbs | `innodesk.innobrains.pk:21117` |
| Firewall (UFW) | Added: 21115/tcp, 21116/tcp, 21116/udp, 21117/tcp, each commented "InnoDesk". 21118/21119 stay closed. No other rule changed |

### Checks after install

- All four ports answer from the internet; 21118 and 21119 do not.
- No errors in the hbbs/hbbr logs.
- `agropos.innobrains.pk` still answers.
- Re-running the installer kept the same key.

### Backups (set up 2026-12-10)

- [`backup-native.sh`](../server/native/backup-native.sh) runs daily at 03:15 (root crontab). It
  writes a GPG-encrypted archive of the key pair, a consistent SQLite copy and the systemd units to
  `/root/innodesk-backups` (mode 700) and keeps the newest 14.
- Recipient: "Innobrains InnoDesk Server Backup", fingerprint
  `65002C533C8BE5CFD2C334748E6E31E1DA71D109`. Only the public key is on the server.
- The private key, passphrase file and revocation certificate were created on the Innobrains
  workstation in `Documents\InnoDesk-Backup-Key`. Innobrains must move the passphrase to a password
  manager and keep a copy of the private key off that PC.
- Verified: the first backup was copied off the server, and decrypting it with the private key
  shows the server's public key `Pl6segHn…Pij8=`.
- Restore: [`restore-native.sh`](../server/native/restore-native.sh).

### Changes

- 2026-12-10: Cloudflare record set to DNS only, and the relay switched from the IP to
  `innodesk.innobrains.pk:21117`. Ports 21115–21117 are reachable by hostname and the key is
  unchanged.

### Rollback

```
systemctl disable --now innodesk-hbbs innodesk-hbbr
rm /etc/systemd/system/innodesk-hbb{s,r}.service && systemctl daemon-reload
ufw delete allow 21115/tcp; ufw delete allow 21116/tcp; ufw delete allow 21116/udp; ufw delete allow 21117/tcp
# keep /opt/innodesk-server/data unless the server identity is to be destroyed
```
