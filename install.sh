#!/usr/bin/env bash
# Pasang skill di laptop: permission, symlink ke harness agent, cek koneksi.
set -euo pipefail
source "$(dirname "$0")/bin/lib.sh"

usage_header "Install skill laravel-webapp" "Menyiapkan permission, symlink, dan alat pengembangan lokal."

chmod +x "$SKILL_DIR"/bin/*.sh "$SKILL_DIR/install.sh"
ok "Permission script."

if command -v podman >/dev/null 2>&1; then
  ok "Podman lokal: $(podman --version)"
else
  warn "Podman tidak ditemukan. Pasang podman atau PHP 8.4 + Composer native."
fi
if command -v php >/dev/null 2>&1; then
  ok "PHP native: $(php -v | head -1)"
else
  ok "PHP native tidak ada — script akan memakai container php:8.4-cli."
fi
[ -f "$SKILL_DIR/config/ports.local.tsv" ] || cp "$SKILL_DIR/config/ports.local.tsv.example" "$SKILL_DIR/config/ports.local.tsv"
[ -f "$SKILL_DIR/config/ports.tsv" ] || cp "$SKILL_DIR/config/ports.tsv.example" "$SKILL_DIR/config/ports.tsv"
ok "Registry port lokal/server disiapkan (isi awal kosong)."

if [ ! -f "$SKILL_DIR/config/server.env" ]; then
  cp "$SKILL_DIR/config/server.env.example" "$SKILL_DIR/config/server.env"
  warn "config/server.env dibuat dari contoh — sesuaikan SSH_HOST/SERVER_NAME/APPS_DIR bila memakai server."
else
  ok "config/server.env sudah ada."
fi

SECRET_DIR="$HOME/.config/laravel-skill"
SECRET_FILE="$SECRET_DIR/server.env"
LEGACY_SECRET_FILE="$SECRET_DIR/debian6.env"
mkdir -p "$SECRET_DIR"; chmod 700 "$SECRET_DIR"

if [ -f "$SECRET_FILE" ] || [ -f "$LEGACY_SECRET_FILE" ]; then
  ok "Rahasia sudah ada: $SECRET_FILE (nama lama debian6.env juga didukung)"
elif [ -f "$SKILL_DIR/secrets/server.env" ]; then
  cp "$SKILL_DIR/secrets/server.env" "$SECRET_FILE"
  chmod 600 "$SECRET_FILE"
  ok "Rahasia disalin ke $SECRET_FILE"
else
  cat > "$SECRET_FILE" <<'EOF'
# Isi password sudo server (chmod 600). Jangan commit file ini.
SUDO_PASSWORD='GANTI_DENGAN_PASSWORD_SUDO'
EOF
  chmod 600 "$SECRET_FILE"
  warn "Rahasia dibuat dengan placeholder: $SECRET_FILE"
fi

link_skill() {
  local base="$1" target
  target="$base/laravel-webapp"
  mkdir -p "$base"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    warn "Lewati $target (bukan symlink, tidak ditimpa)."
    return 0
  fi
  ln -sfn "$SKILL_DIR" "$target"
  ok "Skill terpasang: $target -> $SKILL_DIR"
}

link_skill "$HOME/.agents/skills"
link_skill "$HOME/.claude/skills"
link_skill "$HOME/.codex/skills"

if ssh "${SSH_OPTS[@]}" "$SSH_HOST" 'true' 2>/dev/null; then
  ok "SSH ke '$SSH_HOST' berhasil (siap deploy)."
  ssh_run "php -v | head -1; composer -V | head -1; podman --version" | sed 's/^/   /'
else
  warn "SSH ke '$SSH_HOST' belum bisa. Tidak masalah untuk kerja lokal; cek Tailscale saat akan deploy."
fi

cat <<EOF

${C_BOLD}Selesai.${C_RESET} Mulai dari:
  1. Baca  : $SKILL_DIR/README.md
  2. Prompt: $SKILL_DIR/prompts/BUAT-APLIKASI.md
  3. Buat  : $SKILL_DIR/bin/new-app.sh --name aplikasi-baru
  4. Jalan : $SKILL_DIR/bin/serve.sh aplikasi-baru
  5. Status: $SKILL_DIR/bin/status.sh

Aplikasi dibuat di ~/Work/<app> dan berjalan di http://127.0.0.1:9341.
Server deploy bersifat opsional; atur di config/server.env lalu:
  ./bin/new-app.sh --server --name <app>

Catatan: skill baru muncul di daftar agent setelah sesi/agent dijalankan ulang.
EOF
