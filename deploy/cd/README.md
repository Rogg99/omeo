# CD par tag

Le VPS tire, GitHub ne pousse pas. Toutes les 2 min, `omeo-deploy.timer` lance `probe.sh`, qui déploie le dernier tag `vX.Y.Z-stable` s'il passe tous les contrôles. Plan complet : [docs/technique/deploiement-prod.md](../../docs/technique/deploiement-prod.md).

## Livrer une version

```bash
git tag -s v1.0.0-stable -m "…" && git push origin v1.0.0-stable
```

1. GitHub lance `release.yml` : lint, tests, contrat et builds Docker de l'API, du site et de l'admin.
2. `probe.sh` (sur le VPS) vérifie, dans l'ordre :
   - le tag est signé par une clé de `/etc/omeo/allowed_signers` ;
   - son commit est dans `main` ;
   - le workflow Release a réussi (en cours : il attend ; en échec : le tag est refusé) ;
   - il est plus récent que la version en place.
3. `deploy.sh` : build, `pg_dump`, migrations, redémarrage, contrôle de santé (90 s), bascule de `current`.
   En cas d'échec : retour arrière automatique vers `previous`. La base n'est jamais restaurée automatiquement.

Chaque étape est notifiée sur Telegram et écrite dans `/srv/omeo/deploy.log`.

Un tag refusé ou en échec n'est jamais retenté : corriger, puis poser un nouveau tag (`v1.0.1-stable`).

## Commandes sur le VPS

| Besoin | Commande |
|---|---|
| Suivre | `tail -f /srv/omeo/deploy.log` |
| État du timer | `systemctl list-timers omeo-deploy.timer` |
| Retour arrière manuel | `/srv/omeo/bin/deploy.sh v1.0.0-stable --force` |
| Retenter un tag en échec | `rm /srv/omeo/state/<tag>.failed` |
| Suspendre le CD | `sudo systemctl stop omeo-deploy.timer` |

## Installation (une fois, puis à chaque changement de ces scripts)

Prérequis : `jq` installé ; clé de déploiement GitHub en lecture seule `~/.ssh/omeo_deploy_ro` pour `deployci`, déclarée dans `~/.ssh/config` sous l'alias `github-omeo` (`HostName github.com`, `IdentitiesOnly yes`).

```bash
deploy/cd/install.sh
```

Fichiers à créer dans `/etc/omeo` (600, `deployci`) :

| Fichier | Contenu |
|---|---|
| `api.env`, `web.env`, `admin.env` | Variables de prod de chaque service |
| `db.env` | `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` |
| `minio.env` | `MINIO_ROOT_USER`, `MINIO_ROOT_PASSWORD` |
| `deploy.env` | `GITHUB_TOKEN` (fine-grained, lecture seule : Actions et Contents), `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` |
| `allowed_signers` | `<email> <clé publique SSH>` de chaque personne autorisée à livrer |

Signature des tags côté développeur (une fois) :

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
```
