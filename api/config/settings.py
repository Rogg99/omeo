"""
Réglages Django de l'API Omeo. Toute configuration vient de l'environnement (voir .env.example).

Règle d'architecture : l'API est la SEULE à faire les calculs (objectifs, apports, quotas, points, challenges…).
Les clients (mobile, admin, web) se contentent d'afficher.
"""

from pathlib import Path

import environ
from celery.schedules import crontab
from django.core.exceptions import ImproperlyConfigured

BASE_DIR = Path(__file__).resolve().parent.parent

env = environ.Env(DEBUG=(bool, False))
environ.Env.read_env(BASE_DIR / ".env")

ENV = env("ENV", default="development")  # development | test | staging | production
IS_PRODUCTION = ENV == "production"

SECRET_KEY = env("SECRET_KEY")
DEBUG = env("DEBUG") and not IS_PRODUCTION
# Noms internes toujours admis : healthcheck du conteneur (127.0.0.1) et appels du site par le réseau
# compose (api). Depuis internet, nginx transmet le domaine public, seul listé dans ALLOWED_HOSTS.
_INTERNAL_HOSTS = ["localhost", "127.0.0.1", "api"]
ALLOWED_HOSTS = [*env.list("ALLOWED_HOSTS", default=[]), *_INTERNAL_HOSTS]

DJANGO_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "django.contrib.postgres",
]
THIRD_PARTY_APPS = [
    "rest_framework",
    "corsheaders",
    "drf_spectacular",
]
LOCAL_APPS = [
    "apps.core",  # socle : identifiants, erreurs, idempotence, audit, quatre yeux, événements
    "apps.accounts",  # comptes, profils, consentements, parrainage, équipe
    "apps.nutrition",  # aliments, plats, objectifs, calculs nutritionnels
    "apps.meals",  # repas, analyses IA (OpenRouter), avis d'analyse
    "apps.foodscan",  # moteur de scan des repas : IA guidée par les avis validés
    "apps.activity",  # données santé, activités, poids, exercices, séances
    "apps.programs",  # programmes et challenges
    "apps.gamification",  # points, niveaux, badges, séries
    "apps.content",  # recettes, plantes, prévention, FAQ, légal
    "apps.blog",  # blog : piliers, articles, sources (lecture publique)
    "apps.billing",  # offres, quotas, abonnements, paiements
    "apps.notifications",  # push, centre de notifications, campagnes
    "apps.support",  # tickets de support
    "apps.beta",  # programme bêta : inscriptions des testeurs, validation, envoi de la version
    "apps.alerts",  # bot Telegram d'administration : alertes de modération, de sécurité, rapport financier
    "apps.annotation",  # app d'annotation des scans : invitations, file, avis humains (foodscan)
    "apps.marketing",  # moteur marketing : cycle de vie, rétention, temps forts, studio, partenaires, publicité
]
INSTALLED_APPS = DJANGO_APPS + THIRD_PARTY_APPS + LOCAL_APPS

AUTH_USER_MODEL = "accounts.User"

MIDDLEWARE = [
    "apps.core.middleware.RequestIdMiddleware",
    "django.middleware.security.SecurityMiddleware",
    "apps.core.middleware.SecurityHeadersMiddleware",
    "corsheaders.middleware.CorsMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.locale.LocaleMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
    "apps.core.middleware.MinimumAppVersionMiddleware",
]

ROOT_URLCONF = "config.urls"
APPEND_SLASH = False

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "config.wsgi.application"

DATABASES = {"default": env.db("DATABASE_URL")}
DATABASES["default"]["CONN_MAX_AGE"] = env.int("DB_CONN_MAX_AGE", default=60)
DATABASES["default"]["CONN_HEALTH_CHECKS"] = True
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

CACHES = {
    "default": {
        "BACKEND": "django.core.cache.backends.redis.RedisCache",
        "LOCATION": env("REDIS_URL", default="redis://localhost:6379/0"),
        "KEY_PREFIX": "omeo",
    }
}

