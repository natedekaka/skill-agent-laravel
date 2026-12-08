#!/usr/bin/env bash
# Kirim skill + prompt ke server agar bisa dibaca agent di sana.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1
require_ssh

ARGS=(-az --human-readable --delete
  --exclude 'secrets/' --exclude 'config/server.env' --exclude '.git/'
  --exclude 'config/ports.tsv' --exclude 'config/ports.local.tsv'
)
[ "$DRY" = "1" ] && ARGS+=(--dry-run)

info "Sinkron skill -> $SSH_HOST:$APPS_DIR/skill-agent-laravel/"
rsync "${ARGS[@]}" "$SKILL_DIR/" "$SSH_HOST:$APPS_DIR/skill-agent-laravel/"

[ "$DRY" = "1" ] && { warn "Dry run."; exit 0; }
ssh_run "chmod +x $APPS_DIR/skill-agent-laravel/bin/*.sh $APPS_DIR/skill-agent-laravel/install.sh 2>/dev/null || true"
ok "Skill tersinkron. Di server: cd $APPS_DIR/skill-agent-laravel && cat README.md"
