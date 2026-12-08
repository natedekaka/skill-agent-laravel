#!/usr/bin/env bash
# Cek dan alokasikan port di server debian6.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

cmd="${1:-free}"
shift || true

case "$cmd" in
  free)
    remote="$(remote_used_ports)"
    reg="$(registry_ports)"
    used="$(printf '%s\n%s\n' "$remote" "$reg" | sort -n -u)"
    read -r w p d <<<"$(next_free_block)"
    info "Blok port kosong berikutnya:"
    printf '  web  %s\n  pma  %s\n  db   %s (loopback)\n' "$w" "$p" "$d"
    echo
    info "Contoh:"
    printf '  ./bin/new-app.sh --name aplikasi-baru --web %s --pma %s --db %s\n' "$w" "$p" "$d"
    ;;
  used)
    remote_used_ports
    ;;
  list)
    column -t -s $'\t' "$CONFIG_DIR/ports.tsv"
    ;;
  check)
    [ $# -gt 0 ] || die "Contoh: ./bin/ports.sh check 9341 9342"
    for port in "$@"; do
      if remote_used_ports | grep -qx "$port"; then
        printf '%-6s DIPAKAI di server\n' "$port"
      elif registry_ports | grep -qx "$port"; then
        printf '%-6s tercatat di registry\n' "$port"
      else
        printf '%-6s kosong\n' "$port"
      fi
    done
    ;;
  *)
    cat <<'EOF'
Pakai:
  ./bin/ports.sh free            blok port kosong berikutnya
  ./bin/ports.sh used            port yang listen di server
  ./bin/ports.sh list            registry lokal
  ./bin/ports.sh check 9341 ...  cek port tertentu
EOF
    exit 1
    ;;
esac