# ───────────────────────── Mots de passe ─────────────────────────
PASSWORD_HASHERS = [
    "django.contrib.auth.hashers.Argon2PasswordHasher",
    "django.contrib.auth.hashers.PBKDF2PasswordHasher",  # lecture des anciens hachages seulement
]
AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator", "OPTIONS": {"min_length": 10}},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
    {"NAME": "apps.accounts.validators.PasswordComplexityValidator"},
]

# ───────────────────────── Langues ─────────────────────────
# Code exposé « zh » ; Django utilise « zh-hans » en interne (voir apps/core/i18n.py).
LANGUAGE_CODE = "fr"
LANGUAGES = [
    ("fr", "Français"),
    ("en", "English"),
    ("es", "Español"),
    ("pt", "Português"),
    ("ar", "العربية"),
    ("zh-hans", "简体中文"),
    ("ja", "日本語"),
    ("de", "Deutsch"),
]
LOCALE_PATHS = [BASE_DIR / "locale"]
TIME_ZONE = "UTC"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"

# ───────────────────────── Stockage S3 ─────────────────────────
# Voir apps/core/storage.py.
#   S3_ENDPOINT_URL        : adresse utilisée par l'API pour parler au stockage (réseau interne)
#   S3_PUBLIC_ENDPOINT_URL : adresse vue par les clients ; sert à signer les URL (le Host fait partie de la signature)
S3_ENDPOINT_URL = env("S3_ENDPOINT_URL", default=None)
S3_PUBLIC_ENDPOINT_URL = env("S3_PUBLIC_ENDPOINT_URL", default=S3_ENDPOINT_URL)
S3_REGION = env("S3_REGION", default="us-east-1")
S3_ACCESS_KEY_ID = env("S3_ACCESS_KEY_ID")
S3_SECRET_ACCESS_KEY = env("S3_SECRET_ACCESS_KEY")
S3_PRIVATE_BUCKET = env("S3_PRIVATE_BUCKET", default="omeo-private")
S3_PUBLIC_BUCKET = env("S3_PUBLIC_BUCKET", default="omeo-public")
S3_PUBLIC_BASE_URL = env("S3_PUBLIC_BASE_URL", default=f"{S3_PUBLIC_ENDPOINT_URL}/{S3_PUBLIC_BUCKET}")
# Médias publiés : URL signées et temporaires, vérifiées par nginx (secure_link). Voir apps/core/storage.py.
# Secret vide = URL permanentes (dev uniquement, refusé en production). Même valeur dans la config nginx.
MEDIA_URL_SECRET = env("MEDIA_URL_SECRET", default="")
MEDIA_URL_BASE = env("MEDIA_URL_BASE", default="") or S3_PUBLIC_ENDPOINT_URL or ""
MEDIA_URL_TTL_SECONDS = env.int("MEDIA_URL_TTL_SECONDS", default=6 * 60 * 60)
if IS_PRODUCTION and len(MEDIA_URL_SECRET) < 32:
    raise ImproperlyConfigured("MEDIA_URL_SECRET (32 caractères minimum) est obligatoire en production")
UPLOAD_URL_TTL_SECONDS = 15 * 60
DOWNLOAD_URL_TTL_SECONDS = 60 * 60
UPLOAD_MAX_BYTES = 8 * 1024 * 1024

_s3_common = {
    "access_key": S3_ACCESS_KEY_ID,
    "secret_key": S3_SECRET_ACCESS_KEY,
    "endpoint_url": S3_ENDPOINT_URL,
    "region_name": S3_REGION,
    "signature_version": "s3v4",
    "addressing_style": "path",
    "file_overwrite": False,
}
STORAGES = {
    # Fichiers des utilisateurs : privés, servis uniquement par URL signée et temporaire
    "default": {
        "BACKEND": "storages.backends.s3.S3Storage",
        "OPTIONS": {
            **_s3_common,
            "bucket_name": S3_PRIVATE_BUCKET,
            "default_acl": None,
            "querystring_auth": True,
            "querystring_expire": DOWNLOAD_URL_TTL_SECONDS,
            "custom_domain": None,
        },
    },
    # Médias des contenus publiés : lecture publique, cache long (servis par CDN en prod)
    "public": {
        "BACKEND": "storages.backends.s3.S3Storage",
        "OPTIONS": {
            **_s3_common,
            "bucket_name": S3_PUBLIC_BUCKET,
            "querystring_auth": False,
            "object_parameters": {"CacheControl": "public, max-age=31536000, immutable"},
        },
    },
    "staticfiles": {"BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage"},
}

