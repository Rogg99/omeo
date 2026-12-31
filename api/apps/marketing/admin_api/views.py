"""
Back-office du marketing : vue d'ensemble, décisions à prendre, calendrier, suspensions, annonces, studio, diffusion,
liens suivis, partenaires, publicité, rétention et écoute. `marketing.view` pour lire, `marketing.manage` pour agir.
Toute action est journalisée.
"""

from __future__ import annotations

from datetime import timedelta
from typing import Any

from django.db.models import Count, Q, Sum
from django.http import HttpResponse
from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.request import Request
from rest_framework.response import Response

from apps.accounts.models import User
from apps.billing.models import ENTITLING_STATUSES, PromoCode, Subscription
from apps.content.admin_catalog import attach_media
from apps.core import audit
from apps.core.deeplinks import APP_DEEPLINKS
from apps.core.errors import NotFound, ValidationFailed
from apps.core.i18n import validate_i18n_text
from apps.core.pagination import page_body, page_paginate
from apps.core.storage import public_url
from apps.core.views import AdminAPIView, authenticated_user, validated
from apps.marketing import ads, calendar, decisions, diffusion, partners, services, studio
from apps.marketing.models import (
    AdCampaign,
    Announcement,
    Asset,
    Attribution,
    CountryFreeze,
    Decision,
    Engagement,
    ListeningReport,
    Moment,
    MomentAudience,
    MomentKind,
    Partner,
    PartnerKind,
    PartnerStage,
    Publication,
    PublicationChannel,
    RetentionCase,
    SurveyResponse,
    Template,
    Touch,
    TrackedLink,
)

VIEW_MANAGE: dict[str, str] = {
    "GET": "marketing.view",
    "POST": "marketing.manage",
    "PATCH": "marketing.manage",
    "DELETE": "marketing.manage",
}


def _log(request: Request, action: str, target_type: str, target_id: Any, after: dict[str, Any] | None = None) -> None:
    audit.record(
        actor=authenticated_user(request),
        action=f"marketing.{action}",
        target_type=target_type,
        target_id=target_id,
        after=after,
        request=request,
    )


# ───────────────────────── Vue d'ensemble ─────────────────────────


class OverviewView(AdminAPIView):
    required_permission = "marketing.view"

    @extend_schema(operation_id="adminMarketingOverview")
    def get(self, request: Request) -> Response:
        since = timezone.now() - timedelta(days=30)
        users = User.objects.filter(is_staff=False, created_at__gte=since)
        signups = users.count()
        first_scan = users.filter(meals__isnull=False).distinct().count()
        subscribers = (
            Subscription.objects.filter(user__in=users, status__in=ENTITLING_STATUSES)
            .exclude(channel="grant")
            .values("user_id")
            .distinct()
            .count()
        )
        sources = list(
            Attribution.objects.filter(created_at__gte=since)
            .values("source")
            .annotate(n=Count("pk"))
            .order_by("-n")[:10]
        )
        return Response(
            {
                "funnel": {"signups": signups, "first_scan": first_scan, "subscribers": subscribers},
                "sources": sources,
                "touches_30d": dict(
                    Touch.objects.filter(created_at__gte=since).values_list("channel").annotate(n=Count("pk"))
                ),
                "at_risk": Engagement.objects.filter(risk_score__gte=40).count(),
                "pending_decisions": Decision.objects.filter(outcome="pending").count(),
                "retention": {
                    "offered": RetentionCase.objects.filter(created_at__gte=since).exclude(offer_kind="none").count(),
                    "accepted": RetentionCase.objects.filter(created_at__gte=since, status="accepted").count(),
                },
                "frozen_countries": list(
                    CountryFreeze.objects.filter(lifted_at__isnull=True).values_list("country", flat=True)
                ),
            }
        )


# ───────────────────────── Décisions ─────────────────────────


class DecisionSerializer(serializers.Serializer[Any]):
    decision = serializers.ChoiceField(choices=["approve", "refuse"])


class DecisionsView(AdminAPIView):
    required_permission = "marketing.view"

    @extend_schema(operation_id="adminListMarketingDecisions")
    def get(self, request: Request) -> Response:
        queryset = Decision.objects.order_by("-created_at")
        if request.query_params.get("outcome"):
            queryset = queryset.filter(outcome=request.query_params["outcome"])
        if request.query_params.get("level"):
            queryset = queryset.filter(level=request.query_params["level"])
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([decisions.decision_out(d) for d in rows], meta))


