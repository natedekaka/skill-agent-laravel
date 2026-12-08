# Prompt SIAS6 per Fase

Folder ini berisi prompt **siap tempel**, satu file per fase. Isinya sudah
terisi untuk aplikasi SIAS6, jadi tinggal buka file lalu salin seluruh isinya.

| Urutan | File | Fokus | Selesai bila |
|---|---|---|---|
| 1 | `fase-1.md` | Auth, role, layout, tes akses | Login + 403 per peran |
| 2 | `fase-2.md` | Tahun ajaran, rombel, siswa, guru, import Excel | Master data + import |
| 3 | `fase-3.md` | Absensi harian, policy, rekap | Absensi + rekap benar |
| 4 | `fase-4.md` | Rekap sekolah, export, cetak, UAT | DONE WHEN lokal |
| 5 | `fase-5-deploy.md` | Deploy ke debian6 (opsional) | Live + backup diuji |

## Cara pakai

1. Buka `fase-1.md`, salin **seluruh isi file** ke chat agent.
2. Tunggu selesai; cek `~/Work/sias6/docs/STATUS.md` dan commit.
3. Untuk fase berikutnya, **mulai sesi baru** (disarankan), lalu salin
   `fase-2.md`, dan seterusnya.
4. Jangan menempel semua fase sekaligus — satu fase per sesi.

## Aturan penting

- Jangan menempel ulang `docs/KONTRAK.md`; prompt sudah menyuruh agent membaca
  `docs/STATUS.md` saja.
- Jika agent menyimpang, hentikan dan ingatkan: "fase ini saja, baca STATUS".
- Fase 5 hanya dijalankan setelah Fase 4 hijau dan aplikasi stabil.
- Setelah tiap fase, pastikan STATUS diperbarui dan kode di-commit.
