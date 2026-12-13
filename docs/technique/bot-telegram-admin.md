# Bot Telegram d'administration

Le bot prévient l'équipe d'administration sur Telegram de trois choses :

1. Les actions sensibles qui attendent un modérateur.
2. Les tentatives d'intrusion détectées sur le site et l'API.
3. Le rapport financier quotidien, envoyé à 23 h UTC.

État : proposition, rien n'est encore construit. Les décisions à prendre sont listées à la fin.

## Architecture

- **Nouvelle app `apps/alerts`**
  - Modèle `AdminAlert` : file d'envoi avec le type, la gravité, la clé de dédoublonnage, le contenu, l'état d'envoi et le nombre d'essais.
  - Tâche Celery `send_alert` : appelle l'API Bot de Telegram en `parse_mode=HTML` avec un échappement strict. Les envois en échec sont relancés avec un délai croissant (backoff).
- **Déclenchement** : par signaux `post_save` ou `transaction.on_commit` aux points métier. L'envoi ne se fait jamais dans la requête utilisateur, donc une panne de Telegram ne bloque rien.
- **Sécurité**
  - Le token est dans `.env` (`TELEGRAM_BOT_TOKEN`). Seuls les `chat_id` inscrits dans `TELEGRAM_CHAT_IDS` reçoivent les messages.
  - Le bot ne fait qu'envoyer et ne reçoit aucune commande, il n'offre donc aucune surface d'attaque.
  - Aucune donnée personnelle en clair : email masqué (`j***@gmail.com`) et identifiant court. Le détail se consulte dans l'admin.
- **Anti-spam**
  - Chaque alerte a une clé de dédoublonnage.
  - Les événements de sécurité sont regroupés par fenêtre de 5 min (par exemple : « 47 échecs de connexion depuis 3 IP »).
  - Les alertes de faible priorité (🟡) partent dans un résumé envoyé toutes les heures.

### Format d'un message

```
🟠 Remboursement à approuver
━━━━━━━━━━━━
Demandé par : Alice (finance)
Montant : 9,99 USD · Google Play
Utilisateur : j***@gmail.com
Motif : « double prélèvement »
Expire : 15/12 00:15 UTC

À faire :
1. Vérifier le paiement d'origine
2. Approuver ou refuser avec un motif

🔗 https://admin.my-omeo.app/approvals/<id>
```

Gravités : 🔴 critique ou haute · 🟠 moyenne · 🟡 faible.

## 1. Actions à modérer

| Module | Événement | Lien admin | Gravité |
|---|---|---|---|
| core | Nouvelle `ApprovalRequest` : remboursement, plan, quota, publication de contenu, campagne, réglages nutrition | `/approvals` | 🔴 si finance, 🟠 sinon |
| core | Approbation qui expire dans moins de 24 h | `/approvals` | 🟠 |
| blog | Commentaire `PENDING` bloqué par le filtre | `/moderation` | 🟡 |
| blog | Sujet passé en `REVIEW` : brouillon à relire avant la publication du mardi | `/blog-topics` | 🟠 |
| meals | `AnalysisFeedback` `NEW` : plat ou aliment manquant, quantités fausses | `/feedback/<id>` | 🟡 |
| support | Nouveau ticket | `/support/<id>` | 🟠 |
| support | Ticket de priorité `HIGH`, ou sans réponse depuis plus de 24 h | `/support/<id>` | 🔴 |
| support | Demande de suppression de compte ou d'export de données (RGPD) | `/support/<id>` | 🟠 |
| billing | Webhook en échec : paiement non rattaché ou abonnement incohérent | `/billing` | 🔴 |

## 2. Tentatives d'intrusion

Les sources de détection existent presque toutes déjà (voir [securite-force-brute.md](securite-force-brute.md)).

| Détection | Source | Gravité |
|---|---|---|
| Échecs MFA sur un compte staff | `mfa.py` | 🔴 |
| Connexion staff depuis une IP ou un pays jamais vus | login | 🔴 |
| Blocage progressif déclenché | `lockout.py` | 🟠, 🔴 si le compte est staff |
| Bourrage d'identifiants : une IP vise beaucoup d'emails différents | throttles | 🔴 |
| Rafales de réponses 429 sur `/auth/*` | `AuthIpThrottle` | 🟠 |
| Réponses 403 répétées sur `/admin-api` | permissions | 🔴 |
| Webhook à signature invalide | billing | 🔴 |
| Scan de chemins (`/.env`, `/wp-admin`, `.git`…) | middleware 404 (à créer) | 🟡 |
| Échecs Turnstile en masse | formulaires publics | 🟡 |

Chaque alerte indique la gravité, l'IP, le pays, l'ampleur de l'attaque et les actions à faire. Exemple :

1. Bloquer l'IP dans Cloudflare (WAF → IP Access Rules).
2. Consulter le journal `/audit`.
3. Si un compte staff est visé, réinitialiser son MFA.

## 3. Rapport financier quotidien

La tâche beat tourne à 23 h 00 (`crontab(hour=23, minute=0)`). Le fuseau de Celery est déjà UTC, donc 23 h UTC = 23 h GMT.

```
📊 Rapport financier · 13/12/2026
━━━━━━━━━━━━
💰 Encaissé : 412,30 USD (▲ 12 % vs J-7)
   Google Play 250,10 · App Store 140,20 · Web 22,00
↩️ Remboursé : 9,99 USD (1)
❌ Paiements échoués : 3

👥 Abonnements
   Nouveaux : 18 · Essais démarrés : 41
   Essai → payant : 7 (17 %)
   Résiliés : 4 · Expirés : 2 · En grâce : 5
   Actifs : 1 284 (net +12)

📈 Mois en cours : 6 870 USD · MRR estimé ≈ 7 450 USD
🎟️ Codes promo utilisés : 6
```

- Les montants sont regroupés par devise et ne sont jamais convertis sans un taux fiable.
- Le rapport part aussi les jours sans activité : sa réception confirme que le bot fonctionne.
- Données : `Payment`, `Refund`, `Subscription`, `Trial`, `PromoRedemption`.

## Ordre de construction

1. File d'envoi et client Telegram.
2. Rapport financier.
3. Alertes de modération.
4. Alertes de sécurité.

## Décisions à prendre

1. **Destinataires** : un seul chat, ou un groupe Telegram avec un sujet par volet (Modération, Sécurité, Finance) ? Recommandation : le groupe à sujets.
2. **Boutons d'action dans Telegram** : déconseillés. Une approbation doit passer par l'admin, protégée par MFA.
3. **Langue des messages** : français uniquement.
