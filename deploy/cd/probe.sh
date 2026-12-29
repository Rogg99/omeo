#!/usr/bin/env bash
# Lancé toutes les 2 min par omeo-deploy.timer : cherche un nouveau tag vX.Y.Z-stable et le déploie
# s'il passe les contrôles (signature, ancêtre de main, workflow Release au vert, plus récent qu'en place).
set -euo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"

exec 9>"$OMEO_ROOT/.deploy.lock"
flock -n 9 || exit 0   # un déploiement tourne déjà

git -C "$REPO" fetch --quiet --prune --prune-tags --tags origin '+refs/heads/main:refs/heads/main'

latest="$(git -C "$REPO" tag --list 'v*-stable' | grep -E "$TAG_PATTERN" | sort -V | tail -1 || true)"
[[ -n "$latest" ]] || exit 0
[[ -e "$STATE/$latest.ok" || -e "$STATE/$latest.failed" ]] && exit 0

current="$(current_tag)"
if [[ -n "$current" ]] && ! version_gt "$latest" "$current"; then
  exit 0   # jamais de retour arrière involontaire
fi

reject() {
  log "tag $latest refusé : $1"
  echo "$1" > "$STATE/$latest.failed"
  notify "⛔ Omeo : tag $latest refusé ($1)"
  exit 1
}

# Signature SSH vérifiée par ssh-keygen : le git d'Ubuntu 20.04 (2.25) ne connaît pas gpg.format=ssh.
# Le contenu signé est l'objet tag sans son bloc de signature ; le signataire doit être le tagger.
verify_tag_signature() {
  local raw payload signature principal
  raw="$(git -C "$REPO" cat-file tag "$1")" || return 1
  [[ "$raw" == *"-----BEGIN SSH SIGNATURE-----"* ]] || return 1
  payload="${raw%%-----BEGIN SSH SIGNATURE-----*}"
  signature="-----BEGIN SSH SIGNATURE-----${raw#*-----BEGIN SSH SIGNATURE-----}"
  principal="$(sed -n 's/^tagger .*<\([^>]*\)>.*/\1/p;/^$/q' <<<"$raw")"
  [[ -n "$principal" ]] || return 1
  ssh-keygen -Y verify -f "$OMEO_SECRETS/allowed_signers" -I "$principal" -n git \
    -s <(printf '%s\n' "$signature") < <(printf '%s' "$payload") >/dev/null 2>&1
}
verify_tag_signature "$latest" || reject "signature absente ou non autorisée"

sha="$(git -C "$REPO" rev-parse "$latest^{commit}")"
git -C "$REPO" merge-base --is-ancestor "$sha" main || reject "commit absent de main"

# Workflow Release du tag : en cours = on attend le prochain passage ; échec = refus.
[[ -n "${GITHUB_TOKEN:-}" ]] || die "GITHUB_TOKEN manquant dans $OMEO_SECRETS/deploy.env"
runs="$(curl -fsS -m 20 \
  -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$GITHUB_REPO/actions/workflows/release.yml/runs?head_sha=$sha&per_page=5")" \
  || die "API GitHub injoignable"
status="$(jq -r '.workflow_runs[0].status // "absent"' <<<"$runs")"
conclusion="$(jq -r '.workflow_runs[0].conclusion // ""' <<<"$runs")"
case "$status/$conclusion" in
  completed/success) ;;
  completed/*) reject "workflow Release en échec ($conclusion)" ;;
  *) log "tag $latest : workflow Release $status, nouvel essai au prochain passage"; exit 0 ;;
esac

"$(dirname "$(readlink -f "$0")")/deploy.sh" "$latest"
