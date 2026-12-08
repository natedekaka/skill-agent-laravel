#!/usr/bin/env bash
# Jalankan perintah di server sebagai user exam.
# Contoh: ./bin/remote.sh 'cd ~/nama-app && php artisan test'
set -euo pipefail
source "$(dirname "$0")/lib.sh"
[ $# -gt 0 ] || die "Contoh: ./bin/remote.sh 'hostname'"
ssh_run "$@"
