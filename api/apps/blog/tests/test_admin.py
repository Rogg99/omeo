"""Admin du blog : articles dans le catalogue de contenus (quatre yeux, contrôles de publication) et modération."""

from __future__ import annotations

from collections.abc import Callable
from typing import Any

import pytest
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.blog.models import Article, Comment, CommentReport, CommentStatus, Pillar, Source
from apps.core.models import AuditLog
from conftest import login_client

pytestmark = pytest.mark.django_db
StaffFactory = Callable[..., tuple[User, str]]


def staff(make_staff: StaffFactory, *roles: str) -> tuple[User, APIClient]:
    member, _ = make_staff(*roles)
    return member, login_client(member, mfa_verified=True)


@pytest.fixture
def pillar(db: Any) -> Pillar:
    return Pillar.objects.create(slug="sport", name={"fr": "Sport"}, description={"fr": "Bouger"}, color="#2F7D5B")


@pytest.fixture
def source(db: Any) -> Source:
    return Source.objects.create(title="Physical activity", publisher="WHO", url="https://www.who.int/pa")


def payload(pillar: Pillar, **extra: Any) -> dict[str, Any]:
    return {
        "pillar_id": str(pillar.pk),
        "slug": {"fr": "marcher-plus"},
        "title": {"fr": "Marcher plus"},
        "excerpt": {"fr": "Chapô"},
        "body": {"fr": "## Titre\n\nTexte."},
        "author_name": "Omeo",
        **extra,
    }


class TestArticles:
    def test_publication_requires_a_source(self, make_staff: StaffFactory, pillar: Pillar) -> None:
        _, client = staff(make_staff, "superadmin")
        created = client.post("/api/v1/admin/content/blog-articles", {"data": payload(pillar)}, format="json")
        assert created.status_code == 201, created.json()
        url = f"/api/v1/admin/content/blog-articles/{created.json()['id']}"
        client.post(f"{url}/transition", {"to": "review"}, format="json")
        refused = client.post(f"{url}/transition", {"to": "published"}, format="json")
        assert refused.status_code == 400
        assert "source_ids" in refused.json()["errors"]

    def test_four_eyes_then_published_at(self, make_staff: StaffFactory, pillar: Pillar, source: Source) -> None:
        _, author = staff(make_staff, "content")
        data = payload(
            pillar,
            source_ids=[str(source.pk)],
            quotes=[{"text": {"fr": "Chaque pas compte."}, "author": "OMS", "source_id": str(source.pk)}],
        )
        created = author.post("/api/v1/admin/content/blog-articles", {"data": data}, format="json").json()
        url = f"/api/v1/admin/content/blog-articles/{created['id']}"
        author.post(f"{url}/transition", {"to": "review"}, format="json")
        pending = author.post(f"{url}/transition", {"to": "published"}, format="json")
        assert pending.status_code == 202
        assert Article.objects.get(pk=created["id"]).status == "review"
        _, reviewer = staff(make_staff, "content")
        reviewer.post(
            f"/api/v1/admin/approvals/{pending.json()['id']}/decision", {"decision": "approve"}, format="json"
        )
        article = Article.objects.get(pk=created["id"])
        assert article.status == "published"
        assert article.published_at is not None
        assert article.quotes.get().author == "OMS"
        assert author.get("/api/v1/blog/articles/marcher-plus").status_code == 200

    def test_slug_rules(self, make_staff: StaffFactory, pillar: Pillar) -> None:
        _, client = staff(make_staff, "content")
        bad = client.post(
            "/api/v1/admin/content/blog-articles",
            {"data": payload(pillar, slug={"fr": "Pas Bon"})},
            format="json",
        )
        assert bad.status_code == 400
        client.post("/api/v1/admin/content/blog-articles", {"data": payload(pillar)}, format="json")
        taken = client.post("/api/v1/admin/content/blog-articles", {"data": payload(pillar)}, format="json")
        assert taken.status_code == 400
        assert taken.json()["errors"]["slug"][0]["code"] == "taken"

    def test_quoted_source_must_be_listed(self, make_staff: StaffFactory, pillar: Pillar, source: Source) -> None:
        _, client = staff(make_staff, "content")
        data = payload(pillar, quotes=[{"text": {"fr": "x"}, "author": "OMS", "source_id": str(source.pk)}])
        response = client.post("/api/v1/admin/content/blog-articles", {"data": data}, format="json")
        assert response.status_code == 400


@pytest.fixture
def flagged(make_user: Callable[..., User], pillar: Pillar) -> Comment:
    article = Article.objects.create(
        pillar=pillar,
        slug={"fr": "a"},
        title={"fr": "A"},
        excerpt={"fr": "A"},
        body={"fr": "A"},
        author_name="Omeo",
        status="published",
    )
    author = make_user(email="awa@example.com", first_name="Awa")
    comment = Comment.objects.create(article=article, user=author, body="Promo !", status=CommentStatus.VISIBLE)
    Article.objects.filter(pk=article.pk).update(comments_count=1)
    for i in range(2):
        reporter = make_user(email=f"r{i}@example.com", first_name="R")
        CommentReport.objects.create(user=reporter, comment=comment, reason="spam")
    Comment.objects.filter(pk=comment.pk).update(reports_count=2)
    return comment


