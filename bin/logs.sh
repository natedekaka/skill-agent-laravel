#!/usr/bin/env bash
# Log server dev aplikasi lokal (container atau native).
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

APP=""; LINES=100; FOLLOW=0
if [ "${1:-}" = "--server" ]; then
  shift
  exec "$(dirname "$0")/logs-server.sh" "$@"
fi
while [ $# -gt 0 ]; do
  case "$1" in
    --lines) LINES="${2:-100}"; shift 2 ;;
    -f|--follow) FOLLOW=1; shift ;;
    -h|--help) echo "Pakai: ./bin/logs.sh NAMA-APP [--lines 200] [-f] [--server]"; exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done
[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/logs.sh absensi-baru"

if podman container exists "$APP-dev" 2>/dev/null; then
  if [ "$FOLLOW" = "1" ]; then
    exec podman logs -f --tail "$LINES" "$APP-dev"
  else
    podman logs --tail "$LINES" "$APP-dev"
  fi
elif [ -f "$(local_dev_log_file "$APP")" ]; then
  if [ "$FOLLOW" = "1" ]; then
    exec tail -n "$LINES" -f "$(local_dev_log_file "$APP")"
  else
    tail -n "$LINES" "$(local_dev_log_file "$APP")"
  fi
else
  die "Tidak ada log untuk '$APP'. Apakah server dev berjalan? ./bin/serve.sh $APP"
fi
