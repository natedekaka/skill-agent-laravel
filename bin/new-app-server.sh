#!/usr/bin/env bash
# Buat aplikasi Laravel baru di server debian6 (profil lite).
set -euo pipefail
source "$(dirname "$0")/lib.sh"

NAME=""; PROFILE="$DEFAULT_PROFILE"; LARAVEL="$DEFAULT_LARAVEL"
WEB=""; PMA=""; DBPORT=""; DRY_RUN=0; NO_ADMIN=0; ASSUME_YES=0

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --profile) PROFILE="${2:-}"; shift 2 ;;
    --laravel) LARAVEL="${2:-}"; shift 2 ;;
    --web) WEB="${2:-}"; shift 2 ;;
    --pma) PMA="${2:-}"; shift 2 ;;
    --db) DBPORT="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --no-admin) NO_ADMIN=1; shift ;;
    -y|--yes) ASSUME_YES=1; shift ;;
    -h|--help)
      cat <<'EOF'
Buat aplikasi Laravel baru di server debian6.

Pakai:
  ./bin/new-app.sh --name aplikasi-baru [opsi]

Opsi:
  --name NAME        slug aplikasi (wajib), huruf kecil/angka/strip
  --profile lite     profil deploy (lite; docker manual, lihat referensi)
  --laravel VER      constraint composer (default ^13.0; pakai ^11.0 untuk sikoku6)
  --web PORT         port web (default: blok kosong otomatis)
  --pma PORT         port phpMyAdmin
  --db PORT          port MySQL loopback
  --no-admin         jangan buat akun admin awal
  --yes              lanjut tanpa konfirmasi (untuk otomasi)
  --dry-run          tampilkan rencana, tidak mengubah server

Contoh:
  ./bin/new-app.sh --name absensi-baru
  ./bin/new-app.sh --name coba --web 9341 --pma 9342 --db 9343 --dry-run
EOF
      exit 0 ;;
    *) die "Opsi tidak dikenal: $1 (gunakan --help)" ;;
  esac
done

[ -n "$NAME" ] || die "Wajib --name. Contoh: ./bin/new-app.sh --name absensi-baru"
validate_app_name "$NAME"
[ "$PROFILE" = "lite" ] || die "Profil '$PROFILE' belum diotomasi. Ikuti resep docker di references/04-deploy-dan-operasi.md."

