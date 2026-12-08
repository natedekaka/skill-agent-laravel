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
| exam6 | Laravel + MySQL + Redis | `/home/exam/exam6` | 8080 / 8081 / 3313 | aplikasi ujian, container app+pma+db+redis |
| ulangan_tuntas | Laravel + MySQL + Redis | `/home/exam/ulangan_tuntas` | 9327 / 9328 / 3314 | bank soal/ujian |
| ulangan_lms | Laravel + MySQL + Redis | `/home/exam/ulangan_lms` | 9329 / 9330 / 3315 | LMS |
| qooz | Laravel API + web | `/home/exam/qooz` | 3000 / 8090 / 8091 / 3310 | pemisahan API & web |
| absensi-siswa | PHP/Laravel + MariaDB | `/home/exam/absensi-siswa` | 8082 / 8083 | absensi sederhana |
| inventaris-labkom | PHP + MariaDB | `/home/exam/inventaris-labkom` | 8088 / 8089 / 3309 | inventaris |
| pelengkap-rapor | PHP + MariaDB | `/home/exam/Pelengkap-Rapor` | 9092 / 9093 | pelengkap rapor |

Referensi terbaik untuk aplikasi baru: **sikoku6** (struktur kode) +
**pembiasaan** (dokumen proyek & deploy container).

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
