#!/usr/bin/env bash
# Tes aplikasi lokal: route, PHPUnit, Pint.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

APP=""; FILTER=""
if [ "${1:-}" = "--server" ]; then
  shift
  exec "$(dirname "$0")/test-server.sh" "$@"
fi
while [ $# -gt 0 ]; do
  case "$1" in
    --filter) FILTER="${2:-}"; shift 2 ;;
    -h|--help) echo "Pakai: ./bin/test.sh NAMA-APP [--filter NamaTes] [--server]"; exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done
[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/test.sh absensi-baru"
DIR="$(local_app_dir "$APP")"
[ -f "$DIR/artisan" ] || die "Aplikasi lokal tidak ditemukan: $DIR"

status=0
info "Tes $APP..."
echo "-- route:list"
php_dir "$DIR" artisan route:list >/dev/null || status=1

echo "-- php artisan test"
if [ -n "$FILTER" ]; then
  php_dir "$DIR" artisan test --filter="$FILTER" || status=1
else
  php_dir "$DIR" artisan test || status=1
fi

echo "-- pint"
if [ -f "$DIR/vendor/bin/pint" ]; then
  php_dir "$DIR" vendor/bin/pint --test || status=1
else
  echo "   (pint tidak terpasang, dilewati)"
fi

[ "$status" = "0" ] && ok "Selesai." || die "Ada tes/gaya kode yang gagal."
exit "$status"
