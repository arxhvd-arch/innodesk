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

## 2026-12-10: website (Laravel)

- `innodesk.innobrains.pk` serves the Laravel site in [`innodesk/web`](../web/), deployed with
  `bash innodesk/web/deploy.sh [--release <dir>]`.
- The site root is `/www/wwwroot/innodesk.innobrains.pk`, and nginx serves its `public/` folder.
- **Changed in aaPanel's nginx files:**
  - The `root` line in `vhost/nginx/innodesk.innobrains.pk.conf` now points to `.../public`.
  - The Laravel `try_files` rule was added to `vhost/rewrite/innodesk.innobrains.pk.conf`.
  - Backups of both are in `/root/innodesk-deploy/*.bak-<time>`.
- **Let's Encrypt:** `public/.well-known` is a symlink to `../.well-known`, so aaPanel renewals keep
  working (tested).
- **Staff page:** ~~`/staff/` behind HTTP basic auth~~. Replaced on 2026-12-10; see "Staff
  downloads moved into the portal" below.
- **No database:** the site uses no database, sessions or cookies.
- **Backups:** each deploy archives the previous site to `/www/backup/innodesk-site/`, keeping the
  last 10.

## 2026-12-10: download speed fixes

**Problem.** Customers in Pakistan got about 25–35 KB/s from the Singapore server. Their own lines
reach 2.1 MB/s to Google's CDN. The server showed more than 26,000 TCP retransmissions to one
client, with a round trip of 330–380 ms. Chrome stayed at 0 bytes and the downloads were cancelled.

1. **BBR congestion control** (owner approved):
   - Files: `/etc/sysctl.d/99-innodesk-bbr.conf` (`tcp_congestion_control=bbr`,
     `default_qdisc=fq`) and `/etc/modules-load.d/innodesk-bbr.conf`.
   - Previous values: `cubic` / `fq_codel`, saved in `/root/innodesk-deploy/tcp-before-bbr.txt`.
     Revert steps are written inside the sysctl file.
   - Result: the same download went from 33 KB/s to 660–890 KB/s. All sites kept answering
     normally.
2. **Cloudflare-cached download host** `download.innobrains.pk` (DNS record proxied):
   - nginx site `vhost/nginx/download.innobrains.pk.conf`. It serves only `/downloads/`
     (`Cache-Control: public, max-age=86400`) and redirects everything else to the main site.
   - The origin currently uses a self-signed certificate, which works because the zone's SSL
     mode is "Full". Before switching the zone to "Full (strict)", replace it with a Cloudflare
     Origin CA certificate.
   - The website links to `https://download.innobrains.pk/downloads/<file>?v=<sha256[0:12]>`.
     A new release changes the hash, so Cloudflare cannot serve a stale cached copy.
   - Result: cache HIT from Karachi (KHI), with the 24.9 MB installer downloading in about 5 s
     (4.8–5.9 MB/s). SHA-256 verified.
   - Staff (Support edition) downloads are not on this host. They are served from the staff
     portal (`/admin/downloads`), not cached.

## 2026-12-10: staff portal and API (phase 7)

- **URL:** `https://innodesk.innobrains.pk/admin`, served by the same Laravel app
  ([`innodesk/web`](../web/)).
- **Database:** PostgreSQL 16 database `innodesk` with its own role `innodesk`. The password was
  generated on the server and lives only in the site's `.env` (mode 640). A backup of the previous
  `.env` is in `/root/innodesk-deploy/web-env.bak-*`.
- **First account:** Super Admin `admin@innobrains.pk`, created with a temporary password that was
  handed over in a file. At first sign-in the user must set their own password and an authenticator
  app.
- **Security:**
  - Only `/admin` uses sessions. The cookie is scoped to `/admin` and is Secure, HttpOnly,
    SameSite=Strict and encrypted, and the session expires after 60 minutes idle.
  - There is no public registration.
  - TOTP is optional per account (turned on or off from the Account page; turning it off needs
    the current password). When it is on, the portal and the app ask for a code, and a code
    cannot be used twice. Set `INNODESK_REQUIRE_2FA=true` to make it mandatory again.
  - Sign-in is limited to 5 attempts per minute per email and IP.
  - Every response sends a strict CSP and `X-Frame-Options: DENY`.
  - Every action is written to the audit log.
- **API:** `/api/v1` uses Sanctum tokens that expire after 30 days and carry the `support-app`
  ability.
  - Session events are idempotent per `event_id`.
  - The app's timestamps are accepted only within a sane window.
  - A technician can only write to their own sessions.
- **Cron (root):**
  - `server-status.sh` runs every minute and writes `storage/app/server-status.json` for the
    dashboard.
  - `artisan schedule:run` runs as `www` and closes sessions that went silent for 10 minutes.
- **Data limitation:** session records are reported by the InnoDesk Support app. RustDesk Server
  OSS does not record who connected to whom, and the panel labels the data as reported.

## 2026-12-10: staff downloads moved into the portal

- **Why:** staff were asked for a second username and password (nginx basic auth on `/staff/`)
  even when they were already signed in to the portal.
