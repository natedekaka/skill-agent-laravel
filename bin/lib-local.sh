#!/usr/bin/env bash
# shellcheck shell=bash
# Helper pengembangan LOKAL (laptop). Di-source oleh script bin/.
# Tidak butuh PHP/Composer native: memakai podman bila perlu.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

LOCAL_APPS_DIR="${LOCAL_APPS_DIR:-$HOME/Work}"
LOCAL_PORTS_FILE="${LOCAL_PORTS_FILE:-$CONFIG_DIR/ports.local.tsv}"
PHP_FALLBACK_IMAGE="docker.io/library/php:8.4-cli"
PHP_CUSTOM_IMAGE="localhost/laravel-webapp-php:8.4"
PHP_IMAGE="${PHP_IMAGE:-}"
COMPOSER_IMAGE="${COMPOSER_IMAGE:-docker.io/library/composer:2}"
DEV_DIR="${DEV_DIR:-$LOCAL_APPS_DIR/.dev}"
LOCAL_BASE_PORT="${LOCAL_BASE_PORT:-9341}"

# Image PHP yang dipakai: env PHP_IMAGE, image lokal dengan ekstensi zip+gd
# (dibuat oleh bin/build-php-image.sh), atau fallback php:8.4-cli.
php_image() {
  if [ -n "$PHP_IMAGE" ]; then
    printf '%s' "$PHP_IMAGE"
  elif command -v podman >/dev/null 2>&1 \
       && podman image exists "$PHP_CUSTOM_IMAGE" >/dev/null 2>&1; then
    printf '%s' "$PHP_CUSTOM_IMAGE"
  else
    printf '%s' "$PHP_FALLBACK_IMAGE"
  fi
}

# ---- mode PHP -------------------------------------------------------------
_php_mode=""
php_mode() {
  if [ -z "$_php_mode" ]; then
    if command -v php >/dev/null 2>&1 \
       && php -r 'exit(extension_loaded("pdo_sqlite") ? 0 : 1);' >/dev/null 2>&1; then
      _php_mode=native
    else
      _php_mode=podman
    fi
  fi
  printf '%s' "$_php_mode"
}

require_podman() {
  command -v podman >/dev/null 2>&1 || die "Podman tidak ditemukan. Pasang podman atau PHP 8.4 + Composer native."
  podman info >/dev/null 2>&1 || die "Podman tidak bisa dipakai. Cek: podman info"
}

# ---- registry lokal -------------------------------------------------------
local_registry_get() {
  local app="$1" field="$2"
  [ -f "$LOCAL_PORTS_FILE" ] || return 0
  awk -F'\t' -v a="$app" -v f="$field" '$1==a && NF>=4 {print $f; exit}' "$LOCAL_PORTS_FILE"
}

local_registry_add() {
  local app="$1" port="$2" mode="$3" path="$4"
  mkdir -p "$(dirname "$LOCAL_PORTS_FILE")"
  [ -f "$LOCAL_PORTS_FILE" ] || {
    printf '# Registry aplikasi LOKAL (laptop). Kolom: app<TAB>web<TAB>mode<TAB>path\n' > "$LOCAL_PORTS_FILE"
    printf '# mode: sqlite (default) atau mysql. Port web mulai 9341.\n' >> "$LOCAL_PORTS_FILE"
  }
  if ! grep -q "^$app	" "$LOCAL_PORTS_FILE" 2>/dev/null; then
    printf '%s\t%s\t%s\t%s\n' "$app" "$port" "$mode" "$path" >> "$LOCAL_PORTS_FILE"
  else
    awk -F'\t' -v OFS='\t' -v a="$app" -v p="$port" -v m="$mode" -v d="$path" \
      '$1==a{$2=p;$3=m;$4=d} {print}' "$LOCAL_PORTS_FILE" > "$LOCAL_PORTS_FILE.tmp" \
      && mv "$LOCAL_PORTS_FILE.tmp" "$LOCAL_PORTS_FILE"
  fi
}

local_registry_remove() {
  local app="$1"
  [ -f "$LOCAL_PORTS_FILE" ] || return 0
  awk -F'\t' -v OFS='\t' -v a="$app" '$1!=a {print}' "$LOCAL_PORTS_FILE" > "$LOCAL_PORTS_FILE.tmp" \
    && mv "$LOCAL_PORTS_FILE.tmp" "$LOCAL_PORTS_FILE"
}

local_used_ports() {
  ss -ltn 2>/dev/null | awk 'NR>1{print $4}' | sed 's/.*://' \
    | grep -E '^[0-9]+$' | sort -n -u
}

local_registry_ports() {
  [ -f "$LOCAL_PORTS_FILE" ] || return 0
  awk -F'\t' 'NF>=2 && $1 !~ /^#/ {print $2}' "$LOCAL_PORTS_FILE" \
    | grep -E '^[0-9]+$' | sort -n -u
}

local_port_free() {
  local port="$1"
  local_used_ports | grep -qx "$port" && return 1
  local_registry_ports | grep -qx "$port" && return 1
  return 0
}

next_local_port() {
  local p="$LOCAL_BASE_PORT" used
  used="$( { local_used_ports; local_registry_ports; } | sort -n -u)"
  while :; do
    if ! grep -qx "$p" <<<"$used"; then
      printf '%s\n' "$p"
      return 0
    fi
    p=$((p + 1))
    [ "$p" -gt 19999 ] && die "Tidak menemukan port lokal kosong."
  done
}