# Chiffrement au repos des données de santé (Fernet). Première clé = chiffrement ; suivantes = déchiffrement seul.
FIELD_ENCRYPTION_KEYS = env.list("FIELD_ENCRYPTION_KEYS")

# ───────────────────────── API ─────────────────────────
TRUSTED_PROXY_COUNT = env.int("TRUSTED_PROXY_COUNT", default=1)

REST_FRAMEWORK = {
    # Champs `format: date` : AAAA-MM-JJ, et aussi une date-heure ISO dont seule la date est gardée. Le client
    # Dart généré (json_serializable) envoie toujours les dates en `1995-06-15T00:00:00.000`.
    "DATE_INPUT_FORMATS": [
        "iso-8601",
        "%Y-%m-%dT%H:%M:%S.%f",
        "%Y-%m-%dT%H:%M:%S",
        "%Y-%m-%dT%H:%M:%S.%fZ",
        "%Y-%m-%dT%H:%M:%SZ",
        "%Y-%m-%dT%H:%M:%S.%f%z",
        "%Y-%m-%dT%H:%M:%S%z",
    ],
    "DEFAULT_AUTHENTICATION_CLASSES": ["apps.accounts.authentication.SessionJWTAuthentication"],
    # Refus par défaut : chaque vue hérite d'AppAPIView, AdminAPIView ou PublicAPIView (apps/core/views.py).
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.IsAuthenticated"],
    "DEFAULT_THROTTLE_CLASSES": ["apps.core.throttles.UserThrottle"],
    "DEFAULT_THROTTLE_RATES": {
        "auth": "5/min",
        "register": "10/hour",
        "public_form": "5/hour",
        "public_read": "60/min",
        "user": "120/min",
        "staff": "600/min",
        "blog_comment": "5/min",
        "blog_comment_day": "50/day",
        "blog_report": "20/hour",
        "annotation_invite": "10/hour",
        "annotation_review": "60/min",
    },
    "NUM_PROXIES": TRUSTED_PROXY_COUNT,
    "EXCEPTION_HANDLER": "apps.core.errors.problem_exception_handler",
    "DEFAULT_RENDERER_CLASSES": ["rest_framework.renderers.JSONRenderer"],
    "DEFAULT_PARSER_CLASSES": ["rest_framework.parsers.JSONParser"],
    "DEFAULT_SCHEMA_CLASS": "drf_spectacular.openapi.AutoSchema",
    "DEFAULT_PAGINATION_CLASS": None,
    "UNAUTHENTICATED_USER": "django.contrib.auth.models.AnonymousUser",
    "COERCE_DECIMAL_TO_STRING": False,
}
# Jetons : durées et rotation gérées par apps/accounts/tokens.py (liées au modèle Session).
SIMPLE_JWT = {
    "ALGORITHM": "HS256",
    "SIGNING_KEY": env("JWT_SIGNING_KEY", default=SECRET_KEY),
    "USER_ID_FIELD": "id",
    "USER_ID_CLAIM": "user_id",
    "JTI_CLAIM": "jti",
    "UPDATE_LAST_LOGIN": False,
}
# Contrat OpenAPI servi par /api/v1/schema/ (monté en lecture seule dans le conteneur, voir compose.yml)
OPENAPI_CONTRACT_PATH = env("OPENAPI_CONTRACT_PATH", default="") or str(BASE_DIR.parent / "contracts" / "openapi.yaml")
SPECTACULAR_SETTINGS = {
    "TITLE": "Omeo API",
    "DESCRIPTION": "API unique d'Omeo (mobile, admin, site). Tous les calculs sont faits ici.",
    "VERSION": "1.1.3",
    "SCHEMA_PATH_PREFIX": "/api/v1",
    # Le contrat fait foi : ses définitions remplacent celles déduites des vues (apps/core/schema.py)
    "POSTPROCESSING_HOOKS": ["apps.core.schema.align_with_contract"],
    "SERVE_INCLUDE_SCHEMA": False,
    "COMPONENT_SPLIT_REQUEST": True,
}

