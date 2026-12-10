# Releasing an InnoDesk update

Installed **InnoDesk Support** copies update themselves. **Quick Support** is portable: customers
download the current version from the website each time.

## How installed copies update

- The InnoDesk service checks `https://innodesk.innobrains.pk/updates/innodesk-support.json` 30 s
  after it starts, then every 4 hours.
- It installs only when the signature matches the key built into the app
  (`INNODESK_UPDATE_KEY`), the version is newer than its own, and the downloaded file has the
  exact size and SHA-256 listed in the signed file.
- It waits until no remote session is active, then upgrades silently: MSI installs through
  `msiexec`, exe installs through the exe's `--update`.
- Code: `src/innodesk_update.rs` (and upstream `src/updater.rs`).

## Steps

1. Raise the version and build. In GitHub, go to Actions → InnoDesk Windows x64 → Run workflow:
   - environment `production`;
   - **version** higher than the current one (for example `1.0.1`);
   - editions `both`.
2. Test the installers from that run.
3. Publish (from this repository, on the PC that holds the signing key):

   ```
   python innodesk/tools/publish_update.py --version 1.0.1 --run <run id> --upload
   ```

   It downloads the Support MSI and exe from the run, signs `innodesk-support.json`, and uploads
   the installers first and the metadata last.
4. Update the website downloads as before (`innodesk/web/deploy.sh --release ...`), so new
   customers and Quick Support users get the same version.

## Signing key

- `Documents\InnoDesk-Update-Signing-Key.txt` on the release PC. Only that Windows account can
  read it. **Back it up offline** (for example an encrypted USB drive).
- Whoever holds it can push software to every installed copy, so never commit it, email it or
  paste it anywhere.
- Public half: repository variable `INNODESK_UPDATE_KEY`.
- If the key is lost or leaked:
  1. Create a new key.
  2. Set the new public key.
  3. Build a new version.
  4. Install it by hand on every PC, because existing copies only trust the old key.

## Rolling back

Copies never downgrade. To undo a bad release, publish a fixed, higher version.
