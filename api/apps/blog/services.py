"""Écritures du blog : likes, commentaires, réponses, signalements. Compteurs tenus à jour dans la transaction."""

from __future__ import annotations

from datetime import timedelta
from typing import Any, Final

from django.db import IntegrityError, transaction
from django.db.models import F
from django.utils import timezone

from apps.blog import moderation
from apps.blog.models import Article, ArticleLike, Comment, CommentLike, CommentReport, CommentStatus
from apps.core import settings_store
from apps.core.errors import Conflict, Forbidden, NotFound, ValidationFailed
from apps.notifications.services import notify

EDIT_WINDOW: Final = timedelta(minutes=15)
REPORTS_TO_HIDE: Final = 3
DEFAULT_BANNED_WORDS: Final = ("connard", "salope", "pute", "enculé", "nigger", "fuck you", "viagra", "casino")
COUNTED: Final = frozenset({CommentStatus.VISIBLE})


def banned_words() -> list[str]:
    extra = settings_store.get("blog.banned_words", [])
    return [*DEFAULT_BANNED_WORDS, *(w for w in extra if isinstance(w, str))]


# ───────────────────────── Likes ─────────────────────────


@transaction.atomic
def like_article(*, user: Any, article: Article, liked: bool) -> int:
    """Ajoute ou retire le like (idempotent) ; renvoie le nombre de likes à jour."""
    if liked:
        try:
            with transaction.atomic():
                ArticleLike.objects.create(user=user, article=article)
            Article.objects.filter(pk=article.pk).update(likes_count=F("likes_count") + 1)
        except IntegrityError:
            pass
    elif ArticleLike.objects.filter(user=user, article=article).delete()[0]:
        Article.objects.filter(pk=article.pk, likes_count__gt=0).update(likes_count=F("likes_count") - 1)
    return Article.objects.values_list("likes_count", flat=True).get(pk=article.pk)


@transaction.atomic
def like_comment(*, user: Any, comment: Comment, liked: bool) -> int:
    if comment.status != CommentStatus.VISIBLE:
        raise NotFound()
    if liked:
        try:
            with transaction.atomic():
                CommentLike.objects.create(user=user, comment=comment)
            Comment.objects.filter(pk=comment.pk).update(likes_count=F("likes_count") + 1)
        except IntegrityError:
            pass
    elif CommentLike.objects.filter(user=user, comment=comment).delete()[0]:
        Comment.objects.filter(pk=comment.pk, likes_count__gt=0).update(likes_count=F("likes_count") - 1)
    return Comment.objects.values_list("likes_count", flat=True).get(pk=comment.pk)


# ───────────────────────── Commentaires ─────────────────────────


def _shift_counters(comment: Comment, delta: int) -> None:
    """Répercute l'apparition (+1) ou la disparition (-1) d'un commentaire visible sur ses compteurs."""
    if delta > 0:
        Article.objects.filter(pk=comment.article_id).update(comments_count=F("comments_count") + 1)
        if comment.parent_id:
            Comment.objects.filter(pk=comment.parent_id).update(replies_count=F("replies_count") + 1)
    else:
        Article.objects.filter(pk=comment.article_id, comments_count__gt=0).update(
            comments_count=F("comments_count") - 1
        )
        if comment.parent_id:
            Comment.objects.filter(pk=comment.parent_id, replies_count__gt=0).update(
                replies_count=F("replies_count") - 1
            )


def set_status(comment: Comment, status: str, *, reason: str = "") -> None:
    """Change le statut et garde les compteurs justes (seuls les commentaires visibles comptent)."""
    before, after = comment.status in COUNTED, status in COUNTED
    comment.status = status
    comment.moderation_reason = reason
    comment.save(update_fields=["status", "moderation_reason", "updated_at"])
    if before != after:
        _shift_counters(comment, 1 if after else -1)


def _clean_body(body: str) -> str:
    text = moderation.normalize_body(body)
    if not text:
        raise ValidationFailed(errors={"body": [{"code": "blank", "message": "empty comment"}]})
    return text


def _author_name(user: Any) -> str:
    profile = getattr(user, "profile", None)
    return profile.first_name if profile else ""


@transaction.atomic
def create_comment(*, user: Any, article: Article, body: str, parent_id: Any = None) -> Comment:
    text = _clean_body(body)
    parent = reply_to = None
    if parent_id:
        target = Comment.objects.select_related("user").filter(pk=parent_id, article=article).first()
        if target is None or target.status in {CommentStatus.HIDDEN, CommentStatus.PENDING}:
            raise NotFound()
        # Un seul niveau : répondre à une réponse rattache au commentaire racine et mentionne son auteur
        parent = target.parent if target.parent is not None else target
        if parent.status == CommentStatus.DELETED and not target.parent_id:
            raise Conflict(code="comment_deleted")
        reply_to = target.user if target.parent_id else None
    reason = moderation.review(text, banned_words=banned_words())
    comment = Comment.objects.create(
        article=article,
        user=user,
        parent=parent,
        reply_to=reply_to,
        body=text,
        status=CommentStatus.PENDING if reason else CommentStatus.VISIBLE,
        moderation_reason=reason or "",
    )
    if comment.status == CommentStatus.VISIBLE:
        _shift_counters(comment, 1)
        _notify_reply(comment, recipient=reply_to or (parent.user if parent else None))
    return comment