- **Now:** a signed-in staff member opens **Downloads** in the portal sidebar
  (`/admin/downloads`). This needs any active role and no second password.
  - Each download is written to the audit log as `download.support`.
  - Laravel checks the session, then hands the file to nginx with `X-Accel-Redirect`
    (`INNODESK_X_ACCEL=true` in `.env`).
- **Files:** the Support MSI and portable exe moved from `public/staff/` to
  `storage/app/releases/` (`www:www`, mode 750). They cannot be reached by URL directly.
- **nginx** (`extension/innodesk.innobrains.pk/innodesk-site.conf`; the previous file is backed
  up as `/root/innodesk-deploy/innodesk-site.conf.bak-*`):
  - `location ^~ /staff/` now returns 302 to `/admin/downloads`.
  - `location ^~ /_innodesk_releases/` is `internal`, has an alias to `storage/app/releases/` and
    sends `Cache-Control: no-store, private`.
- **Removed:**
  - `vhost/nginx/innodesk-staff.htpasswd` (deleted);
  - the `site:staff-page` command and the static staff page.
- **deploy.sh:**
  - Release `releases/` goes to `storage/app/releases`.
  - The releases folder is excluded from code and backup archives.
- **Checks run in production:**
  - Anonymous requests to `/admin/downloads` and `/admin/downloads/support-msi` get a 302 to the
    login page.
  - `/_innodesk_releases/...` and `/storage/app/releases/...` return 404.
  - Signed in as a temporary technician account (deleted afterwards), the page loads and the MSI
    downloads: 200, attachment, 26,538,300 bytes, SHA-256 `039744170a8cd749…`, which matches the
    build.
  - The audit log keeps that account's sign-in and download entries; its user row is gone.

## 2026-12-11: verified technician check

- **New endpoint:** `POST /api/v1/verify` (public, 60 requests per minute per IP).
  - Input: `{customer_peer_id, technician_peer_id}`.
  - Returns `verified: true` only when an active staff member's Support app reported a session
    from that technician device to that customer in the last 5 minutes, and the session has not
    ended.
  - The answer carries only the staff member's name and role. It is signed with Ed25519 and valid
    for 10 minutes.
  - Each session is marked `verified` and written to the audit log once (`session.verified`).
- **Signing key:** `storage/app/verify-ed25519.key`, owned by `www`, mode 600.
  - It was created by `php artisan innodesk:verify-key --generate`, which `deploy.sh` runs and
    which never replaces an existing key.
  - The public key is the repository variable `INNODESK_VERIFY_KEY`. Apps built with it reject
    unsigned or altered answers.
  - **If the key is lost, every app must be rebuilt with a new public key.**
  - It is included in the daily GPG backup (`backup-native.sh` now also adds the portal key and a
    `pg_dump` of the `innodesk` database).
- **Repository variables added:**
  - `INNODESK_PORTAL_URL=https://innodesk.innobrains.pk`
  - `INNODESK_VERIFY_KEY` (public key)
- **Hardening:**
  - `/www/backup/innodesk-site` is now `700`, and its archives are `600`. They were world-readable
    and contain `.env`.
  - `deploy.sh` keeps them that way.
- **Known limitation:** the technician device ID that the customer's app sees comes from the
  connecting app itself. Someone with a modified client who knows a real technician's device ID
  could show as verified only while that technician is connecting to the same customer. The
  window is at most 5 minutes, and the session must not have ended.

## 2026-12-11: release 1.0.1 (Navy Desktop design, automatic updates)

- **Builds:** GitHub Actions run 48649100530, version 1.0.1. Run 48649079307 is the 1.0.0 build
  from the same commit, used for update testing.
- **Website** (`deploy.sh --release ... --version 1.0.1`):
  - Quick Support exe: SHA-256 `c4a9c1329fbcd20c…`, public, served through
    download.innobrains.pk (`?v=c4a9c1329fbc`).
  - Support exe `c97864b935fa2f35…` and MSI `f5b089a827aca091…`: staff only, at Admin → Downloads.
  - The home page and llms files now report version 1.0.1 from `downloads/latest.json`.
- **Update channel:**
  - `https://innodesk.innobrains.pk/updates/innodesk-support.json` (+ `.sig`), version 1.0.1,
    signed with the InnoDesk update key. The public key is `INNODESK_UPDATE_KEY`; the private key
    is in the owner's Documents.
  - Files are in `public/updates/` on the server, owned by `www:www`.
- **Checked from outside:**
  - The signature verifies with the compiled-in key.
  - The MSI and exe sizes and SHA-256 match the signed metadata.
  - The public download link serves the new file.
  - Staff downloads redirect anonymous users to login.
  - MSI ProductVersion is 1.0.1 against 1.0.0, with the same UpgradeCode
    `{2032062D-0571-53B5-82D8-AD6811F976A3}`.
- **Not yet observed:** an installed 1.0.0 upgrading itself to 1.0.1. Installing the MSI on the
  test PC needs the owner's UAC approval. Copies installed before 1.0.0 (without the updater)
  must be updated once by hand.
