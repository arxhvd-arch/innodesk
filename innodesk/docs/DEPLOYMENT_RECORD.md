# Deployment record

## 2026-12-10: production server, first install

| Item | Value |
|---|---|
| Host | 194.233.64.22 (Ubuntu 24.04.4, aaPanel). Shared with AgroPOS, MediPOS and other Innobrains sites |
| Hostname | `innodesk.innobrains.pk`. **DNS is still proxied by Cloudflare (orange cloud) and must be set to "DNS only"; see below** |
| Software | RustDesk Server OSS 1.1.16, official `rustdesk-server-linux-amd64.zip`, SHA-256 `0565c41a…bdcf`, verified before install |
| Method | Native systemd services. Docker was not installed, to keep aaPanel's UFW and iptables rules unchanged |
| Installer | [`innodesk/server/native/install-native.sh`](../server/native/install-native.sh) |
| Services | `innodesk-hbbs`, `innodesk-hbbr`: user `innodesk`, `-k _`, sandboxed, restart always, enabled at boot |
| Data | `/opt/innodesk-server/data` (mode 700). `id_ed25519` (private key, 600, never leaves the server), `db_v2.sqlite3` |
| Public key | `Pl6segHnLrr6reLcy2BWFJSDJmEi+EzI8RGHoOEPij8=` (repository variable `INNODESK_SERVER_KEY`) |
| Relay announced by hbbs | `194.233.64.22:21117`. Switch to the hostname once DNS is "DNS only" |
| Firewall (UFW) | Added: 21115/tcp, 21116/tcp, 21116/udp, 21117/tcp, each commented "InnoDesk". 21118/21119 stay closed. No other rule changed |

### Checks after install

- All four ports answer from the internet; 21118 and 21119 do not.
- No errors in the hbbs/hbbr logs.
- `agropos.innobrains.pk` still answers.
- Re-running the installer kept the same key.

### Open items

1. **Cloudflare:** set `innodesk.innobrains.pk` to **DNS only**. Remote desktop traffic is raw TCP/UDP
   on ports 21115–21117, which Cloudflare's proxy does not carry. Then change the relay to the
   hostname:
   `bash install-native.sh rustdesk-server-linux-amd64.zip innodesk.innobrains.pk`
   (in `/root/innodesk-deploy`; this keeps the key).
2. **Backup:** there is no encrypted off-server backup of the key pair yet. It needs a GPG public key
   from Innobrains to encrypt to. Losing `id_ed25519` means rebuilding every client.

### Rollback

```
systemctl disable --now innodesk-hbbs innodesk-hbbr
rm /etc/systemd/system/innodesk-hbb{s,r}.service && systemctl daemon-reload
ufw delete allow 21115/tcp; ufw delete allow 21116/tcp; ufw delete allow 21116/udp; ufw delete allow 21117/tcp
# keep /opt/innodesk-server/data unless the server identity is to be destroyed
```
