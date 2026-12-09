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

- **Sidebar (desktop) / drawer + topbar mobile**: brand & logo, kartu pengguna (klik = Profil Saya), navigasi berkelompok sesuai peran, tema + keluar di kaki sidebar. HP memakai drawer dari kiri (bukan sidebar menyempit).
- **Nav**: link per peran, penanda halaman aktif.
- **Card**: judul, deskripsi singkat, aksi.
- **Toolbar**: pencarian, filter, tombol tambah/import/export.
- **Tabel**: header jelas, zebra opsional, aksi per baris, scroll horizontal.
- **Form**: field + label + bantuan + error; tombol simpan/batal di akhir.
- **Alert**: sukses/error/warning/info, konsisten, bisa ditutup.
- **Pagination**: "Menampilkan 1–25 dari 143 hasil", Sebelumnya/Berikutnya.
- **Empty state**: "Belum ada data. Tambah data pertama." + tombol aksi.
- **Konfirmasi**: untuk hapus/reset, jelaskan akibatnya.

## Tema warna (token + pilihan pengguna)

Pola terbukti (SIAS6): semua warna lewat CSS variable; tema aktif adalah
atribut `data-theme` di `<html>`, dipilih lewat `localStorage` per aplikasi
(contoh kunci `sias6-theme`), default **ikuti sistem**
(`prefers-color-scheme`). Tema terang/gelap saja cukup untuk MVP; tema
tambahan (mis. Hijau/Ungu/Sepia) cukup menambah satu blok token
`[data-theme="…"]` + satu tombol pemilih.

Jebakan yang wajib tahu:

- Daftar tema ada di **dua script** di layout (bootstrap anti-FOUC di `<head>`
  dan script pemilih di bawah) — keduanya harus diperbarui bersamaan,
  termasuk map warna `meta theme-color`.
- Setiap tema terang harus mendefinisikan ulang token yang dipakai teks di
  atasnya (surface, alt, badge, tag, toggle-hover); token status
  (hadir/terlambat/…) boleh diwarisi dari `:root` bila memang sama.
- Verifikasi kontras: hitung rasio WCAG pasangan teks/latar utama
  (teks, muted, teks tombol di atas primary, badge) dan pastikan ≥ 4,5:1
  di **semua** tema sebelum selesai. Simpan hasil hitungan di laporan.
- Snippet pemilih tema siap salin: `templates/blade/theme-menu.blade.php`.

## Sidebar desktop + drawer HP

- Breakpoint acuan SIAS6: ≥1024px sidebar tetap 260px; di bawahnya drawer.
- Kelompokkan menu per peran, bukan satu daftar panjang:
  *Utama* (semua peran berhak), *Master Data* dan *Sistem* (khusus admin).
  Menu yang tidak berhak disembunyikan di UI **dan** ditolak policy di server.
- Penanda aktif harus benar-benar terlihat: gabungkan class aktif ke atribut
  `class` yang sama (`class="… {{ $active ? 'active' : '' }}"`). Jangan
  menaruh `@class` Blade sebagai atribut class kedua — browser mengabaikan
  atribut `class` kedua, penanda aktif tidak akan pernah muncul.
- Drawer HP: tombol Menu (`aria-controls` + `aria-expanded`), backdrop,
  tutup dengan Esc/backdrop/pindah ukuran, kunci scroll body saat terbuka,
  dan `visibility:hidden` saat tertutup agar link tidak bisa ditab.
- Kartu pengguna di kepala sidebar (avatar inisial + nama + peran) adalah
  tautan Profil Saya — menggantikan badge/nama di topbar lama.

## Ikon SVG partial

- Satu partial ikon (`templates/blade/icon.blade.php`) berisi `<svg>`
  stroke currentColor per nama, dipakai: `@include('partials.icon', ['name' => 'check'])`.
- Ikon bersifat dekoratif bila ada label teks di sampingnya:
  `aria-hidden="true" focusable="false"`, dan tombol **selalu** punya teks —
  jangan ikon saja tanpa label.
- Ikon yang sama untuk menu (dashboard, kalender, pengguna, dll) dan tombol
  utama (Tambah, Simpan, Cari, Keluar).

## Logo sekolah & halaman login

