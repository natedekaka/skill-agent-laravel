# 07 — Troubleshooting

Urutan diagnosa: **gejala → log → konfigurasi → reproduksi → perbaikan → tes**.
Jangan menebak dan langsung mengubah banyak hal.

## Lokal (laptop)

### Aplikasi lokal tidak jalan

```bash
cd ~/Work/skill-agent-laravel
./bin/status.sh
./bin/logs.sh <app> --lines 100
podman ps -a --filter name=<app>-dev
ss -ltn | grep <port>
```

Penyebab umum: container dev mati, port bentrok, atau `.env` rusak.

```bash
./bin/serve.sh <app>          # buat ulang container dev
podman stop -t 2 <app>-dev && podman rm -f <app>-dev
```

### File proyek jadi milik root

Terjadi bila container dijalankan tanpa `--userns=keep-id`. Perbaiki:

```bash
sudo chown -R "$USER":"$USER" ~/Work/<app>
```

Script skill sudah memakai `keep-id`; jangan menyalin perintah podman tanpa flag
itu.

### `Cannot create cache directory` / Composer gagal menulis

Sama: container berjalan sebagai uid yang salah. Pastikan memakai
`./bin/composer.sh <app> ...` dan `--userns=keep-id`. Cache ada di
`~/.cache/composer`.

### Port lokal dipakai

```bash
./bin/status.sh
ss -ltnp | grep :<port>
./bin/new-app.sh --name <app> --port 9345
```

Jangan mematikan aplikasi lokal lain untuk mengambil portnya.

### `database/database.sqlite` hilang

```bash
cd ~/Work/<app>
mkdir -p database && touch database/database.sqlite
cd ~/Work/skill-agent-laravel && ./bin/artisan.sh <app> migrate
```

### Ingin reset data lokal

```bash
./bin/stop.sh <app>
cp ~/Work/<app>/database/database.sqlite ~/Work/.backups/<app>-$(date +%Y%m%d).sqlite
./bin/artisan.sh <app> migrate:fresh --seed
./bin/serve.sh <app>
```

### Container dev lambat berhenti

`artisan serve` menangkap SIGTERM. Script memakai `podman stop -t 2` lalu
`podman rm -f`. Tidak perlu menunggu 10 detik.

### PHP native terpasang tetapi `pdo_sqlite` hilang

Script mendeteksi ini dan tetap memakai container. Kalau ingin native:

```bash
php -m | grep -i sqlite
# Arch: sudo pacman -S php php-sqlite composer
```

## Akses server

### `ssh debian6` gagal / permission denied

```bash
ssh -v debian6 2>&1 | tail -20
ls -l ~/.ssh/id_ed25519
ssh-add -l
```

- Pastikan key `~/.ssh/id_ed25519` ada dan cocok dengan `~/.ssh/config`.
- Cek IP Tailscale server (lihat `config/server.env`) dan laptop terhubung Tailscale.

### `sudo: a password is required`

Script memakai `~/.config/laravel-skill/debian6.env`. Cek:

```bash
ls -l ~/.config/laravel-skill/debian6.env   # harus 600
```

Jangan menjalankan perintah sudo interaktif lewat `ssh` non-TTY. Gunakan
`bin/remote-sudo.sh` atau `ssh -t`.

## Laravel

### Halaman 500 setelah deploy / di lokal

Lokal:

```bash
cd ~/Work/skill-agent-laravel
./bin/logs.sh <app> --lines 100
tail -n 100 ~/Work/<app>/storage/logs/laravel.log
```

Server:

```bash
ssh debian6
cd /home/exam/<app>
tail -n 100 storage/logs/laravel.log
journalctl --user -u <app>-web -n 100 --no-pager
php artisan about
```

Penyebab umum: `APP_KEY` kosong, permission `storage`/`bootstrap/cache`, config
cache basi, migration belum jalan, ekstensi PHP kurang.

