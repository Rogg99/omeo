"""Blog : likes, commentaires, réponses (un niveau), modération, signalements, notifications, RGPD."""

from __future__ import annotations

from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from django.core.cache import cache
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.blog import moderation
from apps.blog.models import Article, Comment, CommentStatus, Pillar
from apps.core.models import ContentStatus
from apps.notifications.models import Notification
from conftest import login_client


@pytest.fixture
def article(db: Any) -> Article:
    pillar = Pillar.objects.create(slug="cardio", name={"fr": "Cardio"}, description={"fr": "Cœur"}, color="#b23a3a")
    return Article.objects.create(
        pillar=pillar,
        slug={"fr": "zone-2", "en": "zone-2-en"},
        title={"fr": "Zone 2", "en": "Zone 2"},
        excerpt={"fr": "Chapô"},
        body={"fr": "Texte", "en": "Text"},
        author_name="Omeo",
        status=ContentStatus.PUBLISHED,
        published_at=timezone.now() - timedelta(days=1),
    )


@pytest.fixture
def bob(make_user: Callable[..., User]) -> User:
    return make_user(email="bob@example.com", first_name="Bob", last_name="Kone")


def comment(client: APIClient, body: str = "Super article", **extra: Any) -> Any:
    return client.post("/api/v1/blog/articles/zone-2/comments", {"body": body, **extra}, format="json")


@pytest.mark.django_db
class TestLikes:
    def test_like_is_idempotent_and_counted(self, api: APIClient, anon: APIClient, article: Article) -> None:
        assert api.put("/api/v1/blog/articles/zone-2/like").json() == {"liked": True, "likes_count": 1}
        assert api.put("/api/v1/blog/articles/zone-2/like").json()["likes_count"] == 1
        assert api.get("/api/v1/blog/articles/zone-2").json()["liked"] is True
        assert anon.get("/api/v1/blog/articles/zone-2").json()["liked"] is False
        assert api.delete("/api/v1/blog/articles/zone-2/like").json() == {"liked": False, "likes_count": 0}
        assert api.delete("/api/v1/blog/articles/zone-2/like").json()["likes_count"] == 0

    def test_like_requires_account(self, anon: APIClient, article: Article) -> None:
        assert anon.put("/api/v1/blog/articles/zone-2/like").status_code == 401

    def test_comment_like(self, api: APIClient, bob: User, article: Article) -> None:
        cid = comment(login_client(bob)).json()["id"]
        assert api.put(f"/api/v1/blog/comments/{cid}/like").json() == {"liked": True, "likes_count": 1}
        rows = api.get("/api/v1/blog/articles/zone-2/comments").json()["results"]
        assert rows[0]["liked"] is True


@pytest.mark.django_db
class TestComments:
    def test_create_and_list(self, api: APIClient, anon: APIClient, user: User, article: Article) -> None:
        created = comment(api, "  Très utile,\n\n\n\nmerci !  ")
        assert created.status_code == 201
        body = created.json()
        assert body["body"] == "Très utile,\n\nmerci !"
        assert body["author"] == {"name": "Awa D.", "initials": "AD"}
        assert body["is_mine"] is True
        assert body["can_edit"] is True
        listing = anon.get("/api/v1/blog/articles/zone-2/comments").json()
        assert listing["comments_count"] == 1
        assert listing["results"][0]["is_mine"] is False
        assert anon.get("/api/v1/blog/articles/zone-2").json()["comments_count"] == 1

    def test_requires_verified_email(self, make_user: Callable[..., User], article: Article) -> None:
        client = login_client(make_user(email="new@example.com", verified=False))
        assert comment(client).status_code == 403

    def test_anonymous_cannot_comment(self, anon: APIClient, article: Article) -> None:
        assert comment(anon).status_code == 401

    def test_body_limits(self, api: APIClient, article: Article) -> None:
        assert comment(api, "   ").status_code == 400
        assert comment(api, "x" * 1001).status_code == 400

    def test_reply_to_reply_attaches_to_root(self, api: APIClient, bob: User, user: User, article: Article) -> None:
        bob_client = login_client(bob)
        root = comment(api, "Question").json()["id"]
        first = comment(bob_client, "Réponse", parent_id=root).json()
        second = comment(api, "Merci Bob", parent_id=first["id"]).json()
        assert second["parent_id"] == root
        assert second["reply_to_name"] == "Bob K."
        listing = api.get("/api/v1/blog/articles/zone-2/comments").json()
        assert len(listing["results"]) == 1
        assert listing["results"][0]["replies_count"] == 2
        assert [r["body"] for r in listing["results"][0]["replies"]] == ["Réponse", "Merci Bob"]
        assert listing["comments_count"] == 3
        replies = api.get(f"/api/v1/blog/comments/{root}/replies").json()
        assert len(replies) == 2

    def test_reply_notifies_author_once(self, api: APIClient, bob: User, user: User, article: Article) -> None:
        root = comment(api, "Question").json()["id"]
        comment(login_client(bob), "Réponse", parent_id=root)
        comment(api, "Je me réponds", parent_id=root)  # pas de notification à soi-même
        notes = Notification.objects.filter(user=user, category="blog_reply")
        assert notes.count() == 1
        assert notes.get().body == "Bob a répondu à ton commentaire."
        assert notes.get().deeplink.startswith("omeo://blog/zone-2?comment=")

    def test_edit_within_window(self, api: APIClient, article: Article) -> None:
        cid = comment(api).json()["id"]
        edited = api.patch(f"/api/v1/blog/comments/{cid}", {"body": "Corrigé"}, format="json").json()
        assert edited["body"] == "Corrigé"
        assert edited["edited"] is True
        Comment.objects.filter(pk=cid).update(created_at=timezone.now() - timedelta(minutes=16))
        late = api.patch(f"/api/v1/blog/comments/{cid}", {"body": "Trop tard"}, format="json")
        assert late.status_code == 409
        assert late.json()["code"] == "edit_window_closed"

    def test_only_author_can_edit_or_delete(self, api: APIClient, bob: User, article: Article) -> None:
        cid = comment(api).json()["id"]
        other = login_client(bob)
        assert other.patch(f"/api/v1/blog/comments/{cid}", {"body": "x"}, format="json").status_code == 403
        assert other.delete(f"/api/v1/blog/comments/{cid}").status_code == 403

    def test_delete_root_with_replies_keeps_thread(self, api: APIClient, bob: User, article: Article) -> None:
        root = comment(api, "Question").json()["id"]
        comment(login_client(bob), "Réponse", parent_id=root)
        assert api.delete(f"/api/v1/blog/comments/{root}").status_code == 204
        row = api.get("/api/v1/blog/articles/zone-2/comments").json()["results"][0]
        assert row["status"] == "deleted"
        assert row["body"] == ""
        assert row["author"] is None
        assert len(row["replies"]) == 1
        article.refresh_from_db()
        assert article.comments_count == 1

    def test_delete_leaf_removes_it(self, api: APIClient, article: Article) -> None:
        cid = comment(api).json()["id"]
        api.delete(f"/api/v1/blog/comments/{cid}")
        assert not Comment.objects.filter(pk=cid).exists()
        article.refresh_from_db()
        assert article.comments_count == 0

    def test_rate_limit(self, api: APIClient, article: Article) -> None:
        cache.clear()
        codes = [comment(api, f"Message {i}").status_code for i in range(6)]
        assert codes[:5] == [201] * 5
        assert codes[5] == 429


