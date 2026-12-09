# 02 — Aplikasi Referensi

Jangan mulai dari nol. Server sudah punya beberapa aplikasi Laravel yang berjalan
dan sudah melewati pemakaian nyata. Baca yang relevan lewat SSH, tiru polanya,
jangan salin domain atau datanya. Aplikasi baru tetap dibuat di laptop.

> Contoh: `ssh debian6 'sed -n \"1,200p\" /home/exam/sikoku6/routes/web.php'`
> atau `ssh debian6 'cat /home/exam/sikoku6/docs/KONTRAK.md'`.

## Katalog

| Aplikasi | Stack | Path | Web / PMA / DB | Yang layak ditiru |
|---|---|---|---|---|
| **sikoku6** | Laravel 11, PHP 8.4, MySQL 8, PhpSpreadsheet | `/home/exam/sikoku6` | 9335 / 9337 / 9336 | Multi-role + peran aktif, audit, scope anti-IDOR, service, Excel template+import, cetak rapor, lock heartbeat, pagination Indonesia |
| **pembiasaan** | Laravel 13, PHP 8.4-fpm, MariaDB, nginx, compose | `/var/www/pembiasaan` | 9320 / 9321 / internal | AGENTS.md proyek, Dockerfile+compose+nginx, service (`ScheduleResolver`, `RecapService`), policy, laporan DRAFT→LOCKED |
| **sias6** | Laravel 13, Blade, SQLite lokal → MySQL 8 server (profil lite) | repo publik `github.com/natedekaka/sias6`; server `/home/exam/sias6` | 9341 / 9342 / 9343 | contoh aplikasi baru end-to-end jalur utama skill ini: 4 peran + policy per rombel, import roster resmi idempoten, tombol sakti isi-yang-kosong, rekap siswa rentang, grafik SVG, tema+sidebar, profil sekolah+logo, manajemen pengguna |
| exam6 | Laravel + MySQL + Redis | `/home/exam/exam6` | 8080 / 8081 / 3313 | aplikasi ujian, container app+pma+db+redis |
| ulangan_tuntas | Laravel + MySQL + Redis | `/home/exam/ulangan_tuntas` | 9327 / 9328 / 3314 | bank soal/ujian |
| ulangan_lms | Laravel + MySQL + Redis | `/home/exam/ulangan_lms` | 9329 / 9330 / 3315 | LMS |
| qooz | Laravel API + web | `/home/exam/qooz` | 3000 / 8090 / 8091 / 3310 | pemisahan API & web |
| absensi-siswa | PHP/Laravel + MariaDB | `/home/exam/absensi-siswa` | 8082 / 8083 | absensi sederhana |
| inventaris-labkom | PHP + MariaDB | `/home/exam/inventaris-labkom` | 8088 / 8089 / 3309 | inventaris |
| pelengkap-rapor | PHP + MariaDB | `/home/exam/Pelengkap-Rapor` | 9092 / 9093 | pelengkap rapor |

Referensi terbaik untuk aplikasi baru: **sikoku6** (struktur kode) +
**pembiasaan** (dokumen proyek & deploy container). Untuk aplikasi baru yang
mengikuti jalur utama skill ini (Laravel 13 + Blade, lokal SQLite → server
lite MySQL), contoh paling dekat adalah **SIAS6** — pelajari pola di bawah,
jangan salin domain absensinya mentah-mentah.

## Cara menambang referensi (10 menit)

```bash
APP=/home/exam/sikoku6
cd $APP

# 1.kontrak & aturan proyek
cat docs/KONTRAK.md 2>/dev/null
cat AGENTS.md 2>/dev/null
cat README.md | head -60

# 2. peta aplikasi
find app database/migrations resources/views routes tests -type f | sort
cat routes/web.php
cat composer.json

# 3. pola yang dicari
grep -R "class .*Service" -n app/Services | head
grep -R "middleware('role" -n routes app/Http
grep -R "DB::transaction" -n app | head
grep -R "with(\[" -n app/Http/Controllers | head

# 4. deploy
cat /home/exam/.config/systemd/user/sikoku6-*.service
grep -E '^(APP_|DB_|SESSION_|CACHE_|QUEUE_)' .env | sed -E 's/(PASSWORD|KEY)=.*/\1=***/'
```

## Pelajaran kunci dari sikoku6

### 1. Kontrak tertulis menyelamatkan proyek

