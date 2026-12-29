"""Moteur marketing : envoi, cycle de vie, rétention, temps forts, studio, diffusion, partenaires, publicité."""

from __future__ import annotations

import shutil
import subprocess
from collections.abc import Callable
from datetime import date, timedelta
from pathlib import Path
from typing import Any

import httpx
import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import Consent, User
from apps.billing.models import GrantedDays, Plan, Subscription
from apps.core import settings_store, storage
from apps.core.errors import ValidationFailed
from apps.marketing import (
    ads,
    calendar,
    decisions,
    diffusion,
    listening,
    partners,
    render,
    rules,
    services,
    studio,
)
from apps.marketing.models import (
    AdCampaignStatus,
    Asset,
    AssetStatus,
    Attribution,
    Decision,
    Moment,
    MomentStatus,
    Outreach,
    Partner,
    PartnerStage,
    PublicationStatus,
    RetentionCase,
    Template,
    Touch,
)
from apps.notifications.models import Notification
from apps.notifications.services import preferences_for
from apps.support.models import Ticket
from conftest import login_client

pytestmark = pytest.mark.django_db


@pytest.fixture(autouse=True)
def _daytime(monkeypatch: pytest.MonkeyPatch) -> None:
    """Les tests ne dépendent pas de l'heure réelle : jamais d'heures calmes marketing."""
    monkeypatch.setattr(rules, "in_marketing_quiet_hours", lambda _now: False)


def _consent(user: User) -> None:
    Consent.objects.create(user=user, kind="marketing", granted=True)
    preference = preferences_for(user)
    preference.categories = {**preference.categories, "campaigns": True}
    preference.save()


def _subscribe(user: User, *, days: int = 20, channel: str = "web", interval: str = "month") -> Subscription:
    plan = Plan.objects.filter(interval=interval).first() or Plan.objects.exclude(interval="none").first()
    assert plan is not None
    now = timezone.now()
    return Subscription.objects.create(
        user=user,
        plan=plan,
        channel=channel,
        status="active",
        current_period_start=now - timedelta(days=10),
        current_period_end=now + timedelta(days=days),
        external_id=f"sub-{user.pk}",
    )


class TestSend:
    def test_guidance_sent_once_and_counted(self, user: User) -> None:
        assert services.send(user=user, code="first_scan_nudge", dedupe_key="lifecycle:first_scan_nudge")
        assert not services.send(user=user, code="first_scan_nudge", dedupe_key="lifecycle:first_scan_nudge")
        assert Touch.objects.filter(user=user).count() == 1
        notification = Notification.objects.get(user=user)
        assert notification.category == "lifecycle"
        assert "Awa" in notification.title

    def test_promotional_needs_consent(self, user: User) -> None:
        assert not services.send(user=user, code="referral_invite", dedupe_key="a")
        _consent(user)
        assert services.send(user=user, code="referral_invite", dedupe_key="b")

    def test_weekly_cap(self, user: User) -> None:
        for index in range(3):
            assert services.send(user=user, code="weekly_card", dedupe_key=f"k{index}")
        assert services.blocked_reason(user, "weekly_card") == "cap_reached"
        assert not services.send(user=user, code="weekly_card", dedupe_key="k4")

    def test_service_messages_ignore_caps(self, user: User) -> None:
        for index in range(3):
            services.send(user=user, code="weekly_card", dedupe_key=f"k{index}")
        assert services.send(user=user, code="payment_update", dedupe_key="pay")

    def test_open_support_and_frozen_country_block(self, user: User, superadmin: tuple[User, str]) -> None:
        Ticket.objects.create(number="T-1", user=user, email=user.email, category="other", subject="Aide")
        assert services.blocked_reason(user, "weekly_card") == "open_support"
        Ticket.objects.all().delete()
        user.profile.country = "CM"
        user.profile.save()
        calendar.freeze_country(country="CM", reason="deuil national", actor=superadmin[0])
        assert services.blocked_reason(user, "weekly_card") == "country_frozen"
        assert Decision.objects.filter(action="crisis", level="critical").exists()

    def test_admin_override_of_texts(self, user: User) -> None:
        settings_store.set_value("marketing.messages.first_scan_nudge", {"title": {"fr": "Salut %(first_name)s"}})
        settings_store.invalidate()
        services.send(user=user, code="first_scan_nudge", dedupe_key="x")
        assert Notification.objects.get(user=user).title == "Salut Awa"