# CORS fermé : aucun navigateur n'appelle l'API directement (web et admin passent par leur proxy serveur).
CORS_ALLOWED_ORIGINS = env.list("CORS_ALLOWED_ORIGINS", default=[])

# ───────────────────────── Authentification externe ─────────────────────────
GOOGLE_CLIENT_IDS = env.list("GOOGLE_CLIENT_IDS", default=[])
APPLE_CLIENT_IDS = env.list("APPLE_CLIENT_IDS", default=[])
TURNSTILE_SECRET_KEY = env("TURNSTILE_SECRET_KEY", default="")
# Hôtes du site autorisés dans la réponse de siteverify (vide = pas de contrôle, dev uniquement)
TURNSTILE_HOSTNAMES = env.list("TURNSTILE_HOSTNAMES", default=[])

# ───────────────────────── Paiements et stores ─────────────────────────
# Agrégateur du paiement web (Stripe, Chariow) : configuré UNIQUEMENT depuis l'admin (apps/core/integrations.py),
# jamais par l'environnement. Webhook : /api/v1/webhooks/payments.
# Google Play : compte de service (JSON) de la Play Developer API, et push Pub/Sub des RTDN
GOOGLE_PLAY_PACKAGE_NAME = env("GOOGLE_PLAY_PACKAGE_NAME", default="com.steps.app.omeo")
GOOGLE_PLAY_SERVICE_ACCOUNT_JSON = env("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON", default="")
GOOGLE_PUBSUB_AUDIENCE = env("GOOGLE_PUBSUB_AUDIENCE", default="")
GOOGLE_PUBSUB_SERVICE_ACCOUNT = env("GOOGLE_PUBSUB_SERVICE_ACCOUNT", default="")
# App Store : bundle et certificat racine Apple épinglé (Apple Root CA - G3, PEM)
APPLE_BUNDLE_ID = env("APPLE_BUNDLE_ID", default="com.steps.app.omeo")
APPLE_ROOT_CA_PEM = env("APPLE_ROOT_CA_PEM", default="").replace("\\n", "\n")

# ───────────────────────── Push ─────────────────────────
# Compte de service Firebase (JSON sur une ligne) pour FCM HTTP v1 ; vide = push désactivées (dev)
FIREBASE_CREDENTIALS_JSON = env("FIREBASE_CREDENTIALS_JSON", default="")

# ───────────────────────── Emails ─────────────────────────
WEB_BASE_URL = env("WEB_BASE_URL", default="http://localhost")
# Site public : webhook d'invalidation de son cache (FAQ, pages légales, tarifs) ; vide = désactivé
WEB_INTERNAL_URL = env("WEB_INTERNAL_URL", default="")
REVALIDATE_SECRET = env("REVALIDATE_SECRET", default="")
DEFAULT_FROM_EMAIL = env("DEFAULT_FROM_EMAIL", default="Omeo <no-reply@my-omeo.app>")
EMAIL_BACKEND = env("EMAIL_BACKEND", default="django.core.mail.backends.console.EmailBackend")
EMAIL_HOST = env("EMAIL_HOST", default="localhost")
EMAIL_PORT = env.int("EMAIL_PORT", default=587)
EMAIL_HOST_USER = env("EMAIL_HOST_USER", default="")
EMAIL_HOST_PASSWORD = env("EMAIL_HOST_PASSWORD", default="")
EMAIL_USE_TLS = env.bool("EMAIL_USE_TLS", default=True)
EMAIL_USE_SSL = env.bool("EMAIL_USE_SSL", default=False)  # TLS direct (port 465), exclusif avec EMAIL_USE_TLS
# False : certificat du serveur SMTP non vérifié (backend apps.core.mail.EmailBackend uniquement)
EMAIL_SSL_VERIFY = env.bool("EMAIL_SSL_VERIFY", default=True)

