#!/usr/bin/env bash
# Jalankan tes + pint + route check di server.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

APP=""; FILTER=""
while [ $# -gt 0 ]; do
  case "$1" in
    --filter) FILTER="${2:-}"; shift 2 ;;
    -h|--help) echo "Pakai: ./bin/test.sh NAMA-APP [--filter NamaTes]"; exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done
[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/test.sh absensi-baru"
validate_app_name "$APP"
require_ssh
ssh_run "test -d '$APPS_DIR/$APP'" || die "Aplikasi tidak ada: $APPS_DIR/$APP"

info "Tes $APP..."
ssh_run "APP='$APP' APPS_DIR='$APPS_DIR' FILTER='$FILTER' bash -s" <<'REMOTE'
set -uo pipefail
cd "$APPS_DIR/$APP"
status=0

echo "-- route:list"
php artisan route:list >/dev/null || status=1

echo "-- php artisan test"
if [ -n "${FILTER:-}" ]; then
  php artisan test --filter="$FILTER" || status=1
else
  php artisan test || status=1
fi

echo "-- pint"
if [ -x vendor/bin/pint ]; then
  ./vendor/bin/pint --test || status=1
else
  echo "   (pint tidak terpasang, dilewati)"
fi

exit $status
REMOTE
ok "Selesai."
