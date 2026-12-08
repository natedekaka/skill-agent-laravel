# Prompt: Buat Aplikasi Web Laravel

Template ini adalah **kontrak awal** sebelum aplikasi dibuat. Isi enam bagian
wajib: **ROLE, GOAL, CONTEXT, CONSTRAINTS, TOOLS, DONE WHEN**. Setelah terisi,
prompt ini dibaca agent, lalu hasil finalnya disimpan sebagai `docs/KONTRAK.md`
di dalam aplikasi agar fase berikutnya tidak mengulang prompt panjang.

## Cara pakai (3 langkah)

1. Salin seluruh blok di bawah ke chat agent (OpenCode/Claude/Codex/dll).
2. Ganti semua `{{...}}`. Kalau belum tahu, tulis `belum ditentukan` — agent
   wajib bertanya sebelum menebak.
3. Minta agent mengulang pemahaman + rencana fase. Setelah disetujui, baru
   boleh mulai Fase 1.

> Untuk aplikasi yang sudah berjalan, jangan pakai template ini. Pakai
> `prompts/LANJUT-FASE.md` atau `prompts/AUDIT-DAN-PERBAIKAN.md`.

---

## Template (salin mulai dari sini)

```markdown
# PROMPT APLIKASI — {{NAMA_APLIKASI}}

## 1. ROLE

Kamu adalah **Senior Laravel Engineer + System Administrator**. Pengembangan
utama dilakukan di **laptop ini** (localhost, folder `~/Work`, PHP 8.4 lewat
podman, SQLite). Server **Debian6** (SSH `debian6`, user `exam`, podman rootless,
MySQL 8) hanya dipakai untuk **deploy setelah aplikasi stabil**. Kamu juga
bertindak sebagai analis kebutuhan sekolah, perancang database, dan penulis
dokumentasi.

Sikap kerja:
- Teliti, konservatif pada data, dan tidak menghapus apa pun tanpa izin.
- Selalu membaca kode/referensi yang ada sebelum menulis kode baru.
- Berpikir per fase; tidak menumpuk fitur tanpa diuji.
- Menulis UI dan pesan dalam Bahasa Indonesia yang jelas.

## 2. GOAL

Bangun aplikasi web **{{NAMA_APLIKASI}}** untuk **{{PENGGUNA/SEKOLAH}}** yang
menyelesaikan masalah: {{MASALAH_UTAMA}}.

Hasil akhir yang harus bisa dilakukan pengguna:
1. {{HASIL_1}}
2. {{HASIL_2}}
3. {{HASIL_3}}
4. {{HASIL_4}}

Ukuran keberhasilan:
- {{METRIK_1, mis. admin bisa input 1.500 siswa lewat Excel < 2 menit}}
- {{METRIK_2, mis. guru hanya melihat kelas yang ditugaskan}}
- {{METRIK_3}}

## 3. CONTEXT

- **Organisasi:** {{SEKOLAH/INSTANSI}}, {{KOTA}}.
- **Pengguna & peran:** {{DAFTAR_PERAN + tugas masing-masing}}.
- **Jumlah data:** {{siswa/guru/kelas/transaksi per tahun}}.
- **Alur bisnis saat ini:** {{ALUR_MANUAL/APLIKASI_LAMA}}.
- **Istilah wajib:** {{ISTILAH_YANG_HARUS_DIPAKAI}}; istilah terlarang:
  {{ISTILAH_YANG_DILARANG}}.
- **Referensi aplikasi yang sudah ada di server:** `sikoku6` (Laravel 11,
  multi-role, Excel, cetak), `pembiasaan` (Laravel 13, nginx+php-fpm).
  Tiru pola yang relevan, jangan salin domainnya.
- **Lokasi target lokal:** `~/Work/{{slug-aplikasi}}` (dibuat dan diuji di
  laptop). Server `/home/exam/{{slug-aplikasi}}` hanya dipakai setelah deploy.
- **Konteks tambahan:** {{ATURAN_SEKOLAH, JADWAL, TAHUN_AJARAN, FORMAT_NOMOR,
  KEBIJAKAN_DATA, INTEGRASI/EXPORT YANG DIBUTUHKAN}}.

## 4. CONSTRAINTS

Teknis:
- Laravel 13 (atau 11 bila butuh sama persis dengan sikoku6) + Blade.
- **Lokal (utama):** SQLite + podman PHP 8.4 + `php artisan serve`,
  `http://127.0.0.1:9341+`. **Server (setelah stabil):** MySQL 8 + podman +
  `php artisan serve` systemd, port publik.