- Logo adalah file upload pada profil sekolah (singleton, `references/02`
  poin 6), disimpan di disk `public` (`school-logos/…`), ditampilkan lewat
  `asset('storage/'.$path)` — pastikan `php artisan storage:link` benar di
  server (lihat `07`).
- Pada login: panel identitas dua kolom di desktop (gradasi primary + logo +
  nama sekolah), satu kolom di HP. Kotak logo login dibuat **presisi**:
  ukuran kotak dan gambar ditetapkan eksplisit (mis. 96×96 dan 96×96,
  `object-fit: contain`), tanpa padding selisih.
- Bila logo ingin transparan (menyatu latar), background kotak logo harus
  `transparent`, bukan putih — di login maupun topbar.
- Saat unggah, potong padding transparan berlebih (scan alpha, sisakan
  margin ±2%) supaya lambang mengisi kanvas; untuk PNG/WebP **wajib**
  `imagealphablending(false)` + `imagesavealpha(true)` sebelum
  `imagepng()`/`imagewebp()` — tanpa itu transparan berubah hitam pekat.
  Sertakan tes: piksel sudut file hasil potong tetap transparan (alpha ≥100).
- Validasi upload: image, mimes png/jpg/jpeg/webp/svg, maks 2MB; form wajib
  `enctype="multipart/form-data"`; sediakan pratinjau logo saat ini dan
  checkbox hapus logo.

## Grafik laporan (SVG dari server)

- Pola hemat tanpa library JavaScript: server menghitung agregat, Blade
  menggambar SVG (atau div untuk stacked bar). Tetap jalan offline dan tidak
  menambah dependensi.
- Jenis yang terbukti untuk rekap sekolah:
  1. **Batang bertumpuk 100%** untuk komposisi status (semua status, warna
     token status) + legenda jumlah & persen.
  2. **Batang per tanggal tercatat** untuk tren harian: tinggi = %
     kehadiran hari itu, label % dan tanggal, `<title>` berisi
     `hadir/total` untuk tooltip bacaan layar.
- Pie/donut tidak disarankan untuk status dengan irisan sangat kecil
  (mis. Alpa 1%) — sulit dibaca mata dan di HP.
- Aturan main: grafik **mengikuti filter & hak akses halaman yang sama**
  (agregat hanya dari rombel terpilih yang berhak dilihat), nilai selalu
  tertulis (jangan warna saja), keadaan kosong menampilkan pesan eksplisit,
  dan tabel di bawahnya tetap sumber angka resmi.
- PDF/Excel tidak ikut berubah di tahap ini; grafik adalah tampilan web.
  Bila grafik harus masuk PDF, itu pekerjaan terpisah (SVG Dompdf terbatas).

## Aksi massal sekali klik (“tombol sakti”)

Untuk input berulang (mis. menandai hadir satu kelas/semua rombel):

- Tombol utama satu klik yang **langsung tersimpan di server**, hanya
  mengisi baris yang **belum terdata**; yang sudah berstatus pengecualian
  tidak pernah ditimpa. Klik ulang bersifat idempoten dan dilaporkan jujur
  (“sudah terabsen semua”).
- Label tombol memuat jumlah sasaran (siswa & rombel) dan aksi massal
  multi-rombel wajib **dialog konfirmasi** berisi tanggal + jumlah sebelum
  submit; server tetap menghitung ulang (jangan percaya angka dari klien).
- Berada dalam satu transaksi; hasilnya dilaporkan ringkas (berapa dibuat,
  berapa dilewati). Otorisasi dicek **per rombel** di server dengan policy
  yang sama seperti pengisian manual — endpoint global harus menolak peran
  yang tidak berhak (403) dan menyaring rombel per `Gate::record`.
- Route statis massal (mis. `/absensi/semua-hadir`) **didaftarkan sebelum**
  route berparameter (`/absensi/{rombel}`), kalau tidak kata statis itu
  tertangkap sebagai id model. Sertakan tes route ini.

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
- [ ] Tema: semua pasangan teks/latar ≥ 4,5:1 di tiap tema (hitung, jangan kira-kira).
- [ ] Sidebar/drawer: menu sesuai peran, penanda aktif terlihat, drawer bisa ditutup Esc/backdrop.
- [ ] Grafik (bila ada): nilai tertulis di grafik & legenda, tabel tetap sumber angka.
