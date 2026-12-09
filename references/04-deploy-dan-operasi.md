# 04 — Lokal, Deploy & Operasi

Alur: **laptop dulu** (`~/Work/<app>`, SQLite, podman) → setelah stabil
**deploy ke server** (`/home/exam/<app>`, MySQL 8, systemd). Jangan membuat
aplikasi baru langsung di server kecuali diminta eksplisit.

| Lingkungan | Web | Database | Cara |
|---|---|---|---|
| **Lokal (default)** | `artisan serve` container, `127.0.0.1:9341+` | SQLite | `bin/new-app.sh` |
| Server lite | `artisan serve` systemd, port publik | MySQL 8 podman, loopback | `bin/new-app.sh --server` |
| Server docker | nginx + php-fpm | MySQL/MariaDB container | manual `templates/` |

---

# Bagian A — Pengembangan Lokal

## Stack lokal

- PHP 8.4 + Composer dari container (`php:8.4-cli`, `composer:2`), karena laptop
  tidak punya PHP native.
- Container dijalankan `--userns=keep-id` agar file tetap milik user.
- Database SQLite: `database/database.sqlite` (bawaan Laravel 13).
- Web: container `<app>-dev`, `127.0.0.1:<port>` → `php artisan serve`.
- Port mulai 9341, dicatat di `config/ports.local.tsv`.

## Buat aplikasi lokal

```bash
cd ~/Work/skill-agent-laravel
./bin/new-app.sh --name absensi-baru
```

Yang dilakukan: `composer create-project`, `.env` lokal, SQLite, migrasi, akun
admin awal, `docs/KONTRAK.md`, git init + commit, lalu server dev langsung
berjalan. Opsi: `--port`, `--laravel`, `--no-admin`, `--no-serve`, `--dry-run`,
`--yes`. Untuk server: `--server` (diteruskan ke `new-app-server.sh`).

## Perintah harian

```bash
./bin/serve.sh absensi-baru          # jalankan (port dari registry)
./bin/stop.sh absensi-baru
./bin/stop.sh --all
./bin/status.sh
./bin/logs.sh absensi-baru -f
./bin/artisan.sh absensi-baru migrate
./bin/artisan.sh absensi-baru tinker
./bin/composer.sh absensi-baru require phpoffice/phpspreadsheet
./bin/test.sh absensi-baru
```

## Manual (bila tidak memakai script)

```bash
cd ~/Work
podman run --rm --userns=keep-id \
  -e HOME=/tmp -e COMPOSER_HOME=/tmp/composer \
  -v ~/.cache/composer:/tmp/composer -v "$PWD:/work" -w /work \
  docker.io/library/composer:2 create-project laravel/laravel:^13.0 app

cd app
podman run --rm --userns=keep-id -e HOME=/tmp -v "$PWD:/app" -w /app \
  docker.io/library/php:8.4-cli php artisan key:generate
podman run --rm --userns=keep-id -e HOME=/tmp -v "$PWD:/app" -w /app \
  docker.io/library/php:8.4-cli php artisan migrate --force

podman run -d --name app-dev --userns=keep-id -e HOME=/tmp \
  -p 127.0.0.1:9341:8000 -v "$PWD:/app" -w /app \
  docker.io/library/php:8.4-cli php artisan serve --host=0.0.0.0 --port=8000
```

`.env` lokal minimal:

```dotenv
APP_NAME="Absensi Baru"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://127.0.0.1:9341
APP_TIMEZONE=Asia/Jakarta
APP_LOCALE=id
APP_FALLBACK_LOCALE=id
APP_FAKER_LOCALE=id_ID

DB_CONNECTION=sqlite
# DB_DATABASE=/absolute/path/database/database.sqlite
```

## Batasan SQLite (penting sebelum deploy)

- SQLite tidak punya `ENUM`, kolom `JSON` terbatas, dan `ALTER TABLE` tidak
  selengkap MySQL. Tulis migrasi dengan tipe dasar + validasi aplikasi.
- Hindari `DB::raw()` khusus MySQL (mis. `JSON_EXTRACT`, `FULLTEXT`), atau
  sediakan cabang untuk kedua driver.
- Uji `php artisan migrate:fresh --seed` di lokal, lalu **ulangi di server**
  dengan MySQL sebelum aplikasi dipakai.
- Data produksi tidak boleh ditarik ke SQLite laptop.

## Backup & reset lokal

```bash
./bin/stop.sh <app>
mkdir -p ~/Work/.backups
cp ~/Work/<app>/database/database.sqlite \
   ~/Work/.backups/<app>-$(date +%Y%m%d-%H%M).sqlite

# reset total (data lokal hilang)
./bin/artisan.sh <app> migrate:fresh --seed
```

