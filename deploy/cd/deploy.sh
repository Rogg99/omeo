#!/usr/bin/env bash
# Déploie un tag : build, sauvegarde de la base, migrations, redémarrage, contrôle de santé,
# retour arrière automatique en cas d'échec.
#   deploy.sh <tag>            appelé par probe.sh (verrou déjà pris)
#   deploy.sh <tag> --force    retour arrière ou redéploiement manuel
set -euo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"

tag="${1:-}"; force="${2:-}"
[[ "$tag" =~ $TAG_PATTERN ]] || die "tag invalide : '$tag'"
if [[ "$force" == "--force" ]]; then
  exec 9>"$OMEO_ROOT/.deploy.lock"
  flock -n 9 || die "un déploiement tourne déjà"
fi

dir="$RELEASES/$tag"
previous="$(current_tag)"
mkdir -p "$RELEASES" "$STATE" "$BACKUPS"
log "déploiement de $tag (en place : ${previous:-aucun})"
notify "🚀 Omeo : déploiement de $tag (en place : ${previous:-aucun})"

fail() {
  log "échec de $tag : $1"
  echo "$1" > "$STATE/$tag.failed"
  if [[ -n "$previous" && "$previous" != "$tag" ]]; then
    log "retour arrière vers $previous"
    if compose "$RELEASES/$previous" "$previous" up -d --remove-orphans api worker beat web admin; then
      notify "⚠️ Omeo : $tag en échec ($1). Retour arrière vers $previous fait. Si une migration a tourné, vérifier la base (dump dans $BACKUPS)."
    else
      notify "🚨 Omeo : $tag en échec ($1) ET retour arrière vers $previous impossible. Intervention immédiate."
    fi
  else
    notify "🚨 Omeo : $tag en échec ($1), aucune version précédente."
  fi
  exit 1
}

# 1. Code du tag
if [[ ! -d "$dir" ]]; then
  git -C "$REPO" worktree add --detach "$dir" "$tag" >/dev/null 2>&1 || fail "worktree impossible"
fi

# 2. Images (le service en place continue de tourner)
compose "$dir" "$tag" build --pull api web admin >>"$LOG" 2>&1 || fail "build"

# 3. Base, Redis et stockage démarrés (premier déploiement), puis sauvegarde
compose "$dir" "$tag" up -d --wait db redis minio minio-init >>"$LOG" 2>&1 || fail "services de données"
dump="$BACKUPS/pre_${tag}_$(date -u +%Y%m%dT%H%M%SZ).dump"
compose "$dir" "$tag" exec -T db sh -c 'pg_dump -U "$POSTGRES_USER" -Fc "$POSTGRES_DB"' >"$dump" 2>>"$LOG" \
  || { rm -f "$dump"; fail "sauvegarde de la base"; }
log "sauvegarde : $dump ($(du -h "$dump" | cut -f1))"

# 4. Migrations (rétrocompatibles : l'ancienne version doit encore tourner dessus)
compose "$dir" "$tag" run --rm --no-deps api python manage.py migrate --noinput >>"$LOG" 2>&1 || fail "migrations"

# 5. Nouvelle version
compose "$dir" "$tag" up -d --remove-orphans api worker beat web admin >>"$LOG" 2>&1 || fail "démarrage"

# 6. Contrôle de santé, 90 s max
healthy=""
for _ in $(seq 1 18); do
  if curl -fsS -m 5 -o /dev/null http://127.0.0.1:10202/health \
    && curl -fsS -m 5 -o /dev/null http://127.0.0.1:10200/ \
    && curl -fsS -m 5 -o /dev/null http://127.0.0.1:10201/login; then
    healthy=1; break
  fi
  sleep 5
done
[[ -n "$healthy" ]] || fail "contrôle de santé"

# 7. Bascule et ménage
[[ -n "$previous" && "$previous" != "$tag" ]] && ln -sfn "$RELEASES/$previous" "$OMEO_ROOT/previous"
ln -sfn "$dir" "$OMEO_ROOT/current"
rm -f "$STATE/$tag.failed"; date -u +%FT%TZ > "$STATE/$tag.ok"

keep="$(basename "$(readlink "$OMEO_ROOT/current")") $(basename "$(readlink "$OMEO_ROOT/previous" 2>/dev/null)" 2>/dev/null || true)"
for old in $(find "$RELEASES" -mindepth 1 -maxdepth 1 -printf '%f\n' | sort -V | head -n -3); do
  [[ " $keep " == *" $old "* ]] && continue
  git -C "$REPO" worktree remove --force "$RELEASES/$old" || true
  docker image rm "omeo-api:$old" "omeo-web:$old" "omeo-admin:$old" >/dev/null 2>&1 || true
done
find "$BACKUPS" -name 'pre_*.dump' -mtime +14 -delete

log "$tag en ligne"
notify "✅ Omeo : $tag en ligne"
