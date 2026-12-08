Gunakan skill laravel-webapp. Kerjakan FASE 1 — Fondasi untuk sias6.

Baca hanya:
- docs/STATUS.md
- docs/KONTRAK.md bagian 1–4 (sekali saja)
- routes/web.php, bootstrap/app.php, app/Models/User.php, resources/views/

Tugas:
1. Auth manual: halaman login, login/logout, redirect sesuai peran. Jangan
   menambah paket auth baru kecuali benar-benar perlu.
2. Role: kolom `role` pada users (admin, guru_piket, wali_kelas,
   kepala_sekolah), middleware `role`, akses salah peran ditolak 403.
3. Layout Blade mobile-first + menu berbeda per peran; CSS sederhana tanpa
   build tool baru.
4. Dashboard placeholder per peran.
5. Seeder admin (admin@sias6.local) + contoh akun tiap peran untuk tes lokal.
6. Tes fitur: login sukses/gagal, redirect per peran, akses ditolak 403.

Keputusan yang sudah ditetapkan:
- Nama aplikasi SIAS6, Bahasa Indonesia, zona Asia/Jakarta.
- Satu role per user pada fase ini; pemetaan wali kelas/guru piket dibuat di
  Fase 2.
- Jangan membuat fitur master data/absensi di fase ini.

Selesai bila:
- [ ] Login/logout berjalan; admin diarahkan ke dashboard admin.
- [ ] Role salah mendapat 403 (bukan hanya menu disembunyikan).
- [ ] ./bin/artisan.sh sias6 migrate dan ./bin/test.sh sias6 hijau.
- [ ] docs/STATUS.md diperbarui (maks 40 baris, timpa bukan tambah).

Aturan:
- Fase ini saja. Jangan sentuh fitur di luar tugas.
- Buat migrasi baru; jangan mengedit migrasi yang sudah dijalankan.
- Jangan deploy ke server.
- Jangan tampilkan file/log penuh; ringkas saja.

Setelah selesai:
- Catat di STATUS: fase 1 selesai; berikutnya fase 2 — master data.
- Commit: "Fase 1: fondasi auth, role, layout".
- Laporan akhir maks 10 baris: file berubah, tes, risiko, next.
