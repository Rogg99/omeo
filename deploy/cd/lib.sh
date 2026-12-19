# Fonctions communes du CD Omeo (sourcé par probe.sh et deploy.sh). Voir deploy/cd/README.md.
# shellcheck shell=bash

OMEO_ROOT="${OMEO_ROOT:-/srv/omeo}"
OMEO_SECRETS="${OMEO_SECRETS:-/etc/omeo}"
REPO="$OMEO_ROOT/repo"            # clone nu, mis à jour par git fetch
RELEASES="$OMEO_ROOT/releases"
STATE="$OMEO_ROOT/state"          # <tag>.ok / <tag>.failed
BACKUPS="$OMEO_ROOT/backups"
LOG="$OMEO_ROOT/deploy.log"
PROJECT="omeo-prod"
TAG_PATTERN='^v[0-9]+\.[0-9]+\.[0-9]+-stable$'

# deploy.env : GITHUB_REPO, GITHUB_TOKEN (lecture seule), TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID (facultatifs)
if [[ -r "$OMEO_SECRETS/deploy.env" ]]; then
  set -a; . "$OMEO_SECRETS/deploy.env"; set +a
fi
GITHUB_REPO="${GITHUB_REPO:-Rogg99/omeo}"

log() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" | tee -a "$LOG" >&2; }
die() { log "ERREUR : $*"; exit 1; }

notify() {
  # Notification Telegram facultative ; ne fait jamais échouer le déploiement.
  [[ -n "${TELEGRAM_BOT_TOKEN:-}" && -n "${TELEGRAM_CHAT_ID:-}" ]] || return 0
  curl -fsS -m 10 -o /dev/null "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
    --data-urlencode "text=$1" || log "notification Telegram impossible"
}

current_tag() {
  [[ -L "$OMEO_ROOT/current" ]] && basename "$(readlink "$OMEO_ROOT/current")" || true
}

# compose <release_dir> <tag> <args…> : la pile de prod, images de ce tag.
compose() {
  local dir="$1" tag="$2"; shift 2
  OMEO_TAG="$tag" OMEO_SECRETS="$OMEO_SECRETS" \
    docker compose --project-directory "$dir" -f "$dir/compose.prod.yml" -p "$PROJECT" "$@"
}

# version_gt A B : vrai si le tag A est strictement plus récent que B.
version_gt() {
  [[ "$1" != "$2" ]] && [[ "$(printf '%s\n%s\n' "${1#v}" "${2#v}" | sort -V | tail -1)" == "${1#v}" ]]
}
