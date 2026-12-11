---
name: laravel-webapp
description: >
  Aplikasi Laravel (PHP 8.4 + podman + SQLite lokal, MySQL 8 di server Debian).
  Buat aplikasi dulu di laptop, baru deploy ke server setelah stabil.

  Fitur utama: auth/role, migrasi, Blade, Excel/PDF, import/export, port alokasi,
  backup, dan fitur lanjutan: tema warna, sidebar/drawer, grafik laporan,
  aksi massal sekali klik.

  Cocok untuk: aplikasi sekolah, sistem informasi, kokurikuler, dan proyek Laravel
  umum yang butuh lokasi laptop dulu sebelum deploy.
  Wajib dipakai untuk pekerjaan Laravel yang menyentuh laptop ini, server debian6,
  dan referensi sikoku6/pembiasaan/sias6.
---

## Pemasangan Cepat (Quick Start)

1. Pastikan sudah terinstall: `podman`, `node` (via `mise` atau nvm)
2. Jalankan: `./install.sh` (akan membuat symlink dan cek koneksi server)
3. Buat aplikasi baru: `./bin/new-app.sh --name nama-aplikasi`
4. Jalankan server: `./bin/serve.sh nama-aplikasi`
5. Tes aplikasi: `./bin/test.sh nama-aplikasi`

Lebih lengkap: lihat bagian **Alur kerja standar** di bawah.

## Kapan skill ini dipakai

- "Buatkan aplikasi ..." / "buat sistem informasi ..." / "bikin web untuk ..."
- Menambah fitur, memperbaiki bug, atau merapikan aplikasi Laravel.
- Butuh migrasi, model, controller, Blade, policy, role, Excel, PDF, cetak.
- Butuh menjalankan aplikasi di laptop, deploy, backup, atau memilih port.
- Menambah tema warna, sidebar/drawer, ikon, logo, grafik laporan, rekap
  per entitas, atau aksi massal sekali klik (prompt: `prompts/PER-FITUR.md`).

## Cara memasang (Installation)

```bash
# 1. Clone atau pull repo ini ke ~/Work/skill-agent-laravel
# 2. Atur koneksi SSH ke server debian6 di config/server.env
# 3. Jalankan install.sh untuk symlink dan cek koneksi:
./install.sh
# 4. Pastikan port registry terisi:
cat config/ports.local.tsv
# 5. Buat aplikasi pertama:
./bin/new-app.sh --name nama-awal
```

---

# Skill: Laravel Web App (Lokal dulu, Server kemudian)

Skill ini membuat pekerjaan "buat aplikasi web apa saja dengan Laravel" menjadi
prosedur yang konsisten: **kontrak dulu → bangun & jalankan di laptop → uji →
deploy ke server → operasikan**.

- **Laptop (utama):** aplikasi di `~/Work/<app>`, PHP 8.4 + Composer via podman,
  database SQLite, web `http://127.0.0.1:9341+`.
- **Server (deploy, opsional):** server Debian contoh repo ini `debian6`
  (user `exam`, podman rootless, MySQL 8) — diatur di `config/server.env`;
  ganti dengan server Anda sendiri. Pola yang sudah terbukti: **sikoku6**,
  **pembiasaan**, dan **sias6** (Laravel 13 + Blade end-to-end).

Jangan mengarang stack baru kalau pola lama sudah cukup. Jangan menyentuh server
sebelum aplikasi stabil di laptop.

## Kapan skill ini dipakai

- "Buatkan aplikasi ..." / "buat sistem informasi ..." / "bikin web untuk ..."
- Menambah fitur, memperbaiki bug, atau merapikan aplikasi Laravel.
- Butuh migrasi, model, controller, Blade, policy, role, Excel, PDF, cetak.
- Butuh menjalankan aplikasi di laptop, deploy, backup, atau memilih port.
- Menambah tema warna, sidebar/drawer, ikon, logo, grafik laporan, rekap
  per entitas, atau aksi massal sekali klik (prompt: `prompts/PER-FITUR.md`).

## Aturan wajib (tidak bisa dinegosiasikan)

1. **Kontrak dulu.** Sebelum coding, isi `prompts/BUAT-APLIKASI.md` (ROLE, GOAL,
   CONTEXT, CONSTRAINTS, TOOLS, DONE WHEN), simpan sebagai `docs/KONTRAK.md`.
   Fase berikutnya membaca kontrak itu, bukan mengulang prompt panjang.
2. **Lokal dulu.** Bangun, jalankan, dan uji di laptop (`~/Work/<app>`). Server
   hanya untuk deploy setelah aplikasi stabil. Jangan membuat aplikasi baru
   langsung di server kecuali diminta eksplisit.
3. **Referensi dulu, koding kemudian.** Baca `/home/exam/sikoku6`,
   `/var/www/pembiasaan` (lewat SSH), dan repo publik **SIAS6**
   (`github.com/natedekaka/sias6`) untuk pola auth, role, service, migrasi,
   Blade, Excel, dan deploy. Tiru yang sudah terbukti.
