# Protection contre la force brute

État des défenses de l'API contre les attaques par force brute (mots de passe, double authentification, jetons envoyés par email), failles connues et correctifs prévus.

Audit du 10/12/2026. Code concerné : [throttles.py](../../api/apps/core/throttles.py), [lockout.py](../../api/apps/accounts/lockout.py), [mfa.py](../../api/apps/accounts/mfa.py), [one_time_tokens.py](../../api/apps/accounts/one_time_tokens.py), [accounts/api/views.py](../../api/apps/accounts/api/views.py).

## Synthèse

| Cible | Format | Protection | Attaquable ? |
|---|---|---|---|
| Mot de passe | 10 caractères min., complexité, liste noire | Limite par IP, par compte, blocage progressif | Non |
| Code TOTP (staff) | 6 chiffres, ±30 s | Limite par IP et par utilisateur, blocage progressif dédié, jeton à usage unique | Non (F1 corrigée) |
| Codes de secours (staff) | 10 caractères, alphabet de 31 (~50 bits) | Mêmes limites que le TOTP | Non |
| Jetons email (vérification, réinitialisation, changement d'email, suppression) | `token_urlsafe(32)`, 256 bits | Limite par IP, hachés, usage unique, expiration | Non |

## Défenses en place

### Trois niveaux de défense sur la connexion

1. **Par IP** (`AuthIpThrottle`) : 5 essais par minute sur `/auth/login`, `/auth/password/forgot`, `/auth/password/reset`, `/auth/mfa/verify`, `/auth/verify-email` et la vérification des codes d'invitation.
2. **Par compte visé** (`AuthAccountThrottle`) : 5 essais par minute pour un même email, quelle que soit l'IP. Freine le bourrage d'identifiants réparti sur plusieurs IP.
3. **Blocage progressif** (`lockout.py`) : au-delà de 5 échecs consécutifs sur un compte, chaque nouvel essai est bloqué pendant 30 s, puis 60 s, puis 120 s, et ainsi de suite jusqu'à 15 min. Le compteur dure 24 h. Une connexion réussie le remet à zéro. La clé Redis est une empreinte SHA-256 de l'email : aucune adresse n'est stockée en clair.

Les autres limites : inscription 10 par heure et par IP, formulaires publics 5 par heure et par IP (plus captcha Turnstile).

### Double authentification (staff)

- Secret TOTP chiffré en base, codes comparés en temps constant (`secrets.compare_digest`).
- Anti-rejeu : un code déjà utilisé (`last_used_step`) est refusé.
- 10 codes de secours hachés (Argon2), à usage unique.
- `mfa_token` signé, valable 5 min, utilisable seulement sur `/auth/mfa/verify`.

### Jetons envoyés par email

Ce sont des liens, pas des codes courts. Ils sont générés avec 256 bits d'aléa, stockés hachés (SHA-256) et à usage unique. L'émission d'un nouveau jeton invalide les précédents du même usage. Durées de validité : 1 h pour la réinitialisation, 24 h pour le changement d'email et la suppression, 7 jours pour la vérification. La force brute est impossible.

## Failles connues

### F1. Le code TOTP pouvait être deviné (corrigée)

**Condition** : l'attaquant connaît le mot de passe d'un compte staff.

**Cause** :
- `AuthAccountThrottle` compte les essais par valeur de `mfa_token`, pas par utilisateur. Chaque connexion produit un jeton différent, donc un nouveau compteur de 5 essais.
- Une connexion réussie remet le blocage progressif à zéro, et aucun blocage ne compte les codes ratés.
- Le `mfa_token` est réutilisable pendant ses 5 minutes de validité.
- La limite de nginx (10 requêtes par minute et par IP) ne suffit pas : derrière Cloudflare, chaque IP compte séparément, et un attaquant qui dispose de nombreuses IP la contourne.

**Scénario** :
- 5 connexions par minute donnent jusqu'à environ 25 jetons valides en même temps.
- Avec 5 essais par minute et par jeton, en changeant d'IP, l'attaquant teste environ 125 codes par minute.
- 3 codes sont acceptés à chaque instant (fenêtre ±1). Cela donne environ 40 % de chances de réussir en 24 h.

### F2. IP du client falsifiable si l'API est joignable sans nginx (gravité faible, à vérifier au déploiement)

L'API prend l'IP du client dans l'en-tête `X-Forwarded-For` (`TRUSTED_PROXY_COUNT=1`). Elle n'est fiable que si **tout** le trafic passe par nginx.

En production, c'est le cas (voir [deploy/nginx](../../deploy/nginx/README.md)) :
- Tout le trafic public arrive par Cloudflare, puis par nginx en HTTPS sur `api.my-omeo.app`.
- nginx lit l'IP réelle dans `CF-Connecting-IP`, en ne faisant confiance qu'aux IP de Cloudflare.
- nginx **remplace** `X-Forwarded-For` par cette IP réelle (`snippets/omeo-proxy.conf`) : le client ne peut pas y glisser une fausse adresse.
- Les conteneurs ne publient leurs ports que sur `127.0.0.1`. Un accès direct par l'IP du serveur, ou avec un nom d'hôte inconnu, est coupé (`444`).
- nginx ajoute sa propre limite : 10 requêtes par minute et par IP sur `/api/v1/auth/*`, 20 requêtes par seconde sur le reste de l'API.

Il reste un risque : `compose.yml` publie `8000:8000` sur toutes les interfaces. Ce fichier sert au développement, mais un déploiement qui le reprendrait tel quel rendrait l'API joignable directement. Docker ouvre alors le port **même si le pare-feu de l'hôte (ufw) le bloque**. Dans ce cas, un attaquant pourrait inventer son IP à chaque requête, contourner toutes les limites par IP et essayer un même mot de passe sur beaucoup de comptes (« password spraying »).

### F3. Compteur d'échecs non atomique (gravité faible)

`lockout.record_failure` lit le compteur puis le réécrit. Des requêtes envoyées en parallèle peuvent sous-compter les échecs. La limite par IP et celle par compte compensent.

### F4. Code redemandé avant une action sensible limité par IP seulement (gravité faible)

`MfaStepUpView` (le code de double authentification redemandé avant une action sensible) n'a que `AuthIpThrottle`. L'utilisateur est déjà connecté, donc le risque est faible. En revanche, chaque code de secours testé coûte jusqu'à 10 vérifications Argon2, ce qui consomme beaucoup de calcul côté serveur.

### Risque accepté : blocage malveillant

N'importe qui peut bloquer le compte d'une victime jusqu'à 15 min en ratant volontairement ses connexions. C'est le compromis habituel du blocage progressif, il est accepté.

## Correctifs prévus

| # | Correctif | Faille |
|---|---|---|
| 1 | ✅ Fait. Les essais de code sont comptés par **utilisateur** : `AuthAccountThrottle` lit l'identifiant contenu dans le `mfa_token` au lieu du jeton brut. | F1 |
| 2 | ✅ Fait. **Blocage progressif dédié aux codes ratés** (`lockout`, scope `mfa`, clé `mfa-fail:<empreinte de l'id>`), qu'une connexion réussie ne remet pas à zéro. Il s'applique à `/auth/mfa/verify` et au code redemandé avant une action sensible. | F1, F4 |
| 3 | ✅ Fait. Le `mfa_token` est **à usage unique** : il porte un identifiant (`jti`) marqué comme utilisé dans Redis (`cache.add`, opération atomique) après une vérification **réussie**. Un code raté ne consomme pas le jeton, pour qu'une faute de frappe n'oblige pas à ressaisir le mot de passe : le blocage par utilisateur suffit contre la force brute. | F1 |
| 4 | ✅ Fait en dev. Publier les ports de `compose.yml` sur `127.0.0.1` seulement. Après chaque déploiement, vérifier depuis l'extérieur que les ports 10200 à 10213 ne répondent pas. | F2 |
| 5 | ✅ Fait. Compter les échecs avec `cache.add` et `cache.incr` (opérations atomiques de Redis). | F3 |
| 6 | ✅ Fait. `AuthUserThrottle` (5/min par utilisateur connecté) sur le code redemandé avant une action sensible. | F4 |

Effet : les correctifs 1 à 3 font tomber la probabilité de deviner un code TOTP à moins de 1 % par an.

## Tests

Dans `api/apps/accounts/tests/test_auth.py` (`TestStaffMfa`) :

- `test_throttle_counts_per_user_not_per_token` : plusieurs `mfa_token` du même utilisateur partagent le même compteur d'essais.
- `test_failed_codes_trigger_lockout` : après 5 codes ratés, même le bon code est refusé (429).
- `test_code_lockout_survives_new_login` : le blocage tient après une nouvelle connexion réussie.
- `test_step_up_subject_to_lockout` : le code redemandé avant une action sensible est soumis au blocage.
- `test_mfa_token_single_use` : un `mfa_token` déjà utilisé est refusé.
- `test_failed_code_keeps_token_usable` : un code raté ne consomme pas le jeton.

- `test_parallel_failures_all_counted` : des échecs envoyés en parallèle sont tous comptés.
- `test_step_up_throttled_per_user` : le step-up est limité par utilisateur.
