#!/usr/bin/env bash
# Deploy the InnoDesk Laravel website to innodesk.innobrains.pk (an aaPanel site; SSH host alias via --host).
#
#   bash innodesk/web/deploy.sh [--release <dir-with-installers>] [--host agropos]
#
# --release: folder holding InnoDesk-QuickSupport-x64.exe, InnoDesk-Support-x64.exe and
#            InnoDesk-Support-x64.msi (e.g. from `gh run download <run> -n InnoDesk-...-production`).
#            Quick Support is published at /downloads/ (public); the Support edition goes to
#            storage/app/releases/ and is served only to signed-in staff at /admin/downloads.
#
# Server layout: /www/wwwroot/innodesk.innobrains.pk is the Laravel root; nginx serves public/.
# Each deploy first archives the current site (without installers) to /www/backup/innodesk-site/.
set -euo pipefail
HOST=agropos
RELEASE=""
VERSION="1.0.0"
while [ $# -gt 0 ]; do
  case "$1" in
    --release) RELEASE="$2"; shift 2 ;;
    --version) VERSION="$2"; shift 2 ;;
    --host) HOST="$2"; shift 2 ;;
    *) echo "unknown argument $1"; exit 1 ;;
  esac
done
HERE="$(cd "$(dirname "$0")" && pwd)"
SITE=/www/wwwroot/innodesk.innobrains.pk
PHP=/www/server/php/84/bin/php
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

# 1. Code (no vendor, no local env or caches)
tar -C "$HERE" --exclude=./vendor --exclude=./node_modules --exclude=./.env --exclude=./.git \
  --exclude=./storage/logs/* --exclude=./storage/framework/cache/data/* \
  --exclude=./storage/framework/sessions/* --exclude=./storage/framework/views/* \
  --exclude=./public/staff --exclude=./public/downloads --exclude=./tests --exclude=./deploy.sh \
  --exclude=./database/database.sqlite --exclude=./storage/app/server-status.json \
  --exclude=./storage/app/private --exclude=./storage/app/public --exclude=./storage/app/releases \
  --exclude=./storage/app/verify-ed25519.key -czf "$STAGE/code.tgz" .

# 2. Installers + manifests
if [ -n "$RELEASE" ]; then
  python "$HERE/tools/release_manifest.py" --release "$RELEASE" --out "$STAGE/rel" --version "$VERSION"
  tar -C "$STAGE/rel" -czf "$STAGE/release.tgz" .
fi

scp -q "$STAGE/code.tgz" "$HOST:/tmp/innodesk-code.tgz"
scp -q "$HERE/../server/native/server-status.sh" "$HOST:/tmp/innodesk-server-status.sh"
[ -n "$RELEASE" ] && scp -q "$STAGE/release.tgz" "$HOST:/tmp/innodesk-release.tgz"

ssh "$HOST" "SITE=$SITE PHP=$PHP HAS_RELEASE=$([ -n "$RELEASE" ] && echo 1 || echo 0) bash -s" <<'REMOTE'
set -euo pipefail
cd "$SITE"
# Backups hold .env and the signing key: root only.
mkdir -p /www/backup/innodesk-site && chmod 700 /www/backup/innodesk-site
( umask 077; tar --exclude=./public/downloads --exclude=./storage/app/releases --exclude=./vendor \
    -czf "/www/backup/innodesk-site/site-$(date -u +%Y%m%dT%H%M%SZ).tgz" -C "$SITE" . 2>/dev/null || true )
chmod 600 /www/backup/innodesk-site/site-*.tgz
ls -1t /www/backup/innodesk-site/site-*.tgz | tail -n +11 | xargs -r rm -f

# First Laravel deploy: remove the earlier static site (aaPanel's own files stay).
rm -rf index.html download.html legal.html assets staff downloads

tar -xzf /tmp/innodesk-code.tgz -C "$SITE" --no-same-owner && rm -f /tmp/innodesk-code.tgz
if [ "$HAS_RELEASE" = 1 ]; then
  rel=$(mktemp -d); tar -xzf /tmp/innodesk-release.tgz -C "$rel" --no-same-owner && rm -f /tmp/innodesk-release.tgz
  rm -rf public/downloads storage/app/releases
  mv "$rel/downloads" public/downloads
  mkdir -p storage/app && mv "$rel/releases" storage/app/releases
  rm -rf "$rel"
fi
rm -rf public/staff   # old basic-auth staff page (replaced by /admin/downloads)

"$PHP" /usr/local/bin/composer install --no-dev --optimize-autoloader --no-interaction --quiet
[ -f .env ] || cp .env.example .env
grep -q '^APP_KEY=base64:' .env || "$PHP" artisan key:generate --force
mkdir -p storage/framework/{cache/data,sessions,views} storage/logs bootstrap/cache storage/app
"$PHP" artisan migrate --force
# Signing key for "verified technician" answers: created once, never replaced (apps embed its public key).
"$PHP" artisan innodesk:verify-key --generate >/dev/null
"$PHP" artisan config:cache >/dev/null
"$PHP" artisan route:cache >/dev/null
"$PHP" artisan view:cache >/dev/null

# Let's Encrypt renewals (aaPanel) write to $SITE/.well-known; nginx serves public/.
mkdir -p "$SITE/.well-known"
[ -e public/.well-known ] || ln -s "$SITE/.well-known" public/.well-known

# .user.ini is aaPanel's (immutable); leave it as it is.
find "$SITE" -mindepth 1 ! -name .user.ini -exec chown -h www:www {} +
find "$SITE" -path "$SITE/vendor" -prune -o -type d -exec chmod 755 {} +
chmod -R ug+rwX storage bootstrap/cache
chmod 600 storage/app/verify-ed25519.key

# Cron (root): server status for the admin panel, Laravel scheduler as the web user.
install -m 750 /tmp/innodesk-server-status.sh /root/innodesk-deploy/server-status.sh 2>/dev/null || true
( crontab -l 2>/dev/null | grep -v -e innodesk-deploy/server-status.sh -e 'innodesk.innobrains.pk && .*schedule:run'
  echo "* * * * * /bin/bash /root/innodesk-deploy/server-status.sh >/dev/null 2>&1"
  echo "* * * * * cd $SITE && runuser -u www -- $PHP artisan schedule:run >/dev/null 2>&1"
) | crontab -
/bin/bash /root/innodesk-deploy/server-status.sh || true
echo "deployed $(date -u +%FT%TZ)"
REMOTE
