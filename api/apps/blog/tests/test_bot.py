"""Bot de blog : veille (flux et PubMed simulés), choix du sujet, rédaction validée, publication à quatre yeux."""

from __future__ import annotations

import json
from datetime import UTC, datetime, timedelta

import httpx
import pytest
from django.utils import timezone

from apps.blog import indexnow, tasks
from apps.blog.bot import cover, topics, veille, writer
from apps.blog.models import Article, GenerationLog, Pillar, Source, Topic, TopicStatus
from apps.content.admin_catalog import _article_on_publish
from apps.core.models import ContentStatus
from apps.foodscan.client import Completion, ProviderError

pytestmark = pytest.mark.django_db

RSS = b"""<?xml version="1.0"?><rss><channel>
<item><title>Walking 7000 steps a day lowers cardiovascular risk</title><link>https://who.example/a</link>
<description>Physical activity and heart health.</description></item>
<item><title>Unrelated budget news</title><link>https://who.example/b</link><description>Finance</description></item>
<item><title>Insecure link</title><link>http://who.example/c</link><description>exercise</description></item>
</channel></rss>"""


@pytest.fixture
def pillars():
    return [
        Pillar.objects.create(slug=slug, name={"fr": slug}, description={"fr": slug}, color="#2F7D5B", order=i)
        for i, slug in enumerate(["cardio", "nutrition", "sport"])
    ]


def _transport() -> httpx.MockTransport:
    def handler(request: httpx.Request) -> httpx.Response:
        if "esearch" in request.url.path:
            return httpx.Response(200, json={"esearchresult": {"idlist": ["111"]}})
        if "esummary" in request.url.path:
            return httpx.Response(
                200,
                json={
                    "result": {
                        "111": {
                            "title": "Salt reduction and blood pressure",
                            "fulljournalname": "The Lancet",
                            "pubdate": "2026 Dec",
                            "articleids": [{"idtype": "doi", "value": "10.1/x"}],
                        }
                    }
                },
            )
        return httpx.Response(200, content=RSS)

    return httpx.MockTransport(handler)


def test_parse_feed_refuses_doctype():
    assert veille.parse_feed(b'<?xml version="1.0"?><!DOCTYPE x [<!ENTITY a "b">]><rss/>', "X") == []


def test_scan_saves_relevant_https_sources_once(pillars, settings):
    from apps.core import settings_store

    settings_store.set_value("blog.veille_feeds", [{"url": "https://who.example/rss", "publisher": "WHO"}])
    settings_store.set_value("blog.pubmed_terms", {"cardio": "salt"})
    http = httpx.Client(transport=_transport())
    assert veille.scan(http=http) == 2
    assert veille.scan(http=http) == 0  # URL unique
    walking = Source.objects.get(url="https://who.example/a")
    assert walking.pillar.slug in {"cardio", "sport"}
    assert walking.score > 0
    pubmed = Source.objects.get(url="https://pubmed.ncbi.nlm.nih.gov/111/")
    assert (pubmed.doi, pubmed.year, pubmed.publisher) == ("10.1/x", 2026, "The Lancet")
    assert not Source.objects.filter(url__startswith="http://").exists()


def _source(pillar: Pillar, n: int = 0) -> Source:
    return Source.objects.create(
        title=f"Étude {n}",
        publisher="Inserm",
        url=f"https://s.example/{n}",
        pillar=pillar,
        score=0.9 - n / 10,
        summary="Marcher réduit la tension.",
        found_at=timezone.now(),
    )


def test_pick_prefers_idea_then_builds_from_sources(pillars):
    pillar = topics.pillar_of_week()
    for n in range(5):
        _source(pillar, n)
    idea = Topic.objects.create(title="Le sel caché", pillar=pillars[1])
    assert topics.pick() == idea
    idea.refresh_from_db()
    assert idea.status == TopicStatus.DRAFTING
    assert topics.pick() == idea  # un sujet en cours est repris
    idea.status = TopicStatus.REVIEW
    idea.save()
    built = topics.pick()
    assert built.pillar == pillar
    assert built.sources.count() == topics.SOURCES_PER_TOPIC


