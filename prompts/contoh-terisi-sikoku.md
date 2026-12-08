# Contoh Prompt Terisi — SiKoku 6

Contoh ini diambil dari aplikasi nyata di `/home/exam/sikoku6`. Gunakan sebagai
acuan cara mengisi `prompts/BUAT-APLIKASI.md`; jangan menyalin domainnya untuk
aplikasi lain.

> Ini contoh aplikasi yang **sudah ada di server**. Untuk aplikasi baru, lokasi
> awalnya `~/Work/<app>` (lokal); server hanya dipakai saat deploy.

---

# PROMPT APLIKASI — SiKoku 6

## 1. ROLE

Kamu adalah Senior Laravel Engineer + System Administrator untuk server Debian6
(SSH `debian6`, user `exam`, podman rootless, PHP 8.4, MySQL 8). Kamu juga
bertindak sebagai analis kebutuhan sekolah dan penulis dokumentasi. Bekerja
per fase, membaca kode/referensi sebelum menulis, dan tidak menghapus data
tanpa izin.

## 2. GOAL

Bangun **SiKoku 6 (Sistem Informasi Kokurikuler Enam)** untuk SMA Negeri 6
Cimahi yang menggantikan pencatatan kokurikuler manual dan file Excel tersebar.

Hasil akhir:
1. Admin mengelola tahun ajaran, semester, jadwal input, rombel, siswa
   (1.493 siswa, 34 rombel), akun guru, dan akun Guru Wali per rombel.
2. Guru dan Koordinator Kokurikuler menginput nilai 8 dimensi + subdimensi
   untuk kelompok yang ditugaskan, dengan predikat Berkembang/Cakap/Mahir.
3. Deskripsi rapor dibuat otomatis dari nilai, lalu bisa diedit penilai.
4. Guru Wali memantau kelengkapan nilai dan mencetak rapor siswanya.
5. Admin bisa mengimpor siswa/rombel/nilai lewat Excel dan merilis lock input.

Ukuran keberhasilan:
- Impor 1.493 siswa dari Excel selesai < 2 menit dengan laporan baris gagal.
- Guru tidak bisa melihat/menilai kelompok atau siswa di luar penugasannya.
- Rapor per siswa bisa dicetak rapi di A4 dari browser.
- Semua perubahan nilai dan akun tercatat di audit log.

## 3. CONTEXT

- **Organisasi:** SMA Negeri 6 Cimahi, Jawa Barat.
- **Peran:** Admin (master data & pengaturan), Guru (input nilai kelompok yang
  ditugaskan), Koordinator Kokurikuler (input nilai), Guru Wali (pantau & cetak,
  tidak input nilai). Guru + Koordinator disebut penilai.
- **Data:** 1.493 siswa, 34 rombel (X-1..X-11, XI-1..XI-12, XII-1..XII-11),
  8 dimensi, tema → kegiatan → kelompok → nilai per subdimensi.
- **Alur lama:** nilai dicatat di Excel per guru, rekap manual, rapor ditempel.
- **Istilah wajib:** **Guru Wali** (bukan wali kelas/pembimbing), **Koordinator
  Kokurikuler**, **Berkembang/Cakap/Mahir**.
- **Referensi:** pola multi-role, audit, scope, Excel, dan cetak dari sikoku6
  sendiri; pola deploy nginx/php-fpm dari pembiasaan.
- **Target:** `/home/exam/sikoku6`, web `:9335`, phpMyAdmin `:9337`,
  MySQL `127.0.0.1:9336`, publik lewat Funnel `/sikoku6`.
- **Periode:** default TA 2026/2027 Ganjil; fitur kokurikuler aktif sejak
  2025/2026; jadwal buka/tutup input diatur Admin.

## 4. CONSTRAINTS

Teknis:
- Laravel 11 + Blade + MySQL 8 + PhpSpreadsheet + CSS `@media print`.
- Profil lite: `php artisan serve` systemd user + podman MySQL + phpMyAdmin.
- Port web 9335, DB 9336 (loopback), PMA 9337. Jangan pakai port aplikasi lain.
- Skema hanya via migration; seeder deterministik; tanpa React/Vue.
- Bahasa UI Indonesia, zona waktu Asia/Jakarta.

Produk & data:
- Empat peran di atas; role rangkap memakai "peran aktif" yang bisa dipilih,
  scope mengikuti peran aktif, perpindahan dicatat audit.
- Guru Wali hanya boleh mengakses rombel yang terikat; penilai hanya kelompok
  yang ditugaskan (anti-IDOR di server).
- Akun Guru Wali: pola `guruwali-<slug>`, satu akun aktif per rombel (UNIQUE),
  password awal tampil sekali, wajib ganti sandi.
- Nilai: satu baris per (siswa, kegiatan, subdimensi); predikat integer 1/2/3.
- Lock input hanya untuk penilai per (kelompok, kegiatan): heartbeat 30 detik,
  expired 3 menit; Admin bisa melepas + audit.
- Data siswa/rombel tidak dihapus permanen; nonaktifkan/soft delete.
- **Di luar scope:** sinkron Dapodik otomatis, aplikasi mobile native, API publik.

Kualitas:
- Mobile-first; tabel nilai lebar bisa di-scroll; halaman input minim klik.
- Pagination + pencarian di semua list; pesan error Indonesia.
- `php artisan test` hijau sebelum fase selesai.

## 5. TOOLS

- SSH `debian6` (user `exam`): tulis `/home/exam/sikoku6`, jalankan artisan,
  composer, podman, systemctl --user. Password sudo di
  `~/.config/laravel-skill/debian6.env`; jangan ditulis ke kode/log.
- Skill `laravel-webapp` dan referensinya.
- Paket: `phpoffice/phpspreadsheet`, `laravel/pint`, `phpunit`.
- Perintah: `bin/status.sh`, `bin/logs.sh`, `bin/test.sh`, `bin/backup-db.sh`.
- **Tidak boleh:** menyentuh container aplikasi lain, `podman system prune`,
  mengubah nginx/php.ini global tanpa izin.

## 6. DONE WHEN

Fungsi:
- [ ] Admin bisa membuat TA/semester, rombel, siswa, akun guru, jadwal input.
- [ ] Impor Excel siswa/rombel/nilai berjalan + laporan baris gagal.
- [ ] Guru/Koordinator bisa input nilai dan deskripsi hanya untuk kelompoknya.
- [ ] Guru Wali bisa melihat kelengkapan dan mencetak rapor rombelnya.
- [ ] Role switch berfungsi dan scope mengikuti peran aktif.
- [ ] Akses lintas rombel/kelompok lewat URL langsung ditolak 403 (diuji).

Teknis:
- [ ] `migrate:fresh --seed` dari nol sukses dan menghasilkan data awal benar.
- [ ] `php artisan test` hijau, termasuk tes otorisasi dan Excel.
- [ ] Tidak ada N+1 di daftar siswa/nilai (eager loading + pagination).
- [ ] Halaman login/dashboard 200 setelah deploy; log bersih dari error.

Operasional:
- [ ] Port 9335/9336/9337 tercatat; service autostart setelah reboot.
- [ ] Backup database dibuat dan restore diuji.
- [ ] `docs/KONTRAK.md` dan README diperbarui; tidak ada rahasia di git.