# ───────────────────────── Celery ─────────────────────────
CELERY_BROKER_URL = env("REDIS_URL", default="redis://localhost:6379/0")
# Broker injoignable : la mise en file échoue vite au lieu de bloquer la requête HTTP.
CELERY_BROKER_TRANSPORT_OPTIONS = {"socket_connect_timeout": 3, "socket_timeout": 5}
CELERY_TIMEZONE = "UTC"
CELERY_TASK_ACKS_LATE = True
CELERY_TASK_REJECT_ON_WORKER_LOST = True
CELERY_WORKER_PREFETCH_MULTIPLIER = 1
CELERY_TASK_ROUTES = {
    "apps.meals.tasks.*": {"queue": "ai"},
    "apps.annotation.tasks.*": {"queue": "annot"},  # rapide : jamais bloquée par les appels IA
}
# Tâches planifiées (toutes idempotentes). Les tâches « par fuseau » tournent chaque heure et ne traitent que les
# utilisateurs dont l'heure locale correspond.
CELERY_BEAT_SCHEDULE = {
    "close-days-rewards": {"task": "apps.gamification.tasks.close_days", "schedule": crontab(minute=5)},
    "close-days-challenges": {"task": "apps.programs.tasks.close_days", "schedule": crontab(minute=10)},
    "prevention-tips": {"task": "apps.content.tasks.evaluate_prevention", "schedule": crontab(minute=20)},
    "reminders": {"task": "apps.notifications.tasks.send_reminders", "schedule": crontab(minute="*/15")},
    "campaigns": {"task": "apps.notifications.tasks.send_campaigns", "schedule": crontab(minute="*/5")},
    "weekly-insights": {"task": "apps.activity.tasks.weekly_insights", "schedule": crontab(day_of_week=1, hour=3)},
    "weekly-reports": {"task": "apps.content.tasks.weekly_reports", "schedule": crontab(day_of_week=1, hour=4)},
    "trial-notifications": {"task": "apps.billing.tasks.trial_notifications", "schedule": crontab(minute=30)},
    "store-reconciliation": {
        "task": "apps.billing.tasks.reconcile_store_subscriptions",
        "schedule": crontab(minute=45, hour="*/6"),
    },
    "quota-usage-cleanup": {"task": "apps.billing.tasks.purge_old_quota_usage", "schedule": crontab(hour=2, minute=0)},
    "account-purge": {"task": "apps.accounts.tasks.purge_deleted_accounts", "schedule": crontab(hour=1, minute=0)},
    "export-expiry": {"task": "apps.support.tasks.expire_exports", "schedule": crontab(minute=50)},
    "approval-expiry": {"task": "apps.core.tasks.expire_approvals", "schedule": crontab(hour=0, minute=15)},
    "idempotency-purge": {"task": "apps.core.tasks.purge_idempotency_records", "schedule": crontab(hour=3, minute=30)},
    "blog-veille": {"task": "apps.blog.tasks.veille_scan", "schedule": crontab(day_of_week=1, hour=6, minute=0)},
    "blog-topic": {"task": "apps.blog.tasks.topic_pick", "schedule": crontab(day_of_week=1, hour=8, minute=0)},
    "blog-draft": {"task": "apps.blog.tasks.draft_generate", "schedule": crontab(day_of_week=1, hour=9, minute=0)},
    "blog-publish": {"task": "apps.blog.tasks.publish", "schedule": crontab(day_of_week=2, hour=7, minute=0)},
    "annotation-anomalies": {"task": "apps.annotation.tasks.detect_anomalies", "schedule": crontab(minute=7)},
    "annotation-snapshots": {
        "task": "apps.annotation.tasks.snapshot_reliability",
        "schedule": crontab(hour=0, minute=30),
    },
    "annotation-expiry": {"task": "apps.annotation.tasks.expire_items", "schedule": crontab(hour=1, minute=30)},
    # Chaque heure : chaque annotateur est clos dès que son lundi 00:00 local est passé (idempotent).
    "annotation-payroll-close": {"task": "apps.annotation.tasks.close_payroll_week", "schedule": crontab(minute=3)},
    # Lundi 08:00 à Douala (UTC+1, sans heure d'été) = 07:00 UTC.
    "annotation-payroll-report": {
        "task": "apps.annotation.tasks.send_payroll_report",
        "schedule": crontab(day_of_week=1, hour=7, minute=0),
    },
    "blog-search": {"task": "apps.blog.tasks.search_sync", "schedule": crontab(day_of_week=0, hour=5, minute=0)},
    "finance-report": {"task": "apps.alerts.tasks.daily_finance_report", "schedule": crontab(hour=23, minute=0)},
    "marketing-lifecycle": {"task": "apps.marketing.tasks.lifecycle_tick", "schedule": crontab(minute=12)},
    "marketing-store-cancellations": {
        "task": "apps.marketing.tasks.store_cancellations",
        "schedule": crontab(minute=40),
    },
    "marketing-moments": {"task": "apps.marketing.tasks.moments_advance", "schedule": crontab(hour=6, minute=15)},
    "marketing-calendar-seed": {
        "task": "apps.marketing.tasks.calendar_seed",
        "schedule": crontab(day_of_month=1, month_of_year=12, hour=4, minute=0),
    },
    "marketing-publications": {"task": "apps.marketing.tasks.publications_due", "schedule": crontab(minute="*/10")},
    "marketing-variants": {"task": "apps.marketing.tasks.variants_rotate", "schedule": crontab(hour=5, minute=40)},
    "marketing-partners": {
        "task": "apps.marketing.tasks.partners_outreach",
        "schedule": crontab(day_of_week="1-5", hour=9, minute=30),
    },
    "marketing-ads": {"task": "apps.marketing.tasks.ads_check", "schedule": crontab(minute=25)},
    "marketing-listening": {
        "task": "apps.marketing.tasks.listening_report",
        "schedule": crontab(day_of_month=1, hour=7, minute=30),
    },
    "marketing-ambassadors": {
        "task": "apps.marketing.tasks.ambassadors_refresh",
        "schedule": crontab(hour=3, minute=50),
    },
    "marketing-templates": {"task": "apps.marketing.tasks.templates_ensure", "schedule": crontab(hour=4, minute=5)},
    "marketing-render": {"task": "apps.marketing.tasks.render_assets", "schedule": crontab(minute="*/10")},
    "marketing-weekly": {
        "task": "apps.marketing.tasks.weekly_digest",
        "schedule": crontab(day_of_week=1, hour=7, minute=15),
    },
}