4. **Satu aplikasi = satu folder = satu port.** Jangan menumpang container,
   database, atau service milik aplikasi lain.
5. **Port:** lokal mulai `9341` (registry `config/ports.local.tsv`); server mulai
   `9341` (registry `config/ports.tsv`). Dilarang 80, 443, 8000, 8080, 8081,
   3306, dan port yang sudah tercatat.
6. **Skema database hanya lewat migration.** Tidak ada perubahan manual di
   SQLite/phpMyAdmin untuk hal yang seharusnya jadi migration.
7. **Otorisasi di server, bukan hanya menyembunyikan menu.** Setiap akses data
   per-ID wajib dicek role + kepemilikan (anti-IDOR), bukan hanya `@if` di Blade.
8. **Rahasia tidak masuk git.** `.env`, password, dump database, kunci, dan
   `secrets/` tidak boleh di-commit atau di-rsync ke tempat publik.
9. **Uji sebelum bilang selesai.** Minimal `php artisan test` hijau dan halaman
   utama/login bisa diakses (HTTP 200/302).
10. **Tinggalkan jejak.** Update `docs/KONTRAK.md`/`README.md`, registry port,
    dan daftar aplikasi di server setiap kali menambah aplikasi.

## Alur kerja standar

### 0. Cek konteks (1 menit)

```bash
podman --version; node -v
cd ~/Work/skill-agent-laravel && ./bin/status.sh
```

Baca `references/00-lokal-laptop.md`. Server hanya dicek saat akan deploy:
`ssh debian6 'hostname; php -v | head -1; podman ps --format "{{.Names}}\t{{.Ports}}"'`.

### 1. Tulis kontrak aplikasi

Salin `prompts/BUAT-APLIKASI.md`, isi enam bagian, minta agent mengulang
pemahamannya. Untuk aplikasi baru, tiru `prompts/contoh-terisi-sias6.md`;
untuk aplikasi yang menyerupai sikoku6, lihat `prompts/contoh-terisi-sikoku.md`.

Keluaran: `docs/KONTRAK.md` (peran, data, alur, aturan, status, port, fase) dan
daftar fase (Fase 1 fondasi, Fase 2 admin/master, Fase 3 fitur inti, Fase 4
laporan/cetak/UAT).

### 2. Pilih stack lokal

| Kebutuhan | Pilihan |
|---|---|
| Default | Laravel 13 + SQLite + PHP 8.4 container, `php artisan serve` |
| Butuh MySQL sejak awal | Uji di server lebih awal, atau buat container MySQL lokal (lihat `04-deploy`) |
| Butuh build aset | Node native (mise) + `npm install && npm run build` |

Jangan menambah Redis, queue, API, atau websocket kalau belum ada kebutuhan
nyata. Kalau butuh, jelaskan di kontrak dan siapkan fallback.

### 3. Scaffold di laptop

```bash
cd ~/Work/skill-agent-laravel
./bin/new-app.sh --name nama-aplikasi
```

Script akan: membuat Laravel 13 di `~/Work/nama-aplikasi`, memakai container
PHP/Composer bila PHP native tidak ada, menyiapkan SQLite, `.env` lokal,
migrasi, akun admin awal, `docs/KONTRAK.md`, git init, dan menjalankan server di
`http://127.0.0.1:<port>`. Tanpa script, ikuti langkah manual di
`references/04-deploy-dan-operasi.md`.

Perintah harian: `serve.sh`, `stop.sh`, `artisan.sh`, `composer.sh`,
`status.sh`, `logs.sh`, `test.sh` (lihat `CHEATSHEET.md`).

### 4. Bangun per fase (hemat token)

Setelah fase pertama, jangan menempel ulang kontrak. Gunakan
`prompts/PER-FASE.md`: agent hanya membaca `docs/STATUS.md` + file terkait.
Aturan lengkap: `references/09-hemat-token.md`.

- Mulai dari **fondasi**: migration, model, seeder, role, layout, auth.
- Lanjut **master data**, lalu **fitur inti**, lalu **laporan/cetak**.
- Controller tipis; logika di `app/Services`; validasi di FormRequest;
  otorisasi di Policy/Gate/middleware.
- Ikuti `references/03-arsitektur-dan-konvensi.md` dan `references/08-ui-ux.md`.
- Setiap fase: `./bin/artisan.sh <app> migrate`, `./bin/test.sh <app>`,
  perbaiki, lalu **perbarui `docs/STATUS.md`** (maks 40 baris, timpa).
  Jangan menumpuk 10 fitur lalu menguji sekali.

### 5. Uji di laptop

```bash
cd ~/Work/skill-agent-laravel
./bin/test.sh nama-aplikasi          # route:list + artisan test + pint
```

Checklist lengkap: `references/06-testing-dan-done.md`.

