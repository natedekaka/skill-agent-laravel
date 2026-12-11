# Skill Agent Laravel (`laravel-webapp`)

Aplikasi Laravel (PHP 8.4 + podman + SQLite lokal, MySQL 8 di server Debian).
Buat aplikasi dulu di laptop, baru deploy ke server setelah stabil.

**Alur kerja:** kontrak dulu → bangun & uji di laptop → deploy ke server → operasikan

- **Laptop (default):** Podman + PHP 8.4 container + SQLite, `http://127.0.0.1:9341+`
- **Server (opsional):** Debian, MySQL 8 podman, phpMyAdmin, systemd user
- **Fase:** Setiap fase diakhiri `php artisan test` hijau, `docs/STATUS.md`
  diperbarui, registry port update, dan kode di-commit

Repo ini universal: dipasang di laptop/PC apa pun. Konfigurasi mesin & server
disimpan di file lokal yang **tidak masuk git** (`config/server.env`, registry
port, file rahasia).

---

## Pemasangan Cepat (Quick Start)

```bash
# 1. Clone/repo ini ke mana saja (konvensi: ~/Work/skill-agent-laravel)
git clone https://github.com/natedekaka/skill-agent-laravel.git ~/Work/skill-agent-laravel
cd ~/Work/skill-agent-laravel

# 2. Jalankan installer (buat symlink, cek koneksi, siapkan config)
./install.sh

# 3. Buat aplikasi baru (akan otomatis jalankan server dev)
./bin/new-app.sh --name nama-aplikasi

# 4. Akses di browser
open http://127.0.0.1:9343  # atau port yang ditampilkan

# 5. Jalankan tes
./bin/test.sh nama-aplikasi
```

Lebih lengkap: lihat **Alur kerja standar** di bawah.

---

## Prasyarat

| Kebutuhan | Keterangan |
|---|---|
| Linux, macOS, atau Windows **WSL2** | Script memakai bash; di Windows jalankan di dalam WSL2 |
| `git` | untuk clone repo ini dan aplikasi yang dibuat |
| Bash | sudah ada di Linux/macOS/WSL2 |
| **Podman** *(disarankan)* | menjalankan PHP 8.4 + Composer tanpa memasang native: `podman --version` |
| atau PHP ≥ 8.3 + Composer 2 native | ekstensi: `pdo_sqlite` (atau `pdo_mysql`), `mbstring`, `openssl`, `zip`, `gd`, `dom`, `xml`, `fileinfo`, `curl`, `tokenizer` |
| `ssh` + `rsync` | hanya bila akan deploy ke server |
| Node.js | hanya bila aplikasi butuh build aset (opsional) |

Tanpa Podman dan tanpa PHP native, perintah lokal akan berhenti dengan pesan jelas —
pasang salah satu dulu.

---

## Instalasi

```bash
# 1. Clone (folder boleh di mana saja; ~/Work hanya konvensi default)
git clone https://github.com/natedekaka/skill-agent-laravel.git ~/Work/skill-agent-laravel
cd ~/Work/skill-agent-laravel

# 2. Pasang
./install.sh
```

`./install.sh` melakukan:

1. Memberi izin eksekusi pada semua script di `bin/`.
2. Membuat registry port kosong dari contoh bila belum ada:
   `config/ports.local.tsv`, `config/ports.tsv`.
3. Membuat `config/server.env` dari `config/server.env.example` bila belum
   ada (file lokal, tidak ter-commit — sesuaikan bila memakai server).
4. Menyiapkan file rahasia opsional `~/.config/laravel-skill/server.env`
   (chmod 600; berisi password sudo server, hanya perlu bila deploy).
5. Membuat symlink skill `laravel-webapp` ke
   `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/` (yang ada).
6. Menguji Podman/PHP dan SSH server bila terhubung (gagal SSH hanya
   peringatan — kerja lokal tetap bisa).

Setelah itu **mulai sesi agent baru** agar skill muncul di daftar skill.
Untuk harness agent lain, arahkan/symlink folder ini ke direktori skills
agent tersebut, atau cukup sebutkan path `SKILL.md` di prompt pertama Anda.

> Aplikasi hasil `new-app.sh` dibuat di `~/Work/<app>` secara default.
> Lokasi lain: set env `LOCAL_APPS_DIR=/path/lain` sebelum menjalankan script.

