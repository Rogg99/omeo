#!/bin/sh
# Démarrage de l'API : migrations, données de référence et articles de départ du blog, puis démo si SEED_DEMO=true (jamais en production).
# Seul le serveur HTTP initialise la base ; le worker et le beat Celery démarrent directement.
set -eu
case "$*" in
  *runserver*|gunicorn*)
    python manage.py migrate --noinput
    python manage.py seed_reference
    # Articles de départ du blog : idempotent, ne modifie jamais un article existant
    python manage.py seed_blog
    if [ "${SEED_DEMO:-false}" = "true" ] && [ "${ENV:-development}" != "production" ]; then
      python manage.py seed_demo
    fi
    ;;
esac
exec "$@"
