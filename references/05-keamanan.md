# 05 — Keamanan

Aplikasi sekolah menyimpan data pribadi siswa dan nilai. Perlakukan sebagai data
sensitif. Checklist ini wajib dicek sebelum aplikasi dipakai.

## Autentikasi

- [ ] Password di-hash (`bcrypt`/`argon`), tidak pernah plain text atau MD5.
- [ ] Login memakai username/email + password; pesan gagal tidak membocorkan
      mana yang salah ("Username atau password salah").
- [ ] Akun nonaktif (`is_active=false`) tidak bisa login.
- [ ] `must_change_password` dipaksa untuk akun baru/reset.
- [ ] Sesi diregenerasi setelah login (`$request->session()->regenerate()`).
- [ ] Logout menginvalidasi sesi + regenerate CSRF token.
- [ ] Rate limit login (mis. `RateLimiter` 5 percobaan/menit per IP+username).
- [ ] Password awal acak, ditampilkan sekali, tidak dikirim ke log.

## Otorisasi

- [ ] Setiap route non-publik punya middleware `auth`.
- [ ] Grup route per peran memakai middleware role (`role:admin,...`).
- [ ] Setiap akses by-ID dicek kepemilikan/scope di server (Policy/Gate/query
      scope). Menyembunyikan menu **bukan** otorisasi.
- [ ] Uji IDOR: login sebagai peran A, ganti ID di URL ke data peran B →
      harus 403/404, bukan tampil.
- [ ] Aksi destruktif (hapus, reset password, buka lock) khusus admin dan
      tercatat audit.
- [ ] Peran rangkap: scope mengikuti peran aktif, bukan gabungan semua peran.

Contoh uji IDOR di Feature test:

```php
public function test_guru_wali_tidak_bisa_melihat_rombel_lain(): void
{
    $lain = Rombel::factory()->create();
    $user = User::factory()->create(['active_role_slug' => 'guru-wali', 'rombel_id' => $lain->id]);

    $this->actingAs($user)
        ->get(route('guru-wali.kelengkapan.rombel', $otherRombel))
        ->assertForbidden();
}
```

## Input & output

- [ ] Validasi semua input di server (FormRequest), termasuk tipe, panjang,
      rentang, `exists`, `unique`.
- [ ] Mass assignment dibatasi `$fillable`.
- [ ] Query memakai Eloquent/query builder parameterized; tidak ada string SQL
      yang disisipi input mentah.
- [ ] Blade meng-escape default (`{{ }}`); `{!! !!}` hanya untuk HTML tepercaya.
- [ ] Upload: validasi MIME/ekstensi/ukuran, simpan di `storage/app/private`,
      nama acak, sajikan lewat controller ber-otorisasi.
- [ ] Import Excel: batasi ukuran, validasi isi per baris, jangan percaya nama
      sheet/kolom.
- [ ] Tidak menampilkan stack trace/`APP_DEBUG=true` di produksi.

## Sesi & CSRF

- [ ] Semua form POST/PUT/DELETE memakai `@csrf`.
- [ ] `SESSION_DRIVER=database` atau redis (bukan file) untuk produksi.
- [ ] `SESSION_SECURE_COOKIE=true` bila diakses via HTTPS/Funnel.
- [ ] `SESSION_ENCRYPT` dipertimbangkan untuk data sensitif.
- [ ] Timeout sesi wajar (`SESSION_LIFETIME`).

## Rahasia & konfigurasi

- [ ] `.env` tidak masuk git/rsync publik; permission `600`.
- [ ] `APP_KEY` unik per aplikasi; jangan menyalin dari aplikasi lain.
- [ ] Password DB berbeda per aplikasi; bukan `secret`/`password`.
- [ ] Kredensial server (sudo) hanya di `~/.config/laravel-skill/debian6.env`.
- [ ] Log tidak memuat password/token/header sensitif.
- [ ] Backup tidak disimpan di `public/` dan tidak dibagikan lewat URL.

## Infrastruktur

- [ ] DB hanya listen `127.0.0.1` (atau internal network container).
- [ ] phpMyAdmin tidak diekspos ke internet tanpa autentikasi tambahan; untuk
      akses publik gunakan Funnel + password kuat, atau matikan.
- [ ] `APP_URL` benar; redirect/login tidak campur http/https di balik Funnel.
- [ ] `TRUSTED_PROXIES` hanya proxy yang benar (`127.0.0.1`).
- [ ] Service berjalan sebagai `exam`, bukan root.
- [ ] Port lain tidak terbuka tanpa sengaja.
- [ ] Update dependensi berkala; pantau `composer audit`.

## Audit log minimal

Catat: login/logout, gagal login (opsional), perubahan akun/peran, CRUD data
inti, import/export, reset password, buka/tutup jadwal, lepas lock, perubahan
nilai. Simpan: `user_id`, `event`, `before`, `after`, `ip_address`,
`user_agent`, `created_at`.

Jangan mencatat password, token, atau isi file sensitif di `before/after`.

## Latihan cepat sebelum rilis

1. Login sebagai setiap peran; cek menu dan akses.
2. Coba akses ID milik peran lain lewat URL (IDOR).
3. Coba submit form tanpa CSRF/token (harus 419).
4. Coba upload file `.php` menyamar `.jpg` (harus ditolak).
5. Cek `/storage/...` file privat tidak bisa diakses langsung.
6. Cek `APP_DEBUG=false` menampilkan halaman error ramah.
7. Cek `composer audit` dan `php artisan about` tidak ada konfigurasi aneh.
