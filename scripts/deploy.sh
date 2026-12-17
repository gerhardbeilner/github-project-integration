#!/usr/bin/env bash
# Portal-Deploy: Node.js, gesicherte Einstellungen und Rückkehr zum alten Release.
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-/opt/apps/portal}"
REPO_BRANCH="${REPO_BRANCH:-main}"
REPO_URL="${REPO_URL:-https://github.com/gerhardbeilner/github-project-integration.git}"
SERVICE_NAME="${SERVICE_NAME:-portal.service}"
PORT="${PORT:-3000}"
RELEASES_DIR="${RELEASES_DIR:-$PROJECT_DIR/.releases}"
ACTIVE_RELEASE_LINK="${ACTIVE_RELEASE_LINK:-$PROJECT_DIR/.current}"
PORTAL_DOMAIN="${PORTAL_DOMAIN:-portalmitarbeiter.com}"

log() { printf '\n▸ %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }
env_file_value() {
  local value
  value="$(grep -E "^${1}=" "$ENV_FILE" | tail -n1 | cut -d= -f2- || true)"
  value="${value%$'\r'}"
  value="${value#\"}"; value="${value%\"}"
  value="${value#\'}"; value="${value%\'}"
  printf '%s' "$value"
}
restore_settings() {
  local file
  for file in .env .env.server; do
    [ ! -f "$backup/$file" ] || cp -a "$backup/$file" "$PROJECT_DIR/$file"
  done
}
finish() {
  local status=$?
  trap - EXIT
  if [ -n "${backup:-}" ]; then
    restore_settings || status=1
  fi
  if [ "${switched:-0}" = 1 ] && [ "${healthy:-0}" != 1 ]; then
    warn "Neue Version konnte nicht bestätigt werden. Stelle bisheriges Release wieder her."
    ln -sfn "$old_release" "$ACTIVE_RELEASE_LINK" || status=1
    systemctl restart "$SERVICE_NAME" || status=1
    journalctl -u "$SERVICE_NAME" -n 30 --no-pager || true
    status=1
  fi
  [ "$status" = 0 ] || warn "Deploy abgebrochen. Sicherung: ${backup:-noch nicht angelegt}"
  exit "$status"
}

# Die Funktion wird vor dem Git-Update vollständig eingelesen.
main() {
  cd "$PROJECT_DIR"
  for cmd in node npm git curl systemctl flock; do
    command -v "$cmd" >/dev/null || { warn "$cmd fehlt."; exit 1; }
  done
  exec 9>"$PROJECT_DIR/.deploy.lock"
  flock -n 9 || { warn "Ein anderer Deploy läuft bereits."; exit 1; }
  ENV_FILE="$PROJECT_DIR/.env.server"
  [ -f "$ENV_FILE" ] || ENV_FILE="$PROJECT_DIR/.env"
  [ -f "$ENV_FILE" ] || { warn "Server-Einstellungen fehlen."; exit 1; }
  old_release="$(readlink -f "$ACTIVE_RELEASE_LINK")"
  [ -d "$old_release/.output" ] || { warn "Bisheriges Release fehlt: $ACTIVE_RELEASE_LINK"; exit 1; }
  umask 077
  backup="$PROJECT_DIR/.deploy-backups/$(date +%Y%m%d-%H%M%S)-$$"
  mkdir -p "$backup"
  trap finish EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  for file in .env .env.server; do
    [ ! -f "$file" ] || cp -a "$file" "$backup/$file"
  done
  git diff --binary > "$backup/local-changes.patch"
  git rev-parse HEAD > "$backup/previous-commit.txt"
  printf '%s\n' "$old_release" > "$backup/previous-release.txt"

  log "1/4: Aktuellen Stand herunterladen"
  git remote set-url origin "$REPO_URL"
  git fetch origin "$REPO_BRANCH"
  git reset --hard FETCH_HEAD
  restore_settings

  log "2/4: Neue Version mit Node.js vorbereiten"
  export VITE_SUPABASE_URL="$(env_file_value VITE_SUPABASE_URL)"
  export SUPABASE_URL="$(env_file_value SUPABASE_URL)"
  export VITE_SUPABASE_PUBLISHABLE_KEY="$(env_file_value VITE_SUPABASE_PUBLISHABLE_KEY)"
  export SUPABASE_PUBLISHABLE_KEY="$(env_file_value SUPABASE_PUBLISHABLE_KEY)"
  [ -n "$VITE_SUPABASE_URL" ] && [ -n "$VITE_SUPABASE_PUBLISHABLE_KEY" ] || {
    warn "Anmelde-Konfiguration fehlt. Bisherige Version bleibt aktiv."; exit 1;
  }
  npm install --no-package-lock --include=dev
  NODE_OPTIONS="${NODE_OPTIONS:---max-old-space-size=1536}" npm run build
  test -f "$PROJECT_DIR/.output/server/index.mjs"
  test -d "$PROJECT_DIR/.output/public"

  log "3/4: Neue Version aktivieren"
  release_dir="$RELEASES_DIR/$(date +%Y%m%d-%H%M%S)-$$"
  mkdir -p "$release_dir"
  cp -a "$PROJECT_DIR/.output" "$release_dir/.output"
  switched=1
  ln -sfn "$release_dir" "$ACTIVE_RELEASE_LINK"
  systemctl restart "$SERVICE_NAME"
  for attempt in $(seq 1 20); do
    code="$(curl --max-time 3 -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/login" || true)"
    if [ "$code" = 200 ] && systemctl is-active --quiet "$SERVICE_NAME"; then
      healthy=1
      break
    fi
    sleep 2
  done
  [ "${healthy:-0}" = 1 ] || { warn "Anmeldeseite antwortet nicht korrekt."; exit 1; }

  log "4/4: Vorhandene Zeitpläne behalten"
  if command -v crontab >/dev/null; then
    cron="$(crontab -l 2>/dev/null || true)"
    if ! printf '%s' "$cron" | grep -q 'lead-mailing-cron'; then
      REPO_DIR="$PROJECT_DIR" PORTAL_DOMAIN="$PORTAL_DOMAIN" bash "$PROJECT_DIR/scripts/setup-lead-cron.sh" || warn "Lead-Zeitplan nicht eingerichtet."
    fi
    if ! printf '%s' "$cron" | grep -q 'auto-assign-cron'; then
      REPO_DIR="$PROJECT_DIR" PORTAL_DOMAIN="$PORTAL_DOMAIN" bash "$PROJECT_DIR/scripts/setup-auto-assign-cron.sh" || warn "Zuweisungs-Zeitplan nicht eingerichtet."
    fi
  fi
  # Datenbank, Landing- und Bot-Server werden hier bewusst nicht verändert.
  printf '\nNEUE VERSION AKTIV: %s\n' "$release_dir"
  printf 'Sicherung: %s\n' "$backup"
}
main "$@"