```bash
php artisan optimize:clear
php artisan key:generate --force      # hanya bila APP_KEY kosong
php artisan migrate --force
chmod -R ug+rwX storage bootstrap/cache
systemctl --user restart <app>-web
```

### `No application encryption key has been specified`

`APP_KEY` kosong. Jalankan `php artisan key:generate --force`, lalu
`php artisan config:clear` dan restart. Jangan menyalin `APP_KEY` aplikasi lain.

### `failed to open stream: Permission denied` (storage/logs)

```bash
cd /home/exam/<app>
chmod -R ug+rwX storage bootstrap/cache
# pastikan pemilik exam
ls -ld storage storage/logs bootstrap/cache
```

Service berjalan sebagai `exam`; file yang dibuat sebagai root (mis. lewat sudo)
akan menyebabkan ini. Perbaiki kepemilikan:

```bash
sudo chown -R exam:exam storage bootstrap/cache
```

### `Vite manifest not found`

Aset belum di-build. Pilihan:

```bash
npm install && npm run build
# atau untuk sementara pakai CSS inline seperti sikoku6
```

Jangan commit `public/build` kecuali memang kebijakan deploy.

### `419 Page Expired`

CSRF token hilang/kedaluwarsa. Pastikan form punya `@csrf`, sesi tidak
di-clear setiap request, dan `SESSION_DRIVER` konsisten. Di balik proxy, cek
`SESSION_DOMAIN`/HTTPS.

### Redirect loop / mixed content di balik Funnel

Gejala: login berhasil tapi kembali ke login, atau asset `http://` di halaman
`https://`. Perbaiki:

- `APP_URL=https://...` benar.
- `TRUSTED_PROXIES=127.0.0.1` (atau config `trustedproxy`).
- Paksa skema HTTPS + root URL (lihat `sikoku6` `AppServiceProvider`).
- `SESSION_SECURE_COOKIE=true` bila seluruh akses HTTPS.

### `Class "..." not found` setelah tambah file

```bash
composer dump-autoload -o
php artisan optimize:clear
```

Pastikan namespace dan nama file sesuai PSR-4.

### Logo transparan menjadi hitam setelah diunggah

Gejala: di lokal transparan bagus, di server logo punya latar hitam pekat
(atau sebaliknya setelah kode potong-padding aktif).

Penyebab khas: gambar dipotong lalu disimpan ulang dengan GD tanpa
`imagesavealpha()`. Piksel transparan ikut tertulis sebagai RGB hitam
opaque. Perbaikan: sebelum `imagepng()`/`imagewebp()` panggil
`imagealphablending($img, false); imagesavealpha($img, true);`.
Verifikasi: piksel sudut file tersimpan harus alpha tinggi (≥100 dari
skala GD 0–127), dan screenshot halaman yang memuat logo harus menyatu
dengan latarnya. Unggah ulang file aslinya setelah perbaikan — file yang
sudah hitam tidak bisa dikembalikan transparansinya.

### File upload balas 404 setelah deploy, file-nya ada di disk

Penyebab khas: symlink `public/storage` ikut `rsync` dari laptop. Bila
symlink lokal dibuat di dalam container, target absolutnya menunjuk path
container (mis. `/app/storage/app/public`) yang tidak ada di server.

```bash
# di server
cd <app>
rm -f public/storage
php artisan storage:link
ls -l public/storage          # harus menunjuk <app>/storage/app/public
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/storage/<file>
```

`deploy.sh` skill sudah membuat ulang symlink ini otomatis tiap deploy —
bila memakai deploy manual, langkah ini wajib.

### Route statis tertangkap parameter model (`{rombel}` menelan `semua-hadir`)

Gejala: endpoint massal seperti `POST /absensi/semua-hadir` membalas 404
model not found. Route per-model yang didaftarkan lebih dulu menangkap
segmen statis sebagai id. Daftarkan route statis **sebelum** route
berparameter, dan sertakan tes fitur yang benar-benar memanggil endpoint
statis itu (bukan hanya `route:list`).