class DecisionDetailView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminResolveMarketingDecision", request=DecisionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(DecisionSerializer, request.data)
        decision = decisions.resolve(
            decision_id=id, approve=data["decision"] == "approve", actor=authenticated_user(request)
        )
        _log(request, f"decision.{data['decision']}", "decision", id, {"action": decision.action})
        return Response(decisions.decision_out(decision))


# ───────────────────────── Calendrier ─────────────────────────


class MomentSerializer(serializers.Serializer[Any]):
    code = serializers.SlugField(max_length=60)
    kind = serializers.ChoiceField(choices=MomentKind.choices)
    title = serializers.JSONField(validators=[validate_i18n_text])
    message = serializers.JSONField(validators=[validate_i18n_text])
    countries = serializers.ListField(child=serializers.RegexField(r"^[A-Z]{2}$"), required=False, default=list)
    starts_on = serializers.DateField()
    ends_on = serializers.DateField()
    is_lunar = serializers.BooleanField(required=False, default=False)
    religious = serializers.BooleanField(required=False, default=False)
    weight = serializers.IntegerField(min_value=0, max_value=100, required=False, default=50)
    deeplink = serializers.ChoiceField(choices=[*APP_DEEPLINKS, ""], required=False, default="")
    promo_code = serializers.CharField(max_length=40, required=False, allow_blank=True, allow_null=True)
    poster_upload_id = serializers.UUIDField(required=False, allow_null=True)
    audience = serializers.ChoiceField(choices=MomentAudience.choices, required=False, default=MomentAudience.ALL)


class MomentPatchSerializer(serializers.Serializer[Any]):
    title = serializers.JSONField(validators=[validate_i18n_text], required=False)
    message = serializers.JSONField(validators=[validate_i18n_text], required=False)
    countries = serializers.ListField(child=serializers.RegexField(r"^[A-Z]{2}$"), required=False)
    starts_on = serializers.DateField(required=False)
    ends_on = serializers.DateField(required=False)
    weight = serializers.IntegerField(min_value=0, max_value=100, required=False)
    deeplink = serializers.ChoiceField(choices=[*APP_DEEPLINKS, ""], required=False)
    promo_code = serializers.CharField(max_length=40, required=False, allow_blank=True, allow_null=True)
    poster_upload_id = serializers.UUIDField(required=False, allow_null=True)
    audience = serializers.ChoiceField(choices=MomentAudience.choices, required=False)
    status = serializers.ChoiceField(choices=["planned", "suspended"], required=False)


def _apply_moment_links(moment: Moment, data: dict[str, Any]) -> None:
    """Code promo (par son code) et affiche (téléversement admin) : retirés des données, rattachés au temps fort."""
    if "promo_code" in data:
        code = (data.pop("promo_code") or "").strip()
        promo = PromoCode.objects.filter(code__iexact=code).first() if code else None
        if code and promo is None:
            raise ValidationFailed(errors={"promo_code": [{"code": "not_found", "message": code}]})
        moment.promo = promo
    if "poster_upload_id" in data:
        attach_media(moment, data, (("poster_upload_id", "poster_key"),))
        data.pop("poster_upload_id")


def moment_out(moment: Moment) -> dict[str, Any]:
    return {
        "id": str(moment.pk),
        "code": moment.code,
        "kind": moment.kind,
        "title": moment.title,
        "message": moment.message,
        "countries": moment.countries,
        "starts_on": moment.starts_on.isoformat(),
        "ends_on": moment.ends_on.isoformat(),
        "is_lunar": moment.is_lunar,
        "religious": moment.religious,
        "weight": moment.weight,
        "deeplink": moment.deeplink,
        "promo_code": moment.promo.code if moment.promo else None,
        "poster_url": public_url(moment.poster_key) if moment.poster_key else None,
        "audience": moment.audience,
        "status": moment.status,
        "steps_done": moment.steps_done,
    }


class MomentsView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListMoments")
    def get(self, request: Request) -> Response:
        queryset = Moment.objects.order_by("starts_on")
        year = request.query_params.get("year")
        if year and year.isdigit():
            queryset = queryset.filter(starts_on__year=int(year))
        return Response({"items": [moment_out(m) for m in queryset]})

    @extend_schema(operation_id="adminCreateMoment", request=MomentSerializer)
    def post(self, request: Request) -> Response:
        data = validated(MomentSerializer, request.data)
        moment = Moment(code=data["code"], starts_on=data["starts_on"])
        _apply_moment_links(moment, data)
        for key, value in data.items():
            setattr(moment, key, value)
        moment.save()
        _log(request, "moment.create", "moment", moment.pk, {"code": moment.code})
        return Response(moment_out(moment), status=status.HTTP_201_CREATED)


