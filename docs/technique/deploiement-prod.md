# Déploiement en production

> État du VPS relevé le 2026-12-11, mis à jour le 2026-12-29 (`deployci@195.26.244.215`, clé `muntur_deployci_vps`). Plan de mise en prod et de CD par tag.
>
> **Point au 2026-12-29** : serveur prêt (dossiers, secrets, nginx, certificat, unités systemd), mais **aucun tag `-stable` n'a été posé** : rien ne tourne, `api.my-omeo.app` répond 502 via Cloudflare.

## 1. État du serveur

| Élément | Constat | Impact |
|---|---|---|
| Machine | Contabo, 6 vCPU, 15 Go RAM (7,7 Go dispo), 391 Go disque (53 %), **pas de swap** | Suffisant ; ajouter 4 Go de swap (builds Next) |
| OS | **Ubuntu 20.04** (support standard fini), noyau 5.4, 104 paquets à jour en attente, `unattended-upgrades` inactif | Risque sécu ; migration 22.04/24.04 à planifier hors Omeo |
| Docker | 28.1.1, compose v2.33.1 | OK |
| nginx (hôte) | ✅ **1.28.0** (nginx.org) depuis le 2026-12-11, sites kams-bejwelry, steps-technologies, vaultian inchangés ; sauvegarde `/root/nginx-backup-*.tgz` | Avertissements `listen … http2` obsolète (sites voisins), sans effet |
| Certificats | certbot (snap), renouvellement auto actif ; ✅ `my-omeo.app` présent | OK |
| DNS | `my-omeo.app`, `api.`, `admin.` résolvent via Cloudflare (proxy) ; `staging.` existe aussi, inutile ici | Vérifier que l'origine pointe sur 195.26.244.215 |
| Pare-feu | ✅ `vps-firewall.service` (voir § 2 bis) ; ✅ fail2ban actif depuis le 2026-12-29 (§ 2 ter) | Bases, Redis, outils internes fermés depuis Internet |
| SSH | ✅ durci le 2026-12-29 : clés uniquement, root par clé seulement (`/etc/ssh/sshd_config.d/10-durcissement.conf`, sauvegarde `/root/sshd_config.backup-20261229`) | Ajouter une clé à `authorized_keys` avant de donner un accès |
| Voisins | ~35 conteneurs (Coolify, muntur, findlove, nextcloud, grafana…) | Ports pris : 3000, 8000, 80/443 (nginx hôte), 447, 5432… |
| `~/omeo` | Ancien clone HTTPS figé au 2026-11-15 (`6e75cc7`), inutilisé | À supprimer |
| `/srv/omeo` | ✅ créé le 2026-12-19 : `repo/` (clone nu par la clé de déploiement, à `ba0d73b`), `bin/` (probe, deploy, lib), `backups/`, `releases/` et `state/` vides | Prêt |
| Swap | ✅ 16 Go (`/swapfile`, dans `/etc/fstab`), `vm.swappiness=10` (`/etc/sysctl.d/99-swap.conf`), depuis le 2026-12-29 | OK |

## 2. Prérequis avant la première mise en prod

