# Snippet Blade — partial siap salin

Folder ini berisi potongan Blade generik yang terbukti di SIAS6, untuk
disesuaikan ke aplikasi baru. Ini bukan layout utuh; salin file ke
`resources/views/partials/` di aplikasi Anda lalu sesuaikan route, nama
peran, dan variabelnya.

| File | Isi | Prasyarat |
|---|---|---|
| `icon.blade.php` | Ikon SVG stroke per nama (`grid`, `calendar`, `users`, `check`, `plus`, `search`, `logout`, `sun`, `menu`, dst.) | CSS `.icon`; pakai via `@include('partials.icon', ['name' => 'check'])` |
| `theme-menu.blade.php` | Details pemilih tema (Ikuti sistem + tema terang/gelap/dst.) | `icon` (sun), token CSS tema, dan script tema di layout (daftar tema ada di 2 script — lihat `references/08-ui-ux.md`) |
| `brand.blade.php` | Logo aplikasi: logo sekolah bila ada, selain itu logo-mark ikon check | Model profil sekolah dengan `logo_path` + `logoUrl()` (bila tidak ada, hapus blok logo) |
| `sidebar.blade.php` | Kerangka sidebar + kartu pengguna + nav berkelompok + kaki (tema/keluar) | `brand`, `theme-menu`, `icon`; CSS/JS sidebar pada `references/08-ui-ux.md`; method `dashboardRoute()` & `roleLabel()` pada model User |

Catatan:

- Semua snippet memakai Bahasa Indonesia untuk label UI.
- Jangan menyalin file ini mentah-mentah ke aplikasi yang route/perannya
  berbeda — sesuaikan dulu, lalu bungkus dengan tes fitur (tampilan menu
  per peran, halaman login memuat pemilih tema).
- Logo pada brand memakai latar transparan (`brand-mark-logo`); bila logo
  Anda justru berbentuk kotak putih, sesuaikan di CSS aplikasi Anda.