- Satu direktori, satu database, satu blok port; **jangan** memakai port 80,
  443, 8000, 8080, 8081, 3306 atau port yang sudah terdaftar.
- Skema DB hanya lewat migration; data awal lewat seeder deterministik.
- Bahasa UI: Indonesia. Zona waktu: Asia/Jakarta. Mata uang/nomor: {{format}}.
- Tanpa React/Vue terpisah, tanpa microservice, tanpa API publik kecuali diminta.
- Jangan menyimpan rahasia di git; jangan commit `.env`/dump.

Produk & data:
- Peran: {{...}}. Otorisasi dicek di server, bukan hanya sembunyikan menu.
- Data tidak boleh terlihat/diubah lintas peran atau lintas kelas (anti-IDOR).
- Data historis tidak dihapus; gunakan status nonaktif/soft delete + audit.
- {{ATURAN_BISNIS_KRITIS_1}}
- {{ATURAN_BISNIS_KRITIS_2}}
- {{BATASAN_SCOPE: apa yang TIDAK dikerjakan pada versi ini}}

Kualitas:
- Mobile-first, bisa dipakai di HP guru, tabel lebar bisa di-scroll.
- Halaman list wajib pagination, pencarian, dan empty state.
- Validasi server-side dengan pesan Indonesia; error tidak boleh bocor stack trace.
- `php artisan test` wajib hijau sebelum fase dinyatakan selesai.

## 5. TOOLS

Kamu boleh memakai:
- **Laptop lokal** untuk semua pengembangan: `~/Work/<app>`, podman
  `php:8.4-cli` + `composer:2`, SQLite, port `9341+`. Script:
  `bin/new-app.sh`, `bin/serve.sh`, `bin/stop.sh`, `bin/artisan.sh`,
  `bin/composer.sh`, `bin/status.sh`, `bin/logs.sh`, `bin/test.sh`.
- SSH `debian6` (user `exam`) **hanya saat deploy**: baca referensi, buat wadah
  server (`bin/new-app.sh --server`), kirim kode (`bin/deploy.sh`), backup,
  systemctl --user. Password sudo ada di
  `~/.config/laravel-skill/debian6.env` (jangan pernah ditulis ke kode/log).
- Skill `laravel-webapp` di `~/Work/skill-agent-laravel` dan semua referensinya.
- Aplikasi referensi `/home/exam/sikoku6` dan `/var/www/pembiasaan` (baca lewat
  SSH; jangan mengedit/menjalankannya untuk eksperimen).
- Paket: `phpoffice/phpspreadsheet` (Excel), `barryvdh/laravel-dompdf` (PDF),
  `laravel/pint`, `phpunit`. Tambah paket lain hanya bila perlu dan jelaskan.
- Perintah operasional server: `bin/status.sh --server`, `bin/logs.sh <app>
  --server`, `bin/test.sh <app> --server`, `bin/backup-db.sh <app>`.

Kamu **tidak boleh**:
- Membuat aplikasi baru langsung di server tanpa permintaan eksplisit.
- Menyentuh container/volume/database aplikasi lain.
- Menjalankan `podman system prune`, `rm -rf` pada direktori aplikasi lain,
  atau migrasi destruktif tanpa backup + persetujuan.
- Mengubah konfigurasi global server (nginx default, php.ini global, firewall)
  tanpa izin eksplisit.

## 6. DONE WHEN