Bloquants :
1. ✅ **nginx 1.28** (dépôt nginx.org). Piège rencontré : le paquet remplace `nginx.conf` (qui n'inclut plus `sites-enabled`) ; on remet celui de la sauvegarde.
2. ✅ **Pare-feu** (§ 2 bis).
3. ✅ **`compose.prod.yml`** : images `target: prod`, secrets dans `/etc/omeo/{api,web,admin,db,minio}.env`, ports sur `127.0.0.1` uniquement (10200 web, 10201 admin, 10202 api, 10203 médias), aucun port pour Postgres/Redis, `restart: unless-stopped`, limites mémoire, healthchecks, journaux plafonnés.
4. ✅ **Secrets** dans `/etc/omeo/` (remplis le 2026-12-28 : api, web, admin, db, minio, deploy, `media-url-secret.prod`, `allowed_signers`) (600, propriétaire `deployci`) : `.env` prod, Chariow, stores, OpenRouter, email, `MEDIA_URL_SECRET`, jeton Cloudflare.
5. ✅ **Clé de déploiement GitHub** en lecture seule sur `Rogg99/omeo`, dédiée au VPS.

Recommandés (même passage) : ✅ swap (16 Go), ✅ fail2ban sur sshd, ✅ `PasswordAuthentication no` et `PermitRootLogin prohibit-password`, plus `MaxAuthTries 4`, `LoginGraceTime 30`, `X11Forwarding no`. Le fichier `sshd_config.d` est inclus en tête de `sshd_config`, donc ses valeurs l'emportent sur le `PermitRootLogin yes` resté plus bas, `unattended-upgrades` sécurité seulement.

## 2 bis. Pare-feu (en place depuis le 2026-12-11)

Script `/usr/local/sbin/vps-firewall.sh apply|flush`, lancé au démarrage par `vps-firewall.service` (après Docker). Ne filtre que `eth0` : le trafic local et entre conteneurs n'est pas touché.

| Ouvert depuis Internet | Usage |
|---|---|
| 22, 80, 443 | SSH, nginx de l'hôte |
| 25, 465, 587, 993 | Mail (vaultian / Stalwart) |
| 447, 10023, 10030 | Muntur (nginx_ssl, API) |
| 8000, 6001-6002 | Coolify |

Tout le reste est fermé, notamment : Postgres (5422, 5427, 5432, 10032, 20032, 54132), Redis (6327, 6372), Elasticsearch 9202, Kibana 5622, Ollama 11444 et 32768, node_exporter 9100, blackbox 9115, ClamAV UI 28082, runserver Django 10040/10050, code-server 8800, Streamlit 8501, Grafana 3000, Nextcloud 18087, vaultian 8444. Accès par tunnel SSH (`ssh -L 3000:127.0.0.1:3000 deployci@…`).

Ouvrir un port : l'ajouter à `HOST_TCP` (service de l'hôte) ou `DOCKER_TCP` (port publié par Docker) dans le script, puis `sudo systemctl restart vps-firewall`.

**Ports Omeo** : 10200-10203 sur `127.0.0.1`, libres sur le VPS, non ouverts au pare-feu (nginx seul y accède).

## 2 ter. fail2ban (actif depuis le 2026-12-29)

Le service était en échec depuis le 2026-10-19 : fail2ban 0.11.1 (Ubuntu 20.04) plante sous Python 3.12, devenu le `python3` par défaut du serveur (`collections.MutableMapping` supprimé). On ne touche pas à l'alternative `python3`, que d'autres services utilisent peut-être : la surcharge `/etc/systemd/system/fail2ban.service.d/python38.conf` lance le serveur et le client avec `/usr/bin/python3.8`.

`/etc/fail2ban/jail.local` : prison `sshd` en mode `aggressive`, 5 échecs en 10 min, bannissement d'1 h qui s'allonge à chaque récidive, jusqu'à une semaine. Le pare-feu (`vps-firewall`) ne vide que ses propres chaînes, les bannissements restent en place quand on le redémarre.

À la main, toujours passer par Python 3.8 : `sudo python3.8 /usr/bin/fail2ban-client status sshd`.

## 3. Disposition sur le serveur

Tout tourne sous `deployci` (créé pour les déploiements : groupes docker et sudo). Le timer systemd s'exécute en `User=deployci`.

```
/srv/omeo/
  repo/                  clone nu (git fetch --tags)
  releases/v1.2.0-stable/ worktree du tag
  current -> releases/v1.2.0-stable
  previous -> releases/v1.1.3-stable
  backups/               pg_dump avant chaque migration (14 jours)
  deploy.log
/etc/omeo/prod.env
```

Un seul projet compose : `omeo-prod`. Pas de staging sur ce serveur : la recette se fait en local avant de poser le tag.

## 4. CD par tag `vX.Y.Z-stable`

### Principe : le VPS tire, GitHub ne pousse pas

Un timer systemd (`omeo-deploy.timer`, toutes les 2 min) lance `deploy/cd/probe.sh` :