class FakeClient:
    def __init__(self, *replies):
        self.replies = list(replies)
        self.calls = 0

    def complete(self, *, messages, model):
        self.calls += 1
        reply = self.replies.pop(0)
        if isinstance(reply, Exception):
            raise reply
        return Completion(content=json.dumps(reply), model="m", tokens_in=10, tokens_out=20, cost_usd_micros=5, raw={})


def _draft(source_id: str, *, words: int = 900, **overrides) -> dict:
    body = "## Pourquoi marcher\n\n" + " ".join(["marcher"] * words)
    data = {
        "title": "Marcher chaque jour pour son cœur",
        "slug": "marcher-chaque-jour",
        "excerpt": "Trente minutes de marche par jour suffisent à protéger le cœur, voici comment s'y mettre.",
        "keyword": "marche et tension",
        "seo_title": "Marcher chaque jour pour son cœur",
        "seo_description": "Comment la marche quotidienne aide à baisser la tension, d'après les études récentes.",
        "cover_alt": "Une femme marche",
        "body": body,
        "key_points": ["Marcher aide.", "Commencer doucement.", "Varier les trajets."],
        "faq": [{"question": f"Question {i} ?", "answer": "Une réponse claire et utile."} for i in range(4)],
        "quotes": [{"text": "Marcher réduit la tension.", "author": "Inserm", "source_id": source_id}],
    }
    data.update(overrides)
    return data


@pytest.fixture
def topic(pillars):
    t = Topic.objects.create(title="Marcher", pillar=pillars[0], status=TopicStatus.DRAFTING)
    t.sources.set([_source(pillars[0])])
    return t


def test_write_creates_review_article_never_published(topic):
    sid = str(topic.sources.get().pk)
    en = _draft(sid, words=300, title="Walking every day for your heart", slug="walk-every-day")
    client = FakeClient(
        _draft(sid, quotes=[{"text": "Une citation inventée.", "author": "Xavier", "source_id": "nope"}]),
        _draft(sid),
        en,
    )
    now = datetime(2026, 12, 14, 9, tzinfo=UTC)  # lundi
    result = writer.write(topic, client=client, now=now)
    article = result.article
    assert article is not None  # une citation inventée a été refusée puis corrigée
    assert client.calls == 3
    assert article.status == ContentStatus.REVIEW
    assert article.author_name == "Omeo Fit"
    assert article.published_at == datetime(2026, 12, 15, 7, tzinfo=UTC)
    assert article.slug == {"fr": "marcher-chaque-jour", "en": "walk-every-day"}
    assert article.quotes.get().text["en"] == "Marcher réduit la tension."
    assert len(article.faq) == 4
    assert article.faq[0]["question"]["fr"] == "Question 0 ?"
    topic.refresh_from_db()
    assert topic.status == TopicStatus.REVIEW
    assert topic.article == article
    assert GenerationLog.objects.filter(ok=True, article=article).count() == 2
    assert GenerationLog.objects.filter(ok=False, error="unknown_source").exists()


@pytest.mark.parametrize(
    ("override", "error"),
    [({"body": "## T\n\n" + "guérit " * 900}, "banned:guérit"), ({"body": "## T\n\n" + "mot " * 200}, "length:")],
)
def test_validation_rejects(topic, override, error):
    sid = str(topic.sources.get().pk)
    with pytest.raises(writer.DraftRejected, match=error):
        writer.validate(_draft(sid, **override), {sid})


def test_links_in_body_are_rejected(topic):
    sid = str(topic.sources.get().pk)
    with pytest.raises(writer.DraftRejected, match="links_or_html"):
        writer.validate(_draft(sid, body="## T\n\n[clic](https://x.example) " + "mot " * 900), {sid})


def test_provider_failure_returns_topic_to_ideas(topic):
    result = writer.write(topic, client=FakeClient(ProviderError("down")))
    assert result.article is None
    topic.refresh_from_db()
    assert topic.status == TopicStatus.IDEA
    assert topic.rejection_reason == "down"
    assert not Article.objects.exists()


