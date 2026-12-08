#!/usr/bin/env bash
# Status aplikasi Laravel di server: service, HTTP, database container.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

APP="${1:-}"
require_ssh

ssh_run "FILTER='$APP' bash -s" <<'REMOTE'
set -uo pipefail
printf '%-22s %-9s %-6s %-5s %-8s\n' "APLIKASI" "SERVICE" "PORT" "HTTP" "DB"
printf '%-22s %-9s %-6s %-5s %-8s\n' "----------------------" "---------" "------" "-----" "--------"
shopt -s nullglob
for unit in "$HOME"/.config/systemd/user/*-web.service; do
  app=$(basename "$unit" -web.service)
  [ -n "${FILTER:-}" ] && [ "$app" != "$FILTER" ] && continue
  state=$(systemctl --user is-active "$app-web.service" 2>/dev/null || true)
  port=$(grep -oP 'port=\K[0-9]+' "$unit" 2>/dev/null | head -1 || true)
  code="-"
  if [ -n "${port:-}" ]; then
    code=$(curl -sS -m 3 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/" 2>/dev/null || echo "000")
  fi
  db=$(podman inspect -f '{{.State.Status}}' "$app-db" 2>/dev/null || echo "-")
  printf '%-22s %-9s %-6s %-5s %-8s\n' "$app" "${state:-inactive}" "${port:--}" "$code" "$db"
done

# aplikasi profil docker yang memakai *-stack.service
for unit in "$HOME"/.config/systemd/user/*-stack.service; do
  app=$(basename "$unit" -stack.service)
  [ -n "${FILTER:-}" ] && [ "$app" != "$FILTER" ] && continue
  state=$(systemctl --user is-active "$app-stack.service" 2>/dev/null || true)
  printf '%-22s %-9s %-6s %-5s %-8s\n' "$app" "${state:-inactive}" "-" "-" "stack"
done

echo
echo "-- container (podman)"
podman ps --format '{{.Names}}\t{{.Status}}' | head -40
echo
echo "-- disk"
df -h / | tail -1
REMOTE