# ---- perintah PHP/Composer ----------------------------------------------
php_dir() {
  local dir="$1"; shift
  [ -f "$dir/artisan" ] || die "Bukan direktori Laravel: $dir"
  if [ "$(php_mode)" = "native" ]; then
    ( cd "$dir" && php "$@" )
  else
    require_podman
    local args=(run --rm --userns=keep-id -e HOME=/tmp -v "$dir:/app" -w /app)
    [ -t 0 ] && args+=(-it)
    podman "${args[@]}" "$(php_image)" php "$@"
  fi
}

composer_dir() {
  local dir="$1"; shift
  if [ "$(php_mode)" = "native" ] && command -v composer >/dev/null 2>&1; then
    ( cd "$dir" && composer "$@" )
  else
    require_podman
    mkdir -p "$HOME/.cache/composer"
    local args=(run --rm --userns=keep-id -e HOME=/tmp -e COMPOSER_HOME=/tmp/composer
      -v "$HOME/.cache/composer:/tmp/composer" -v "$dir:/app" -w /app)
    [ -t 0 ] && args+=(-it)
    podman "${args[@]}" "$COMPOSER_IMAGE" "$@"
  fi
}

composer_create_project() {
  local name="$1" constraint="$2"
  mkdir -p "$LOCAL_APPS_DIR"
  if [ "$(php_mode)" = "native" ] && command -v composer >/dev/null 2>&1; then
    ( cd "$LOCAL_APPS_DIR" && composer create-project "laravel/laravel:$constraint" "$name" \
        --no-interaction --prefer-dist --no-progress )
  else
    require_podman
    mkdir -p "$HOME/.cache/composer"
    local args=(run --rm --userns=keep-id -e HOME=/tmp -e COMPOSER_HOME=/tmp/composer
      -v "$HOME/.cache/composer:/tmp/composer" -v "$LOCAL_APPS_DIR:/work" -w /work)
    [ -t 0 ] && args+=(-it)
    podman "${args[@]}" "$COMPOSER_IMAGE" create-project "laravel/laravel:$constraint" "$name" \
      --no-interaction --prefer-dist --no-progress
  fi
}

# ---- server lokal ---------------------------------------------------------
local_app_dir() {
  local app="$1" path
  path="$(local_registry_get "$app" 4)"
  if [ -n "$path" ] && [ -d "$path" ]; then
    printf '%s\n' "$path"
  else
    printf '%s/%s\n' "$LOCAL_APPS_DIR" "$app"
  fi
}

local_app_port() {
  local app="$1"
  local_registry_get "$app" 2
}

local_app_mode() {
  local app="$1"
  local_registry_get "$app" 3
}

local_dev_pid_file() { printf '%s/%s.pid\n' "$DEV_DIR" "$1"; }
local_dev_log_file() { printf '%s/%s.log\n' "$DEV_DIR" "$1"; }

local_pid_alive() {
  local pidfile="$1" pid
  [ -f "$pidfile" ] || return 1
  pid="$(cat "$pidfile" 2>/dev/null || true)"
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

local_dev_container_running() {
  local app="$1"
  podman container exists "$app-dev" 2>/dev/null || return 1
  [ "$(podman inspect -f '{{.State.Running}}' "$app-dev" 2>/dev/null || echo false)" = "true" ]
}

stop_local_app() {
  local app="$1"
  if podman container exists "$app-dev" 2>/dev/null; then
    podman stop -t 2 "$app-dev" >/dev/null 2>&1 || true
    podman rm -f "$app-dev" >/dev/null 2>&1 || true
  fi
  local pidfile; pidfile="$(local_dev_pid_file "$app")"
  if [ -f "$pidfile" ]; then
    local pid; pid="$(cat "$pidfile" 2>/dev/null || true)"
    [ -n "$pid" ] && kill "$pid" 2>/dev/null || true
    rm -f "$pidfile"
  fi
}

serve_local_app() {
  local app="$1" port="${2:-}" dir
  dir="$(local_app_dir "$app")"
  [ -f "$dir/artisan" ] || die "Aplikasi lokal tidak ditemukan: $dir"
  [ -n "$port" ] || port="$(local_app_port "$app")"
  [ -n "$port" ] || die "Port untuk '$app' tidak ada di $LOCAL_PORTS_FILE. Jalankan dengan --port."
  mkdir -p "$DEV_DIR"
  stop_local_app "$app"

  if [ "$(php_mode)" = "native" ]; then
    local log pid
    log="$(local_dev_log_file "$app")"
    ( cd "$dir" && nohup php artisan serve --host=127.0.0.1 --port="$port" \
        >"$log" 2>&1 & echo $! > "$(local_dev_pid_file "$app")" )
  else
    require_podman
    podman run -d --name "$app-dev" --userns=keep-id \
      -e HOME=/tmp \
      -p "127.0.0.1:$port:8000" \
      -v "$dir:/app" -w /app \
      "$(php_image)" php artisan serve --host=0.0.0.0 --port=8000 >/dev/null
  fi

  local code=000 i
  for i in $(seq 1 40); do
    code="$(curl -sS -m 2 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/" 2>/dev/null || true)"
    [ -n "$code" ] || code=000
    [ "$code" = "200" ] || [ "$code" = "302" ] && break
    sleep 0.5
  done
  if [ "$code" = "200" ] || [ "$code" = "302" ]; then
    ok "Berjalan: http://127.0.0.1:$port  (HTTP $code)"
  else
    warn "Server belum merespons (HTTP $code). Cek: ./bin/logs.sh $app"
  fi
}

local_app_running_label() {
  local app="$1"
  if local_dev_container_running "$app"; then
    echo "container"
  elif local_pid_alive "$(local_dev_pid_file "$app")"; then
    echo "native"
  else
    echo "-"
  fi
}
