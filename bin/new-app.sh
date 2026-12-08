#!/usr/bin/env bash
# Buat aplikasi Laravel baru di LAPTOP (localhost) terlebih dahulu.
# Untuk langsung di server: ./bin/new-app.sh --server ...
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

NAME=""; PORT=""; LARAVEL="^13.0"; DRY_RUN=0; NO_ADMIN=0; ASSUME_YES=0; NO_SERVE=0
SERVER_MODE=0; SERVER_ARGS=()

for arg in "$@"; do
  case "$arg" in
    --server) SERVER_MODE=1 ;;
    *) SERVER_ARGS+=("$arg") ;;
  esac
done
if [ "$SERVER_MODE" = "1" ]; then
  exec "$(dirname "$0")/new-app-server.sh" "${SERVER_ARGS[@]}"
fi

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --port) PORT="${2:-}"; shift 2 ;;
    --laravel) LARAVEL="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --no-admin) NO_ADMIN=1; shift ;;
    --no-serve) NO_SERVE=1; shift ;;
    -y|--yes) ASSUME_YES=1; shift ;;
    -h|--help)
      cat <<'EOF'
Buat aplikasi Laravel baru di laptop (localhost).

Pakai:
  ./bin/new-app.sh --name aplikasi-baru [opsi]

Opsi:
  --name NAME        slug aplikasi (wajib), huruf kecil/angka/strip
  --port PORT        port web lokal (default: otomatis mulai 9341)
  --laravel VER      constraint composer (default ^13.0; ^11.0 untuk pola sikoku6)
  --no-admin         jangan buat akun admin awal
  --no-serve         jangan langsung jalankan server dev
  --yes              lanjut tanpa konfirmasi
  --dry-run          tampilkan rencana saja
  --server           buat langsung di server debian6 (bukan lokal)

Tanpa PHP/Composer native, script memakai container podman (php:8.4-cli,
composer:2) dan database SQLite. Kode ada di ~/Work/<app>.

Contoh:
  ./bin/new-app.sh --name absensi-baru
  ./bin/new-app.sh --name coba --port 9342 --dry-run
EOF
      exit 0 ;;
    *) die "Opsi tidak dikenal: $1 (gunakan --help)" ;;
  esac
done

[ -n "$NAME" ] || die "Wajib --name. Contoh: ./bin/new-app.sh --name aplikasi-baru"
validate_app_name "$NAME"
DIR="$LOCAL_APPS_DIR/$NAME"

[ ! -e "$DIR" ] || die "Direktori sudah ada: $DIR"
[ -n "$PORT" ] || PORT="$(next_local_port)"
[[ "$PORT" =~ ^[0-9]+$ ]] || die "Port tidak valid: '$PORT'"
[ "$PORT" -ge 1024 ] && [ "$PORT" -le 65535 ] || die "Port harus 1024-65535."
if ! local_port_free "$PORT"; then
  die "Port $PORT sedang dipakai/tercatat di laptop. Jalankan ./bin/new-app.sh tanpa --port untuk otomatis."
fi

MODE="$(php_mode)"
DBPASS=""; ADMIN_EMAIL="admin@$NAME.local"; ADMIN_PASS="Admin-$(openssl rand -hex 4)"

cat <<EOF

${C_BOLD}Rencana aplikasi lokal${C_RESET}
  Nama          : $NAME
  Laravel       : $LARAVEL
  Lokasi        : $DIR
  Web           : http://127.0.0.1:$PORT
  Database      : SQLite (database/database.sqlite)
  PHP           : $([ "$MODE" = native ] && echo "native ($(php -v | head -1))" || echo "container $(php_image)")
  Composer      : $([ "$MODE" = native ] && command -v composer >/dev/null && composer -V 2>/dev/null | head -1 || echo "container $COMPOSER_IMAGE")
  Akun admin    : $ADMIN_EMAIL / $ADMIN_PASS
EOF

if [ "$DRY_RUN" = "1" ]; then
  warn "Dry run: tidak ada perubahan."
  exit 0
fi
printf '\n'
if [ "$ASSUME_YES" != "1" ]; then
  [ -r /dev/tty ] || die "Mode non-interaktif: tambahkan --yes."
  read -r -p "Lanjutkan? [y/N] " jawab < /dev/tty
  [[ "$jawab" =~ ^[yY]$ ]] || { echo "Dibatalkan."; exit 0; }
fi