class TestLifecycle:
    def test_daily_run_sends_one_step_and_scores(self, user: User) -> None:
        User.objects.filter(pk=user.pk).update(created_at=timezone.now() - timedelta(hours=6))
        user.refresh_from_db()
        sent = services.run_daily(user)
        assert sent[:1] == ["first_scan_nudge"]
        assert services.engagement_for(user).computed_at is not None
        assert services.run_daily(user)[:1] != ["first_scan_nudge"]  # une seule fois

    def test_weekly_card_and_year_review(self, user: User, api: APIClient) -> None:
        card = api.get("/api/v1/me/weekly-card").json()
        assert card["days_tracked"] == 0
        assert card["first_name"] == "Awa"
        review = api.get("/api/v1/me/year-review").json()
        assert review["meals"] == 0


class TestRetention:
    def test_cancel_flow_offer_and_accept(self, user: User, api: APIClient) -> None:
        _subscribe(user, channel="app_store")
        body = api.post("/api/v1/me/subscription/cancel-flow", {"reason": "not_used"}, format="json").json()
        assert body["can_cancel"] is True
        assert body["offer_kind"] == "free_days"  # pas de pause hors Google Play
        assert body["manage_url"].startswith("https://apps.apple.com")
        current = api.get("/api/v1/me/retention-offer").json()["offer"]
        assert current["id"] == body["id"]
        accepted = api.post(f"/api/v1/me/retention-offers/{body['id']}", {"accept": True}, format="json").json()
        assert accepted["status"] == "accepted"
        assert GrantedDays.objects.filter(user=user, days=30).exists()

    def test_discount_once_a_year(self, user: User) -> None:
        _subscribe(user)
        first = services.cancel_flow(user=user, reason="too_expensive")
        assert first["offer"]["percent"] == 50
        assert first["offer"]["code"].startswith("STAY")
        assert services.cancel_flow(user=user, reason="too_expensive")["offer_kind"] == "none"

    def test_refund_alternative_goes_to_operator(self, user: User, superadmin: tuple[User, str]) -> None:
        case = services.refund_alternative(user=user, payment_id="pay-1")
        decision = Decision.objects.get(target_id=str(case.pk))
        assert decision.level == "critical"
        assert decision.outcome == "pending"
        decisions.resolve(decision_id=decision.pk, approve=True, actor=superadmin[0])
        assert Notification.objects.filter(user=user, category="subscription").exists()

    def test_store_cancel_handled_once(self, user: User) -> None:
        subscription = _subscribe(user, channel="google_play")
        Subscription.objects.filter(pk=subscription.pk).update(auto_renew=False)
        canceled = services.subscriptions_canceled_since(timezone.now() - timedelta(hours=1))
        assert [s.pk for s in canceled] == [subscription.pk]
        assert services.handle_store_cancel(canceled[0])
        assert not services.handle_store_cancel(canceled[0])
        assert RetentionCase.objects.filter(trigger="store_cancel").count() == 1


class TestAttribution:
    def test_tracked_link_and_signup(self, user: User, api: APIClient, anon: APIClient) -> None:
        link = services.create_link(
            target_url="https://play.google.com/store/apps/details?id=app",
            source="tiktok",
            medium="social",
            campaign="ramadan",
        )
        url = anon.get(f"/api/v1/links/{link.slug}").json()["url"]
        assert "utm_source=tiktok" in url
        assert f"omeo_link%3D{link.slug}" in url
        assert api.post("/api/v1/me/attribution", {"link": link.slug}, format="json").status_code == 204
        assert api.post("/api/v1/me/attribution", {"utm_source": "other"}, format="json").status_code == 204
        attribution = Attribution.objects.get(user=user)
        assert attribution.source == "tiktok"  # premier contact seulement
        link.refresh_from_db()
        assert (link.clicks, link.signups) == (1, 1)


class TestCalendar:
    def test_seed_is_idempotent_and_keeps_admin_edits(self) -> None:
        created = calendar.seed_year(2027)
        assert created >= 25
        assert Moment.objects.filter(code="ramadan", is_lunar=True).exists()
        assert Moment.objects.get(code="black_friday").starts_on == date(2027, 11, 26)
        Moment.objects.filter(code="ramadan").update(weight=99)
        assert calendar.seed_year(2027) == 0
        assert Moment.objects.get(code="ramadan").weight == 99

    def test_advance_runs_each_step_once(self, user: User) -> None:
        studio.ensure_templates()
        today = timezone.localdate()
        moment = Moment.objects.create(
            code="test_day",
            kind="health_day",
            title={"fr": "Journée test"},
            message={"fr": "Bonne journée test"},
            starts_on=today,
            ends_on=today,
            weight=60,
        )
        calendar.advance(today)
        moment.refresh_from_db()
        assert moment.steps_done == ["prepare", "partners", "announce", "eve", "day"]
        assert moment.status == MomentStatus.RUNNING
        calendar.advance(today)
        moment.refresh_from_db()
        assert moment.steps_done.count("day") == 1


