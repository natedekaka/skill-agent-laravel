Gunakan skill laravel-webapp. Kerjakan FASE 2 — Master data & import untuk sias6.

Baca hanya:
- docs/STATUS.md
- app/Models, database/migrations, app/Http/Controllers, resources/views
  (bagian master data)
- docs/KONTRAK.md bagian 3–4 bila perlu

Tugas:
1. CRUD Tahun Ajaran (nama, tanggal mulai/selesai, aktif) dan Semester.
2. CRUD Rombel (nama, tingkat, tahun ajaran, wali kelas).
3. CRUD Siswa: NISN unik, nama, jenis kelamin L/P, rombel per tahun ajaran,
   status aktif/nonaktif.
4. CRUD akun guru + penetapan wali kelas dan guru piket per rombel.
5. Import siswa dari Excel (phpoffice/phpspreadsheet): template kolom NISN,
   Nama, Kelas, Jenis Kelamin; validasi per baris; laporan baris gagal;
   sediakan unduh template.
6. Seeder data contoh lokal: 1 tahun ajaran, 2 rombel, 10 siswa, 2 guru.
7. Tes: CRUD hanya admin, import valid/gagal, NISN duplikat, non-admin 403.

Keputusan yang sudah ditetapkan:
- Siswa punya satu absensi per tanggal (unique disiapkan di Fase 3).
- Data historis tidak dihapus; gunakan status aktif/nonaktif.
- Satu baris gagal tidak membatalkan seluruh file import.

Selesai bila:
- [ ] Admin bisa mengelola tahun ajaran, rombel, siswa, guru, dan pemetaan.
- [ ] Import 100+ baris contoh berhasil; baris salah dilaporkan jelas.
- [ ] Non-admin tidak bisa membuka route master data (403).
- [ ] ./bin/test.sh sias6 hijau; docs/STATUS.md diperbarui.

Aturan:
- Fase ini saja; absensi harian belum dikerjakan.
- Buat migrasi baru; jangan mengedit migrasi yang sudah dijalankan.
- Jangan deploy ke server.
- Jangan tampilkan file/log penuh; ringkas saja.

Setelah selesai:
- Catat di STATUS: fase 2 selesai; berikutnya fase 3 — absensi harian & rekap.
- Commit: "Fase 2: master data dan import siswa".
- Laporan akhir maks 10 baris: file berubah, tes, risiko, next.