# Blog : adresse publique du site (liens envoyés à IndexNow) et clé IndexNow, la même que celle du site
WEB_PUBLIC_URL = env("WEB_PUBLIC_URL", default="https://my-omeo.app")
ADMIN_PUBLIC_URL = env("ADMIN_PUBLIC_URL", default="https://admin.my-omeo.app")

# Bot Telegram d'administration (docs/technique/bot-telegram-admin.md) : envoi seul, conversations sur liste blanche
TELEGRAM_BOT_TOKEN = env("TELEGRAM_BOT_TOKEN", default="")
TELEGRAM_CHAT_IDS = env.list("TELEGRAM_CHAT_IDS", default=[])
INDEXNOW_KEY = env("INDEXNOW_KEY", default="")
# Search Console : propriété suivie et compte de service (JSON, lecture seule, ajouté comme utilisateur de la propriété)
SEARCH_CONSOLE_PROPERTY = env("SEARCH_CONSOLE_PROPERTY", default="sc-domain:my-omeo.app")
SEARCH_CONSOLE_SERVICE_ACCOUNT_JSON = env("SEARCH_CONSOLE_SERVICE_ACCOUNT_JSON", default="")

# ───────────────────────── IA ─────────────────────────
# Fournisseurs IA (OpenRouter, RodiumAI…) : configurés UNIQUEMENT depuis l'admin (apps/core/integrations.py),
# essayés par priorité. Les modèles par défaut sont les réglages ai.vision_model / ai.text_model.

