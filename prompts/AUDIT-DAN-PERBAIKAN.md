# Prompt: Audit dan Perbaikan Aplikasi Lama

Gunakan untuk aplikasi yang sudah jalan tetapi belum jelas kondisinya, atau
sebelum menambah fitur besar. Audit dulu, perbaiki hal yang memblokir, baru
bangun fitur.

---

```markdown
# AUDIT — {{NAMA_APLIKASI}}

Kamu Senior Laravel Engineer + reviewer keamanan. Tugasmu mengaudit aplikasi
`{{PATH}}` (bisa `~/Work/{{slug}}` di laptop atau `/home/exam/{{slug}}` di
server debian6), melaporkan temuan, lalu memperbaiki temuan **P0/P1** dengan
izin.

## Ruang lingkup audit
1. **Jalan/tidak:** service, HTTP, log error 7 hari, `php artisan about`.
2. **Database:** migration vs skema aktual, data yatim, index/FK hilang,
   kolom tanpa validasi, data duplikat.
3. **Keamanan:** auth, role, anti-IDOR (coba akses ID milik peran lain),
   mass assignment, CSRF, XSS, upload, rate limit login, `APP_DEBUG`.
4. **Kualitas kode:** controller gemuk, query N+1, duplikasi logika, unused
   code, error handling, transaksi pada operasi multi-tabel.
5. **UX:** halaman error, empty state, pagination, mobile, teks Indonesia,
   aksesibilitas dasar.
6. **Operasional:** backup ada/tidak, restore diuji/tidak, `.env` bocor,
   port bentrok, autostart, disk.

## Aturan
- Jangan mengubah kode sebelum laporan audit selesai dan disetujui.
- Jangan menghapus data; usulkan migration perbaikan.
- Setiap temuan: bukti (file:baris / perintah / respons), dampak, tingkat
  (P0 kritis, P1 tinggi, P2 sedang, P3 rendah), usulan perbaikan.
- Perbaiki P0/P1 dulu, satu per satu, dengan tes.

## Format laporan
| # | Tingkat | Temuan | Bukti | Dampak | Perbaikan |
|---|---------|--------|-------|--------|-----------|

Lalu:
1. Ringkasan eksekutif (5 baris).
2. Rencana perbaikan berurutan + estimasi.
3. Setelah disetujui: implementasi, tes, deploy, laporan hasil.

## Selesai bila
- [ ] Semua P0/P1 tertutup dan diuji.
- [ ] `./bin/test.sh {{slug}}` hijau (lokal), atau `--server` setelah deploy.
- [ ] Aplikasi tetap bisa diakses dan data lama utuh.
- [ ] `docs/AUDIT-{{tanggal}}.md` tersimpan.
```
