Gunakan skill laravel-webapp. Kerjakan FASE 4 — Laporan, export & UAT untuk sias6.

Baca hanya:
- docs/STATUS.md
- app/Http/Controllers (laporan), app/Services, resources/views (laporan)
- docs/KONTRAK.md bagian 6 (DONE WHEN)

Tugas:
1. Rekap sekolah: filter bulan, rombel, status; ringkasan per kelas (jumlah
   hadir/terlambat/sakit/izin/alpa, persentase).
2. Export Excel rekap sesuai filter (phpoffice/phpspreadsheet).
3. Cetak PDF rekap kelas/bulan (barryvdh/laravel-dompdf) atau halaman print
   CSS bila PDF tidak diperlukan.
4. Dashboard ringkas: kehadiran hari ini, kelas belum diabsen, siswa alpa
   terbanyak bulan ini.
5. UAT lokal: jalankan semua alur per peran, uji IDOR, validasi pesan
   Indonesia, empty state, dan tampilan HP.
6. Perbarui docs/KONTRAK.md bila ada keputusan baru, README.md, dan buat
   backup SQLite.

Selesai bila:
- [ ] Rekap sekolah, export, dan cetak berjalan untuk data uji.
- [ ] Semua checklist DONE WHEN di kontrak bagian 6 tercentang (lokal).
- [ ] ./bin/test.sh sias6 hijau; tidak ada error di storage/logs/laravel.log.
- [ ] ./bin/status.sh sias6 menunjukkan HTTP 200; STATUS diperbarui.
- [ ] Backup SQLite dibuat dan kode di-commit.

Aturan:
- Jangan deploy di fase ini.
- Jangan ubah skema tanpa migrasi baru.
- Jangan hapus data uji sebelum UAT selesai.
- Jangan tampilkan file/log penuh; ringkas saja.

Setelah selesai:
- Catat di STATUS: fase 4 selesai; berikutnya fase 5 — deploy (bila diminta).
- Commit: "Fase 4: laporan, export, cetak, UAT".
- Laporan akhir maks 10 baris: file berubah, tes, risiko, next.