### 6. Deploy ke server (setelah stabil)

```bash
# 1) buat wadah aplikasi di server (MySQL + systemd + port)
./bin/new-app.sh --server --name nama-aplikasi

# 2) kirim kode lokal, migrasi, restart, health check
./bin/deploy.sh nama-aplikasi
```

`deploy.sh` tidak mengirim `.env` (kredensial server tetap MySQL). Migrasi
dijalankan di server. Uji ulang di server karena SQLite lokal ≠ MySQL produksi.
Rincian: `references/04-deploy-dan-operasi.md`.

### 7. Operasikan

```bash
./bin/status.sh              # aplikasi lokal
./bin/status.sh --server     # aplikasi di server
./bin/logs.sh nama-app       # log server dev lokal
./bin/logs.sh nama-app --server
./bin/backup-db.sh nama-app  # backup MySQL server (setelah deploy)
```

## Peta file

| File | Isi |
|---|---|
| `prompts/BUAT-APLIKASI.md` | Template prompt wajib: ROLE, GOAL, CONTEXT, CONSTRAINTS, TOOLS, DONE WHEN |
| `prompts/PER-FASE.md` | Prompt pendek per fase (hemat token) + versi satu baris |
| `prompts/PER-FITUR.md` | Prompt pola berulang pasca-Fase 4: tema, tombol massal, rekap rentang, grafik, logo |
| `prompts/LANJUT-FASE.md` | Prompt melanjutkan aplikasi yang sudah punya kontrak |
| `prompts/AUDIT-DAN-PERBAIKAN.md` | Prompt audit aplikasi lama lalu perbaiki |
| `prompts/contoh-terisi-sias6.md` | Contoh prompt terisi untuk aplikasi BARU (SIAS6) |
| `prompts/contoh-terisi-sikoku.md` | Contoh prompt terisi lengkap (aplikasi yang sudah ada di server) |
| `prompts/sias6/` | Prompt per fase SIAS6 siap tempel (fase 1–5), lihat README-nya |
| `references/00-lokal-laptop.md` | Lingkungan laptop, stack lokal, perintah, batasan SQLite |
| `references/01-server-debian6.md` | Inventaris server, versi, port, aturan |
| `references/02-referensi-aplikasi.md` | Sikoku6, pembiasaan, SIAS6; apa yang bisa ditiru |
| `references/03-arsitektur-dan-konvensi.md` | Pola kode, controller/service/policy, migrasi, Excel |
| `references/04-deploy-dan-operasi.md` | Lokal, scaffold, podman, systemd, deploy, sinkron DB, funnel, backup |
| `references/05-keamanan.md` | Checklist keamanan dan anti-IDOR |
| `references/06-testing-dan-done.md` | Strategi tes, tes server, dan definisi selesai |
| `references/07-troubleshooting.md` | Gejala → penyebab → perbaikan (lokal & server, termasuk jebakan MySQL/logo/symlink) |
| `references/08-ui-ux.md` | Bahasa Indonesia, mobile-first, tema, sidebar/drawer, ikon, grafik, logo, aksi massal, cetak, komponen |
| `references/09-hemat-token.md` | Cara bekerja per fase tanpa menempel ulang kontrak |
| `templates/` | AGENTS.md, KONTRAK.md, .env lokal/server, systemd, nginx, Dockerfile, compose |
| `templates/blade/` | Snippet siap salin: icon, theme-menu, brand, sidebar (+README prasyarat) |
| `bin/` | new-app, serve, stop, artisan, composer, deploy, status, logs, test, backup, ports, sync |
| `config/ports.local.tsv` | Registry port aplikasi lokal |
| `config/ports.tsv` | Registry port aplikasi server |
| `config/server.env.example` | Konfigurasi koneksi server |

## Perintah cepat

```bash
./install.sh                          # pasang skill + symlink + cek koneksi
./bin/new-app.sh --name absensi2      # buat aplikasi LOKAL + jalankan
./bin/serve.sh absensi2               # jalankan lagi
./bin/stop.sh absensi2                # hentikan
./bin/status.sh                       # status aplikasi lokal
./bin/test.sh absensi2                # route + test + pint
./bin/artisan.sh absensi2 migrate     # artisan di container
./bin/new-app.sh --server --name absensi2   # wadah di server
./bin/deploy.sh absensi2              # sinkron lokal -> server
./bin/backup-db.sh absensi2           # backup MySQL server
```

## Selesai berarti

Semua poin di `references/06-testing-dan-done.md` terpenuhi: aplikasi bisa
diakses di laptop, login & role bekerja, data tidak bisa diakses lintas peran,
migrasi dan seeder deterministik, tes hijau, dokumentasi dan port tercatat,
perubahan tampilan terverifikasi screenshot desktop + HP,
deploy ke server diuji (bila diminta), backup dibuat/diuji, dan tidak ada
rahasia di git.
