# 09 — Hemat Token Saat Bekerja Per Fase

Kontrak aplikasi sengaja lengkap. Kalau ditempel ulang setiap fase, konteks
membengkak dan agent mulai mengulang pekerjaan. Aturannya: **kontrak dibaca
sekali, status dibaca setiap fase**.

## Pembagian dokumen

| Dokumen | Isi | Dibaca kapan |
|---|---|---|
| `docs/KONTRAK.md` | tujuan, peran, aturan bisnis, definisi selesai | awal proyek + saat ragu |
| `docs/STATUS.md` | fase aktif, selesai, berikutnya, tes, blocker (≤40 baris) | setiap awal/akhir fase |
| `prompts/PER-FASE.md` | prompt pendek siap tempel | setiap mulai fase |
| `README.md` | cara menjalankan | saat butuh perintah |

`STATUS.md` adalah **memori kerja**. Timpa isinya setiap fase; jangan menambah
baris historis. Kalau ada keputusan besar, catat satu baris di kontrak.

## Aturan praktis

1. **Satu fase = satu prompt pendek.** Jangan menempel ulang ROLE/GOAL/CONTEXT.
2. **Baca selektif.** `sed -n`, `grep`, atau buka file yang disebut tugas saja.
   Jangan memindai seluruh repo "untuk aman".
3. **Log pendek.** `tail -n 50`, `--lines 50`. Jangan menampilkan log penuh.
4. **Tes terarah.** `./bin/test.sh <app> --filter=NamaTes` untuk satu fitur;
   tes penuh saat menutup fase.
5. **Laporan ≤10 baris.** File berubah, hasil tes, risiko, langkah berikutnya.
6. **Sesi baru per fase** bila konteks sudah panjang. `docs/STATUS.md` sudah
   cukup untuk melanjutkan tanpa riwayat chat.
7. **Jangan minta agent menjelaskan ulang kode** yang sudah ada; minta ringkas
   atau tunjuk file.
8. **Commit per fase.** Pesan commit menjadi ringkasan yang murah dibaca nanti.

## Contoh alur

Fase 1:

```text
Gunakan skill laravel-webapp. Kerjakan FASE 1 — Fondasi untuk sias6.
Baca docs/STATUS.md dan docs/KONTRAK.md bagian 3–4.
Tugas: auth + role (admin, guru_piket, wali_kelas, kepala_sekolah), layout,
migrasi users/roles, seeder admin. Selesai bila login & akses peran diuji.
Tes ./bin/test.sh sias6. Perbarui STATUS. Laporan ≤10 baris.
```

Fase 2 (sesi baru):

```text
Lanjut sias6 fase 2: master data + import Excel. Baca docs/STATUS.md saja.
Tes ./bin/test.sh sias6. Perbarui STATUS. Laporan ≤10 baris.
```

## Yang tidak menghemat token

- Menempel ulang kontrak 150 baris setiap fase.
- Meminta ringkasan seluruh aplikasi sebelum tugas kecil.
- Menampilkan `storage/logs/laravel.log` penuh.
- Menjelaskan rencana 20 langkah untuk perubahan 2 file.
- Menyimpan keputusan hanya di chat; sesi berikutnya tidak tahu.