## Troubleshooting lokal

| Gejala | Perbaikan |
|---|---|
| File proyek milik root | `sudo chown -R $USER:$USER ~/Work/<app>` |
| `Cannot create cache directory` | jalankan container dengan `--userns=keep-id` |
| Port dipakai | `./bin/status.sh`, `./bin/new-app.sh --port 9345` |
| Container dev macet | `podman stop -t 2 <app>-dev; podman rm -f <app>-dev` |
| Halaman 500 | `./bin/logs.sh <app>`, `storage/logs/laravel.log` |
| Ingin pindah ke native PHP | pasang php + pdo_sqlite + composer; script auto-deteksi |

---

# Bagian B — Deploy ke Server

Deploy hanya setelah tes lokal hijau, migrasi diuji, kontrak terisi, dan kode
di-commit.

## 1. Buat wadah aplikasi di server (sekali)

```bash
cd ~/Work/skill-agent-laravel
./bin/new-app.sh --server --name absensi-baru
```

Ini membuat `/home/exam/absensi-baru` (Laravel 13), `.env` produksi MySQL,
container `<app>-db` + `<app>-pma`, network/volume, tiga unit systemd user,
migrasi, akun admin server, dan mencatat port di `config/ports.tsv`.

## 2. Kirim kode lokal

```bash
./bin/deploy.sh absensi-baru
```

Rsync (tanpa `.env`, `vendor`, `node_modules`, database lokal, log) → composer
install → migrate → `optimize:clear` → restart `<app>-web` → health check.
Opsi: `--seed`, `--no-migrate`, `--no-dev`, `--no-restart`, `--prune`,
`--cache`, `--dry-run`, `--path DIR`.

## 3. Uji di server

```bash
./bin/status.sh --server
./bin/test.sh absensi-baru --server
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/
```

Uji login, peran, IDOR, import/export, cetak. Perbedaan SQLite vs MySQL paling
sering muncul di migrasi, collation, dan query agregat.

Urutan uji server yang terbukti (SIAS6):

1. `test.sh --server` jalan dengan `phpunit.xml` SQLite in-memory di server —
   pastikan driver `pdo_sqlite` ada di PHP server (paket `php8.4-sqlite3`
   pada Debian; tanpa itu semua tes gagal “could not find driver”).
   Tes ini **tidak** menyentuh database produksi MySQL, tetapi setelahnya
   verifikasi jumlah data produksi (user/siswa/rombel) tidak berubah.
2. Smoke HTTP lokal-server dan dari laptop: login tiap peran, buka menu
   utama baru (mis. halaman Pengguna/Profil/Laporan), pastikan 200 dan
   tidak ada error baru di `storage/logs/laravel.log`.
3. Baru rapikan produksi: `composer install --no-dev --optimize-autoloader`
   di server, `optimize:clear`, restart `<app>-web`, ulangi smoke login.
   Jangan `--no-dev` sebelum tes server selesai, karena phpunit/pint ikut
   terhapus.
4. Bila UI berubah, screenshot desktop + HP (dan keadaan drawer/menu mobile
   bila ada) sebelum menyatakan selesai.

## Alokasi port server

Blok 3 port berurutan dari 9341:

```text
web  = 9341   (publik di LAN/Tailnet)
pma  = 9342   (publik)
db   = 9343   (HANYA 127.0.0.1)
```

```bash
./bin/ports.sh free
```

Catat di `config/ports.tsv` dan `/home/exam/DAFTAR-APLIKASI-DAN-PORT.md`.

## Profil server lite — manual

Variabel: `APP=absensi-baru`, `WEB=9341`, `PMA=9342`, `DBPORT=9343`,
`DBNAME=absensi_baru`.

### 1. Scaffold

```bash
ssh debian6
cd /home/exam
composer create-project laravel/laravel:^13.0 "$APP" --no-interaction --prefer-dist
cd "$APP"
```

Laravel 11: ganti `^13.0` dengan `^11.0` (kompatibel sikoku6).

### 2. `.env` produksi

```dotenv
APP_NAME="Absensi Baru"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=http://debian6-1:9341
APP_TIMEZONE=Asia/Jakarta
APP_LOCALE=id
APP_FALLBACK_LOCALE=id
APP_FAKER_LOCALE=id_ID

LOG_CHANNEL=stack
LOG_LEVEL=warning

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=9343
DB_DATABASE=absensi_baru
DB_USERNAME=absensi_baru
DB_PASSWORD=GANTI_DENGAN_PASSWORD_KUAT

SESSION_DRIVER=database
SESSION_LIFETIME=120
SESSION_ENCRYPT=false
QUEUE_CONNECTION=database
CACHE_STORE=database
FILESYSTEM_DISK=local
```

