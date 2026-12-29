"""
`manage.py blog_covers` : photo Unsplash pour chaque article qui n'a pas de couverture (articles du seed,
brouillons dont la recherche a échoué). Même code que le bot (apps/blog/bot/cover.py) : clé `ai.unsplash_access_key`
saisie dans l'admin, mot-clé anglais de l'article, crédit du photographe conservé. Sans clé, ne fait rien.
"""

from __future__ import annotations

from typing import Any

from django.core.management.base import BaseCommand, CommandError

from apps.blog.bot import cover
from apps.blog.models import Article
from apps.core import secret_settings


class Command(BaseCommand):
    help = "Attache une photo Unsplash aux articles sans couverture."

    def handle(self, *args: Any, **options: Any) -> None:
        if not secret_settings.read("ai.unsplash_access_key"):
            raise CommandError("Clé Unsplash absente : la saisir dans l'admin (ai.unsplash_access_key).")
        attached = missed = 0
        for article in Article.objects.filter(cover_key="").order_by("published_at"):
            keyword = article.keyword or {}
            title = article.title or {}
            query = keyword.get("en") or title.get("en") or keyword.get("fr") or title.get("fr") or ""
            if cover.attach(article, query):
                attached += 1
                self.stdout.write(f"  + {article.pk} : {query}")
            else:
                missed += 1
                self.stderr.write(f"  - {article.pk} : aucune photo pour « {query} »")
        self.stdout.write(self.style.SUCCESS(f"blog_covers : {attached} couverture(s), {missed} sans photo."))