class MomentDetailView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminUpdateMoment", request=MomentPatchSerializer)
    def patch(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(MomentPatchSerializer, request.data)
        moment = Moment.objects.filter(pk=id).first()
        if moment is None:
            raise NotFound()
        _apply_moment_links(moment, data)
        for key, value in data.items():
            setattr(moment, key, value)
        if "starts_on" in data:
            moment.is_lunar = False  # date confirmée par l'équipe
        moment.save()
        _log(request, "moment.update", "moment", moment.pk, {k: str(v) for k, v in data.items()})
        return Response(moment_out(moment))


class SeedSerializer(serializers.Serializer[Any]):
    year = serializers.IntegerField(min_value=2026, max_value=2100)


class MomentSeedView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminSeedMoments", request=SeedSerializer)
    def post(self, request: Request) -> Response:
        year = validated(SeedSerializer, request.data)["year"]
        created = calendar.seed_year(year)
        _log(request, "moment.seed", "year", year, {"created": created})
        return Response({"created": created})


class FreezeSerializer(serializers.Serializer[Any]):
    country = serializers.RegexField(r"^[A-Z]{2}$")
    reason = serializers.CharField(max_length=200)


class FreezesView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListCountryFreezes")
    def get(self, request: Request) -> Response:
        rows = CountryFreeze.objects.order_by("-created_at")[:100]
        return Response(
            {
                "items": [
                    {
                        "country": f.country,
                        "reason": f.reason,
                        "created_at": f.created_at.isoformat(),
                        "lifted_at": f.lifted_at.isoformat() if f.lifted_at else None,
                    }
                    for f in rows
                ]
            }
        )

    @extend_schema(operation_id="adminFreezeCountry", request=FreezeSerializer)
    def post(self, request: Request) -> Response:
        data = validated(FreezeSerializer, request.data)
        calendar.freeze_country(country=data["country"], reason=data["reason"], actor=authenticated_user(request))
        _log(request, "freeze", "country", data["country"], data)
        return Response(status=status.HTTP_204_NO_CONTENT)


class FreezeDetailView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminLiftCountryFreeze")
    def delete(self, request: Request, country: str) -> Response:
        calendar.lift_freeze(country=country, actor=authenticated_user(request))
        _log(request, "freeze.lift", "country", country)
        return Response(status=status.HTTP_204_NO_CONTENT)


# ───────────────────────── Annonces ─────────────────────────


class AnnouncementSerializer(serializers.Serializer[Any]):
    version = serializers.CharField(max_length=20)
    notes = serializers.JSONField(validators=[validate_i18n_text])
    countries = serializers.ListField(child=serializers.RegexField(r"^[A-Z]{2}$"), required=False, default=list)


def announcement_out(a: Announcement) -> dict[str, Any]:
    return {
        "id": str(a.pk),
        "version": a.version,
        "notes": a.notes,
        "countries": a.countries,
        "status": a.status,
        "sent_at": a.sent_at.isoformat() if a.sent_at else None,
    }


class AnnouncementsView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListAnnouncements")
    def get(self, request: Request) -> Response:
        return Response({"items": [announcement_out(a) for a in Announcement.objects.order_by("-created_at")[:50]]})

    @extend_schema(operation_id="adminCreateAnnouncement", request=AnnouncementSerializer)
    def post(self, request: Request) -> Response:
        data = validated(AnnouncementSerializer, request.data)
        announcement = calendar.create_announcement(**data)
        _log(request, "announcement.create", "announcement", announcement.pk, {"version": data["version"]})
        return Response(announcement_out(announcement), status=status.HTTP_201_CREATED)


class AnnouncementSendView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminSendAnnouncement")
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        sent = calendar.send_announcement(id)
        _log(request, "announcement.send", "announcement", id, {"sent": sent})
        return Response({"sent": sent})


# ───────────────────────── Studio ─────────────────────────


class ProduceSerializer(serializers.Serializer[Any]):
    template = serializers.SlugField(max_length=60)
    locale = serializers.CharField(max_length=2)
    country = serializers.RegexField(r"^[A-Z]{2}$", required=False, allow_blank=True, default="")
    texts = serializers.DictField(child=serializers.CharField(max_length=500, allow_blank=True))
    qr_url = serializers.URLField(required=False, allow_blank=True, default="")


class ReviseSerializer(serializers.Serializer[Any]):
    texts = serializers.DictField(child=serializers.CharField(max_length=500, allow_blank=True))


class TemplatesView(AdminAPIView):
    required_permission = "marketing.view"

    @extend_schema(operation_id="adminListMarketingTemplates")
    def get(self, request: Request) -> Response:
        return Response(
            {
                "items": [
                    {
                        "id": str(t.pk),
                        "code": t.code,
                        "kind": t.kind,
                        "series": t.series,
                        "spec": t.spec,
                        "approved": t.approved_at is not None,
                    }
                    for t in Template.objects.order_by("code")
                ]
            }
        )


class AssetsView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListMarketingAssets")
    def get(self, request: Request) -> Response:
        queryset = Asset.objects.select_related("template", "moment").order_by("-created_at")
        if request.query_params.get("status"):
            queryset = queryset.filter(status=request.query_params["status"])
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([studio.asset_out(a) for a in rows], meta))

    @extend_schema(operation_id="adminProduceMarketingAsset", request=ProduceSerializer)
    def post(self, request: Request) -> Response:
        data = validated(ProduceSerializer, request.data)
        asset = studio.produce(
            template_code=data["template"],
            texts=data["texts"],
            locale=data["locale"],
            country=data["country"],
            qr_url=data["qr_url"],
            custom=True,
        )
        _log(request, "asset.produce", "asset", asset.pk, {"status": asset.status})
        return Response(studio.asset_out(asset), status=status.HTTP_201_CREATED)