# Scan des repas (apps/foodscan, voir docs/technique/foodscan.md)
FOODSCAN_TIMEOUT_S = env.float("FOODSCAN_TIMEOUT_S", default=30.0)
FOODSCAN_LOW_CONFIDENCE = env.float("FOODSCAN_LOW_CONFIDENCE", default=0.6)
FOODSCAN_MAX_DISH_HINTS = env.int("FOODSCAN_MAX_DISH_HINTS", default=40)
FOODSCAN_MAX_RULES = env.int("FOODSCAN_MAX_RULES", default=20)
# Une correction devient règle quand assez d'utilisateurs DISTINCTS l'ont faite
FOODSCAN_CONSENSUS_MIN_USERS = env.int("FOODSCAN_CONSENSUS_MIN_USERS", default=3)
FOODSCAN_CONSENSUS_MIN_AGREEMENT = env.float("FOODSCAN_CONSENSUS_MIN_AGREEMENT", default=0.6)

# App d'annotation (docs/produit/features/11-app-annotation.md)
ANNOTATION_VERDICT_MIN_AGREE = env.int("ANNOTATION_VERDICT_MIN_AGREE", default=3)
ANNOTATION_ARBITRATION_AFTER = env.int("ANNOTATION_ARBITRATION_AFTER", default=6)
ANNOTATION_INVITATION_TTL_DAYS = env.int("ANNOTATION_INVITATION_TTL_DAYS", default=14)
ANNOTATION_QUEUE_MAX = env.int("ANNOTATION_QUEUE_MAX", default=20)
# Fiabilité des annotateurs (lot 3, F10) : paliers, fenêtre glissante, calibrage, photos de contrôle.
ANNOTATION_RELIABILITY_GOOD = env.float("ANNOTATION_RELIABILITY_GOOD", default=0.85)
ANNOTATION_RELIABILITY_MIN = env.float("ANNOTATION_RELIABILITY_MIN", default=0.7)
ANNOTATION_RELIABILITY_SUSPEND = env.float("ANNOTATION_RELIABILITY_SUSPEND", default=0.6)
ANNOTATION_RELIABILITY_WINDOW = env.int("ANNOTATION_RELIABILITY_WINDOW", default=200)
ANNOTATION_CALIBRATION_MIN = env.int("ANNOTATION_CALIBRATION_MIN", default=30)
ANNOTATION_RETRAIN_CARDS = env.int("ANNOTATION_RETRAIN_CARDS", default=20)
ANNOTATION_CONTROL_RATIO = env.float("ANNOTATION_CONTROL_RATIO", default=0.1)
ANNOTATION_CONTROL_FEEDBACK_RATE = env.float("ANNOTATION_CONTROL_FEEDBACK_RATE", default=0.5)
# Motivation (lot 4, F11) : objectif quotidien, plat maîtrisé, taille du classement.
ANNOTATION_DAILY_GOAL = env.int("ANNOTATION_DAILY_GOAL", default=30)
ANNOTATION_MASTERY_MIN = env.int("ANNOTATION_MASTERY_MIN", default=20)
ANNOTATION_MASTERY_SCORE = env.float("ANNOTATION_MASTERY_SCORE", default=0.9)
ANNOTATION_LEADERBOARD_SIZE = env.int("ANNOTATION_LEADERBOARD_SIZE", default=10)
ANNOTATION_FIELD_PHOTOS_PER_DAY = env.int("ANNOTATION_FIELD_PHOTOS_PER_DAY", default=20)
ANNOTATION_MIN_REVIEW_MS = env.int("ANNOTATION_MIN_REVIEW_MS", default=2000)  # sous ce temps : avis trop rapide
ANNOTATION_TOO_FAST_COUNT = env.int("ANNOTATION_TOO_FAST_COUNT", default=5)  # par heure, avant avertissement
ANNOTATION_SAME_ANSWERS_STREAK = env.int("ANNOTATION_SAME_ANSWERS_STREAK", default=30)
ANNOTATION_BURST_MAX = env.int("ANNOTATION_BURST_MAX", default=150)  # avis en 10 min : suspension automatique
ANNOTATION_EXPIRE_DAYS = env.int("ANNOTATION_EXPIRE_DAYS", default=14)
# Paie (F15) : centimes de dollar, jamais de flottant.
ANNOTATION_PAYROLL_RATE_CENTS = env.int("ANNOTATION_PAYROLL_RATE_CENTS", default=2)  # par retour correct
ANNOTATION_PAYROLL_MIN_PAYOUT_CENTS = env.int("ANNOTATION_PAYROLL_MIN_PAYOUT_CENTS", default=100)
ANNOTATION_PAYROLL_WEEKLY_CAP_CENTS = env.int("ANNOTATION_PAYROLL_WEEKLY_CAP_CENTS", default=5000)
ANNOTATION_PAYOUT_OPERATORS = {
    "CM": ["mtn_momo", "orange_money"],
    "CI": ["mtn_momo", "orange_money", "moov_money", "wave"],
    "SN": ["orange_money", "wave", "free_money"],
    "BJ": ["mtn_momo", "moov_money"],
    "TG": ["moov_money", "tmoney"],
    "GA": ["airtel_money", "moov_money"],
    "CG": ["mtn_momo", "airtel_money"],
    "CD": ["orange_money", "airtel_money", "mpesa"],
}
ANNOTATION_PAYROLL_REPORT_CHUNK = 30  # comptes par message Telegram
SMS_BACKEND = env("SMS_BACKEND", default="disabled" if IS_PRODUCTION else "console")  # console | disabled
TELEGRAM_FINANCE_CHAT_IDS = env.list("TELEGRAM_FINANCE_CHAT_IDS", default=[])  # vide : TELEGRAM_CHAT_IDS
ANNOTATION_USER_APPLY_DAYS = env.int("ANNOTATION_USER_APPLY_DAYS", default=7)  # offre « Appliquer » (F13)