`docs/KONTRAK.md` berisi 12 poin final (peran, skala data, istilah, alur, stack,
lokasi). Fase berikutnya membaca file itu, bukan prompt panjang. Tiru pola ini:
**satu kontrak, banyak fase**.

### 2. Peran aktif + scope, bukan cek role tersebar

- `users.active_role_slug` menyimpan peran yang sedang dipakai.
- `EnsureRole` middleware membatasi grup route.
- `User::hasActiveRole()` dipakai konsisten.
- Scope Eloquent (`GuruWaliScope`) + middleware `EnsureGuruWaliRombel` mencegah
  IDOR walaupun URL ditebak.
- Setiap perpindahan peran dicatat `AuditService`.

### 3. Controller tipis, service yang tahu aturan

Contoh: `ScoreService::save()` memvalidasi anggota kelompok, subdimensi,
predikat, menyimpan dalam transaksi, lalu audit. Controller hanya validasi
request + panggil service + redirect.

### 4. Excel serius

- Template dibuat server-side dengan header, petunjuk, dropdown validasi,
  sheet referensi tersembunyi.
- Import mengembalikan ringkasan `dibuat/sudah_ada/gagal/errors`.
- Baris gagal ditulis ke file laporan terpisah yang bisa diunduh.
- Upsert memakai kunci bisnis (NISN), bukan ID.

### 5. Cetak rapor pakai CSS print

`resources/views/guru-wali/cetak/rapor.blade.php` + `@media print` cukup; tidak
perlu PDF server kecuali diminta. Pastikan ukuran A4, page-break per siswa, dan
tombol cetak `window.print()`.

### 6. Bukti kualitas ada di tes

`tests/Feature` menguji login, pagination Indonesia, pembatasan akun, form nilai,
lock, dan fase Guru Wali. Tes memakai SQLite in-memory (`phpunit.xml`) sehingga
cepat dan tidak mengotori database produksi.

## Pelajaran kunci dari pembiasaan

### 1. `AGENTS.md` per aplikasi

Berisi tujuan, stack yang tidak boleh diubah, lokasi & port, struktur folder,
aturan coding, domain rules, perintah Docker, testing, git, dan definition of
done. Agent berikutnya langsung patuh. Template: `templates/AGENTS.md.template`.

### 2. Deploy container yang rapi

- `Dockerfile` php:8.4-fpm-alpine + ekstensi + opcache + user uid 1000.
- `compose.yaml`: app, nginx, mariadb (named volume), phpMyAdmin.
- nginx `try_files ... /index.php?$query_string`, `fastcgi_pass app:9000`.
- Port host unik (9320/9321), tidak memakai 80/8000/8080.

### 3. Domain rules eksplisit

Jadwal laporan, status DRAFT→SUBMITTED→LOCKED, koreksi dengan approval, dan
pembatasan PJ/Wali ditulis sebagai aturan yang harus diuji, bukan diserahkan ke
improvisasi agent.

## Pelajaran kunci dari SIAS6

SIAS6 dibangun mengikuti skill ini dari Fase 0 sampai deploy (41 commit).
Pola berikut terbukti jalan di laptop + server dan layak ditiru generiknya —
code contohnya ada di repo publik SIAS6 pada path yang disebut.

### 1. Profil lite end-to-end adalah jalur default yang terbukti

Lokal Podman + SQLite (`php artisan serve` container) → server Debian PHP
native + MySQL 8 container + systemd user. Tidak perlu Docker compose untuk
aplikasi CRUD/laporan biasa. Deploy memakai `deploy.sh` skill (rsync tanpa
`.env`/`vendor`/database lokal), lalu diuji ulang di server. Lihat
`references/04-deploy-dan-operasi.md`.

### 2. Aturan domain ditulis sebagai Policy, bukan sekadar UI

Contoh: guru piket hanya rombel assigned, boleh mengisi kapan saja untuk
hari ini s.d. 7 hari ke belakang, akhir pekan/libur ditolak; admin bebas;
wali/kepala read-only (`app/Policies/RombelPolicy.php`). Setiap endpoint
tulis tetap memanggil `Gate::authorize` yang sama — tombol yang disembunyikan
di Blade bukan pengaman.

### 3. Aksi massal “isi yang kosong saja” (tombol sakti)