class AssetDetailView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminGetMarketingAssetSvg")
    def get(self, request: Request, id: Any) -> HttpResponse:  # noqa: A002
        asset = Asset.objects.filter(pk=id).first()
        if asset is None or not asset.svg:
            raise NotFound()
        response = HttpResponse(asset.svg, content_type="image/svg+xml")
        response["Content-Security-Policy"] = "default-src 'none'; style-src 'unsafe-inline'"
        return response

    @extend_schema(operation_id="adminReviseMarketingAsset", request=ReviseSerializer)
    def patch(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(ReviseSerializer, request.data)
        asset = studio.revise(asset_id=id, texts=data["texts"])
        _log(request, "asset.revise", "asset", id, {"status": asset.status})
        return Response(studio.asset_out(asset))


# ───────────────────────── Diffusion et liens ─────────────────────────


class PublicationSerializer(serializers.Serializer[Any]):
    asset_id = serializers.UUIDField()
    channel = serializers.ChoiceField(choices=PublicationChannel.choices)
    scheduled_at = serializers.DateTimeField()
    caption = serializers.CharField(max_length=2200, required=False, allow_blank=True, default="")
    country = serializers.RegexField(r"^[A-Z]{2}$", required=False, allow_blank=True, default="")
    variant = serializers.ChoiceField(choices=["a", "b"], required=False, default="a")


class PublicationActionSerializer(serializers.Serializer[Any]):
    action = serializers.ChoiceField(choices=["published", "metrics", "cancel"])
    external_id = serializers.CharField(max_length=255, required=False, allow_blank=True, default="")
    impressions = serializers.IntegerField(min_value=0, required=False, default=0)


class PublicationsView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListPublications")
    def get(self, request: Request) -> Response:
        queryset = Publication.objects.select_related("asset").order_by("-scheduled_at")
        if request.query_params.get("status"):
            queryset = queryset.filter(status=request.query_params["status"])
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([diffusion.publication_out(p) for p in rows], meta))

    @extend_schema(operation_id="adminSchedulePublication", request=PublicationSerializer)
    def post(self, request: Request) -> Response:
        data = validated(PublicationSerializer, request.data)
        publication = diffusion.schedule(**data)
        _log(request, "publication.schedule", "publication", publication.pk, {"channel": data["channel"]})
        return Response(diffusion.publication_out(publication), status=status.HTTP_201_CREATED)