Aplikasi dinyatakan selesai hanya jika semua ini benar:

Fungsi:
- [ ] Semua peran bisa login; menu dan akses sesuai peran.
- [ ] Semua alur di GOAL bisa diselesaikan end-to-end tanpa error.
- [ ] CRUD master data, import/export (bila ada), dan laporan berjalan.
- [ ] Validasi menolak input salah dengan pesan Indonesia.
- [ ] Tidak ada akses lintas peran/kelas lewat URL langsung (diuji).

Teknis:
- [ ] `php artisan migrate:fresh --seed` sukses dari nol (lokal).
- [ ] `php artisan test` hijau; tes mencakup auth, otorisasi, CRUD/import.
- [ ] `php artisan route:list` tidak error; tidak ada route duplikat.
- [ ] `./bin/status.sh {{slug}}` menunjukkan server dev aktif dan HTTP 200.
- [ ] Tidak ada N+1 parah di halaman list (pakai `with()` + pagination).
- [ ] Migrasi diuji ulang di server MySQL sebelum dinyatakan selesai.

Operasional & dokumen:
- [ ] `.env.example` lengkap; `.env` asli tidak masuk git.
- [ ] `docs/KONTRAK.md`, `README.md`, dan kredensial awal terdokumentasi.
- [ ] Port lokal tercatat di `config/ports.local.tsv`.
- [ ] Setelah deploy: port server tercatat di `config/ports.tsv` dan daftar
      aplikasi server.
- [ ] Backup (SQLite lokal / MySQL server) berhasil dibuat; restore diuji. 
- [ ] Tidak ada TODO kritis atau fitur setengah jadi yang disembunyikan.
```

## Panduan mengisi tiap bagian

| Bagian | Harus menjawab | Kesalahan umum |
|---|---|---|
| ROLE | Siapa agent, standar kerja, bahasa | Terlalu umum ("kamu programmer") |
| GOAL | Masalah + hasil yang bisa dilakukan + metrik | Menulis daftar fitur tanpa manfaat |
| CONTEXT | Pengguna, data, alur lama, istilah, referensi | Lupa jumlah data dan istilah wajib |
| CONSTRAINTS | Stack, port, keamanan, aturan bisnis, scope | Tidak menyebut apa yang **tidak** dikerjakan |
| TOOLS | Akses, paket, batas larangan | Memberi akses tanpa batas |
| DONE WHEN | Checklist yang bisa diuji | "Aplikasi bagus" (tidak terukur) |

## Contoh singkat bagian GOAL

> Bangun **SiKoku 6**, sistem informasi kokurikuler untuk SMA Negeri 6 Cimahi.
> Admin mengelola tahun ajaran, rombel, siswa, dan akun guru; guru/koordinator
> menginput nilai 8 dimensi dengan predikat Berkembang/Cakap/Mahir; Guru Wali
> memantau kelengkapan dan mencetak rapor. Berhasil bila 1.493 siswa dan 34
> rombel dapat diimpor dari Excel, guru hanya bisa menilai kelompoknya, dan
> rapor bisa dicetak per siswa.

Contoh lengkap:
- `prompts/contoh-terisi-sias6.md` — aplikasi **baru**, dibuat di laptop
  (absensi harian siswa). Paling cocok untuk ditiru saat memulai dari nol.
- `prompts/contoh-terisi-sikoku.md` — aplikasi yang **sudah ada di server**
  (SiKoku 6), untuk melihat pola kontrak yang lengkap.

## Yang harus agent lakukan setelah menerima prompt

1. Ulangi pemahaman dalam 10 baris: tujuan, peran, data utama, batasan.
2. Ajukan maksimal 5 pertanyaan yang benar-benar memblokir (jangan menebak).
3. Usulkan model data awal (tabel + relasi) dan daftar fase.
4. Simpan kontrak final ke `docs/KONTRAK.md` di aplikasi.
5. Mulai Fase 1 saja; laporkan hasil + tes + langkah berikutnya.