DBNAME="$(db_name_for "$NAME")"
[ ${#DBNAME} -le 32 ] || die "Nama database '$DBNAME' > 32 karakter (batas MySQL)."

require_ssh

info "Memeriksa konflik di server..."
if ssh_run "test -e '$APPS_DIR/$NAME'"; then
  die "Direktori $APPS_DIR/$NAME sudah ada."
fi
if ssh_run "podman container exists '$NAME-db' || podman container exists '$NAME-pma'"; then
  die "Container '$NAME-db' atau '$NAME-pma' sudah ada. Bersihkan dulu jika sisa percobaan."
fi
if ssh_run "podman network exists '$NAME-net'"; then
  die "Network '$NAME-net' sudah ada. Bersihkan dulu: ssh $SSH_HOST podman network rm $NAME-net"
fi
if ssh_run "podman volume exists '$NAME-db-data'"; then
  die "Volume '$NAME-db-data' sudah ada. Backup/hapus dulu bila memang sisa percobaan."
fi

if [ -z "$WEB$PMA$DBPORT" ]; then
  read -r WEB PMA DBPORT <<<"$(next_free_block)"
elif [ -z "$WEB" ] || [ -z "$PMA" ] || [ -z "$DBPORT" ]; then
  die "Isi ketiga port (--web --pma --db) atau tidak sama sekali (otomatis)."
fi

used="$( { remote_used_ports; registry_ports; } | sort -n -u)"
for pair in "web:$WEB" "pma:$PMA" "db:$DBPORT"; do
  label="${pair%%:*}"; port="${pair##*:}"
  [[ "$port" =~ ^[0-9]+$ ]] || die "Port $label tidak valid: '$port'"
  if grep -qx "$port" <<<"$used"; then
    die "Port $port ($label) sudah dipakai/tercatat. Jalankan ./bin/ports.sh free."
  fi
done
[ "$WEB" != "$PMA" ] && [ "$WEB" != "$DBPORT" ] && [ "$PMA" != "$DBPORT" ] \
  || die "Port web/pma/db harus berbeda."

DBPASS="$(openssl rand -hex 16)"
ADMIN_EMAIL="admin@$NAME.local"
ADMIN_PASS="Admin-$(openssl rand -hex 4)"

cat <<EOF

${C_BOLD}Rencana aplikasi baru${C_RESET}
  Nama          : $NAME
  Laravel       : $LARAVEL
  Profil        : lite (php artisan serve + podman MySQL)
  Path          : $APPS_DIR/$NAME
  Web           : http://$SERVER_NAME:$WEB
  phpMyAdmin    : http://$SERVER_NAME:$PMA
  MySQL         : 127.0.0.1:$DBPORT ($DBNAME)
  Container     : $NAME-db, $NAME-pma, network $NAME-net
  Akun admin    : $ADMIN_EMAIL / $ADMIN_PASS
EOF

if [ "$DRY_RUN" = "1" ]; then
  warn "Dry run: tidak ada perubahan di server."
  exit 0
fi

printf '\n'
if [ "$ASSUME_YES" != "1" ]; then
  [ -r /dev/tty ] || die "Mode non-interaktif: tambahkan --yes."
  read -r -p "Lanjutkan? [y/N] " jawab < /dev/tty
  [[ "$jawab" =~ ^[yY]$ ]] || { echo "Dibatalkan."; exit 0; }
fi

info "Membuat aplikasi di server (2-4 menit)..."

ssh_run "APP='$NAME' APPS_DIR='$APPS_DIR' SERVER_NAME='$SERVER_NAME' WEB='$WEB' PMA='$PMA' DBPORT='$DBPORT' DBNAME='$DBNAME' DBPASS='$DBPASS' ADMIN_EMAIL='$ADMIN_EMAIL' ADMIN_PASS='$ADMIN_PASS' LARAVEL='$LARAVEL' NO_ADMIN='$NO_ADMIN' bash -s" <<'REMOTE'
set -euo pipefail
say() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
trap 'printf "\n\033[31mGAGAL pada baris %s\033[0m\n" "$LINENO" >&2' ERR

DIR="$APPS_DIR/$APP"

say "1/8 composer create-project"
export COMPOSER_PROCESS_TIMEOUT=600 COMPOSER_MAX_PARALLEL_HTTP=6
created=0
for attempt in 1 2 3; do
  rm -rf "$DIR"
  if composer create-project "laravel/laravel:$LARAVEL" "$DIR" \
       --no-interaction --prefer-dist --no-progress; then
    created=1
    break
  fi
  echo "   percobaan $attempt gagal (jaringan?), ulangi dalam 3 detik..."
  sleep 3
done
[ "$created" = "1" ] || { echo "Gagal membuat proyek Laravel setelah 3 percobaan." >&2; exit 1; }
cd "$DIR"
rm -f database/database.sqlite

say "2/8 menulis .env"
cat > .env <<ENV
APP_NAME="$APP"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=http://$SERVER_NAME:$WEB
APP_TIMEZONE=Asia/Jakarta
APP_LOCALE=id
APP_FALLBACK_LOCALE=id
APP_FAKER_LOCALE=id_ID

LOG_CHANNEL=stack
LOG_LEVEL=warning

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=$DBPORT
DB_DATABASE=$DBNAME
DB_USERNAME=$DBNAME
DB_PASSWORD=$DBPASS

SESSION_DRIVER=database
SESSION_LIFETIME=120
SESSION_ENCRYPT=false
QUEUE_CONNECTION=database
CACHE_STORE=database
FILESYSTEM_DISK=local

MAIL_MAILER=log
ENV
php artisan key:generate --force

say "3/8 menyiapkan MySQL (podman)"
podman network create "$APP-net" >/dev/null
podman volume create "$APP-db-data" >/dev/null
podman run -d --name "$APP-db" \
  --network "$APP-net" --network-alias mysql \
  -e MYSQL_DATABASE="$DBNAME" \
  -e MYSQL_USER="$DBNAME" \
  -e MYSQL_PASSWORD="$DBPASS" \
  -e MYSQL_ROOT_PASSWORD="$DBPASS" \
  -e TZ=Asia/Jakarta \
  -v "$APP-db-data:/var/lib/mysql" \
  -p "127.0.0.1:$DBPORT:3306" \
  mysql:8.0 >/dev/null

printf '   menunggu MySQL siap'
for _ in $(seq 1 90); do
  if podman exec "$APP-db" mysqladmin ping -h127.0.0.1 -uroot -p"$DBPASS" --silent >/dev/null 2>&1; then
    echo " ... siap"; break
  fi
  printf '.'; sleep 1
done
podman exec "$APP-db" mysql -uroot -p"$DBPASS" -e 'SELECT 1' >/dev/null

say "4/8 menyiapkan phpMyAdmin"
podman run -d --name "$APP-pma" \
  --network "$APP-net" \
  -e PMA_HOST=mysql -e PMA_PORT=3306 -e UPLOAD_LIMIT=100M \
  -p "$PMA:80" \
  phpmyadmin:latest >/dev/null

say "5/8 membuat systemd user service"
UNIT_DIR="$HOME/.config/systemd/user"
mkdir -p "$UNIT_DIR"
cat > "$UNIT_DIR/$APP-db.service" <<UNIT
[Unit]
Description=$APP MySQL database (podman)
Requires=podman.socket
After=podman.socket network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/podman start $APP-db
ExecStop=/usr/bin/podman stop $APP-db
StandardOutput=journal

[Install]
WantedBy=default.target
UNIT

cat > "$UNIT_DIR/$APP-pma.service" <<UNIT
[Unit]
Description=$APP phpMyAdmin (podman)
Requires=podman.socket $APP-db.service
After=podman.socket $APP-db.service network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/podman start $APP-pma
ExecStop=/usr/bin/podman stop $APP-pma
StandardOutput=journal

[Install]
WantedBy=default.target
UNIT

cat > "$UNIT_DIR/$APP-web.service" <<UNIT
[Unit]
Description=$APP Laravel web
Requires=$APP-db.service
After=$APP-db.service network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$DIR
Environment=PHP_CLI_SERVER_WORKERS=6
ExecStart=/usr/bin/php $DIR/artisan serve --host=0.0.0.0 --port=$WEB --no-reload
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=default.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now "$APP-db.service" "$APP-pma.service" "$APP-web.service" >/dev/null

say "6/8 migrasi database"
php artisan migrate --force
php artisan storage:link >/dev/null 2>&1 || true

if [ "$NO_ADMIN" != "1" ]; then
  say "7/8 membuat akun admin awal"
  ADMIN_EMAIL="$ADMIN_EMAIL" ADMIN_PASS="$ADMIN_PASS" php -r '
    require __DIR__."/vendor/autoload.php";
    $app = require_once __DIR__."/bootstrap/app.php";
    $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
    $email = getenv("ADMIN_EMAIL");
    $pass = getenv("ADMIN_PASS");
    \App\Models\User::updateOrCreate(
      ["email" => $email],
      ["name" => "Administrator", "password" => Illuminate\Support\Facades\Hash::make($pass)]
    );
    echo "   admin: $email\n";
  '
else
  say "7/8 melewati akun admin (--no-admin)"
fi

chmod -R ug+rwX storage bootstrap/cache
php artisan optimize:clear >/dev/null

say "8/8 git init + health check"
if [ ! -d .git ]; then
  git init -q
  git config user.name >/dev/null 2>&1 || git config user.name "Debian6 Apps"
  git config user.email >/dev/null 2>&1 || git config user.email "apps@debian6.local"
  git add -A
  git commit -qm "Fondasi aplikasi $APP" || true
fi

CODE=000
for _ in $(seq 1 30); do
  CODE=$(curl -sS -m 3 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$WEB/" 2>/dev/null || echo 000)
  [ "$CODE" = "200" ] && break
  sleep 1
done

printf '\n\033[32mSelesai.\033[0m Web http://127.0.0.1:%s/ -> %s\n' "$WEB" "$CODE"
systemctl --user is-active "$APP-web.service" "$APP-db.service" "$APP-pma.service" | paste -sd' ' -
REMOTE

info "Mencatat port ke registry lokal..."
if ! grep -q "^$NAME	" "$CONFIG_DIR/ports.tsv"; then
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$NAME" "$WEB" "$PMA" "$DBPORT" "lite" "$APPS_DIR/$NAME" >> "$CONFIG_DIR/ports.tsv"
fi

cat <<EOF

${C_GREEN}Selesai.${C_RESET} Aplikasi $NAME siap dikembangkan.

  Web         : http://$SERVER_NAME:$WEB
  phpMyAdmin  : http://$SERVER_NAME:$PMA
  MySQL       : 127.0.0.1:$DBPORT / $DBNAME
  Akun admin  : $ADMIN_EMAIL
  Password    : $ADMIN_PASS  (ganti setelah login pertama)

Langkah berikutnya:
  1. ssh $SSH_HOST 'cd $APPS_DIR/$NAME && php artisan test'
  2. Isi docs/KONTRAK.md dan AGENTS.md (templates/).
  3. Bangun auth + layout, lalu fitur per fase.
  4. Catat aplikasi di $APPS_DIR/DAFTAR-APLIKASI-DAN-PORT.md.
  5. Backup pertama: ./bin/backup-db.sh $NAME
EOF