Untuk input berulang satu kelas: satu klik menandai semua yang **belum
terabsen** sebagai status default, data yang sudah berstatus pengecualian
tidak disentuh, klik kedua idempoten. Pola sama diperluas global: loop
rombel yang lolos `Gate::record` pada tanggal itu + tahun ajaran aktif,
dalam satu transaksi, plus dialog konfirmasi berlabel jumlah. Contoh:
`AttendanceController::presentAll()` & `presentAllRombels()`. Route statis
massal **harus didaftarkan sebelum** route `{rombel}` agar tidak tertangkap
model binding. Detail UX di `references/08-ui-ux.md`.

### 4. Import roster resmi lewat Artisan command

Daftar resmi multi-sheet per kelas (judul + blok “Kelas: …” + baris siswa)
diimpor dengan command khusus (`app/Console/Commands/ImportRosterCommand.php`
di SIAS6): `--dry-run`, normalisasi kode (tanda kutip bocor), baris tanpa
kunci unik atau duplikat diberi kunci sementara berawalan `TMP-` untuk
dikoreksi manual, re-import idempoten, dan melepaskan rombel lama
berdasarkan daftar **id rombel** tahun itu — bukan kolom pivot yang tidak ada
(lihat jebakan MySQL di `07`). Perintah ini bukan pengganti import Excel
self-service per rombel (`StudentImportService`); keduanya sengaja dipisah.

### 5. Halaman rekap per entitas dengan rentang bebas

Untuk “cek satu siswa dalam kurun waktu tertentu”, buat halaman khusus
(`StudentRecapController` di SIAS6): pencarian dibatasi query siswa yang
berhak dilihat peran (query yang sama dipakai untuk otorisasi detail — di
luar itu 403), rentang mulai–selesai tervalidasi (tidak terbalik, maks
1 tahun), ringkasan per status + persentase, dan rincian per tanggal
berikut catatan. Pola yang sama berlaku untuk entitas lain (guru, kelas).

### 6. Profil sekolah & logo sebagai pengaturan singleton

Satu baris `school_profiles` (nama, aplikasi, alamat, kontak, kepala
sekolah, NIP, `logo_path`) yang diedit admin dan dipakai login, topbar, dan
kop PDF. Upload logo: validasi image maks 2MB, potong padding transparan
saat unggah, dan **wajib `imagesavealpha()` sebelum `imagepng()`** — tanpa
itu transparan berubah hitam (detail di `07`). Hapus logo = kosongkan path,
bukan menghapus baris profil.

### 7. Manajemen pengguna oleh admin, profil mandiri oleh semua peran

Satu halaman Pengguna untuk semua peran yang ada di aplikasi (bukan hanya
guru): buat/edit/reset password/nonaktifkan, penugasan terintegrasi di form
yang sama dengan checkbox “pilih semua” untuk penugasan massal. Pengaman:
tidak bisa menonaktifkan/menghapus diri sendiri atau admin aktif terakhir;
hapus permanen hanya bila belum ada penugasan dan belum pernah mencatat
data (selain itu nonaktifkan). Semua pengguna punya halaman Profil Saya
(ganti nama/email dengan password lama, ganti password sendiri) — ini jalur
resmi mengganti password awal hasil generate server tanpa `tinker`.

### 8. UI modern tanpa framework baru

Fondasi SIAS6 bertumbuh tanpa mengganti stack: token CSS + 5 tema
(`localStorage`, default ikuti sistem), sidebar desktop + drawer HP
berkelompok per peran, ikon SVG partial, login dua kolom, dan grafik
laporan SVG dari server (komposisi status + tren harian) dengan tabel tetap
menjadi sumber angka. Rinciannya di `references/08-ui-ux.md`; snippetnya di
`templates/blade/`.

## Yang **tidak** boleh ditiru

- Menyalin `.env`, password, atau dump data dari aplikasi lain.
- Menyalin seluruh domain (mis. tabel nilai) tanpa memahami kebutuhan baru.
- Memakai kembali port/container/volume aplikasi referensi.
- Mengedit aplikasi referensi untuk eksperimen. Buat aplikasi baru.

## Saat referensi tidak cukup

Kalau butuh pola yang belum ada (mis. antrian, API, multi-sekolah):

1. Cek dokumentasi resmi Laravel untuk versi yang dipakai.
2. Buat proof-of-concept kecil di aplikasi baru, bukan di aplikasi produksi.
3. Tambahkan tes yang membuktikan perilaku.
4. Catat keputusan di `docs/KONTRAK.md`.