```bash
php artisan key:generate --force
```

Password acak: `openssl rand -hex 16`. Wajib `APP_DEBUG=false`.

### 3. Database + phpMyAdmin (podman)

```bash
APP=absensi-baru; DBPORT=9343; PMA=9342
DBNAME=${APP//-/_}; DBPASS='...'

podman network create "$APP-net" 2>/dev/null || true
podman volume create "$APP-db-data"

podman run -d --name "$APP-db" \
  --network "$APP-net" --network-alias mysql \
  -e MYSQL_DATABASE="$DBNAME" \
  -e MYSQL_USER="$DBNAME" \
  -e MYSQL_PASSWORD="$DBPASS" \
  -e MYSQL_ROOT_PASSWORD="$DBPASS" \
  -e TZ=Asia/Jakarta \
  -v "$APP-db-data:/var/lib/mysql" \
  -p 127.0.0.1:$DBPORT:3306 \
  mysql:8.0

for i in $(seq 1 60); do
  podman exec "$APP-db" mysqladmin ping -h127.0.0.1 -u"$DBNAME" -p"$DBPASS" --silent && break
  sleep 1
done

podman run -d --name "$APP-pma" \
  --network "$APP-net" \
  -e PMA_HOST=mysql -e PMA_PORT=3306 -e UPLOAD_LIMIT=100M \
  -p $PMA:80 \
  phpmyadmin:latest
```

- `--network-alias mysql` agar phpMyAdmin bisa menghubungi DB walau host hanya
  loopback.
- Jangan publish port DB ke `0.0.0.0`.
- Nama volume/container wajib unik per aplikasi.

### 4. Systemd user

`~/.config/systemd/user/<app>-db.service`:

```ini
[Unit]
Description=<app> MySQL database (podman)
Requires=podman.socket
After=podman.socket network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/podman start <app>-db
ExecStop=/usr/bin/podman stop <app>-db
StandardOutput=journal

[Install]
WantedBy=default.target
```

`<app>-pma.service`: sama, tambahkan `Requires=<app>-db.service` +
`After=<app>-db.service`.

`<app>-web.service`:

```ini
[Unit]
Description=<app> Laravel web
Requires=<app>-db.service
After=<app>-db.service network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=/home/exam/<app>
Environment=PHP_CLI_SERVER_WORKERS=6
ExecStart=/usr/bin/php /home/exam/<app>/artisan serve --host=0.0.0.0 --port=<web> --no-reload
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=default.target
```

```bash
systemctl --user daemon-reload
systemctl --user enable --now <app>-db <app>-pma <app>-web
systemctl --user status <app>-web --no-pager
```

`Linger=yes` sudah aktif untuk `exam`. Jangan membuat unit system-wide untuk app
rootless.

### 5. Setup aplikasi

```bash
cd /home/exam/<app>
php artisan migrate --force
php artisan storage:link
php artisan optimize:clear
chmod -R ug+rwX storage bootstrap/cache

php artisan tinker --execute="\App\Models\User::updateOrCreate(
  ['email' => 'admin@local.test'],
  ['name' => 'Administrator', 'password' => bcrypt('PasswordAwalYangKuat!')]
);"
```

> Symlink `public/storage` bisa tertimpa rsync dari laptop: symlink lokal
> yang dibuat di dalam container menunjuk path container (mis. `/app/...`)
> yang tidak ada di server, sehingga file upload (logo dll.) balas 404
> padahal file-nya ada. `deploy.sh` skill sekarang membuat ulang symlink
> itu di server tiap deploy; pada setup manual verifikasi dengan
> `ls -l public/storage` dan `curl` satu file di `storage/app/public/…`
> sampai balas 200.

### 6. Health check

```bash
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/login
```

200/302 = hidup. 500 = `storage/logs/laravel.log` +
`journalctl --user -u <app>-web`.

### 7. Git server

```bash
cd /home/exam/<app>
git init
git config user.name "Debian6 Apps"
git config user.email "apps@debian6.local"
git add .
git commit -m "Fondasi aplikasi <app>"
git status --short      # pastikan .env tidak ikut
```

## Profil docker (opsional)

Gunakan `templates/compose.yaml.template`, `Dockerfile.template`,
`nginx-default.conf.template`.

```bash
cd /home/exam/<app>
cp .../templates/Dockerfile.template Dockerfile
cp .../templates/nginx-default.conf.template docker/nginx/default.conf
cp .../templates/compose.yaml.template compose.yaml
podman-compose up -d --build
podman-compose exec app composer install --no-dev --optimize-autoloader
podman-compose exec app php artisan key:generate --force
podman-compose exec app php artisan migrate --force
podman-compose exec app php artisan storage:link
```

