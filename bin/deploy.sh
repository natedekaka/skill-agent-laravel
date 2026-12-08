#!/usr/bin/env bash
# Sinkron kode lokal -> server, lalu install/migrate/restart.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

APP=""; SRC=""; NO_MIGRATE=0; SEED=0; DEV=1; NO_RESTART=0; PRUNE=0; DRY=0; CACHE=0

while [ $# -gt 0 ]; do
  case "$1" in
    --path) SRC="${2:-}"; shift 2 ;;
    --no-migrate) NO_MIGRATE=1; shift ;;
    --seed) SEED=1; shift ;;
    --no-dev) DEV=0; shift ;;
    --no-restart) NO_RESTART=1; shift ;;
    --prune) PRUNE=1; shift ;;
    --cache) CACHE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    -h|--help)
      cat <<'EOF'
Sinkron kode lokal ke server lalu migrate + restart.

Pakai:
  ./bin/deploy.sh NAMA-APP [opsi]

Opsi:
  --path DIR     sumber lokal (default ~/Work/NAMA-APP)
  --no-migrate   lewati php artisan migrate
  --seed         jalankan db:seed --force
  --no-dev       composer install --no-dev
  --no-restart   jangan restart service web
  --prune        hapus file remote yang tidak ada di lokal (hati-hati)
  --cache        php artisan optimize (config/route/view cache)
  --dry-run      tampilkan rsync, tidak mengubah server

Catatan: .env, vendor, node_modules, .git, dan storage runtime tidak disinkronkan.
EOF
      exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done

[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/deploy.sh absensi-baru"
validate_app_name "$APP"
SRC="${SRC:-$HOME/Work/$APP}"
[ -d "$SRC" ] || die "Sumber lokal tidak ditemukan: $SRC (pakai --path)"
require_ssh
ssh_run "test -d '$APPS_DIR/$APP'" || die "Aplikasi tidak ada di server: $APPS_DIR/$APP"

RSYNC_ARGS=(-az --human-readable
  --exclude '.env' --exclude '.env.*' --exclude 'vendor/' --exclude 'node_modules/'
  --exclude '.git/' --exclude 'storage/logs/*' --exclude 'storage/framework/cache/*'
  --exclude 'storage/framework/sessions/*' --exclude 'storage/framework/views/*'
  --exclude 'storage/app/private/*' --exclude 'database/*.sqlite'
)
[ "$PRUNE" = "1" ] && RSYNC_ARGS+=(--delete)
[ "$DRY" = "1" ] && RSYNC_ARGS+=(--dry-run)

info "Sinkron $SRC -> $SSH_HOST:$APPS_DIR/$APP"
rsync "${RSYNC_ARGS[@]}" "$SRC/" "$SSH_HOST:$APPS_DIR/$APP/"

[ "$DRY" = "1" ] && { warn "Dry run selesai (tidak ada perubahan remote)."; exit 0; }

COMPOSER_FLAGS="--no-interaction --prefer-dist --optimize-autoloader"
[ "$DEV" = "1" ] || COMPOSER_FLAGS="$COMPOSER_FLAGS --no-dev"

info "Install, migrate, restart di server..."
ssh_run "APP='$APP' APPS_DIR='$APPS_DIR' NO_MIGRATE='$NO_MIGRATE' SEED='$SEED' NO_RESTART='$NO_RESTART' CACHE='$CACHE' COMPOSER_FLAGS='$COMPOSER_FLAGS' bash -s" <<'REMOTE'
set -euo pipefail
cd "$APPS_DIR/$APP"
echo "-- composer install"
composer install $COMPOSER_FLAGS
if [ "$NO_MIGRATE" != "1" ]; then
  echo "-- migrate"
  php artisan migrate --force
fi
if [ "$SEED" = "1" ]; then
  echo "-- seed"
  php artisan db:seed --force
fi
# Symlink public/storage dari lokal bisa menunjuk path mesin lokal (mis. /app/...);
# buat ulang yang benar di server agar file upload (logo, dll) terlayani.
rm -f public/storage
php artisan storage:link >/dev/null 2>&1 || true
php artisan optimize:clear >/dev/null
if [ "$CACHE" = "1" ]; then
  echo "-- optimize (cache)"
  php artisan optimize
fi
if [ "$NO_RESTART" != "1" ]; then
  echo "-- restart web"
  systemctl --user restart "$APP-web.service"
fi
PORT=$(grep -oP 'port=\K[0-9]+' "$HOME/.config/systemd/user/$APP-web.service" 2>/dev/null | head -1 || true)
if [ -n "${PORT:-}" ]; then
  for _ in $(seq 1 20); do
    CODE=$(curl -sS -m 3 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/" 2>/dev/null || echo 000)
    [ "$CODE" = "200" ] && break
    sleep 1
  done
  echo "-- health http://127.0.0.1:$PORT/ -> $CODE"
fi
REMOTE

ok "Deploy $APP selesai."