class TestModeration:
    def test_queue_and_permissions(self, make_staff: StaffFactory, flagged: Comment) -> None:
        _, moderator = staff(make_staff, "moderation")
        body = moderator.get("/api/v1/admin/blog/comments", {"queue": "reported"}).json()
        assert body["counts"]["reported"] == 1
        row = body["results"][0]
        assert row["report_reasons"] == {"spam": 2}
        assert row["author"]["email"] == "awa@example.com"
        _, finance = staff(make_staff, "finance")
        assert finance.get("/api/v1/admin/blog/comments").status_code == 403

    def test_hide_then_approve(self, make_staff: StaffFactory, flagged: Comment) -> None:
        _, moderator = staff(make_staff, "moderation")
        url = f"/api/v1/admin/blog/comments/{flagged.pk}/moderate"
        hidden = moderator.post(url, {"action": "hide", "reason": "spam"}, format="json").json()
        assert hidden["status"] == "hidden"
        assert Article.objects.get(pk=flagged.article_id).comments_count == 0
        approved = moderator.post(url, {"action": "approve"}, format="json").json()
        assert approved["status"] == "visible"
        assert approved["reports_count"] == 0
        assert not CommentReport.objects.filter(comment=flagged).exists()
        assert Article.objects.get(pk=flagged.article_id).comments_count == 1
        assert AuditLog.objects.filter(action="blog.comment_hide").exists()

    def test_delete(self, make_staff: StaffFactory, flagged: Comment) -> None:
        _, moderator = staff(make_staff, "moderation")
        response = moderator.post(
            f"/api/v1/admin/blog/comments/{flagged.pk}/moderate", {"action": "delete"}, format="json"
        )
        assert response.status_code == 204
        assert not Comment.objects.filter(pk=flagged.pk).exists()
        assert Article.objects.get(pk=flagged.article_id).comments_count == 0


class TestTopics:
    URL = "/api/v1/admin/blog/topics"

    def test_create_list_and_lifecycle(self, make_staff: StaffFactory, pillar: Pillar) -> None:
        from apps.blog.models import Topic, TopicStatus

        _, client = staff(make_staff, "content")
        created = client.post(
            self.URL, {"title": "Le sel caché", "keyword": "sel caché", "pillar_id": str(pillar.pk)}, format="json"
        )
        assert created.status_code == 201, created.content
        topic_id = created.json()["id"]
        listed = client.get(self.URL).json()
        assert [r["id"] for r in listed["results"]] == [topic_id]
        assert listed["counts"] == {"ideas": 1, "refresh": 0, "rejected": 0}
        assert listed["pillars"][0]["slug"] == pillar.slug

        rejected = client.post(
            f"{self.URL}/{topic_id}/action", {"action": "reject", "reason": "hors sujet"}, format="json"
        )
        assert rejected.json()["status"] == "rejected"
        assert rejected.json()["note"] == "hors sujet"
        assert client.get(self.URL, {"view": "rejected"}).json()["count"] == 1
        # « Mise à jour faite » n'a de sens que pour une suggestion Search Console.
        assert client.post(f"{self.URL}/{topic_id}/action", {"action": "done"}, format="json").status_code == 400
        restored = client.post(f"{self.URL}/{topic_id}/action", {"action": "restore"}, format="json").json()
        assert (restored["status"], restored["note"]) == ("idea", "")
        assert client.post(f"{self.URL}/{topic_id}/action", {"action": "delete"}, format="json").status_code == 204
        assert not Topic.objects.exists()
        assert AuditLog.objects.filter(action__startswith="blog.topic_").count() == 4

        article = Article.objects.create(
            pillar=pillar,
            slug={"fr": "a"},
            title={"fr": "Article"},
            excerpt={"fr": "x"},
            body={"fr": "x"},
            author_name="Omeo",
        )
        refresh = Topic.objects.create(title="Mettre à jour : Article", pillar=pillar, refresh_of=article)
        row = client.get(self.URL, {"view": "refresh"}).json()["results"][0]
        assert row["refresh_of"]["title"] == "Article"
        done = client.post(f"{self.URL}/{refresh.pk}/action", {"action": "done"}, format="json").json()
        assert done["status"] == TopicStatus.PUBLISHED

    def test_permissions(self, make_staff: StaffFactory, pillar: Pillar) -> None:
        _, support = staff(make_staff, "support")
        assert (
            support.post(self.URL, {"title": "Une idée", "pillar_id": str(pillar.pk)}, format="json").status_code == 403
        )

    def test_unknown_pillar_is_rejected(self, make_staff: StaffFactory) -> None:
        _, client = staff(make_staff, "content")
        response = client.post(
            self.URL, {"title": "Une idée", "pillar_id": "0193b000-0000-7000-8000-000000000999"}, format="json"
        )
        assert response.status_code == 400
