#!/usr/bin/env bash
# Bangun image PHP lokal dengan ekstensi zip + gd untuk import/export Excel.
set -euo pipefail
source "$(dirname "$0")/lib-local.sh"

IMAGE="${PHP_CUSTOM_IMAGE:-localhost/laravel-webapp-php:8.4}"
CONTAINERFILE="$(dirname "$0")/../templates/php-Containerfile"

[ -f "$CONTAINERFILE" ] || die "Containerfile tidak ditemukan: $CONTAINERFILE"
require_podman

info "Membangun image $IMAGE (sekali saja, butuh jaringan)..."
podman build -t "$IMAGE" -f "$CONTAINERFILE" "$(dirname "$CONTAINERFILE")"

ok "Image siap. Semua script lokal otomatis memakainya bila tersedia."
