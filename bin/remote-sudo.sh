#!/usr/bin/env bash
# Jalankan script sebagai root di server (password dari secrets).
# Contoh: ./bin/remote-sudo.sh 'tailscale funnel status'
set -euo pipefail
source "$(dirname "$0")/lib.sh"
[ $# -gt 0 ] || die "Contoh: ./bin/remote-sudo.sh 'tailscale funnel status'"
remote_sudo "$*"
