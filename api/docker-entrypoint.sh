#!/bin/sh
# Démarrage de l'API : migrations, données de référence, catalogue nutritionnel et articles de départ du blog, puis démo si SEED_DEMO=true (jamais en production).
# Seul le serveur HTTP initialise la base ; le worker et le beat Celery démarrent directement.
set -eu
case "$*" in
  *runserver*|gunicorn*)
    python manage.py migrate --noinput
    python manage.py seed_reference
    # Catalogue d'aliments et de plats, en publié : ne refait rien tant que seeds/catalog ne change pas
    python manage.py seed_catalog
    # Articles de départ du blog : idempotent, ne modifie jamais un article existant
    python manage.py seed_blog
    if [ "${SEED_DEMO:-false}" = "true" ] && [ "${ENV:-development}" != "production" ]; then
      python manage.py seed_demo
    fi
    ;;
esac
exec "$@"
