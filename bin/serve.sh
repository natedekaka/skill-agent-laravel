#!/usr/bin/env bash
# Jalankan server pengembangan lokal untuk satu aplikasi.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

APP=""; PORT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --port) PORT="${2:-}"; shift 2 ;;
    -h|--help) echo "Pakai: ./bin/serve.sh NAMA-APP [--port 9341]"; exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done
[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/serve.sh absensi-baru"
DIR="$(local_app_dir "$APP")"
[ -f "$DIR/artisan" ] || die "Aplikasi lokal tidak ditemukan: $DIR"
[ -n "$PORT" ] || PORT="$(local_app_port "$APP")"
[ -n "$PORT" ] || PORT="$(next_local_port)"
local_registry_add "$APP" "$PORT" "$(local_app_mode "$APP")" "$DIR"
serve_local_app "$APP" "$PORT"