## Database

### `SQLSTATE[HY000] [2002] Connection refused`

```bash
podman ps -a | grep <app>-db
podman logs --tail 50 <app>-db
podman exec <app>-db mysqladmin ping -h127.0.0.1 -u<user> -p<pass>
ss -ltn | grep <dbport>
```

- Container mati → `podman start <app>-db`.
- Port salah → cek `.env` `DB_HOST=127.0.0.1`, `DB_PORT=<dbport>`.
- Service systemd belum jalan → `systemctl --user start <app>-db`.

### `Access denied for user`

Password di `.env` beda dengan container. Untuk mengganti password:

```bash
podman exec -it <app>-db mysql -uroot -p
# ALTER USER '<user>'@'%' IDENTIFIED BY '<pass>'; FLUSH PRIVILEGES;
```

Lalu samakan `.env`, `php artisan config:clear`, restart.

### `Unknown database`

Database belum dibuat. Masuk sebagai root lalu
`CREATE DATABASE <db> CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`
atau buat container dengan `MYSQL_DATABASE` yang benar.

### Migration gagal di data existing

Jangan `migrate:fresh`. Baca error, buat migration perbaikan (nullable/default,
backfill, baru constraint). Backup dulu:

```bash
./bin/backup-db.sh <app>
```

### Tes gagal karena MySQL, padahal `phpunit.xml` pakai SQLite

Cek `phpunit.xml` benar-benar terbaca (jalankan `php artisan test -v`), dan
tidak ada `.env.testing` yang menimpa `DB_CONNECTION`. Hapus cache config:
`php artisan config:clear`.

Kasus nyata yang lolos di SQLite lokal tetapi gagal di MySQL server
(SIAS6) — selalu uji ulang di server sebelum menyatakan selesai:

- Query pivot yang menyebut kolom yang **tidak ada di tabel pivot**
  (mis. `wherePivot('academic_year_id', …)` padahal pivot hanya punya
  `rombel_id`/`student_id`): lokal tidak pernah mengeksekusi jalur itu
  (re-import/pindah rombel tidak dites), MySQL langsung `Column not found`
  dan seluruh transaksi import rollback. Pelajaran: tes jalur
  **re-import/pindah** secara eksplisit, dan lepas pivot berdasarkan daftar
  id model tujuan, bukan kolom pivot khayalan.
- Grouping tanggal (`DATE(date)`) dan agregat `COUNT` umumnya portabel,
  tetapi boolean, collation string, dan urutan hasil tanpa `ORDER BY`
  bisa berbeda. Tetapkan urutan eksplisit pada query laporan.
- “could not find driver” saat `test.sh --server`: PHP native server
  belum memasang `pdo_sqlite` (paket `php8.4-sqlite3` di Debian). Pasang
  lewat mekanisme sudo skill yang ada, jangan mengubah `phpunit.xml`
  menjadi MySQL produksi.

## Port & container

### `bind: address already in use`

```bash
ss -ltnp | grep :<port>
podman ps --format '{{.Names}}\t{{.Ports}}' | grep <port>
```

Pilih blok port lain dengan `./bin/ports.sh free`. Jangan mematikan aplikasi
lain untuk mengambil portnya.

### `podman: name <app>-db is already in use`

Ada container sisa. Cek `podman ps -a`, lalu `podman rm <name>` **hanya** bila
yakin itu milik aplikasi ini dan datanya sudah dibackup.

### `Error: rootlessport ... permission denied`

Socket podman user tidak aktif:

```bash
systemctl --user status podman.socket
systemctl --user start podman.socket
loginctl show-user exam | grep Linger   # harus yes
```

### Container DB tidak jalan setelah reboot

```bash
systemctl --user status <app>-db --no-pager
journalctl --user -u <app>-db -n 100 --no-pager
podman ps -a
```