### Memperbarui skill

```bash
cd ~/Work/skill-agent-laravel
git pull
./install.sh
```

### Mencopot skill

```bash
./bin/stop.sh --all                                   # hentikan server dev (bila ada)
rm -f ~/.agents/skills/laravel-webapp ~/.claude/skills/laravel-webapp ~/.codex/skills/laravel-webapp
rm -rf ~/Work/skill-agent-laravel                     # folder skill saja
```

Aplikasi Anda di `~/Work/<app>` tidak ikut terhapus.

---

## Konfigurasi server (opsional, hanya untuk deploy)

Tanpa server pun seluruh alur lokal bisa dipakai. Bila ingin deploy:

```bash
cp config/server.env.example config/server.env   # sudah dibuat install.sh bila belum ada
$EDITOR config/server.env                        # sesuaikan nilainya
```

| Variabel | Arti | Contoh |
|---|---|---|
| `SSH_HOST` | alias SSH di `~/.ssh/config` atau `user@host` | `serverku` |
| `SERVER_NAME` | host untuk URL/APP_URL yang bisa dibuka browser | `serverku` / domain / IP |
| `SERVER_IP` | IP server (info saja, boleh kosong) | `192.168.1.10` |
| `APPS_DIR` | folder induk aplikasi di server (home user server) | `/home/exam` |
| `WEB_BASE_PORT` | awal blok port web/pma/db (3 port berurutan) | `9341` |

### Contoh cuplikan `~/.ssh/config`:

```sshconfig
Host serverku
  HostName 192.168.1.10        # IP LAN / Tailscale / VPS / domain Anda
  User exam
  IdentityFile ~/.ssh/id_ed25519
```

Syarat server untuk profil `lite` (deploy otomatis): Linux Debian/Ubuntu,
PHP 8.4 CLI + Composer, Podman rootless, `systemd --user` dengan linger aktif,
`git` dan `rsync`. Password sudo server disimpan di
`~/.config/laravel-skill/server.env` (`SUDO_PASSWORD=...`, chmod 600) —
**jangan pernah commit file ini** (sudah masuk `.gitignore`).

Isi `references/01-server-debian6.md` adalah contoh inventaris satu server
nyata (placeholder) — jadi templat untuk server Anda sendiri.

---

## Membuat aplikasi pertama

Lewat chat agent (setelah sesi baru dibuka):

```text
Gunakan skill laravel-webapp. Buatkan aplikasi <nama dan deskripsi singkat>.
```

Agent akan membaca `SKILL.md`, mengisi kontrak dari
`prompts/BUAT-APLIKASI.md`, lalu membuat aplikasi:

```bash
cd ~/Work/skill-agent-laravel
./bin/new-app.sh --name nama-aplikasi     # buat + jalankan
./bin/status.sh                           # lihat status & URL
./bin/test.sh nama-aplikasi               # route:list + PHPUnit + Pint
open http://127.0.0.1:9341                # port berikutnya bila 9341 terpakai
```

Contoh prompt terisi lengkap: `prompts/contoh-terisi-sias6.md` (aplikasi baru)
dan `prompts/contoh-terisi-sikoku.md` (aplikasi yang sudah ada di server).

### Perintah sehari-hari

```bash
./bin/serve.sh <app>        # jalankan server dev
./bin/stop.sh <app>         # hentikan (--all untuk semua)
./bin/status.sh             # aplikasi lokal + HTTP (tambah --server di server)
./bin/logs.sh <app> -f      # ikui log
./bin/artisan.sh <app> migrate
./bin/artisan.sh <app> tinker
./bin/composer.sh <app> require <paket>
./bin/test.sh <app>         # wajib hijau sebelum fase selesai
./bin/ports.sh free         # blok port server kosong berikutnya
./bin/build-php-image.sh    # image PHP lokal berekstensi zip+gd (import/export Excel, PDF)
```

Lengkapnya di `CHEATSHEET.md`.

### Alur per fase (hemat token)

1. **Kontrak** — isi enam bagian `prompts/BUAT-APLIKASI.md`, simpan sebagai
   `docs/KONTRAK.md` di aplikasi.
2. **Fase 1 fondasi** (auth, role, layout), **Fase 2** master data,
   **Fase 3** fitur inti, **Fase 4** laporan/cetak/UAT.