# ───────────────────────── Proxy et sécurité ─────────────────────────
# Derrière nginx et les proxys Next (web/admin) : liens générés sur le domaine d'origine
USE_X_FORWARDED_HOST = True
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_REFERRER_POLICY = "no-referrer"
X_FRAME_OPTIONS = "DENY"

if IS_PRODUCTION:
    # Pas de redirection HTTPS côté Django : nginx, seule entrée publique, redirige déjà le port 80 et
    # transmet X-Forwarded-Proto https. Ici, elle casserait le healthcheck et les appels du site par
    # le réseau compose (http://api:8000), qui n'ont jamais quitté le serveur.
    SECURE_SSL_REDIRECT = False
    SECURE_HSTS_SECONDS = 63_072_000  # 2 ans
    SECURE_HSTS_INCLUDE_SUBDOMAINS = True
    SECURE_HSTS_PRELOAD = True
    SESSION_COOKIE_SECURE = True
    CSRF_COOKIE_SECURE = True

# ───────────────────────── Journaux ─────────────────────────
# JSON structuré avec request_id ; aucune donnée personnelle ni de santé (apps/core/logging.py).
LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {"json": {"()": "apps.core.logging.JsonFormatter"}},
    "handlers": {"console": {"class": "logging.StreamHandler", "formatter": "json"}},
    "root": {"handlers": ["console"], "level": env("LOG_LEVEL", default="INFO")},
    "loggers": {
        "django.request": {"level": "WARNING"},
        "django.db.backends": {"level": "WARNING"},
    },
}

SENTRY_DSN = env("SENTRY_DSN", default="")
if SENTRY_DSN:
    import sentry_sdk
    from sentry_sdk.integrations.celery import CeleryIntegration
    from sentry_sdk.integrations.django import DjangoIntegration

    from apps.core.logging import sentry_before_send

    sentry_sdk.init(
        dsn=SENTRY_DSN,
        environment=ENV,
        integrations=[DjangoIntegration(), CeleryIntegration()],
        send_default_pii=False,
        traces_sample_rate=env.float("SENTRY_TRACES_SAMPLE_RATE", default=0.0),
        before_send=sentry_before_send,  # type: ignore[arg-type]
    )
