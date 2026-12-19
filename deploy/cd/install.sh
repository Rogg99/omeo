#!/usr/bin/env bash
# Installe ou met à jour le CD Omeo sur le VPS. À lancer en deployci (sudo pour systemd), depuis une copie du dépôt :
#   sudo -v && deploy/cd/install.sh
# Les scripts sont copiés dans /srv/omeo/bin : une modification de main ne change jamais le déployeur
# tant que ce script n'est pas relancé à la main.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
. "$here/lib.sh"

for cmd in git docker jq curl flock; do command -v "$cmd" >/dev/null || die "$cmd introuvable"; done

sudo install -d -o deployci -g deployci -m 750 "$OMEO_ROOT" "$OMEO_ROOT/bin" "$RELEASES" "$STATE" "$BACKUPS"
sudo install -d -o deployci -g deployci -m 700 "$OMEO_SECRETS"
install -m 750 "$here/lib.sh" "$here/probe.sh" "$here/deploy.sh" "$OMEO_ROOT/bin/"

if [[ ! -d "$REPO" ]]; then
  # Clé de déploiement en lecture seule (~/.ssh/omeo_deploy_ro), alias github-omeo dans ~/.ssh/config
  git clone --bare "git@github-omeo:$GITHUB_REPO.git" "$REPO"
  git -C "$REPO" config remote.origin.fetch '+refs/heads/main:refs/heads/main'
fi

missing=()
for f in api.env web.env admin.env db.env minio.env deploy.env allowed_signers; do
  [[ -s "$OMEO_SECRETS/$f" ]] || missing+=("$f")
done

sudo install -m 644 "$here/systemd/omeo-deploy.service" "$here/systemd/omeo-deploy.timer" /etc/systemd/system/
sudo systemctl daemon-reload

if ((${#missing[@]})); then
  echo "Installé, timer NON activé : il manque dans $OMEO_SECRETS : ${missing[*]}"
else
  echo "Installé. Premier déploiement surveillé : $OMEO_ROOT/bin/deploy.sh vX.Y.Z-stable --force"
  echo "Puis activer le timer : sudo systemctl enable --now omeo-deploy.timer"
fi