class PublicationActionView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminPublicationAction", request=PublicationActionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(PublicationActionSerializer, request.data)
        if data["action"] == "published":
            publication = diffusion.mark_published(publication_id=id, external_id=data["external_id"])
        elif data["action"] == "metrics":
            publication = diffusion.record_metrics(publication_id=id, impressions=data["impressions"])
        else:
            if not Publication.objects.filter(pk=id).update(status="canceled"):
                raise NotFound()
            publication = Publication.objects.get(pk=id)
        _log(request, f"publication.{data['action']}", "publication", id)
        return Response(diffusion.publication_out(publication))


class LinkSerializer(serializers.Serializer[Any]):
    target_url = serializers.URLField(max_length=500)
    utm_source = serializers.CharField(max_length=60)
    utm_medium = serializers.CharField(max_length=60)
    utm_campaign = serializers.CharField(max_length=80, required=False, allow_blank=True, default="")


def link_out(link: TrackedLink) -> dict[str, Any]:
    return {
        "id": str(link.pk),
        "slug": link.slug,
        "target_url": link.target_url,
        "source": link.source,
        "medium": link.medium,
        "campaign": link.campaign,
        "clicks": link.clicks,
        "signups": link.signups,
    }


class LinksView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListTrackedLinks")
    def get(self, request: Request) -> Response:
        rows, meta = page_paginate(request, TrackedLink.objects.order_by("-created_at"))
        return Response(page_body([link_out(link) for link in rows], meta))

    @extend_schema(operation_id="adminCreateTrackedLink", request=LinkSerializer)
    def post(self, request: Request) -> Response:
        data = validated(LinkSerializer, request.data)
        link = services.create_link(
            target_url=data["target_url"],
            source=data["utm_source"],
            medium=data["utm_medium"],
            campaign=data["utm_campaign"],
        )
        _log(request, "link.create", "link", link.pk, {"slug": link.slug})
        return Response(link_out(link), status=status.HTTP_201_CREATED)


# ───────────────────────── Partenaires ─────────────────────────


class PartnerSerializer(serializers.Serializer[Any]):
    name = serializers.CharField(max_length=120)
    kind = serializers.ChoiceField(choices=PartnerKind.choices)
    country = serializers.RegexField(r"^[A-Z]{2}$")
    city = serializers.CharField(max_length=80, required=False, allow_blank=True, default="")
    website = serializers.URLField(required=False, allow_blank=True, default="")
    contact_email = serializers.EmailField(required=False, allow_blank=True, default="")
    audience_size = serializers.IntegerField(min_value=0, required=False, default=0)
    notes = serializers.CharField(max_length=2000, required=False, allow_blank=True, default="")


class PartnerPatchSerializer(serializers.Serializer[Any]):
    name = serializers.CharField(max_length=120, required=False)
    kind = serializers.ChoiceField(choices=PartnerKind.choices, required=False)
    city = serializers.CharField(max_length=80, required=False, allow_blank=True)
    website = serializers.URLField(required=False, allow_blank=True)
    contact_email = serializers.EmailField(required=False, allow_blank=True)
    audience_size = serializers.IntegerField(min_value=0, required=False)
    notes = serializers.CharField(max_length=2000, required=False, allow_blank=True)
    stage = serializers.ChoiceField(choices=PartnerStage.choices, required=False)
    reward = serializers.CharField(max_length=120, required=False, allow_blank=True)


class PartnersView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListPartners")
    def get(self, request: Request) -> Response:
        queryset = Partner.objects.select_related("promo").order_by("-score", "name")
        for key in ("stage", "kind", "country"):
            if request.query_params.get(key):
                queryset = queryset.filter(**{key: request.query_params[key]})
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([partners.partner_out(p) for p in rows], meta))

    @extend_schema(operation_id="adminCreatePartner", request=PartnerSerializer)
    def post(self, request: Request) -> Response:
        partner = partners.create(data=validated(PartnerSerializer, request.data))
        _log(request, "partner.create", "partner", partner.pk, {"name": partner.name})
        return Response(partners.partner_out(partner), status=status.HTTP_201_CREATED)


