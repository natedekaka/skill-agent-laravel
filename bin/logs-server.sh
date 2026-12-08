#!/usr/bin/env bash
# Lihat log service web (systemd user).
set -euo pipefail
source "$(dirname "$0")/lib.sh"

APP=""; LINES=100; FOLLOW=0
while [ $# -gt 0 ]; do
  case "$1" in
    --lines) LINES="${2:-100}"; shift 2 ;;
    -f|--follow) FOLLOW=1; shift ;;
    -h|--help) echo "Pakai: ./bin/logs.sh NAMA-APP [--lines 200] [-f]"; exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done
[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/logs.sh absensi-baru"
validate_app_name "$APP"

if [ "$FOLLOW" = "1" ]; then
  info "Mengikuti log $APP-web (Ctrl+C berhenti)..."
  ssh_run "journalctl --user -u '$APP-web.service' -n '$LINES' -f"
else
  ssh_run "journalctl --user -u '$APP-web.service' -n '$LINES' --no-pager"
fi