class TestStudio:
    def _approved(self) -> None:
        studio.ensure_templates()
        Template.objects.update(approved_at=timezone.now())

    def test_new_templates_wait_for_operator(self) -> None:
        assert studio.ensure_templates() == len(studio.DEFAULT_TEMPLATES)
        assert Decision.objects.filter(action="new_template", outcome="pending").count() == len(
            studio.DEFAULT_TEMPLATES
        )
        asset = studio.produce(
            template_code="post-dish-truth", texts={"headline": "Le ndolé", "body": "Ses apports"}, locale="fr"
        )
        assert asset.status == AssetStatus.PENDING

    def test_series_asset_approved_and_rtl(self) -> None:
        self._approved()
        asset = studio.produce(
            template_code="post-dish-truth", texts={"headline": "Le ndolé", "body": "Ses apports"}, locale="ar"
        )
        assert asset.status == AssetStatus.APPROVED
        assert 'direction="rtl"' in asset.svg
        assert "<script" not in asset.svg

    def test_text_is_escaped(self) -> None:
        self._approved()
        asset = studio.produce(
            template_code="post-dish-truth", texts={"headline": "<script>x</script>", "body": ""}, locale="fr"
        )
        assert "<script>" not in asset.svg

    def test_two_rejections_go_to_operator(self) -> None:
        self._approved()
        asset = studio.produce(
            template_code="post-dish-truth", texts={"headline": "Ce plat guérit tout", "body": ""}, locale="fr"
        )
        assert asset.status == AssetStatus.REJECTED
        asset = studio.revise(asset_id=asset.pk, texts={"headline": "Résultat garanti", "body": ""})
        assert asset.status == AssetStatus.PENDING
        assert Decision.objects.filter(target_id=str(asset.pk), level="critical").exists()

    def test_health_topic_needs_operator(self) -> None:
        self._approved()
        asset = studio.produce(
            template_code="post-dish-truth",
            texts={"headline": "Le diabète et nos plats", "body": "Équilibre ton assiette."},
            locale="fr",
        )
        assert asset.status == AssetStatus.PENDING

    def test_video_has_subtitles(self) -> None:
        self._approved()
        asset = studio.produce(
            template_code="story-recipe-30s",
            texts={
                "headline": "Ndolé en 30 s",
                "ingredients": "Feuilles, arachides",
                "steps": "Cuire",
                "cta": "Scanne-le",
            },
            locale="fr",
        )
        assert [s["scene"] for s in asset.storyboard] == ["hook", "ingredients", "steps", "cta"]
        assert "00:00:00,000 --> 00:00:03,000" in asset.subtitles


@pytest.fixture
def fake_storage(monkeypatch: pytest.MonkeyPatch) -> list[str]:
    """Stockage simulé : clés écrites, URL signée factice."""
    keys: list[str] = []
    monkeypatch.setattr(
        storage, "put_bytes", lambda *, key, data, content_type, bucket="private": keys.append(key)
    )
    monkeypatch.setattr(storage, "presign_download", lambda *, key, filename=None, ttl=None: f"https://s3/{key}")
    return keys


class TestRender:
    def _asset(self, code: str, **texts: str) -> Asset:
        studio.ensure_templates()
        Template.objects.update(approved_at=timezone.now())
        return studio.produce(template_code=code, texts=texts, locale="fr", qr_url="https://my-omeo.app/l/abc")

    def test_post_png_and_poster_pdf_with_qr(self) -> None:
        post = self._asset("post-true-false", headline="Vrai ou faux ?", body="Le sel")
        data, content_type, extension = render.render_still(post)
        assert (content_type, extension) == ("image/png", "png")
        assert data.startswith(b"\x89PNG")
        poster = self._asset("poster-partner-qr", headline="Scanne ton plat", body="Chez ton partenaire", cta="Scanne")
        assert render.qr_url_of(poster) == "https://my-omeo.app/l/abc"
        data, content_type, _ = render.render_still(poster)
        assert content_type == "application/pdf"
        assert data.startswith(b"%PDF")

    def test_arabic_layout_renders(self) -> None:
        studio.ensure_templates()
        Template.objects.update(approved_at=timezone.now())
        asset = studio.produce(template_code="story-moment", texts={"headline": "رمضان كريم"}, locale="ar")
        assert render.render_still(asset)[0].startswith(b"\x89PNG")

    def test_pending_batch_and_video_without_ffmpeg(
        self, fake_storage: list[str], monkeypatch: pytest.MonkeyPatch
    ) -> None:
        self._asset("post-true-false", headline="Vrai ou faux ?", body="Le sel")
        video = self._asset("story-recipe-30s", headline="Ndolé en 30 s", cta="Scanne-le")
        monkeypatch.setattr(shutil, "which", lambda _name: None)
        assert render.render_pending() == 1  # la vidéo attend ffmpeg
        assert len(fake_storage) == 1
        video.refresh_from_db()
        assert video.file_key == ""

    def test_video_assembled_by_ffmpeg(self, fake_storage: list[str], monkeypatch: pytest.MonkeyPatch) -> None:
        video = self._asset("story-recipe-30s", headline="Ndolé en 30 s", cta="Scanne-le")
        calls: list[list[str]] = []

        def fake_run(command: list[str], *, cwd: Any, **_: Any) -> None:
            calls.append(command)
            assert "scene-00.png" in (Path(cwd) / "scenes.txt").read_text(encoding="utf-8")
            (Path(cwd) / "out.mp4").write_bytes(b"mp4")

        monkeypatch.setattr(shutil, "which", lambda _name: "/usr/bin/ffmpeg")
        monkeypatch.setattr(subprocess, "run", fake_run)
        assert render.render(video)
        assert "mov_text" in calls[0]
        assert fake_storage[0].endswith(".mp4")


