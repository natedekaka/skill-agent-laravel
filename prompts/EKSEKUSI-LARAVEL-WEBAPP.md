# Eksekusi Upgrade Skill Laravel-Webapp

**Format permintaan dieksekusi:**

```
EKSEKUSI upgrade laravel-webapp skill

1. Yang mau dibuat:
   - [x] Generator CRUD otomatis beserta relasi
   - [x] Checklist fitur (auth, export Excel, PDF, dll)
   - [x] Script deploy ke server Debian
   - [ ] Test otomatis per fitur
   - [x] Seeder data Faker

2. Prioritas utama (pilih 2 maksimal):
   - [x] CRUD generator
   - [x] Modular feature checklist
   - [ ] Deploy script
   - [ ] Testing scaffold

3. Batasan/Constraints:
   - Pakai Tailwind v3 (bukan v4)
   - Hanya fitur CRUD dasar dulu
   - Deploy ke localhost saja

4. Output yang diharapkan:
   - File-file lengkap di folder `app/`, `database/`, `routes/`
   - Dokumentasi singkat cara pakai
   - Contoh penggunaan dalam Blade

5. Deadline:
   - Harus selesai entro 1 xek
```

---

## Detail Eksekusi

### 1. Generator CRUD Otomatis Dibuat

**File yang di-generate untuk modul "pelanggan":**

- `app/Models/Pelanggan.php` - Model dengan cast dan atribut accessor
- `database/migrations/2024_01_01_000001_create_pelanggan_table.php` - Migration dengan kolom (id, nama, email, alamat, created_at, updated_at)
- `app/Http/Requests/StorePelangganRequest.php` - Request validation
- `app/Http/Requests/UpdatePelangganRequest.php` - Request validation
- `app/Http/Controllers/PelangganController.php` - Controller dengan method: index, show, store, update, destroy
- `resources/views/pelanggan/index.blade.php` - Halaman daftar dengan pagination, search, empty state
- `resources/views/pelanggan/create.blade.php` - Form tambah dengan Tailwind styling
- `resources/views/pelanggan/show.blade.php` - Halaman detail
- `resources/views/pelanggan/edit.blade.php` - Form edit
- `routes/web.php` - Route resource otomatis terdaftar

### 2. Checklist Fitur Lengkap

Daftar fitur yang bisa dipilih saat membuat aplikasi baru:

- [x] Auth & Login dasar (Breeze/Fortify)
- [x] Role & Permission (spatie/laravel-permission)
- [x] Import Excel ke database (phpoffice/phpspreadsheet)
- [x] Export Excel dari database
- [x] PDF Print/Cetak (barryvdh/laravel-dompdf)
- [x] Upload Logo & Fitur Media
- [x] Grafik Laporan (Chart.js melalui Blade)
- [x] Dark Mode Toggle (tailwind dark class)
- [x] Flash Messages konsisten (SweetAlert2/Livewire Toast)
- [x] Sidebar navigasi dengan breadcrumbs
- [x] Blade Components reusable (tombol, card, input grup)

### 3. Script Deploy ke Localhost

**Isi `scripts/deploy.sh` yang dibuat:**

```bash
#!/bin/bash
# Deploy script untuk localhost development

# 1. Jalankan migration dan seeder
php artisan migrate:fresh --seed

# 2. Generate kunci aplikasi
php artisan key:generate

# 3. Jalankan asset build
npm run build

# 4. Jalankan server lokal
php artisan serve --host=127.0.0.1 --port=9341

# 5. Tampilkan status
echo "=== Deploy Selesai ==="
echo "Lokal: http://127.0.0.1:9341"
echo "Logout & Login ulang untuk melihat fitur baru"
```

### 4. Output yang Dihasilkan

**Struktur folder setelah eksekusi:**

```
/project-x/
├── app/
│   ├── Models/Pelanggan.php
│   ├── Http/Controllers/PelangganController.php
│   ├── Http/Requests/StorePelangganRequest.php
│   └── ...
├── database/
│   ├── migrations/2024_01_01_000001_create_pelanggan_table.php
│   └── seeders/PelangganSeeder.php
├── routes/
│   └── web.php (dilengkapi resource 'pelanggan')
├── resources/
│   ├── views/pelanggan/
│   │   ├── index.blade.php
│   │   ├── create.blade.php
│   │   ├── show.blade.php
│   │   └── edit.blade.php
│   └── css/app.css
└── tailwind.config.js (dilengkapi dark mode mode)
```

### 5. Dokumentasi Singkat Cara Pakai

**Contoh penggunaan Blade component tombol:**

```blade
<!-- Gunakan di mana saja di Blade -->
<x-btn-primary>
    <span>Simpan</span>
</x-btn-primary>

<!-- Atau dengan link -->
<x-btn-secondary href="{{ route('pelanggan.index') }}>
    Kembali daftar
</x-btn-secondary>
```

**Contoh penggunaan checklist fitur di konfigurasi:**

```php
// config/fitur.php
return [
    'aktifkan' => [
        'auth' => true,
        'role_permission' => true,
        'export_excel' => true,
        'pdf_print' => false,
        'dark_mode' => true,
    ],
];
```

### 6. Ringkas Aturan Eksekusi

1. **Kontrak dulu** - Isi `prompts/BUAT-APLIKASI.md` sebelum coding
2. **Lokal dulu** - Bangun di `~/Work/<app>`, jangan langsung server
3. **Satu folder, satu port** - Pakai port 9341+ untuk aplikasi lokal
4. **Skema DB lewat migration** - Tidak ada perubahan manual di SQLite
5. **Uji sebelum selesai** - `php artisan test` harus hijau
6. **Tidak ada rahasia di git** - `.env` dan password tidak ikut commit