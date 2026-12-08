#!/usr/bin/env bash
# Backup database aplikasi ke ~/backups di server (gzip + retensi).
set -euo pipefail
source "$(dirname "$0")/lib.sh"

APP=""; KEEP=14
while [ $# -gt 0 ]; do
  case "$1" in
    --keep) KEEP="${2:-14}"; shift 2 ;;
    -h|--help) echo "Pakai: ./bin/backup-db.sh NAMA-APP [--keep HARI]"; exit 0 ;;
    -*) die "Opsi tidak dikenal: $1" ;;
    *) APP="$1"; shift ;;
  esac
done
[ -n "$APP" ] || die "Wajib nama aplikasi. Contoh: ./bin/backup-db.sh absensi-baru"
validate_app_name "$APP"
require_ssh
ssh_run "podman container exists '$APP-db'" || die "Container '$APP-db' tidak ditemukan."

info "Backup database $APP..."
ssh_run "APP='$APP' APPS_DIR='$APPS_DIR' KEEP='$KEEP' bash -s" <<'REMOTE'
set -euo pipefail
cd "$APPS_DIR/$APP"
umask 077
get() { sed -n "s/^$1=//p" .env | head -1 | sed -e 's/^"//' -e 's/"$//'; }
DB_NAME=$(get DB_DATABASE); DB_USER=$(get DB_USERNAME); DB_PASS=$(get DB_PASSWORD)
[ -n "$DB_NAME" ] && [ -n "$DB_USER" ] || { echo "DB_DATABASE/DB_USERNAME tidak ditemukan di .env" >&2; exit 1; }

DIR="$HOME/backups"
mkdir -p "$DIR"
STAMP=$(date +%Y%m%d-%H%M)
FILE="$DIR/$APP-$STAMP.sql.gz"

podman exec "$APP-db" mysqldump \
  -u"$DB_USER" -p"$DB_PASS" \
  --single-transaction --routines --triggers --no-tablespaces \
  "$DB_NAME" | gzip > "$FILE"

gzip -t "$FILE"
SIZE=$(du -h "$FILE" | cut -f1)
printf '   %s (%s)\n' "$FILE" "$SIZE"

find "$DIR" -maxdepth 1 -type f -name "$APP-*.sql.gz" -mtime +"$KEEP" -print -delete \
  | sed 's/^/   hapus (retensi): /'
REMOTE
ok "Backup selesai."