class TestDiffusion:
    def test_schedule_publish_by_webhook(self, fake_storage: list[str]) -> None:
        studio.ensure_templates()
        Template.objects.update(approved_at=timezone.now())
        asset = studio.produce(
            template_code="post-true-false", texts={"headline": "Vrai ou faux ?", "body": "Le sel"}, locale="fr"
        )
        publication = diffusion.schedule(
            asset_id=asset.pk, channel="tiktok", scheduled_at=timezone.now() - timedelta(minutes=1)
        )
        assert publication.links.count() == 1
        assert diffusion.publish_due() == 0  # pas de webhook : file manuelle
        settings_store.set_value("marketing.publish_webhooks", {"tiktok": "https://hooks.example.com/tiktok"})
        settings_store.invalidate()
        seen: list[httpx.Request] = []

        def handler(request: httpx.Request) -> httpx.Response:
            seen.append(request)
            return httpx.Response(200, json={"id": "tt-1"})

        with httpx.Client(transport=httpx.MockTransport(handler)) as client:
            assert diffusion.publish_due(http=client) == 0  # fichier pas encore rendu
        publication.refresh_from_db()
        assert publication.error == "awaiting_render"
        assert render.render_pending() == 1
        with httpx.Client(transport=httpx.MockTransport(handler)) as client:
            assert diffusion.publish_due(http=client) == 1
        publication.refresh_from_db()
        assert publication.status == PublicationStatus.PUBLISHED
        assert publication.external_id == "tt-1"
        assert seen[0].headers["X-Omeo-Signature"]


class FakeAI:
    def complete(self, *, messages: list[dict[str, Any]], model: str) -> Any:
        class Completion:
            content = '{"subject": "Partenariat Omeo", "body": "Bonjour, proposons un code dédié. L\'équipe Omeo"}'

        return Completion()


class TestPartners:
    def test_outreach_cap_followups_and_unsubscribe(self, anon: APIClient) -> None:
        settings_store.set_value("marketing.scan_success_rates", {"CM": 0.9})
        settings_store.set_value("marketing.partner_daily_cap", 1)
        settings_store.invalidate()
        best = partners.create(
            data={
                "name": "Gym Douala",
                "kind": "gym",
                "country": "CM",
                "contact_email": "contact@gym.example",
                "audience_size": 800,
            }
        )
        partners.create(
            data={
                "name": "Club 2",
                "kind": "gym",
                "country": "CM",
                "contact_email": "c2@gym.example",
                "audience_size": 100,
            }
        )
        assert best.score == 85
        assert partners.send_outreach(client=FakeAI()) == 1
        best.refresh_from_db()
        assert best.stage == PartnerStage.CONTACTED
        assert best.next_followup_at is not None
        assert Outreach.objects.get(partner=best).subject == "Partenariat Omeo"
        token = partners.unsubscribe_token(best)
        assert anon.post("/api/v1/partners/unsubscribe", {"token": token}, format="json").status_code == 204
        best.refresh_from_db()
        assert best.stage == PartnerStage.UNSUBSCRIBED

    def test_agreement_is_an_operator_decision(self, superadmin: tuple[User, str]) -> None:
        partner = partners.create(data={"name": "Pharma", "kind": "pharmacy", "country": "SN"})
        partners.update(partner_id=partner.pk, data={"stage": "agreed", "reward": "1 mois offert"})
        partner.refresh_from_db()
        assert partner.stage == PartnerStage.SPOTTED
        decision = Decision.objects.get(action="partner_agreement")
        decisions.resolve(decision_id=decision.pk, approve=True, actor=superadmin[0])
        partner = Partner.objects.get(pk=partner.pk)
        assert partner.stage == PartnerStage.AGREED
        assert partner.promo is not None
        assert partner.links.count() == 1