info "1/6 Membuat proyek Laravel (unduh dependency, 1-3 menit)..."
composer_create_project "$NAME" "$LARAVEL"
cd "$DIR"
[ -f artisan ] || die "Proyek gagal dibuat: $DIR/artisan tidak ada."

info "2/6 Menyesuaikan .env lokal"
[ -f .env ] || cp .env.example .env
sed -i \
  -e "s|^APP_NAME=.*|APP_NAME=\"$NAME\"|" \
  -e "s|^APP_ENV=.*|APP_ENV=local|" \
  -e "s|^APP_DEBUG=.*|APP_DEBUG=true|" \
  -e "s|^APP_URL=.*|APP_URL=http://127.0.0.1:$PORT|" \
  -e "s|^APP_LOCALE=.*|APP_LOCALE=id|" \
  -e "s|^APP_FALLBACK_LOCALE=.*|APP_FALLBACK_LOCALE=id|" \
  -e "s|^APP_FAKER_LOCALE=.*|APP_FAKER_LOCALE=id_ID|" \
  .env
grep -q '^APP_TIMEZONE=' .env || printf '\nAPP_TIMEZONE=Asia/Jakarta\n' >> .env
grep -q '^DB_CONNECTION=sqlite' .env || {
  # Paksa SQLite untuk lokal; baris MySQL lama dikomentari.
  sed -i -e 's|^DB_CONNECTION=.*|DB_CONNECTION=sqlite|' .env
}
mkdir -p database
touch database/database.sqlite

info "3/6 Menyiapkan kunci, database, dan storage"
php_dir "$DIR" artisan key:generate --force >/dev/null
php_dir "$DIR" artisan migrate --force
php_dir "$DIR" artisan storage:link >/dev/null 2>&1 || true

if [ "$NO_ADMIN" != "1" ]; then
  info "4/6 Membuat akun admin awal"
  php_dir "$DIR" artisan tinker --execute="\\App\\Models\\User::updateOrCreate(['email' => '$ADMIN_EMAIL'], ['name' => 'Administrator', 'password' => bcrypt('$ADMIN_PASS')]);" >/dev/null
else
  info "4/6 Melewati akun admin (--no-admin)"
fi

info "5/6 Menyiapkan kontrak dan git"
mkdir -p docs
if [ ! -f docs/KONTRAK.md ]; then
  sed -e "s|{{NAMA_APLIKASI}}|$NAME|g" \
      -e "s|{{APP}}|$NAME|g" \
      -e "s|{{WEB_PORT_LOKAL}}|$PORT|g" \
      -e "s|{{TANGGAL}}|$(date +%Y-%m-%d)|g" \
    "$SKILL_DIR/templates/KONTRAK.md.template" > docs/KONTRAK.md
fi
if [ ! -f docs/STATUS.md ]; then
  sed -e "s|{{APP}}|$NAME|g" \
      -e "s|{{TANGGAL}}|$(date +%Y-%m-%d)|g" \
    "$SKILL_DIR/templates/STATUS.md.template" > docs/STATUS.md
fi
if [ ! -d .git ]; then
  git init -q
  git config user.name >/dev/null 2>&1 || git config user.name "Laravel Lokal"
  git config user.email >/dev/null 2>&1 || git config user.email "lokal@localhost"
  git add -A
  git commit -qm "Fondasi aplikasi $NAME (lokal)" || true
fi

local_registry_add "$NAME" "$PORT" sqlite "$DIR"

info "6/6 Server pengembangan"
if [ "$NO_SERVE" = "1" ]; then
  warn "Dilewati (--no-serve). Jalankan nanti: ./bin/serve.sh $NAME"
else
  serve_local_app "$NAME" "$PORT"
fi

cat <<EOF

${C_GREEN}Selesai.${C_RESET} Aplikasi lokal $NAME siap.

  Buka        : http://127.0.0.1:$PORT
  Kode        : $DIR
  Database    : $DIR/database/database.sqlite
  Admin       : $ADMIN_EMAIL
  Password    : $ADMIN_PASS  (ganti setelah login pertama)
  Log server  : ./bin/logs.sh $NAME
  Hentikan    : ./bin/stop.sh $NAME
  Tes         : ./bin/test.sh $NAME

Langkah berikutnya:
  1. Isi $DIR/docs/KONTRAK.md (peran, alur, aturan) sebelum fitur.
  2. Bangun auth/layout lalu fitur per fase.
  3. Setelah stabil & diuji, baru deploy: ./bin/new-app.sh --server --name $NAME
     lalu ./bin/deploy.sh $NAME
EOF