@pytest.mark.django_db
class TestModeration:
    def test_link_goes_to_pending_visible_only_to_author(
        self, api: APIClient, anon: APIClient, article: Article
    ) -> None:
        body = comment(api, "Achète ici https://spam.example").json()
        assert body["status"] == "pending"
        assert api.get("/api/v1/blog/articles/zone-2/comments").json()["results"][0]["id"] == body["id"]
        assert anon.get("/api/v1/blog/articles/zone-2/comments").json()["results"] == []
        article.refresh_from_db()
        assert article.comments_count == 0

    def test_three_reports_hide(self, api: APIClient, make_user: Callable[..., User], article: Article) -> None:
        cid = comment(api).json()["id"]
        for i in range(3):
            reporter = login_client(make_user(email=f"r{i}@example.com"))
            assert (
                reporter.post(f"/api/v1/blog/comments/{cid}/report", {"reason": "spam"}, format="json").status_code
                == 204
            )
            # Un second signalement de la même personne ne compte pas
            reporter.post(f"/api/v1/blog/comments/{cid}/report", {"reason": "spam"}, format="json")
        assert Comment.objects.get(pk=cid).status == CommentStatus.HIDDEN
        assert api.get("/api/v1/blog/articles/zone-2/comments").json()["results"] == []

    def test_cannot_report_own_comment(self, api: APIClient, article: Article) -> None:
        cid = comment(api).json()["id"]
        assert api.post(f"/api/v1/blog/comments/{cid}/report", {"reason": "spam"}, format="json").status_code == 409

    @pytest.mark.parametrize(
        ("text", "expected"),
        [
            ("Très bon article, merci", None),
            ("Va voir www.promo.top", "link"),
            ("Quel CONNARD ce coach", "banned_word"),
            ("AAAAAAAAAAAAAAAAA !!!!!!!!!!!!", "spam"),
            ("Le café, c'est bon ?", None),
        ],
    )
    def test_review(self, text: str, expected: str | None) -> None:
        assert moderation.review(text, banned_words=["connard"]) == expected


@pytest.mark.django_db
def test_account_deletion_erases_comments_and_likes(api: APIClient, user: User, bob: User, article: Article) -> None:
    root = comment(api, "Question").json()["id"]
    comment(login_client(bob), "Réponse", parent_id=root)
    leaf = comment(api, "Autre").json()["id"]
    api.put("/api/v1/blog/articles/zone-2/like")
    user.delete()
    assert not Comment.objects.filter(pk=leaf).exists()
    kept = Comment.objects.get(pk=root)
    assert kept.status == CommentStatus.DELETED
    assert kept.body == ""
    assert kept.user is None
    article.refresh_from_db()
    assert article.likes_count == 0
    assert article.comments_count == 1
