#!/usr/bin/env bash
# Jalankan php artisan untuk aplikasi lokal.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

[ $# -ge 2 ] || die "Pakai: ./bin/artisan.sh NAMA-APP PERINTAH [arg...]"
APP="$1"; shift
DIR="$(local_app_dir "$APP")"
[ -f "$DIR/artisan" ] || die "Aplikasi lokal tidak ditemukan: $DIR"
php_dir "$DIR" artisan "$@"