class PartnerDetailView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminGetPartnerDashboard")
    def get(self, request: Request, id: Any) -> Response:  # noqa: A002
        partner = Partner.objects.select_related("promo").filter(pk=id).first()
        if partner is None:
            raise NotFound()
        return Response({**partners.partner_out(partner), "dashboard": partners.dashboard(partner)})

    @extend_schema(operation_id="adminUpdatePartner", request=PartnerPatchSerializer)
    def patch(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(PartnerPatchSerializer, request.data)
        partner = partners.update(partner_id=id, data=data)
        _log(request, "partner.update", "partner", id, {k: str(v) for k, v in data.items()})
        return Response(partners.partner_out(partner))


# ───────────────────────── Publicité ─────────────────────────


class AdSerializer(serializers.Serializer[Any]):
    name = serializers.CharField(max_length=120)
    platform = serializers.ChoiceField(choices=["meta", "tiktok", "google"])
    country = serializers.RegexField(r"^[A-Z]{2}$")
    segment = serializers.DictField(required=False, default=dict)
    daily_budget_cents = serializers.IntegerField(min_value=100)
    total_budget_cents = serializers.IntegerField(min_value=100)
    starts_on = serializers.DateField()
    ends_on = serializers.DateField()


class AdActionSerializer(serializers.Serializer[Any]):
    action = serializers.ChoiceField(choices=["pause", "resume", "end", "spend"])
    day = serializers.DateField(required=False)
    spent_cents = serializers.IntegerField(min_value=0, required=False, default=0)
    installs = serializers.IntegerField(min_value=0, required=False, default=0)


class AdsView(AdminAPIView):
    permission_map = VIEW_MANAGE

    @extend_schema(operation_id="adminListAdCampaigns")
    def get(self, request: Request) -> Response:
        rows, meta = page_paginate(request, AdCampaign.objects.select_related("link").order_by("-created_at"))
        return Response(page_body([ads.campaign_out(c) for c in rows], meta))

    @extend_schema(operation_id="adminCreateAdCampaign", request=AdSerializer)
    def post(self, request: Request) -> Response:
        campaign = ads.create(data=validated(AdSerializer, request.data))
        _log(request, "ad.create", "ad_campaign", campaign.pk, {"status": campaign.status})
        return Response(ads.campaign_out(campaign), status=status.HTTP_201_CREATED)


class AdActionView(AdminAPIView):
    required_permission = "marketing.manage"

    @extend_schema(operation_id="adminAdCampaignAction", request=AdActionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(AdActionSerializer, request.data)
        if data["action"] == "spend":
            campaign = ads.record_spend(
                campaign_id=id,
                day=data.get("day") or timezone.localdate(),
                spent_cents=data["spent_cents"],
                installs=data["installs"],
            )
        elif data["action"] == "resume":
            # Reprendre au-delà du plafond reste une décision de l'opérateur : on repasse par la création.
            campaign = ads.set_status(campaign_id=id, status="active")
        else:
            campaign = ads.set_status(
                campaign_id=id, status={"pause": "paused", "end": "ended"}[data["action"]], reason="manual"
            )
        _log(request, f"ad.{data['action']}", "ad_campaign", id)
        return Response(ads.campaign_out(campaign))


# ───────────────────────── Rétention et écoute ─────────────────────────


class RetentionView(AdminAPIView):
    required_permission = "marketing.view"

    @extend_schema(operation_id="adminListRetentionCases")
    def get(self, request: Request) -> Response:
        queryset = RetentionCase.objects.order_by("-created_at")
        if request.query_params.get("trigger"):
            queryset = queryset.filter(trigger=request.query_params["trigger"])
        rows, meta = page_paginate(request, queryset)
        return Response(
            page_body(
                [
                    {
                        **services.offer_out(c),
                        "trigger": c.trigger,
                        "user_id": str(c.user_id),
                        "created_at": c.created_at.isoformat(),
                    }
                    for c in rows
                ],
                meta,
            )
        )


class ListeningView(AdminAPIView):
    required_permission = "marketing.view"

    @extend_schema(operation_id="adminMarketingListening")
    def get(self, request: Request) -> Response:
        since = timezone.now() - timedelta(days=90)
        responses = SurveyResponse.objects.filter(created_at__gte=since)
        totals = responses.aggregate(
            total=Count("pk"),
            promoters=Count("pk", filter=Q(score__gte=9)),
            detractors=Count("pk", filter=Q(score__lte=6)),
            sum=Sum("score"),
        )
        return Response(
            {
                "survey_90d": totals,
                "reports": [
                    {"month": r.month.isoformat(), "body": r.body}
                    for r in ListeningReport.objects.order_by("-month")[:12]
                ],
                "ambassadors": Engagement.objects.filter(is_ambassador=True).count(),
                "founders": Engagement.objects.filter(is_founder=True).count(),
            }
        )