class TestAds:
    def _data(self, **overrides: Any) -> dict[str, Any]:
        today = timezone.localdate()
        data = {
            "name": "Lancement",
            "platform": "meta",
            "country": "CM",
            "segment": {"locales": ["fr"]},
            "daily_budget_cents": 2000,
            "total_budget_cents": 20000,
            "starts_on": today,
            "ends_on": today + timedelta(days=10),
        }
        data.update(overrides)
        return data

    def test_new_country_waits_for_operator(self) -> None:
        campaign = ads.create(data=self._data())
        assert campaign.status == AdCampaignStatus.PENDING
        assert Decision.objects.filter(action="country_opening").exists()

    def test_within_cap_activates_then_pauses(self) -> None:
        settings_store.set_value("marketing.scan_success_rates", {"CM": 0.9})
        settings_store.set_value("marketing.ads_monthly_cap_cents", 50000)
        settings_store.set_value("marketing.subscriber_value_cents", 4000)
        settings_store.invalidate()
        campaign = ads.create(data=self._data())
        assert campaign.status == AdCampaignStatus.ACTIVE
        campaign = ads.record_spend(
            campaign_id=campaign.pk, day=timezone.localdate() - timedelta(days=1), spent_cents=6000, installs=0
        )
        assert campaign.status == AdCampaignStatus.PAUSED
        assert campaign.paused_reason == "no_installs"

    def test_segment_never_a_person(self) -> None:
        with pytest.raises(ValidationFailed):
            ads.create(data=self._data(segment={"emails": ["a@b.c"]}))


class TestListening:
    def test_survey_due_after_30_days(self, user: User, api: APIClient) -> None:
        assert api.get("/api/v1/me/survey").json() == {"due": False}
        User.objects.filter(pk=user.pk).update(created_at=timezone.now() - timedelta(days=31))
        client = login_client(User.objects.get(pk=user.pk))
        assert client.get("/api/v1/me/survey").json() == {"due": True}
        assert (
            client.post("/api/v1/me/survey", {"score": 9, "comment": "Le scan est top"}, format="json").status_code
            == 204
        )
        assert client.get("/api/v1/me/survey").json() == {"due": False}

    def test_monthly_report(self, user: User) -> None:
        User.objects.filter(pk=user.pk).update(created_at=timezone.now() - timedelta(days=40))
        listening.answer_survey(user=User.objects.get(pk=user.pk), score=10)
        report = listening.monthly_report(timezone.localdate())
        assert report.body["survey"]["nps"] == 100


class TestAdmin:
    def test_overview_and_permissions(self, superadmin: tuple[User, str], make_staff: Callable[..., Any]) -> None:
        admin = login_client(superadmin[0], mfa_verified=True)
        body = admin.get("/api/v1/admin/marketing/overview").json()
        assert "funnel" in body
        support, _ = make_staff("support")
        assert login_client(support, mfa_verified=True).get("/api/v1/admin/marketing/overview").status_code == 403

    def test_decisions_flow(self, superadmin: tuple[User, str]) -> None:
        admin = login_client(superadmin[0], mfa_verified=True)
        studio.ensure_templates()
        pending = admin.get("/api/v1/admin/marketing/decisions?outcome=pending").json()
        decision_id = pending["results"][0]["id"]
        response = admin.post(
            f"/api/v1/admin/marketing/decisions/{decision_id}", {"decision": "approve"}, format="json"
        )
        assert response.json()["outcome"] == "approved"
        assert Template.objects.exclude(approved_at=None).count() == 1

    def test_moments_crud_and_seed(self, superadmin: tuple[User, str]) -> None:
        admin = login_client(superadmin[0], mfa_verified=True)
        assert admin.post("/api/v1/admin/marketing/moments/seed", {"year": 2027}, format="json").json()["created"] > 0
        items = admin.get("/api/v1/admin/marketing/moments?year=2027").json()["items"]
        ramadan = next(m for m in items if m["code"] == "ramadan")
        patched = admin.patch(
            f"/api/v1/admin/marketing/moments/{ramadan['id']}", {"starts_on": "2027-02-09"}, format="json"
        ).json()
        assert patched["is_lunar"] is False
