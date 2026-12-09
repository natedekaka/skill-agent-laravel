# Prompt Per Fitur — pola berulang pasca-Fase 4

Untuk pekerjaan tambahan yang polanya sudah terbukti (sumber: pengalaman
SIAS6, lihat `references/02-referensi-aplikasi.md`). Kontrak aplikasi tidak
perlu ditempel ulang; agent cukup membaca `docs/STATUS.md` + file terkait.

Aturan umum semua prompt di bawah:

- Kerjakan di **laptop dulu**; jangan deploy ke server sampai diminta.
- Tes terkait + `./bin/test.sh {{APP}}` hijau sebelum selesai.
- Perbarui `docs/STATUS.md` (maks 40 baris) dan commit di repo aplikasi
  (bila aplikasi punya hook auto-push, perubahan ikut ter-push).
- Laporan akhir maks 10 baris: file berubah, tes, risiko, next.

---

## 1. Tambah tema warna

```markdown
Gunakan skill laravel-webapp. Tambahkan tema "{{NAMA_TEMA}}" ke {{APP}}.

Baca references/08-ui-ux.md bagian "Tema warna" dan CSS tema yang ada.

Tugas:
- Tambah satu blok token [data-theme="{{SLUG}}"] mengikuti struktur token
  tema terang yang ada. Palet: {{DESKRIPSI_PALET}}.
- Tambahkan tombolnya di pemilih tema (semua kemunculannya) dan daftarkan
  slug di KEDUA script tema di layout + map meta theme-color.
- Jangan mengubah token tema lain atau script di aplikasi lain.

Selesai bila:
- [ ] Kontras teks/latar utama semua ≥ 4,5:1 (hitung dan laporkan angkanya)
- [ ] Halaman login terverifikasi dengan tema baru aktif (screenshot)
- [ ] Tes tema diperbarui (daftar tema + pilihan di menu), test.sh hijau
```

## 2. Aksi massal sekali klik (tombol sakti)

```markdown
Gunakan skill laravel-webapp. Tambahkan tombol massal "{{LABEL}}" ke {{APP}}
untuk {{KONTEKS, mis. menandai hadir satu kelas}}.

Baca references/08-ui-ux.md bagian "Aksi massal" dan policy yang berlaku.

Tugas:
- Satu klik langsung tersimpan di server, hanya untuk baris yang BELUM
  terdata (yang sudah berstatus lain tidak diubah), idempoten bila diulang.
- Dialog konfirmasi bila massal lintas grup (sebutkan tanggal + jumlah
  sasaran). Otorisasi per item dicek di server dengan policy yang sama
  seperti pengisian manual; peran yang tidak berhak ditolak (403).
- Route statis massal didaftarkan SEBELUM route {id}.

Selesai bila:
- [ ] Tes: mengisi yang kosong saja, data lama tidak berubah, klik kedua
      tidak menggandakan, peran/tanggal terlarang ditolak
- [ ] test.sh hijau, STATUS diperbarui
```

## 3. Halaman rekap per entitas (rentang bebas)

```markdown
Gunakan skill laravel-webapp. Buat halaman rekap per {{ENTITAS, mis. siswa}}
dengan rentang tanggal bebas untuk {{APP}}.

Baca references/02-referensi-aplikasi.md (poin rekap SIAS6) sebagai pola.

Tugas:
- Pencarian nama/kode hanya pada entitas yang berhak dilihat peran
  (query visibilitas yang sama dipakai untuk otorisasi detail; di luar
  itu 403, bukan 404 yang membocorkan keberadaan data).
- Rentang mulai–selesai tervalidasi (tidak terbalik, maks 1 tahun),
  ringkasan per status + persentase, rincian per tanggal + catatan.
- Tautkan dari navigasi utama dengan label yang jelas.

Selesai bila:
- [ ] Tes peran: berhak melihat, tidak berhak ditolak, rentang salah ditolak
- [ ] test.sh hijau
```

## 4. Grafik laporan (SVG server)

```markdown
Gunakan skill laravel-webapp. Tambahkan grafik {{JENIS, mis. komposisi
status + tren harian}} ke halaman Laporan {{APP}}.

Baca references/08-ui-ux.md bagian "Grafik laporan".

Tugas:
- SVG digenerate server (tanpa library JavaScript/CDN); agregasi mengikuti
  filter & hak akses halaman yang sama persis dengan tabelnya.
- Semua nilai tertulis di grafik/legenda; tabel tetap sumber angka.
- Tahap ini web saja: PDF/Excel tidak diubah.

Selesai bila:
- [ ] Tes agregasi cocok dengan tabel untuk data uji yang sama,
      peran terbatas hanya menghitung bagiannya
- [ ] Screenshot desktop + HP terverifikasi, test.sh hijau
```

## 5. Upload logo profil

```markdown
Gunakan skill laravel-webapp. Tambahkan upload logo pada profil {{ENTITAS,
mis. sekolah}} di {{APP}}.

Baca references/08-ui-ux.md bagian "Logo sekolah" dan kasus
"transparan menjadi hitam" di references/07-troubleshooting.md.

Tugas:
- Kolom logo_path (nullable) lewat migration baru; validasi image
  png/jpg/jpeg/webp/svg maks 2MB; form multipart; pratinjau + hapus logo.
- Saat unggah: potong padding transparan (margin ±2%) dan WAJIB
  imagealphablending(false) + imagesavealpha(true) sebelum imagepng/webp.
- Tampilkan logo di tempat yang disepakati (login/topbar/kop PDF) dengan
  kotak transparan bila diminta.

Selesai bila:
- [ ] Tes: upload tersimpan, piksel sudut tetap transparan, ganti/hapus
      logo bekerja, logo tampil di halaman yang disepakati
- [ ] test.sh hijau
```
