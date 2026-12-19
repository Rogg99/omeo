"""Blog : seeder idempotent, visibilité (publié et paru), langues et repli, pagination, détail, sitemap."""

from __future__ import annotations

from datetime import UTC, datetime, timedelta
from io import StringIO
from itertools import pairwise
from pathlib import Path
from typing import Any

import pytest
import yaml
from django.core.management import call_command
from django.core.management.base import CommandError
from django.db import IntegrityError, connection
from django.test.utils import CaptureQueriesContext
from django.utils import timezone
from rest_framework.test import APIClient

from apps.blog.management.commands.seed_blog import last_publication_slot
from apps.blog.models import Article, Pillar, Quote, Source
from apps.blog.presenters import reading_minutes
from apps.core.i18n import LOCALES
from apps.core.models import ContentStatus

SEED_FOLDER = Path(__file__).resolve().parents[3] / "seeds" / "blog"


def make_article(pillar: Pillar, key: str, *, days_ago: int = 1, **overrides: Any) -> Article:
    data: dict[str, Any] = {
        "pillar": pillar,
        "slug": {"fr": f"{key}-fr", "en": f"{key}-en"},
        "title": {"fr": f"Titre {key}", "en": f"Title {key}"},
        "excerpt": {"fr": "Chapô", "en": "Lead"},
        "body": {"fr": "## Partie\n\nTexte en français.", "en": "## Part\n\nEnglish text."},
        "author_name": "Omeo",
        "status": ContentStatus.PUBLISHED,
        "published_at": timezone.now() - timedelta(days=days_ago),
    }
    data.update(overrides)
    return Article.objects.create(**data)


@pytest.fixture
def pillar(db: Any) -> Pillar:
    return Pillar.objects.create(
        slug="cardio", name={"fr": "Cardio", "en": "Cardio"}, description={"fr": "Cœur", "en": "Heart"}, color="#b23a3a"
    )


@pytest.mark.django_db
class TestSeed:
    def test_seeds_fifteen_articles_once(self) -> None:
        out = StringIO()
        call_command("seed_blog", stdout=out)
        assert "15 article(s) créé(s) sur 15" in out.getvalue()
        assert Pillar.objects.count() == 6
        assert Article.objects.filter(status=ContentStatus.PUBLISHED).count() == 15
        # Chaque article est rédigé en français et en anglais et cite au moins une source
        for article in Article.objects.prefetch_related("sources"):
            assert article.body.get("fr")
            assert article.body.get("en")
            assert article.sources.exists()
        # Dates échelonnées d'une semaine, toutes passées
        dates = sorted(d for d in Article.objects.values_list("published_at", flat=True) if d is not None)
        assert all(b - a == timedelta(weeks=1) for a, b in pairwise(dates))
        assert dates[-1] <= timezone.now()

        call_command("seed_blog", stdout=StringIO())
        assert Article.objects.count() == 15

    def test_does_not_overwrite_an_edited_article(self) -> None:
        call_command("seed_blog", stdout=StringIO())
        article = Article.objects.get(slug__fr="zone-2-cardio-lent-endurance")
        article.title = {"fr": "Corrigé", "en": "Fixed"}
        article.save()
        call_command("seed_blog", stdout=StringIO())
        article.refresh_from_db()
        assert article.title["fr"] == "Corrigé"

    def test_articles_written_in_all_locales(self) -> None:
        call_command("seed_blog", stdout=StringIO())
        for article in Article.objects.prefetch_related("quotes"):
            for field in ("slug", "title", "excerpt", "body", "seo_title", "seo_description", "keyword", "cover_alt"):
                assert set(getattr(article, field)) == set(LOCALES), (article.slug["fr"], field)
            assert set(article.key_points) == set(LOCALES)
            assert all(set(item["question"]) == set(LOCALES) for item in article.faq)
            assert all(set(quote.text) == set(LOCALES) for quote in article.quotes.all())

    def test_reseed_fills_missing_locales_only(self) -> None:
        call_command("seed_blog", stdout=StringIO())
        article = Article.objects.get(slug__fr="zone-2-cardio-lent-endurance")
        expected_ja = article.title["ja"]
        article.title = {"fr": "Corrigé", "en": "Fixed", "de": "Korrigiert"}
        article.key_points = {"fr": article.key_points["fr"]}
        article.save()
        call_command("seed_blog", stdout=StringIO())
        article.refresh_from_db()
        assert article.title["fr"] == "Corrigé"
        assert article.title["de"] == "Korrigiert"
        assert article.title["ja"] == expected_ja
        assert set(article.key_points) == set(LOCALES)

    def test_quotes_are_sourced(self) -> None:
        call_command("seed_blog", stdout=StringIO())
        assert Quote.objects.exists()
        assert not Quote.objects.filter(source__isnull=True).exists()

    def test_rejects_incomplete_article(self, tmp_path: Path) -> None:
        (tmp_path / "articles").mkdir()
        (tmp_path / "pillars.yaml").write_text((SEED_FOLDER / "pillars.yaml").read_text(encoding="utf-8"), "utf-8")
        (tmp_path / "sources.yaml").write_text((SEED_FOLDER / "sources.yaml").read_text(encoding="utf-8"), "utf-8")
        data = yaml.safe_load((SEED_FOLDER / "articles" / "14-zone-2-le-cardio-lent.yaml").read_text("utf-8"))
        del data["body"]["en"]
        (tmp_path / "articles" / "a.yaml").write_text(yaml.safe_dump(data, allow_unicode=True), "utf-8")
        with pytest.raises(CommandError, match="body manque en en"):
            call_command("seed_blog", folder=tmp_path, stdout=StringIO())
        assert not Article.objects.exists()


