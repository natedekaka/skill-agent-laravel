# Cheatsheet — Laravel Lokal & Server

## Skill

```bash
cd ~/Work/skill-agent-laravel
./install.sh                    # sekali
./bin/new-app.sh --name app     # buat aplikasi LOKAL + jalankan
./bin/serve.sh app              # jalankan lagi
./bin/stop.sh app               # hentikan
./bin/stop.sh --all
./bin/status.sh                 # status lokal
./bin/logs.sh app -f            # log server dev
./bin/artisan.sh app migrate    # artisan (container/native)
./bin/composer.sh app require ...
./bin/test.sh app               # route + test + pint
./bin/ports.sh free             # port server kosong
```

## Aplikasi lokal

```bash
~/Work/<app>                              # kode
~/Work/<app>/database/database.sqlite     # database
http://127.0.0.1:<port>                   # web (mulai 9341)
~/Work/<app>/docs/KONTRAK.md               # kontrak lengkap (baca saat ragu)
~/Work/<app>/docs/STATUS.md                # memori kerja per fase (≤40 baris)
config/ports.local.tsv                    # registry port lokal
```

Prompt per fase (hemat token) — `prompts/PER-FASE.md`:

```text
Lanjut <app> fase <N>: <tugas>. Baca docs/STATUS.md saja.
Tes ./bin/test.sh <app>. Perbarui STATUS. Laporan ≤10 baris.
```

Aturan: kontrak tidak ditempel ulang; baca `docs/STATUS.md` + file tugas saja.
Log pakai `--lines 50`; tes terarah `./bin/test.sh <app> --filter=Nama`.

Import/export Excel butuh ekstensi `zip` + `gd`. Jalankan sekali:

```bash
./bin/build-php-image.sh   # image lokal laravel-webapp-php:8.4
```

Script lokal otomatis memakai image itu bila sudah ada. Container dev:
`<app>-dev` (image PHP aktif). Hapus bila macet:

```bash
podman stop -t 2 <app>-dev
podman rm -f <app>-dev
```

## Deploy ke server

```bash
./bin/new-app.sh --server --name app   # wadah server (sekali)
./bin/deploy.sh app                    # kode lokal -> server
./bin/status.sh --server               # status semua app server
./bin/logs.sh app --server -f
./bin/test.sh app --server
./bin/backup-db.sh app                 # backup MySQL server
```

## Lokal tanpa script

```bash
cd ~/Work
podman run --rm --userns=keep-id \
  -e HOME=/tmp -e COMPOSER_HOME=/tmp/composer \
  -v ~/.cache/composer:/tmp/composer -v "$PWD:/work" -w /work \
  docker.io/library/composer:2 create-project laravel/laravel:^13.0 app

cd app
podman run --rm --userns=keep-id -v "$PWD:/app" -w /app \
  docker.io/library/php:8.4-cli php artisan migrate

podman run -d --name app-dev --userns=keep-id -e HOME=/tmp \
  -p 127.0.0.1:9341:8000 -v "$PWD:/app" -w /app \
  docker.io/library/php:8.4-cli php artisan serve --host=0.0.0.0 --port=8000
```

## Server: systemd user

```bash
systemctl --user daemon-reload
systemctl --user enable --now app-db app-pma app-web
systemctl --user status app-web --no-pager
systemctl --user restart app-web
journalctl --user -u app-web -n 100 --no-pager
loginctl show-user exam | grep Linger
```

## Server: podman & database

```bash
podman ps -a --format '{{.Names}}\t{{.Status}}\t{{.Ports}}'
podman logs --tail 100 app-db
podman exec -it app-db mysql -uapp -p app
podman stats --no-stream
podman network ls
podman volume ls
```

Backup/restore:

```bash
./bin/backup-db.sh app --keep 30
ls -lh /home/exam/backups/
gunzip -c /home/exam/backups/app-YYYYmmdd-HHMM.sql.gz | \
  ssh debian6 "podman exec -i app-db mysql -uapp -ppass app"
```

Pasca-deploy (wajib berurutan):

```bash
./bin/test.sh app --server          # perlu pdo_sqlite di PHP server
# cek jumlah data produksi tidak berubah setelah tes, lalu:
ssh debian6 'cd /home/exam/app && composer install --no-dev \
  --optimize-autoloader && php artisan optimize:clear && \
  systemctl --user restart app-web'
ssh debian6 'ls -l /home/exam/app/public/storage'   # symlink harus ke /home/exam/app/...
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:<web>/login
```

## Laravel (lokal)

```bash
./bin/artisan.sh app about
./bin/artisan.sh app route:list
./bin/artisan.sh app migrate
./bin/artisan.sh app migrate:fresh --seed   # lokal saja, data hilang
./bin/artisan.sh app db:seed
./bin/artisan.sh app optimize:clear
./bin/artisan.sh app storage:link
./bin/artisan.sh app test --filter=NamaTes
```

## Cek cepat lokal

```bash
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9341/
ss -ltn | grep 9341
podman ps --filter name=-dev --format '{{.Names}}\t{{.Ports}}'
df -h /
```

## Funnel (setelah deploy)

```bash
sudo tailscale funnel status
sudo tailscale funnel --set-path /app http://127.0.0.1:<port>
sudo tailscale funnel --set-path /app off
```

## Port terlarang

`80 443 8000 8080 8081 3306` + semua port di `config/ports.tsv`.
Lokal mulai `9341`; server juga mulai `9341`.