`.env` docker: `DB_HOST=mysql`, `DB_PORT=3306`,
`APP_URL=http://debian6-1:<web>`.

Autostart:

```ini
# ~/.config/systemd/user/<app>-stack.service
[Unit]
Description=<app> stack (podman-compose)
Requires=podman.socket
After=podman.socket network-online.target
[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/home/exam/<app>
ExecStart=/usr/bin/podman-compose up -d
ExecStop=/usr/bin/podman-compose down
[Install]
WantedBy=default.target
```

## Update setelah deploy

```bash
# dari laptop
./bin/deploy.sh <app>
```

Atau langsung di server:

```bash
cd /home/exam/<app>
git pull
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan optimize:clear
systemctl --user restart <app>-web
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/
```

## Sinkron database lokal → server (kebijakan)

Deploy kode **tidak** ikut menyinkronkan isi database, dan itu disengaja.
Bila data master yang diubah di lokal harus sama di server, lakukan sebagai
pekerjaan sadar-terpisah (jangan diam-diam saat deploy biasa):

1. **Backup MySQL server dulu** (`backup-db.sh`) — sinkron adalah mirror
   satu arah lokal → server dan akan menimpa data server.
2. Salin hanya tabel data yang dimaksud (master: tahun ajaran, semester,
   rombel, siswa, pivot, hari libur, profil sekolah, dan bila memang
   diminta absensi). **Kecualikan selalu** `users` (password server adalah
   password server — akun lokal dummy tidak boleh menimpanya),
   `rombel_user` milik user demo, `sessions`, `cache`, `jobs`,
   `password_reset_tokens`. Kolom yang menunjuk user lokal (mis.
   `homeroom_teacher_id`) dikosongkan/dipetakan ulang, jangan disalin mentah.
3. Konversi SQLite → MySQL bukan dump teks: buat SQL INSERT per tabel dari
   data lokal (atau jalankan ulang import resmi di server — lebih aman,
   lihat pola roster command di `02`), impor dalam transaksi, lalu verifikasi
   jumlah baris per tabel di kedua sisi.
4. Peringatan yang harus disampaikan ke pemilik: absensi yang sudah terlanjur
   diisi langsung di server akan tertimpa mirror lokal; backup langkah 1
   adalah jalan kembali.
5. File upload (logo dll.) tersimpan di `storage/app/public` mesin
   masing-masing dan tidak ikut git — setelah update, unggah kembali file
   yang sama lewat UI di server.

## Rollback

```bash
# kode
cd /home/exam/<app>
git log --oneline -5
git revert <commit>
systemctl --user restart <app>-web

# database (menimpa data — backup dulu)
gunzip -c /home/exam/backups/<app>-YYYYmmdd-HHMM.sql.gz | \
  podman exec -i <app>-db mysql -u<user> -p<pass> <db>
```

## Backup & restore server

```bash
./bin/backup-db.sh <app>              # /home/exam/backups
./bin/backup-db.sh <app> --keep 30
```

`mysqldump --single-transaction --routines --triggers`, gzip, retensi. Restore:

```bash
gunzip -c /home/exam/backups/<file>.sql.gz | \
  ssh debian6 "podman exec -i <app>-db mysql -u<user> -p<pass> <db>"
```

Uji restore minimal sekali per aplikasi penting. Backup yang belum pernah
di-restore bukan backup.

## Funnel (opsional)

```bash
sudo tailscale funnel status
sudo tailscale funnel --set-path /<app> http://127.0.0.1:<web>
```

Laravel di balik path butuh `APP_URL`, trusted proxies, dan paksa root URL +
HTTPS (lihat `01-server-debian6.md`).

## Log & monitoring server

```bash
./bin/logs.sh <app> --server -f
journalctl --user -u <app>-web -n 200 --no-pager
tail -n 100 /home/exam/<app>/storage/logs/laravel.log
podman logs --tail 100 <app>-db
podman stats --no-stream
df -h /
```

## Checklist deploy

- [ ] Tes lokal hijau; migrasi diuji dari database kosong.
- [ ] Port unik dan tercatat (lokal & server).
- [ ] `.env` produksi: `APP_ENV=production`, `APP_DEBUG=false`, `APP_KEY` terisi.
- [ ] DB hanya loopback; password kuat; bukan password default.
- [ ] Service `enable` + `Linger=yes`; uji `systemctl --user restart`.
- [ ] Migrasi jalan di data existing (bukan hanya fresh).
- [ ] Health check 200/302; log bersih.
- [ ] Login, peran, IDOR, import/export, cetak diuji di server.
- [ ] Backup pertama dibuat dan restore diuji.
- [ ] Aplikasi lain tidak terganggu (`./bin/status.sh --server`).