def test_publish_only_validated_and_postpones_pending(topic, monkeypatch):
    sent = []
    monkeypatch.setattr("apps.core.tasks.revalidate_web.delay", lambda tags: sent.append(tags))
    sid = str(topic.sources.get().pk)
    past = timezone.now() - timedelta(minutes=5)
    pending = writer.write(topic, client=FakeClient(_draft(sid), _draft(sid, words=300, slug="walk"))).article
    Article.objects.filter(pk=pending.pk).update(published_at=past)
    assert tasks.publish() == 0
    pending.refresh_from_db()
    assert pending.status == ContentStatus.REVIEW
    assert pending.published_at > timezone.now()
    Article.objects.filter(pk=pending.pk).update(status=ContentStatus.PUBLISHED, published_at=past)
    sent.clear()
    assert tasks.publish() == 1
    assert sent == [["blog"]]
    topic.refresh_from_db()
    assert topic.status == TopicStatus.PUBLISHED


def _unsplash() -> httpx.MockTransport:
    def handler(request: httpx.Request) -> httpx.Response:
        if request.url.path == "/search/photos":
            assert request.headers["Authorization"] == "Client-ID k"
            return httpx.Response(
                200,
                json={
                    "results": [
                        {
                            "urls": {"raw": "https://images.unsplash.com/photo-1?ixid=x"},
                            "links": {"download_location": "https://api.unsplash.com/photos/1/download"},
                            "user": {"name": "Ama K.", "username": "amak"},
                            "alt_description": "people walking",
                        }
                    ]
                },
            )
        if request.url.host == "images.unsplash.com":
            return httpx.Response(200, content=b"\xff\xd8jpeg", headers={"content-type": "image/jpeg"})
        return httpx.Response(200, json={})

    return httpx.MockTransport(handler)


def test_cover_attaches_unsplash_photo_with_credit(topic, monkeypatch):
    stored = {}
    monkeypatch.setattr("apps.blog.bot.cover.secret_settings.read", lambda key: "k")
    monkeypatch.setattr("apps.blog.bot.cover.storage.put_bytes", lambda **kw: stored.update(kw))
    sid = str(topic.sources.get().pk)
    article = writer.write(topic, client=FakeClient(_draft(sid), _draft(sid, words=300, slug="walk"))).article
    assert cover.attach(article, "walking", http=httpx.Client(transport=_unsplash()))
    article.refresh_from_db()
    assert article.cover_key.startswith("blog/covers/")
    assert stored["bucket"] == "public"
    assert article.cover_credit == {
        "name": "Ama K.",
        "url": "https://unsplash.com/@amak?utm_source=omeo&utm_medium=referral",
    }
    assert article.cover_alt["fr"] == "Une femme marche"  # le texte du brouillon est gardé


def test_cover_without_key_keeps_pillar_color(topic):
    sid = str(topic.sources.get().pk)
    article = writer.write(topic, client=FakeClient(_draft(sid), _draft(sid, words=300, slug="walk"))).article
    assert not cover.attach(article, "walking", http=httpx.Client(transport=_unsplash()))
    assert article.cover_key == ""


def test_indexnow_pings_each_language_once_online(topic, settings):
    settings.INDEXNOW_KEY = "abcdef123456"
    settings.WEB_PUBLIC_URL = "https://my-omeo.app"
    sent = []

    def handler(request: httpx.Request) -> httpx.Response:
        sent.append(json.loads(request.content))
        return httpx.Response(202)

    sid = str(topic.sources.get().pk)
    article = writer.write(topic, client=FakeClient(_draft(sid), _draft(sid, words=300, slug="walk"))).article
    urls = indexnow.article_urls(article)
    assert urls == ["https://my-omeo.app/en/blog/cardio/walk", "https://my-omeo.app/fr/blog/cardio/marcher-chaque-jour"]
    assert indexnow.ping(urls, transport=httpx.MockTransport(handler))
    assert sent[0]["host"] == "my-omeo.app"
    assert sent[0]["keyLocation"] == "https://my-omeo.app/.well-known/indexnow.txt"
    assert not tasks.indexnow_ping(str(article.pk))  # encore en relecture : pas de ping


def test_admin_publish_schedules_indexnow(topic, monkeypatch, django_capture_on_commit_callbacks):
    calls = []
    monkeypatch.setattr("apps.blog.tasks.indexnow_ping.apply_async", lambda **kw: calls.append(kw))
    sid = str(topic.sources.get().pk)
    article = writer.write(topic, client=FakeClient(_draft(sid), _draft(sid, words=300, slug="walk"))).article
    with django_capture_on_commit_callbacks(execute=True):
        _article_on_publish(article)
    assert calls[0]["args"] == [str(article.pk)]
    assert calls[0]["eta"] == article.published_at