@pytest.mark.django_db
class TestVisibility:
    def test_only_published_and_past(self, anon: APIClient, pillar: Pillar) -> None:
        make_article(pillar, "ok")
        make_article(pillar, "draft", status=ContentStatus.DRAFT)
        make_article(pillar, "future", days_ago=-2)
        rows = anon.get("/api/v1/blog/articles").json()["results"]
        assert [r["slug"] for r in rows] == ["ok-fr"]
        assert anon.get("/api/v1/blog/articles/future-fr").status_code == 404
        assert anon.get("/api/v1/blog/articles/draft-fr").status_code == 404

    def test_slug_unique_per_locale(self, pillar: Pillar) -> None:
        make_article(pillar, "same")
        with pytest.raises(IntegrityError):
            make_article(pillar, "other", slug={"fr": "same-fr", "en": "different"})


@pytest.mark.django_db
class TestListing:
    def test_newest_first_with_cursor(self, anon: APIClient, pillar: Pillar) -> None:
        for i in range(3):
            make_article(pillar, f"a{i}", days_ago=i + 1)
        first = anon.get("/api/v1/blog/articles", {"limit": 2}).json()
        assert [r["slug"] for r in first["results"]] == ["a0-fr", "a1-fr"]
        second = anon.get("/api/v1/blog/articles", {"limit": 2, "cursor": first["next_cursor"]}).json()
        assert [r["slug"] for r in second["results"]] == ["a2-fr"]
        assert second["next_cursor"] is None

    def test_filter_by_pillar(self, anon: APIClient, pillar: Pillar) -> None:
        other = Pillar.objects.create(slug="sport", name={"fr": "Sport"}, description={"fr": "Sport"}, color="#33422f")
        make_article(pillar, "c")
        make_article(other, "s")
        rows = anon.get("/api/v1/blog/articles", {"pillar": "sport"}).json()["results"]
        assert [r["pillar"]["slug"] for r in rows] == ["sport"]

    def test_summary_shape(self, anon: APIClient, pillar: Pillar) -> None:
        make_article(pillar, "x")
        row = anon.get("/api/v1/blog/articles", HTTP_ACCEPT_LANGUAGE="en").json()["results"][0]
        assert row["slug"] == "x-en"
        assert row["locale"] == "en"
        assert row["title"] == "Title x"
        assert row["pillar"] == {"slug": "cardio", "name": "Cardio", "color": "#b23a3a"}
        assert row["cover"] is None
        assert row["reading_minutes"] == 1

    def test_home_lists_eight_latest(self, anon: APIClient, pillar: Pillar) -> None:
        for i in range(10):
            make_article(pillar, f"h{i}", days_ago=i + 1)
        rows = anon.get("/api/v1/blog/articles/home").json()
        assert len(rows) == 8
        assert rows[0]["slug"] == "h0-fr"

    def test_listing_query_count(self, anon: APIClient, pillar: Pillar) -> None:
        for i in range(5):
            make_article(pillar, f"q{i}")
        with CaptureQueriesContext(connection) as ctx:
            anon.get("/api/v1/blog/articles")
        assert len(ctx.captured_queries) <= 2

    def test_pillars_count_visible_articles(self, anon: APIClient, pillar: Pillar) -> None:
        make_article(pillar, "v")
        make_article(pillar, "d", status=ContentStatus.DRAFT)
        body = anon.get("/api/v1/blog/pillars").json()
        assert body == [
            {"slug": "cardio", "name": "Cardio", "color": "#b23a3a", "description": "Cœur", "articles_count": 1}
        ]


