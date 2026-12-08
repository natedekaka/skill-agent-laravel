# Prompt Per Fase — Hemat Token

Kontrak aplikasi (`docs/KONTRAK.md`) panjang dan **tidak perlu ditempel ulang**
setiap fase. Setelah Fase 1, gunakan prompt pendek di bawah. Agent hanya membaca
`docs/STATUS.md` (maks 40 baris) + file yang terkait tugas.

> Untuk SIAS6, prompt tiap fase sudah terisi dan tinggal disalin:
> `prompts/sias6/fase-1.md` sampai `prompts/sias6/fase-5-deploy.md`.
> Lihat `prompts/sias6/README.md`.

## Cara pakai

1. Ganti `{{...}}`. Jangan tempel isi kontrak.
2. Tempel satu blok ke chat (±15 baris).
3. Minta agent menutup dengan laporan ≤10 baris dan memperbarui
   `docs/STATUS.md`.

---

## Versi standar (salin ini)

```markdown
Gunakan skill laravel-webapp. Kerjakan FASE {{N}} — {{NAMA_FASE}} untuk {{APP}}.

Baca hanya:
- docs/STATUS.md
- file yang terkait tugas di bawah (jangan scan seluruh repo)

Jangan baca ulang docs/KONTRAK.md penuh.

Tugas:
{{1–3 baris, spesifik dan bisa diuji}}

Selesai bila:
- [ ] {{HASIL_1}}
- [ ] {{HASIL_2}}
- [ ] ./bin/test.sh {{APP}} hijau
- [ ] docs/STATUS.md diperbarui (maks 40 baris, timpa bukan tambah)

Aturan:
- Fase ini saja; jangan sentuh fitur di luar tugas.
- Migrasi lama jangan diedit; buat migrasi baru.
- Jangan deploy ke server.
- Jangan tampilkan file/log penuh; ringkas saja.

Laporan akhir maks 10 baris: file berubah, tes, risiko, next.
Mulai sekarang.
```

## Versi satu baris (paling hemat)

Untuk tugas kecil/lanjutan yang sudah jelas:

```text
Lanjut {{APP}} fase {{N}}: {{TUGAS}}. Baca docs/STATUS.md saja.
Tes ./bin/test.sh {{APP}}. Perbarui STATUS. Laporan ≤10 baris.
```

## Contoh terisi — SIAS6

```markdown
Gunakan skill laravel-webapp. Kerjakan FASE 2 — Master data untuk sias6.

Baca hanya:
- docs/STATUS.md
- app/Models, database/migrations, app/Http/Controllers/Master
- docs/KONTRAK.md bagian 3 dan 4 saja

Tugas:
Tahun ajaran + rombel + siswa + akun guru + pemetaan wali kelas/guru piket,
plus import siswa dari Excel dengan laporan baris gagal.

Selesai bila:
- [ ] Admin bisa CRUD tahun ajaran dan rombel.
- [ ] Import Excel 1.500 baris masuk; baris gagal dilaporkan.
- [ ] Wali kelas/guru piket terpetakan per rombel.
- [ ] ./bin/test.sh sias6 hijau
- [ ] docs/STATUS.md diperbarui

Aturan:
- Fase ini saja; absensi harian belum dikerjakan.
- Migrasi lama jangan diedit; buat migrasi baru.
- Jangan deploy ke server.
- Jangan tampilkan file/log penuh; ringkas saja.

Laporan akhir maks 10 baris: file berubah, tes, risiko, next.
Mulai sekarang.
```

## Aturan hemat token untuk agent

- Jangan mengulang penjelasan kontrak; cukup baca `docs/STATUS.md`.
- Baca file dengan `sed -n`/grep untuk bagian yang relevan, bukan seluruh file.
- Log: `tail -n 50`, bukan seluruh log.
- Tes: `./bin/test.sh <app> --filter=Nama` bila hanya satu fitur.
- Laporan akhir ≤10 baris; detail masuk `docs/STATUS.md` atau commit message.
- Satu fase per sesi. Bila konteks sudah panjang, mulai sesi baru dan tempel
  prompt per fase lagi (STATUS.md sudah menyimpan keadaan).
