# 08 — UI/UX

Aplikasi sekolah dipakai guru di HP, di ruang kelas, dengan sinyal seadanya.
Prioritaskan kejelasan, kecepatan, dan teks Indonesia yang manusiawi.

## Prinsip

1. **Mobile-first.** Mulai dari lebar 360px; tabel lebar di-scroll horizontal,
   form satu kolom, tombol utama mudah dijangkau.
2. **Sedikit klik.** Halaman input nilai/presensi harus bisa diselesaikan tanpa
   berpindah-pindah halaman.
3. **Jelas.** Label eksplisit, bukan ikon misterius. Konfirmasi untuk aksi
   destruktif.
4. **Konsisten.** Satu pola tombol, satu pola pesan, satu pola tabel.
5. **Tahan salah.** Validasi di depan, pesan error di dekat field, data tidak
   hilang saat gagal submit (`old()`).
6. **Cepat.** Halaman < 1 detik untuk data normal; pagination, bukan render
   semua.

## Design token (mengacu sikoku6)

```css
:root {
  --ink:#172033; --muted:#64748b; --line:#dbe3ef;
  --brand:#2457c5; --brand-dark:#173d94; --bg:#f5f7fb;
  --ok:#16794b; --bad:#b42318; --warn:#8a5a00;
}
body { font-family: ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif; }
```

Gunakan CSS sederhana/inline di layout bila tidak butuh build Tailwind. Ini
pola sikoku6: cepat deploy, tanpa `npm build` di server. Tailwind boleh dipakai
bila tim nyaman dengan build (pola pembiasaan).

## Komponen minimum

- **Topbar**: nama aplikasi, nama sekolah, peran aktif, tombol logout.
- **Nav**: link per peran, penanda halaman aktif.
- **Card**: judul, deskripsi singkat, aksi.
- **Toolbar**: pencarian, filter, tombol tambah/import/export.
- **Tabel**: header jelas, zebra opsional, aksi per baris, scroll horizontal.
- **Form**: field + label + bantuan + error; tombol simpan/batal di akhir.
- **Alert**: sukses/error/warning/info, konsisten, bisa ditutup.
- **Pagination**: "Menampilkan 1–25 dari 143 hasil", Sebelumnya/Berikutnya.
- **Empty state**: "Belum ada data. Tambah data pertama." + tombol aksi.
- **Konfirmasi**: untuk hapus/reset, jelaskan akibatnya.

## Halaman list

- Judul + jumlah data.
- Pencarian (nama/NISN) dan filter (rombel/status) yang dipertahankan di URL.
- Pagination 25–50 baris.
- Aksi: lihat, edit, hapus (dengan konfirmasi), ekspor.
- Tampilkan status nonaktif dengan badge, jangan hilangkan dari histori.

## Halaman form

- Kelompokkan field logis (identitas, akademik, akun).
- Tandai wajib (`*`) dan jelaskan format (mis. NISN 10 digit).
- Gunakan dropdown untuk data referensi, bukan input teks bebas.
- Simpan draf bila form panjang (opsional, tapi sangat membantu input nilai).
- Setelah simpan: redirect + flash sukses, bukan halaman kosong.

## Halaman input nilai (pola sikoku6)

- Satu baris per siswa, kolom per subdimensi, dropdown 1/2/3.
- Simpan sekaligus (satu tombol), bukan per sel.
- Tampilkan progres "terisi 12/20".
- Lock/penanda bila sedang diinput orang lain; heartbeat untuk mencegah tabrakan.
-Keyboard: Tab antar sel, Enter simpan.

## Cetak

- Halaman pratinjau terpisah dari halaman input.
- `@media print`: sembunyikan nav/tombol, hitam-putih aman, margin A4.
- Satu siswa per halaman untuk rapor; header sekolah di setiap halaman.
- Uji dengan data terpanjang (nama panjang, catatan panjang).

## Aksesibilitas dasar

- Kontras teks cukup (jangan abu-abu terang di putih).
- `label for` pada setiap input.
- Fokus terlihat (`:focus`), jangan hilangkan outline tanpa pengganti.
- Tombol punya teks, bukan hanya ikon.
- Tabel punya `<th>`; error tidak hanya warna (ada teks).
- Bahasa halaman `lang="id"`.

## Teks & nada

- Gunakan istilah yang dipakai sekolah, konsisten dengan kontrak.
- Hindari istilah teknis di UI ("record", "payload", "invalid").
- Contoh pesan:
  - Sukses: "Data siswa berhasil disimpan."
  - Gagal: "NISN sudah terdaftar. Periksa kembali."
  - Kosong: "Belum ada nilai. Mulai input untuk kelompok ini."
  - Konfirmasi: "Hapus akun guru ini? Nilai yang pernah diinput tetap tersimpan."

## Checklist UI sebelum selesai

- [ ] Bisa dipakai di layar 360px tanpa zoom aneh.
- [ ] Semua form punya label, validasi, `old()`, dan pesan error.
- [ ] Semua list punya pencarian + pagination + empty state.
- [ ] Aksi destruktif dikonfirmasi dan dijelaskan.
- [ ] Tidak ada teks Inggris campur di UI (kecuali istilah teknis disepakati).
- [ ] Halaman cetak rapi di A4.
- [ ] Warna status konsisten (hijau sukses, merah gagal, kuning peringatan).
- [ ] Tidak ada tombol yang tidak berfungsi.
