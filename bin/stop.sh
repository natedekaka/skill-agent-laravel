#!/usr/bin/env bash
# Hentikan server pengembangan lokal.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

if [ "${1:-}" = "--all" ]; then
  shopt -s nullglob
  stopped=0
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    stop_local_app "$name"
    ok "Dihentikan: $name"
    stopped=$((stopped + 1))
  done < <(podman ps --format '{{.Names}}' 2>/dev/null | sed -n 's/-dev$//p')
  [ "$stopped" -gt 0 ] || warn "Tidak ada container dev yang berjalan."
  exit 0
fi

[ -n "${1:-}" ] || die "Pakai: ./bin/stop.sh NAMA-APP  (atau --all)"
APP="$1"
stop_local_app "$APP"
ok "Server lokal '$APP' dihentikan."
