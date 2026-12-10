# InnoDesk server deployment

The InnoDesk server is unmodified **RustDesk Server OSS 1.1.16** in Docker. It runs two services:

- **hbbs:** ID registration and rendezvous.
- **hbbr:** relays traffic when a direct connection is impossible.

No RustDesk Pro licence is needed.

The kit is in [`innodesk/server/`](../server/):

| File | Purpose |
|---|---|
| `docker-compose.yml` | hbbs and hbbr, host networking, `-k _` key enforcement, auto-restart, log rotation |
| `.env.example` | Pinned image (tag and digest), hostnames, backup recipient |
| `scripts/preflight.sh` | Read-only inspection of the VPS. Run this first |
| `scripts/firewall.sh` | UFW rules. Dry-run by default |
| `scripts/install.sh` | First start, file permissions, prints the public key |
| `scripts/healthcheck.sh` | Containers, ports, key permissions, external reachability |
| `scripts/backup.sh` / `restore.sh` | GPG-encrypted backup and restore of the key pair and database |

## Rules

- **Get written approval before deploying.** Deploy to the production VPS only with approval and
  inside an agreed window. Run `preflight.sh` first and keep its output.
- **Don't disturb what's already running.** Existing containers, Caddy, PostgreSQL and Redis are
  left alone. InnoDesk uses only the ports below, and its traffic is raw TCP/UDP that is never
  proxied through Caddy.
- **Protect the private key.** `data/id_ed25519` is the server's private key:
  - It is never copied into Git, client builds, installers, logs or chat.
  - It leaves the server only inside a GPG-encrypted backup.
  - Losing it means rebuilding and redistributing every client.

## Native install (no Docker)

On a shared server whose firewall is managed by a hosting panel (for example aaPanel with UFW),
installing Docker would add its own iptables rules. There, use
[`native/install-native.sh`](../server/native/install-native.sh) instead. It installs the same
official 1.1.16 binaries, verified by SHA-256, as sandboxed systemd services under a dedicated
user, and opens the same four ports. The production server uses this method; see
[DEPLOYMENT_RECORD.md](DEPLOYMENT_RECORD.md).

## Ports

| Port | Proto | Service | Firewall |
|---|---|---|---|
| 21115 | TCP | hbbs NAT type test | Open |
| 21116 | TCP | hbbs rendezvous | Open |
| 21116 | UDP | hbbs registration and hole punching | Open |
| 21117 | TCP | hbbr relay | Open |
| 21118, 21119 | TCP | WebSocket for the web client | **Closed.** No browser support in v1 |
| 21114 | TCP | Pro web console / API | **Closed.** Doesn't exist in OSS |
| 443 | TCP | Caddy, for the management portal and update downloads (later phases) | Unchanged |

## 1. DNS

Create an **A record** pointing to the VPS's public IPv4 address. Use a TTL of 300 at first, and
raise it once everything is stable.

```
remote.innobrains.pk.   A   <VPS IPv4>
```

`remote.innobrains.pk` is a placeholder, so confirm the real name first. One name can serve
both hbbs and hbbr. The name is compiled into the clients, so changing it later means rebuilding
them. Don't put the record behind Cloudflare's proxy (the orange cloud): it only passes HTTP, so
the record must be "DNS only".

## 2. Preflight (read-only)

```bash
sudo mkdir -p /opt/innodesk && sudo chown "$USER" /opt/innodesk
# copy the innodesk/server folder to /opt/innodesk/server (scp or git sparse checkout)
cd /opt/innodesk/server
cp .env.example .env && chmod 600 .env && nano .env
bash scripts/preflight.sh | tee preflight-$(date +%F).log
```

Resolve every `FAIL` before continuing. `WARN` items need a decision. Also check the Contabo
panel firewall, if one is in use.

## 3. Firewall

```bash
bash scripts/firewall.sh            # review
sudo bash scripts/firewall.sh --apply
```

If UFW is inactive, allow SSH before enabling it (`sudo ufw allow OpenSSH && sudo ufw enable`).
Enabling a firewall on a live server is a separate decision. Check the ports that the existing
services need first.

## 4. Start

```bash
bash scripts/install.sh
bash scripts/healthcheck.sh
```

`install.sh` prints the **public** key. Set the GitHub repository variables under
**Settings → Secrets and variables → Actions → Variables**, then run the build with
`environment: production`.

| Variable | Example |
|---|---|
| `INNODESK_ID_SERVER` | `remote.innobrains.pk` |
| `INNODESK_RELAY_SERVER` | `remote.innobrains.pk` (optional: hbbs announces it anyway) |
| `INNODESK_SERVER_KEY` | contents of `data/id_ed25519.pub` |
| `INNODESK_CONFIG_VERSION` | `prod-1` |

Both services restart automatically after a reboot. The Docker daemon must be enabled at boot
(`systemctl enable docker`), and `preflight.sh` checks this.

## 5. Back up immediately

```bash
gpg --import innobrains-backup-public.asc   # the backup key's PUBLIC half
nano .env                                    # BACKUP_GPG_RECIPIENT=<key id or e-mail>
bash scripts/backup.sh
```

Copy the `.gpg` file and its `.sha256` file off the server. The GPG private key that can decrypt
backups belongs in the company's key custody, not on the VPS. For a daily backup, add a cron job,
for example `0 3 * * * cd /opt/innodesk/server && bash scripts/backup.sh >> backups/backup.log 2>&1`.

## Upgrade

1. Read the rustdesk-server release notes for the new version.
2. Run `preflight.sh` and `backup.sh`.
3. Get the new version's digest:
   `docker buildx imagetools inspect rustdesk/rustdesk-server:<ver>`. Update
   `RUSTDESK_SERVER_IMAGE` in `.env`, and in `.env.example` in the repository.
4. Run `docker compose pull && docker compose up -d`, then `healthcheck.sh`.
5. Test one connection with the Support and Quick Support editions.

The key and database live in `data/`, outside the containers, so an upgrade never changes the
server identity.

## Rollback

1. Put the previous `RUSTDESK_SERVER_IMAGE` line back in `.env`.
2. Run `docker compose up -d`.
3. If the database became incompatible, run `restore.sh` with the backup taken before the
   upgrade.

## Troubleshooting

| Symptom | Check |
|---|---|
| Client stays "Connecting to server" | Run `healthcheck.sh --remote` from outside. Check the DNS record, UFW and the Contabo firewall. UDP 21116 must be open |
| Client shows "Key mismatch" or can't register | The client was built with a different `INNODESK_SERVER_KEY`. Compare with `data/id_ed25519.pub` |
| Connections work only through the relay | Normal behind CGNAT or symmetric NAT. Port 21117 must be reachable |
| `hbbr` logs "invalid key" | The relay is getting a client with the wrong key. Same fix as a key mismatch |
| The key changed after a migration | `data/` wasn't carried over. Restore it from backup, because clients won't accept a new key |
| Logs | `docker compose logs -f hbbs hbbr`. The logs are rotated at 20 MB × 5 |
