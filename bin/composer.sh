#!/usr/bin/env bash
# Jalankan composer untuk aplikasi lokal.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

[ $# -ge 2 ] || die "Pakai: ./bin/composer.sh NAMA-APP PERINTAH [arg...]"
APP="$1"; shift
DIR="$(local_app_dir "$APP")"
[ -f "$DIR/composer.json" ] || die "Aplikasi lokal tidak ditemukan: $DIR"
composer_dir "$DIR" "$@"
