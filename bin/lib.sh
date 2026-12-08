#!/usr/bin/env bash
# Fungsi bersama untuk semua script. Jangan dijalankan langsung.
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
CONFIG_DIR="$SKILL_DIR/config"
# File rahasia opsional (password sudo server). File baru: server.env;
# nama lama debian6.env tetap didukung bila hanya itu yang ada.
SECRETS_FILE="${LARAVEL_SKILL_SECRETS:-}"
if [ -z "$SECRETS_FILE" ]; then
  for _candidate in "$HOME/.config/laravel-skill/server.env" \
                    "$HOME/.config/laravel-skill/debian6.env"; do
    if [ -f "$_candidate" ]; then SECRETS_FILE="$_candidate"; break; fi
  done
fi
SECRETS_FILE="${SECRETS_FILE:-$HOME/.config/laravel-skill/server.env}"
LEGACY_SECRETS="$SKILL_DIR/secrets/debian6.env"

# Default generik. Untuk server sungguhan, salin config/server.env.example
# menjadi config/server.env (tidak masuk git) lalu sesuaikan nilainya.
SSH_HOST="${SSH_HOST:-server}"
SERVER_NAME="${SERVER_NAME:-server}"
SERVER_IP="${SERVER_IP:-}"
APPS_DIR="${APPS_DIR:-/home/user}"
WEB_BASE_PORT="${WEB_BASE_PORT:-9341}"
DEFAULT_PROFILE="${DEFAULT_PROFILE:-lite}"
DEFAULT_LARAVEL="${DEFAULT_LARAVEL:-^13.0}"

if [ -f "$CONFIG_DIR/server.env" ]; then
  # shellcheck disable=SC1090
  . "$CONFIG_DIR/server.env"
fi

if [ -f "$SECRETS_FILE" ]; then
  # shellcheck disable=SC1090
  . "$SECRETS_FILE"
elif [ -f "$LEGACY_SECRETS" ]; then
  # shellcheck disable=SC1090
  . "$LEGACY_SECRETS"
fi

SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=15)

if [ -t 1 ]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'
  C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_BLUE=$'\033[34m'
else
  C_RESET=""; C_BOLD=""; C_DIM=""; C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""
fi

info() { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok()   { printf '%s ok %s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '%s !! %s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '%sERR %s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }
dim()  { printf '%s%s%s\n' "$C_DIM" "$*" "$C_RESET"; }

usage_header() {
  printf '%s%s%s\n' "$C_BOLD" "$1" "$C_RESET"
  [ -n "${2:-}" ] && printf '%s\n\n' "$2"
}

ssh_run() {
  ssh "${SSH_OPTS[@]}" "$SSH_HOST" "$@"
}

# Jalankan script (argumen 1) sebagai root di server. Password dibaca dari
# secrets dan dikirim lewat stdin sudo -S (tidak muncul di argumen proses).
remote_sudo() {
  local script="$1" pass b64
  [ -r "$SECRETS_FILE" ] || die "File rahasia tidak ditemukan: $SECRETS_FILE (jalankan ./install.sh)"
  pass="$(sed -n "s/^SUDO_PASSWORD=//p" "$SECRETS_FILE" | head -1 | sed -e "s/^'//" -e "s/'$//")"
  [ -n "$pass" ] || die "SUDO_PASSWORD kosong di $SECRETS_FILE"
  b64="$(printf '%s' "$script" | base64 -w0)"
  printf '%s\n' "$pass" | ssh "${SSH_OPTS[@]}" "$SSH_HOST" \
    "sudo -S -p '' bash -c 'echo $b64 | base64 -d | bash'"
}

require_ssh() {
  ssh_run 'true' 2>/dev/null || die "Tidak bisa SSH ke '$SSH_HOST'. Cek koneksi Tailscale dan ~/.ssh/config."
}

validate_app_name() {
  local name="$1"
  [[ "$name" =~ ^[a-z][a-z0-9-]{1,20}$ ]] \
    || die "Nama aplikasi harus huruf kecil/angka/strip, 2-21 karakter, diawali huruf: '$name'"
  # Blocklist contoh server pemilik repo — sesuaikan dengan aplikasi di server Anda.
  case "$name" in
    sikoku6|pembiasaan|exam6|exam6lock|ulangan-tuntas|ulangan-lms|inventaris-labkom|pelengkap-rapor|absensi-siswa|qooz|py6live|live6board)
      die "'$name' adalah nama aplikasi yang sudah ada. Pilih nama lain." ;;
  esac
}

db_name_for() { printf '%s' "${1//-/_}"; }

remote_used_ports() {
  ssh_run 'ss -ltn 2>/dev/null | awk "NR>1{print \$4}" | sed "s/.*://" | sort -n -u'
}

registry_ports() {
  [ -f "$CONFIG_DIR/ports.tsv" ] || return 0
  awk -F'\t' 'NF>=4 && $1 !~ /^#/ {print $2"\n"$3"\n"$4}' "$CONFIG_DIR/ports.tsv" \
    | grep -E '^[0-9]+$' | sort -n -u
}

port_is_used() {
  local port="$1"
  remote_used_ports | grep -qx "$port" && return 0
  registry_ports | grep -qx "$port" && return 0
  return 1
}

next_free_block() {
  local p="$WEB_BASE_PORT" remote_ports reg_ports
  remote_ports="$(remote_used_ports)"
  reg_ports="$(registry_ports)"
  local used
  used="$(printf '%s\n%s\n' "$remote_ports" "$reg_ports" | sort -n -u)"
  while :; do
    if ! grep -qx "$p" <<<"$used" \
       && ! grep -qx "$((p+1))" <<<"$used" \
       && ! grep -qx "$((p+2))" <<<"$used"; then
      printf '%s %s %s\n' "$p" "$((p+1))" "$((p+2))"
      return 0
    fi
    p=$((p+3))
    [ "$p" -gt 19999 ] && die "Tidak menemukan blok port kosong."
  done
}

remote_app_port() {
  local app="$1"
  ssh_run "grep -oP 'port=\\K[0-9]+' ~/.config/systemd/user/$app-web.service 2>/dev/null | head -1 || true"
}

check_port_free_on_server() {
  local port="$1" label="$2"
  if remote_used_ports | grep -qx "$port"; then
    die "Port $port ($label) sedang dipakai di server."
  fi
}
