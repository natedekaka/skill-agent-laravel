# 00 — Lingkungan Lokal (Laptop)

Aplikasi dibuat dan dijalankan **di laptop ini dulu**. Server `debian6` baru
disentuh saat aplikasi sudah stabil dan siap dipakai orang lain. Dengan begitu
eksperimen, migrasi, dan perbaikan tidak berisiko mengganggu aplikasi produksi.

## Isi laptop (hasil audit)

| Komponen | Kondisi |
|---|---|
| OS | Omarchy (Arch Linux) |
| PHP / Composer | **tidak terpasang native** |
| Podman | 6.2.1, rootless, socket jalan |
| Docker | 29.10.1 (bisa dipakai, tetapi skill memakai podman) |
| Node / npm | Node 26.13.1 via `mise` |
| SQLite | `sqlite3` tersedia (CLI) |
| Port terpakai | 53, 631, dan port acak sementara |
| Folder kerja | `~/Work/<nama-aplikasi>` |

Karena PHP native tidak ada, skill menjalankan PHP dan Composer lewat container:

- `docker.io/library/php:8.4-cli` — PHP 8.4.28, sudah punya `pdo_sqlite`,
  `sqlite3`, `mbstring`, `openssl`, `tokenizer`, `dom`, `xml`.
- `localhost/laravel-webapp-php:8.4` — image lokal opsional dengan ekstensi
  `zip` + `gd` (dibuat sekali via `./bin/build-php-image.sh`). Script otomatis
  memakainya bila tersedia. Wajib untuk import/export Excel
  (`openspout`/`phpspreadsheet`).
- `docker.io/library/composer:2` — Composer 2.11.
- Container dijalankan `--userns=keep-id` supaya file di `~/Work` tetap milik
  user laptop (bukan root/subuid).
- Cache Composer di `~/.cache/composer`.

Tidak perlu `sudo`, tidak mengubah sistem. Kalau nanti PHP + Composer native
dipasang (dengan `pdo_sqlite`), script otomatis memakai yang native.

## Stack lokal default

| Lapisan | Pilihan lokal | Catatan |
|---|---|---|
| Laravel | 13.x | sama dengan target server |
| PHP | 8.4 (container) | samakan versi dengan server |
| Database | **SQLite** `database/database.sqlite` | cepat, tanpa container DB |
| Web | `php artisan serve` di container | port `9341+`, hanya `127.0.0.1` |
| Tes | SQLite in-memory | `phpunit.xml` bawaan Laravel |
| Node | native (mise) | hanya bila butuh build aset |

Database produksi di server tetap **MySQL 8**. Karena itu:

- Tulis migrasi dan query yang **portabel** (Eloquent, bukan SQL khusus MySQL).
- Sebelum deploy, jalankan `php artisan migrate --force` di server dan uji.
- Jangan mengandalkan perilaku SQLite (tipe longgar, `ALTER TABLE` terbatas)
  untuk fitur yang rumit; uji di server lebih awal bila perlu.
- Data produksi tidak boleh ditarik mentah-mentah ke SQLite laptop. Gunakan
  data dummy/anonymized.

## Perintah lokal

```bash
cd ~/Work/skill-agent-laravel

./bin/new-app.sh --name absensi-baru        # buat + langsung jalankan
./bin/serve.sh absensi-baru                 # jalankan lagi setelah stop/reboot
./bin/stop.sh absensi-baru                  # hentikan
./bin/stop.sh --all                         # hentikan semua container dev
./bin/status.sh                             # tabel aplikasi lokal + HTTP
./bin/logs.sh absensi-baru -f               # ikuti log server dev
./bin/artisan.sh absensi-baru migrate        # php artisan di container
./bin/artisan.sh absensi-baru tinker
./bin/composer.sh absensi-baru require ...  # composer di container
./bin/test.sh absensi-baru                  # route + PHPUnit + Pint
```

Port lokal mulai `9341` dan dicatat di `config/ports.local.tsv`. Cek manual:

```bash
ss -ltn | grep 9341
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9341/
podman ps --filter name=-dev --format '{{.Names}}\t{{.Ports}}'
```

## Struktur proyek lokal

```text
~/Work/<app>/
  .env                    # APP_ENV=local, DB_CONNECTION=sqlite
  database/database.sqlite
  docs/KONTRAK.md         # dibuat dari templates/KONTRAK.md
  AGENTS.md               # aturan proyek (bawaan Laravel, perbarui)
  app/ database/ resources/ routes/ tests/
  .git/                   # commit lokal sejak awal
```

Hal yang **tidak** dibawa ke git: `.env`, `vendor/`, `node_modules/`,
`database/database.sqlite`, `storage/logs/*`.

## Keamanan data di laptop

- Laptop adalah lingkungan pengembangan. Jangan menyimpan data siswa asli
  tanpa izin; gunakan data contoh.
- Jangan menaruh password produksi di `.env` lokal.
- `.env` lokal boleh `APP_DEBUG=true`; server wajib `false`.
- Backup SQLite cukup salin file saat server dev berhenti:

  ```bash
  ./bin/stop.sh <app>
  cp ~/Work/<app>/database/database.sqlite ~/Work/.backups/<app>-$(date +%Y%m%d).sqlite
  ```

## Troubleshooting lokal

| Gejala | Penyebab / perbaikan |
|---|---|
| `podman: command not found` | pasang podman, atau pasang PHP+Composer native |
| `Cannot create cache directory` | container tidak memakai `--userns=keep-id`; script sudah menanganinya |
| File proyek jadi milik root | pernah menjalankan podman tanpa keep-id; `sudo chown -R $USER:$USER ~/Work/<app>` |
| `address already in use` | port dipakai; `./bin/status.sh`, pilih port lain `./bin/new-app.sh --port 9345` |
| Halaman 500 | `./bin/logs.sh <app>`, lalu `~/Work/<app>/storage/logs/laravel.log` |
| Container dev tidak mau berhenti | `podman stop -t 2 <app>-dev && podman rm -f <app>-dev` |
| Composer lambat/timeout | ulangi; cache ada di `~/.cache/composer` |
| `pdo_sqlite` hilang (native) | pasang ekstensi, atau biarkan script memakai container |

## Kapan pindah ke server

Deploy setelah:

1. `php artisan test` hijau dan alur utama bisa diselesaikan.
2. Migrasi sudah diuji dari database kosong.
3. `docs/KONTRAK.md` dan `AGENTS.md` terisi.
4. Tidak ada data sensitif asli di database lokal.
5. Aplikasi sudah dibackup (SQLite) dan kode sudah di-commit.

Langkah deploy ada di `04-deploy-dan-operasi.md` bagian **Deploy ke server**.