1. `git ls-remote --tags` ; ne retient que les tags `^v[0-9]+\.[0-9]+\.[0-9]+-stable$`.
2. Ignore les tags déjà déployés ou déjà en échec (`/srv/omeo/state/`).
3. **Contrôles d'acceptation** :
   - le tag est signé par une clé autorisée (`git verify-tag` avec `gpg.ssh.allowedSignersFile`) ;
   - le commit est un ancêtre de `origin/main` ;
   - la CI est au vert sur ce commit (`GET /repos/…/commits/<sha>/check-runs`, jeton GitHub en lecture seule) ;
   - le tag est plus récent que la version en place (pas de retour arrière involontaire).
4. Verrou `flock` : un seul déploiement à la fois.
5. Lance `deploy/cd/deploy.sh <tag>`.

Aucune clé SSH du serveur n'est stockée dans GitHub ; le VPS n'a besoin que d'un accès en lecture au dépôt.

### `deploy.sh <tag>`

1. `git worktree add releases/<tag> <tag>`.
2. `docker compose -f compose.prod.yml build` (images taguées `omeo-api:<tag>` etc., le service courant tourne toujours).
3. `pg_dump -Fc` vers `backups/pre_<tag>_<date>.dump` ; échec = arrêt.
4. `docker compose run --rm api python manage.py migrate --noinput` (migrations **rétrocompatibles** obligatoires : ajout d'abord, suppression à la version suivante).
5. `collectstatic`, puis `up -d` des services api, worker, beat, web, admin.
6. **Contrôle de santé** (90 s max) : `/health/` de l'API, page d'accueil du site, page de connexion de l'admin, via nginx en local (`curl --resolve`).
7. Succès : `current` → nouveau tag, `previous` → ancien ; nettoyage des releases au-delà de 3 et `docker image prune` des tags non utilisés.
8. Échec : **retour arrière automatique** vers `previous` (`up -d` des anciennes images). Si une migration a déjà tourné et casse l'ancienne version, restauration du dump uniquement à la main (jamais automatique).
9. Notification (Telegram, déjà utilisé sur ce serveur par `et_watch.sh`, ou email) : succès, échec, retour arrière.

### Côté développeur

```bash
git tag -s v1.2.0-stable -m "…"  && git push origin v1.2.0-stable  # → prod
```

Retour arrière manuel : `/srv/omeo/current/deploy/cd/deploy.sh v1.1.3-stable --force`.

### CI à ajouter

Un workflow `release.yml` sur `push: tags: ['v*']` qui rejoue lint, tests et build Docker de l'API, du site et de l'admin. Le probe attend ce résultat avant de déployer.

## 5. Données et exploitation

- **Sauvegardes** : `pg_dump` quotidien hors déploiement, copie hors du VPS (bucket S3 ou Nextcloud distant), test de restauration mensuel.
- **MinIO / médias** : volume dédié, inclus dans la sauvegarde distante.
- **Supervision** : `blackbox_exporter` et grafana sont déjà présents, ajouter les sondes `my-omeo.app` et `api.my-omeo.app` ; alerte si un certificat expire sous 15 jours.
- **Journaux** : `logging: json-file` avec `max-size: 10m`, `max-file: 3` (sinon le disque se remplit).

## 6. Ordre de mise en œuvre

| # | Étape | Qui |
|---|---|---|
| 1 | ✅ Pare-feu, ✅ fail2ban, ✅ swap, ✅ durcissement SSH | VPS (sudo) |
| 2 | ✅ nginx.org 1.28, reprise des 3 sites existants | VPS (sudo) |
| 3 | ✅ `compose.prod.yml`, `deploy/cd/{probe,deploy}.sh`, unités systemd, `release.yml` | dépôt |
| 4 | ✅ `/srv/omeo` (propriétaire `deployci`), clé de déploiement, secrets `/etc/omeo` | VPS |
| 5 | ✅ `install.sh` nginx Omeo + certificat `*.my-omeo.app` | VPS |
| 6 | Recette complète en local (`compose.prod.yml`) sur le commit à livrer | dev |
| 7 | Tag `v1.0.0-stable` → prod (déploiement manuel surveillé), puis activation du timer (installé, pas encore lancé) | tous |