def _notify_reply(comment: Comment, *, recipient: Any) -> None:
    if recipient is None or recipient.pk == comment.user_id:
        return
    slug = comment.article.slug.get(recipient.locale) or comment.article.slug.get("en") or comment.article.slug["fr"]
    notify(
        user=recipient,
        category="blog_reply",
        title={
            "fr": "Nouvelle réponse",
            "en": "New reply",
            "es": "Nueva respuesta",
            "pt": "Nova resposta",
            "ar": "رد جديد",
            "zh": "新回复",
            "ja": "新しい返信",
            "de": "Neue Antwort",
        },
        body={
            "fr": "%(name)s a répondu à ton commentaire.",
            "en": "%(name)s replied to your comment.",
            "es": "%(name)s ha respondido a tu comentario.",
            "pt": "%(name)s respondeu ao teu comentário.",
            "ar": "ردّ %(name)s على تعليقك.",
            "zh": "%(name)s 回复了你的评论。",
            "ja": "%(name)s さんがあなたのコメントに返信しました。",
            "de": "%(name)s hat auf deinen Kommentar geantwortet.",
        },
        params={"name": _author_name(comment.user) or "Omeo"},
        deeplink=f"omeo://blog/{slug}?comment={comment.pk}",
        dedupe_key=f"blog_reply:{comment.pk}",
    )


def _own(user: Any, comment: Comment) -> None:
    if comment.user_id != user.pk:
        raise Forbidden(code="not_comment_author")


@transaction.atomic
def edit_comment(*, user: Any, comment: Comment, body: str) -> Comment:
    _own(user, comment)
    if comment.status == CommentStatus.DELETED:
        raise NotFound()
    if timezone.now() - comment.created_at > EDIT_WINDOW:
        raise Conflict(code="edit_window_closed")
    text = _clean_body(body)
    comment.body = text
    comment.edited_at = timezone.now()
    comment.save(update_fields=["body", "edited_at", "updated_at"])
    reason = moderation.review(text, banned_words=banned_words())
    if reason and comment.status == CommentStatus.VISIBLE:
        set_status(comment, CommentStatus.PENDING, reason=reason)
    return comment


@transaction.atomic
def delete_comment(*, user: Any, comment: Comment) -> None:
    """Supprime son commentaire. Une racine qui a des réponses reste en place, vidée (« Commentaire supprimé »)."""
    _own(user, comment)
    erase(comment)


def erase(comment: Comment) -> None:
    has_replies = not comment.parent_id and comment.replies.exists()
    if has_replies:
        comment.body = ""
        comment.save(update_fields=["body", "updated_at"])
        set_status(comment, CommentStatus.DELETED)
        CommentLike.objects.filter(comment=comment).delete()
        Comment.objects.filter(pk=comment.pk).update(likes_count=0)
        return
    if comment.status in COUNTED:
        _shift_counters(comment, -1)
    comment.delete()


@transaction.atomic
def report_comment(*, user: Any, comment: Comment, reason: str) -> None:
    if comment.status != CommentStatus.VISIBLE:
        raise NotFound()
    if comment.user_id == user.pk:
        raise Conflict(code="cannot_report_own_comment")
    try:
        with transaction.atomic():
            CommentReport.objects.create(user=user, comment=comment, reason=reason)
    except IntegrityError:
        return
    Comment.objects.filter(pk=comment.pk).update(reports_count=F("reports_count") + 1)
    comment.refresh_from_db(fields=["reports_count"])
    if comment.reports_count >= REPORTS_TO_HIDE:
        set_status(comment, CommentStatus.HIDDEN, reason="reports")


# ───────────────────────── Suppression de compte (RGPD) ─────────────────────────


@transaction.atomic
def forget_user(user: Any) -> None:
    """Avant la suppression d'un compte : ses commentaires sont effacés et ses likes retirés des compteurs."""
    for comment in Comment.objects.filter(user=user).order_by("parent_id"):
        comment.refresh_from_db()
        erase(comment)
    for like in ArticleLike.objects.filter(user=user):
        Article.objects.filter(pk=like.article_id, likes_count__gt=0).update(likes_count=F("likes_count") - 1)
    for comment_like in CommentLike.objects.filter(user=user):
        Comment.objects.filter(pk=comment_like.comment_id, likes_count__gt=0).update(likes_count=F("likes_count") - 1)
