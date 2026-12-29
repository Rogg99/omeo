"""
Textes des messages du moteur, en français et en anglais (les autres langues retombent sur l'anglais).

Chaque texte peut être remplacé ou traduit dans l'admin par le réglage `marketing.messages.<code>` :
`{"title": {"fr": "…", "ar": "…"}, "body": {...}}`. L'admin fait foi ; ces valeurs ne sont que le défaut.
Paramètres disponibles : `%(first_name)s`, et ceux propres à chaque message.
"""

from __future__ import annotations

from typing import Final

Text = dict[str, str]

MESSAGES: Final[dict[str, dict[str, Text]]] = {
    # ── Cycle de vie (§ 4)
    "first_scan_nudge": {
        "title": {"fr": "%(first_name)s, ton premier scan t'attend", "en": "%(first_name)s, your first scan awaits"},
        "body": {
            "fr": "Photographie ton prochain repas : Omeo reconnaît tes plats et s'occupe du reste.",
            "en": "Snap your next meal: Omeo recognizes your dishes and does the rest.",
        },
    },
    "trial_recap": {
        "title": {"fr": "Tes 2 premiers jours avec Omeo", "en": "Your first 2 days with Omeo"},
        "body": {
            "fr": "%(meals)s repas suivis, série de %(streak)s jours. Regarde ton bilan avant la fin de l'essai.",
            "en": "%(meals)s meals tracked, %(streak)s-day streak. See your recap before your trial ends.",
        },
    },
    "progress_locked": {
        "title": {"fr": "Ta courbe sur 30 jours t'attend", "en": "Your 30-day trend is waiting"},
        "body": {
            "fr": "Tu as 7 jours de données : Omeo Plus te montre où tu vas sur 30 jours, 90 jours et un an.",
            "en": "You have 7 days of data: Omeo Plus shows where you're heading over 30, 90 days and a year.",
        },
    },
    "weekly_anchor": {
        "title": {"fr": "Une semaine déjà !", "en": "One week already!"},
        "body": {
            "fr": "Ton premier résumé de la semaine est prêt. Bravo pour ta régularité.",
            "en": "Your first weekly summary is ready. Well done for keeping it up.",
        },
    },
    "referral_invite": {
        "title": {"fr": "Invite un ami, gagne 7 jours de Plus", "en": "Invite a friend, get 7 days of Plus"},
        "body": {
            "fr": "Partage ton code sur WhatsApp : ton ami a 7 jours d'essai, toi 7 jours de Plus.",
            "en": "Share your code on WhatsApp: your friend gets a 7-day trial, you get 7 days of Plus.",
        },
    },
    "month_recap": {
        "title": {"fr": "Ton premier mois avec Omeo", "en": "Your first month with Omeo"},
        "body": {
            "fr": "%(days)s jours suivis ce mois-ci. Un programme pour aller plus loin ?",
            "en": "%(days)s days tracked this month. Ready for a program to go further?",
        },
    },
    "inactive_5": {
        "title": {"fr": "On garde ta place au chaud", "en": "We kept your seat warm"},
        "body": {
            "fr": "Une recette de saison et un défi facile t'attendent. Un seul repas suffit pour repartir.",
            "en": "A seasonal recipe and an easy challenge are waiting. One meal is enough to restart.",
        },
    },
    "inactive_21": {
        "title": {"fr": "Du nouveau dans Omeo", "en": "What's new in Omeo"},
        "body": {
            "fr": "Omeo reconnaît encore mieux tes plats. Reviens essayer, on t'offre 3 jours de Plus.",
            "en": "Omeo recognizes your dishes even better. Come back and try: 3 days of Plus on us.",
        },
    },
    "winback_30": {
        "title": {"fr": "Reviens dans Omeo Plus", "en": "Come back to Omeo Plus"},
        "body": {
            "fr": "Ton premier mois de retour est à -50 %% avec le code %(code)s. Tes données t'attendent.",
            "en": "Your first month back is 50%% off with code %(code)s. Your data is waiting.",
        },
    },
    "winback_90": {
        "title": {"fr": "Omeo a bien changé", "en": "Omeo has changed a lot"},
        "body": {
            "fr": "Découvre les nouveautés des derniers mois. Tes données sont toujours là.",
            "en": "See what's new in recent months. Your data is still here.",
        },
    },
    "anniversary": {
        "title": {"fr": "Joyeux anniversaire Omeo, %(first_name)s !", "en": "Happy Omeo anniversary, %(first_name)s!"},
        "body": {
            "fr": "%(years)s an(s) ensemble. Ton bilan de l'année est prêt à partager.",
            "en": "%(years)s year(s) together. Your year in review is ready to share.",
        },
    },
    # ── Moments qui marquent (§ 4.1)
    "surprise": {
        "title": {"fr": "Une surprise pour toi 🎁", "en": "A surprise for you 🎁"},
        "body": {
            "fr": "Tu as été régulier ces dernières semaines : %(days)s jours de Plus t'ont été offerts.",
            "en": "You've been consistent these past weeks: here are %(days)s days of Plus on us.",
        },
    },
    "seniority": {
        "title": {"fr": "%(months)s mois avec Omeo Plus", "en": "%(months)s months with Omeo Plus"},
        "body": {
            "fr": "Merci de ta fidélité. Ton badge d'ancienneté t'attend dans tes récompenses.",
            "en": "Thank you for your loyalty. Your seniority badge is waiting in your rewards.",
        },
    },
    "weekly_card": {
        "title": {"fr": "Ta carte de la semaine est prête", "en": "Your weekly card is ready"},
        "body": {
            "fr": "Ton plat de la semaine, ta meilleure journée, ta série : à partager sur WhatsApp.",
            "en": "Your dish of the week, your best day, your streak: ready to share on WhatsApp.",
        },
    },
    # ── Prévention du départ (§ 4.2)
    "value_reminder": {
        "title": {"fr": "Ce mois-ci avec Omeo Plus", "en": "This month with Omeo Plus"},
        "body": {
            "fr": "%(analyses)s analyses et %(days)s jours suivis. Un programme adapté pour la suite ?",
            "en": "%(analyses)s analyses and %(days)s days tracked. A tailored program for what's next?",
        },
    },
    "scan_help": {
        "title": {"fr": "On t'aide à mieux scanner", "en": "Let's improve your scans"},
        "body": {
            "fr": "Trois astuces de photo, et nos annotateurs vérifient tes plats en priorité.",
            "en": "Three photo tips, and our reviewers check your dishes first.",
        },
    },
    "payment_update": {
        "title": {"fr": "Ton paiement n'est pas passé", "en": "Your payment didn't go through"},
        "body": {
            "fr": "Mets à jour ton moyen de paiement pour garder Omeo Plus sans interruption.",
            "en": "Update your payment method to keep Omeo Plus without interruption.",
        },
    },
    "renewal_reminder": {
        "title": {"fr": "Ton abonnement annuel se renouvelle dans 7 jours", "en": "Your yearly plan renews in 7 days"},
        "body": {
            "fr": "Voici ton bilan de l'année. Tu peux gérer ton abonnement à tout moment.",
            "en": "Here's your year in review. You can manage your subscription anytime.",
        },
    },
    "retention_offer": {
        "title": {"fr": "Une offre avant de partir", "en": "An offer before you go"},
        "body": {
            "fr": "Ton offre est prête dans l'app. Tu restes libre de résilier à tout moment.",
            "en": "Your offer is ready in the app. You remain free to cancel anytime.",
        },
    },
    # ── Temps forts (§ 8)
    "moment_announce": {
        "title": {"fr": "%(title)s arrive", "en": "%(title)s is coming"},
        "body": {
            "fr": "Un défi spécial t'attend dans Omeo. Inscris-toi dès maintenant.",
            "en": "A special challenge awaits in Omeo. Join now.",
        },
    },
    "moment_eve": {
        "title": {"fr": "C'est demain : %(title)s", "en": "Tomorrow: %(title)s"},
        "body": {"fr": "Tout est prêt dans l'app pour bien commencer.", "en": "Everything is ready in the app."},
    },
    "moment_recap": {
        "title": {"fr": "Ton bilan : %(title)s", "en": "Your recap: %(title)s"},
        "body": {
            "fr": "Ta carte souvenir est prête, à partager avec tes proches.",
            "en": "Your keepsake card is ready to share with your loved ones.",
        },
    },
    # ── Annonces
    "release": {
        "title": {"fr": "Nouveau dans Omeo", "en": "New in Omeo"},
        "body": {"fr": "%(notes)s", "en": "%(notes)s"},
    },
    # ── Écoute (M8)
    "survey": {
        "title": {"fr": "Une question rapide", "en": "One quick question"},
        "body": {
            "fr": "De 0 à 10, recommanderais-tu Omeo à un proche ?",
            "en": "From 0 to 10, would you recommend Omeo to a friend?",
        },
    },
}