@pytest.mark.django_db
class TestDetail:
    def test_detail_in_requested_language(self, anon: APIClient, pillar: Pillar) -> None:
        source = Source.objects.create(title="Étude", publisher="Revue", url="https://doi.org/10.1/x", year=2020)
        article = make_article(
            pillar,
            "d",
            key_points={"fr": ["Point"], "en": ["Point EN"]},
            faq=[{"question": {"fr": "Q ?", "en": "Q?"}, "answer": {"fr": "R.", "en": "A."}}],
        )
        article.sources.add(source)
        Quote.objects.create(article=article, text={"fr": "Cit.", "en": "Quote."}, author="OMS", source=source)
        make_article(pillar, "related")

        body = anon.get("/api/v1/blog/articles/d-fr", HTTP_ACCEPT_LANGUAGE="en").json()
        assert body["locale"] == "en"
        assert body["slug"] == "d-en"
        assert body["slugs"] == {"fr": "d-fr", "en": "d-en"}
        assert body["locales"] == ["fr", "en"]
        assert body["key_points"] == ["Point EN"]
        assert body["faq"] == [{"question": "Q?", "answer": "A."}]
        assert body["quotes"] == [{"text": "Quote.", "author": "OMS", "source_url": "https://doi.org/10.1/x"}]
        assert body["sources"][0]["doi"] is None
        assert body["seo"]["title"] == "Title d"
        assert [r["slug"] for r in body["related"]] == ["related-en"]

    def test_unwritten_language_falls_back_to_english(self, anon: APIClient, pillar: Pillar) -> None:
        make_article(pillar, "f")
        body = anon.get("/api/v1/blog/articles/f-en", HTTP_ACCEPT_LANGUAGE="de").json()
        assert body["locale"] == "en"
        assert body["title"] == "Title f"

    def test_found_by_slug_of_any_locale(self, anon: APIClient, pillar: Pillar) -> None:
        make_article(pillar, "g", slug={"fr": "g-fr", "en": "g-en", "es": "g-es"}, body={"fr": "Texte", "es": "Texto"})
        body = anon.get("/api/v1/blog/articles/g-es", HTTP_ACCEPT_LANGUAGE="es").json()
        assert body["locale"] == "es"
        assert body["slug"] == "g-es"

    def test_unknown_slug(self, anon: APIClient) -> None:
        assert anon.get("/api/v1/blog/articles/nope").status_code == 404


@pytest.mark.django_db
def test_sitemap_lists_written_slugs(anon: APIClient, pillar: Pillar) -> None:
    make_article(pillar, "s", body={"fr": "Texte"}, slug={"fr": "s-fr", "en": "s-en"})
    body = anon.get("/api/v1/blog/sitemap").json()
    assert body[0]["pillar"] == "cardio"
    assert body[0]["slugs"] == {"fr": "s-fr"}
    assert body[0]["updated_at"]


@pytest.mark.parametrize(
    ("now", "expected"),
    [
        (datetime(2026, 12, 15, 8, 0, tzinfo=UTC), datetime(2026, 12, 15, 7, 0, tzinfo=UTC)),  # mardi après 7 h
        (datetime(2026, 12, 15, 6, 0, tzinfo=UTC), datetime(2026, 12, 8, 7, 0, tzinfo=UTC)),  # mardi avant 7 h
        (datetime(2026, 12, 13, 1, 0, tzinfo=UTC), datetime(2026, 12, 8, 7, 0, tzinfo=UTC)),  # dimanche
    ],
)
def test_last_publication_slot(now: datetime, expected: datetime) -> None:
    assert last_publication_slot(now) == expected


def test_reading_minutes() -> None:
    assert reading_minutes("") == 1
    assert reading_minutes("mot " * 221) == 2