Pastikan unit `enable`, `Linger=yes`, dan `podman.socket` aktif. Jangan memakai
`restart: always` bersamaan dengan unit oneshot yang menghentikan container.

## Systemd

### Service gagal start

```bash
systemctl --user status <app>-web --no-pager
journalctl --user -u <app>-web -n 100 --no-pager
```

Umum: path `WorkingDirectory` salah, `artisan` tidak ada, port bentrok, PHP
tidak ditemukan (`which php` → `/usr/bin/php`), atau environment kurang.

### Service jalan tapi mati setelah logout

`Linger` belum aktif:

```bash
loginctl enable-linger exam
loginctl show-user exam | grep Linger
```

### Perubahan unit tidak terbaca

```bash
systemctl --user daemon-reload
systemctl --user restart <app>-web
```

## Excel / laporan

### Import Excel `Allowed memory size exhausted`

- Naikkan sementara `memory_limit` di CLI (server sudah `-1` untuk CLI).
- Batasi file (mis. maks 5.000 baris per import) dan beri pesan.
- Gunakan `IOFactory::createReaderForFile` + `setReadDataOnly(true)`.
- Jangan menyimpan seluruh spreadsheet sebagai array besar; proses per baris.

### Import lambat / timeout

- Bungkus per 500 baris dalam transaksi, bukan satu transaksi raksasa.
- Hindari query per baris; kumpulkan lalu `upsert`.
- Untuk file besar, sarankan upload terpisah per rombel.

### Angka/tanggal Excel salah

Excel menyimpan tanggal sebagai serial number. Gunakan
`PhpOffice\PhpSpreadsheet\Shared\Date::excelToDateTimeObject()` dan set
timezone `Asia/Jakarta`.

### Cetak terpotong

- `@page { size: A4; margin: 15mm; }`
- `page-break-after: always` per siswa.
- Sembunyikan nav/tombol di `@media print`.
- Uji di Chrome dan Firefox.

## Performa

### Halaman list lambat

```bash
tail -n 50 storage/logs/laravel.log
# cek query lambat di MySQL
podman exec -it <app>-db mysql -uroot -p -e "SHOW FULL PROCESSLIST;"
```

- Tambah `with()` untuk relasi, pagination, index pada kolom filter.
- Jangan `count()` berulang di Blade; siapkan di controller.
- Untuk data besar, gunakan `simplePaginate`/`cursorPaginate`.

### Aplikasi terasa lambat setelah beberapa hari

- Cek `podman stats`, `df -h`, dan jumlah koneksi MySQL.
- Bersihkan sesi/audit lama dengan kebijakan retensi.
- Restart service web bila ada kebocoran memori (pantau dulu, jangan rutin).

## Backup

### `mysqldump: Got error: 1045 Access denied`

Password di `.env` salah atau berisi karakter khusus yang tidak di-quote.
Script membaca `.env`; pastikan format `DB_PASSWORD=...` tanpa spasi dan tanpa
kutip yang aneh.

### Restore gagal karena foreign key

```bash
podman exec -i <app>-db mysql -u<user> -p<pass> -e "SET FOREIGN_KEY_CHECKS=0;"
# restore
# lalu SET FOREIGN_KEY_CHECKS=1;
```

Atau restore ke database baru, cek, baru rename.

## Funnel

### `502 Bad Gateway` dari URL Funnel

```bash
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/
sudo tailscale funnel status
```

- Service lokal mati → start.
- Path salah → perbaiki `--set-path`.
- Laravel butuh trusted proxy/root URL → lihat bagian Funnel.

## Saat benar-benar buntu

1. Tulis gejala, waktu, dan perubahan terakhir.
2. Ambil log (web, DB, systemd) 100 baris.
3. Reproduksi di lingkungan tes, bukan langsung di produksi.
4. Backup sebelum tindakan berisiko.
5. Jika melibatkan aplikasi lain, **berhenti** dan minta izin.
