#!/usr/bin/env bash
# Status aplikasi lokal: server dev, port, HTTP.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

if [ "${1:-}" = "--server" ]; then
  shift
  exec "$(dirname "$0")/status-server.sh" "$@"
fi
[ $# -gt 0 ] && { [ "$1" = "-h" ] || [ "$1" = "--help" ]; } && {
  cat <<'EOF'
Pakai:
  ./bin/status.sh              status semua aplikasi lokal
  ./bin/status.sh NAMA-APP     status satu aplikasi
  ./bin/status.sh --server     status aplikasi di server debian6
EOF
  exit 0
}

FILTER="${1:-}"
[ -f "$LOCAL_PORTS_FILE" ] || { warn "Registry lokal belum ada: $LOCAL_PORTS_FILE"; exit 0; }

printf '%-22s %-6s %-10s %-5s %-18s\n' "APLIKASI" "PORT" "SERVER" "HTTP" "LOKASI"
printf '%-22s %-6s %-10s %-5s %-18s\n' "----------------------" "------" "----------" "-----" "------------------"

found=0
while IFS=$'\t' read -r app port mode path; do
  case "$app" in ''|'#'*) continue ;; esac
  [ -n "${FILTER:-}" ] && [ "$app" != "$FILTER" ] && continue
  found=1
  running="$(local_app_running_label "$app")"
  code="-"
  if [ -n "$port" ]; then
    code="$(curl -sS -m 2 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/" 2>/dev/null || true)"
    [ -n "$code" ] || code=000
  fi
  printf '%-22s %-6s %-10s %-5s %-18s\n' "$app" "${port:--}" "$running" "$code" "${path:--}"
done < <(awk -F'\t' 'NF>=4 && $1 !~ /^#/' "$LOCAL_PORTS_FILE")

[ "$found" = "0" ] && warn "Belum ada aplikasi lokal di $LOCAL_PORTS_FILE"

echo
echo "-- container dev --"
podman ps --filter 'name=-dev$' --format '{{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null | head -20 || true
