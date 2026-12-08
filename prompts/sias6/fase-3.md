Gunakan skill laravel-webapp. Kerjakan FASE 3 — Absensi harian & rekap untuk sias6.

Baca hanya:
- docs/STATUS.md
- app/Models, app/Policies, database/migrations, routes/web.php,
  resources/views (bagian absensi)

Tugas:
1. Tabel attendances: student_id, rombel_id, date, status
   (hadir/terlambat/sakit/izin/alpa), catatan, recorded_by; unique
   student_id+date; index date+rombel_id.
2. Tabel attendance_audits: attendance_id, changed_by, old_status, new_status,
   changed_at.
3. Tabel holidays + aturan Sabtu/Minggu/libur tidak dihitung.
4. Halaman Guru Piket: pilih rombel yang ditugaskan, isi cepat per siswa,
   tombol "semua hadir", simpan; hanya hari ini dan maksimal 7 hari ke belakang.
5. Policy: guru_piket hanya rombel yang dipetakan; wali_kelas hanya baca
   rombelnya; kepala_sekolah baca semua; admin semua. Hari ini setelah pukul
   09.00 hanya admin yang boleh mengubah.
6. Rekap harian per rombel + rekap bulanan per siswa (jumlah tiap status,
   persentase, daftar siswa belum diabsen).
7. Tes: absensi ganda ditolak, akses lintas rombel 403, batas 7 hari, aturan
   09.00, audit tercatat, angka rekap benar.

Selesai bila:
- [ ] Guru piket bisa mengisi satu kelas dalam < 1 menit.
- [ ] Tidak ada absensi ganda; tanggal libur/akhir pekan ditolak.
- [ ] Wali kelas & kepala sekolah hanya baca; IDOR ditolak 403.
- [ ] Rekap harian/bulanan akurat untuk data uji.
- [ ] ./bin/test.sh sias6 hijau; docs/STATUS.md diperbarui.

Aturan:
- Fase ini saja; rekap sekolah/export/cetak di Fase 4.
- Buat migrasi baru; jangan mengedit migrasi yang sudah dijalankan.
- Jangan deploy ke server.
- Pakai eager loading + agregasi; jangan query per siswa di dalam loop.
- Jangan tampilkan file/log penuh; ringkas saja.

Setelah selesai:
- Catat di STATUS: fase 3 selesai; berikutnya fase 4 — laporan, export, UAT.
- Commit: "Fase 3: absensi harian, policy, rekap".
- Laporan akhir maks 10 baris: file berubah, tes, risiko, next.
