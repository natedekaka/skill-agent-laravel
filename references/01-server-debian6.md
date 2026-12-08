# 01 — Server Debian6 (contoh profil server)

> **Catatan:** file ini contoh inventaris dari server milik pemilik repo
> (`debian6`). Nilai alamat/IP/nama diganti placeholder — sesuaikan dengan
> server Anda sendiri di `config/server.env`.
>
> Server adalah **target deploy**, bukan tempat pengembangan sehari-hari.
> Aplikasi dibangun dan diuji di laptop dulu (`00-lokal-laptop.md`), baru
> dikirim ke server setelah stabil.

Ringkasan inventaris per **7 Desember 2026**. Verifikasi ulang dengan perintah
di bawah bila ragu; server bisa berubah.

## Identitas & akses

| Item | Nilai |
|---|---|
| Nama host | `debian6` / `debian6-1` |
| Alamat LAN | `<IP-LAN-server>` |
| Alamat Tailscale (bila dipakai) | `<IP-Tailscale-server>` |
| Nama Tailscale | `<nama-server>.tailnet.ts.net` |
| SSH | `ssh debian6` → user **`exam`**, key `~/.ssh/id_ed25519` |
| sudo | butuh password; **jangan** ditulis di repo |
| Lokasi rahasia | `~/.config/laravel-skill/server.env` (chmod 600; nama lama `debian6.env` didukung) |
| Linger | aktif → service `systemctl --user` tetap jalan setelah logout/reboot |
| Podman | rootless milik `exam`, socket user aktif |
| Kapasitas | disk `/` 234G (60G terpakai), RAM 15G |

Cek cepat:

```bash
ssh debian6 'hostname; id; loginctl show-user exam | grep Linger; php -v | head -1'
```

## Perangkat lunak

| Komponen | Versi / catatan |
|---|---|
| Debian | 12 (bookworm) |
| PHP CLI/FPM | 8.4.28, ekstensi: pdo_mysql, mbstring, intl, gd, zip, bcmath, opcache, sodium, xsl |
| Composer | 2.8.8 |
| Node / npm | v20.19.2 / 9.2.0 |
| MySQL | 8.0 (container) + MariaDB sistem `127.0.0.1:3306` |
| Podman | 5.4.2 rootless + `podman-compose` 1.3.0 |
| nginx | aktif, port 80 (default site), php8.4-fpm aktif |
| Tailscale | Funnel aktif di 443, 8443, 9443, 10000 |
| Git / rsync | tersedia |

PHP CLI di server memakai `memory_limit = -1`, jadi Composer/artisan tidak
kehabisan memori. Untuk FPM (profil docker) batasi wajar (512M).

## Direktori penting

| Path | Isi |
|---|---|
| `/home/exam/<app>` | sumber aplikasi milik user `exam` (pola utama) |
| `/home/exam/.config/systemd/user/` | unit autostart per aplikasi |
| `/var/www/pembiasaan` | aplikasi lama (www-data, nginx+fpm container) |
| `/var/www/html` | default nginx |
| `/home/exam/DAFTAR-APLIKASI-DAN-PORT.md` | daftar aplikasi & port (update setiap tambah app) |
| `/home/exam/DAFTAR-PORT-USER-PASSWORD.md` | kredensial (rahasia, jangan disalin) |
| `/home/exam/sikoku6` | referensi Laravel 11 multi-role + Excel + cetak |
| `/home/exam/pembiasaan` | referensi Laravel 13 + nginx/php-fpm + compose |

## Aturan port

- **Terlarang:** 80, 443, 8000, 8080, 8081, 3306, dan semua port di
  `config/ports.tsv`.
- Web app baru mulai dari **9341**, ambil blok 3 port berurutan:
  `web`, `pma`, `db` (db **hanya** `127.0.0.1`).
- Selalu cek sebelum memilih: `./bin/ports.sh free`.
- Setelah deploy, catat di `config/ports.tsv` **dan**
  `/home/exam/DAFTAR-APLIKASI-DAN-PORT.md`.

Port yang terpakai saat audit:

```text
22 80 443 631 3000 3306 3307 3309 3310 3313 3314 3315
8080 8081 8082 8083 8088 8089 8090 8091
8443 9090 9091 9092 9093
9320 9321 9327 9328 9329 9330 9334 9335 9336 9337 9340 9443 10000
```

## Pola runtime yang dipakai

### Profil lite (disarankan untuk aplikasi baru)

```text
Host PHP 8.4 (systemd --user)  →  php artisan serve 0.0.0.0:<web>
Podman MySQL 8                 →  127.0.0.1:<db>  (volume <app>-db-data)
Podman phpMyAdmin              →  0.0.0.0:<pma>  (network <app>-net, alias mysql)
```

Contoh nyata: `sikoku6` (web 9335, DB 9336, PMA 9337).

### Profil docker

```text
nginx:alpine :<web> → php-fpm 8.4 (image lokal) → mysql:8 (internal)
phpMyAdmin :<pma>
```

Contoh nyata: `pembiasaan` (9320/9321), `exam6` (8080/8081).

## Perintah operasional

```bash
# status semua
podman ps -a --format '{{.Names}}\t{{.Status}}\t{{.Ports}}'
systemctl --user list-units --type=service --no-pager | grep -E 'sikoku|pembiasaan|<app>'

# satu aplikasi
systemctl --user status <app>-web --no-pager
journalctl --user -u <app>-web -n 100 --no-pager
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/login

# database
podman exec -it <app>-db mysql -u<app> -p <app>

# resource
podman stats --no-stream
df -h /
```

## Hal yang tidak boleh dilakukan

- `podman system prune`, `podman volume prune`, `docker system prune`.
- Menghapus/mengubah container, volume, atau database aplikasi lain.
- Memakai ulang port, nama container, atau nama database aplikasi lain.
- Mengubah `/etc/nginx/sites-enabled/default`, php.ini global, atau aturan
  firewall tanpa izin eksplisit.
- Menjalankan `migrate:fresh` di aplikasi produksi tanpa backup + izin.
- Menaruh password server di file yang di-commit atau di-rsync ke publik.

## Funnel (opsional, butuh sudo)

Funnel mempublikasikan aplikasi ke internet lewat HTTPS Tailscale. Aplikasi
biasanya cukup diakses via Tailnet (`http://debian6-1:<port>`). Bila perlu
publik:

```bash
# cek status
sudo tailscale funnel status

# tambah path (contoh)
sudo tailscale funnel --set-path /namaapp http://127.0.0.1:<web>

# hapus path
sudo tailscale funnel --set-path /namaapp off
```

Catatan penting untuk Laravel di balik path:

- Set `APP_URL=https://<nama-server>.tailnet.ts.net/namaapp`.
- Aktifkan `TrustProxies` untuk `127.0.0.1` dan paksa root URL + skema HTTPS
  (lihat `sikoku6`: `config/trustedproxy.php` + `AppServiceProvider`).
- Uji redirect/login lewat URL publik, bukan hanya localhost.