3. Fase berikutnya cukup memakai prompt pendek `prompts/PER-FASE.md`:
   agent hanya membaca `docs/STATUS.md` + file tugas, bukan kontrak penuh.
4. Setiap fase: tes hijau → perbarui `docs/STATUS.md` (maks 40 baris) → commit.

Melanjutkan aplikasi yang sudah ada:

```text
Gunakan skill laravel-webapp. Lanjutkan <app> fase <N>: <tugas>.
Baca docs/STATUS.md saja. Tes ./bin/test.sh <app>. Laporan maks 10 baris.
```

### Deploy (setelah aplikasi stabil & tes lokal hijau)

```bash
./bin/new-app.sh --server --name nama-aplikasi   # wadah di server: MySQL, phpMyAdmin, systemd, port
./bin/deploy.sh nama-aplikasi                    # rsync kode (tanpa .env/vendor) + migrate + restart
./bin/test.sh --server nama-aplikasi             # uji di server (perlu php 8.4-sqlite3 di server)
./bin/backup-db.sh nama-aplikasi                 # backup MySQL pertama
```

Uji ulang di server (login, peran, IDOR, import/export, cetak): SQLite lokal
tidak selalu sama dengan MySQL produksi. Detail: `references/04-deploy-dan-operasi.md`.

---

## Keamanan

- Rahasia tidak masuk git: `secrets/*` (selain `*.example`),
  `config/server.env`, registry port lokal/server, dan semua `.env` aplikasi
  sudah masuk `.gitignore`.
- Otorisasi wajib di server (middleware/Policy), bukan hanya menyembunyikan
  menu — setiap akses per-ID dicek peran + kepemilikan (anti-IDOR).
- Skema database hanya lewat migration; data historis tidak dihapus
  (pakai status nonaktif).
- Jangan memakai port 80/443/8000/8080/8081/3306 untuk aplikasi; pakai blok
  mulai 9341 dan catat di registry.
- Ganti password admin awal setelah login pertama; jangan seed data demo di
  server produksi.

Checklist lengkap: `references/05-keamanan.md`.

---

## Bila bermasalah

| Gejala | Cek |
|---|---|
| Podman error | `podman info`, `podman ps` |
| Port dipakai | `./bin/status.sh`, `ss -ltn \| grep <port>` |
| Aplikasi 500 | `./bin/logs.sh <app>` |
| Excel/PDF error ekstensi | `./bin/build-php-image.sh` sekali, ulangi |
| Skill tidak muncul di agent | symlink di `~/.agents/skills/laravel-webapp`, mulai sesi agent baru |
| SSH gagal (deploy) | `ssh -v $SSH_HOST`, jaringan/Tailscale, key di `~/.ssh/config` |
| DB server tidak connect | `./bin/status.sh --server`, cek `.env` server (host/port) |

Rincian: `references/07-troubleshooting.md`.

---

## Struktur repo

```text
SKILL.md                 aturan & alur kerja untuk agent (file utama skill)
README.md                panduan ini
CHEATSHEET.md            perintah ringkas
install.sh               pasang skill di mesin baru
LICENSE                  MIT
prompts/                 template prompt: BUAT-APLIKASI, PER-FASE, PER-FITUR, LANJUT-FASE, AUDIT-DAN-PERBAIKAN, contoh terisi
references/              00 lokal · 01 server (contoh) · 02 referensi aplikasi (termasuk SIAS6) · 03 arsitektur ·
                         04 deploy & operasi · 05 keamanan · 06 testing · 07 troubleshooting · 08 UI/UX (tema/sidebar/grafik/logo) · 09 hemat token
templates/               templat AGENTS.md/KONTRAK/STATUS/.env/systemd/Dockerfile/compose
templates/blade/         snippet siap salin: icon, theme-menu, brand, sidebar
bin/                     script lokal + server (new-app, serve, test, deploy, backup, ports, ...)
bin/lib.sh               konfigurasi bersama (server.env + rahasia)
bin/lib-local.sh         helper lokal (Podman/PHP native, registry lokal)
config/                  server.env.example, ports*.example (aslinya dibuat install.sh, tidak ter-commit)
secrets/                 hanya *.example; file asli selalu di luar repo (~/.config/...)
```

---

## Lisensi

MIT — lihat `LICENSE`.